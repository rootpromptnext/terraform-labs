# ==========================================
# AWS Provider
# ==========================================
provider "aws" {
  region = "us-east-1"
}

# ==========================================
# Get Default VPC
# ==========================================
data "aws_vpc" "default" {
  default = true
}

# ==========================================
# Get Default Subnets
# ==========================================
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# ==========================================
# Get Existing Security Group
# ==========================================
data "aws_security_group" "existing" {
  name   = "Nov2026SecurityGroup"
  vpc_id = data.aws_vpc.default.id
}

# ==========================================
# Get Latest Ubuntu 24.04 AMI
# ==========================================
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ==========================================
# Control Node
# ==========================================
resource "aws_instance" "control" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t2.medium"
  key_name               = "Nov2026KeyPair"
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [data.aws_security_group.existing.id]

  user_data = <<-USERDATA
    #!/bin/bash
    hostnamectl set-hostname control-node.example.com
  USERDATA

  tags = {
    Name = "control-node"
  }
}

# ==========================================
# Managed Node
# ==========================================
resource "aws_instance" "managed" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t2.medium"
  key_name               = "Nov2026KeyPair"
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [data.aws_security_group.existing.id]

  user_data = <<-USERDATA
    #!/bin/bash
    hostnamectl set-hostname managed-node.example.com
    sudo apt update && sudo apt -y install ansible
  USERDATA

  tags = {
    Name = "managed-node"
  }
}

# ==========================================
# Outputs
# ==========================================
output "control_node_public_ip" {
  description = "Control Node Public IP"
  value       = aws_instance.control.public_ip
}

output "managed_node_public_ip" {
  description = "Managed Node Public IP"
  value       = aws_instance.managed.public_ip
}

output "control_node_private_ip" {
  description = "Control Node Private IP"
  value       = aws_instance.control.private_ip
}

output "managed_node_private_ip" {
  description = "Managed Node Private IP"
  value       = aws_instance.managed.private_ip
}
