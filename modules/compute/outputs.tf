
output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Elastic IP address"
  value       = aws_eip.web.public_ip
}

output "security_group_id" {
  description = "Web server security group ID"
  value       = aws_security_group.web.id
}

output "application_url" {
  description = "Web application URL"
  value       = "http://${aws_eip.web.public_ip}"
}
