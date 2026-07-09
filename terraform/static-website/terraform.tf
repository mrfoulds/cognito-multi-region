terraform {
  required_version = "~> 1.1"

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
    key          = "sandbox/service/${var.service}/static-website/terraform.tfstate"
    region       = "eu-west-2"
    use_lockfile = true
  }
}
