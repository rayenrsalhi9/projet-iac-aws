terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # mets la région affichée dans ton Lab si elle est différente
}

# 1. Trouver l'image Ubuntu 24.04 (le "disque d'installation")
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical, l'éditeur d'Ubuntu

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

# 2. La clé publique posée sur la VM
resource "aws_key_pair" "master" {
  key_name   = "cle-master"
  public_key = file("~/.ssh/cle-master.pub")
}

# 3. Le pare-feu : quels ports sont ouverts
resource "aws_security_group" "master" {
  name        = "vm-master-secgroup"
  description = "SSH, HTTP, HTTPS, ICMP"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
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
    description = "ICMP (ping)"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 4. La VM
resource "aws_instance" "master" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t2.micro"
  key_name               = aws_key_pair.master.key_name
  vpc_security_group_ids = [aws_security_group.master.id]

  root_block_device {
    volume_size = 20
  }

  tags = {
    Name = "vm-master"
  }
}

# 5. L'adresse IP fixe
resource "aws_eip" "master" {
  instance = aws_instance.master.id
  domain   = "vpc"
}

# 6. Ce que Terraform t'affiche à la fin
output "ip_publique" {
  value = aws_eip.master.public_ip
}
