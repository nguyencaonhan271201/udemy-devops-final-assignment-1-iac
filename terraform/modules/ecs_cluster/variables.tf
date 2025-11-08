variable "frontend_ecr_image_url" {
  type     = string
  nullable = false
}

variable "backend_ecr_image_url" {
  type     = string
  nullable = false
}

variable "alb_dns" {
  type     = string
  nullable = false
}

variable "aws_region" {
  type    = string
  default = "ap-southeast-1"
}

variable "private_subnet_ids" {
  type     = list(string)
  nullable = false
}

variable "ecs_security_group_ids" {
  type     = list(string)
  nullable = false
}

variable "frontend_target_group_arn" {
  type     = string
  nullable = false
}

variable "backend_target_group_arn" {
  type     = string
  nullable = false
}

variable "mongodb_connection_string_secret_arn" {
  type     = string
  nullable = false
}
