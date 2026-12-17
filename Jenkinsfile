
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
                sshagent(credentials: ['ansible-ssh-key']) {
                    sh '''
                        ssh -o StrictHostKeyChecking=no ec2-user@$ANSIBLE_HOST \
                        "mkdir -p $DEPLOY_DIR/app $DEPLOY_DIR/ansible"

                        scp -o StrictHostKeyChecking=no -r app/. \
                        ec2-user@$ANSIBLE_HOST:$DEPLOY_DIR/app/

                        scp -o StrictHostKeyChecking=no -r ansible/. \
                        ec2-user@$ANSIBLE_HOST:$DEPLOY_DIR/ansible/
                    '''
                }
            }
        }

        stage('Deploy Application') {
            steps {
                sshagent(credentials: ['ansible-ssh-key']) {
                    withCredentials([
                        string(
                            credentialsId: 'db-password',
                            variable: 'DB_PASSWORD'
                        )
                    ]) {
                        sh '''
                            ssh -o StrictHostKeyChecking=no ec2-user@$ANSIBLE_HOST \
                            "ansible-playbook \
                            -i $DEPLOY_DIR/ansible/inventory.ini \
                            $DEPLOY_DIR/ansible/site.yml \
                            --extra-vars @/dev/stdin" <<EOF
                            {"db_password":"$DB_PASSWORD"}
EOF
                        '''
                    }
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
