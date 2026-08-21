// Single-shard stream with the minimum retention period allowed by AWS (24h).
// A single shard caps overall write/read throughput and gives no
// parallelism; this is acceptable for a local/dev-scale demo with only 10
// simulated sensors, but would need to be sized based on real throughput
// (records/sec, payload size) before use in production.
resource "aws_kinesis_stream" "sensor_readings" {
  name             = "${var.project_name}-sensor-readings"
  shard_count      = 1
  retention_period = 24

  // Records were stored unencrypted at rest. Use the AWS-managed Kinesis
  // key so data is encrypted server-side without needing to manage a
  // customer KMS key for this demo stack.
  encryption_type = "KMS"
  kms_key_id      = "alias/aws/kinesis"

  tags = {
    Project = var.project_name
  }
}
