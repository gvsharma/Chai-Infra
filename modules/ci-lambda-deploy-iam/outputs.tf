output "deploy_role_arn" {
  description = "IAM role ARN for GitHub Actions Lambda deploy — set as secret AWS_LAMBDA_DEPLOY_ROLE_ARN on Chai."
  value       = aws_iam_role.github_lambda_deploy.arn
}

output "deploy_role_name" {
  description = "IAM role name for GitHub Actions Lambda deploy."
  value       = aws_iam_role.github_lambda_deploy.name
}
