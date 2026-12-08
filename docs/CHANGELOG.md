# Changelog

All notable project changes are documented in this file.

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
- Compared exact row counts for six important tables:
  - `wp_posts`: 6
  - `wp_users`: 1
  - `wp_options`: 145
  - `wp_postmeta`: 2
  - `wp_usermeta`: 19
  - `wp_comments`: 1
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
- Complete exact row-count validation for all 12 migrated database tables.
- Migrate and verify any remaining WordPress media files.
- Implement and test database and WordPress backup recovery.
- Review disaster recovery procedures.
- Add monitoring and centralized logging.
- Introduce CI/CD automation.
- Retire the original EC2-hosted MySQL database after the migration rollback period.

