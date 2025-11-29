terraform {
  required_version = "> 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote State Configuration (OPTIONAL - Recommended for Production)
  # Uncomment and configure the backend block below to use S3 for remote state
  # This provides state locking, versioning, and team collaboration support
  # 
  # Prerequisites:
  # 1. Create an S3 bucket: aws s3 mb s3://your-terraform-state-bucket
  # 2. Create a DynamoDB table for state locking:
  #    aws dynamodb create-table \
  #      --table-name terraform-state-lock \
  #      --attribute-definitions AttributeName=LockID,AttributeType=S \
  #      --key-schema AttributeName=LockID,KeyType=HASH \
  #      --billing-mode PAY_PER_REQUEST
  # 3. Uncomment the backend block below and update the bucket name
  # 4. Run: terraform init -migrate-state
  #
  # backend "s3" {
  #   bucket         = "your-terraform-state-bucket"
  #   key            = "terraform.tfstate"
  #   region         = "ap-south-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-state-lock"
  # }
}

provider "aws" {
  region = var.aws_region
}

# Data source to fetch the latest Amazon Linux 2023 AMI
# This ensures you always use a patched, up-to-date AMI
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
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

# SSH Key Pair for EC2 access
resource "aws_key_pair" "deployer" {
  key_name   = "terra-key-ec2"
  public_key = file("terra-key-ec2.pub")

  tags = {
    Name        = "terra-key-ec2"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Use existing default VPC
resource "aws_default_vpc" "default" {
  tags = {
    Name        = "Default VPC"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Security Group with improved security controls
resource "aws_security_group" "security_group" {
  name        = "automate-securityGroup"
  description = "Security group for EC2 instance with restricted access"
  vpc_id      = aws_default_vpc.default.id

  # SSH access - RESTRICTED to your IP for security
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidr
    description = "SSH access restricted to specific IP"
  }

  # HTTP access
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.allowed_http_cidr
    description = "HTTP access"
  }

  # HTTPS access (conditional based on variable)
  dynamic "ingress" {
    for_each = var.enable_https ? [1] : []
    content {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = var.allowed_https_cidr
      description = "HTTPS access"
    }
  }

  # Outbound rules - Allow all egress traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name        = "automate-securityGroup"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# EC2 Instance with production-ready configuration
resource "aws_instance" "ec2" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.security_group.id]

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    encrypted             = true # Enable encryption for security
    delete_on_termination = true
  }

  # Enable detailed monitoring (additional cost, but better insights)
  monitoring = false # Set to true for production workloads

  tags = {
    Name        = var.instance_name
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    AMI         = data.aws_ami.amazon_linux_2023.id
    AMIName     = data.aws_ami.amazon_linux_2023.name
  }
}
