variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.medium"
}

variable "key_pair_name" {
  description = "Existing EC2 key pair name"
  type        = string
  default     = "Prayag-KeyPair"
}

variable "allowed_ports" {
  description = "Ports allowed in the security group"
  type        = list(number)
  default     = [22, 80, 443]
}

variable "hostname" {
  description = "EC2 hostname"
  type        = string
  default     = "devops-vm.example.com"
}

variable "ami_name_filter" {
  description = "Ubuntu 24.04 LTS AMI name filter"
  type        = string
  default     = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
}

variable "ami_owner" {
  description = "Canonical Ubuntu AMI owner ID"
  type        = string
  default     = "099720109477"
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to access the EC2 instance"
  type        = string
  default     = "0.0.0.0/0"
}
