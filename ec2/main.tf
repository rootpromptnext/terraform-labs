cat > main.tf <<'EOF'
# Get Default VPC

data "aws_vpc" "default" {
  default = true
}

# Get Latest Ubuntu 24.04 LTS AMI

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = [var.ami_owner]

  filter {
    name   = "name"
    values = [var.ami_name_filter]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# Create Security Group

resource "aws_security_group" "devops_sg" {
  name        = "devops-vm-sg"
  description = "Allow SSH, HTTP and HTTPS traffic"
  vpc_id      = data.aws_vpc.default.id

  dynamic "ingress" {
    for_each = var.allowed_ports

    content {
      description = "Allow port ${ingress.value}"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"

      cidr_blocks = ingress.value == 22 ? [
        var.ssh_allowed_cidr
      ] : ["0.0.0.0/0"]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devops-vm-sg"
  }
}

# Create EC2 Instance

resource "aws_instance" "devops_vm" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_pair_name
  vpc_security_group_ids = [aws_security_group.devops_sg.id]

  user_data = <<-EOF_USERDATA
    #!/bin/bash

    HOSTNAME="${var.hostname}"

    # Get primary private IP
    IP=$(hostname -I | awk '{print $1}')
    echo $IP

    # Set hostname
    hostnamectl set-hostname $HOSTNAME

    # Update /etc/hosts
    grep -v "$HOSTNAME" /etc/hosts > /tmp/hosts.tmp
    echo "$IP $HOSTNAME devops-vm" >> /tmp/hosts.tmp
    mv /tmp/hosts.tmp /etc/hosts

    # Verify
    echo "Hostname set to:"
    hostnamectl

    echo "Hosts entry:"
    grep "$HOSTNAME" /etc/hosts
  EOF_USERDATA

  tags = {
    Name = "devops-vm"
    OS   = "Ubuntu-24.04"
  }
}
EOF
