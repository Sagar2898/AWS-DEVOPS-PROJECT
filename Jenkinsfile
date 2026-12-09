
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                echo 'Starting Employee Management CI/CD Pipeline'
                echo 'Connecting to GitHub repository'
            }
        }

        stage('Build') {
            steps {
                echo 'Application build stage started'
                echo 'Preparing Flask application'
            }
        }

        stage('Test') {
            steps {
                echo 'Application testing stage started'
                echo 'Employee Management application is ready'
            }
        }
    }

    post {
        success {
            echo 'CI/CD Pipeline completed successfully!'
        }

        failure {
            echo 'CI/CD Pipeline failed. Please check the logs.'
        }
    }
}
