variable "aws_region" {
  description = "AWS region for CHAI infrastructure."
  type        = string
  default     = "us-east-1"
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
