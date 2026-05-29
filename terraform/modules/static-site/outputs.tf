output "bucket_name" {
  description = "S3 bucket name."
  value       = aws_s3_bucket.site.bucket
}

output "bucket_arn" {
  description = "S3 bucket ARN."
  value       = aws_s3_bucket.site.arn
}

output "origin_hostname" {
  description = "Origin hostname for an upstream CDN (CloudFront domain or S3 website)."
  value = var.enable_cloudfront ? (
    aws_cloudfront_distribution.site[0].domain_name
    ) : (
    aws_s3_bucket_website_configuration.site[0].website_endpoint
  )
}

output "url" {
  description = "Public URL of the static site."
  value = var.enable_cloudfront ? (
    "https://${aws_cloudfront_distribution.site[0].domain_name}"
    ) : (
    "http://${aws_s3_bucket_website_configuration.site[0].website_endpoint}"
  )
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID when enabled."
  value       = var.enable_cloudfront ? aws_cloudfront_distribution.site[0].id : null
}

output "cloudfront_domain_name" {
  description = "CloudFront domain name when enabled."
  value       = var.enable_cloudfront ? aws_cloudfront_distribution.site[0].domain_name : null
}
