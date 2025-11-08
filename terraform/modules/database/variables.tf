variable "db_username" {
  type        = string
  description = "Admin Username for the database"
  nullable    = false
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "The Private Subnets where MongoDB is deployed"
  nullable    = false
}

variable "db_security_group_ids" {
  type        = list(string)
  description = "The Security Group IDs apply for database"
  nullable    = false
}
