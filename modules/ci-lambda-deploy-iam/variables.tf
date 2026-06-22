variable "name_prefix" {
  type        = string
  description = "Prefix for IAM resource names."
}

variable "github_repository" {
  type        = string
  description = "GitHub app repository allowed to deploy Lambda code (org/repo)."
}

variable "lambda_function_arns" {
  type        = list(string)
  description = "Lambda function ARNs this role may update."
}

variable "create_oidc_provider" {
  type        = bool
  description = "Create the GitHub OIDC provider (set false if it already exists)."
  default     = false
}

variable "github_oidc_thumbprint" {
  type        = string
  description = "GitHub Actions OIDC TLS thumbprint."
  default     = "6938fd4d98bab03fa91895be9a8269eb296c0d62"
}

variable "allowed_ref_subjects" {
  type        = list(string)
  description = "Additional GitHub OIDC sub claim patterns (e.g. branch refs)."
  default     = []
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to IAM resources."
  default     = {}
}
