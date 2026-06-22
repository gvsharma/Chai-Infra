provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project    = "CHAI"
      ManagedBy  = "Terraform"
      Environment = var.environment
    }
  }
}
