# ==========================================
# LAMBDA EXECUTION ROLES
# ==========================================

resource "aws_iam_role" "lambda" {

  for_each = local.lambda_functions

  name = "${local.name_prefix}-${each.key}-role"

  description = "Execution role for ${each.key} Lambda"

  assume_role_policy = (
    data.aws_iam_policy_document.lambda_trust.json
  )

  permissions_boundary = (
    aws_iam_policy.lambda_boundary.arn
  )

  max_session_duration = 3600

  tags = {
    Component = "IAM"
    Workload  = each.key
    Purpose   = "LambdaExecution"
  }
}