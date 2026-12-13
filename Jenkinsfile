// Task 3: CI/CD in Jenkins.
// Triggered by a GitHub webhook (push) - see jenkins/README.md.
pipeline {
    agent any

    triggers {
        githubPush()          // webhook from GitHub
        pollSCM('H/5 * * * *') // fallback if the webhook can't reach Jenkins
    }

    environment {
        // same project name as the stack started by hand, so Jenkins updates it instead of starting a second copy
        COMPOSE_PROJECT_NAME = 'teachua-devops'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    stages {
        stage('Checkout') {
            steps { checkout scm }
        }

        stage('Backend: test') {
            steps {
                dir('backend') {
                    sh 'docker run --rm -v "$PWD":/app -v maven-repo:/root/.m2 -w /app maven:3.9-eclipse-temurin-17 mvn -B test'
                }
            }
            post {
                always {
                    // maven runs as root in the container: give target/ back to the jenkins user
                    sh 'docker run --rm -v "$PWD/backend":/app alpine chown -R $(id -u):$(id -g) /app/target || true'
                    junit allowEmptyResults: true, testResults: 'backend/target/surefire-reports/*.xml'
                }
            }
        }

        stage('Build images') {
            steps {
                // .env with real passwords lives only on the server, in Jenkins credentials
                withCredentials([file(credentialsId: 'teachua-env', variable: 'ENV_FILE')]) {
                    sh 'cp "$ENV_FILE" .env'
                }
                sh 'docker compose build'
            }
        }

        stage('Deploy') {
            when { expression { env.BRANCH_NAME == null || env.BRANCH_NAME == 'main' } }
            steps {
                sh 'docker compose -f docker-compose.yml -f monitoring/docker-compose.monitoring.yml up -d --remove-orphans'
            }
        }

        stage('Smoke test') {
            when { expression { env.BRANCH_NAME == null || env.BRANCH_NAME == 'main' } }
            steps {
                // the VM is slow: backend can need several minutes to start
                retry(40) {
                    sleep 10
                    sh 'curl -fsS http://localhost:8080/dev/actuator/health'
                }
                sh 'curl -fsS -o /dev/null http://localhost:8088/dev/'
            }
        }
    }

    post {
        always { sh 'rm -f .env' }
    }
}
