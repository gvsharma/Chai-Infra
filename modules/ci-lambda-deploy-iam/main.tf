locals {
  github_oidc_url = "https://token.actions.githubusercontent.com"
  repo_subject    = "repo:${var.github_repository}:*"
  oidc_subjects   = distinct(concat([local.repo_subject], var.allowed_ref_subjects))
}

resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 1 : 0

  url             = local.github_oidc_url
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [var.github_oidc_thumbprint]

  tags = var.tags
}

data "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 0 : 1

  url = local.github_oidc_url
}

locals {
  oidc_provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.github[0].arn
}

data "aws_iam_policy_document" "github_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }

    actions = ["sts:AssumeRoleWithWebIdentity"]

    condition {
      test     = "StringEquals"
      variable = "${replace(local.github_oidc_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "${replace(local.github_oidc_url, "https://", "")}:sub"
      values   = local.oidc_subjects
    }
  }
}

resource "aws_iam_role" "github_lambda_deploy" {
  name_prefix        = "${var.name_prefix}-gh-lambda-deploy-"
  assume_role_policy = data.aws_iam_policy_document.github_assume_role.json

  tags = merge(var.tags, {
    Name    = "${var.name_prefix}-github-lambda-deploy"
    Purpose = "github-actions-lambda-deploy"
  })
}

data "aws_iam_policy_document" "lambda_deploy" {
  statement {
    sid    = "UpdateLambdaCode"
    effect = "Allow"
    actions = [
      "lambda:UpdateFunctionCode",
      "lambda:GetFunction",
      "lambda:GetFunctionConfiguration",
      "lambda:UpdateFunctionConfiguration",
      "lambda:PublishVersion",
    ]
    resources = var.lambda_function_arns
  }
}

resource "aws_iam_role_policy" "lambda_deploy" {
  name_prefix = "${var.name_prefix}-gh-lambda-deploy-"
  role        = aws_iam_role.github_lambda_deploy.id
  policy      = data.aws_iam_policy_document.lambda_deploy.json
}
