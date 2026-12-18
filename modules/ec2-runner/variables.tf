variable "name_prefix" {
  description = "Prefix used to name all AWS resources created by this module."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the runner."
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to reach port 22 on the runner."
  type        = string
}

variable "github_repo_url" {
  description = "Full URL of the repository the runner joins, e.g. https://github.com/owner/repo."
  type        = string
}

variable "github_runner_token" {
  description = "GitHub Personal Access Token used to request a runner registration token."
  type        = string
  sensitive   = true
}

variable "runner_name" {
  description = "Name the runner shows in GitHub."
  type        = string
}

variable "runner_labels" {
  description = "Extra labels applied to the runner."
  type        = list(string)
}

variable "runner_version" {
  description = "Version of the GitHub Actions runner package to install."
  type        = string
}

variable "ssh_user" {
  description = "SSH user for the AMI (ubuntu for Ubuntu images)."
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
}
