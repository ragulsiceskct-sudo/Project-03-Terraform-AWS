
output "vpc_id" {
  description = "Created VPC ID"
  value       = module.networking.vpc_id
}

output "ec2_instance_id" {
  description = "Created EC2 instance ID"
  value       = module.compute.instance_id
}

output "elastic_ip" {
  description = "EC2 Elastic IP address"
  value       = module.compute.public_ip
}

output "application_url" {
  description = "Public application URL"
  value       = module.compute.application_url
}

output "application_s3_bucket" {
  description = "Application S3 bucket name"
  value       = aws_s3_bucket.application.id
}
