
# ==========================================
# SECURECLAIM SECURITY NOTIFICATIONS
# ==========================================

resource "aws_sns_topic" "security_alerts" {

  name = "${local.name_prefix}-security-alerts"

  display_name = "SecureClaim Security Alerts"

  fifo_topic = false

  tags = {
    Component = "Monitoring"
    Purpose   = "SecurityNotifications"
  }
}


# ==========================================
# EMAIL SUBSCRIPTION
# ==========================================

resource "aws_sns_topic_subscription" "security_email" {

  topic_arn = aws_sns_topic.security_alerts.arn

  protocol = "email"

  endpoint = var.security_alert_email
}
