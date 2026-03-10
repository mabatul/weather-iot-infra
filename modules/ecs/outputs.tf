output "cluster_arn" { value = aws_ecs_cluster.main.arn }
output "producer_task_def_arn" { value = aws_ecs_task_definition.producer.arn }
output "api_task_def_arn" { value = aws_ecs_task_definition.api.arn }
