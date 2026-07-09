# Route 53 record for the Cognito custom auth domain.
# Cognito custom domains are fronted by CloudFront, so use the CloudFront hosted zone ID.
resource "aws_route53_record" "auth_domain" {
  provider = aws.use1

  zone_id = data.aws_route53_zone.zone.zone_id
  name    = local.auth_domain
  type    = "A"

  alias {
    name                   = aws_cognito_user_pool_domain.auth.cloudfront_distribution
    zone_id                = "Z2FDTNDATAQYW2"
    evaluate_target_health = false
  }
}