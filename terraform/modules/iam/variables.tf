variable "name" {
  type = string
}

variable "ecr_arn" {
  type = string
}

variable "log_group_arn" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
