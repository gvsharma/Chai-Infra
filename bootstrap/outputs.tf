output "state_bucket_name" {
  description = "S3 bucket used for Terraform remote state."
  value       = aws_s3_bucket.terraform_state.id
}

output "state_bucket_arn" {
  description = "ARN of the Terraform state bucket."
  value       = aws_s3_bucket.terraform_state.arn
}

output "lock_table_name" {
  description = "DynamoDB table used for Terraform state locking."
  value       = aws_dynamodb_table.terraform_locks.name
}

output "lock_table_arn" {
  description = "ARN of the Terraform lock table."
  value       = aws_dynamodb_table.terraform_locks.arn
}

output "aws_account_id" {
  description = "AWS account ID where bootstrap resources were created."
  value       = data.aws_caller_identity.current.account_id
}

output "aws_region" {
  description = "AWS region where bootstrap resources were created."
  value       = var.aws_region
}

output "github_terraform_role_arn" {
  description = "IAM role ARN — set as GitHub variable AWS_ROLE_ARN on Chai-Infra."
  value       = try(module.github_terraform[0].role_arn, null)
}

output "github_terraform_role_name" {
  description = "IAM role name for GitHub Actions Terraform."
  value       = try(module.github_terraform[0].role_name, null)
}
