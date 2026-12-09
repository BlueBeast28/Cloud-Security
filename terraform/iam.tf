# ==========================================
# IAM CONFIGURATION
# ==========================================

locals {

  lambda_functions = toset([
    "submit-claim",
    "list-claims",
    "get-claim",
    "download-document",
    "review-claim",
    "decide-claim",
    "get-profile",
    "health"
  ])

  app_users_arn = aws_dynamodb_table.app_users.arn

  claims_arn = aws_dynamodb_table.claims.arn

  document_objects_arn = (
    "${data.aws_s3_bucket.documents.arn}/*"
  )

  secureclaim_kms_arn = (
    data.aws_kms_key.secureclaim.arn
  )

  claims_index_arns = [
    "${aws_dynamodb_table.claims.arn}/index/TenantIndex",
    "${aws_dynamodb_table.claims.arn}/index/ClaimantIndex"
  ]

  lambda_vpc_actions = [
    "ec2:CreateNetworkInterface",
    "ec2:DescribeNetworkInterfaces",
    "ec2:DescribeSubnets",
    "ec2:DeleteNetworkInterface",
    "ec2:AssignPrivateIpAddresses",
    "ec2:UnassignPrivateIpAddresses"
  ]
}