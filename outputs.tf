output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.ec2.id
}

output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.ec2.public_ip
}

output "instance_public_dns" {
  description = "Public DNS name of the EC2 instance"
  value       = aws_instance.ec2.public_dns
}

output "security_group_id" {
  description = "ID of the security group"
  value       = aws_security_group.security_group.id
}

output "ssh_connection_command" {
  description = "Command to SSH into the instance"
  value       = "ssh -i terra-key-ec2 ec2-user@${aws_instance.ec2.public_ip}"
}

output "key_pair_name" {
  description = "Name of the SSH key pair"
  value       = aws_key_pair.deployer.key_name
}
