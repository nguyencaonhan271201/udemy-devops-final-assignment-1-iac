variable "vpc_id" {
  type     = string
  nullable = false
}

variable "load_balance_security_group_ids" {
  type     = list(string)
  nullable = false
}

variable "public_subnet_ids" {
  type     = list(string)
  nullable = false
}
