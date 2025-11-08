resource "aws_security_group" "public_security_group" {
  name        = "public_security_group"
  description = "Public Security Group"
  vpc_id      = var.vpc_id

  // HTTP
  ingress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
  }

  // HTTPS
  ingress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
  }

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
  }
}

resource "aws_security_group" "private_security_group" {
  name        = "private_security_group"
  description = "Private Security Group"
  vpc_id      = var.vpc_id

  // FE
  ingress {
    security_groups = [aws_security_group.public_security_group.id]
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
  }

  // API
  ingress {
    security_groups = [aws_security_group.public_security_group.id]
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
  }

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
  }
}

resource "aws_security_group" "bastion_security_group" {
  name        = "bastion_security_group"
  description = "Bastion Security Group"
  vpc_id      = var.vpc_id

  ingress {
    cidr_blocks = ["0.0.0.0/0"] // TODO: Restrict to your IPs
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
  }

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
  }
}

resource "aws_security_group" "database_security_group" {
  name        = "database_security_group"
  description = "Database Security Group"
  vpc_id      = var.vpc_id

  // Allow port 27017 (MongoDB) from Private SG locating the ECS Cluster
  ingress {
    security_groups = [aws_security_group.private_security_group.id]
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
  }

  // Allow port 27017 (MongoDB) from Bastion SG locating the Bastion Host
  ingress {
    security_groups = [aws_security_group.bastion_security_group.id]
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
  }

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
  }
}
