data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "aws_vpc" "default" {
  count   = var.vpc_id == null ? 1 : 0
  default = true
}

locals {
  vpc_id = var.vpc_id != null ? var.vpc_id : data.aws_vpc.default[0].id
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  supported_azs = [
    for az in data.aws_availability_zones.available.names :
    az if !contains(var.excluded_availability_zones, az)
  ]
}

data "aws_subnets" "in_vpc" {
  count = var.subnet_ids == null ? 1 : 0

  filter {
    name   = "vpc-id"
    values = [local.vpc_id]
  }

  filter {
    name   = "availability-zone"
    values = local.supported_azs
  }
}

locals {
  subnet_ids = var.subnet_ids != null ? var.subnet_ids : data.aws_subnets.in_vpc[0].ids
}

