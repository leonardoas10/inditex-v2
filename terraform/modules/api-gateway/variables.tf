variable "name" {
  description = "API Gateway name."
  type        = string
}

variable "api_type" {
  description = "HTTP (v2) or REST (v1 with optional caching)."
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["HTTP", "REST"], var.api_type)
    error_message = "api_type must be HTTP or REST."
  }
}

variable "stage_name" {
  description = "API stage name."
  type        = string
  default     = "api"
}

variable "api_path" {
  description = "Base path segment (informational; routes use proxy)."
  type        = string
  default     = "api"
}

variable "lambda_function_name" {
  description = "Target Lambda function name."
  type        = string
}

variable "lambda_invoke_arn" {
  description = "Lambda invoke ARN for integration."
  type        = string
}

variable "cors_allowed_origins" {
  description = "Allowed CORS origins."
  type        = list(string)
  default     = ["*"]
}

variable "throttle_burst_limit" {
  description = "API throttle burst limit."
  type        = number
  default     = 5000
}

variable "throttle_rate_limit" {
  description = "API throttle steady-state rate limit."
  type        = number
  default     = 10000
}

variable "enable_stage_cache" {
  description = "Enable REST API stage cache cluster (REST only)."
  type        = bool
  default     = false
}

variable "cache_cluster_size" {
  description = "REST API cache cluster size (0.5, 1.6, 6.1, 13.5, 28.4, 58.2, 118, 237)."
  type        = string
  default     = "0.5"
}

variable "waf_web_acl_arn" {
  description = "Optional regional WAFv2 Web ACL ARN to associate with the API stage."
  type        = string
  default     = null
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
