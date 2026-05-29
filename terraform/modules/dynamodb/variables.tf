variable "table_name" {
  description = "DynamoDB table name."
  type        = string
}

variable "billing_mode" {
  description = "PAY_PER_REQUEST (on-demand) or PROVISIONED."
  type        = string
  default     = "PAY_PER_REQUEST"

  validation {
    condition     = contains(["PAY_PER_REQUEST", "PROVISIONED"], var.billing_mode)
    error_message = "billing_mode must be PAY_PER_REQUEST or PROVISIONED."
  }
}

variable "read_capacity" {
  description = "Initial read capacity when PROVISIONED."
  type        = number
  default     = 5
}

variable "write_capacity" {
  description = "Initial write capacity when PROVISIONED."
  type        = number
  default     = 5
}

variable "enable_autoscaling" {
  description = "Enable Application Auto Scaling for PROVISIONED mode."
  type        = bool
  default     = false
}

variable "autoscale_max_read_capacity" {
  description = "Max read capacity for autoscaling."
  type        = number
  default     = 100
}

variable "autoscale_max_write_capacity" {
  description = "Max write capacity for autoscaling."
  type        = number
  default     = 100
}

variable "replica_region" {
  description = "Optional secondary region for DynamoDB global tables."
  type        = string
  default     = null
}

variable "point_in_time_recovery" {
  description = "Enable point-in-time recovery."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
