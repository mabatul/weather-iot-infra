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
                    sh 'terraform plan -var-file=docker.tfvars -out=tfplan'
                }
            }
        }

        stage('Apply') {
            steps {
                dir('/workspace/infra') {
                    // lambda module is excluded here - deployed by weather-iot-lambda pipeline
                    sh '''
                        terraform apply -auto-approve tfplan \
                            -target=module.kinesis \
                            -target=module.dynamodb \
                            -target=module.iam \
                            -target=module.ecs \
                            -target=module.s3
                    '''
                }
            }
        }
    }

    post {
        success { echo 'infrastructure applied successfully' }
        failure { echo 'terraform apply failed - check the logs above' }
    }
}
