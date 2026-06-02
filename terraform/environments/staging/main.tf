terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }

  # backend "s3" {
  #   bucket         = "newsnow-tfstate"
  #   key            = "staging/terraform.tfstate"
  #   region         = "eu-west-1"
  #   dynamodb_table = "newsnow-tfstate-lock"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      project     = var.project_name
      environment = "staging"
    }
  }
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"

  default_tags {
    tags = {
      project     = var.project_name
      environment = "staging"
    }
  }
}

module "newsnow" {
  source = "../../modules/newsnow-stack"

  providers = {
    aws.us_east_1 = aws.us_east_1
  }

  project_name                    = var.project_name
  environment                     = "staging"
  tags                            = var.tags
  log_retention_in_days           = 60
  dynamodb_billing_mode           = "PAY_PER_REQUEST"
  dynamodb_replica_region         = null
  dynamodb_point_in_time_recovery = true
  lambda_memory_size              = 1024
  lambda_provisioned_concurrency  = 1
  enable_api_gateway              = true
  api_gateway_type                = "HTTP"
  static_site_tier                = "standard"
  static_site_enable_cloudfront   = true
  enable_cloudfront_edge          = true
  enable_waf                      = true
  enable_admin_cognito        = true
  admin_cognito_callback_urls = var.admin_cognito_callback_urls
  api_cors_allowed_origins        = var.api_cors_allowed_origins
}
