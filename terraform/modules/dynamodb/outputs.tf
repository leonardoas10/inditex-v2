output "table_name" {
  description = "DynamoDB table name."
  value       = aws_dynamodb_table.articles.name
}

output "table_arn" {
  description = "DynamoDB table ARN."
  value       = aws_dynamodb_table.articles.arn
}

output "table_stream_arn" {
  description = "DynamoDB stream ARN (if enabled)."
  value       = try(aws_dynamodb_table.articles.stream_arn, null)
}
