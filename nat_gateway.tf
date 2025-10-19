resource "aws_eip" "vpc_elastic_ip_1a" {
  domain = "vpc"

  tags = {
    Name        = format("%s-elastic-ip-1a", var.project_name)
    Environment = var.environment
    Terraform   = var.terraform
  }
}

resource "aws_nat_gateway" "natgateway_1a" {
  allocation_id = aws_eip.vpc_elastic_ip_1a.id
  subnet_id     = aws_subnet.public_subnet_1a.id
  tags = {
    Name        = format("%s-nat-gateway-1a", var.project_name)
    Environment = var.environment
    Terraform   = var.terraform
  }
}