variable "aws_region" {
  description = "AWS region to use"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name prefix for all resources"
  type        = string
  default     = "weather-iot"
}

variable "floci_endpoint" {
  description = "Floci local endpoint URL"
  type        = string
  default     = "http://localhost:4566"
}

variable "local_registry" {
  description = "Local docker registry for ECS images"
  type        = string
  default     = "localhost:5000"
}
