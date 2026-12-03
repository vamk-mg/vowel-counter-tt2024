
pipeline {
    agent any

    tools {
        jdk 'JDK21'
        maven 'Maven3.10.2'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Check Tools') {
            steps {
                sh '''
                    echo "JAVA_HOME=$JAVA_HOME"
                    echo "PATH=$PATH"

                    java -version
                    javac -version
                    mvn -version

                    echo "Java and Maven configuration OK"
                '''
            }
        }

        stage('Build and Test') {
            steps {
                sh 'mvn clean verify'
            }
        }

        stage('Archive Application') {
            steps {
                archiveArtifacts(
                    artifacts: 'target/*.jar',
                    allowEmptyArchive: false
                )
            }
        }
    }

    post {
        always {
            junit(
                testResults: 'target/surefire-reports/*.xml',
                allowEmptyResults: true
            )
        }

        success {
            echo 'VowelCounter build successful!'
        }

        failure {
            echo 'VowelCounter build failed. Check Jenkins console logs.'
        }
    }
}
