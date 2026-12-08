
#################################################
# RDS Security Group
#################################################

resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "Allow MySQL access from WordPress EC2 only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MySQL access from WordPress EC2"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web_server.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project_name}-rds-sg"
    Environment = var.environment
  }
}

#################################################
# RDS DB Subnet Group
#################################################

resource "aws_db_subnet_group" "wordpress" {
  name        = "${var.project_name}-db-subnet-group"
  description = "Private subnets for WordPress RDS"

  subnet_ids = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]

  tags = {
    Name        = "${var.project_name}-db-subnet-group"
    Environment = var.environment
  }
}

#################################################
# Amazon RDS MySQL Database
#################################################

resource "aws_db_instance" "wordpress" {
  identifier = "${var.project_name}-mysql"

  engine         = "mysql"
  engine_version = "8.0.46"
  instance_class = "db.t3.medium"

  allocated_storage     = 20
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = "wordpress_db"
  username = var.rds_master_username
  password = var.rds_master_password
  port     = 3306

  db_subnet_group_name   = aws_db_subnet_group.wordpress.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false

  multi_az = true

  backup_retention_period   = 7
  copy_tags_to_snapshot     = true
  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.project_name}-final-snapshot"

  auto_minor_version_upgrade = true
  apply_immediately          = false

  tags = {
    Name        = "${var.project_name}-mysql"
    Environment = var.environment
  }
}

