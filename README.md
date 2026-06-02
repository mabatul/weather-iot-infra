# weather-iot-infra

Terraform infrastructure for the IoT Weather Streaming project.
All AWS resources run locally on [Floci](https://github.com/floci-io/floci) — a free,
open-source AWS emulator. No cloud account, no auth token needed.

## Architecture

```
                     ┌─────────────────────── Docker Compose ────────────────────────┐
  Open-Meteo API     │                                                                │
  (free, no key)     │  ┌──────────┐    ┌──────────────────────────────────────────┐ │
        │            │  │  Floci   │    │  Jenkins :8080                           │ │
        ▼            │  │  :4566   │    │  Pipelines for each service repo         │ │
  [ECS: producer]────┼─▶│          │    └──────────────────────────────────────────┘ │
                     │  │ Kinesis  │                                                  │
                     │  │    ▼     │    ┌─────────┐   ┌──────────┐   ┌───────────┐  │
                     │  │ Lambda   │    │producer │   │   api    │   │ frontend  │  │
                     │  │    ▼     │    │(dotnet) │   │ :5000    │   │  :3000    │  │
                     │  │ DynamoDB │    └─────────┘   └──────────┘   └───────────┘  │
                     │  │    ▼     │                                                  │
                     │  │   API ───┼────────────────────────────────────────────────▶│
                     │  │    ▼     │                                                  │
                     │  │   S3     │                                                  │
                     │  └──────────┘                                                  │
                     └────────────────────────────────────────────────────────────────┘
```

## Project layout

```
weather-iot-infra/
├── docker-compose.yml       full local stack (floci, registry, jenkins, services)
├── docker.tfvars            endpoint overrides for Docker network context
├── Jenkinsfile              Terraform CI pipeline
├── main.tf / variables.tf / outputs.tf / provider.tf
├── scripts/
│   └── push-image.sh        helper: build + push to local registry
├── jenkins/
│   ├── Dockerfile           Jenkins LTS + dotnet 8 + node 20 + terraform + aws cli
│   └── plugins.txt          required Jenkins plugins
└── modules/
    ├── kinesis/             Kinesis Data Stream (1 shard, 24h retention)
    ├── dynamodb/            DynamoDB table + Streams
    ├── iam/                 least-privilege roles for each service
    ├── ecs/                 Fargate cluster + task definitions
    ├── lambda/              Lambda function + Kinesis event source mapping
    └── s3/                  S3 bucket for frontend static hosting
```

## Prerequisites

| Tool | Version | Purpose |
|------|---------|---------|
| Docker Desktop | latest | runs all services |
| Terraform | >= 1.5 | provisions AWS resources in Floci |
| AWS CLI | v2 | manual inspection + Lambda deploy |

> Terraform and AWS CLI are also available inside the Jenkins container,
> so you only need Docker to run everything.

## Quick start

### 1. Start the full stack

```bash
docker compose up -d --build
```

This starts Floci, the local registry, Jenkins, and all application services.
First build takes ~5 minutes (Jenkins image installs dotnet, node, terraform, aws cli).

| Service  | URL                       | Notes                          |
|----------|---------------------------|--------------------------------|
| Jenkins  | http://localhost:8080     | CI/CD pipelines                |
| API      | http://localhost:5000     | REST + SignalR                 |
| Frontend | http://localhost:3000     | Live dashboard                 |
| Floci    | http://localhost:4566     | AWS endpoint                   |
| Registry | localhost:5000            | local Docker images            |

### 2. Get the Jenkins initial admin password

```bash
docker exec $(docker compose ps -q jenkins) \
  cat /var/jenkins_home/secrets/initialAdminPassword
```

Open http://localhost:8080, paste the password, and install suggested plugins.

### 3. Create the five pipeline jobs in Jenkins

For each repo, create a **Pipeline** job and point it to the `Jenkinsfile`
in the repository root (Pipeline script from SCM → Git → local path or mounted path).

Run them in this order:

| # | Job | What it does |
|---|-----|-------------|
| 1 | `weather-iot-infra` | `terraform apply` — creates Kinesis, DynamoDB, IAM, ECS, S3 in Floci |
| 2 | `weather-iot-lambda` | builds + zips the .NET Lambda and deploys it to Floci |
| 3 | `weather-iot-producer` | Docker build → push → restart container |
| 4 | `weather-iot-api` | Docker build → push → restart container |
| 5 | `weather-iot-frontend` | npm build → Docker build → push → restart container |

### 4. Open the dashboard

```
http://localhost:3000
```

## Terraform modules

| Module | AWS Resource | Description |
|--------|-------------|-------------|
| `kinesis` | Kinesis Data Stream | `sensor-readings` stream, 1 shard, 24h retention |
| `dynamodb` | DynamoDB Table | sensor state table with Streams and TTL |
| `iam` | IAM Roles + Policies | least-privilege role per service |
| `ecs` | ECS Fargate Cluster | cluster + task definitions for producer and api |
| `lambda` | Lambda Function | Kinesis consumer, writes to DynamoDB |
| `s3` | S3 Bucket | static hosting for the React frontend |

## docker.tfvars

When Terraform runs from **inside the Docker network** (e.g. from the Jenkins
container), services resolve by name, not `localhost`. The `docker.tfvars`
file overrides the Floci endpoint for that context:

```hcl
floci_endpoint = "http://floci:4566"
```

The Jenkins pipeline automatically passes `-var-file=docker.tfvars`.
If you run Terraform directly from your machine, the default `http://localhost:4566` applies.

## Manual commands (without Jenkins)

```bash
# verify Floci has the AWS resources
aws --endpoint-url=http://localhost:4566 kinesis list-streams
aws --endpoint-url=http://localhost:4566 dynamodb list-tables

# rebuild a single service after a code change
docker compose build producer && docker compose restart producer

# tail logs
docker compose logs -f producer
docker compose logs -f api
```
