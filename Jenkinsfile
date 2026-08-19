pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        AWS_ACCESS_KEY_ID     = 'test'
        AWS_SECRET_ACCESS_KEY = 'test'
        AWS_DEFAULT_REGION    = 'us-east-1'
    }

    stages {
        stage('Init') {
            steps {
                dir('/workspace/infra') {
                    sh 'terraform init -input=false'
                }
            }
        }

        stage('Plan') {
            steps {
                dir('/workspace/infra') {
                    // Only the data-plane resources the app containers need.
                    // ECS/VPC/S3 are skipped: producer/api run via docker-compose,
                    // not Fargate. Lambda is deployed by the weather-iot-lambda pipeline.
                    sh '''
                        terraform plan -var-file=docker.tfvars -out=tfplan \
                            -target=module.kinesis \
                            -target=module.dynamodb \
                            -target=module.iam
                    '''
                }
            }
        }

        stage('Apply') {
            steps {
                dir('/workspace/infra') {
                    sh 'terraform apply -auto-approve tfplan'
                }
            }
        }
    }

    post {
        success { echo 'infrastructure applied successfully' }
        failure { echo 'terraform apply failed - check the logs above' }
    }
}
