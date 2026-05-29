variable "function_name" {
  description = "Lambda function name."
  type        = string
}

variable "memory_size" {
  description = "Lambda memory in MB."
  type        = number
  default     = 512
}

variable "timeout_seconds" {
  description = "Lambda timeout in seconds."
  type        = number
  default     = 30
}

variable "provisioned_concurrency" {
  description = "Provisioned concurrency (0 = on-demand only)."
  type        = number
  default     = 0
}

variable "node_env" {
  description = "NODE_ENV value."
  type        = string
  default     = "production"
}

variable "cors_allowed_origins" {
  description = "CORS origins for the Function URL."
  type        = list(string)
  default     = ["*"]
}

variable "dynamodb_table_name" {
  description = "DynamoDB table name."
  type        = string
}

variable "dynamodb_table_arn" {
  description = "DynamoDB table ARN for IAM policy."
  type        = string
}

variable "log_retention_in_days" {
  description = "CloudWatch log retention."
  type        = number
  default     = 30
}

variable "additional_environment" {
  description = "Extra environment variables."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
