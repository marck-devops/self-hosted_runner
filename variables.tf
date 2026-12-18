variable "aws_region" {
  description = "AWS region to deploy the runner in."
  type        = string
  default     = "us-east-2"
}

variable "name_prefix" {
  description = "Prefix used to name all AWS resources."
  type        = string
  default     = "gh-runner"
}

variable "instance_type" {
  description = "EC2 instance type for the runner."
  type        = string
  default     = "t3.micro"
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH to the runner. 0.0.0.0/0 is for this exercise only."
  type        = string
  default     = "0.0.0.0/0"
}

variable "github_repo_url" {
  description = "Repository the runner joins, e.g. https://github.com/<owner>/<repo>."
  type        = string
}

variable "github_runner_token" {
  description = "GitHub Personal Access Token used to fetch a fresh runner registration token."
  type        = string
  sensitive   = true
}

variable "runner_name" {
  description = "Name the runner shows in GitHub."
  type        = string
  default     = "ec2-runner-01"
}

variable "runner_labels" {
  description = "Labels applied to the runner."
  type        = list(string)
  default     = ["ec2-runner"]
}

variable "runner_version" {
  description = "GitHub Actions runner version to install."
  type        = string
  default     = "2.339.1"
}

variable "ssh_user" {
  description = "SSH login user for the AMI."
  type        = string
  default     = "ubuntu"
}