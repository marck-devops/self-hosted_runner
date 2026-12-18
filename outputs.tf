output "instance_id" {
  description = "ID of the EC2 runner instance."
  value       = module.ec2_runner.instance_id
}

output "public_ip" {
  description = "Public IP of the EC2 runner instance."
  value       = module.ec2_runner.public_ip
}

output "public_dns" {
  description = "Public DNS name of the runner."
  value       = module.ec2_runner.public_dns
}

output "security_group_id" {
  description = "Security group ID."
  value       = module.ec2_runner.security_group_id
}

output "runner_name" {
  description = "Runner name in GitHub."
  value       = module.ec2_runner.runner_name
}

output "ssh_private_key" {
  description = "Generated SSH private key. Read with: terraform output -raw ssh_private_key"
  value       = module.ec2_runner.ssh_private_key
  sensitive   = true
}