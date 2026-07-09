data "aws_caller_identity" "current" {
  provider = aws.euw2
}

data "aws_route53_zone" "zone" {
  name = "sandbox.lhv.com."
}