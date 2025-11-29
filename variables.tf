variable "aws_region" {
  description = "AWS region to deploy the resources"
  type        = string
  default     = "ap-south-1"
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH into the instance (restrict to your IP for security)"
  type        = list(string)
  default     = ["103.163.182.69/32"] # Your current IP - update as needed
}

variable "allowed_http_cidr" {
  description = "CIDR blocks allowed to access HTTP"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Open to all - adjust based on your needs
}

variable "allowed_https_cidr" {
  description = "CIDR blocks allowed to access HTTPS"
  type        = list(string)
  default     = ["0.0.0.0/0"] # Open to all - adjust based on your needs
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
  default     = "Terraform-EC2"
}

variable "project_name" {
  description = "Project name for resource tagging"
  type        = string
  default     = "terraform-learning"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "enable_https" {
  description = "Enable HTTPS (port 443) ingress rule"
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Size of the root EBS volume in GB"
  type        = number
  default     = 15
}
