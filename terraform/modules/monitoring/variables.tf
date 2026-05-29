variable "log_group_prefix" {
  description = "Prefix for the Lambda CloudWatch log group path."
  type        = string
}

variable "retention_in_days" {
  description = "CloudWatch log retention in days."
  type        = number
  default     = 30
}

variable "xray_fixed_rate" {
  description = "Fixed sampling rate for X-Ray (0.0–1.0)."
  type        = number
  default     = 0.1
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
