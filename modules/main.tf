
# VPC

resource "aws_vpc" "tt_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "two-tier-vpc"
  }
}


# Public Subnet

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.tt_vpc.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.public_az
  map_public_ip_on_launch = true

  tags = {
    Name = "two-tier-public-subnet"
  }
}


# Private Subnet

resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.tt_vpc.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = var.private_az

  tags = {
    Name = "database-private-subnet"
  }
}


# Internet Gateway

resource "aws_internet_gateway" "tt_igw" {
  vpc_id = aws_vpc.tt_vpc.id

  tags = {
    Name = "two-tier-igw"
  }
}

# Public Route Table

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.tt_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.tt_igw.id
  }

  tags = {
    Name = "public-route-table"
  }
}

# Public Route Table Association

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}


# Elastic IP for NAT Gateway

resource "aws_eip" "nat_eip" {
  domain = "vpc"

  tags = {
    Name = "nat-eip"
  }
}


# NAT Gateway

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_subnet.id

  tags = {
    Name = "two-tier-nat"
  }

  depends_on = [
    aws_internet_gateway.tt_igw
  ]
}


# Private Route Table

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.tt_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "private-route-table"
  }
}
# Management VPC route to Application VPC
resource "aws_route" "management_to_app" {
  route_table_id            = var.management_route_table_id
  destination_cidr_block    = var.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.management_peering.id
}
# Application Public Route Table to Management VPC
resource "aws_route" "public_to_management" {
  route_table_id            = aws_route_table.public_rt.id
  destination_cidr_block    = var.management_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.management_peering.id
}
# Application Private Route Table to Management VPC
resource "aws_route" "private_to_management" {
  route_table_id            = aws_route_table.private_rt.id
  destination_cidr_block    = var.management_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.management_peering.id
}


# Private Route Table Association

resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_rt.id
}


# Web Server Security Group


resource "aws_security_group" "web_sg" {
  name        = "web-server-sg"
  description = "Security group for web server"
  vpc_id      = aws_vpc.tt_vpc.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH from management VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.ansible_private_ip}/32"]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "web-server-sg"
  }
}


# Database Security Group


resource "aws_security_group" "db_sg" {
  name        = "database-server-sg"
  description = "Security group for database server"
  vpc_id      = aws_vpc.tt_vpc.id

  ingress {
    description     = "MySQL from web server"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id]
  }

  ingress {
    description = "SSH from management VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.ansible_private_ip}/32"]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "database-server-sg"
  }
}


# Web Server EC2


resource "aws_instance" "web_server" {
  ami                         = var.ami
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.public_subnet.id
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  associate_public_ip_address = true

  tags = {
    Name = "web-server"
  }

  depends_on = [
    aws_route_table_association.public_assoc
  ]
}


# Database Server EC2


resource "aws_instance" "db_server" {
  ami                         = var.ami
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.private_subnet.id
  vpc_security_group_ids      = [aws_security_group.db_sg.id]
  associate_public_ip_address = false

  tags = {
    Name = "db-server"
  }

  depends_on = [
    aws_route_table_association.private_assoc
  ]
}
resource "aws_vpc_peering_connection" "management_peering" {
  vpc_id      = aws_vpc.tt_vpc.id
  peer_vpc_id = var.management_vpc_id
  auto_accept = true
  tags = {
    Name = "management-to-application-peering"
  }
}