locals {
  prefix = "${var.project_name}-${var.environment}"
  tags = merge(
    {
      project     = var.project_name
      environment = var.environment
      managed_by  = "terraform"
    },
    var.tags
  )

  cloudfront_price_class = var.static_site_tier == "standard" ? "PriceClass_200" : "PriceClass_100"
  bucket_suffix          = replace(local.prefix, "-", "")

  admin_cognito_domain_prefix = coalesce(var.admin_cognito_domain_prefix, "${local.bucket_suffix}-admin-auth")
  admin_cognito_callback_urls = distinct(concat(
    ["http://localhost:5173"],
    var.admin_cognito_callback_urls,
  ))
  cloudfront_waf_arn = var.enable_waf ? module.waf_cloudfront[0].web_acl_arn : null
  regional_waf_arn   = var.enable_waf && var.enable_api_gateway ? module.waf_regional[0].web_acl_arn : null
}

module "waf_cloudfront" {
  count = var.enable_waf ? 1 : 0

  providers = {
    aws = aws.us_east_1
  }

  source     = "../waf"
  name       = "${local.prefix}-cf-waf"
  scope      = "CLOUDFRONT"
  rate_limit = var.waf_rate_limit
  tags       = local.tags
}

module "waf_regional" {
  count = var.enable_waf && var.enable_api_gateway ? 1 : 0

  source     = "../waf"
  name       = "${local.prefix}-api-waf"
  scope      = "REGIONAL"
  rate_limit = var.waf_rate_limit
  tags       = local.tags
}

module "monitoring" {
  source = "../monitoring"

  log_group_prefix  = "${local.prefix}-api"
  retention_in_days = var.log_retention_in_days
  tags              = local.tags
}

module "dynamodb" {
  source = "../dynamodb"

  table_name                   = "${local.prefix}-articles"
  billing_mode                 = var.dynamodb_billing_mode
  read_capacity                = var.dynamodb_read_capacity
  write_capacity               = var.dynamodb_write_capacity
  enable_autoscaling           = var.dynamodb_enable_autoscaling
  autoscale_max_read_capacity  = var.dynamodb_autoscale_max_read_capacity
  autoscale_max_write_capacity = var.dynamodb_autoscale_max_write_capacity
  replica_region               = var.dynamodb_replica_region
  point_in_time_recovery       = var.dynamodb_point_in_time_recovery
  tags                         = local.tags
}

module "api" {
  source = "../lambda-api"

  function_name           = "${local.prefix}-api"
  memory_size             = var.lambda_memory_size
  provisioned_concurrency = var.lambda_provisioned_concurrency
  node_env                = var.api_node_env
  cors_allowed_origins    = var.api_cors_allowed_origins
  dynamodb_table_name     = module.dynamodb.table_name
  dynamodb_table_arn      = module.dynamodb.table_arn
  log_retention_in_days   = var.log_retention_in_days
  tags                    = local.tags
}

module "api_gateway" {
  count  = var.enable_api_gateway ? 1 : 0
  source = "../api-gateway"

  name                  = "${local.prefix}-apigw"
  api_type              = var.api_gateway_type
  lambda_function_name  = module.api.function_name
  lambda_invoke_arn     = module.api.invoke_arn
  cors_allowed_origins  = var.api_cors_allowed_origins
  enable_stage_cache    = var.api_gateway_enable_cache
  waf_web_acl_arn       = local.regional_waf_arn
  tags                  = local.tags
}

module "admin_cognito" {
  count  = var.enable_admin_cognito ? 1 : 0
  source = "../cognito"

  name_prefix   = "${local.prefix}-admin"
  domain_prefix = local.admin_cognito_domain_prefix
  callback_urls = local.admin_cognito_callback_urls
  logout_urls   = local.admin_cognito_callback_urls
  tags          = local.tags
}

module "public_web" {
  source = "../static-site"

  name                   = "${local.prefix}-web-public"
  bucket_name            = substr("${local.bucket_suffix}-public", 0, 63)
  enable_cloudfront      = var.static_site_enable_cloudfront
  cloudfront_price_class = local.cloudfront_price_class
  web_acl_arn            = local.cloudfront_waf_arn
  tags                   = local.tags
}

module "admin_web" {
  source = "../static-site"

  name                      = "${local.prefix}-web-admin"
  bucket_name               = substr("${local.bucket_suffix}-admin", 0, 63)
  enable_cloudfront         = var.static_site_enable_cloudfront
  cloudfront_price_class    = local.cloudfront_price_class
  web_acl_arn            = local.cloudfront_waf_arn
  tags                   = local.tags
}

module "cloudfront_edge" {
  count  = var.enable_cloudfront_edge ? 1 : 0
  source = "../cloudfront-edge"

  name            = "${local.prefix}-edge"
  origin_hostname = module.public_web.origin_hostname
  price_class     = var.static_site_tier == "standard" ? "PriceClass_All" : "PriceClass_200"
  web_acl_arn     = local.cloudfront_waf_arn
  tags            = local.tags
}

locals {
  api_public_url = var.enable_api_gateway ? module.api_gateway[0].api_url : module.api.function_url
}
