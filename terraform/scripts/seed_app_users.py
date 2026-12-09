import argparse
import os

from datetime import datetime, timezone

import boto3
from botocore.exceptions import BotoCoreError, ClientError


# ==========================================
# 1. AWS CONFIGURATION
# ==========================================

REGION = os.environ.get(
    "AWS_REGION",
    "ap-south-1"
)

POOL_ID = os.environ.get("POOL_ID")

TABLE_NAME = os.environ.get(
    "APP_USERS_TABLE",
    "AppUsers"
)


# ==========================================
# 2. TENANT AND ROLE MAPPING
# ==========================================

USER_MAPPING = {

    "claimant-a1@example.test": (
        "T001", "CLAIMANT"
    ),

    "claimant-a2@example.test": (
        "T001", "CLAIMANT"
    ),

    "reviewer-a@example.test": (
        "T001", "REVIEWER"
    ),

    "officer-a@example.test": (
        "T001", "OFFICER"
    ),

    "claimant-b1@example.test": (
        "T002", "CLAIMANT"
    ),

    "reviewer-b@example.test": (
        "T002", "REVIEWER"
    ),

    "officer-b@example.test": (
        "T002", "OFFICER"
    )
}


# ==========================================
# 3. INITIALIZE AWS CLIENTS
# ==========================================

cognito = boto3.client(
    "cognito-idp",
    region_name=REGION
)

dynamodb = boto3.resource(
    "dynamodb",
    region_name=REGION
)

table = dynamodb.Table(TABLE_NAME)


# ==========================================
# 4. VERIFY DYNAMODB TABLE
# ==========================================

def verify_table():

    table.load()

    expected_key_schema = [
        {
            "AttributeName": "userId",
            "KeyType": "HASH"
        }
    ]

    if table.table_status != "ACTIVE":

        raise RuntimeError(
            "AppUsers table is not ACTIVE"
        )

    if table.key_schema != expected_key_schema:

        raise RuntimeError(
            "Incorrect AppUsers primary key schema"
        )

    print("[OK] DynamoDB table verified")
    print(f"[OK] Table name: {TABLE_NAME}")
    print("[OK] Partition key: userId")
    print("[OK] No sort key configured")


# ==========================================
# 5. RETRIEVE COGNITO USERS
# ==========================================

def get_cognito_users():

    users = []

    paginator = cognito.get_paginator(
        "list_users"
    )

    for page in paginator.paginate(
        UserPoolId=POOL_ID
    ):

        users.extend(
            page.get("Users", [])
        )

    print(
        f"[OK] Retrieved {len(users)} Cognito users"
    )

    return users


# ==========================================
# 6. PREPARE APPLICATION USER RECORDS
# ==========================================

def prepare_records(users):

    records = []

    found_emails = set()
    found_subs = set()

    for user in users:

        attributes = {
            attr["Name"]: attr["Value"]
            for attr in user.get("Attributes", [])
        }

        email = attributes.get("email")

        user_id = attributes.get("sub")

        # Ignore users outside our approved mapping

        if email not in USER_MAPPING:
            continue

        if email in found_emails:

            raise RuntimeError(
                f"Duplicate email: {email}"
            )

        if not user_id:

            raise RuntimeError(
                f"Missing Cognito sub: {email}"
            )

        if user_id in found_subs:

            raise RuntimeError(
                f"Duplicate Cognito sub: {email}"
            )

        if not user.get("Enabled", False):

            raise RuntimeError(
                f"Cognito user disabled: {email}"
            )

        if user.get("UserStatus") not in {
            "CONFIRMED",
            "FORCE_CHANGE_PASSWORD"
        }:

            raise RuntimeError(
                f"Unexpected account status: {email}"
            )

        tenant_id, role = USER_MAPPING[email]

        record = {

            "userId": user_id,

            "tenantId": tenant_id,

            "email": email,

            "role": role,

            "status": "ACTIVE",

            "createdAt": datetime.now(
                timezone.utc
            ).isoformat().replace(
                "+00:00", "Z"
            )
        }

        records.append(record)

        found_emails.add(email)
        found_subs.add(user_id)

    missing_users = (
        set(USER_MAPPING) - found_emails
    )

    if missing_users:

        raise RuntimeError(
            f"Missing users: {sorted(missing_users)}"
        )

    print(
        f"[OK] Prepared {len(records)} user records"
    )

    return records


# ==========================================
# 7. CHECK EXISTING DYNAMODB RECORD
# ==========================================

def get_existing_record(user_id):

    response = table.get_item(

        Key={
            "userId": user_id
        },

        ConsistentRead=True
    )

    return response.get("Item")


# ==========================================
# 8. INSERT USERS INTO DYNAMODB
# ==========================================

def seed_users(records, apply_changes):

    pending_records = []

    skipped = 0
    created = 0

    # Validate existing records before writing

    for record in records:

        email = record["email"]

        existing = get_existing_record(
            record["userId"]
        )

        if existing:

            fields = [
                "userId",
                "tenantId",
                "email",
                "role",
                "status"
            ]

            matches = all(

                existing.get(field) == record[field]

                for field in fields
            )

            if matches:

                print(
                    f"[SKIP] Already configured: {email}"
                )

                skipped += 1

                continue

            raise RuntimeError(
                f"Conflicting existing record: {email}"
            )

        pending_records.append(record)

    # Process missing records

    for record in pending_records:

        email = record["email"]
        tenant = record["tenantId"]
        role = record["role"]

        if not apply_changes:

            print(
                f"[DRY RUN] {email} | "
                f"{tenant} | {role}"
            )

            continue

        table.put_item(

            Item=record,

            ConditionExpression=(
                "attribute_not_exists(userId)"
            )
        )

        created += 1

        print(
            f"[CREATED] {email} | "
            f"{tenant} | {role}"
        )

    print("\n" + "=" * 55)

    print(f"Expected users  : {len(records)}")
    print(f"Existing users  : {skipped}")
    print(f"Pending at start: {len(pending_records)}")
    print(f"Created users   : {created}")
    print(f"Apply changes   : {apply_changes}")

    print("=" * 55)


# ==========================================
# 9. MAIN FUNCTION
# ==========================================

def main():

    parser = argparse.ArgumentParser(

        description=(
            "Provision SecureClaim application users"
        )
    )

    parser.add_argument(

        "--apply",

        action="store_true",

        help="Insert users into DynamoDB"
    )

    args = parser.parse_args()

    if not POOL_ID:

        raise RuntimeError(
            "POOL_ID environment variable is missing"
        )

    print("\nSecureClaim User Provisioning")
    print("=" * 55)

    print(f"AWS Region : {REGION}")
    print(f"User Pool  : {POOL_ID}")
    print(f"Table      : {TABLE_NAME}")
    print(f"Apply      : {args.apply}")

    print("=" * 55 + "\n")

    verify_table()

    users = get_cognito_users()

    records = prepare_records(users)

    seed_users(records, args.apply)

    print("\nOperation completed successfully.")


# ==========================================
# 10. ERROR HANDLING
# ==========================================

if __name__ == "__main__":

    try:

        main()

    except ClientError as error:

        print(
            "AWS Error Code:",
            error.response["Error"]["Code"]
        )

        print(
            "AWS Error Message:",
            error.response["Error"]["Message"]
        )

        raise SystemExit(1)

    except (RuntimeError, BotoCoreError) as error:

        print(f"Error: {error}")

        raise SystemExit(1)