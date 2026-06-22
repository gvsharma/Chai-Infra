#!/usr/bin/env bash
# Create or update ChaiGitHubTerraformRole for GitHub Actions OIDC (Project=chai).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BOOTSTRAP="${ROOT}/bootstrap"

cd "$BOOTSTRAP"

if [[ ! -f terraform.tfvars ]]; then
  echo "Creating bootstrap/terraform.tfvars from terraform.tfvars.example..."
  cp terraform.tfvars.example terraform.tfvars
  echo "Review bootstrap/terraform.tfvars (especially github_repository), then re-run."
fi

terraform init -input=false
terraform apply -input=false

echo ""
echo "GitHub variable AWS_ROLE_ARN:"
terraform output -raw github_terraform_role_arn
echo ""
