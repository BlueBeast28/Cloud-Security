# Retrieve the currently authenticated AWS account

data "aws_caller_identity" "current" {}


# Retrieve the existing customer-managed KMS key

data "aws_kms_key" "secureclaim" {
  key_id = var.kms_key_alias
}


# Retrieve the existing Claims table

# data "aws_dynamodb_table" "claims" {
#   name = var.claims_table_name
# }


# Retrieve the existing S3 document bucket

data "aws_s3_bucket" "documents" {
  bucket = var.document_bucket_name
}


# ==========================================
# AVAILABLE AVAILABILITY ZONES
# ==========================================

data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }
}


# ==========================================
# AWS SERVICE PREFIX LISTS
# ==========================================

data "aws_prefix_list" "s3" {
  name = "com.amazonaws.${var.aws_region}.s3"
}

data "aws_prefix_list" "dynamodb" {
  name = "com.amazonaws.${var.aws_region}.dynamodb"
}