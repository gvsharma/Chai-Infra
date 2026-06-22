variable "aws_region" {
  description = "AWS region for CHAI infrastructure."
  type        = string
  default     = "us-east-1"
}

variable "aws_account_id" {
  description = "Expected AWS account ID (safety check)."
  type        = string
  default     = "085863558134"
}

variable "enable_lambda_github_deploy" {
  description = "Provision GitHub OIDC IAM role for Lambda code deploy from chai-app."
  type        = bool
  default     = true
}

variable "github_app_repository" {
  description = "GitHub app repository allowed to deploy Lambda code (org/repo)."
  type        = string
  default     = "gvsharma/Chai"
}

variable "create_github_oidc_provider" {
  description = "Create GitHub OIDC provider (false if already exists in the account)."
  type        = bool
  default     = false
}

variable "lambda_deploy_function_names" {
  description = "Agent Lambda function names GitHub Actions may update."
  type        = list(string)
  default     = ["gmail-agent"]
}

variable "lambda_deploy_allowed_ref_subjects" {
  description = "Optional GitHub OIDC sub claim patterns (e.g. branch refs)."
  type        = list(string)
  default     = []
}

variable "environment" {
  description = "Environment name (e.g. dev, prod)."
  type        = string
  default     = "dev"
}

variable "data_bucket_name" {
  description = "Globally unique name for the chai-data S3 bucket."
  type        = string
}

variable "lambda_role_name" {
  description = "Name of the shared Lambda execution IAM role."
  type        = string
  default     = "chai-lambda-role"
}

variable "agents" {
  description = "Map of CHAI agents to deploy. Add new agents here without changing modules."
  type = map(object({
    schedule_expression   = string
    memory_size           = optional(number, 128)
    timeout               = optional(number, 60)
    environment_variables = optional(map(string), {})
    description           = optional(string, "CHAI agent schedule")
    enabled               = optional(bool, true)
    source_path           = optional(string)
  }))
}
