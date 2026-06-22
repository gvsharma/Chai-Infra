variable "function_name" {
  description = "Name of the Lambda function."
  type        = string
}

variable "role_arn" {
  description = "IAM role ARN assumed by the Lambda function."
  type        = string
}

variable "memory_size" {
  description = "Lambda memory allocation in MB."
  type        = number
  default     = 128
}

variable "timeout" {
  description = "Lambda timeout in seconds."
  type        = number
  default     = 60
}

variable "environment_variables" {
  description = "Environment variables passed to the Lambda function."
  type        = map(string)
  default     = {}
}

variable "runtime" {
  description = "Lambda runtime identifier."
  type        = string
  default     = "python3.12"
}

variable "handler" {
  description = "Lambda handler entrypoint."
  type        = string
  default     = "handler.handler"
}

variable "source_path" {
  description = "Path to the Lambda source file packaged into the deployment artifact."
  type        = string
  default     = null
}

variable "log_group_name" {
  description = "CloudWatch log group name for the function."
  type        = string
}

variable "create_log_group" {
  description = "Whether to create the CloudWatch log group in this module."
  type        = bool
  default     = false
}

variable "log_retention_in_days" {
  description = "Retention period when this module creates the log group."
  type        = number
  default     = 14
}

variable "tags" {
  description = "Additional tags applied to the Lambda function."
  type        = map(string)
  default     = {}
}
