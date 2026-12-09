# ==========================================
# LAMBDA TRUST POLICY
# ==========================================

data "aws_iam_policy_document" "lambda_trust" {

  statement {

    sid = "AllowLambdaService"

    effect = "Allow"

    actions = [
      "sts:AssumeRole"
    ]

    principals {

      type = "Service"

      identifiers = [
        "lambda.amazonaws.com"
      ]
    }
  }
}