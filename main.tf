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

