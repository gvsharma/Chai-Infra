data "aws_caller_identity" "current" {}

locals {
  name_prefix = "chai-${var.environment}"

  common_tags = {
    Project     = "chai"
    ManagedBy   = "Terraform"
    Environment = var.environment
  }

  agents = var.agents

  lambda_deploy_function_arns = [
    for name in var.lambda_deploy_function_names :
    module.agents_lambda[name].function_arn
    if contains(keys(module.agents_lambda), name)
  ]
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

  function_name  = each.key
  role_arn       = module.lambda_iam.role_arn
  memory_size    = each.value.memory_size
  timeout        = each.value.timeout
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

module "ci_lambda_deploy" {
  count  = var.enable_lambda_github_deploy ? 1 : 0
  source = "../../modules/ci-lambda-deploy-iam"

  name_prefix          = local.name_prefix
  github_repository    = var.github_app_repository
  lambda_function_arns = local.lambda_deploy_function_arns
  create_oidc_provider = var.create_github_oidc_provider
  allowed_ref_subjects = var.lambda_deploy_allowed_ref_subjects

  tags = local.common_tags

  depends_on = [module.agents_lambda]
}
