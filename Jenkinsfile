
pipeline {
    agent any

    environment {
        ANSIBLE_HOST = '172.31.21.24'
        DEPLOY_DIR = '/home/ec2-user/deployment'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out GitHub repository'
                checkout scm
            }
        }

        stage('Prepare Deployment') {
            steps {
                sh '''
                    ssh -o StrictHostKeyChecking=no ec2-user@$ANSIBLE_HOST \
                    "mkdir -p $DEPLOY_DIR/app $DEPLOY_DIR/ansible"

                    scp -r app/. ec2-user@$ANSIBLE_HOST:$DEPLOY_DIR/app/

                    scp -r ansible/. ec2-user@$ANSIBLE_HOST:$DEPLOY_DIR/ansible/
                '''
            }
        }

        stage('Deploy Application') {
            steps {
                withCredentials([
                    string(
                        credentialsId: 'db-password',
                        variable: 'DB_PASSWORD'
                    )
                ]) {
                    sh '''
                        ssh ec2-user@$ANSIBLE_HOST \
                        "ansible-playbook \
                        -i $DEPLOY_DIR/ansible/inventory.ini \
                        $DEPLOY_DIR/ansible/site.yml \
                        --extra-vars 'db_password=$DB_PASSWORD'"
                    '''
                }
            }
        }

        stage('Verify Application') {
            steps {
                sh '''
                    curl -f http://44.222.75.130
                '''
            }
        }
    }
}
