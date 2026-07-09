terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    acl          = "bucket-owner-full-control"
    bucket       = "lhv-terraform-remote"
    encrypt      = true
    key          = "sandbox/service/${var.service}/terraform.tfstate"
    region       = "eu-west-2"
    use_lockfile = true
  }
}
