terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
    random = {
      source = "hashicorp/random"
    }
  }
}

# Mot de passe genere automatiquement, jamais ecrit dans le code
resource "random_password" "db" {
  length  = 24
  special = false
}

# Dit a RDS dans quels sous-reseaux il a le droit de se placer
resource "aws_db_subnet_group" "this" {
  name        = "${var.name}-db-subnets"
  description = "Sous-reseaux prives de la base"
  subnet_ids  = var.db_subnet_ids
  tags        = { Name = "${var.name}-db-subnets" }
}

resource "aws_db_instance" "this" {
  identifier     = "${var.name}-db"
  engine         = "postgres"
  engine_version = "16"
  instance_class = var.instance_class

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username
  password = random_password.db.result

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.db_sg_id]
  publicly_accessible    = false
  multi_az               = false

  # Choix pour un environnement de test : on doit pouvoir detruire vite
  backup_retention_period = 0
  skip_final_snapshot     = true
  deletion_protection     = false
  apply_immediately       = true

  tags = { Name = "${var.name}-db" }
}
