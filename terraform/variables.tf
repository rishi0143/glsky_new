
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project resource prefix"
  type        = string
  default     = "task"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "task-eks"
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version"
  type        = string
  default     = "1.36"
}

variable "vpc_cidr" {
  description = "VPC CIDR range"
  type        = string
  default     = "10.30.0.0/16"
}

variable "admin_cidr" {
  description = "Your public IP with /32"
  type        = string
  default     = "183.82.6.41/32"

  validation {
    condition     = can(cidrnetmask(var.admin_cidr))
    error_message = "Provide a valid CIDR."
  }
}

variable "node_instance_types" {
  description = "EC2 worker node instance types"
  type        = list(string)
  default     = ["t3.small"]
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_desired_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 2
}

variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
  default     = "employee_db"
}

variable "db_username" {
  description = "PostgreSQL master username"
  type        = string
  default     = "employee_user"
}

variable "db_password" {
  description = "PostgreSQL master password"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}
