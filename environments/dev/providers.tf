provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "chai"
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  }
}
