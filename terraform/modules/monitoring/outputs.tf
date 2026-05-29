output "lambda_log_group_name" {
  description = "CloudWatch log group name for Lambda."
  value       = aws_cloudwatch_log_group.lambda.name
}

output "lambda_log_group_arn" {
  description = "CloudWatch log group ARN."
  value       = aws_cloudwatch_log_group.lambda.arn
}
