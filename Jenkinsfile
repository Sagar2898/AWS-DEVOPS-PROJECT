
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'employee-management'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Source code checked out from GitHub'
            }
        }

        stage('Docker Build') {
            steps {
                echo 'Building Employee Management Docker image'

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
                echo 'Validating Python application'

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
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        set -eu

                        trap 'docker logout >/dev/null 2>&1 || true' EXIT

                        docker login \
                        -u "$DOCKERHUB_USER" \
                        --password-stdin <<EOF
$DOCKERHUB_TOKEN
EOF

                        docker tag ${IMAGE_NAME}:${BUILD_NUMBER} \
                        "$DOCKERHUB_USER/${IMAGE_NAME}:${BUILD_NUMBER}"

                        docker tag ${IMAGE_NAME}:latest \
                        "$DOCKERHUB_USER/${IMAGE_NAME}:latest"

                        docker push "$DOCKERHUB_USER/${IMAGE_NAME}:${BUILD_NUMBER}"

                        docker push "$DOCKERHUB_USER/${IMAGE_NAME}:latest"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Application image published to Docker Hub!'
        }

        failure {
            echo 'FAILED: Check Jenkins Console Output.'
        }
    }
}
