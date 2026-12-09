output "security_sns_topic_arn" {
  description = "SNS topic ARN for security alarms"
  value       = aws_sns_topic.security_alerts.arn
}

output "security_sns_topic_name" {
  description = "Security notification topic name"
  value       = aws_sns_topic.security_alerts.name
}