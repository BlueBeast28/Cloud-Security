# ==========================================
# API ACCESS LOG GROUP
# ==========================================

resource "aws_cloudwatch_log_group" "api_gateway" {

  name = "/aws/apigateway/${local.name_prefix}"

  retention_in_days = 30

  tags = {
    Component = "API-Monitoring"
  }
}

# ==========================================
# API GATEWAY LOGGING ROLE
# ==========================================

resource "aws_iam_role" "api_gateway_logs" {

  name = "${local.name_prefix}-api-gateway-logs-role"

  assume_role_policy = jsonencode({

    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "apigateway.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "api_gateway_logs" {

  role = aws_iam_role.api_gateway_logs.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonAPIGatewayPushToCloudWatchLogs"
}

resource "aws_api_gateway_account" "logging" {

  cloudwatch_role_arn = aws_iam_role.api_gateway_logs.arn

  depends_on = [
    aws_iam_role_policy_attachment.api_gateway_logs
  ]
}

# ==========================================
# API DEPLOYMENT
# ==========================================

resource "aws_api_gateway_deployment" "secureclaim" {

  rest_api_id = aws_api_gateway_rest_api.secureclaim.id

  triggers = {

    redeployment = sha1(join("", [
      filesha256("${path.module}/api_gateway.tf"),
      filesha256("${path.module}/api_gateway_authorizer.tf"),
      filesha256("${path.module}/api_gateway_permissions.tf"),
      var.frontend_origin,
      var.cognito_user_pool_id
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    aws_api_gateway_integration.lambda,
    aws_api_gateway_integration_response.options,
    aws_api_gateway_gateway_response.errors,
    aws_lambda_permission.api_gateway
  ]
}

# ==========================================
# API STAGE
# ==========================================

resource "aws_api_gateway_stage" "secureclaim" {

  rest_api_id   = aws_api_gateway_rest_api.secureclaim.id
  deployment_id = aws_api_gateway_deployment.secureclaim.id

  stage_name = var.environment

  xray_tracing_enabled  = false
  cache_cluster_enabled = false

  access_log_settings {

    destination_arn = aws_cloudwatch_log_group.api_gateway.arn

    format = jsonencode({

      requestId         = "$context.requestId"
      sourceIp          = "$context.identity.sourceIp"
      requestTime       = "$context.requestTime"
      httpMethod        = "$context.httpMethod"
      resourcePath      = "$context.resourcePath"
      status            = "$context.status"
      responseLength    = "$context.responseLength"
      integrationStatus = "$context.integration.status"
    })
  }

  depends_on = [
    aws_api_gateway_account.logging
  ]
}

# ==========================================
# API THROTTLING AND MONITORING
# ==========================================

resource "aws_api_gateway_method_settings" "secureclaim" {

  rest_api_id = aws_api_gateway_rest_api.secureclaim.id

  stage_name = aws_api_gateway_stage.secureclaim.stage_name

  method_path = "*/*"

  settings {

    metrics_enabled = true

    logging_level = "ERROR"

    data_trace_enabled = false

    throttling_rate_limit = 5

    throttling_burst_limit = 10

    caching_enabled = false
  }
}