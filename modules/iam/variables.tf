variable "role_name" {
  description = "Name of the IAM role for Lambda execution."
  type        = string
}

variable "bucket_arn" {
  description = "ARN of the S3 bucket the role may read and write."
  type        = string
}

variable "log_group_arns" {
  description = "CloudWatch log group ARNs the role may write to."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Additional tags applied to IAM resources."
  type        = map(string)
  default     = {}
}
