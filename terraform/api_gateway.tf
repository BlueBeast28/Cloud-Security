# ==========================================
# REST API
# ==========================================

resource "aws_api_gateway_rest_api" "secureclaim" {

  name        = "${local.name_prefix}-api"
  description = "SecureClaim REST API"

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  binary_media_types = [
    "application/pdf"
  ]

  tags = {
    Component = "API"
  }
}

# ==========================================
# API RESOURCES
# ==========================================

resource "aws_api_gateway_resource" "api" {
  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  parent_id   = aws_api_gateway_rest_api.secureclaim.root_resource_id
  path_part   = "api"
}

resource "aws_api_gateway_resource" "v1" {
  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  parent_id   = aws_api_gateway_resource.api.id
  path_part   = "v1"
}

resource "aws_api_gateway_resource" "health" {
  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  parent_id   = aws_api_gateway_resource.v1.id
  path_part   = "health"
}

resource "aws_api_gateway_resource" "users" {
  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  parent_id   = aws_api_gateway_resource.v1.id
  path_part   = "users"
}

resource "aws_api_gateway_resource" "me" {
  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  parent_id   = aws_api_gateway_resource.users.id
  path_part   = "me"
}

resource "aws_api_gateway_resource" "claims" {
  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  parent_id   = aws_api_gateway_resource.v1.id
  path_part   = "claims"
}

resource "aws_api_gateway_resource" "claim_id" {
  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  parent_id   = aws_api_gateway_resource.claims.id
  path_part   = "{id}"
}

resource "aws_api_gateway_resource" "document" {
  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  parent_id   = aws_api_gateway_resource.claim_id.id
  path_part   = "document"
}

resource "aws_api_gateway_resource" "review" {
  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  parent_id   = aws_api_gateway_resource.claim_id.id
  path_part   = "review"
}

resource "aws_api_gateway_resource" "decision" {
  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  parent_id   = aws_api_gateway_resource.claim_id.id
  path_part   = "decision"
}

# ==========================================
# API ROUTE MAPPING
# ==========================================

locals {

  api_routes = {

    "health" = {
      resource_id = aws_api_gateway_resource.health.id
      method      = "GET"
      path        = "api/v1/health"
      protected   = false
      path_id     = false
    }

    "get-profile" = {
      resource_id = aws_api_gateway_resource.me.id
      method      = "GET"
      path        = "api/v1/users/me"
      protected   = true
      path_id     = false
    }

    "submit-claim" = {
      resource_id = aws_api_gateway_resource.claims.id
      method      = "POST"
      path        = "api/v1/claims"
      protected   = true
      path_id     = false
    }

    "list-claims" = {
      resource_id = aws_api_gateway_resource.claims.id
      method      = "GET"
      path        = "api/v1/claims"
      protected   = true
      path_id     = false
    }

    "get-claim" = {
      resource_id = aws_api_gateway_resource.claim_id.id
      method      = "GET"
      path        = "api/v1/claims/*"
      protected   = true
      path_id     = true
    }

    "download-document" = {
      resource_id = aws_api_gateway_resource.document.id
      method      = "GET"
      path        = "api/v1/claims/*/document"
      protected   = true
      path_id     = true
    }

    "review-claim" = {
      resource_id = aws_api_gateway_resource.review.id
      method      = "POST"
      path        = "api/v1/claims/*/review"
      protected   = true
      path_id     = true
    }

    "decide-claim" = {
      resource_id = aws_api_gateway_resource.decision.id
      method      = "POST"
      path        = "api/v1/claims/*/decision"
      protected   = true
      path_id     = true
    }
  }
}

# ==========================================
# API REQUEST VALIDATOR
# ==========================================

resource "aws_api_gateway_request_validator" "parameters" {

  name                        = "validate-request-parameters"
  rest_api_id                 = aws_api_gateway_rest_api.secureclaim.id
  validate_request_parameters = true
  validate_request_body       = false
}

# ==========================================
# API METHODS
# ==========================================

resource "aws_api_gateway_method" "routes" {

  for_each = local.api_routes

  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  resource_id = each.value.resource_id
  http_method = each.value.method

  authorization = each.value.protected ? "COGNITO_USER_POOLS" : "NONE"

  authorizer_id = each.value.protected ? aws_api_gateway_authorizer.cognito.id : null

  authorization_scopes = each.value.protected ? [
    "secureclaim-api/access"
  ] : null

  api_key_required = false

  request_validator_id = aws_api_gateway_request_validator.parameters.id

  request_parameters = each.value.path_id ? {
    "method.request.path.id" = true
  } : {}
}

# ==========================================
# LAMBDA PROXY INTEGRATIONS
# ==========================================

resource "aws_api_gateway_integration" "lambda" {

  for_each = local.api_routes

  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  resource_id = each.value.resource_id

  http_method = aws_api_gateway_method.routes[each.key].http_method

  integration_http_method = "POST"

  type = "AWS_PROXY"

  uri = aws_lambda_function.secureclaim[each.key].invoke_arn

  timeout_milliseconds = 29000
}

# ==========================================
# CORS RESOURCE MAPPING
# ==========================================

locals {

  cors_resources = {

    health = {
      id      = aws_api_gateway_resource.health.id
      methods = "GET,OPTIONS"
    }

    profile = {
      id      = aws_api_gateway_resource.me.id
      methods = "GET,OPTIONS"
    }

    claims = {
      id      = aws_api_gateway_resource.claims.id
      methods = "GET,POST,OPTIONS"
    }

    claim_id = {
      id      = aws_api_gateway_resource.claim_id.id
      methods = "GET,OPTIONS"
    }

    document = {
      id      = aws_api_gateway_resource.document.id
      methods = "GET,OPTIONS"
    }

    review = {
      id      = aws_api_gateway_resource.review.id
      methods = "POST,OPTIONS"
    }

    decision = {
      id      = aws_api_gateway_resource.decision.id
      methods = "POST,OPTIONS"
    }
  }
}

# ==========================================
# CORS OPTIONS METHODS
# ==========================================

resource "aws_api_gateway_method" "options" {

  for_each = local.cors_resources

  rest_api_id   = aws_api_gateway_rest_api.secureclaim.id
  resource_id   = each.value.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "options" {

  for_each = local.cors_resources

  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  resource_id = each.value.id

  http_method = aws_api_gateway_method.options[each.key].http_method

  type = "MOCK"

  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "options" {

  for_each = local.cors_resources

  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  resource_id = each.value.id

  http_method = aws_api_gateway_method.options[each.key].http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin"  = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Headers" = true
  }
}

resource "aws_api_gateway_integration_response" "options" {

  for_each = local.cors_resources

  rest_api_id = aws_api_gateway_rest_api.secureclaim.id
  resource_id = each.value.id

  http_method = aws_api_gateway_method.options[each.key].http_method
  status_code = aws_api_gateway_method_response.options[each.key].status_code

  response_parameters = {

    "method.response.header.Access-Control-Allow-Origin" = "'${var.frontend_origin}'"

    "method.response.header.Access-Control-Allow-Methods" = "'${each.value.methods}'"

    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,Authorization'"
  }

  depends_on = [
    aws_api_gateway_integration.options
  ]
}

# ==========================================
# CORS FOR API GATEWAY ERRORS
# ==========================================

resource "aws_api_gateway_gateway_response" "errors" {

  for_each = toset([
    "DEFAULT_4XX",
    "DEFAULT_5XX"
  ])

  rest_api_id   = aws_api_gateway_rest_api.secureclaim.id
  response_type = each.value

  response_parameters = {
    "gatewayresponse.header.Access-Control-Allow-Origin"  = "'${var.frontend_origin}'"
    "gatewayresponse.header.Access-Control-Allow-Headers" = "'Content-Type,Authorization'"
    "gatewayresponse.header.Access-Control-Allow-Methods" = "'GET,POST,OPTIONS'"
  }
}