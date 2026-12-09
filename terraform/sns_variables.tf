variable "security_alert_email" {
  description = "Email address for SecureClaim security alerts"
  type        = string

  validation {
    condition = can(regex(
      "^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$",
      var.security_alert_email
    ))

    error_message = "Enter a valid email address."
  }
}