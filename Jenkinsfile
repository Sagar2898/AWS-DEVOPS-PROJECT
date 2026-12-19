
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
                git branch: 'main',
                    url: 'https://github.com/Sagar2898/AWS-DEVOPS-PROJECT.git'
            }
        }

        stage('Docker Build') {
            steps {
                dir('application/backend') {
                    sh '''
                        docker build -t ${IMAGE_NAME}:${BUILD_NUMBER} .
                        docker tag ${IMAGE_NAME}:${BUILD_NUMBER} ${DOCKERHUB_USER}/${IMAGE_NAME}:${BUILD_NUMBER}
                        docker tag ${IMAGE_NAME}:${BUILD_NUMBER} ${DOCKERHUB_USER}/${IMAGE_NAME}:latest
                    '''
                }
            }
        }

        stage('Python Validation') {
            steps {
                dir('application/backend') {
                    sh 'python3 -m py_compile app.py'
                }
            }
        }

        stage('Docker Image Verification') {
            steps {
                sh 'docker image inspect ${DOCKERHUB_USER}/${IMAGE_NAME}:${BUILD_NUMBER}'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKERHUB_USERNAME',
                    passwordVariable: 'DOCKERHUB_PASSWORD'
                )]) {
                    sh '''
                        echo "$DOCKERHUB_PASSWORD" | docker login -u "$DOCKERHUB_USERNAME" --password-stdin
                        docker push ${DOCKERHUB_USER}/${IMAGE_NAME}:${BUILD_NUMBER}
                        docker push ${DOCKERHUB_USER}/${IMAGE_NAME}:latest
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to AWS EC2') {
            steps {
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: 'aws-credentials',
                    accessKeyVariable: 'AWS_ACCESS_KEY_ID',
                    secretKeyVariable: 'AWS_SECRET_ACCESS_KEY'
                ]]) {
                    sh '''
                        aws ssm send-command \
                            --instance-ids ${EC2_INSTANCE_ID} \
                            --document-name "AWS-RunShellScript" \
                            --parameters "commands=[
                                \\"cd /opt/employee-management\\",
                                \\"docker compose pull backend\\",
                                \\"docker compose up -d --no-deps backend\\",
                                \\"for i in $(seq 1 12); do if curl -fsS http://localhost/health; then exit 0; fi; sleep 5; done; echo 'Health check failed'; exit 1\\"
                            ]" \
                            --region ${AWS_REGION} \
                            --output text
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'CI/CD pipeline completed successfully!'
        }
        failure {
            echo 'CI/CD pipeline failed. Check the console output.'
        }
    }
}
