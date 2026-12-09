variable "aws_region" {
  description = "AWS region for SecureClaim infrastructure"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "SecureClaim"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition = contains(
      ["dev", "test", "prod"],
      var.environment
    )

    error_message = "Environment must be dev, test or prod."
  }
}

variable "kms_key_alias" {
  description = "Alias of the existing customer-managed KMS key"
  type        = string
  default     = "alias/secureclaim-key"
}

variable "app_users_table_name" {
  description = "DynamoDB table for application users"
  type        = string
  default     = "AppUsers"
}

variable "claims_table_name" {
  description = "Name of the existing Claims table"
  type        = string
  default     = "Claims"
}

variable "document_bucket_name" {
  description = "Name of the existing S3 document bucket"
  type        = string
}

variable "cognito_user_pool_id" {
  description = "Existing Cognito User Pool ID"
  type        = string
}

variable "cognito_client_id" {
  description = "Existing Cognito application client ID"
  type        = string
}

# ==========================================
# VPC NETWORK CONFIGURATION
# ==========================================

variable "vpc_cidr" {
  description = "IPv4 CIDR block for SecureClaim VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "private_subnet_1_cidr" {
  description = "CIDR block for first private subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_2_cidr" {
  description = "CIDR block for second private subnet"
  type        = string
  default     = "10.0.2.0/24"
}