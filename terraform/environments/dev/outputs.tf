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
