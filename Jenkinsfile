
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'employee-management'
        DOCKERHUB_USER = 'sagardocker1777'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Source code checked out from GitHub'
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

        stage('Deploy to Application') {
            steps {
                sh '''
                    cd /var/jenkins-project/application/backend

                    docker compose pull backend

                    docker compose up -d backend

                    docker compose ps
                '''
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Build, validation, Docker Hub push and deployment completed!'
        }

        failure {
            echo 'FAILED: Check Jenkins Console Output.'
        }
    }
}
