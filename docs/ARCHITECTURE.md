# System Architecture

## 1. Overview

This project deploys a WordPress application on AWS using Terraform for infrastructure provisioning and Ansible for server configuration.

The architecture separates infrastructure provisioning from application configuration to support repeatable deployments.

## 2. AWS Infrastructure

The AWS environment includes:

- **VPC:** Provides an isolated network environment.
- **Public subnet:** Hosts the Ubuntu EC2 application server.
- **Internet Gateway:** Enables internet connectivity.
- **Route table:** Directs public subnet internet traffic through the Internet Gateway.
- **Security Group:** Controls inbound and outbound traffic.
- **EC2 instance:** Hosts Apache, PHP, MySQL, and WordPress.

## 3. Application Architecture

The application uses a traditional three-tier logical structure:

| Layer | Technology | Responsibility |
|---|---|---|
| Presentation | Apache | Handles HTTP requests |
| Application | PHP / WordPress | Processes application logic |
| Data | MySQL | Stores WordPress content and configuration |

In the current implementation, Apache, PHP, and MySQL run on the same EC2 instance. These are logical application layers, not separate servers.

## 4. Infrastructure Automation

### Terraform

Terraform manages AWS infrastructure, including:

- VPC and subnet resources
- Internet Gateway and routing
- Security Groups
- EC2 instance
- IAM resources
- Infrastructure outputs

### Ansible

Ansible configures the EC2 instance and deploys the application.

The playbook uses roles to organize server configuration, including:

- Apache installation and configuration
- PHP installation
- MySQL installation and database setup
- WordPress deployment and configuration

Ansible Vault encrypts sensitive configuration variables.

## 5. Deployment Flow

1. Terraform initializes the AWS provider.
2. Terraform validates the configuration.
3. Terraform provisions AWS resources.
4. Terraform returns the EC2 public DNS.
5. The deployment script updates the Ansible inventory.
6. Ansible verifies SSH connectivity.
7. Ansible configures the server and database.
8. Ansible deploys WordPress.
9. The application is validated through HTTP and database checks.

## 6. Security Design

Security controls include:

- AWS Security Groups for network access control.
- SSH key-based authentication.
- Ansible Vault for encrypted configuration variables.
- Git ignore rules for local Terraform state, variable files, and private keys.

Production improvements include restricting SSH access, implementing HTTPS, separating the database from the application server, and using managed database services.

## 7. Current Architecture Limitations

- Apache, PHP, MySQL, and WordPress share one EC2 instance.
- The database is not hosted on Amazon RDS.
- HTTPS is not yet configured.
- Application and database availability depend on a single EC2 instance.
- Existing WordPress content and media have not yet been migrated from a legacy installation.

## 8. Future Architecture Improvements

- Move MySQL to Amazon RDS.
- Configure HTTPS using AWS Certificate Manager and an appropriate endpoint.
- Introduce an Application Load Balancer if multiple application instances are deployed.
- Implement automated backups and recovery.
- Add monitoring, centralized logging, and alerting.
- Implement a CI/CD pipeline for controlled application deployments.
