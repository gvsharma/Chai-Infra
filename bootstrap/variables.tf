variable "aws_region" {
  description = "AWS region for bootstrap resources."
  type        = string
  default     = "us-east-1"
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for Terraform remote state."
  type        = string
}

variable "lock_table_name" {
  description = "DynamoDB table name for Terraform state locking."
  type        = string
  default     = "chai-terraform-locks"
}

variable "aws_account_id" {
  description = "Expected AWS account ID (safety check)."
  type        = string
  default     = "085863558134"
}

variable "enable_github_actions" {
  type        = bool
  description = "Create IAM role for GitHub Actions Terraform plan/apply via OIDC."
  default     = true
}

variable "github_repository" {
  type        = string
  description = "GitHub repo for infra workflows (org/repo)."
  default     = "gvsharma/Chai-Infra"

  validation {
    condition     = !var.enable_github_actions || can(regex("^[^/]+/[^/]+$", var.github_repository))
    error_message = "github_repository must be org/repo format."
  }
}

variable "github_terraform_role_name" {
  type        = string
  description = "IAM role name for GitHub Actions Terraform."
  default     = "ChaiGitHubTerraformRole"
}

variable "create_github_oidc_provider" {
  type        = bool
  description = "Create GitHub OIDC provider (false if Gamya/KrishiFarms bootstrap already created it)."
  default     = false
}

variable "github_attach_administrator_access" {
  type        = bool
  description = "Attach AdministratorAccess to GitHub Terraform role."
  default     = true
}
