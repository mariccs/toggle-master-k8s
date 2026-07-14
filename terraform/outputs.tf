output "eks_cluster_name" {
  value = aws_eks_cluster.this.name
}

output "eks_cluster_endpoint" {
  value = aws_eks_cluster.this.endpoint
}

output "eks_update_kubeconfig_command" {
  value = "aws eks update-kubeconfig --name ${aws_eks_cluster.this.name} --region ${var.aws_region}"
}

output "ecr_repository_urls" {
  description = "URL de cada repositório ECR, por nome do serviço."
  value       = { for k, v in aws_ecr_repository.this : k => v.repository_url }
}

output "rds_endpoints" {
  description = "Endpoint (host:port) de cada instância RDS, por serviço."
  value       = { for k, v in aws_db_instance.this : k => v.endpoint }
}

output "rds_auth_endpoint" {
  value = aws_db_instance.this["auth"].address
}

output "rds_flag_endpoint" {
  value = aws_db_instance.this["flag"].address
}

output "rds_targeting_endpoint" {
  value = aws_db_instance.this["targeting"].address
}

output "db_username" {
  value = var.db_username
}

output "db_password" {
  value     = local.db_password
  sensitive = true
}

output "elasticache_endpoint" {
  value = aws_elasticache_cluster.redis.cache_nodes[0].address
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.analytics.name
}

output "sqs_queue_url" {
  value = aws_sqs_queue.events.url
}

output "sqs_queue_arn" {
  value = aws_sqs_queue.events.arn
}

output "irsa_evaluation_service_role_arn" {
  value = aws_iam_role.evaluation_service_irsa.arn
}

output "irsa_analytics_service_role_arn" {
  value = aws_iam_role.analytics_service_irsa.arn
}

