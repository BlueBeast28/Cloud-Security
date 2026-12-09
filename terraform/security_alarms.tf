
locals {
  security_detection_rules = {
    unauthorized-api = {
      metric_name = "UnauthorizedAPICalls"

      pattern = "{ ($.errorCode = \"*UnauthorizedOperation\") || ($.errorCode = \"AccessDenied*\") }"
    }

    iam-policy-change = {
      metric_name = "IAMPolicyChanges"

      pattern = "{ ($.eventSource = \"iam.amazonaws.com\") && (($.eventName = \"PutRolePolicy\") || ($.eventName = \"DeleteRolePolicy\") || ($.eventName = \"AttachRolePolicy\") || ($.eventName = \"DetachRolePolicy\") || ($.eventName = \"CreatePolicy\") || ($.eventName = \"DeletePolicy\") || ($.eventName = \"CreatePolicyVersion\") || ($.eventName = \"SetDefaultPolicyVersion\") || ($.eventName = \"DeletePolicyVersion\") || ($.eventName = \"PutRolePermissionsBoundary\") || ($.eventName = \"DeleteRolePermissionsBoundary\") || ($.eventName = \"UpdateAssumeRolePolicy\")) }"
    }

    root-account-usage = {
      metric_name = "RootAccountUsage"

      pattern = "{ ($.userIdentity.type = \"Root\") && ($.userIdentity.invokedBy NOT EXISTS) && ($.eventType != \"AwsServiceEvent\") }"
    }
  }
}

# ==========================================
# CLOUDWATCH METRIC FILTERS
# ==========================================

resource "aws_cloudwatch_log_metric_filter" "security" {
  for_each = local.security_detection_rules

  name           = "${local.name_prefix}-${each.key}"
  log_group_name = "/aws/cloudtrail/${local.name_prefix}"
  pattern        = each.value.pattern

  metric_transformation {
    name      = each.value.metric_name
    namespace = "SecureClaim/Security"
    value     = "1"
  }
}

# ==========================================
# CLOUDWATCH SECURITY ALARMS
# ==========================================

resource "aws_cloudwatch_metric_alarm" "security" {
  for_each = local.security_detection_rules

  alarm_name        = "${local.name_prefix}-${each.key}"
  alarm_description = "SecureClaim security detection: ${each.key}"

  namespace   = "SecureClaim/Security"
  metric_name = each.value.metric_name

  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1

  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  actions_enabled     = true

  alarm_actions = [
    "arn:aws:sns:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secureclaim-dev-security-alerts"
  ]

  depends_on = [
    aws_cloudwatch_log_metric_filter.security
  ]

  tags = {
    Component = "SecurityMonitoring"
    Purpose   = "ThreatDetection"
  }
}
