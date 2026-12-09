import argparse
import os
import secrets
import sys

import boto3
from botocore.exceptions import BotoCoreError, ClientError


REGION = os.environ.get("AWS_REGION", "ap-south-1")
POOL_ID = os.environ.get("POOL_ID")


EXPECTED_USERS = [
    "claimant-a1@example.test",
    "claimant-a2@example.test",
    "reviewer-a@example.test",
    "officer-a@example.test",
    "claimant-b1@example.test",
    "reviewer-b@example.test",
    "officer-b@example.test"
]


cognito = boto3.client(
    "cognito-idp",
    region_name=REGION
)


def generate_password():

    return "Aa1!" + secrets.token_hex(16)


def get_cognito_users():

    users = {}

    paginator = cognito.get_paginator("list_users")

    for page in paginator.paginate(
        UserPoolId=POOL_ID
    ):

        for user in page["Users"]:

            attributes = {
                attr["Name"]: attr["Value"]
                for attr in user["Attributes"]
            }

            email = attributes.get("email")

            if email not in EXPECTED_USERS:
                continue

            if email in users:
                raise RuntimeError(
                    f"Duplicate email: {email}"
                )

            users[email] = user

    return users


def reset_password(email, user):

    password = generate_password()

    cognito.admin_set_user_password(
        UserPoolId=POOL_ID,
        Username=user["Username"],
        Password=password,
        Permanent=False
    )

    print("\n" + "=" * 50)

    print(f"Email: {email}")

    print(f"Temporary password: {password}")

    print("Status: SUCCESS")

    print("=" * 50)

    input("Save password securely and press Enter...")


def main():

    parser = argparse.ArgumentParser()

    parser.add_argument(
        "--apply",
        action="store_true"
    )

    parser.add_argument(
        "--email",
        choices=EXPECTED_USERS
    )

    args = parser.parse_args()

    if not POOL_ID:
        raise RuntimeError(
            "POOL_ID environment variable is missing"
        )

    if args.apply and not sys.stdout.isatty():
        raise RuntimeError(
            "Run interactively without redirecting output"
        )

    print(f"AWS Region: {REGION}")
    print(f"User Pool: {POOL_ID}")
    print(f"Apply: {args.apply}\n")

    users = get_cognito_users()

    selected_users = (
        [args.email]
        if args.email
        else EXPECTED_USERS
    )

    # Validate accounts before changing passwords

    for email in selected_users:

        if email not in users:
            raise RuntimeError(
                f"User not found: {email}"
            )

        if not users[email]["Enabled"]:
            raise RuntimeError(
                f"User disabled: {email}"
            )

        if users[email]["UserStatus"] != "FORCE_CHANGE_PASSWORD":
            raise RuntimeError(
                f"Unexpected account status: {email}"
            )

    # Reset selected users

    for email in selected_users:

        if not args.apply:

            print(f"[DRY RUN] Would reset: {email}")

            continue

        reset_password(email, users[email])

    print("\nOperation completed successfully.")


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