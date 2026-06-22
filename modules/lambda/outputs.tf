output "function_name" {
  description = "Name of the Lambda function."
  value       = aws_lambda_function.this.function_name
}

output "function_arn" {
  description = "ARN of the Lambda function."
  value       = aws_lambda_function.this.arn
}

output "invoke_arn" {
  description = "Invoke ARN of the Lambda function."
  value       = aws_lambda_function.this.invoke_arn
}

output "log_group_name" {
  description = "CloudWatch log group name for the Lambda function."
  value       = var.log_group_name
}

output "log_group_arn" {
  description = "CloudWatch log group ARN for the Lambda function."
  value       = var.create_log_group ? aws_cloudwatch_log_group.this[0].arn : null
}
