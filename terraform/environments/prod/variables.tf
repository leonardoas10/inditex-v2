variable "aws_region" {
  description = "Primary AWS region."
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Project prefix for resource naming."
  type        = string
  default     = "newsnow"
}

variable "dynamodb_replica_region" {
  description = "Secondary region for DynamoDB global table replica."
  type        = string
  default     = "eu-central-1"
}

variable "api_cors_allowed_origins" {
  description = "Allowed browser origins for the API."
  type        = list(string)
  default     = ["*"]
}

variable "tags" {
  description = "Additional tags."
  type        = map(string)
  default     = {}
}

variable "admin_cognito_callback_urls" {
  description = "Admin CloudFront callback URLs for Cognito OAuth."
  type        = list(string)
  default     = []
}
