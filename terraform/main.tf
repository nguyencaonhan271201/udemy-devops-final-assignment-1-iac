terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project = "Udemy DevOps Final Assignment 1"
    }
  }
}

module "networking" {
  source             = "./modules/networking"
  cidr_block         = var.cidr_block
  aws_region         = var.aws_region
  availability_zones = var.availability_zones
  public_subnet_ips  = var.public_subnet_ips
  private_subnet_ips = var.private_subnet_ips
}

module "security" {
  source = "./modules/security"
  vpc_id = module.networking.vpc_id
}

module "bastion" {
  source                     = "./modules/bastion"
  instance_type              = "t2.micro"
  aws_region                 = var.aws_region
  bastion_security_group_ids = [module.security.bastion_security_group_id]
  subnet_id                  = module.networking.public_subnet_ids[0]
}

module "database" {
  source                = "./modules/database"
  db_username           = var.db_username
  private_subnet_ids    = module.networking.private_subnet_ids
  db_security_group_ids = [module.security.database_security_group_id]
}

module "load_balance" {
  source                          = "./modules/load_balance"
  vpc_id                          = module.networking.vpc_id
  load_balance_security_group_ids = [module.security.public_security_group_id]
  public_subnet_ids               = module.networking.public_subnet_ids
}

module "ecs_cluster" {
  source                               = "./modules/ecs_cluster"
  frontend_ecr_image_url               = var.frontend_ecr_repo_url
  backend_ecr_image_url                = var.backend_ecr_repo_url
  alb_dns                              = "http://${module.load_balance.alb_dns}:80"
  private_subnet_ids                   = module.networking.private_subnet_ids
  ecs_security_group_ids               = [module.security.private_security_group_id]
  frontend_target_group_arn            = module.load_balance.frontend_target_group_arn
  backend_target_group_arn             = module.load_balance.backend_target_group_arn
  mongodb_connection_string_secret_arn = module.database.mongodb_connection_string_secret_arn
}
