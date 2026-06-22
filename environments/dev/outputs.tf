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

output "lambda_deploy_github_setup" {
  description = "GitHub repository secrets/variables for chai-app Lambda deploy workflow."
  value = var.enable_lambda_github_deploy ? {
    secret_AWS_LAMBDA_DEPLOY_ROLE_ARN   = module.ci_lambda_deploy[0].deploy_role_arn
    variable_AWS_REGION                 = var.aws_region
    variable_GMAIL_LAMBDA_FUNCTION_NAME = "gmail-agent"
    deployable_function_names           = var.lambda_deploy_function_names
  } : null
}

output "terraform_ci_role_arn" {
  description = "IAM role ARN for GitHub Actions Terraform on this repo."
  value       = "arn:aws:iam::${var.aws_account_id}:role/ChaiGitHubTerraformRole"
}
