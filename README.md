# weather-iot-infra

Terraform infrastructure for the weather IoT streaming project.
Runs entirely on [Floci](https://github.com/floci-io/floci) — a local AWS emulator,
no cloud account needed.

## Prerequisites

- Docker + Docker Compose
- Terraform >= 1.5
- AWS CLI (for manual inspection)

## Local setup

### 1. Start Floci and the local Docker registry

```bash
docker compose up -d
```

Floci will be available at `http://localhost:4566`.
The local image registry will be at `localhost:5000`.

### 2. Apply the infrastructure

```bash
terraform init
terraform apply
```

All resources are created against Floci. Credentials are ignored,
any non-empty value works.

### 3. Build and push service images

Build each service image and push it to the local registry before
starting the ECS tasks.

```bash
# from the infra repo root
./scripts/push-image.sh weather-producer latest
./scripts/push-image.sh weather-api latest
```

The scripts expect the service repos to be siblings of this directory:

```
C:\Workspace\AI\Projects\
  weather-iot-infra\     <- here
  weather-iot-producer\
  weather-iot-api\
  weather-iot-lambda\
  weather-iot-frontend\
```

### 4. Deploy the Lambda

Build and zip the Lambda function from `weather-iot-lambda`, then
copy the zip to `modules/lambda/placeholder.zip` and re-run `terraform apply`.

## Architecture

```
Open-Meteo API
      |
[ECS: producer]  ->  Kinesis stream  ->  [Lambda: processor]  ->  DynamoDB
                                                                       |
                                                               [ECS: api server]
                                                                       |
                                                                  S3 frontend
```

## Services

| Module      | AWS Resource          | Description                         |
|-------------|----------------------|-------------------------------------|
| kinesis     | Kinesis Data Stream   | sensor-readings, 1 shard, 24h TTL   |
| dynamodb    | DynamoDB table        | current sensor state, streams on    |
| iam         | IAM roles/policies    | least-privilege per service         |
| ecs         | ECS Fargate cluster   | producer + api task definitions     |
| lambda      | Lambda function       | Kinesis consumer -> DynamoDB writer |
| s3          | S3 bucket             | frontend static hosting             |
