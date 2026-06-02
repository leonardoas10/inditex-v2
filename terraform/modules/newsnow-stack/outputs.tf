output "public_web_url" {
  description = "Public news reader app URL."
  value       = module.public_web.url
}

output "admin_web_url" {
  description = "Admin CMS app URL."
  value       = module.admin_web.url
}

output "api_url" {
  description = "Public Node.js REST API URL (API Gateway or Lambda Function URL)."
  value       = local.api_public_url
}

output "lambda_function_url" {
  description = "Direct Lambda Function URL (bypasses API Gateway)."
  value       = module.api.function_url
}

output "api_gateway_url" {
  description = "API Gateway URL when enabled."
  value       = var.enable_api_gateway ? module.api_gateway[0].api_url : null
}

output "cloudfront_edge_url" {
  description = "Edge CloudFront URL when enabled."
  value       = var.enable_cloudfront_edge ? module.cloudfront_edge[0].endpoint_url : null
}

output "public_web_edge_url" {
  description = "Preferred public URL (edge CDN when enabled, else static site URL)."
  value       = var.enable_cloudfront_edge ? module.cloudfront_edge[0].endpoint_url : module.public_web.url
}

output "dynamodb_table_name" {
  description = "DynamoDB articles table name."
  value       = module.dynamodb.table_name
}

output "dynamodb_table_arn" {
  description = "DynamoDB table ARN."
  value       = module.dynamodb.table_arn
}

output "lambda_function_name" {
  description = "API Lambda function name."
  value       = module.api.function_name
}

output "lambda_log_group_name" {
  description = "CloudWatch log group for the API Lambda."
  value       = module.monitoring.lambda_log_group_name
}

output "waf_cloudfront_arn" {
  description = "CloudFront-scoped WAF Web ACL ARN when enabled."
  value       = var.enable_waf ? module.waf_cloudfront[0].web_acl_arn : null
}

output "waf_regional_arn" {
  description = "Regional WAF Web ACL ARN when enabled."
  value       = var.enable_waf && var.enable_api_gateway ? module.waf_regional[0].web_acl_arn : null
}

output "admin_cognito_user_pool_id" {
  description = "Cognito User Pool ID for admin auth."
  value       = var.enable_admin_cognito ? module.admin_cognito[0].user_pool_id : null
}

output "admin_cognito_app_client_id" {
  description = "Cognito app client ID for the admin SPA."
  value       = var.enable_admin_cognito ? module.admin_cognito[0].app_client_id : null
}

output "admin_cognito_hosted_ui_url" {
  description = "Cognito hosted UI base URL for admin login."
  value       = var.enable_admin_cognito ? module.admin_cognito[0].hosted_ui_base_url : null
}

output "admin_cognito_login_url" {
  description = "Cognito hosted UI login URL for admin."
  value       = var.enable_admin_cognito ? module.admin_cognito[0].hosted_ui_login_url : null
}
