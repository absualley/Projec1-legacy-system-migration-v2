# Changelog

All notable project changes are documented in this file.

## [1.2.0] - 2026-12-15

### Added

- Added a GitHub Actions CI workflow for automated repository validation.
- Added Terraform formatting, initialization, and validation checks to the CI workflow.
- Added Ansible playbook syntax validation and Bash script syntax validation.
- Added CloudWatch monitoring for EC2 and RDS resources.
- Configured CloudWatch alarms for EC2 CPU utilization, EC2 status checks, RDS CPU utilization, RDS free storage, and database connections.
- Configured Amazon SNS email notifications for monitoring alarms.
- Completed a database snapshot restore test to validate disaster recovery procedures.
- Updated project architecture, deployment, and operational documentation.

### Validation

- Confirmed the GitHub Actions CI workflow completed successfully.
- Successfully executed the local `./deploy.sh` deployment script.
- Confirmed Ansible deployment completed with `unreachable=0` and `failed=0`.
- Compared exact row counts for all 12 WordPress database tables between the original database, RDS, and the restored database.
- Confirmed the restored database contained the expected WordPress data.
- Verified CloudWatch alarms and confirmed their expected healthy status after testing.
- Confirmed the temporary database restore was deleted after validation.
- Retained the manual database snapshot for recovery purposes.

### Deployment and Automation

- Confirmed application deployment is initiated manually from the local machine using `./deploy.sh`.
- Confirmed the deployment script performs prerequisite checks, Ansible syntax validation, EC2 connectivity testing, and playbook execution.
- Confirmed GitHub Actions performs CI validation but does not automatically deploy the application.

### Security and Repository Improvements

- Continued using Ansible Vault to protect sensitive deployment variables.
- Kept Terraform state, sensitive variable files, private keys, Vault files, and database backups out of source control.
- Maintained the private RDS database configuration and restricted database access to the EC2 application security group.

## [1.1.0] - 2026-12-07

### Added

- Provisioned a private Amazon RDS MySQL 8.0.46 database.
- Configured RDS in a Multi-AZ deployment across two Availability Zones.
- Created an RDS DB subnet group using private subnets.
- Configured RDS security group access to allow MySQL connections only from the EC2 application security group.
- Enabled RDS storage encryption, automated backups, and deletion protection.
- Created a database backup from the original EC2 MySQL database.
- Transferred and imported the WordPress database into Amazon RDS.
- Migrated all 12 WordPress database tables to RDS.
- Added the RDS database endpoint to Ansible Vault.
- Updated the Ansible WordPress configuration template to use the RDS endpoint.
- Deployed the updated WordPress configuration to EC2 using Ansible.

### Validation

- Confirmed RDS status was `available`.
- Verified EC2 connectivity to the private RDS endpoint on port 3306.
- Confirmed all 12 WordPress database tables exist in RDS.
- Compared exact row counts for all 12 WordPress database tables.
- Confirmed WordPress can connect to RDS using PHP.
- Verified the WordPress database query `SELECT 1` returned successfully.
- Confirmed the application HTTP endpoint returned `200 OK`.
- Verified the WordPress homepage rendered successfully in a browser.

### Security and Repository Improvements

- Kept the RDS database private and inaccessible through public network access.
- Restricted RDS inbound MySQL access to the EC2 application security group.
- Stored the RDS endpoint and database credentials in Ansible Vault.
- Preserved the original EC2 database backup for migration recovery.
- Kept database backup files and sensitive configuration out of source control.

## [1.0.0] - Initial Deployment

### Added

- Created AWS infrastructure using Terraform.
- Configured VPC, public subnet, Internet Gateway, and routing.
- Configured security groups for application access.
- Provisioned an Ubuntu EC2 instance.
- Added Terraform outputs for infrastructure details.
- Created Ansible inventory and configuration.
- Organized Ansible automation using roles.
- Installed and configured Apache.
- Installed PHP and required WordPress extensions.
- Installed and configured MySQL.
- Created the WordPress database and database user.
- Deployed a fresh WordPress installation.
- Configured WordPress database connectivity.
- Added Ansible Vault encryption for sensitive variables.
- Created a reusable deployment script.
- Added Terraform and Ansible example configuration files.
- Documented architecture, deployment, and project troubleshooting.

### Validation

- Terraform configuration validated successfully.
- Ansible connectivity test succeeded.
- Ansible playbook completed without failures.
- Apache and MySQL services confirmed active.
- WordPress database tables verified.
- HTTP endpoint returned `200 OK`.
- WordPress dashboard successfully accessed.

### Security and Repository Improvements

- Excluded Terraform state and local variable files from source control.
- Encrypted Ansible variables using Ansible Vault.
- Added example configuration files for repository users.
- Added deployment script syntax validation.

## Planned Changes

- Configure HTTPS using SSL/TLS.
- Restrict SSH access to trusted IP addresses.
- Review IAM permissions and least-privilege access.
- Improve centralized logging and operational visibility.
- Retire the original EC2-hosted MySQL database after the migration rollback period.
- Review and finalize production disaster recovery objectives, including measurable RTO and RPO targets.
- Migrate and verify any remaining WordPress media files, if applicable.
