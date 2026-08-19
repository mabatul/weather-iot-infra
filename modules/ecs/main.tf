resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-cluster"

  tags = {
    Project = var.project_name
  }
}

resource "aws_ecs_task_definition" "producer" {
  family                   = "${var.project_name}-producer"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512
  # Same role used for both task and execution role: this stack only targets
  # Floci (local AWS emulator), so the extra permissions boundary that
  # separating task/execution roles gives you in real AWS isn't needed here.
  task_role_arn            = var.producer_role_arn
  execution_role_arn       = var.producer_role_arn

  container_definitions = jsonencode([{
    name  = "producer"
    image = "${var.local_registry}/weather-producer:latest"
    environment = [
      { name = "AWS_DEFAULT_REGION", value = var.aws_region },
      { name = "AWS_ACCESS_KEY_ID", value = "test" },
      { name = "AWS_SECRET_ACCESS_KEY", value = "test" },
      { name = "AWS_ENDPOINT_URL", value = var.floci_endpoint },
      { name = "KINESIS_STREAM_NAME", value = var.kinesis_stream_name }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"  = "/ecs/${var.project_name}/producer"
        "awslogs-region" = var.aws_region
      }
    }
  }])
}

resource "aws_ecs_task_definition" "api" {
  family                   = "${var.project_name}-api"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512
  task_role_arn            = var.api_role_arn
  execution_role_arn       = var.api_role_arn

  container_definitions = jsonencode([{
    name         = "api"
    image        = "${var.local_registry}/weather-api:latest"
    portMappings = [{ containerPort = 5000, protocol = "tcp" }]
    environment = [
      { name = "AWS_DEFAULT_REGION", value = var.aws_region },
      { name = "AWS_ACCESS_KEY_ID", value = "test" },
      { name = "AWS_SECRET_ACCESS_KEY", value = "test" },
      { name = "AWS_ENDPOINT_URL", value = var.floci_endpoint },
      { name = "DYNAMODB_TABLE_NAME", value = var.dynamodb_table_name }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"  = "/ecs/${var.project_name}/api"
        "awslogs-region" = var.aws_region
      }
    }
  }])
}

resource "aws_ecs_service" "producer" {
  name            = "${var.project_name}-producer"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.producer.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [var.security_group_id]
    assign_public_ip = true
  }

  # Forces a new deployment on every apply so the service always picks up
  # the ":latest" image tag pushed by the Jenkins pipeline, since ECS
  # otherwise won't redeploy on an unchanged task definition.
  force_new_deployment = true

  tags = {
    Project = var.project_name
  }
}

resource "aws_ecs_service" "api" {
  name            = "${var.project_name}-api"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.api.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [var.security_group_id]
    assign_public_ip = true
  }

  force_new_deployment = true

  tags = {
    Project = var.project_name
  }
}
