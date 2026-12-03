pipeline {

    // Run on any available Jenkins agent.
    agent any

    // Configure required build tools in Jenkins.
    tools {
        jdk 'OpenJDK'
        maven 'Maven3.10.2'
    }

    // Global environment variables.
    environment {
        // Replace with your Docker Hub username.
        DOCKERHUB_REPO = 'goshtaspm/vowel-counter-tt2024'
    }

    stages {

        // Stage 1: Retrieve source code from GitHub.
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        // Stage 2: Check required tools.
        stage('Check Tools') {
            steps {
                sh 'java -version'
                sh 'mvn -version'
                sh 'git --version'
                sh 'docker --version'
                sh 'docker info'
            }
        }

        // Stage 3: Compile, test and package the application.
        stage('Build and Test') {
            steps {
                sh 'mvn -B clean verify'
            }
        }

        // Stage 4: Archive the generated JAR file.
        stage('Archive Application') {
            steps {
                archiveArtifacts(
                    artifacts: 'target/*.jar',
                    fingerprint: true
                )
            }
        }

     stage('Debug Environment') {
       steps {
        sh 'echo %PATH%'
        sh 'whoami'
        sh 'where docker'
       }
     }
        // Stage 5: Build the Docker image.
        stage('Build Docker Image') {
            steps {
                sh """
                    docker build ^
                    -t %DOCKERHUB_REPO%:%BUILD_NUMBER% ^
                    -t %DOCKERHUB_REPO%:latest ^
                    .
                """

                echo "Docker image built successfully!"
                echo "Image: ${DOCKERHUB_REPO}:${BUILD_NUMBER}"
            }
        }

        // Stage 6: Login to Docker Hub and push images.
        stage('Push to Docker Hub') {
            steps {
                script {

                    // Retrieve Docker Hub credentials from Jenkins.
                    withCredentials([
                        usernamePassword(
                            credentialsId: 'docker-credentials',
                            usernameVariable: 'DOCKERHUB_USERNAME',
                            passwordVariable: 'DOCKERHUB_PASSWORD'
                        )
                    ]) {

                        try {

                            // Authenticate with Docker Hub.
                            sh '''
                                echo %DOCKERHUB_PASSWORD% | docker login ^
                                -u "%DOCKERHUB_USERNAME%" ^
                                --password-stdin
                            '''

                            // Push the versioned image.
                            sh 'docker push %DOCKERHUB_REPO%:%BUILD_NUMBER%'

                            // Push the latest image.
                            sh 'docker push %DOCKERHUB_REPO%:latest'

                            echo 'Docker images pushed successfully!'

                        } finally {

                            // Logout from Docker Hub.
                            sh 'docker logout'
                        }
                    }
                }
            }
        }
    }

    // Actions executed after the pipeline stages.
    post {

        // Publish JUnit test results.
        always {
            junit(
                testResults: 'target/surefire-reports/*.xml',
                allowEmptyResults: true
            )
        }

        // Pipeline completed successfully.
        success {
            echo 'Vowel-Counter CI/CD pipeline completed successfully!'
            echo "Docker Hub image: ${DOCKERHUB_REPO}:latest"
            echo "Build version: ${DOCKERHUB_REPO}:${BUILD_NUMBER}"
        }

        // Pipeline failed.
        failure {
            echo 'Vowel-Counter CI/CD pipeline failed.'
            echo 'Check the Jenkins console output for details.'
        }
    }
}
