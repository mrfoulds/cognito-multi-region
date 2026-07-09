provider "aws" {
  alias  = "euw2"
  region = "eu-west-2"
}

provider "aws" {
  alias  = "euw1"
  region = "eu-west-1"
}

# Cognito custom domain ACM certificates must be in us-east-1.
provider "aws" {
  alias  = "use1"
  region = "us-east-1"
}
