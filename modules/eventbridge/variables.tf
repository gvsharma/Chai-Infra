variable "rule_name" {
  description = "Name of the EventBridge schedule rule."
  type        = string
}

variable "schedule_expression" {
  description = "EventBridge schedule expression (rate or cron)."
  type        = string
}

variable "lambda_function_arn" {
  description = "ARN of the Lambda function to invoke."
  type        = string
}

variable "lambda_function_name" {
  description = "Name of the Lambda function to invoke."
  type        = string
}

variable "description" {
  description = "Description of the schedule rule."
  type        = string
  default     = "CHAI agent schedule"
}

variable "enabled" {
  description = "Whether the schedule rule is enabled."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags applied to EventBridge resources."
  type        = map(string)
  default     = {}
}
