# ==========================================
# LAMBDA CONFIGURATION VARIABLES
# ==========================================

variable "lambda_runtime" {
  description = "Lambda Node.js runtime"
  type        = string
  default     = "nodejs22.x"
}

variable "lambda_architecture" {
  description = "Lambda processor architecture"
  type        = string
  default     = "arm64"
}

variable "lambda_memory_size" {
  description = "Lambda memory in MB"
  type        = number
  default     = 256
}

variable "lambda_timeout" {
  description = "Lambda timeout in seconds"
  type        = number
  default     = 15
}

variable "frontend_origin" {
  description = "Allowed frontend origin"
  type        = string
  default     = "http://localhost:5173"
}