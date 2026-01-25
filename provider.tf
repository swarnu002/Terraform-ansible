resource "aws_vpc" "this" {
  cidr_block = "10.0.0.0/16"
}
resource "aws_subnet" "publicsubnet" {
  vpc_id     = aws_vpc.this.id
  cidr_block = "10.0.1.0/24"
availability_zone="us-east-1a"
  tags = {
    Name = "Public01"
  }
}
resource "aws_subnet" "publicsubnet2" {
  vpc_id     = aws_vpc.this.id
  cidr_block = "10.0.2.0/24"
availability_zone="us-east-1b"
  tags = {
    Name = "Public02"
  }
}
resource "aws_subnet" "privatesubnet1" {
  vpc_id     = aws_vpc.this.id
  cidr_block = "10.0.3.0/24"
availability_zone="us-east-1a"
  tags = {
    Name = "Private01"
  }
}
resource "aws_subnet" "privatesubnet1" {
  vpc_id     = aws_vpc.this.id
  cidr_block = "10.0.4.0/24"
availability_zone="us-east-1b"
  tags = {
    Name = "Private02"
  }
}
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.this.id

  tags = {
    Name = "Upgradigw"
  }
}
resource "aws_eip" "eip" {
  domain   = "this"
}
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.eip.id
  subnet_id     = aws_subnet.Public01.id

  tags = {
    Name = "upgrad-NAT"
  }
}
resource "aws_route_table" "publicrt" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "publicrt"
  }
}
resource "aws_route_table" "privatert" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "privatert"
  }
}
resource "aws_route_table_association" "publicsubnet" {
  subnet_id      = aws_subnet.publicsubnet.id
  route_table_id = aws_route_table.publicrt.id
}
resource "aws_route_table_association" "privatesubnet1" {
  subnet_id      = aws_subnet.privatesubnet1.id
  route_table_id = aws_route_table.privatert.id
}


provider "aws" {
  region = "us-east-1"
}

resource " vpc " "main"{
   cidr_block = "10.0.0.1/16"
   