# ==========================================
# COGNITO USER POOL ARN
# ==========================================

locals {
  cognito_user_pool_arn = "arn:aws:cognito-idp:${var.aws_region}:${data.aws_caller_identity.current.account_id}:userpool/${var.cognito_user_pool_id}"
}

# ==========================================
# COGNITO AUTHORIZER
# ==========================================

resource "aws_api_gateway_authorizer" "cognito" {

  name = "${local.name_prefix}-cognito-authorizer"

  rest_api_id = aws_api_gateway_rest_api.secureclaim.id

  type = "COGNITO_USER_POOLS"

  identity_source = "method.request.header.Authorization"

  provider_arns = [
    local.cognito_user_pool_arn
  ]
}