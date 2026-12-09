resource "aws_dynamodb_table" "app_users" {

  name         = var.app_users_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "userId"
  table_class  = "STANDARD"

  attribute {
    name = "userId"
    type = "S"
  }

  deletion_protection_enabled = true

  point_in_time_recovery {
    enabled                 = true
    recovery_period_in_days = 35
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = data.aws_kms_key.secureclaim.arn
  }

  tags = {
    Name               = var.app_users_table_name
    Component          = "Database"
    DataClassification = "Sensitive"
  }

  lifecycle {
    prevent_destroy = true
  }
}