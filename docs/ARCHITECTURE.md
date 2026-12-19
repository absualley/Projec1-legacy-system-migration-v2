# System Architecture

## 1. Overview

This project modernizes a legacy WordPress hosting environment on Amazon Web Services (AWS).

Terraform provisions and manages the AWS infrastructure, while Ansible automates application server configuration and WordPress database connection deployment.

The architecture separates the WordPress application from its database by hosting the application on Amazon EC2 and the database on Amazon RDS for MySQL.

The implementation demonstrates infrastructure as code, network isolation, database migration, configuration management, monitoring, backup and recovery testing, and application validation.

## 2. AWS Infrastructure

The AWS environment is deployed in the `us-east-1` region.

### Virtual Private Cloud

- **VPC CIDR:** `10.0.0.0/16`
- **Public subnet:** `10.0.1.0/24` in `us-east-1a`
- **Private subnet A:** `10.0.2.0/24` in `us-east-1a`
- **Private subnet B:** `10.0.3.0/24` in `us-east-1b`

### Network Components

- **VPC:** Provides an isolated network environment.
- **Internet Gateway:** Provides internet connectivity for the public subnet.
- **Public route table:** Routes internet-bound traffic through the Internet Gateway.
- **Private route table:** Keeps the database subnets isolated from direct internet access.
- **Public subnet:** Hosts the Ubuntu EC2 application server.
- **Private subnets:** Host the RDS database deployment across two Availability Zones.

### Compute and Database

| Component | Technology | Responsibility |
|---|---|---|
| Application server | Ubuntu 24.04 LTS on EC2 | Hosts WordPress |
| Web server | Apache | Handles HTTP requests |
| Application runtime | PHP | Executes WordPress |
| Application | WordPress | Provides website functionality |
| Database | Amazon RDS for MySQL 8.0 | Stores WordPress data |
| Database access | MySQL port 3306 | EC2-to-RDS communication |

### EC2 Configuration

- Instance type: `t3.micro`
- Operating system: Ubuntu 24.04 LTS
- Web server: Apache
- Database client: MySQL client
- IAM instance profile attached

### RDS Configuration

- Engine: MySQL 8.0.46
- Instance class: `db.t3.medium`
- Database name: `wordpress_db`
- Storage: 20 GiB gp3
- Storage encryption: Enabled
- Multi-AZ deployment: Enabled
- Public accessibility: Disabled
- Backup retention: 7 days
- Deletion protection: Enabled
- Database port: `3306`

The RDS subnet group uses private subnets in two Availability Zones. Multi-AZ deployment provides a standby database in a separate Availability Zone to support availability and failover.

## 3. Application Architecture

The application uses three logical layers:

| Layer | Technology | Responsibility |
|---|---|---|
| Presentation | Apache | Handles HTTP requests |
| Application | PHP / WordPress | Processes application logic |
| Data | Amazon RDS for MySQL | Stores WordPress content and configuration |

Apache, PHP, and WordPress run on the EC2 instance. The WordPress database runs separately on Amazon RDS.

The original local MySQL database on EC2 has been retained temporarily as a rollback option. It has not been retired.

## 4. Infrastructure and Configuration Automation

### Terraform

Terraform manages AWS infrastructure, including:

- VPC and subnet resources
- Internet Gateway and routing
- Public and private route tables
- Security Groups
- EC2 instance
- IAM roles and instance profile
- RDS database instance
- RDS subnet group
- Database security group
- CloudWatch monitoring resources

Terraform configuration is maintained in version-controlled `.tf` files. Sensitive variable files and local Terraform state are excluded from Git.

### Ansible

Ansible configures the EC2 application server.

The active playbook uses these roles:

- Apache installation and configuration
- PHP installation
- WordPress configuration

The MySQL role remains in the repository but is excluded from the active playbook because the WordPress database has been migrated to Amazon RDS.

The WordPress configuration template uses Ansible variables for the database name, username, password, and database host.

Ansible Vault encrypts sensitive configuration variables.

The deployment script, `deploy.sh`, checks required tools and files, validates Ansible syntax, tests EC2 connectivity, and runs the Ansible playbook.

The deployment script is initiated locally from the project workstation.

## 5. Database Migration Architecture

The project migrated the WordPress database from the local MySQL database on EC2 to Amazon RDS.

### Migration Workflow

1. Verified the source WordPress database on EC2.
2. Created a database backup using `mysqldump`.
3. Transferred the SQL backup from EC2 to the local workstation.
4. Connected to private RDS through an SSH tunnel via EC2.
5. Created and configured the WordPress database user on RDS.
6. Imported the SQL backup into RDS.
7. Confirmed that all 12 WordPress tables were present.
8. Compared row counts for all 12 tables against the original database.
9. Updated the WordPress database host in Ansible Vault.
10. Deployed the updated `wp-config.php` using Ansible.
11. Tested WordPress database connectivity against RDS.
12. Verified website availability through HTTP and a browser.

### Database Connectivity

WordPress connects to RDS using its private endpoint on port `3306`.

The RDS security group permits MySQL traffic from the EC2 application security group rather than allowing unrestricted database access.

The database is not publicly accessible.

## 6. Deployment and CI/CD Flow

### Infrastructure Deployment

1. Terraform initializes the AWS provider.
2. Terraform validates the configuration.
3. Terraform provisions the AWS infrastructure.
4. Terraform outputs provide infrastructure details.
5. Ansible inventory identifies the EC2 application server.
6. Ansible verifies SSH connectivity.
7. Ansible configures Apache and PHP.
8. Ansible deploys the WordPress database configuration.
9. WordPress database connectivity and website availability are tested.

### Continuous Integration

GitHub Actions automates CI validation when changes are pushed to the `main` branch or a pull request targets `main`.

The workflow validates:

- Terraform formatting
- Terraform initialization and configuration
- Ansible syntax
- Bash script syntax

The GitHub Actions CI workflow completed successfully.

Terraform infrastructure provisioning is not executed by the CI workflow.

### Continuous Deployment

Application deployment is automated through the local `deploy.sh` script and Ansible playbook.

The deployment workflow:

1. Checks required commands and files.
2. Validates Ansible playbook syntax.
3. Tests connectivity to the EC2 application server.
4. Runs the Ansible playbook.
5. Deploys the WordPress database configuration.

The deployment was successfully executed from the local workstation.

GitHub Actions does not currently trigger this deployment automatically.

## 7. Security Design

Implemented security controls include:

- VPC isolation using public and private subnets.
- Security Groups controlling application and database traffic.
- RDS configured as non-publicly accessible.
- RDS storage encryption.
- Multi-AZ database deployment.
- SSH key-based authentication.
- IAM instance profile attached to EC2.
- Ansible Vault for encrypted configuration variables.
- Terraform state and sensitive variable files excluded from Git.
- Database access restricted to the EC2 application security group.

Further production hardening includes:

- Restricting SSH access to trusted IP addresses.
- Configuring HTTPS with a valid TLS certificate.
- Reviewing IAM permissions using least privilege.
- Reviewing secrets management and credential rotation procedures.
- Protecting and securely storing Terraform state.

## 8. Monitoring, Backup, and Recovery

### CloudWatch Monitoring

Amazon CloudWatch monitoring has been configured for the application and database infrastructure.

Implemented monitoring includes:

- EC2 CPU utilization alarm.
- EC2 instance status check alarm.
- RDS CPU utilization alarm.
- RDS free storage space alarm.
- RDS database connections alarm.
- CloudWatch dashboard for project monitoring.
- SNS email notifications for monitoring alerts.

The configured CloudWatch alarms were verified in an OK state.

### Backup and Recovery Testing

RDS automated backups are configured with a 7-day retention period.

A manual RDS snapshot was created and retained for recovery purposes.

A disaster recovery test was performed by restoring the snapshot to a temporary RDS instance.

The restored database was checked to confirm that all 12 WordPress tables and their row counts matched the production database.

The temporary restore instance was deleted after successful validation. The manual snapshot was retained.

Exact Recovery Time Objective (RTO) and Recovery Point Objective (RPO) measurements have not been established.

## 9. Deployment Validation

The following checks have been completed successfully:

- Terraform infrastructure provisioning.
- Ansible playbook syntax validation.
- Ansible SSH connectivity test.
- RDS instance status confirmed as `available`.
- RDS Multi-AZ configuration verified.
- RDS public accessibility confirmed disabled.
- EC2-to-RDS connectivity on port `3306`.
- WordPress database imported into RDS.
- All 12 WordPress tables confirmed present.
- Row counts for all 12 tables compared successfully against the original database.
- Ansible Vault configuration verified.
- WordPress configuration deployed using Ansible.
- WordPress database query returned `1` using `SELECT 1`.
- HTTP request returned `200 OK`.
- WordPress homepage loaded successfully in the browser.
- GitHub Actions CI workflow completed successfully.
- Local Ansible deployment script completed successfully.
- CloudWatch alarms and dashboard configured and verified.
- RDS snapshot restore test completed successfully.

## 10. Current Architecture Limitations

- The application currently runs on a single EC2 instance.
- HTTPS is not yet configured.
- SSH access requires further restriction for production use.
- The original local MySQL database remains available for rollback and has not yet been retired.
- RTO and RPO have not been formally measured.
- GitHub Actions automates CI validation but does not automatically trigger application deployment.

## 11. Future Architecture Improvements

Potential production improvements include:

- Configure HTTPS with a valid TLS certificate.
- Restrict SSH access to trusted IP addresses.
- Retire the original local MySQL database after an approved rollback period.
- Establish and test measurable RTO and RPO targets.
- Introduce an Application Load Balancer if multiple application instances are deployed.
- Consider scaling the application tier for higher availability.
- Expand centralized logging and operational monitoring.
- Consider integrating the Ansible deployment process with an approved automated release workflow.
- Review IAM permissions, secrets management, and Terraform state storage for production readiness.
