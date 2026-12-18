output "instance_id" {
  description = "ID of the EC2 runner instance."
  value       = aws_instance.this.id
}

output "public_ip" {
  description = "Public IP of the EC2 runner instance."
  value       = aws_instance.this.public_ip
}

output "public_dns" {
  description = "Public DNS name of the EC2 runner instance."
  value       = aws_instance.this.public_dns
}

output "security_group_id" {
  description = "ID of the runner security group."
  value       = aws_security_group.this.id
}

output "ami_id" {
  description = "AMI used for the runner."
  value       = data.aws_ami.ubuntu.id
}

output "runner_name" {
  description = "Runner name as registered in GitHub."
  value       = var.runner_name
}

output "ssh_private_key" {
  description = "Generated SSH private key (sensitive)."
  value       = tls_private_key.this.private_key_openssh
  sensitive   = true
}