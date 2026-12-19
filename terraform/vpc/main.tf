
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_vpc" "employee_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "employee-management-vpc"
    Environment = "Dev"
    Project     = "AWS-DevOps-Project"
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  availability_zones = slice(
    data.aws_availability_zones.available.names,
    0,
    2
  )
}

resource "aws_subnet" "public_subnet_1" {
  vpc_id                  = aws_vpc.employee_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = local.availability_zones[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "employee-public-subnet-1"
    Type = "Public"
  }
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.employee_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = local.availability_zones[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "employee-public-subnet-2"
    Type = "Public"
  }
}

resource "aws_subnet" "private_subnet_1" {
  vpc_id            = aws_vpc.employee_vpc.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = local.availability_zones[0]

  tags = {
    Name = "employee-private-subnet-1"
    Type = "Private"
  }
}

resource "aws_subnet" "private_subnet_2" {
  vpc_id            = aws_vpc.employee_vpc.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = local.availability_zones[1]

  tags = {
    Name = "employee-private-subnet-2"
    Type = "Private"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "employee_igw" {
  vpc_id = aws_vpc.employee_vpc.id

  tags = {
    Name = "employee-management-igw"
  }
}

# Public Route Table
resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.employee_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.employee_igw.id
  }

  tags = {
    Name = "employee-public-route-table"
  }
}

# Associate Public Subnet 1
resource "aws_route_table_association" "public_subnet_1_association" {
  subnet_id      = aws_subnet.public_subnet_1.id
  route_table_id = aws_route_table.public_route_table.id
}

# Associate Public Subnet 2
resource "aws_route_table_association" "public_subnet_2_association" {
  subnet_id      = aws_subnet.public_subnet_2.id
  route_table_id = aws_route_table.public_route_table.id
}
# Private Route Table
resource "aws_route_table" "private_route_table" {
  vpc_id = aws_vpc.employee_vpc.id

  tags = {
    Name = "employee-private-route-table"
  }
}

# Associate Private Subnet 1
resource "aws_route_table_association" "private_subnet_1_association" {
  subnet_id      = aws_subnet.private_subnet_1.id
  route_table_id = aws_route_table.private_route_table.id
}

# Associate Private Subnet 2
resource "aws_route_table_association" "private_subnet_2_association" {
  subnet_id      = aws_subnet.private_subnet_2.id
  route_table_id = aws_route_table.private_route_table.id
}
# Application Security Group
resource "aws_security_group" "application_sg" {
  name        = "employee-application-sg"
  description = "Security group for Employee Management application"
  vpc_id      = aws_vpc.employee_vpc.id

  # Allow HTTP traffic
  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow application traffic from within VPC
  ingress {
    description = "Allow application port"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "employee-application-sg"
  }
}
# Database Security Group
resource "aws_security_group" "database_sg" {
  name        = "employee-database-sg"
  description = "Security group for PostgreSQL database"
  vpc_id      = aws_vpc.employee_vpc.id

  # Allow PostgreSQL only from Application Security Group
  ingress {
    description     = "Allow PostgreSQL from application"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.application_sg.id]
  }

  # Allow outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "employee-database-sg"
  }
}
