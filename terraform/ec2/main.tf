
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

# Find the latest Ubuntu 24.04 AMI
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

# IAM role for EC2 Systems Manager access
resource "aws_iam_role" "ec2_ssm_role" {
  name = "employee-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

# Attach SSM permissions
resource "aws_iam_role_policy_attachment" "ssm_policy" {
  role       = aws_iam_role.ec2_ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# EC2 instance profile
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "employee-ec2-instance-profile"
  role = aws_iam_role.ec2_ssm_role.name
}

# EC2 instance
resource "aws_instance" "employee_server" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  subnet_id                   = "subnet-0e1c26aba6eef3f52"
  vpc_security_group_ids      = ["sg-08d01e878530e7eaf"]
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name
  associate_public_ip_address = true

  # Install Docker and AWS SSM Agent
  user_data = <<-SCRIPT
    #!/bin/bash
    set -eux

    apt-get update -y
    apt-get install -y docker.io snapd

    systemctl enable docker
    systemctl start docker

    usermod -aG docker ubuntu

    snap install amazon-ssm-agent --classic

    systemctl enable snap.amazon-ssm-agent.amazon-ssm-agent.service
    systemctl start snap.amazon-ssm-agent.amazon-ssm-agent.service
  SCRIPT

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = {
    Name        = "employee-management-server"
    Environment = "Dev"
    Project     = "AWS-DevOps-Project"
  }

  depends_on = [
    aws_iam_role_policy_attachment.ssm_policy
  ]
}

# Outputs
output "ec2_instance_id" {
  value = aws_instance.employee_server.id
}

output "ec2_public_ip" {
  value = aws_instance.employee_server.public_ip
}

output "ec2_public_dns" {
  value = aws_instance.employee_server.public_dns
}
