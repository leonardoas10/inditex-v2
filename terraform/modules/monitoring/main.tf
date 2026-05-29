resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.log_group_prefix}"
  retention_in_days = var.retention_in_days
  tags              = var.tags
}

resource "aws_xray_sampling_rule" "default" {
  rule_name      = "${var.log_group_prefix}-default"
  priority       = 9999
  version        = 1
  reservoir_size = 1
  fixed_rate     = var.xray_fixed_rate
  url_path       = "*"
  host           = "*"
  http_method    = "*"
  service_type   = "*"
  service_name   = "*"
  resource_arn   = "*"
}
