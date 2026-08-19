// Module composition order below follows the data pipeline dependency chain:
// kinesis/dynamodb (data stores) -> iam (needs their ARNs) -> vpc (network) ->
// ecs (needs iam roles + vpc networking) -> lambda (needs iam + kinesis) -> s3 (independent, frontend hosting).
module "kinesis" {
  source       = "./modules/kinesis"
  project_name = var.project_name
}

module "dynamodb" {
  source       = "./modules/dynamodb"
  project_name = var.project_name
}

module "iam" {
  source             = "./modules/iam"
  project_name       = var.project_name
  kinesis_stream_arn = module.kinesis.stream_arn
  dynamodb_table_arn = module.dynamodb.table_arn
}

module "vpc" {
  source       = "./modules/vpc"
  project_name = var.project_name
}

module "ecs" {
  source              = "./modules/ecs"
  project_name        = var.project_name
  local_registry      = var.local_registry
  producer_role_arn   = module.iam.producer_task_role_arn
  api_role_arn        = module.iam.api_task_role_arn
  kinesis_stream_name = module.kinesis.stream_name
  dynamodb_table_name = module.dynamodb.table_name
  aws_region          = var.aws_region
  floci_endpoint      = var.floci_endpoint
  subnet_ids          = [module.vpc.public_subnet_id]
  security_group_id   = module.vpc.ecs_security_group_id
}

module "lambda" {
  source              = "./modules/lambda"
  project_name        = var.project_name
  lambda_role_arn     = module.iam.lambda_role_arn
  kinesis_stream_arn  = module.kinesis.stream_arn
  dynamodb_table_name = module.dynamodb.table_name
  aws_region          = var.aws_region
  floci_endpoint      = var.floci_endpoint
}

module "s3" {
  source       = "./modules/s3"
  project_name = var.project_name
}

