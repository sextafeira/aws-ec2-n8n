resource "aws_security_group" "ec2_private_sg" {
  name        = format("%s-ec2-private-sg", var.project_name)
  description = "SG para EC2 privada com egress apenas"
  vpc_id      = aws_vpc.main.id

  egress {
    description = ""
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = format("%s-ec2-private-sg", var.project_name)
    Environment = var.environment
    Terraform   = var.terraform
  }
}


resource "aws_iam_role" "ssm_role" {
  name = format("%s-ec2-ssm-role", var.project_name)

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = { Service = "ec2.amazonaws.com" },
      Action    = "sts:AssumeRole"
    }]
  })

  tags = {
    Name        = format("%s-ec2-ssm-role", var.project_name)
    Environment = var.environment
    Terraform   = var.terraform
  }
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore" # policy gerenciada para usar o session manager
}

resource "aws_iam_instance_profile" "ssm_profile" {
  name = format("%s-ec2-ssm-profile", var.project_name)
  role = aws_iam_role.ssm_role.name
}

resource "aws_instance" "app" {
  ami           = "ami-00056ab1a7d829465" # ami gerenciada pela comunidade e validada pela aws - já tem docker instalado - amazon linux (gerenciado de pacotes yum)
  instance_type = var.instance_type

  subnet_id                   = aws_subnet.private_subnet_1a.id
  vpc_security_group_ids      = [aws_security_group.ec2_private_sg.id]
  associate_public_ip_address = false
  iam_instance_profile        = aws_iam_instance_profile.ssm_profile.name
  monitoring                  = false

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name        = format("%s-ec2-arm64", var.project_name)
    Environment = var.environment
    Terraform   = var.terraform
  }
}
