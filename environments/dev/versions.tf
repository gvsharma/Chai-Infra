terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = ">= 2.4"
    }
  }

  backend "s3" {
    bucket         = "chai-terraform-state-085863558134"
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "chai-terraform-locks"
    encrypt        = true
  }
}
