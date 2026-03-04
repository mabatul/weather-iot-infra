output "producer_task_role_arn" {
  value = aws_iam_role.producer_task.arn
}

output "api_task_role_arn" {
  value = aws_iam_role.api_task.arn
}

output "lambda_role_arn" {
  value = aws_iam_role.lambda.arn
}
