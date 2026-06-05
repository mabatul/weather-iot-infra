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
  starting_position              = "LATEST"
  batch_size                     = 10
  bisect_batch_on_function_error = true
}
