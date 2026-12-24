# Terraform - AWS EC2 Ubuntu 24.04


## Project Overview

This Terraform project creates an AWS EC2 instance with:

- Ubuntu 24.04 LTS
- Instance Type: t2.medium
- Existing Key Pair: Prayag-KeyPair
- AWS Region: us-east-1
- Security Group: SSH (22), HTTP (80), HTTPS (443)
- Custom Hostname: devops-vm.example.com
- Automatic /etc/hosts configuration using User Data

## 1. Install AWS CLI

On Ubuntu:

    sudo apt update
    sudo apt install awscli -y

Verify installation:

    aws --version

## 2. Configure AWS Credentials

Get your AWS Access Key ID and Secret Access Key from the AWS IAM console.

### Option 1: Configure using AWS CLI

    aws configure

Enter:

    AWS Access Key ID: YOUR_ACCESS_KEY
    AWS Secret Access Key: YOUR_SECRET_KEY
    Default region name: us-east-1
    Default output format: json

### Option 2: Export credentials as environment variables

    export AWS_ACCESS_KEY_ID="YOUR_ACCESS_KEY"
    export AWS_SECRET_ACCESS_KEY="YOUR_SECRET_KEY"
    export AWS_DEFAULT_REGION="us-east-1"

Verify AWS authentication:

    aws sts get-caller-identity

Note:
Never commit AWS credentials to GitHub or store them in Terraform files.
Prefer IAM roles or AWS IAM Identity Center for longer-term use.

## 3. Create EC2 Key Pair

Check whether the key pair already exists:

    aws ec2 describe-key-pairs \
      --key-names Prayag-KeyPair \
      --region us-east-1

If it does not exist, create it:

    aws ec2 create-key-pair \
      --key-name Prayag-KeyPair \
      --region us-east-1 \
      --query 'KeyMaterial' \
      --output text > Prayag-KeyPair.pem

Set private key permissions:

    chmod 400 Prayag-KeyPair.pem

Verify the key pair:

    aws ec2 describe-key-pairs \
      --key-names Prayag-KeyPair \
      --region us-east-1

Important:
- Keep Prayag-KeyPair.pem safe.
- AWS does not allow downloading the private key again.
- The key pair must exist in the same AWS region as the EC2 instance.
- If the key pair already exists, use its original private key.

## 4. Install Terraform

Download and install Terraform using the official HashiCorp installation guide:

https://developer.hashicorp.com/terraform/install

Verify:

    terraform version

## 5. Initialize Terraform

    terraform init

## 6. Validate Terraform Configuration

    terraform validate

## 7. Review Execution Plan

    terraform plan

## 8. Create EC2 Instance

    terraform apply

Type:

    yes

## 9. View Terraform Outputs

    terraform output

Get public IP:

    terraform output public_ip

Get private IP:

    terraform output private_ip

## 10. Connect to EC2 Instance

    ssh -i Prayag-KeyPair.pem ubuntu@<PUBLIC_IP>

Example:

    ssh -i Prayag-KeyPair.pem ubuntu@54.x.x.x

## 11. Verify Hostname

Inside the EC2 instance:

    hostname

Expected:

    devops-vm.example.com

Check hostname configuration:

    hostnamectl

Check /etc/hosts:

    cat /etc/hosts

Expected entry:

    <PRIVATE_IP> devops-vm.example.com devops-vm

## 12. Destroy Infrastructure

When finished with the lab:

    terraform destroy

Type:

    yes

This deletes the EC2 instance and security group.

## Important Security Notes

1. Restrict SSH access to your own public IP by changing
   ssh_allowed_cidr in terraform.tfvars.

   Example:

   ssh_allowed_cidr = "YOUR_PUBLIC_IP/32"

2. HTTP and HTTPS are open to the internet by default.

3. Never upload your PEM private key or AWS credentials to GitHub.

4. Keep your AWS credentials outside Terraform configuration files.
