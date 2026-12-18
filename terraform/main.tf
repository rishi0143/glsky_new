# --------------------------------
# AVAILABILITY ZONES
# --------------------------------

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name = var.project_name
  azs  = slice(data.aws_availability_zones.available.names, 0, 2)
}

# --------------------------------
# VPC NETWORKING
# --------------------------------

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.21.0"

  name = "${local.name}-vpc"
  cidr = var.vpc_cidr

  azs = local.azs

  private_subnets = [
    for index, az in local.azs :
    cidrsubnet(var.vpc_cidr, 8, index)
  ]

  public_subnets = [
    for index, az in local.azs :
    cidrsubnet(var.vpc_cidr, 8, index + 100)
  ]

  enable_dns_hostnames = true
  enable_dns_support   = true

  enable_nat_gateway     = true
  single_nat_gateway     = true
  one_nat_gateway_per_az = false

  map_public_ip_on_launch = true

  public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }

  tags = {
    Project     = local.name
    Environment = "dev"
  }
}

# --------------------------------
# EKS CLUSTER
# --------------------------------

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.37.2"

  cluster_name    = var.cluster_name
  cluster_version = var.kubernetes_version

  cluster_endpoint_public_access       = true
  cluster_endpoint_private_access      = true
  cluster_endpoint_public_access_cidrs = [var.admin_cidr]

  enable_irsa = true

  enable_cluster_creator_admin_permissions = true

  vpc_id = module.vpc.vpc_id

  subnet_ids = module.vpc.private_subnets

  control_plane_subnet_ids = module.vpc.private_subnets

  cluster_addons = {
    coredns = {
      most_recent = true
    }

    kube-proxy = {
      most_recent = true
    }

    vpc-cni = {
      most_recent = true
    }

    aws-ebs-csi-driver = {
      most_recent = true
    }
  }

  eks_managed_node_groups = {
    general = {
      name = "${local.name}-node-group"

      instance_types = var.node_instance_types
      capacity_type  = "ON_DEMAND"

      min_size     = var.node_min_size
      max_size     = var.node_max_size
      desired_size = var.node_desired_size

      subnet_ids = module.vpc.private_subnets

      labels = {
        role = "worker"
      }

      tags = {
        Project = local.name
      }
    }
  }

  tags = {
    Project     = local.name
    Environment = "dev"
  }
}

# --------------------------------
# EBS CSI DRIVER PERMISSIONS
# --------------------------------

resource "aws_iam_role_policy_attachment" "ebs_csi_node_policy" {
  role = module.eks.eks_managed_node_groups["general"].iam_role_name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}

# --------------------------------
# ECR BACKEND REPOSITORY
# --------------------------------

resource "aws_ecr_repository" "backend" {
  name                 = "${local.name}-backend"
  image_tag_mutability = "MUTABLE"
  force_delete         = false

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Project = local.name
  }
}

# --------------------------------
# ECR FRONTEND REPOSITORY
# --------------------------------

resource "aws_ecr_repository" "frontend" {
  name                 = "${local.name}-frontend"
  image_tag_mutability = "MUTABLE"
  force_delete         = false

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Project = local.name
  }
}

# --------------------------------
# RDS SECURITY GROUP
# --------------------------------

resource "aws_security_group" "rds" {
  name        = "${local.name}-rds-sg"
  description = "Allow PostgreSQL access from EKS worker nodes"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "PostgreSQL from EKS nodes"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [module.eks.node_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${local.name}-rds-sg"
    Project = local.name
  }
}

# --------------------------------
# RDS PRIVATE SUBNET GROUP
# --------------------------------

resource "aws_db_subnet_group" "postgres" {
  name       = "${local.name}-postgres-subnet-group"
  subnet_ids = module.vpc.private_subnets

  tags = {
    Name    = "${local.name}-postgres-subnet-group"
    Project = local.name
  }
}

# --------------------------------
# AWS RDS POSTGRESQL
# --------------------------------

resource "aws_db_instance" "postgres" {
  identifier = "${local.name}-postgres"

  engine         = "postgres"
  instance_class = var.db_instance_class

  allocated_storage     = 20
  max_allocated_storage = 50
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = 5432

  db_subnet_group_name   = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  publicly_accessible = false
  multi_az            = false

  backup_retention_period = 1

  auto_minor_version_upgrade = true

  deletion_protection = true

  skip_final_snapshot       = false
  final_snapshot_identifier = "${local.name}-postgres-final-snapshot"

  tags = {
    Name        = "${local.name}-postgres"
    Project     = local.name
    Environment = "dev"
  }
}