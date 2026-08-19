resource "aws_dynamodb_table" "sensor_readings" {
  name         = "${var.project_name}-sensor-readings"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "sensor_id"
  range_key    = "timestamp"

  attribute {
    name = "sensor_id"
    type = "S"
  }

  attribute {
    name = "timestamp"
    type = "S"
  }

  // TTL on `expires_at` (set by the Lambda writer to now + 24h) automatically
  // deletes stale readings so the table doesn't grow unbounded, since this
  // is a demo dataset with no long-term retention requirement.
  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  // Streams aren't consumed by anything in this stack today, but
  // NEW_AND_OLD_IMAGES is enabled so a downstream consumer (e.g. an
  // aggregation/alerting Lambda) could be added later without needing to
  // recreate the table.
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  tags = {
    Project = var.project_name
  }
}
