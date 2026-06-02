output "user_pool_id" {
  description = "Cognito User Pool ID."
  value       = aws_cognito_user_pool.admin.id
}

output "user_pool_arn" {
  description = "Cognito User Pool ARN."
  value       = aws_cognito_user_pool.admin.arn
}

output "app_client_id" {
  description = "Cognito app client ID for the admin SPA."
  value       = aws_cognito_user_pool_client.admin.id
}

output "domain" {
  description = "Cognito hosted UI domain (without https://)."
  value       = "${aws_cognito_user_pool_domain.admin.domain}.auth.${data.aws_region.current.name}.amazoncognito.com"
}

output "hosted_ui_base_url" {
  description = "Cognito hosted UI base URL."
  value       = "https://${aws_cognito_user_pool_domain.admin.domain}.auth.${data.aws_region.current.name}.amazoncognito.com"
}

output "hosted_ui_login_url" {
  description = "Cognito hosted UI login URL for the admin SPA."
  value       = "https://${aws_cognito_user_pool_domain.admin.domain}.auth.${data.aws_region.current.name}.amazoncognito.com/login?client_id=${aws_cognito_user_pool_client.admin.id}&response_type=code&scope=openid+email+profile&redirect_uri=${urlencode(local.primary_callback_url)}"
}

output "issuer_url" {
  description = "JWT issuer URL for token validation."
  value       = "https://cognito-idp.${data.aws_region.current.name}.amazonaws.com/${aws_cognito_user_pool.admin.id}"
}
