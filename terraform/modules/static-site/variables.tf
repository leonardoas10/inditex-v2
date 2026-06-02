variable "name" {
  description = "Display name for the static site (CloudFront comment)."
  type        = string
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name."
  type        = string
}

variable "enable_cloudfront" {
  description = "Serve via CloudFront (HTTPS). If false, uses S3 website endpoint (dev/basic)."
  type        = bool
  default     = true
}

variable "cloudfront_price_class" {
  description = "CloudFront price class (PriceClass_100, PriceClass_200, PriceClass_All)."
  type        = string
  default     = "PriceClass_100"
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
