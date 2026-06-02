output "api_url" {
  description = "Public HTTPS URL of the API through API Gateway."
  value = var.api_type == "HTTP" ? (
    aws_apigatewayv2_stage.http[0].invoke_url
    ) : (
    aws_api_gateway_stage.rest[0].invoke_url
  )
}

output "gateway_id" {
  description = "API Gateway ID."
  value = var.api_type == "HTTP" ? aws_apigatewayv2_api.http[0].id : aws_api_gateway_rest_api.rest[0].id
}

output "name" {
  description = "API Gateway name."
  value       = var.name
}

output "stage_arn" {
  description = "API stage ARN (for WAF association)."
  value = var.api_type == "HTTP" ? (
    aws_apigatewayv2_stage.http[0].arn
    ) : (
    aws_api_gateway_stage.rest[0].arn
  )
}
