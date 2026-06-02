variable "name_prefix" {
  description = "Prefix for Cognito resources."
  type        = string
}

variable "callback_urls" {
  description = "Allowed OAuth callback URLs for the admin SPA (include admin CloudFront URL)."
  type        = list(string)
}

variable "logout_urls" {
  description = "Allowed sign-out redirect URLs."
  type        = list(string)
  default     = []
}

variable "domain_prefix" {
  description = "Cognito hosted UI domain prefix (must be globally unique)."
  type        = string
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
