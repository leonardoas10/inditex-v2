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

  # Uncomment and configure for team usage / remote state.
  # backend "s3" {
  #   bucket         = "newsnow-tfstate"
  #   key            = "dev/terraform.tfstate"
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
      environment = "dev"
    }
  }
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"

  default_tags {
    tags = {
      project     = var.project_name
      environment = "dev"
    }
  }
}

module "newsnow" {
  source = "../../modules/newsnow-stack"

  providers = {
    aws.us_east_1 = aws.us_east_1
  }

  project_name                   = var.project_name
  environment                    = "dev"
  tags                           = var.tags
  log_retention_in_days          = 30
  dynamodb_billing_mode          = "PAY_PER_REQUEST"
  dynamodb_replica_region        = null
  lambda_memory_size             = 512
  lambda_provisioned_concurrency = 0
  enable_api_gateway             = false
  static_site_tier               = "basic"
  static_site_enable_cloudfront  = true
  enable_cloudfront_edge         = false
  enable_waf                     = false
  enable_admin_cognito           = false
  api_cors_allowed_origins       = ["*"]
}
