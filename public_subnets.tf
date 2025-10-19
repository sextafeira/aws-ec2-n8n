resource "aws_subnet" "public_subnet_1a" {
  vpc_id = aws_vpc.main.id

  cidr_block        = "10.0.32.0/24"
  availability_zone = format("%sa", var.region)

  tags = {
    Name        = format("%s-public-subnet-1a", var.project_name)
    Environment = var.environment
    Terraform   = var.terraform
  }
}

resource "aws_route_table" "public_internet_access" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = format("%s-public", var.project_name)
    Environment = var.environment
    Terraform   = var.terraform
  }
}

resource "aws_route" "public_access" {
  route_table_id         = aws_route_table.public_internet_access.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.igw.id
}


resource "aws_route_table_association" "public_1a" {
  subnet_id = aws_subnet.public_subnet_1a.id
  route_table_id = aws_route_table.public_internet_access.id
}