terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }
}

// All AWS calls are redirected to Floci (a local AWS API emulator) via the
// `endpoints` block below, and credential/account validation is skipped
// since fake "test"/"test" credentials are used — this provider config only
// ever targets local infra, never real AWS.
provider "aws" {
  region                      = var.aws_region
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true

  endpoints {
    kinesis        = var.floci_endpoint
    dynamodb       = var.floci_endpoint
    lambda         = var.floci_endpoint
    ecs            = var.floci_endpoint
    ec2            = var.floci_endpoint
    s3             = var.floci_endpoint
    iam            = var.floci_endpoint
    cloudwatch     = var.floci_endpoint
    cloudwatchlogs = var.floci_endpoint
    sts            = var.floci_endpoint
  }
}
