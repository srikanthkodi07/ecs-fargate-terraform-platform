variable "project_name" {
  description = "Short name used as a prefix for all resources."
  type        = string
  default     = "fargate-demo"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability zones to use (must match the region)."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "enable_nat_gateway" {
  description = "Create a NAT gateway (costs money). False = private tasks have no outbound internet."
  type        = bool
  default     = false
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 8000
}

variable "task_cpu" {
  description = "Fargate task CPU units (256 = 0.25 vCPU)."
  type        = number
  default     = 256
}

variable "task_memory" {
  description = "Fargate task memory in MiB."
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Desired number of Fargate tasks."
  type        = number
  default     = 1
}

variable "min_capacity" {
  description = "Minimum tasks for autoscaling."
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum tasks for autoscaling."
  type        = number
  default     = 4
}

variable "alarm_email" {
  description = "Email for CloudWatch alarm notifications. Empty disables the SNS topic."
  type        = string
  default     = ""
}
