// Jenkinsfile voor EasyDevOps (TBM week 5) - draait op de CI-server ITM-BUILD-01 (Windows)
pipeline {
    agent any
    triggers {
        githubPush()   // start de pipeline bij elke push via de GitHub-webhook
    }
    stages {
        stage('Info') {
            steps {
                echo "Build ${env.BUILD_NUMBER} van branch main"
                // provenance: wie heeft welke wijziging gedaan
                bat 'git log -1 --pretty=format:"%%h %%an: %%s"'
            }
        }
        stage('Build') {
            steps {
                echo 'Frontend EasyDevOps: bouwen met dotnet volgt in week 6'
                bat 'dir /b frontend\\EasyDevOps'
            }
        }
        stage('Test') {
            steps {
                echo 'Tests en securitytest volgen in week 6'
            }
        }
    }
    post {
        success { echo 'Pipeline geslaagd' }
        failure { echo 'Pipeline mislukt' }
    }
}
