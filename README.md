# weather-iot-infra

Terraform infrastructure for the weather IoT streaming project.
Targets Floci (local AWS emulator) at http://localhost:4566.

## Structure

```
modules/
  kinesis/    - sensor-readings stream
  dynamodb/   - sensor state table
  iam/        - roles and policies
  ecs/        - cluster and task definitions
  lambda/     - stream processor function
  s3/         - frontend static hosting
```

WIP - adding modules as the project takes shape.
