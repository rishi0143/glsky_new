
terraform {
  backend "s3" {
    bucket       = "task-terraform-state-479537130944"
    key          = "task/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
