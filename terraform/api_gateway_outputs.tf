# ==========================================
# API GATEWAY OUTPUTS
# ==========================================

output "api_gateway_id" {

  description = "SecureClaim REST API ID"

  value = aws_api_gateway_rest_api.secureclaim.id
}

output "api_gateway_url" {

  description = "SecureClaim API base URL"

  value = "${aws_api_gateway_stage.secureclaim.invoke_url}/api/v1"
}

output "api_gateway_health_url" {

  description = "SecureClaim health endpoint"

  value = "${aws_api_gateway_stage.secureclaim.invoke_url}/api/v1/health"
}

output "api_gateway_stage" {

  description = "API deployment stage"

  value = aws_api_gateway_stage.secureclaim.stage_name
}

output "api_gateway_log_group" {

  description = "API Gateway access log group"

  value = aws_cloudwatch_log_group.api_gateway.name
}