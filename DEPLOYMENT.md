# CHAI Infrastructure Deployment Guide

This guide walks through deploying the CHAI (Cognitive Hub for Automation & Intelligence) AWS platform from scratch.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.9
- AWS CLI configured (`aws configure` or environment credentials)
- An AWS account with permissions to create S3, DynamoDB, IAM, Lambda, EventBridge, and CloudWatch

## Architecture

```mermaid
flowchart TB
    subgraph Bootstrap["Bootstrap (one-time, local state)"]
        TFState["S3: terraform state bucket"]
        TFLock["DynamoDB: state lock table"]
    end

    subgraph CHAI["environments/dev (remote state)"]
        DataBucket["S3: chai-data<br/>versioning · encryption · lifecycle"]
        IAMRole["IAM Role: chai-lambda-role<br/>S3 R/W · CloudWatch Logs"]
        
        subgraph Agents["Agents (for_each)"]
            Gmail["gmail-agent<br/>rate(1 hour)"]
            Photo["photo-agent<br/>rate(6 hours)"]
            Weather["weather-agent<br/>rate(1 day)"]
        end

        EB["EventBridge Rules"]
        CW["CloudWatch Log Groups<br/>14-day retention"]
    end

    TFState --> CHAI
    TFLock --> CHAI

    EB --> Gmail
    EB --> Photo
    EB --> Weather

    Gmail --> IAMRole
    Photo --> IAMRole
    Weather --> IAMRole

    Gmail --> DataBucket
    Photo --> DataBucket
    Weather --> DataBucket

    Gmail --> CW
    Photo --> CW
    Weather --> CW
```

### Component summary

| Component | Purpose | Cost note |
|-----------|---------|-----------|
| **S3 `chai-data`** | Agent state, Gmail/Photos sync, future docs/media | Pennies at personal scale; lifecycle limits version storage |
| **S3 state bucket** | Terraform remote state | Minimal storage |
| **DynamoDB lock table** | State locking | PAY_PER_REQUEST, free-tier friendly |
| **Lambda** | Agent runtimes (Python 3.12) | Free tier: 1M requests/mo |
| **EventBridge** | Low-frequency schedules | Free for default event buses |
| **CloudWatch Logs** | 14-day retention | Low volume for scheduled agents |
| **IAM** | Single shared least-privilege role | No charge |

## Deployment steps

### Step 1: Bootstrap remote state

Bootstrap creates the Terraform backend. It uses **local state** intentionally — this is a one-time setup.

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` (copy all fields from `terraform.tfvars.example`):

```hcl
aws_region        = "us-east-1"
state_bucket_name = "chai-terraform-state-YOUR_ACCOUNT_ID"
lock_table_name   = "chai-terraform-locks"

# Required before GitHub Actions Terraform workflows can assume AWS via OIDC
enable_github_actions              = true
github_repository                  = "YOUR_ORG/Chai-Infra"
github_terraform_role_name         = "ChaiGitHubTerraformRole"
create_github_oidc_provider        = false
github_attach_administrator_access = true
```

> S3 bucket names must be globally unique. Replace `YOUR_ACCOUNT_ID` with your 12-digit AWS account ID.
>
> If bootstrap was applied before `bootstrap/github_actions.tf` existed, run `terraform apply` again so `ChaiGitHubTerraformRole` is created. Without that role, CI fails with `Not authorized to perform sts:AssumeRoleWithWebIdentity`.

```bash
terraform init
terraform plan
terraform apply
```

Save the outputs (especially `github_terraform_role_arn` for the `AWS_ROLE_ARN` GitHub variable):

```bash
terraform output
```

### Step 2: Configure environment backend

Edit `environments/dev/versions.tf` and replace the backend bucket placeholder:

```hcl
backend "s3" {
  bucket         = "chai-terraform-state-YOUR_ACCOUNT_ID"  # from bootstrap output
  key            = "dev/terraform.tfstate"
  region         = "us-east-1"
  dynamodb_table = "chai-terraform-locks"
  encrypt        = true
}
```

### Step 3: Configure environment variables

```bash
cd ../environments/dev
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars`:

```hcl
aws_region       = "us-east-1"
environment      = "dev"
data_bucket_name = "chai-data-YOUR_ACCOUNT_ID"

agents = {
  gmail-agent = {
    schedule_expression = "rate(1 hour)"
    ...
  }
  # add more agents here
}
```

### Step 4: Deploy CHAI infrastructure

```bash
terraform init
terraform plan
terraform apply
```

### Step 5: Verify outputs

```bash
terraform output
```

Expected outputs:

- `bucket_name` — chai-data S3 bucket
- `lambda_role_arn` — shared Lambda IAM role
- `eventbridge_rule_names` — map of agent → schedule rule name

## Adding a new agent

1. Add an entry to the `agents` map in `terraform.tfvars`
2. Run `terraform apply`

Example — Telegram notifications:

```hcl
telegram-agent = {
  schedule_expression = "rate(30 minutes)"
  memory_size         = 128
  timeout             = 30
  description         = "Telegram notification dispatcher"
  environment_variables = {
    AGENT_TYPE = "telegram"
  }
}
```

Example — Farm market alerts:

```hcl
farm-market-agent = {
  schedule_expression = "rate(1 day)"
  memory_size         = 128
  timeout             = 60
  description         = "Local farm market availability alerts"
  environment_variables = {
    AGENT_TYPE = "farm-market"
  }
}
```

Terraform will create:

- CloudWatch log group (`/aws/lambda/<agent-name>`)
- Lambda function with placeholder handler
- EventBridge schedule rule
- Lambda invoke permission

The shared IAM role is updated automatically to include the new log group.

## Replacing placeholder Lambda code

Each agent deploys with a minimal placeholder handler at `modules/lambda/placeholder/handler.py`. To use custom code per agent, extend the `agents` variable with `source_path` support or package functions externally and point the Lambda module at your artifact.

For production agents, replace the placeholder by:

1. Adding agent-specific source under `environments/dev/lambda/<agent>/handler.py`
2. Extending the agent object with `source_path` and passing it to `module.agents_lambda`

## Tagging

All AWS resources are tagged via provider `default_tags` and module-level merges:

| Tag | Value |
|-----|-------|
| `Project` | `chai` |
| `ManagedBy` | `Terraform` |
| `Environment` | `dev` (or target environment) |

Agent-specific resources also receive `Agent = <agent-name>`.

> **Note:** `aws lambda list-functions` does not return tags inline. Use `aws lambda list-tags --resource <function-arn>` to verify Lambda tags.

CHAI deploys to AWS account **085863558134** (shared with Gamya Couture / KrishiFarms) in **us-east-1** unless configured otherwise.

## IAM permissions (least privilege)

The shared `chai-lambda-role` grants:

| Service | Permissions |
|---------|-------------|
| **S3** | `GetObject`, `GetObjectVersion`, `PutObject`, `DeleteObject`, `ListBucket` on `chai-data` only |
| **CloudWatch Logs** | `CreateLogGroup`, `CreateLogStream`, `PutLogEvents` on agent log groups only |

No admin, IAM, or broad `*` resource permissions are granted.

## Cost optimization

Design choices for near-zero idle cost:

- **SSE-S3 (AES256)** instead of KMS CMKs
- **DynamoDB PAY_PER_REQUEST** for state locking
- **128–256 MB Lambda memory** defaults
- **Low-frequency EventBridge schedules** (hourly to daily)
- **14-day log retention** to cap CloudWatch storage
- **S3 lifecycle**: abort incomplete uploads after 7 days; expire noncurrent versions after 30 days
- **Single shared IAM role** instead of per-function roles

### Estimated monthly cost (idle + light use)

| Resource | Estimate |
|----------|----------|
| S3 storage (< 5 GB) | $0.00–0.12 |
| DynamoDB locks | $0.00 |
| Lambda (within free tier) | $0.00 |
| EventBridge schedules | $0.00 |
| CloudWatch Logs | $0.00–0.50 |
| **Total** | **< $1/month** |

## Destroying infrastructure

Destroy the environment first (keeps state backend):

```bash
cd environments/dev
terraform destroy
```

Destroy bootstrap only if you no longer need remote state:

```bash
cd bootstrap
terraform destroy
```

> The bootstrap state bucket has `prevent_destroy = true`. Remove that lifecycle block if you intentionally need to delete it.

## Troubleshooting

| Issue | Resolution |
|-------|------------|
| S3 bucket name already exists | Use a unique suffix (account ID works well) |
| Backend init fails | Confirm bootstrap applied and bucket/table names match `versions.tf` |
| Lambda has no logs | Ensure log groups were created before the function; re-apply |
| EventBridge not invoking Lambda | Check rule is `ENABLED` and Lambda permission exists |

## Security notes

- All S3 buckets block public access
- State and data buckets use server-side encryption
- Store secrets (API keys, Telegram tokens) in AWS SSM Parameter Store or Secrets Manager — not in Terraform variables committed to git
