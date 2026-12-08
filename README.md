# Legacy WordPress System Migration to AWS

## Project Overview

This project demonstrates the modernization of a legacy WordPress hosting environment by migrating its application infrastructure and database to Amazon Web Services (AWS).

The project uses Terraform for Infrastructure as Code (IaC) and Ansible for configuration management and application deployment.

The WordPress application runs on an Ubuntu EC2 instance, while its database is hosted separately on a private Amazon RDS MySQL instance.

The project demonstrates cloud infrastructure provisioning, database migration, network security, configuration management, and application validation.

**Project status:** Core deployment and WordPress database migration to Amazon RDS completed. Security improvements, application migration validation, and operational enhancements remain in progress.

## Business Scenario

An organization wants to modernize its legacy WordPress hosting environment by migrating its application infrastructure and database to AWS.

As the Cloud/DevOps Engineer, the objectives are to:

- Provision cloud infrastructure using Terraform.
- Create an isolated AWS networking environment.
- Deploy and configure an Ubuntu EC2 application server.
- Install Apache and PHP.
- Provision a private Amazon RDS MySQL database.
- Migrate the existing WordPress database from EC2-hosted MySQL to RDS.
- Configure secure communication between EC2 and RDS.
- Automate application configuration using Ansible.
- Protect sensitive configuration using Ansible Vault.
- Validate application availability and database connectivity.
- Document deployment procedures, troubleshooting, and lessons learned.

**Scope clarification:** The WordPress database has been successfully migrated to Amazon RDS. Verification of remaining application files, media uploads, themes, and plugins is still part of the migration work.

## Architecture

The deployment uses a separated application and database architecture.

| Component | Purpose |
|---|---|
| AWS VPC | Isolated cloud network |
| Public subnet | Hosts the EC2 application server |
| Private subnets | Host the RDS database network interfaces |
| Internet Gateway | Provides internet connectivity for public resources |
| EC2 Security Group | Controls application server traffic |
| RDS Security Group | Restricts MySQL access to the EC2 application security group |
| Ubuntu EC2 | Runs the WordPress application |
| Apache | Web server |
| PHP | WordPress application runtime |
| Amazon RDS MySQL | Managed WordPress database |
| Terraform | AWS infrastructure provisioning |
| Ansible | Server configuration and application deployment |
| Ansible Vault | Encrypts sensitive Ansible variables |
| Git/GitHub | Source control and project documentation |

### Application and Database Design

The architecture separates the application tier from the database tier.

- EC2 hosts Apache, PHP, and WordPress.
- RDS hosts the WordPress MySQL database.
- RDS is configured as private and is not publicly accessible.
- RDS MySQL traffic is permitted from the EC2 application security group.
- Ansible Vault stores sensitive database configuration.
- WordPress connects to RDS using its database endpoint.

### AWS Environment

| Resource | Configuration |
|---|---|
| AWS Region | `us-east-1` |
| VPC CIDR | `10.0.0.0/16` |
| Public subnet | `10.0.1.0/24` |
| Private subnet A | `10.0.2.0/24` |
| Private subnet B | `10.0.3.0/24` |
| EC2 operating system | Ubuntu 24.04 LTS |
| EC2 instance type | `t3.micro` |
| Database engine | MySQL 8.0.46 |
| RDS instance class | `db.t3.medium` |
| RDS storage | 20 GiB gp3 |
| RDS deployment | Multi-AZ |
| RDS public accessibility | Disabled |
| RDS backup retention | 7 days |
| RDS storage encryption | Enabled |

## Technology Stack

- Amazon Web Services (AWS)
- Terraform
- Ansible
- Ubuntu Linux
- Amazon EC2
- Amazon RDS
- Apache HTTP Server
- PHP
- MySQL
- WordPress
- Ansible Vault
- Git and GitHub
- Bash

## Repository Structure

```text
Project1-legacy-system-migration-v2/
├── terraform/
│   ├── networking.tf
│   ├── security_groups.tf
│   ├── ec2.tf
│   ├── iam.tf
│   ├── rds.tf
│   ├── providers.tf
│   ├── versions.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
├── ansible/
│   ├── ansible.cfg
│   ├── inventory
│   ├── playbook.yml
│   ├── group_vars/
│   │   └── all.yml.example
│   └── roles/
│       ├── apache/
│       ├── mysql/
│       ├── php/
│       └── wordpress/
│           ├── tasks/
│           └── templates/
├── docs/
│   ├── ARCHITECTURE.md
│   ├── DEPLOYMENT.md
│   ├── CHANGELOG.md
│   ├── ROADMAP.md
│   └── TROUBLESHOOTING.md
├── deploy.sh
├── .gitignore
├── LICENSE
└── README.md
```

Local Terraform state, sensitive variables, Ansible Vault files, database backups, and private keys must not be committed to the repository.

## Deployment Workflow

The project follows this general deployment and migration workflow:

1. Terraform initializes the AWS provider.
2. Terraform validates and provisions the AWS infrastructure.
3. Terraform creates the VPC, subnets, security groups, EC2, and RDS resources.
4. Terraform outputs the EC2 connection information.
5. Ansible inventory identifies the EC2 application server.
6. Ansible verifies connectivity to the EC2 instance.
7. Ansible configures the application server.
8. The original WordPress database is backed up.
9. The database backup is transferred and imported into Amazon RDS.
10. Ansible Vault stores the RDS connection configuration.
11. The WordPress configuration template is updated to use the RDS endpoint.
12. The application is validated through HTTP and database connectivity checks.

**Operational note:** The original MySQL Ansible role was designed for local EC2-hosted MySQL. Review and update the full Ansible playbook before using it for routine deployment against the migrated RDS architecture.

## Database Migration

The project successfully migrated the WordPress database from the original EC2-hosted MySQL installation to Amazon RDS.

Migration activities included:

- Creating a backup of the original WordPress database.
- Provisioning private Amazon RDS MySQL.
- Configuring database subnet groups across two Availability Zones.
- Restricting database access through security groups.
- Transferring and importing the database backup.
- Migrating all 12 WordPress database tables.
- Updating WordPress database configuration to use the RDS endpoint.
- Storing database configuration in Ansible Vault.
- Testing application-to-database connectivity.

The original EC2 database is being retained until migration validation and rollback requirements are satisfied.

## Deployment Validation

The following checks have been successfully completed:

- Terraform infrastructure provisioning.
- Ansible connectivity test using the ping module.
- Ansible configuration deployment using the WordPress template.
- RDS database status confirmed as `available`.
- EC2-to-RDS connectivity on TCP port 3306.
- All 12 WordPress database tables confirmed present in RDS.
- Exact row counts verified for six important tables:
  - `wp_posts`: 6
  - `wp_users`: 1
  - `wp_options`: 145
  - `wp_postmeta`: 2
  - `wp_usermeta`: 19
  - `wp_comments`: 1
- WordPress PHP database query `SELECT 1` returned successfully.
- HTTP endpoint returned `200 OK`.
- WordPress homepage successfully rendered in a browser.

Exact row-count validation for the remaining six tables is still outstanding.

## Security Considerations

- AWS access credentials must be managed securely.
- SSH private keys must never be committed to GitHub.
- Terraform state files and local variable files must remain excluded from source control.
- Ansible sensitive variables are encrypted using Ansible Vault.
- The Ansible Vault password file is stored outside the repository.
- RDS is configured without public accessibility.
- RDS inbound MySQL traffic is restricted to the EC2 application security group.
- Database backups must be protected because they contain sensitive WordPress data.
- SSH access should be restricted to trusted IP addresses.
- HTTPS should be configured before production use.
- Database backups and recovery procedures should be tested regularly.

## Documentation

Additional project documentation:

- [Architecture](docs/ARCHITECTURE.md)
- [Deployment Guide](docs/DEPLOYMENT.md)
- [Changelog](docs/CHANGELOG.md)
- [Roadmap](docs/ROADMAP.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)

## Future Improvements

- Complete exact row-count validation for all 12 database tables.
- Verify remaining WordPress media uploads, themes, and plugins.
- Configure HTTPS with a valid TLS certificate.
- Restrict SSH access to trusted IP addresses.
- Review IAM permissions and apply least privilege.
- Implement and test database backup restoration.
- Complete disaster recovery documentation.
- Configure Amazon CloudWatch monitoring and alarms.
- Centralize application and system logs.
- Update Ansible roles for the RDS architecture.
- Add automated deployment validation to a CI/CD pipeline.
- Retire the original EC2-hosted MySQL database after the rollback period.

## Author

Cloud / DevOps Engineering Project

## License

See the [LICENSE](LICENSE) file.
