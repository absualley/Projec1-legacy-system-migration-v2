# Deployment Guide

## 1. Overview

This guide documents how to configure, validate, and deploy the migrated WordPress application using Terraform and Ansible.

The project modernizes a legacy WordPress hosting environment by separating the application and database tiers.

The deployed architecture consists of:

- An Ubuntu EC2 instance running Apache, PHP, and WordPress.
- A private Amazon RDS MySQL database.
- A custom VPC with public and private subnets across two Availability Zones.
- Security Groups controlling communication between the application and database.
- Terraform for AWS infrastructure management.
- Ansible for application server configuration.
- Ansible Vault for sensitive configuration and database credentials.
- GitHub Actions for automated CI validation.
- CloudWatch for infrastructure monitoring and alerting.

Terraform manages the AWS infrastructure, while Ansible configures the application server and WordPress database connection.

**Deployment distinction:** GitHub Actions automates CI validation. Application deployment is initiated locally using `./deploy.sh`. GitHub Actions does not currently trigger the deployment automatically.

## 2. Prerequisites

Install and configure the following tools on your local machine:

- AWS CLI
- Terraform
- Ansible
- Git
- SSH client
- MySQL client (for database administration and validation)

You also need:

- An AWS account with appropriate permissions.
- AWS CLI credentials configured locally.
- An existing EC2 SSH key pair and its private key.
- Access to the project repository.
- An Ansible Vault password.
- Access to the existing Terraform state when managing existing infrastructure.

## 3. Clone the Repository

Clone the repository:

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
cd Project1-legacy-system-migration-v2
```

Replace the repository URL with the actual GitHub repository URL.

For an existing local project checkout, navigate to the project directory instead of cloning another copy.

## 4. Configure Terraform

Navigate to the Terraform directory:

```bash
cd terraform
```

Create your local variables file if it does not already exist:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and confirm that the AWS region, project name, environment, instance type, and EC2 key pair name match the intended environment.

Initialize Terraform when setting up a working directory:

```bash
terraform init
```

Validate the configuration:

```bash
terraform validate
```

Review the proposed infrastructure changes:

```bash
terraform plan
```

**Important operational guidance:**

- Use the existing Terraform state when managing the existing environment.
- Do not create a separate state for already managed infrastructure.
- Review every Terraform plan before approving infrastructure changes.
- Do not run `terraform apply` merely to deploy WordPress application configuration.
- The GitHub Actions CI workflow validates Terraform but does not provision AWS resources.

Retrieve the EC2 public DNS if the Terraform output is available:

```bash
terraform output -raw ec2_public_dns
```

Retrieve the EC2 public IP if the output is available:

```bash
terraform output -raw ec2_public_ip
```

## 5. Configure Ansible Vault

Navigate to the Ansible directory from the Terraform directory:

```bash
cd ../ansible
```

The project uses Ansible Vault to protect sensitive configuration, including:

- RDS database credentials.
- WordPress database credentials.
- Database name and connection details.
- Other sensitive application configuration.

The encrypted file is:

```text
group_vars/all.yml
```

Do not overwrite an existing encrypted Vault file with the example file.

The local Vault password file is stored outside the repository:

```text
~/.ansible/vault_pass
```

Create the directory if necessary:

```bash
mkdir -p ~/.ansible
```

Set restrictive permissions on the Vault password file:

```bash
chmod 600 ~/.ansible/vault_pass
```

The password file must already contain the password used to encrypt the Ansible variables.

Do not display decrypted credentials in terminal output unnecessarily, and never commit the Vault password file or decrypted credentials.

## 6. Configure the Ansible Inventory

The inventory identifies the EC2 application server.

The project inventory is:

```text
ansible/inventory
```

Example configuration:

```ini
[webservers]
YOUR_EC2_PUBLIC_DNS

[webservers:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=~/.ssh/aws/wordpress-key.pem
ansible_python_interpreter=/usr/bin/python3
```

Replace `YOUR_EC2_PUBLIC_DNS` with the correct EC2 public DNS.

Confirm that:

- The EC2 instance is running.
- The SSH key path is correct.
- The key pair matches the key attached to the EC2 instance.
- The security group permits SSH from the connecting workstation.

## 7. Validate Ansible Connectivity and Syntax

Run these commands from the project root.

Test EC2 connectivity:

```bash
ANSIBLE_CONFIG=ansible/ansible.cfg ansible \
  -i ansible/inventory \
  webservers \
  -m ping \
  --vault-password-file ~/.ansible/vault_pass
```

Expected result:

```text
SUCCESS => {
    "changed": false,
    "ping": "pong"
}
```

Validate the active playbook syntax:

```bash
ANSIBLE_CONFIG=ansible/ansible.cfg ansible-playbook \
  -i ansible/inventory \
  --syntax-check \
  ansible/playbook.yml \
  --vault-password-file ~/.ansible/vault_pass
```

A successful syntax check confirms that Ansible can parse the playbook.

## 8. Application Configuration and Deployment

The active Ansible playbook is:

```text
ansible/playbook.yml
```

It uses the following roles:

- Apache
- PHP
- WordPress

The MySQL role remains in the repository but is excluded from the active playbook because the WordPress database has been migrated to Amazon RDS.

The WordPress configuration template is:

```text
ansible/roles/wordpress/templates/wp-config.php.j2
```

It uses Ansible variables for the database connection:

```php
define('DB_NAME', '{{ wordpress_database }}');
define('DB_USER', '{{ wordpress_db_user }}');
define('DB_PASSWORD', '{{ wordpress_db_password }}');
define('DB_HOST', '{{ wordpress_db_host }}');
```

The database endpoint and credentials are stored in encrypted Ansible Vault variables.

### Deployment Script

The project includes a local deployment script:

```text
deploy.sh
```

Run it from the project root:

```bash
./deploy.sh
```

The script performs four stages:

1. Checks required Ansible commands and files.
2. Validates Ansible playbook syntax.
3. Tests connectivity to the EC2 application server.
4. Executes the Ansible playbook.

A successful deployment should report:

```text
Deployment completed successfully!
```

The successful project deployment reported:

- Ansible connectivity: successful.
- Apache configuration: successful.
- PHP packages: installed.
- WordPress configuration: deployed.
- Failed tasks: zero.

The script does not run Terraform commands or destroy infrastructure.

## 9. Database Migration

The project migrated the WordPress database from the original EC2-hosted MySQL database to private Amazon RDS.

The completed migration process included:

1. Verifying the original WordPress database on EC2.
2. Creating a database backup using `mysqldump`.
3. Transferring the SQL backup to the local workstation.
4. Connecting to private RDS through an SSH tunnel via EC2.
5. Creating and configuring the WordPress database user on RDS.
6. Importing the database backup into RDS.
7. Confirming all 12 WordPress tables were present.
8. Comparing row counts for all 12 tables against the original database.
9. Updating the database host in Ansible Vault.
10. Deploying the updated WordPress configuration.
11. Testing WordPress database connectivity against RDS.

The original EC2-hosted MySQL
