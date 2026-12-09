
# ==========================================
# CLOUDTRAIL LOG GROUP
# ==========================================

resource "aws_cloudwatch_log_group" "cloudtrail" {
  name              = "/aws/cloudtrail/${local.name_prefix}"
  retention_in_days = 7

  tags = {
    Component = "SecurityMonitoring"
    Purpose   = "CloudTrailEvents"
  }
}

# ==========================================
# CLOUDTRAIL PERMISSIONS BOUNDARY
# ==========================================

resource "aws_iam_policy" "cloudtrail_boundary" {
  name = "${local.name_prefix}-cloudtrail-boundary"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowLogDelivery"
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]

        Resource = "${aws_cloudwatch_log_group.cloudtrail.arn}:log-stream:*"
      },
      {
        Sid    = "DenyPrivilegeEscalation"
        Effect = "Deny"

        Action = [
          "iam:*",
          "sts:AssumeRole"
        ]

        Resource = "*"
      },
      {
        Sid    = "DenyLogTampering"
        Effect = "Deny"

        Action = [
          "logs:DeleteLogGroup",
          "logs:DeleteLogStream",
          "logs:PutRetentionPolicy",
          "logs:DeleteRetentionPolicy"
        ]

        Resource = "*"
      },
      {
        Sid    = "DenyTrailTampering"
        Effect = "Deny"

        Action = [
          "cloudtrail:StopLogging",
          "cloudtrail:DeleteTrail",
          "cloudtrail:UpdateTrail",
          "cloudtrail:PutEventSelectors"
        ]

        Resource = "*"
      }
    ]
  })
}

# ==========================================
# CLOUDTRAIL IAM ROLE
# ==========================================

resource "aws_iam_role" "cloudtrail" {
  name = "${local.name_prefix}-cloudtrail-role"

  permissions_boundary = aws_iam_policy.cloudtrail_boundary.arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

# ==========================================
# CLOUDTRAIL ROLE PERMISSIONS
# ==========================================

resource "aws_iam_role_policy" "cloudtrail" {
  name = "${local.name_prefix}-cloudtrail-permissions"

  role = aws_iam_role.cloudtrail.name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "DeliverCloudTrailLogs"
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]

        Resource = "${aws_cloudwatch_log_group.cloudtrail.arn}:log-stream:*"
      }
    ]
  })
}
