# ==========================================
# LAMBDA HANDLER MAPPING
# ==========================================

locals {

  lambda_handlers = {

    "submit-claim" = "src/handlers/submitClaim.handler"

    "list-claims" = "src/handlers/listClaims.handler"

    "get-claim" = "src/handlers/getClaim.handler"

    "download-document" = "src/handlers/downloadDocument.handler"

    "review-claim" = "src/handlers/reviewClaim.handler"

    "decide-claim" = "src/handlers/decideClaim.handler"

    "get-profile" = "src/handlers/getProfile.handler"

    "health" = "src/handlers/health.handler"
  }

  lambda_zip_path = "${path.module}/build/secureclaim-backend.zip"
}


# ==========================================
# CREATE LAMBDA FUNCTIONS
# ==========================================

resource "aws_lambda_function" "secureclaim" {

  for_each = local.lambda_handlers

  function_name = "${local.name_prefix}-${each.key}"

  description = "SecureClaim ${each.key} function"

  role = aws_iam_role.lambda[each.key].arn

  handler = each.value

  runtime = var.lambda_runtime

  architectures = [
    var.lambda_architecture
  ]

  filename = local.lambda_zip_path

  source_code_hash = filebase64sha256(
    local.lambda_zip_path
  )

  memory_size = var.lambda_memory_size

  timeout = var.lambda_timeout

  publish = false


  # ========================================
  # PRIVATE VPC CONFIGURATION
  # ========================================

  vpc_config {

    subnet_ids = [
      aws_subnet.private_1.id,
      aws_subnet.private_2.id
    ]

    security_group_ids = [
      aws_security_group.lambda.id
    ]

    ipv6_allowed_for_dual_stack = false
  }


  # ========================================
  # ENVIRONMENT VARIABLES
  # ========================================

  environment {

    variables = {

      APP_MODE = "aws"

      APP_USERS_TABLE = aws_dynamodb_table.app_users.name

      CLAIMS_TABLE = aws_dynamodb_table.claims.name

      DOCUMENT_BUCKET = data.aws_s3_bucket.documents.id

      KMS_KEY_ARN = data.aws_kms_key.secureclaim.arn

      COGNITO_USER_POOL_ID = var.cognito_user_pool_id

      COGNITO_CLIENT_ID = var.cognito_client_id

      FRONTEND_ORIGIN = var.frontend_origin
    }
  }


  # ========================================
  # TEMPORARY STORAGE
  # ========================================

  ephemeral_storage {
    size = 512
  }


  # ========================================
  # CLOUDWATCH LOGGING
  # ========================================

  logging_config {

    log_format = "Text"

    log_group = aws_cloudwatch_log_group.lambda[each.key].name
  }


  # ========================================
  # RESOURCE TAGS
  # ========================================

  tags = {

    Name = "${local.name_prefix}-${each.key}"

    Component = "Backend"

    Workload = each.key

    DataClassification = "Sensitive"
  }


  # ========================================
  # RESOURCE DEPENDENCIES
  # ========================================

  depends_on = [

    aws_iam_role_policy.lambda_permissions,

    aws_cloudwatch_log_group.lambda,

    aws_vpc_endpoint.s3,

    aws_vpc_endpoint.dynamodb,

    aws_route_table_association.private_1,

    aws_route_table_association.private_2,

    aws_vpc_security_group_egress_rule.lambda_s3,

    aws_vpc_security_group_egress_rule.lambda_dynamodb
  ]
}