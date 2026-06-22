locals {
  name_prefix = "chai-${var.environment}"

  common_tags = {
    Project     = "chai"
    ManagedBy   = "Terraform"
    Environment = var.environment
  }

  agents = var.agents
}

module "chai_data" {
  source = "../../modules/s3"

  bucket_name = var.data_bucket_name
  tags = merge(local.common_tags, {
    Name    = "chai-data"
    Purpose = "agent-state-and-media"
  })
}

module "agent_log_groups" {
  source   = "../../modules/cloudwatch"
  for_each = local.agents

  log_group_name    = "/aws/lambda/${each.key}"
  retention_in_days = 14
  tags = merge(local.common_tags, {
    Agent = each.key
  })
}

module "lambda_iam" {
  source = "../../modules/iam"

  role_name      = var.lambda_role_name
  bucket_arn     = module.chai_data.bucket_arn
  log_group_arns = [for agent in module.agent_log_groups : agent.log_group_arn]
  tags = merge(local.common_tags, {
    Name = var.lambda_role_name
  })
}

module "agents_lambda" {
  source   = "../../modules/lambda"
  for_each = local.agents

  function_name = each.key
  role_arn      = module.lambda_iam.role_arn
  memory_size   = each.value.memory_size
  timeout       = each.value.timeout
  log_group_name = module.agent_log_groups[each.key].log_group_name

  environment_variables = merge(
    {
      CHAI_DATA_BUCKET = module.chai_data.bucket_name
      CHAI_ENVIRONMENT = var.environment
      AGENT_NAME       = each.key
    },
    each.value.environment_variables
  )

  source_path = each.value.source_path

  tags = merge(local.common_tags, {
    Agent = each.key
  })

  depends_on = [
    module.lambda_iam,
    module.agent_log_groups,
  ]
}

module "agents_schedule" {
  source   = "../../modules/eventbridge"
  for_each = local.agents

  rule_name            = "${each.key}-schedule"
  schedule_expression  = each.value.schedule_expression
  description          = each.value.description
  enabled              = each.value.enabled
  lambda_function_arn  = module.agents_lambda[each.key].function_arn
  lambda_function_name = module.agents_lambda[each.key].function_name

  tags = merge(local.common_tags, {
    Agent = each.key
  })

  depends_on = [module.agents_lambda]
}
