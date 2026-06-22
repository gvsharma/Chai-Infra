variable "log_group_name" {
  description = "Name of the CloudWatch log group."
  type        = string
}

variable "retention_in_days" {
  description = "Number of days to retain log events."
  type        = number
  default     = 14
}

variable "tags" {
  description = "Additional tags applied to the log group."
  type        = map(string)
  default     = {}
}
