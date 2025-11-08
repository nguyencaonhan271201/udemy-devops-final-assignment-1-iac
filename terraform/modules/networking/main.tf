module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.5.0"

  region = var.aws_region

  name = "Udemy DevOps Final Assignment 1"
  cidr = var.cidr_block

  azs             = var.availability_zones
  private_subnets = var.private_subnet_ips
  public_subnets  = var.public_subnet_ips

  enable_nat_gateway = true
  single_nat_gateway = true

  enable_vpn_gateway = false
}
