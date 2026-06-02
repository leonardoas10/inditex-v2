output "public_web_url" {
  value = module.newsnow.public_web_edge_url
}

output "admin_web_url" {
  value = module.newsnow.admin_web_url
}

output "api_url" {
  value = module.newsnow.api_url
}

output "lambda_function_url" {
  value = module.newsnow.lambda_function_url
}

output "dynamodb_table_name" {
  value = module.newsnow.dynamodb_table_name
}

output "admin_cognito_user_pool_id" {
  value = module.newsnow.admin_cognito_user_pool_id
}

output "admin_cognito_app_client_id" {
  value = module.newsnow.admin_cognito_app_client_id
}

output "admin_cognito_hosted_ui_url" {
  value = module.newsnow.admin_cognito_hosted_ui_url
}
