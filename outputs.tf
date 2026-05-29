output "kinesis_stream_arn" {
  description = "ARN of the sensor-readings Kinesis stream"
  value       = module.kinesis.stream_arn
}

output "kinesis_stream_name" {
  description = "Name of the sensor-readings Kinesis stream"
  value       = module.kinesis.stream_name
}

output "dynamodb_table_name" {
  description = "Name of the sensor readings DynamoDB table"
  value       = module.dynamodb.table_name
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = module.ecs.cluster_arn
}

output "frontend_bucket" {
  description = "S3 bucket name for the frontend"
  value       = module.s3.bucket_name
}
