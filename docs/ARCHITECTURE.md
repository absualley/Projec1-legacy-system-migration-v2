# System Architecture

## 1. Overview

This project modernizes a legacy WordPress hosting environment on Amazon Web Services (AWS).

Terraform provisions the AWS infrastructure, while Ansible automates server configuration and WordPress deployment.

The architecture separates the WordPress application from its database by hosting the application on Amazon EC2 and the database on Amazon RDS for MySQL.

The implementation demonstrates infrastructure automation, network isolation, database migration, configuration management, and application validation.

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
- **Private route table:** Keeps private subnet routes isolated from direct internet access.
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
- Public IP: `3.230.115.68`
- Operating system: Ubuntu 24.04 LTS
- Web server: Apache
- Database client: MySQL 8.0 client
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

The RDS subnet group uses private subnets in two Availability Zones. Multi-AZ deployment provides a standby database instance in a separate Availability Zone for availability and failover.

## 3. Application Architecture

The application uses three logical layers:

| Layer | Technology | Responsibility |
|---|---|---|
| Presentation | Apache | Handles HTTP requests |
| Application | PHP / WordPress | Processes application logic |
| Data | Amazon RDS for MySQL | Stores WordPress content and configuration |

Apache, PHP, and WordPress run on the EC2 instance. The database runs separately on Amazon RDS.

The original local MySQL database on EC2 has been retained as a rollback option during migration verification.

## 4. Infrastructure Automation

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

Terraform uses the AWS provider and manages infrastructure configuration through version-controlled `.tf` files.

### Ansible

Ansible configures the EC2 instance and deploys the WordPress application.

The playbook organizes server configuration into roles:

- Apache installation and configuration
- PHP installation
- MySQL installation and database setup
- WordPress deployment and configuration

The WordPress configuration template uses Ansible variables for the database name, username, password, and database host.

Ansible Vault encrypts sensitive configuration variables, including database credentials and the RDS endpoint.

For the database migration cutover, the WordPress template was deployed separately using Ansible's template module. The full playbook was not rerun, avoiding unnecessary changes to the local MySQL service.

## 5. Database Migration Architecture

The project migrated the WordPress database from the local MySQL database on EC2 to Amazon RDS.

### Migration Workflow

1. Verified the source WordPress database on EC2.
2. Created a database backup using `mysqldump`.
3. Transferred the SQL backup from EC2 to the local Mac.
4. Connected to private RDS through an SSH tunnel via EC2.
5. Created and configured the WordPress database user on RDS.
6. Imported the SQL backup into RDS.
7. Verified the migrated WordPress tables.
8. Compared exact row counts for six important tables.
9. Updated the WordPress database host in Ansible Vault.
10. Deployed the updated `wp-config.php` using Ansible.
11. Tested WordPress database connectivity against RDS.
12. Verified the website through HTTP and a browser.

### Database Connectivity

WordPress connects to RDS using its private endpoint on port `3306`.

The RDS security group permits MySQL traffic from the EC2 application security group rather than allowing unrestricted database access.

The database is not publicly accessible.

## 6. Deployment Flow

1. Terraform initializes the AWS provider.
2. Terraform validates the configuration.
3. Terraform provisions the AWS infrastructure.
4. Terraform outputs provide infrastructure details.
5. Ansible inventory identifies the EC2 application server.
6. Ansible verifies SSH connectivity.
7. Ansible configures the application server.
8. WordPress is deployed and configured.
9. The source database is backed up and migrated to RDS.
10. Ansible Vault stores the RDS endpoint and database credentials.
11. Ansible deploys the updated WordPress configuration.
12. WordPress database connectivity and website availability are tested.

## 7. Security Design

Security controls include:

- VPC isolation using public and private subnets.
- Security Groups controlling application and database traffic.
- RDS configured as non-publicly accessible.
- RDS storage encryption.
- SSH key-based authentication.
- IAM instance profile attached to EC2.
- Ansible Vault for encrypted configuration variables.
- Terraform state and sensitive variable files excluded from Git.
- Database access restricted to the EC2 application security group.

Further production hardening includes:

- Restricting SSH access to trusted IP addresses.
- Configuring HTTPS with a valid TLS certificate.
- Reviewing IAM permissions using least privilege.
- Implementing database backup and recovery testing.
- Protecting and securely storing Terraform state.

## 8. Deployment Validation

The following checks have been completed successfully:

- Terraform infrastructure provisioning.
- Ansible SSH connectivity test.
- RDS instance status confirmed as `available`.
- RDS Multi-AZ configuration verified.
- RDS public accessibility confirmed disabled.
- EC2-to-RDS connectivity on port `3306`.
- WordPress database imported into RDS.
- Twelve WordPress tables confirmed present.
- Six important table row counts compared successfully.
- Ansible Vault RDS endpoint verified.
- WordPress configuration deployed using Ansible.
- WordPress PHP database query returned `1` using `SELECT 1`.
- HTTP request returned `200 OK`.
- WordPress homepage loaded successfully in the browser.

The exact row counts for all twelve tables and HTTPS configuration remain pending.

## 9. Current Architecture Limitations

- The application currently runs on a single EC2 instance.
- HTTPS is not yet configured.
- SSH access requires further restriction.
- The original local MySQL database remains available for rollback and has not yet been retired.
- Full application recovery and disaster recovery procedures require further testing.
- Monitoring and centralized logging require further implementation.

## 10. Future Architecture Improvements

- Configure HTTPS with a valid TLS certificate.
- Restrict SSH access to trusted IP addresses.
- Complete full database migration validation.
- Implement and test automated backups and recovery.
- Retire the original local MySQL database after successful validation and an approved rollback period.
- Introduce an Application Load Balancer if multiple application instances are deployed.
- Add monitoring, centralized logging, and alerting.
- Implement a CI/CD pipeline for controlled application deployments.
