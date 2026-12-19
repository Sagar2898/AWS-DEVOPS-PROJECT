
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'employee-management'
        DOCKERHUB_USER = 'sagardocker1777'
        AWS_REGION = 'ap-south-1'
        EC2_INSTANCE_ID = 'i-0d63cd05f8b6fbc7c'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Docker Build') {
            steps {
                sh '''
                    docker build \
                    -t ${IMAGE_NAME}:${BUILD_NUMBER} \
                    -t ${IMAGE_NAME}:latest \
                    -f application/backend/Dockerfile \
                    application/backend
                '''
            }
        }

        stage('Python Validation') {
            steps {
                sh '''
                    docker run --rm \
                    ${IMAGE_NAME}:${BUILD_NUMBER} \
                    python -m py_compile app.py
                '''
            }
        }

        stage('Docker Image Verification') {
            steps {
                sh '''
                    docker image inspect ${IMAGE_NAME}:${BUILD_NUMBER}
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DH_USER',
                        passwordVariable: 'DH_TOKEN'
                    )
                ]) {
                    sh '''
                        set -eu
                        trap 'docker logout >/dev/null 2>&1 || true' EXIT

                        echo "$DH_TOKEN" | docker login \
                        -u "$DH_USER" --password-stdin

                        docker tag ${IMAGE_NAME}:${BUILD_NUMBER} \
                        ${DOCKERHUB_USER}/${IMAGE_NAME}:${BUILD_NUMBER}

                        docker tag ${IMAGE_NAME}:latest \
                        ${DOCKERHUB_USER}/${IMAGE_NAME}:latest

                        docker push ${DOCKERHUB_USER}/${IMAGE_NAME}:${BUILD_NUMBER}
                        docker push ${DOCKERHUB_USER}/${IMAGE_NAME}:latest
                    '''
                }
            }
        }

        stage('Deploy to AWS EC2 using SSM') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'aws-jenkins-credentials',
                        usernameVariable: 'AWS_ACCESS_KEY_ID',
                        passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                    )
                ]) {
                    sh '''
                        set -eu

                        export AWS_DEFAULT_REGION="${AWS_REGION}"

                        cat > /tmp/ssm-deploy.json <<EOF
{
  "InstanceIds": ["${EC2_INSTANCE_ID}"],
  "DocumentName": "AWS-RunShellScript",
  "Parameters": {
    "commands": [
      "set -e",
      "cd /opt/employee-management",
      "sed -i 's|^ *image: sagardocker1777/employee-management:.*|    image: sagardocker1777/employee-management:${BUILD_NUMBER}|' docker-compose.yml",
      "docker compose pull backend",
      "docker compose up -d --no-deps backend",
      "curl -fsS http://localhost/health"
    ]
  }
}
EOF

                        COMMAND_ID=$(aws ssm send-command \
                            --cli-input-json file:///tmp/ssm-deploy.json \
                            --query "Command.CommandId" \
                            --output text)

                        echo "SSM Command ID: $COMMAND_ID"

                        for i in $(seq 1 36); do

                            STATUS=$(aws ssm get-command-invocation \
                                --command-id "$COMMAND_ID" \
                                --instance-id "$EC2_INSTANCE_ID" \
                                --query "Status" \
                                --output text 2>/dev/null || true)

                            echo "Deployment status: $STATUS"

                            if [ "$STATUS" = "Success" ]; then
                                aws ssm get-command-invocation \
                                    --command-id "$COMMAND_ID" \
                                    --instance-id "$EC2_INSTANCE_ID" \
                                    --query "StandardOutputContent" \
                                    --output text
                                rm -f /tmp/ssm-deploy.json
                                exit 0
                            fi

                            case "$STATUS" in
                                Failed|TimedOut|Cancelled|Undeliverable|Terminated)
                                    aws ssm get-command-invocation \
                                        --command-id "$COMMAND_ID" \
                                        --instance-id "$EC2_INSTANCE_ID" \
                                        --query "StandardErrorContent" \
                                        --output text || true
                                    exit 1
                                    ;;
                            esac

                            sleep 5
                        done

                        echo "SSM deployment timed out."
                        exit 1
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Build, validation, Docker Hub push and AWS EC2 deployment completed!'
        }

        failure {
            echo 'FAILED: Check Jenkins Console Output.'
        }
    }
}
