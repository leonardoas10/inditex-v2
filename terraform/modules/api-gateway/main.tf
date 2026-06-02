# HTTP API (staging / consumption-style)
resource "aws_apigatewayv2_api" "http" {
  count = var.api_type == "HTTP" ? 1 : 0

  name          = var.name
  protocol_type = "HTTP"
  tags          = var.tags

  cors_configuration {
    allow_credentials = false
    allow_headers     = ["*"]
    allow_methods     = ["*"]
    allow_origins     = var.cors_allowed_origins
    max_age           = 86400
  }
}

resource "aws_apigatewayv2_integration" "http" {
  count = var.api_type == "HTTP" ? 1 : 0

  api_id                 = aws_apigatewayv2_api.http[0].id
  integration_type       = "AWS_PROXY"
  integration_uri        = var.lambda_invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "proxy" {
  count = var.api_type == "HTTP" ? 1 : 0

  api_id    = aws_apigatewayv2_api.http[0].id
  route_key = "ANY /{proxy+}"
  target    = "integrations/${aws_apigatewayv2_integration.http[0].id}"
}

resource "aws_apigatewayv2_route" "root" {
  count = var.api_type == "HTTP" ? 1 : 0

  api_id    = aws_apigatewayv2_api.http[0].id
  route_key = "ANY /"
  target    = "integrations/${aws_apigatewayv2_integration.http[0].id}"
}

resource "aws_apigatewayv2_stage" "http" {
  count = var.api_type == "HTTP" ? 1 : 0

  api_id      = aws_apigatewayv2_api.http[0].id
  name        = var.stage_name
  auto_deploy = true
  tags        = var.tags

  default_route_settings {
    throttling_burst_limit = var.throttle_burst_limit
    throttling_rate_limit  = var.throttle_rate_limit
  }
}

resource "aws_lambda_permission" "http" {
  count = var.api_type == "HTTP" ? 1 : 0

  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http[0].execution_arn}/*/*"
}

# REST API (prod / Standard APIM equivalent with optional cache)
resource "aws_api_gateway_rest_api" "rest" {
  count = var.api_type == "REST" ? 1 : 0

  name        = var.name
  description = "NewsNow REST API"
  tags        = var.tags

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

resource "aws_api_gateway_resource" "proxy" {
  count = var.api_type == "REST" ? 1 : 0

  rest_api_id = aws_api_gateway_rest_api.rest[0].id
  parent_id   = aws_api_gateway_rest_api.rest[0].root_resource_id
  path_part   = "{proxy+}"
}

resource "aws_api_gateway_method" "proxy" {
  count = var.api_type == "REST" ? 1 : 0

  rest_api_id   = aws_api_gateway_rest_api.rest[0].id
  resource_id   = aws_api_gateway_resource.proxy[0].id
  http_method   = "ANY"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "proxy" {
  count = var.api_type == "REST" ? 1 : 0

  rest_api_id             = aws_api_gateway_rest_api.rest[0].id
  resource_id             = aws_api_gateway_resource.proxy[0].id
  http_method             = aws_api_gateway_method.proxy[0].http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = var.lambda_invoke_arn
}

resource "aws_api_gateway_method" "root" {
  count = var.api_type == "REST" ? 1 : 0

  rest_api_id   = aws_api_gateway_rest_api.rest[0].id
  resource_id   = aws_api_gateway_rest_api.rest[0].root_resource_id
  http_method   = "ANY"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "root" {
  count = var.api_type == "REST" ? 1 : 0

  rest_api_id             = aws_api_gateway_rest_api.rest[0].id
  resource_id             = aws_api_gateway_method.root[0].resource_id
  http_method             = aws_api_gateway_method.root[0].http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = var.lambda_invoke_arn
}

resource "aws_api_gateway_deployment" "rest" {
  count = var.api_type == "REST" ? 1 : 0

  rest_api_id = aws_api_gateway_rest_api.rest[0].id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.proxy[0].id,
      aws_api_gateway_method.proxy[0].id,
      aws_api_gateway_integration.proxy[0].id,
      aws_api_gateway_method.root[0].id,
      aws_api_gateway_integration.root[0].id,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    aws_api_gateway_integration.proxy,
    aws_api_gateway_integration.root,
  ]
}

resource "aws_api_gateway_stage" "rest" {
  count = var.api_type == "REST" ? 1 : 0

  deployment_id = aws_api_gateway_deployment.rest[0].id
  rest_api_id   = aws_api_gateway_rest_api.rest[0].id
  stage_name    = var.stage_name
  tags          = var.tags

  cache_cluster_enabled = var.enable_stage_cache
  cache_cluster_size    = var.enable_stage_cache ? var.cache_cluster_size : null
}

resource "aws_api_gateway_method_settings" "rest" {
  count = var.api_type == "REST" ? 1 : 0

  rest_api_id = aws_api_gateway_rest_api.rest[0].id
  stage_name  = aws_api_gateway_stage.rest[0].stage_name
  method_path = "*/*"

  settings {
    metrics_enabled    = true
    logging_level      = "INFO"
    data_trace_enabled = false
    throttling_burst_limit = var.throttle_burst_limit
    throttling_rate_limit  = var.throttle_rate_limit
    caching_enabled        = var.enable_stage_cache
  }
}

resource "aws_lambda_permission" "rest" {
  count = var.api_type == "REST" ? 1 : 0

  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.rest[0].execution_arn}/*/*"
}

resource "aws_wafv2_web_acl_association" "api" {
  count = var.waf_web_acl_arn != null ? 1 : 0

  resource_arn = var.api_type == "HTTP" ? aws_apigatewayv2_stage.http[0].arn : aws_api_gateway_stage.rest[0].arn
  web_acl_arn  = var.waf_web_acl_arn
}
