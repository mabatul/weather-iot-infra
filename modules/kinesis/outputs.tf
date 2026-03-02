output "stream_arn" {
  value = aws_kinesis_stream.sensor_readings.arn
}

output "stream_name" {
  value = aws_kinesis_stream.sensor_readings.name
}
