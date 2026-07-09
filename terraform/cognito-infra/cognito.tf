resource "aws_cognito_user_pool" "primary" {
  provider = aws.euw2

  name = var.service

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  # MRR requires Essentials or Plus. Some AWS provider versions support
  # user_pool_tier; if your provider does not, set this in the console after apply.
  # user_pool_tier = "ESSENTIALS"

  deletion_protection = "INACTIVE"

  admin_create_user_config {
    allow_admin_create_user_only = !var.enable_self_signup

    invite_message_template {
      email_subject = "Your ${var.service} demo account"
      email_message = "Your username is {username} and temporary password is {####}."
      sms_message   = "Your username is {username} and temporary password is {####}."
    }
  }

  password_policy {
    minimum_length                   = 12
    require_lowercase                = true
    require_numbers                  = true
    require_symbols                  = true
    require_uppercase                = true
    temporary_password_validity_days = var.temporary_password_validity_days
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  verification_message_template {
    default_email_option = "CONFIRM_WITH_CODE"
  }

  mfa_configuration = "OFF"

  schema {
    name                = "email"
    attribute_data_type = "String"
    required            = true
    mutable             = true

    string_attribute_constraints {
      min_length = 5
      max_length = 2048
    }
  }

  tags = local.common_tags

  lifecycle {
    ignore_changes = [
      # Note: MRR setup via Console/CLI may add properties not yet represented in Terraform.
      tags
    ]
  }
}

resource "aws_cognito_user_pool_client" "static_demo" {
  provider = aws.euw2

  name         = "static-html-pkce-demo"
  user_pool_id = aws_cognito_user_pool.primary.id

  generate_secret = false

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["openid", "email", "profile"]
  supported_identity_providers         = ["COGNITO"]

  callback_urls = local.callback_urls
  logout_urls   = local.callback_urls

  access_token_validity  = 1
  id_token_validity      = 1
  refresh_token_validity = 1

  token_validity_units {
    access_token  = "hours"
    id_token      = "hours"
    refresh_token = "days"
  }

  prevent_user_existence_errors = "ENABLED"

  explicit_auth_flows = [
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_SRP_AUTH",
    "ALLOW_USER_PASSWORD_AUTH"
  ]
}

resource "aws_cognito_user_pool_domain" "auth" {
  provider = aws.euw2

  domain          = local.auth_domain
  certificate_arn = aws_acm_certificate_validation.auth.certificate_arn
  user_pool_id    = aws_cognito_user_pool.primary.id

  managed_login_version = 2

  depends_on = [
    aws_acm_certificate_validation.auth,
    #    aws_route53_record.cognito_parent_a_record
  ]
}


