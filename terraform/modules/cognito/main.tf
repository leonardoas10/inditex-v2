data "aws_region" "current" {}

locals {
  callback_urls = distinct(var.callback_urls)
  logout_urls   = distinct(concat(var.logout_urls, local.callback_urls))
  primary_callback_url = try(
    [for url in local.callback_urls : url if !startswith(url, "http://localhost")][0],
    local.callback_urls[0]
  )
}

resource "aws_cognito_user_pool" "admin" {
  name = "${var.name_prefix}-admins"

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  password_policy {
    minimum_length                   = 12
    require_lowercase                = true
    require_numbers                  = true
    require_symbols                  = true
    require_uppercase                = true
    temporary_password_validity_days = 7
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  admin_create_user_config {
    allow_admin_create_user_only = true
  }

  tags = var.tags
}

resource "aws_cognito_user_pool_client" "admin" {
  name         = "${var.name_prefix}-admin-spa"
  user_pool_id = aws_cognito_user_pool.admin.id

  generate_secret                               = false
  enable_token_revocation                       = true
  enable_propagate_additional_user_context_data = false

  allowed_oauth_flows                  = ["code"]
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_scopes                 = ["openid", "email", "profile"]
  supported_identity_providers         = ["COGNITO"]

  callback_urls = local.callback_urls
  logout_urls   = local.logout_urls

  explicit_auth_flows = [
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_SRP_AUTH",
  ]

  access_token_validity  = 60
  id_token_validity      = 60
  refresh_token_validity = 30

  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }
}

resource "aws_cognito_user_pool_domain" "admin" {
  domain       = var.domain_prefix
  user_pool_id = aws_cognito_user_pool.admin.id
}
