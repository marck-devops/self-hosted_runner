locals {
  tags = {
    Project   = "terraform-ec2-runner"
    ManagedBy = "terraform"
  }
}

module "ec2_runner" {
  source = "./modules/ec2-runner"

  name_prefix         = var.name_prefix
  instance_type       = var.instance_type
  allowed_ssh_cidr    = var.allowed_ssh_cidr
  github_repo_url     = var.github_repo_url
  github_runner_token = var.github_runner_token
  runner_name         = var.runner_name
  runner_labels       = var.runner_labels
  runner_version      = var.runner_version
  ssh_user            = var.ssh_user
  tags                = local.tags
}