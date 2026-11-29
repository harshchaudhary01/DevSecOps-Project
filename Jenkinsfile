pipeline{
    agent any
    tools{
        jdk 'jdk'
        nodejs 'node22'
    }
    environment {
        SCANNER_HOME = tool 'sonar-scanner'
        IMAGE_REPOSITORY = 'harshchaudhary01/devsecops-project'
    }
    stages {
        stage('clean workspace'){
            steps{
                cleanWs()
            }
        }
        stage('Checkout from Git'){
            steps{
                git branch: 'main', credentialsId: 'github-token', url: 'https://github.com/harshchaudhary01/DevSecOps-Project'
            }
        }
        stage("Sonarqube Analysis "){
            steps{
                withSonarQubeEnv('SonarQube') {
                    sh ''' $SCANNER_HOME/bin/sonar-scanner \
                    -Dsonar.projectBaseDir=Application-Code \
                    -Dsonar.projectName=ClipVault \
                    -Dsonar.projectKey=ClipVault '''
                }
            }
        }
        stage("quality gate"){
           steps {
                script {
                    waitForQualityGate abortPipeline: false, credentialsId: 'Sonar-token' 
                }
            } 
        }
        stage('Install Dependencies') {
            steps {
                dir('Application-Code') {
                    sh 'npm ci'
                }
            }
        }        
        stage('TRIVY FS SCAN') {
            steps {
                sh "trivy fs . > trivyfs.txt"
            }
        }
        stage("Docker Build & Push"){
            steps{
                script{
                   withDockerRegistry(credentialsId: 'docker', toolName: 'docker'){   
                       sh 'docker build -t "$IMAGE_REPOSITORY:$BUILD_NUMBER" -t "$IMAGE_REPOSITORY:latest" .'
                       sh 'docker push "$IMAGE_REPOSITORY:$BUILD_NUMBER"'
                       sh 'docker push "$IMAGE_REPOSITORY:latest"'
                    }
                }
            }
        }
        stage("TRIVY"){
            steps{
                sh 'trivy image "$IMAGE_REPOSITORY:$BUILD_NUMBER" > trivyimage.txt'
            }
        }
        stage('Deploy to EKS Cluster') {
            steps {
                dir('kubernetes') {
                script {
                    sh '''
                    echo "Verifying AWS credentials..."
                    aws sts get-caller-identity

                    echo "Configuring kubectl for EKS cluster..."
                    aws eks update-kubeconfig --region ap-south-1 --name Cloudaseem

                    echo "Verifying kubeconfig..."
                    kubectl config view

                    echo "Deploying application to EKS..."
                    kubectl apply -f manifest.yml
                    kubectl set image deployment/clipvault-deployment \
                      clipvault-container="$IMAGE_REPOSITORY:$BUILD_NUMBER"
                    kubectl rollout status deployment/clipvault-deployment
                    
                    echo "Verifying deployment..."
                    kubectl get pods
                    kubectl get svc
                    '''
                }
            }
         }
    
       }

    }
    post {
    always {
        script {
            def buildStatus = currentBuild.currentResult
            def buildUser = currentBuild.getBuildCauses('hudson.model.Cause$UserIdCause')[0]?.userId ?: 'Github User'
            
            emailext (
                subject: "Pipeline ${buildStatus}: ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                body: """
                    <p>This is a Jenkins ClipVault CI/CD pipeline status.</p>
                    <p>Project: ${env.JOB_NAME}</p>
                    <p>Build Number: ${env.BUILD_NUMBER}</p>
                    <p>Build Status: ${buildStatus}</p>
                    <p>Started by: ${buildUser}</p>
                    <p>Build URL: <a href="${env.BUILD_URL}">${env.BUILD_URL}</a></p>
                """,
                to: 'harshcareer01@gmail.com',
                from: 'harshcareer01@gmail.com',
                replyTo: 'harshcareer01@gmail.com',
                mimeType: 'text/html',
                attachmentsPattern: 'trivyfs.txt,trivyimage.txt'
            )
           }
       }

    }

}
