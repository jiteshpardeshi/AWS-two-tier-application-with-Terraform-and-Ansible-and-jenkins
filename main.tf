#define backend block
terraform {
  backend "s3" {
    bucket = "two-tier-project0771005"
    key    = "terraform.tfstate"
    region = "us-east-1"
  }
}
#define provider block
provider "aws" {
  region = "us-east-1"
}
#define modules
module "infra" {
  source = "./modules"
}

output "web_public_ip" {
  description = "Public IP of web server"
  value       = module.infra.web_public_ip
}

output "web_private_ip" {
  description = "Private IP of web server"
  value       = module.infra.web_private_ip
}

output "db_private_ip" {
  description = "Private IP of database server"
  value       = module.infra.db_private_ip
}

output "web_instance_id" {
  value = module.infra.web_instance_id
}

output "db_instance_id" {
  value = module.infra.db_instance_id
}
