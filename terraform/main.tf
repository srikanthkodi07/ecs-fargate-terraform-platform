terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  name = "${var.project_name}-${var.environment}"
  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source             = "./modules/vpc"
  name               = local.name
  cidr_block         = var.vpc_cidr
  availability_zones = var.availability_zones
  enable_nat_gateway = var.enable_nat_gateway
  tags               = local.tags
}

module "ecr" {
  source = "./modules/ecr"
  name   = local.name
  tags   = local.tags
}

module "alb" {
  source            = "./modules/alb"
  name              = local.name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  container_port    = var.container_port
  tags              = local.tags
}

module "iam" {
  source        = "./modules/iam"
  name          = local.name
  ecr_arn       = module.ecr.repository_arn
  log_group_arn = module.monitoring.log_group_arn
  tags          = local.tags
}

module "ecs" {
  source             = "./modules/ecs"
  name               = local.name
  cluster_name       = local.name
  image              = "${module.ecr.repository_url}:latest"
  container_port     = var.container_port
  cpu                = var.task_cpu
  memory             = var.task_memory
  desired_count      = var.desired_count
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_id  = module.alb.ecs_security_group_id
  target_group_arn   = module.alb.target_group_arn
  execution_role_arn = module.iam.execution_role_arn
  task_role_arn      = module.iam.task_role_arn
  log_group_name     = module.monitoring.log_group_name
  aws_region         = var.aws_region
  min_capacity       = var.min_capacity
  max_capacity       = var.max_capacity
  tags               = local.tags
}

module "monitoring" {
  source              = "./modules/monitoring"
  name                = local.name
  cluster_name        = local.name
  service_name        = local.name
  alb_arn_suffix      = module.alb.alb_arn_suffix
  target_group_suffix = module.alb.target_group_arn_suffix
  alarm_email         = var.alarm_email
  tags                = local.tags
}
