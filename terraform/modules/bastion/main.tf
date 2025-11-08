// Generate private key locally
resource "tls_private_key" "ec2_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

// Upload public key to AWS
resource "aws_key_pair" "tf_key" {
  key_name   = "terraform-ec2-key"
  public_key = tls_private_key.ec2_key.public_key_openssh
}

// Save private key to local file (0600)
resource "local_file" "private_key_pem" {
  content         = tls_private_key.ec2_key.private_key_pem
  filename        = "./modules/bastion/keypair/terraform-ec2-key.pem"
  file_permission = "0600"
}

// Bastion host
resource "aws_instance" "bastion_host" {
  ami           = var.amis[var.aws_region]
  instance_type = var.instance_type

  vpc_security_group_ids      = var.bastion_security_group_ids
  subnet_id                   = var.subnet_id
  associate_public_ip_address = true

  key_name = aws_key_pair.tf_key.key_name

  # Userdata script to install Mongo Client
  user_data = <<-EOF
              #!/bin/bash
              sudo apt-get install gnupg curl
              curl -fsSL https://www.mongodb.org/static/pgp/server-8.0.asc | \
                sudo gpg -o /usr/share/keyrings/mongodb-server-8.0.gpg \
                --dearmor
              echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/8.0 multiverse" | sudo tee /etc/apt/sources.list.d/mongodb-org-8.0.list
              sudo apt-get update
              sudo apt-get install -y mongodb-org
              EOF

  tags = {
    Name = "udemy-aws-final-assignment-bastion-host"
  }
}

resource "aws_eip" "bastion_eip" {
  instance = aws_instance.bastion_host.id
}
