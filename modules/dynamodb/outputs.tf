output "table_arn" {
  value = aws_dynamodb_table.sensor_readings.arn
}

output "table_name" {
  value = aws_dynamodb_table.sensor_readings.name
}

output "stream_arn" {
  value = aws_dynamodb_table.sensor_readings.stream_arn
}
