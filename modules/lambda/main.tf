# Generate a minimal placeholder zip so that 'terraform apply' succeeds on first
# run before the real artifact is built and deployed by the Jenkins pipeline.
data "archive_file" "placeholder" {
  type        = "zip"
  output_path = "${path.module}/placeholder.zip"

  source {
    content  = "# placeholder - real function deployed via Jenkins pipeline"
    filename = "placeholder.txt"
  }
}

resource "aws_lambda_function" "stream_processor" {
  function_name    = "${var.project_name}-stream-processor"
  role             = var.lambda_role_arn
  package_type     = "Zip"
  # `filename`/`source_code_hash` point at the placeholder above on the
  # initial `terraform apply`. The real deployment artifact is uploaded later
  # by the Jenkins pipeline via `aws lambda update-function-code`, which
  # bypasses Terraform entirely — so Terraform never sees the hash drift and
  # won't try to overwrite the real code on a subsequent `apply`.
  filename         = data.archive_file.placeholder.output_path
  source_code_hash = data.archive_file.placeholder.output_base64sha256
  handler          = "StreamProcessor::StreamProcessor.Function::FunctionHandler"
  runtime          = "dotnet8"
  timeout          = 60
  memory_size      = 256

  environment {
    variables = {
      AWS_DEFAULT_REGION  = var.aws_region
      AWS_ENDPOINT_URL    = var.floci_endpoint
      DYNAMODB_TABLE_NAME = var.dynamodb_table_name
    }
  }
}

resource "aws_lambda_event_source_mapping" "kinesis_trigger" {
  event_source_arn               = var.kinesis_stream_arn
  function_name                  = aws_lambda_function.stream_processor.arn
  starting_position               = "LATEST"
  batch_size                     = 10
  # If a record in the batch fails to process, split the batch in half and
  # retry each half separately, isolating the bad record(s) instead of
  # blocking the whole shard on one poison-pill message.
  bisect_batch_on_function_error = true

  # Without this, Lambda treats a successful invocation as "the whole batch
  # succeeded" even when the function reports individual item failures, so
  # failed records were never retried. This tells Kinesis to only retry the
  # records the function explicitly reports back as failed.
  function_response_types = ["ReportBatchItemFailures"]
}
