# AWS Two-Tier Application Deployment using Terraform, Ansible and Jenkins

## Project Overview

This project demonstrates the deployment of a two-tier Student Management System on AWS using Infrastructure as Code (IaC), configuration management, and CI/CD automation.

Terraform provisions the AWS infrastructure, Ansible configures the web and database servers, and Jenkins automates deployments whenever changes are pushed to GitHub.

The application allows users to add and view student records through a web interface connected to a MariaDB database.

## Architecture

The project uses two separate VPCs:

- **Management VPC (Created Manually):** Hosts the Jenkins and Ansible servers used for CI/CD automation and configuration management.
- **Application VPC (Created using Terraform):** Hosts the web server and database server.
- **VPC Peering:** Enables private communication between the management and application VPCs.

The Jenkins and Ansible servers are already provisioned in the Management VPC. Terraform is responsible for creating and managing the application infrastructure.

## Architecture Diagram

This diagram represents the complete project architecture, including
the management VPC, application VPC, VPC peering, Terraform
infrastructure provisioning, Ansible configuration management,
and Jenkins CI/CD automation.
![](./screenshot/architecture-diagram.png)

### Network Configuration

| Component | Configuration |
|---|---|
| AWS Region | us-east-1 |
| Management VPC | 172.31.0.0/16 |
| Application VPC | 10.0.0.0/16 |
| Public Subnet | 10.0.1.0/24 |
| Private Subnet | 10.0.2.0/24 |
| Web Server | Public subnet |
| Database Server | Private subnet |
| Connectivity | VPC Peering |

## Technologies Used

| Technology | Purpose |
|---|---|
| AWS EC2 | Virtual servers |
| AWS VPC | Network isolation |
| VPC Peering | Communication between VPCs |
| Terraform | Infrastructure provisioning |
| Ansible | Server configuration and deployment |
| Jenkins | CI/CD automation |
| Git and GitHub | Source code management |
| GitHub Webhook | Automatic pipeline triggering |
| Python | Application development |
| Flask | Web framework |
| MariaDB | Database |
| Nginx | Web server and reverse proxy |
| Linux | Server administration |

## Project Structure

```text
automated_two_tier_project/
├── ansible/
│   ├── inventory.ini
│   └── site.yml
├── app/
│   ├── app.py
│   ├── requirements.txt
│   └── templates/
│       └── index.html
├── modules/
│   ├── main.tf
│   ├── output.tf
│   └── variable.tf
├── .gitignore
├── .terraform.lock.hcl
├── main.tf
└── Jenkinsfile
```

## How the Project Works

### 1. Infrastructure Provisioning with Terraform

Terraform provisions the application infrastructure in AWS, including:

- Application VPC.
- Public and private subnets.
- Internet Gateway.
- Route tables and associations.
- VPC Peering connection.
- Security groups.
- Web EC2 instance.
- Database EC2 instance.

Terraform modules organize the infrastructure configuration.

![Terraform Infrastructure](./screenshot/terraform-infra.png)

### 2. Server Configuration with Ansible

Ansible connects to the web and database servers through SSH.

**Database server configuration:**

- Install MariaDB.
- Start and enable the database service.
- Create the application database.
- Create the database user.
- Create the students table.

**Web server configuration:**

- Install Nginx and Python.
- Create the application directory.
- Copy Flask application files.
- Create a Python virtual environment.
- Install application dependencies.
- Configure the Flask systemd service.
- Configure Nginx as a reverse proxy.

Flask runs on port 5000, while Nginx listens on port 80.


![Ansible Deployment](./screenshot/ansible-deployement.png)

### 3. Jenkins CI/CD Pipeline

Jenkins automates application deployment using the `Jenkinsfile`.

The pipeline contains four stages:

1. **Checkout:** Jenkins downloads the latest source code from GitHub.
2. **Prepare Deployment:** Jenkins connects to the Ansible server using SSH credentials and transfers the application and Ansible files.
3. **Deploy Application:** Jenkins passes the database password from Jenkins Credentials to Ansible, which configures the web and database servers.
4. **Verify Application:** Jenkins checks whether the application responds successfully.

The verification stage uses:

```bash
curl -f http://YOUR-WEB-SERVER-PUBLIC-IP
```

**Screenshot: Jenkins Pipeline**

<!-- Add screenshot: screenshots/jenkins-build-success.png -->

![Jenkins Pipeline](./screenshot/jenkins-pipeline.png)

### 4. GitHub Webhook Integration

A GitHub webhook triggers Jenkins automatically whenever a push is made to the repository.

Workflow:

1. Developer makes changes to the application.
2. Changes are committed and pushed to GitHub.
3. GitHub sends a webhook notification to Jenkins.
4. Jenkins automatically starts the pipeline.
5. Jenkins checks out the latest code.
6. Ansible deploys the updated application.
7. Jenkins verifies the application response.

**Screenshot: GitHub Webhook**

<!-- Add screenshot: screenshots/github-webhook-success.png -->

![GitHub Webhook](./screenshot/added-webhook.png)

### Automatic Jenkins Build

<!-- Add screenshot: screenshots/jenkins-automatic-build.png -->

![Automatic Jenkins Build](./screenshot/automaatic-jenkins-build.png)

## Application Screenshots

The deployed Student Management System provides a web interface to add and view student records.

<!-- Add screenshot: screenshots/two-tier-application-running.png -->

![Student Management System](./screenshot/application.png)

## Automatic Deployment Verification

The CI/CD pipeline was tested by making changes to the application code and pushing them to the GitHub repository.

After the push, the configured GitHub webhook automatically triggered Jenkins.

The pipeline successfully completed all four stages:

1. **Checkout:** Retrieved the latest source code from GitHub.
2. **Prepare Deployment:** Transferred application and Ansible files to the Ansible server.
3. **Deploy Application:** Used Ansible to configure the web and database servers and deploy the updated application.
4. **Verify Application:** Checked the application response to confirm successful deployment.

No manual Jenkins build trigger was required.

### Automatic Jenkins Build

![Automatic Jenkins Build](./screenshot/automaatic-jenkins-build.png)

### Updated Application After Deployment

![Updated Application](./screenshot/updated-application.png)

## How to Run the Project

### Prerequisites

- AWS account.
- AWS CLI configured.
- Terraform installed.
- Git installed.
- Jenkins server.
- Ansible server.
- SSH key pair for EC2 access.
- GitHub repository.

### Step 1: Clone the Repository

```bash
git clone https://github.com/jiteshpardeshi/AWS-two-tier-application-with-Terraform-and-Ansible-and-jenkins.git

cd AWS-two-tier-application-with-Terraform-and-Ansible-and-jenkins
```

### Step 2: Configure Terraform

Update the required AWS region, AMI, key pair and other infrastructure settings for your environment.

Initialize Terraform:

```bash
terraform init
```

Review the infrastructure plan:

```bash
terraform plan
```

Create the infrastructure:

```bash
terraform apply
```

### Step 3: Configure Ansible

Update the Ansible inventory with the private IP addresses of the web and database servers.

Check connectivity:

```bash
ansible all -i ansible/inventory.ini -m ping
```

Run the playbook:

```bash
ansible-playbook -i ansible/inventory.ini ansible/site.yml
```

The playbook requires the database password through the `db_password` variable. Do not commit the password to Git.

### Step 4: Configure Jenkins

1. Install the required Jenkins plugins.
2. Configure GitHub credentials.
3. Configure SSH credentials for the Ansible server.
4. Add the database password as a Jenkins Secret Text credential.
5. Create a Pipeline job.
6. Connect the GitHub repository.
7. Configure the pipeline to use the repository's `Jenkinsfile`.

### Step 5: Configure GitHub Webhook

In the GitHub repository:

1. Open **Settings → Webhooks**.
2. Add a webhook using your Jenkins public URL:

```text
http://YOUR-JENKINS-PUBLIC-IP:8080/github-webhook/
```

3. Select `application/json` as the content type.
4. Select the push event.
5. Save the webhook.

Enable **GitHub hook trigger for GITScm polling** in the Jenkins pipeline job.

### Step 6: Test Automatic Deployment

Make a small change to the application, then commit and push:

```bash
git add .
git commit -m "Update application"
git push origin master
```

GitHub should automatically trigger Jenkins. Check the Jenkins build and verify the updated application in your browser.

## Learning Outcomes

Through this project, I gained hands-on experience with:

- Creating AWS infrastructure using Terraform.
- Working with VPCs, subnets and VPC Peering.
- Managing public and private network resources.
- Configuring Linux servers using Ansible.
- Deploying a Python Flask application.
- Configuring Nginx and MariaDB.
- Creating Jenkins declarative pipelines.
- Integrating GitHub with Jenkins using webhooks.
- Automating application deployment through CI/CD.
- Managing credentials in Jenkins.

## Future Improvements

- Add HTTPS using SSL certificates.
- Implement monitoring using AWS CloudWatch.
- Add automated testing to the Jenkins pipeline.
- Introduce Docker-based application deployment.
- Add a dedicated production database service.

## Author

**Jitesh Pardeshi**

GitHub: [jiteshpardeshi](https://github.com/jiteshpardeshi)
