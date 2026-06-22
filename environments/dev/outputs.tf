output "bucket_name" {
  description = "Name of the chai-data S3 bucket."
  value       = module.chai_data.bucket_name
}

output "bucket_arn" {
  description = "ARN of the chai-data S3 bucket."
  value       = module.chai_data.bucket_arn
}

output "lambda_role_arn" {
  description = "ARN of the shared Lambda execution IAM role."
  value       = module.lambda_iam.role_arn
}

output "lambda_role_name" {
  description = "Name of the shared Lambda execution IAM role."
  value       = module.lambda_iam.role_name
}

output "eventbridge_rule_names" {
  description = "Map of agent name to EventBridge schedule rule name."
  value       = { for name, schedule in module.agents_schedule : name => schedule.rule_name }
}

output "lambda_function_arns" {
  description = "Map of agent name to Lambda function ARN."
  value       = { for name, lambda in module.agents_lambda : name => lambda.function_arn }
}

output "log_group_names" {
  description = "Map of agent name to CloudWatch log group name."
  value       = { for name, logs in module.agent_log_groups : name => logs.log_group_name }
}
