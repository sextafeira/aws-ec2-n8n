resource "aws_subnet" "private_subnet_1a" {
  vpc_id = aws_vpc.main.id

  cidr_block        = "10.0.0.0/20"
  availability_zone = format("%sa", var.region)

  tags = {
    Name        = format("%s-private-subnet-1a", var.project_name)
    Environment = var.environment
    Terraform   = var.terraform
  }
}

resource "aws_route_table" "private_internet_access" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name        = format("%s-private", var.project_name)
    Environment = var.environment
    Terraform   = var.terraform
  }
}

resource "aws_route" "private_access" {
  route_table_id = aws_route_table.private_internet_access.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_nat_gateway.natgateway_1a.id
}

resource "aws_route_table_association" "private_1a" {
  subnet_id = aws_subnet.private_subnet_1a.id
  route_table_id = aws_route_table.private_internet_access.id
}
