
output "vpc_id" {
  description = "Application VPC ID"
  value       = aws_vpc.tt_vpc.id
}

output "public_subnet_id" {
  description = "Public subnet ID"
  value       = aws_subnet.public_subnet.id
}

output "private_subnet_id" {
  description = "Private subnet ID"
  value       = aws_subnet.private_subnet.id
}

output "web_instance_id" {
  description = "Web server EC2 instance ID"
  value       = aws_instance.web_server.id
}

output "web_public_ip" {
  description = "Web server public IP"
  value       = aws_instance.web_server.public_ip
}

output "web_private_ip" {
  description = "Web server private IP"
  value       = aws_instance.web_server.private_ip
}

output "db_instance_id" {
  description = "Database EC2 instance ID"
  value       = aws_instance.db_server.id
}

output "db_private_ip" {
  description = "Database private IP"
  value       = aws_instance.db_server.private_ip
}

output "web_security_group_id" {
  value = aws_security_group.web_sg.id
}

output "db_security_group_id" {
  value = aws_security_group.db_sg.id
}
