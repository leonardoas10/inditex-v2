output "function_name" {
  description = "Lambda function name."
  value       = aws_lambda_function.api.function_name
}

output "function_arn" {
  description = "Lambda function ARN."
  value       = aws_lambda_function.api.arn
}

output "invoke_arn" {
  description = "Lambda invoke ARN for API Gateway integration."
  value       = aws_lambda_function.api.invoke_arn
}

output "function_url" {
  description = "Direct HTTPS URL of the Lambda Function URL."
  value       = aws_lambda_function_url.api.function_url
}
