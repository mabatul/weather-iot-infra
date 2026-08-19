// Single-shard stream with the minimum retention period allowed by AWS (24h).
// A single shard caps overall write/read throughput and gives no
// parallelism; this is acceptable for a local/dev-scale demo with only 10
// simulated sensors, but would need to be sized based on real throughput
// (records/sec, payload size) before use in production.
resource "aws_kinesis_stream" "sensor_readings" {
  name             = "${var.project_name}-sensor-readings"
  shard_count      = 1
  retention_period = 24

  tags = {
    Project = var.project_name
  }
}
