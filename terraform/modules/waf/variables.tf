variable "name" {
  description = "Web ACL name prefix."
  type        = string
}

variable "scope" {
  description = "WAF scope: CLOUDFRONT (global, us-east-1) or REGIONAL (API Gateway, ALB)."
  type        = string

  validation {
    condition     = contains(["CLOUDFRONT", "REGIONAL"], var.scope)
    error_message = "scope must be CLOUDFRONT or REGIONAL."
  }
}

variable "rate_limit" {
  description = "Rate-based rule limit (requests per 5 minutes per IP). Set to 0 to disable."
  type        = number
  default     = 2000
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
