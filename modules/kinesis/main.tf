resource "aws_kinesis_stream" "sensor_readings" {
  name             = "${var.project_name}-sensor-readings"
  shard_count      = 1
  retention_period = 24

  tags = {
    Project = var.project_name
  }
}
