output "cluster_arn" { value = aws_ecs_cluster.main.arn }
output "producer_task_def_arn" { value = aws_ecs_task_definition.producer.arn }
output "api_task_def_arn" { value = aws_ecs_task_definition.api.arn }
output "producer_service_name" { value = aws_ecs_service.producer.name }
output "api_service_name" { value = aws_ecs_service.api.name }
