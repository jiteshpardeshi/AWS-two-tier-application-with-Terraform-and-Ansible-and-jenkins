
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
                            set +x

                            printf '{"db_password": "%s"}\\n' "$DB_PASSWORD" |
                            ssh -o StrictHostKeyChecking=no ec2-user@$ANSIBLE_HOST '
                                set -e

                                VAR_FILE=$(mktemp /home/ec2-user/deployment/vars.XXXXXX)
                                chmod 600 "$VAR_FILE"
                                trap "rm -f \\"$VAR_FILE\\"" EXIT

                                cat > "$VAR_FILE"

                                ansible-playbook \
                                -i /home/ec2-user/deployment/ansible/inventory.ini \
                                /home/ec2-user/deployment/ansible/site.yml \
                                --extra-vars "@$VAR_FILE"
                            '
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
