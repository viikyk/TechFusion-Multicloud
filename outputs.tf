output "aws_ec2_ip" {
  value       = module.ec2.instance_public_ip
  description = "IP da instância EC2"
}

output "azure_app_url" {
  value       = module.azure.app_service_default_hostname
  description = "URL do App Service Azure"
}

output "s3_bucket" {
  value       = module.aws_data.raw_data_bucket_name
  description = "Bucket S3 criado"
}

output "dynamodb_table" {
  value       = module.aws_data.dynamodb_table_name
  description = "Tabela DynamoDB"
}