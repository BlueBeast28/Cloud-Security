# ==========================================
# LAMBDA APPLICATION LOG GROUPS
# ==========================================

resource "aws_cloudwatch_log_group" "lambda" {

  for_each = local.lambda_functions

  name = "/aws/lambda/${local.name_prefix}-${each.key}"

  retention_in_days = 7

  tags = {
    Component          = "Monitoring"
    Workload           = each.key
    DataClassification = "Sensitive"
  }
}