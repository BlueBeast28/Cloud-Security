output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}

output "project_name_prefix" {
  description = "Common resource naming prefix"
  value       = local.name_prefix
}

output "app_users_table_name" {
  description = "Name of the Terraform-managed AppUsers table"
  value       = aws_dynamodb_table.app_users.name
}

output "app_users_table_arn" {
  description = "ARN of the AppUsers table"
  value       = aws_dynamodb_table.app_users.arn
}

output "claims_table_name" {
  description = "Name of the existing Claims table"
  value       = aws_dynamodb_table.claims.name
}

output "claims_table_arn" {
  description = "ARN of the existing Claims table"
  value       = aws_dynamodb_table.claims.arn
}

output "kms_key_arn" {
  description = "ARN of the existing KMS key"
  value       = data.aws_kms_key.secureclaim.arn
}

output "document_bucket_name" {
  description = "Name of the existing document bucket"
  value       = data.aws_s3_bucket.documents.id
}

output "cognito_user_pool_id" {
  description = "Existing Cognito User Pool ID"
  value       = var.cognito_user_pool_id
}

output "cognito_client_id" {
  description = "Existing Cognito application client ID"
  value       = var.cognito_client_id
}


# ==========================================
# NETWORK OUTPUTS
# ==========================================

output "vpc_id" {
  description = "SecureClaim VPC ID"
  value       = aws_vpc.secureclaim.id
}

output "vpc_cidr" {
  description = "SecureClaim VPC CIDR block"
  value       = aws_vpc.secureclaim.cidr_block
}

output "private_subnet_ids" {
  description = "Private subnet IDs for Lambda"

  value = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]
}

output "private_subnet_cidrs" {
  description = "Private subnet CIDR blocks"

  value = [
    aws_subnet.private_1.cidr_block,
    aws_subnet.private_2.cidr_block
  ]
}

output "availability_zones" {
  description = "Availability Zones used by SecureClaim"

  value = [
    aws_subnet.private_1.availability_zone,
    aws_subnet.private_2.availability_zone
  ]
}

output "private_route_table_ids" {
  description = "Private route table IDs"

  value = [
    aws_route_table.private_1.id,
    aws_route_table.private_2.id
  ]
}

output "s3_vpc_endpoint_id" {
  description = "S3 gateway endpoint ID"
  value       = aws_vpc_endpoint.s3.id
}

output "dynamodb_vpc_endpoint_id" {
  description = "DynamoDB gateway endpoint ID"
  value       = aws_vpc_endpoint.dynamodb.id
}

output "lambda_security_group_id" {
  description = "Security group ID for Lambda"
  value       = aws_security_group.lambda.id
}


# ==========================================
# IAM OUTPUTS
# ==========================================

output "lambda_role_names" {

  description = "Names of Lambda execution roles"

  value = {
    for name, role in aws_iam_role.lambda :
    name => role.name
  }
}


output "lambda_role_arns" {

  description = "ARNs of Lambda execution roles"

  value = {
    for name, role in aws_iam_role.lambda :
    name => role.arn
  }
}


output "lambda_permissions_boundary_arn" {

  description = "SecureClaim workload permissions boundary"

  value = aws_iam_policy.lambda_boundary.arn
}


output "lambda_log_group_names" {

  description = "Pre-created Lambda CloudWatch log groups"

  value = {
    for name, group in aws_cloudwatch_log_group.lambda :
    name => group.name
  }
}