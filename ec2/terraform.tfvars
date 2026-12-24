aws_region       = "us-east-1"
instance_type    = "t2.medium"
key_pair_name    = "Prayag-KeyPair"
allowed_ports    = [22, 80, 443, 3000, 8080, 9090, 9100, 3100]
hostname         = "devops-vm.example.com"

ami_name_filter  = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
ami_owner        = "099720109477"

ssh_allowed_cidr = "0.0.0.0/0"
