output "public_instance_ip" {
  description = "Public EC2 public IP"
  value       = module.aws_infra.public_instance_ip
}

output "private_instance_private_ip" {
  description = "Private EC2 private IP"
  value       = module.aws_infra.private_instance_private_ip
}

output "s3_bucket" {
  description = "S3 bucket name"
  value       = module.aws_infra.s3_bucket
}