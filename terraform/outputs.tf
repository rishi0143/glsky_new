
# --------------------------------
# EKS OUTPUTS
# --------------------------------

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS API endpoint"
  value       = module.eks.cluster_endpoint
}

output "cluster_certificate_authority" {
  description = "EKS certificate authority data"
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

# --------------------------------
# VPC OUTPUTS
# --------------------------------

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "private_subnets" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnets
}

output "public_subnets" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnets
}

# --------------------------------
# ECR OUTPUTS
# --------------------------------

output "ecr_backend_url" {
  description = "Backend ECR repository URL"
  value       = aws_ecr_repository.backend.repository_url
}

output "ecr_frontend_url" {
  description = "Frontend ECR repository URL"
  value       = aws_ecr_repository.frontend.repository_url
}

# --------------------------------
# EKS NODE GROUP OUTPUT
# --------------------------------

output "node_group_iam_role" {
  description = "EKS node group IAM role ARN"
  value       = module.eks.eks_managed_node_groups["general"].iam_role_arn
}

# --------------------------------
# RDS OUTPUTS
# --------------------------------

output "rds_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = aws_db_instance.postgres.address
}

output "rds_port" {
  description = "RDS PostgreSQL port"
  value       = aws_db_instance.postgres.port
}

output "rds_database_name" {
  description = "RDS PostgreSQL database name"
  value       = aws_db_instance.postgres.db_name
}

