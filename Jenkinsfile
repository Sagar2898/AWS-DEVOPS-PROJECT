
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'employee-management'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out source code from GitHub'
                checkout scm
            }
        }

        stage('Python Validation') {
            steps {
                echo 'Validating Flask application'

                sh '''
                    docker run --rm \
                    -v "$WORKSPACE/application/backend:/app" \
                    -w /app \
                    python:3.12-slim \
                    python -m py_compile app.py
                '''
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

        stage('Docker Image Verification') {
            steps {
                echo 'Verifying Docker image'

                sh '''
                    docker image inspect ${IMAGE_NAME}:${BUILD_NUMBER}
                '''
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Docker image built and verified!'
        }

        failure {
            echo 'FAILED: Check Jenkins console output.'
        }
    }
}
