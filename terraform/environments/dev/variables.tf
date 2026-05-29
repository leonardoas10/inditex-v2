variable "aws_region" {
  description = "AWS region for all resources."
  type        = string
  default     = "eu-west-1"
}

variable "project_name" {
  description = "Project prefix for resource naming."
  type        = string
  default     = "newsnow"
}

variable "tags" {
  description = "Additional tags."
  type        = map(string)
  default     = {}
}
