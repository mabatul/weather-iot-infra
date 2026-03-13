resource "aws_lambda_function" "stream_processor" {
  function_name = "${var.project_name}-stream-processor"
  role          = var.lambda_role_arn
  package_type  = "Zip"
  filename      = "${path.module}/placeholder.zip"
  handler       = "StreamProcessor::StreamProcessor.Function::FunctionHandler"
  runtime       = "dotnet8"
  timeout       = 60
  memory_size   = 256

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
