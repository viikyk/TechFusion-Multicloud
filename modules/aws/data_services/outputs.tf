output "raw_data_bucket_name" {
  value = aws_s3_bucket.raw_data.bucket
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.metadata.name
}