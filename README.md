# Terraform AWS EC2 Infrastructure - User Manual

A production-ready Terraform configuration that deploys an EC2 instance on AWS with security best practices, including restricted SSH access, encryption, and comprehensive monitoring capabilities.

---

## 📋 Table of Contents

- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [Deployment](#deployment)
- [Outputs](#outputs)
- [Accessing Your Instance](#accessing-your-instance)
- [Updating Configuration](#updating-configuration)
- [Cleanup](#cleanup)
- [Troubleshooting](#troubleshooting)
- [Security Considerations](#security-considerations)

---

## 🎯 Overview

This Terraform project creates:
- ✅ An EC2 instance (t3.micro) running Amazon Linux 2023
- ✅ A security group with SSH and HTTP/HTTPS access controls
- ✅ An SSH key pair for secure instance access
- ✅ Encrypted EBS root volume
- ✅ Comprehensive resource tagging

**Key Features:**
- 🔒 SSH access restricted to your IP address
- 🔄 Dynamic AMI lookup (always uses latest Amazon Linux 2023)
- 🏷️ Comprehensive tagging for resource management
- 📊 Infrastructure outputs for easy access
- 🔐 EBS encryption enabled by default

---

## 📦 Prerequisites

Before you begin, ensure you have:

### 1. **AWS Account**
- Active AWS account with appropriate permissions
- AWS credentials configured locally

### 2. **Terraform Installed**
- Version: `> 1.0.0`
- [Download Terraform](https://www.terraform.io/downloads)
- Verify installation:
  ```bash
  terraform version
  ```

### 3. **AWS CLI Configured**
```bash
aws configure
```
You'll need:
- AWS Access Key ID
- AWS Secret Access Key
- Default region (e.g., `ap-south-1`)

### 4. **SSH Key Pair**
The project expects SSH keys named `terra-key-ec2` and `terra-key-ec2.pub` in the project directory.

If you don't have them, generate them:
```bash
ssh-keygen -t ed25519 -f terra-key-ec2 -C "your-email@example.com"
```

---

## 📁 Project Structure

```
terraform/
├── main.tf              # Main infrastructure configuration
├── variables.tf         # Variable definitions and defaults
├── outputs.tf           # Output values after deployment
├── .gitignore           # Prevents committing sensitive files
├── .terraform.lock.hcl  # Provider version lock file
├── terra-key-ec2        # Private SSH key (DO NOT SHARE)
├── terra-key-ec2.pub    # Public SSH key
└── README.md            # This file
```

### File Descriptions

#### **main.tf**
Contains all infrastructure resources:
- **Terraform Block**: Version requirements and provider configuration
- **Backend Configuration**: S3 remote state setup (commented out)
- **Data Source**: Fetches the latest Amazon Linux 2023 AMI
- **Resources**:
  - `aws_key_pair`: SSH key for EC2 access
  - `aws_default_vpc`: Uses existing default VPC
  - `aws_security_group`: Firewall rules for the instance
  - `aws_instance`: EC2 instance configuration

#### **variables.tf**
Defines configurable parameters:
- `aws_region`: AWS region for deployment
- `allowed_ssh_cidr`: IP addresses allowed to SSH
- `allowed_http_cidr` / `allowed_https_cidr`: Web access controls
- `instance_name`: Name tag for the EC2 instance
- `instance_type`: EC2 instance size
- `root_volume_size`: EBS volume size in GB
- `project_name`, `environment`: Tagging metadata
- `enable_https`: Toggle HTTPS port

#### **outputs.tf**
Displays important information after deployment:
- Instance ID, public IP, and DNS name
- Security group ID
- SSH connection command
- Key pair name

---

## 🚀 Quick Start

### Step 1: Clone or Download This Repository
```bash
cd /path/to/terraform
```

### Step 2: Review and Customize Variables

**IMPORTANT**: Update your IP address in `variables.tf`:

```hcl
variable "allowed_ssh_cidr" {
  default = ["YOUR_PUBLIC_IP/32"]  # Replace with your IP
}
```

To find your public IP:
```bash
curl https://api.ipify.org
```

### Step 3: Initialize Terraform
```bash
terraform init
```

This downloads the AWS provider plugins (~100MB).

### Step 4: Preview Changes
```bash
terraform plan
```

Review what Terraform will create. You should see:
- 1 Key Pair to create
- 1 Security Group to create
- 1 EC2 Instance to create
- 1 Default VPC to reference

### Step 5: Deploy Infrastructure
```bash
terraform apply
```

Type `yes` when prompted. Deployment takes ~2-3 minutes.

---

## ⚙️ Configuration

### Customizing Variables

You can override defaults in three ways:

#### **Method 1: Edit variables.tf**
Change the `default` values directly:
```hcl
variable "instance_type" {
  default = "t3.small"  # Changed from t3.micro
}
```

#### **Method 2: Command Line**
```bash
terraform apply -var="instance_type=t3.small" -var="instance_name=MyServer"
```

#### **Method 3: Create terraform.tfvars**
Create a `terraform.tfvars` file (automatically loaded):
```hcl
aws_region      = "us-east-1"
instance_type   = "t3.small"
instance_name   = "Production-Server"
environment     = "prod"
project_name    = "my-project"
```

### Common Configuration Changes

#### **Change AWS Region**
```hcl
# In variables.tf or terraform.tfvars
aws_region = "us-east-1"
```

#### **Allow Multiple IPs for SSH**
```hcl
allowed_ssh_cidr = [
  "203.0.113.10/32",   # Office IP
  "198.51.100.5/32"    # Home IP
]
```

#### **Increase Instance Size**
```hcl
instance_type = "t3.small"  # or t3.medium, t3.large, etc.
```

#### **Increase Storage**
```hcl
root_volume_size = 30  # 30 GB instead of 15 GB
```

---

## 🌐 Deployment

### First-Time Deployment

```bash
# 1. Initialize Terraform
terraform init

# 2. Format code (optional, for clean formatting)
terraform fmt

# 3. Validate configuration
terraform validate

# 4. Preview changes
terraform plan

# 5. Apply changes
terraform apply
```

### Re-applying After Changes

```bash
# Preview changes
terraform plan

# Apply changes
terraform apply
```

Terraform only modifies resources that changed.

---

## 📊 Outputs

After `terraform apply`, you'll see outputs like:

```
Outputs:

instance_id = "i-0abc123def456789"
instance_public_dns = "ec2-54-123-45-67.ap-south-1.compute.amazonaws.com"
instance_public_ip = "54.123.45.67"
security_group_id = "sg-0123456789abcdef"
ssh_connection_command = "ssh -i terra-key-ec2 ec2-user@54.123.45.67"
key_pair_name = "terra-key-ec2"
```

To view outputs again later:
```bash
terraform output
```

To get a specific output:
```bash
terraform output instance_public_ip
```

---

## 🔐 Accessing Your Instance

### SSH Access

Use the SSH command from the outputs:
```bash
ssh -i terra-key-ec2 ec2-user@<INSTANCE_PUBLIC_IP>
```

**Set proper key permissions** (Linux/Mac):
```bash
chmod 400 terra-key-ec2
```

**For Windows users**, use PuTTY or WSL.

### Verify Instance is Running

```bash
# Check AWS instance status
aws ec2 describe-instances --instance-ids <INSTANCE_ID> --query 'Reservations[0].Instances[0].State.Name'
```

---

## 🔄 Updating Configuration

### Scenario 1: Your IP Changed

Update `variables.tf`:
```hcl
variable "allowed_ssh_cidr" {
  default = ["NEW_IP/32"]
}
```

Then apply:
```bash
terraform apply
```

### Scenario 2: Add HTTPS Access

HTTPS is enabled by default. To disable:
```hcl
enable_https = false
```

### Scenario 3: Change Instance Type

⚠️ **Warning**: This requires instance recreation (downtime).

```hcl
instance_type = "t3.small"
```

Apply changes:
```bash
terraform apply
```

---

## 🗑️ Cleanup

### Destroy All Resources

```bash
terraform destroy
```

Type `yes` to confirm. This will:
- Terminate the EC2 instance
- Delete the security group
- Remove the key pair from AWS (local keys remain)

### Destroy Specific Resources

```bash
terraform destroy -target=aws_instance.ec2
```

---

## 🔧 Troubleshooting

### Issue: "InvalidParameterValue: groupId is invalid"

**Cause**: Using `security_groups` instead of `vpc_security_group_ids` for VPC instances.

**Solution**: Already fixed in this code. The instance uses `vpc_security_group_ids`.

---

### Issue: "Instance type not eligible for Free Tier"

**Cause**: AWS Free Tier expired or region doesn't support t2.micro.

**Solution**: This code uses `t3.micro` which is Free Tier eligible. Check available types:
```bash
aws ec2 describe-instance-types --region ap-south-1 \
  --filters "Name=free-tier-eligible,Values=true" \
  --query 'InstanceTypes[*].InstanceType'
```

---

### Issue: Can't SSH into instance

**Checklist**:
1. ✅ Is security group allowing your current IP?
   ```bash
   curl https://api.ipify.org  # Check your IP
   ```
2. ✅ Are SSH key permissions correct?
   ```bash
   chmod 400 terra-key-ec2
   ```
3. ✅ Is the instance running?
   ```bash
   terraform output instance_public_ip
   ```
4. ✅ Using correct username? (For Amazon Linux: `ec2-user`)

---

### Issue: "Error acquiring state lock"

**Cause**: Previous Terraform command was interrupted.

**Solution**:
```bash
terraform force-unlock <LOCK_ID>
```

---

### Issue: AMI Not Found in Region

**Cause**: Switched to a region where Amazon Linux 2023 isn't available yet.

**Solution**: The code automatically fetches the latest AMI for your region. If it fails, verify the region supports AL2023:
```bash
aws ec2 describe-images --region YOUR_REGION \
  --owners amazon \
  --filters "Name=name,Values=al2023-ami-*-x86_64"
```

---

## 🔒 Security Considerations

### ✅ Implemented Security Features

- ✅ **SSH Restricted**: Only your IP can SSH (default: `103.163.182.69/32`)
- ✅ **EBS Encryption**: Root volume encrypted at rest
- ✅ **Latest AMI**: Always uses patched Amazon Linux 2023
- ✅ **No Hardcoded Secrets**: Credentials in AWS CLI config, not code
- ✅ **Gitignore Protection**: Private keys and state files excluded from Git

### ⚠️ Security Recommendations

1. **Restrict HTTP/HTTPS** if not needed:
   ```hcl
   allowed_http_cidr = ["YOUR_IP/32"]
   ```

2. **Enable Remote State** for team collaboration (see Advanced Setup below)

3. **Rotate SSH Keys** periodically:
   ```bash
   ssh-keygen -t ed25519 -f terra-key-ec2 -C "new-key"
   terraform apply  # Updates key in AWS
   ```

4. **Use IAM Roles** instead of access keys when possible

5. **Enable CloudWatch Monitoring**:
   ```hcl
   monitoring = true  # In main.tf, aws_instance resource
   ```

6. **Regular Updates**:
   ```bash
   terraform apply  # Gets latest AMI automatically
   ```

---

## 🚀 Advanced Setup

### Enable Remote State (Recommended for Teams)

Remote state provides:
- State locking (prevents conflicts)
- State versioning
- Team collaboration

#### Step 1: Create S3 Bucket
```bash
aws s3 mb s3://your-terraform-state-bucket --region ap-south-1
```

#### Step 2: Create DynamoDB Table
```bash
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region ap-south-1
```

#### Step 3: Uncomment Backend in main.tf
```hcl
backend "s3" {
  bucket         = "your-terraform-state-bucket"
  key            = "terraform.tfstate"
  region         = "ap-south-1"
  encrypt        = true
  dynamodb_table = "terraform-state-lock"
}
```

#### Step 4: Migrate State
```bash
terraform init -migrate-state
```

---

## 📚 Additional Resources

- [Terraform AWS Provider Docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS EC2 Instance Types](https://aws.amazon.com/ec2/instance-types/)
- [AWS Free Tier](https://aws.amazon.com/free/)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)

---

## 📝 License

This project is provided as-is for educational and production use.

---

## 🤝 Support

For issues or questions:
1. Check the [Troubleshooting](#troubleshooting) section
2. Review Terraform error messages carefully
3. Consult AWS and Terraform documentation

---

**Happy Terraforming! 🎉**
