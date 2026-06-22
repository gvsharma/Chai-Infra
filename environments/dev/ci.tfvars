# Non-sensitive defaults for GitHub Actions — DEV ONLY
# Same AWS account as Gamya Couture / KrishiFarms: 085863558134

aws_region     = "us-east-1"
aws_account_id = "085863558134"
environment    = "dev"

data_bucket_name = "chai-data-085863558134"

enable_lambda_github_deploy = true
github_app_repository       = "gvsharma/Chai"
create_github_oidc_provider = false

lambda_deploy_function_names = ["gmail-agent"]

agents = {
  gmail-agent = {
    schedule_expression = "rate(1 hour)"
    memory_size         = 128
    timeout             = 120
    description         = "Gmail summarization agent"
    environment_variables = {
      AGENT_TYPE = "gmail"
    }
  }

  photo-agent = {
    schedule_expression = "rate(6 hours)"
    memory_size         = 256
    timeout             = 300
    description         = "Google Photos backup agent"
    environment_variables = {
      AGENT_TYPE = "photos"
    }
  }

  weather-agent = {
    schedule_expression = "rate(1 day)"
    memory_size         = 128
    timeout             = 60
    description         = "Weather notification agent"
    environment_variables = {
      AGENT_TYPE = "weather"
    }
  }
}
