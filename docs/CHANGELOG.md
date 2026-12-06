# Changelog

All notable project changes are documented in this file.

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

- Configure HTTPS.
- Restrict SSH access to trusted IP addresses.
- Move MySQL to Amazon RDS.
- Implement database and WordPress backups.
- Migrate existing WordPress content and media.
- Add monitoring and centralized logging.
- Introduce CI/CD automation.
