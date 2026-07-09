locals {
  root_domain_normalized = trimsuffix(var.root_domain, ".")
  auth_domain            = "${var.auth_subdomain}.${local.root_domain_normalized}"
  app_domain             = "${var.app_subdomain}.${local.root_domain_normalized}"

  common_tags = merge(
    {
      Project     = var.service
      Environment = var.environment
      ManagedBy   = "terraform"
      Purpose     = "cognito-mrr-poc"
    },
    var.tags
  )

  static_callback_url = "https://${local.app_domain}/cognito-mrr-static-demo.html"

  callback_urls = var.create_static_site ? [
    var.localhost_callback_url,
    local.static_callback_url
    ] : [
    var.localhost_callback_url
  ]
}
