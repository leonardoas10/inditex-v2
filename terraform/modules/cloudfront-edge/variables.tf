variable "name" {
  description = "CloudFront distribution comment / name."
  type        = string
}

variable "origin_hostname" {
  description = "Upstream origin hostname (public site CloudFront or S3)."
  type        = string
}

variable "price_class" {
  description = "CloudFront price class."
  type        = string
  default     = "PriceClass_200"
}

variable "web_acl_arn" {
  description = "Optional WAFv2 Web ACL ARN (CLOUDFRONT scope) to attach to the distribution."
  type        = string
  default     = null
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
