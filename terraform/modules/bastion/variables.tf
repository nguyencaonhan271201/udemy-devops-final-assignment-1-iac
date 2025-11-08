variable "instance_type" {
  type        = string
  description = "Type of the EC2 instance to launch"
  default     = "t2.micro"
}

variable "aws_region" {
  type    = string
  default = "ap-southeast-1"
}

variable "bastion_security_group_ids" {
  type     = list(string)
  nullable = false
}

variable "subnet_id" {
  type     = string
  nullable = false
}

variable "amis" {
  type = map(any)
  default = {
    "ap-southeast-1" : "ami-0609186b60570e9c9" // Amazon Linux 2023 (kernel-6.1)
  }
}
