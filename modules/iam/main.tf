data "aws_iam_policy_document" "ecs_task_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

# Each service gets its own role with a narrowly scoped inline policy
# (least-privilege), instead of one shared role, so a compromised producer
# task (for example) can't read from DynamoDB or write to Kinesis.

# producer role - only needs to put records on kinesis
resource "aws_iam_role" "producer_task" {
  name               = "${var.project_name}-producer-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_assume.json
}

resource "aws_iam_role_policy" "producer_kinesis" {
  name = "kinesis-put"
  role = aws_iam_role.producer_task.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["kinesis:PutRecord", "kinesis:PutRecords"]
      Resource = var.kinesis_stream_arn
    }]
  })
}

# api role - only needs dynamo read
resource "aws_iam_role" "api_task" {
  name               = "${var.project_name}-api-task"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_assume.json
}

resource "aws_iam_role_policy" "api_dynamo_read" {
  name = "dynamo-read"
  role = aws_iam_role.api_task.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["dynamodb:GetItem", "dynamodb:Scan", "dynamodb:Query"]
      Resource = var.dynamodb_table_arn
    }]
  })
}

# lambda role - kinesis read + dynamo write
# Needs the full set of stream-read actions (not just GetRecords) because the
# Lambda's event source mapping itself polls the stream using this role to
# describe/list shards and fetch iterators, not just to read records.
resource "aws_iam_role" "lambda" {
  name               = "${var.project_name}-lambda"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy" "lambda_kinesis" {
  name = "kinesis-read"
  role = aws_iam_role.lambda.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "kinesis:GetRecords",
        "kinesis:GetShardIterator",
        "kinesis:DescribeStream",
        "kinesis:DescribeStreamSummary",
        "kinesis:ListShards",
        "kinesis:ListStreams"
      ]
      Resource = var.kinesis_stream_arn
    }]
  })
}

resource "aws_iam_role_policy" "lambda_dynamo_write" {
  name = "dynamo-write"
  role = aws_iam_role.lambda.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["dynamodb:PutItem", "dynamodb:UpdateItem"]
      Resource = var.dynamodb_table_arn
    }]
  })
}

resource "aws_iam_role_policy" "lambda_logs" {
  name = "cloudwatch-logs"
  role = aws_iam_role.lambda.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = "*"
    }]
  })
}

# The producer/api ECS tasks use "awslogs" as their log driver (see the ecs
# module), but their task/execution roles had no logs permissions at all,
# so the tasks would fail to start. Every service that logs to CloudWatch
# needs this same policy, so it's defined once and attached to each role.
data "aws_iam_policy_document" "ecs_logs" {
  statement {
    effect    = "Allow"
    actions   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "producer_logs" {
  name   = "cloudwatch-logs"
  role   = aws_iam_role.producer_task.id
  policy = data.aws_iam_policy_document.ecs_logs.json
}

resource "aws_iam_role_policy" "api_logs" {
  name   = "cloudwatch-logs"
  role   = aws_iam_role.api_task.id
  policy = data.aws_iam_policy_document.ecs_logs.json
}
