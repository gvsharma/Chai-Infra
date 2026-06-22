# chai-infra

[![Repository](https://img.shields.io/badge/GitHub-gvsharma%2FChai--Infra-blue)](https://github.com/gvsharma/Chai-Infra)

Reusable Terraform platform for **CHAI** (Cognitive Hub for Automation & Intelligence) — a minimal-cost AWS foundation for personal AI agents.

## Repository layout

```
chai-infra/
├── bootstrap/          # One-time remote state backend (S3 + DynamoDB)
├── environments/
│   └── dev/            # Primary environment wiring modules + agents
├── modules/
│   ├── cloudwatch/     # Log groups with retention
│   ├── eventbridge/    # Scheduled Lambda triggers
│   ├── iam/            # Least-privilege Lambda role
│   ├── lambda/         # Reusable Python 3.12 functions
│   └── s3/             # Versioned, encrypted data bucket
└── DEPLOYMENT.md       # Step-by-step deployment guide
```

## Quick start

1. Deploy bootstrap (local state): `cd bootstrap && terraform init && terraform apply`
2. Configure `environments/dev/versions.tf` backend bucket name from bootstrap outputs
3. Deploy environment: `cd environments/dev && terraform init && terraform apply`

See [DEPLOYMENT.md](./DEPLOYMENT.md) for full instructions, cost notes, and architecture.

## Adding a new agent

Add an entry to `agents` in `environments/dev/terraform.tfvars`:

```hcl
farm-market-agent = {
  schedule_expression = "rate(1 day)"
  memory_size         = 128
  timeout             = 60
  description         = "Farm market price alerts"
  environment_variables = {
    AGENT_TYPE = "farm-market"
  }
}
```

Run `terraform apply`. No module or infrastructure redesign required.

## Cost target

Designed for AWS Free Tier and low-frequency schedules. Expected idle cost: **under $1/month**.

## Tags

All resources are tagged:

- `Project = chai`
- `ManagedBy = Terraform`

## CI/CD

GitHub Actions workflows deploy infrastructure and wire OIDC roles for the [Chai](https://github.com/gvsharma/Chai) app repo. See [docs/GITHUB_ACTIONS.md](./docs/GITHUB_ACTIONS.md) for setup.
