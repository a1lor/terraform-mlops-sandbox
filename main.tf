provider "aws" {
  region  = "eu-west-3"
  profile = "default"
}

data "aws_ami" "ubuntu_jammy" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default_public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

locals {
  public_subnet_id = data.aws_subnets.default_public.ids[0]
}

resource "aws_security_group" "allow_ssh_http" {
  name        = "allow_ssh_http"
  description = "Allow SSH and HTTP"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Grafana"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Prometheus UI"
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Node Exporter"
    from_port   = 9100
    to_port     = 9100
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
resource "aws_instance" "http" {
  ami                         = data.aws_ami.ubuntu_jammy.id
  instance_type               = "t3.micro"
  key_name                    = "myKey"
  vpc_security_group_ids      = [aws_security_group.allow_ssh_http.id]
  subnet_id                   = local.public_subnet_id
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
    systemctl enable nginx
    systemctl start nginx
  EOF
}


resource "aws_instance" "script" {
  ami                         = data.aws_ami.ubuntu_jammy.id
  instance_type               = "t3.micro"
  key_name                    = "myKey"
  vpc_security_group_ids      = [aws_security_group.allow_ssh_http.id]
  subnet_id                   = local.public_subnet_id
  associate_public_ip_address = true
}

resource "aws_instance" "data" {
  ami                         = data.aws_ami.ubuntu_jammy.id
  instance_type               = "t3.micro"
  key_name                    = "myKey"
  vpc_security_group_ids      = [aws_security_group.allow_ssh_http.id]
  subnet_id                   = local.public_subnet_id
  associate_public_ip_address = true
}

resource "aws_instance" "monitoring" {
  ami                         = data.aws_ami.ubuntu_jammy.id
  instance_type               = "t3.micro"
  key_name                    = "myKey"
  vpc_security_group_ids      = [aws_security_group.allow_ssh_http.id]
  subnet_id                   = local.public_subnet_id
  associate_public_ip_address = true

  tags = {
    Name = "monitoring"
  }
}
output "monitoring_ip" {
  value = aws_instance.monitoring.public_ip
}


