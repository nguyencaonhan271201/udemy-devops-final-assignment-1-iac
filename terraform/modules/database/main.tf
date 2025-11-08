# Generate a secret for Database
resource "random_password" "db_password" {
  length  = 16
  special = false
}

# Store DB secrets to Secret Manager
resource "aws_secretsmanager_secret" "db_secret" {
  name = "mongo_db_secret_3"
}

resource "aws_secretsmanager_secret_version" "db_secret_version" {
  secret_id     = aws_secretsmanager_secret.db_secret.id
  secret_string = random_password.db_password.result
}

# Create subnet group for MongoDB
resource "aws_docdb_subnet_group" "mongodb_subnet_group" {
  name       = "mongodb_subnet_group"
  subnet_ids = var.private_subnet_ids
}

# Create parameter group with TLS disabled (required by the source code)
resource "aws_docdb_cluster_parameter_group" "mongodb_parameter_group" {
  family      = "docdb5.0"
  name        = "mongodb-custom-parameter-group"
  description = "Custom parameter group for MongoDB with TLS disabled"

  parameter {
    name  = "tls"
    value = "disabled"
  }
}

resource "aws_docdb_cluster" "mongodb_cluster" {
  cluster_identifier          = "udemy-mongodb-cluster"
  engine                      = "docdb"
  engine_version              = "5.0.0"
  master_username             = var.db_username
  master_password             = aws_secretsmanager_secret_version.db_secret_version.secret_string
  backup_retention_period     = 5
  preferred_backup_window     = "07:00-09:00"
  skip_final_snapshot         = true
  vpc_security_group_ids      = var.db_security_group_ids
  db_subnet_group_name        = aws_docdb_subnet_group.mongodb_subnet_group.name
  db_cluster_parameter_group_name = aws_docdb_cluster_parameter_group.mongodb_parameter_group.name
}

resource "aws_docdb_cluster_instance" "instances" {
  count              = 1
  identifier         = "udemy-mongodb-cluster-${count.index}"
  cluster_identifier = aws_docdb_cluster.mongodb_cluster.id
  instance_class     = "db.t3.medium"
  apply_immediately  = true
}

# Create a secret for the connection string
resource "aws_secretsmanager_secret" "mongodb_connection_string" {
  name = "mongodb_connection_string_3"
}

resource "aws_secretsmanager_secret_version" "mongodb_connection_string_version" {
  secret_id     = aws_secretsmanager_secret.mongodb_connection_string.id
  secret_string = "mongodb://${var.db_username}:${aws_secretsmanager_secret_version.db_secret_version.secret_string}@${aws_docdb_cluster.mongodb_cluster.endpoint}:27017/dev"
  
  # Force update when cluster endpoint changes
  lifecycle {
    create_before_destroy = true
  }
}
