variable "aws_region" {
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  type        = string
  default     = "togglemaster"
}

variable "environment" {
  type        = string
  default     = "sandbox"
}

variable "excluded_availability_zones" {
  type    = list(string)
  default = ["us-east-1e"]
}

variable "vpc_id" {
  type        = string
  default     = null
}

variable "subnet_ids" {
  type        = list(string)
  default     = null
}

variable "kubernetes_version" {
  type    = string
  default = null
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.small"]
}

variable "node_min_size" {
  type        = number
  default     = 1
}

variable "node_desired_size" {
  type        = number
  default     = 2
}

variable "node_max_size" {
  type        = number
  default     = 4
}

variable "eks_endpoint_public_access" {
  type        = bool
  default     = true
}

variable "db_instance_class" {
  type        = string
  default     = "db.t3.micro"
}

variable "db_engine_version" {
  type        = string
  default     = "15"
}

variable "db_allocated_storage" {
  type        = number
  default     = 20
}

variable "db_username" {
  type        = string
  default     = "toggleadmin"
}

variable "db_password" {
  type        = string
  default     = null
  sensitive   = true
}

variable "db_multi_az" {
  type        = bool
  default     = false
}

variable "db_backup_retention_period" {
  type    = number
  default = 1
}

variable "redis_node_type" {
  type    = string
  default = "cache.t3.micro"
}

variable "redis_engine_version" {
  type    = string
  default = "7.1"
}

variable "dynamodb_table_name" {
  type    = string
  default = "ToggleMasterAnalytics"
}

variable "sqs_queue_name" {
  type    = string
  default = "togglemaster-events"
}

variable "sqs_visibility_timeout_seconds" {
  type    = number
  default = 60
}

variable "ecr_repository_names" {
  type        = list(string)
  default = [
    "auth-service",
    "flag-service",
    "targeting-service",
    "evaluation-service",
    "analytics-service",
  ]
}

variable "tags" {
  type    = map(string)
  default = {}
}

