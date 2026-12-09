# ==========================================
# API GATEWAY LAMBDA INVOCATION PERMISSIONS
# ==========================================

resource "aws_lambda_permission" "api_gateway" {

  for_each = local.api_routes

  statement_id = "AllowSecureClaimApiGateway"

  action = "lambda:InvokeFunction"

  function_name = aws_lambda_function.secureclaim[each.key].function_name

  principal = "apigateway.amazonaws.com"

  source_arn = "${aws_api_gateway_rest_api.secureclaim.execution_arn}/${var.environment}/${each.value.method}/${each.value.path}"

  source_account = data.aws_caller_identity.current.account_id
}