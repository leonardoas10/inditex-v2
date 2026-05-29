output "distribution_id" {
  description = "Edge CloudFront distribution ID."
  value       = aws_cloudfront_distribution.edge.id
}

output "domain_name" {
  description = "Edge CloudFront domain name."
  value       = aws_cloudfront_distribution.edge.domain_name
}

output "endpoint_url" {
  description = "Public HTTPS URL for the edge distribution."
  value       = "https://${aws_cloudfront_distribution.edge.domain_name}"
}
