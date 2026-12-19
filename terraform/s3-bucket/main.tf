
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "employee_bucket" {
  bucket = "employee-management-devops-${data.aws_caller_identity.current.account_id}-ap-south-1"

  tags = {
    Name        = "Employee Management Storage"
    Environment = "Dev"
    Project     = "AWS-DevOps-Project"
  }
}

resource "aws_s3_bucket_public_access_block" "employee_bucket" {
  bucket = aws_s3_bucket.employee_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "employee_bucket" {
  bucket = aws_s3_bucket.employee_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
