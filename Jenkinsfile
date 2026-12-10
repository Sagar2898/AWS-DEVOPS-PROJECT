
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'employee-management'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Source code is checked out from GitHub'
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
                echo 'Validating Python application inside Docker image'

                sh '''
                    docker run --rm \
                    ${IMAGE_NAME}:${BUILD_NUMBER} \
                    python -m py_compile app.py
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

