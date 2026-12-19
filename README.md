# Legacy System Migration to AWS

## Project Overview

This project demonstrates the migration and modernization of a legacy WordPress application from a traditional server environment to AWS.

The objective was to build a secure, maintainable cloud environment using Infrastructure as Code, configuration management, database migration, monitoring, backup, and deployment automation, while improving database availability through Amazon RDS Multi-AZ.
The project uses Terraform to provision AWS infrastructure, Ansible to configure and deploy the application, Amazon RDS for managed database hosting, and GitHub Actions to automate CI validation.

## Business Scenario

An organization is operating a legacy WordPress application with its web server and database hosted together. This creates operational challenges involving scalability, availability, maintenance, security, and disaster recovery.

The project modernizes this environment by separating the application and database tiers and migrating the database to Amazon RDS.

## Project Objectives

- Provision AWS infrastructure using Terraform.
- Deploy an Ubuntu EC2 instance running Apache, PHP, and WordPress.
- Migrate the WordPress database from local MySQL to Amazon RDS.
- Configure secure communication between EC2 and private RDS.
- Automate server configuration using Ansible.
- Implement CI validation using GitHub Actions.
- Automate application configuration deployment using Ansible.
- Configure CloudWatch monitoring and alarms.
- Create and test an RDS disaster recovery snapshot and restore.
- Document deployment procedures, architecture, troubleshooting, and lessons learned.

## AWS Architecture

The solution uses a multi-tier architecture:

- **VPC:** Isolated AWS network.
- **Public subnet:** Hosts the WordPress EC2 application server.
- **Private subnets:** Host the Amazon RDS database across two Availability Zones.
- **EC2:** Ubuntu 24.04 LTS running Apache, PHP, and WordPress.
- **Amazon RDS:** Managed MySQL database hosting the WordPress database.
- **Security groups:** Restrict database access to the application server.
- **CloudWatch:** Monitors infrastructure health and resource utilization.
- **SNS:** Delivers monitoring alarm notifications.

## Technology Stack

| Category | Technologies |
|---|---|
| Cloud | AWS |
| Infrastructure as Code | Terraform |
| Configuration Management | Ansible |
| Operating System | Ubuntu 24.04 LTS |
| Web Server | Apache |
| Application | WordPress |
| Database | Amazon RDS MySQL |
| Programming/Scripting | Bash, PHP, YAML |
| CI | GitHub Actions |
| Deployment Automation | Ansible, Bash |
| Monitoring | Amazon CloudWatch |
| Notifications | Amazon SNS |
| Version Control | Git and GitHub |

## Repository Structure

```text
Project1-legacy-system-migration-v2/
├── .github/
│   └── workflows/
│       └── ci.yml
├── ansible/
│   ├── group_vars/
│   │   └── all.yml.example
│   ├── roles/
│   │   ├── apache/
│   │   ├── php/
│   │   ├── wordpress/
│   │   └── mysql/
│   ├── inventory
│   ├── ansible.cfg
│   ├── playbook.yml
│   └── requirements.yml
├── docs/
│   ├── ARCHITECTURE.md
│   ├── CHANGELOG.md
│   ├── DEPLOYMENT.md
│   ├── ROADMAP.md
│   └── TROUBLESHOOTING.md
├── terraform/
├── deploy.sh
├── README.md
└── .gitignore
```

## Infrastructure Provisioning with Terraform

Terraform provisions the AWS infrastructure required for the application.

The infrastructure includes:

- VPC and subnet configuration.
- Internet gateway and routing.
- EC2 application server.
- Security groups.
- Amazon RDS MySQL instance.
- Private database subnet group.
- CloudWatch alarms and dashboard.
- SNS monitoring notifications.

Terraform configuration is maintained in the `terraform/` directory.

Typical Terraform workflow:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Infrastructure changes are reviewed before applying them.

**Note:** Terraform validation is included in the GitHub Actions CI workflow. The workflow does not automatically apply infrastructure changes.

## Database Migration

The original WordPress database was hosted locally on the EC2 server.

The database was migrated to Amazon RDS MySQL to separate the application and database tiers.

Migration activities included:

1. Backing up the original WordPress database.
2. Creating the RDS MySQL instance.
3. Configuring private database access.
4. Creating the WordPress database and database user.
5. Importing the database backup into RDS.
6. Updating the WordPress database configuration.
7. Verifying database connectivity and table contents.

The migration was validated by checking that all 12 WordPress tables were present and that the corresponding row counts matched the original database.

The WordPress application was also tested to confirm that it could communicate with the RDS database.

## Configuration Management with Ansible

Ansible automates application server configuration and deployment tasks.

The active playbook configures:

- Apache web server.
- PHP packages and dependencies.
- WordPress database connection settings.

The MySQL Ansible role remains in the repository as part of the original implementation, but it is excluded from the active playbook because the database now runs on Amazon RDS.

Sensitive Ansible variables are protected using Ansible Vault.

The deployment script is:

```bash
./deploy.sh
```

The script performs the following actions:

1. Checks that Ansible commands and required files are available.
2. Validates the Ansible playbook syntax.
3. Tests SSH connectivity to the EC2 instance.
4. Executes the Ansible playbook to configure the application server and deploy the WordPress configuration.

The deployment process was successfully tested.

## Continuous Integration and Application Deployment

Continuous integration is automated through GitHub Actions. Application deployment is handled separately using the Ansible playbook and the local `./deploy.sh` script.

### Continuous Integration (CI) — GitHub Actions

GitHub Actions automates code and configuration validation.

The workflow is located at:

```text
.github/workflows/ci.yml
```

It runs on pushes to the `main` branch and pull requests targeting `main`.

The workflow validates:

- Terraform formatting.
- Terraform initialization and configuration.
- Terraform validation.
- Python and Ansible dependencies.
- Ansible playbook syntax.
- Bash script syntax.

The GitHub Actions workflow was successfully executed and verified.

**Result:** CI validation completed successfully.

### Application Deployment Automation — Ansible and Bash

The deployment portion was implemented using Ansible and the `deploy.sh` automation script.

Unlike the CI workflow, deployment is initiated by running the script from the local development environment:

```bash
./deploy.sh
```

The script performs the deployment checks, that Ansible commands and required files are available.
Validates the Ansible playbook syntax.
Tests SSH connectivity to the EC2 instance.
Executes the Ansible playbook to configure the application server and deploy the WordPress configuration.
The deployment process was successfully tested.

After deployment, the application was verified using an HTTP request and returned:

```text
HTTP/1.1 200 OK
```

**Result:** Automated Ansible-based deployment was successfully implemented and tested.

**Implementation distinction:** GitHub Actions automates CI validation. The Ansible deployment script automates the CD portion but is manually initiated. A GitHub Actions job that automatically triggers deployment was not implemented.

## Monitoring and Alerting

Amazon CloudWatch was configured to monitor application and database infrastructure.

Monitoring includes:

- EC2 CPU utilization.
- EC2 instance status checks.
- RDS CPU utilization.
- RDS free storage space.
- RDS database connections.

A CloudWatch dashboard was created to provide a centralized view of infrastructure health.

Amazon SNS was configured to deliver monitoring notifications.

The CloudWatch alarms were verified after configuration.

## Disaster Recovery and Backup Testing

An RDS manual snapshot was created to demonstrate database recovery capability.

A temporary database instance was restored from the snapshot and tested.

Validation included:

- Confirming the restored database was available.
- Verifying the WordPress database.
- Checking all 12 WordPress tables.
- Comparing table row counts against the original database.

The temporary restore instance was deleted after successful testing.

The manual snapshot was retained.

Formal recovery time objective (RTO) and recovery point objective (RPO) measurements were not performed.

## Deployment Validation and Results

The following project components were tested:

| Component | Validation |
|---|---|
| Terraform | Formatting and configuration validation |
| EC2 | Application server provisioned |
| Apache | Service running |
| PHP | Required packages installed |
| WordPress | Application responding successfully |
| RDS | Database connectivity verified |
| Database migration | 12 tables and row counts verified |
| Ansible | Playbook execution successful |
| Deployment script | Executed successfully |
| GitHub Actions | CI workflow successful |
| CloudWatch | Dashboard and alarms configured |
| Disaster recovery | Snapshot restore tested |

## Security Considerations

Security measures implemented include:

- Database hosted in private subnets.
- RDS access restricted to the EC2 application security group.
- Encrypted RDS storage.
- Ansible Vault for sensitive configuration variables.
- Sensitive Terraform variable files and Terraform state files are excluded from Git.
- Database backup files excluded from Git.
- RDS deletion protection enabled.
- Database backups retained through RDS backup configuration.

Additional production hardening, including stricter SSH access controls and HTTPS configuration, should be completed before a production launch.

## Lessons Learned

This project provided practical experience with:

- Designing AWS VPC networking.
- Provisioning cloud resources using Terraform.
- Troubleshooting IAM permissions and AWS credentials.
- Configuring EC2 and Amazon RDS connectivity.
- Migrating a WordPress database.
- Managing application configuration with Ansible.
- Protecting sensitive variables using Ansible Vault.
- Automating CI validation with GitHub Actions.
- Automating application deployment with Bash and Ansible.
- Monitoring AWS resources with CloudWatch.
- Testing database recovery through RDS snapshots.
- Managing source code and project documentation using Git and GitHub.

## Documentation

Additional project documentation:

- [Architecture](docs/ARCHITECTURE.md)
- [Deployment Guide](docs/DEPLOYMENT.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Changelog](docs/CHANGELOG.md)
- [Roadmap](docs/ROADMAP.md)

## Project Outcome

The legacy WordPress application was successfully migrated to an AWS environment with the application and database operating in separate tiers.

Terraform was used to provision infrastructure, Ansible automated server configuration and deployment, GitHub Actions validated project changes, and CloudWatch provided infrastructure monitoring.

The database migration and disaster recovery restore were tested successfully.

Both CI validation and Ansible-based automated deployment were implemented and verified. The project demonstrates practical cloud engineering, infrastructure automation, configuration management, database migration, monitoring, and operational troubleshooting.

## License

This project is intended for educational and portfolio demonstration purposes.
