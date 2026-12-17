variable "vpc_cidr" {
  default = "10.0.0.0/16"
}
variable "public_subnet_cidr" {
  default = "10.0.1.0/24"
}
variable "public_az" {
  default = "us-east-1a"
}
variable "private_subnet_cidr" {
  default = "10.0.2.0/24"
}
variable "private_az" {
  default = "us-east-1b"
}
variable "management_vpc_cidr" {
  default = "172.31.0.0/16"
}
variable "ami" {
  default = "ami-077b05da33b42e8ba"
}
variable "instance_type" {
  default = "t3.micro"
}
variable "key_name" {
  default = "test-key"
}
variable "management_vpc_id" {
  default = "vpc-05c0258b8c673de36"
}
variable "management_route_table_id" {
  default = "rtb-01b42601c2b792d8e"
}
variable "ansible_private_ip" {
  default = "172.31.21.24"
  type    = string
}