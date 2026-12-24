output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.devops_vm.id
}

output "public_ip" {
  description = "EC2 public IP address"
  value       = aws_instance.devops_vm.public_ip
}

output "private_ip" {
  description = "EC2 private IP address"
  value       = aws_instance.devops_vm.private_ip
}

output "public_dns" {
  description = "EC2 public DNS"
  value       = aws_instance.devops_vm.public_dns
}

output "security_group_id" {
  description = "Security group ID"
  value       = aws_security_group.devops_sg.id
}

output "ubuntu_ami_id" {
  description = "Selected Ubuntu 24.04 AMI ID"
  value       = data.aws_ami.ubuntu.id
}
