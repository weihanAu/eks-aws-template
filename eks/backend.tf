terraform{
  required_version = ">= 1.9.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.49.0"
    }
  }

  # Configure the S3 backend for Terraform state storage and use DynamoDB for state locking to prevent concurrent modifications.
  backend "s3" {
    bucket         = "dev-terraform-state-eks"
    key            = "eks/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true 
    use_lockfile   = true
  }

}

provider "aws" {
  region = var.aws_region
}