# GitHub Actions — CHAI CI/CD

## Overview

| Repository | Workflow | Purpose |
|------------|----------|---------|
| **Chai-Infra** | `terraform.yml` | Terraform plan/apply for AWS infrastructure |
| **Chai** | `ci.yml` | Run pytest on pull requests and pushes |
| **Chai** | `deploy-lambda.yml` | Package and deploy agent Lambda code |

Authentication uses **GitHub OIDC** (no long-lived AWS access keys). The shared AWS account `085863558134` already has a GitHub OIDC provider from Gamya/KrishiFarms bootstrap — CHAI sets `create_github_oidc_provider = false`.

## One-time AWS bootstrap

**Prerequisite:** `ChaiGitHubTerraformRole` must exist in AWS before the Terraform workflow can run. The workflow was merged in PR #1, but bootstrap must be (re-)applied locally if the role was not created yet.

Apply bootstrap with GitHub Actions enabled (creates `ChaiGitHubTerraformRole`):

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars if needed (github_repository must match this repo)
terraform init
terraform apply
```

Or run `./scripts/bootstrap-github-oidc.sh` from the repo root.

Save `github_terraform_role_arn` from outputs and set it as the `AWS_ROLE_ARN` repository variable (the workflow falls back to the default ARN if unset).

## Chai-Infra repository setup

| Setting | Type | Value |
|---------|------|-------|
| `AWS_ROLE_ARN` | Variable (or secret) | `arn:aws:iam::085863558134:role/ChaiGitHubTerraformRole` |
| `development` | Environment | Required reviewers for Terraform apply |

### Terraform workflow triggers

- **Pull request → main** (`.tf`, `.tfvars`, workflow): plan only
- **Push → main**: plan + apply (with `development` environment approval)
- **Manual**: Actions → Terraform → Run workflow (`apply` input)

Uses `environments/dev/ci.tfvars` for non-sensitive CI defaults.

## Chai app repository setup

After the first successful Terraform apply on Chai-Infra, copy values from the apply job summary or:

```bash
cd environments/dev
terraform output -json lambda_deploy_github_setup
```

| Setting | Type | Value |
|---------|------|-------|
| `AWS_LAMBDA_DEPLOY_ROLE_ARN` | Secret | From `lambda_deploy_github_setup.secret_AWS_LAMBDA_DEPLOY_ROLE_ARN` |
| `AWS_REGION` | Variable | `us-east-1` |
| `GMAIL_LAMBDA_FUNCTION_NAME` | Variable | `gmail-agent` |
| `development` | Environment | Optional approval gate for Lambda deploy |

### CI workflow (`ci.yml`)

Runs `pytest` on pull requests and pushes to `main`.

### Deploy workflow (`deploy-lambda.yml`)

- Runs tests, packages `gmail-agent` with `scripts/package-lambda.sh`, uploads zip to Lambda
- Triggers on push to `main` (agent paths) or manual dispatch
- Uses OIDC role scoped to `gvsharma/Chai` and `gmail-agent` function ARN

## Lambda packaging

`scripts/package-lambda.sh` builds a deployment zip with:

- `agents/gmail/` and `shared/` application code
- Dependencies from `requirements-lambda.txt` (installed for Python 3.12)

Handler: `agents.gmail.handler.handler`

## Secrets in Lambda

Do **not** commit API keys. Configure sensitive Lambda environment variables in AWS (Console, SSM, or Secrets Manager) outside CI:

- `OPENROUTER_API_KEY`
- `GMAIL_CREDENTIALS_JSON`

## Troubleshooting

| Issue | Resolution |
|-------|------------|
| OIDC `Not authorized to perform sts:AssumeRoleWithWebIdentity` | **Most common:** `ChaiGitHubTerraformRole` missing — run `cd bootstrap && terraform apply` (see `terraform.tfvars.example`). Also confirm repo name matches `github_repository` / `github_app_repository` in Terraform |
| Terraform state lock | Wait or force-unlock after confirming no other run is active |
| Lambda deploy `AccessDeniedException` | Re-apply infra so `ci_lambda_deploy` role includes the function ARN |
| Tests pass locally but fail in CI | Ensure `requirements-dev.txt` pins all test dependencies |

## Tags

All AWS resources created by these workflows inherit `Project = chai` from Terraform provider `default_tags`.
