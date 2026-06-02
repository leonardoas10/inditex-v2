variable "project_name" {
  description = "Project prefix used in resource naming."
  type        = string
  default     = "newsnow"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)."
  type        = string
}

variable "tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}
}

variable "log_retention_in_days" {
  description = "CloudWatch log retention."
  type        = number
  default     = 30
}

variable "dynamodb_billing_mode" {
  description = "DynamoDB billing mode: PAY_PER_REQUEST or PROVISIONED."
  type        = string
  default     = "PAY_PER_REQUEST"
}

variable "dynamodb_read_capacity" {
  description = "Initial read capacity when PROVISIONED."
  type        = number
  default     = 5
}

variable "dynamodb_write_capacity" {
  description = "Initial write capacity when PROVISIONED."
  type        = number
  default     = 5
}

variable "dynamodb_enable_autoscaling" {
  description = "Enable DynamoDB autoscaling in PROVISIONED mode."
  type        = bool
  default     = false
}

variable "dynamodb_autoscale_max_read_capacity" {
  description = "Max read capacity for autoscaling."
  type        = number
  default     = 4000
}

variable "dynamodb_autoscale_max_write_capacity" {
  description = "Max write capacity for autoscaling."
  type        = number
  default     = 4000
}

variable "dynamodb_replica_region" {
  description = "Optional secondary region for DynamoDB global tables."
  type        = string
  default     = null
}

variable "dynamodb_point_in_time_recovery" {
  description = "Enable DynamoDB point-in-time recovery."
  type        = bool
  default     = false
}

variable "lambda_memory_size" {
  description = "Lambda memory in MB."
  type        = number
  default     = 512
}

variable "lambda_provisioned_concurrency" {
  description = "Lambda provisioned concurrency (0 = none)."
  type        = number
  default     = 0
}

variable "api_node_env" {
  description = "NODE_ENV for the API Lambda."
  type        = string
  default     = "production"
}

variable "api_cors_allowed_origins" {
  description = "CORS origins for the API."
  type        = list(string)
  default     = ["*"]
}

variable "enable_api_gateway" {
  description = "Expose the API through API Gateway instead of Lambda Function URL only."
  type        = bool
  default     = false
}

variable "api_gateway_type" {
  description = "API Gateway type when enabled: HTTP or REST."
  type        = string
  default     = "HTTP"
}

variable "api_gateway_enable_cache" {
  description = "Enable REST API stage cache (REST type only)."
  type        = bool
  default     = false
}

variable "static_site_tier" {
  description = "Static site tier: basic (PriceClass_100) or standard (PriceClass_200/All)."
  type        = string
  default     = "basic"
}

variable "static_site_enable_cloudfront" {
  description = "Serve static sites through CloudFront."
  type        = bool
  default     = true
}

variable "enable_cloudfront_edge" {
  description = "Deploy an additional CloudFront distribution in front of the public site."
  type        = bool
  default     = false
}

variable "enable_waf" {
  description = "Attach AWS WAF to CloudFront distributions and API Gateway."
  type        = bool
  default     = false
}

variable "waf_rate_limit" {
  description = "WAF rate-based rule limit (requests per 5 minutes per IP). 0 disables the rule."
  type        = number
  default     = 2000
}

variable "enable_admin_cognito" {
  description = "Deploy Cognito User Pool for admin CMS authentication."
  type        = bool
  default     = false
}

variable "admin_cognito_domain_prefix" {
  description = "Globally unique Cognito hosted UI domain prefix for admin auth."
  type        = string
  default     = null
}

variable "admin_cognito_callback_urls" {
  description = "OAuth callback URLs for the admin SPA (e.g. admin CloudFront URL)."
  type        = list(string)
  default     = []
}
