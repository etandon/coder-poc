terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region  = var.region
  profile = "personal"
}

# Default VPC + a default subnet (keeps the setup minimal)
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

# Ubuntu 22.04 LTS (Canonical) amd64
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Generate an SSH key pair for the POC (private key saved locally)
resource "tls_private_key" "coder" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "coder" {
  key_name   = "${var.name}-key"
  public_key = tls_private_key.coder.public_key_openssh
}

resource "local_sensitive_file" "private_key" {
  filename        = "${path.module}/coder-key.pem"
  content         = tls_private_key.coder.private_key_pem
  file_permission = "0600"
}

resource "aws_security_group" "coder" {
  name        = "${var.name}-sg"
  description = "Coder POC - HTTP + SSH"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH from my IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["${var.my_ip}/32"]
  }

  ingress {
    description = "HTTP (Coder + workspace apps)"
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
}

resource "aws_eip" "coder" {
  domain = "vpc"
  tags   = { Name = var.name }
}

resource "aws_instance" "coder" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnets.default.ids[0]
  vpc_security_group_ids      = [aws_security_group.coder.id]
  key_name                    = aws_key_pair.coder.key_name
  associate_public_ip_address = true

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  # cloud-init waits until EIP is associated via --user-data re-render trick;
  # instead we template in the EIP directly.
  user_data = templatefile("${path.module}/user-data.sh.tftpl", {
    access_ip = aws_eip.coder.public_ip
  })

  tags = { Name = var.name }
}

resource "aws_eip_association" "coder" {
  instance_id   = aws_instance.coder.id
  allocation_id = aws_eip.coder.id
}
