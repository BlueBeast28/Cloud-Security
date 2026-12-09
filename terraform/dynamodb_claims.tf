
# ==========================================
# SECURECLAIM CLAIMS TABLE
# ==========================================

resource "aws_dynamodb_table" "claims" {

  name         = var.claims_table_name
  billing_mode = "PAY_PER_REQUEST"
  table_class  = "STANDARD"

  # Primary partition key
  hash_key = "claimId"

  # No primary sort key


  # ----------------------------------------
  # Attribute definitions
  # ----------------------------------------

  attribute {
    name = "claimId"
    type = "S"
  }

  attribute {
    name = "tenantId"
    type = "S"
  }

  attribute {
    name = "claimantId"
    type = "S"
  }

  attribute {
    name = "createdAt"
    type = "S"
  }


  # ----------------------------------------
  # Tenant-based claim retrieval
  # ----------------------------------------

  global_secondary_index {

    name            = "TenantIndex"
    hash_key        = "tenantId"
    range_key       = "createdAt"
    projection_type = "ALL"
  }


  # ----------------------------------------
  # Claimant-based claim retrieval
  # ----------------------------------------

  global_secondary_index {

    name            = "ClaimantIndex"
    hash_key        = "claimantId"
    range_key       = "createdAt"
    projection_type = "ALL"
  }


  # ----------------------------------------
  # Encryption using existing KMS key
  # ----------------------------------------

  server_side_encryption {

    enabled     = true
    kms_key_arn = data.aws_kms_key.secureclaim.arn
  }


  # ----------------------------------------
  # Backup and recovery
  # ----------------------------------------

  point_in_time_recovery {

    enabled                 = true
    recovery_period_in_days = 35
  }


  # ----------------------------------------
  # Deletion protection
  # ----------------------------------------

  deletion_protection_enabled = true

  lifecycle {
    prevent_destroy = true
  }


  # ----------------------------------------
  # Resource tags
  # ----------------------------------------

  tags = {
    Name      = "${local.name_prefix}-claims"
    Component = "Database"
    Purpose   = "InsuranceClaims"
  }
}
