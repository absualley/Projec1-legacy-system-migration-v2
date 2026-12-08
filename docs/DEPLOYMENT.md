# Deployment Guide

## 1. Overview

This guide explains how to provision AWS infrastructure and deploy a WordPress application using Terraform and Ansible.

The project modernizes a legacy WordPress hosting environment by separating the application and database tiers.

The deployed architecture consists of:

- An Ubuntu EC2 instance running Apache, PHP, and WordPress.
- A private Amazon RDS MySQL database.
- A custom VPC with public and private subnets across two Availability Zones.
- Security groups controlling communication between the application and database.
- Ansible automation for application configuration.
- Ansible Vault for sensitive configuration and database credentials.

Terraform provisions the AWS infrastructure, while Ansible configures the application server.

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
- Appropriate AWS permissions to provision EC2, VPC, security groups, IAM, and RDS resources.

## 3. Clone the Repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
cd Project1-legacy-system-migration-v2
```

Replace the repository URL with your actual GitHub repository URL.

## 4. Configure Terraform

Navigate to the Terraform directory:

```bash
cd terraform
```

Create your local variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and confirm that the AWS region, project name, environment, instance type, and EC2 key pair name match your environment.

Initialize Terraform:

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

Apply the configuration after reviewing the plan:

```bash
terraform apply
```

Confirm the deployment when Terraform requests approval.

Retrieve the EC2 public DNS:

```bash
terraform output -raw ec2_public_dns
```

Retrieve the EC2 public IP if the output is available:

```bash
terraform output -raw ec2_public_ip
```

**Important:** If the infrastructure already exists, use the existing Terraform state and review the plan carefully. Do not initialize a separate state or recreate resources unnecessarily.

## 5. Configure Ansible Vault

Navigate to the Ansible directory:

```bash
cd ../ansible
```

The project uses Ansible Vault to protect sensitive configuration, including:

- RDS database credentials.
- WordPress database credentials.
- Database name and connection details.
- Other sensitive application configuration.

If `group_vars/all.yml` already exists as an encrypted Ansible Vault file, do not overwrite it with the example file.

Create the local Vault password directory if necessary:

```bash
mkdir -p ~/.ansible
```

The Vault password file should be stored outside the repository and contain the password used to encrypt the Ansible variables.

Set its permissions:

```bash
chmod 600 ~/.ansible/vault_pass
```

Verify that Ansible can decrypt the variables:

```bash
ansible-vault view group_vars/all.yml \
  --vault-password-file ~/.ansible/vault_pass
```

Do not commit the Vault password file or decrypted credentials.

## 6. Configure the Ansible Inventory

Update the Ansible inventory with the public DNS of the EC2 instance.

Example:

```ini
[webservers]
YOUR_EC2_PUBLIC_DNS

[webservers:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=~/.ssh/aws/wordpress-key.pem
ansible_python_interpreter=/usr/bin/python3
```

Replace `YOUR_EC2_PUBLIC_DNS` with the Terraform output.

Make sure the SSH private key path matches the key pair attached to your EC2 instance.

## 7. Validate Ansible Connectivity

From the Ansible directory, test connectivity:

```bash
ansible webservers \
  -i inventory \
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

Check playbook syntax:

```bash
ansible-playbook \
  --syntax-check \
  --vault-password-file ~/.ansible/vault_pass \
  playbook.yml
```

## 8. Provisioning and Application Deployment

The Ansible playbook organizes configuration into roles for:

- Apache
- PHP
- MySQL
- WordPress

For a fresh environment, the playbook can be used to install and configure the application components.

However, this project now uses Amazon RDS as its database tier.

**Important operational warning:** The existing MySQL role was originally designed for a local EC2-hosted MySQL database. Do not blindly execute the full playbook against the already migrated production-like application server. Review and update the role tasks first so that they do not reinstall, overwrite, or otherwise interfere with the RDS-based architecture.

For the migrated environment, the WordPress configuration template uses the RDS endpoint stored in Ansible Vault.

The WordPress database settings are configured through:

```php
define('DB_NAME', '{{ wordpress_database }}');
define('DB_USER', '{{ wordpress_db_user }}');
define('DB_PASSWORD', '{{ wordpress_db_password }}');
define('DB_HOST', '{{ wordpress_db_host }}');
```

The application configuration can be deployed with the targeted Ansible template task:

```bash
ansible webservers \
  -i inventory \
  -b \
  -m ansible.builtin.template \
  -a "src=roles/wordpress/templates/wp-config.php.j2 dest=/var/www/html/wp-config.php owner=www-data group=www-data mode=0644" \
  --vault-password-file ~/.ansible/vault_pass
```

This deploys the WordPress configuration without running the full set of roles.

## 9. Database Migration

The project includes a database migration from the original EC2-hosted MySQL database to Amazon RDS.

The migration process consists of:

1. Creating a backup of the original WordPress database.
2. Creating the private RDS MySQL database.
3. Configuring the RDS subnet group and security group.
4. Allowing MySQL traffic from the EC2 application security group.
5. Transferring the database backup.
6. Importing the database into RDS.
7. Updating the Ansible Vault database host variable.
8. Deploying the updated WordPress configuration.
9. Testing WordPress database connectivity.

The original database backup is retained for recovery during the migration rollback period.

Database backup files contain sensitive information and must not be committed to Git.

## 10. Validate the Application

Check the web server response:

```bash
curl -I http://YOUR_EC2_PUBLIC_IP
```

A successful response should include:

```text
HTTP/1.1 200 OK
```

Verify Apache:

```bash
ansible webservers \
  -i inventory \
  -b \
  -m shell \
  -a "systemctl is-active apache2"
```

Verify the RDS connection from the WordPress application:

```bash
ansible webservers \
  -i inventory \
  -b \
  -m shell \
  -a "sudo -u www-data php -r 'require \"/var/www/html/wp-load.php\"; global \$wpdb; echo \"Database: \" . DB_NAME . PHP_EOL; echo \"Database host: \" . DB_HOST . PHP_EOL; echo \"WordPress DB test: \" . \$wpdb->get_var(\"SELECT 1\") . PHP_EOL;'"
```

A successful test should display the database name, RDS endpoint, and:

```text
WordPress DB test: 1
```

To verify database tables, connect to RDS using an authorized MySQL client and run:

```sql
USE wordpress_db;
SHOW TABLES;
```

For the migrated environment, verify that all 12 WordPress tables exist.

Also compare exact row counts between the original database backup/source and RDS.

Finally, open the EC2 public IP address in a browser and confirm that the WordPress homepage loads successfully.

## 11. Automated Deployment

The repository includes a deployment script:

```bash
./deploy.sh
```

The script initializes and validates Terraform, presents the infrastructure plan, requests approval before applying changes, updates the Ansible inventory, checks connectivity, and executes the Ansible playbook.

Run it only when you intend to provision or update infrastructure.

**Important:** Review the deployment script and Ansible roles before running it against the migrated RDS-based environment. The full playbook must be made safe for the RDS architecture before using it for routine deployments.

## 12. Security Notes

- Never commit AWS credentials or private SSH keys.
- Keep Terraform state and local `.tfvars` files out of Git.
- Use Ansible Vault for sensitive variables.
- Keep the Vault password file outside the repository.
- Keep the RDS database private.
- Restrict RDS MySQL access to the EC2 application security group.
- Restrict SSH access to trusted IP addresses.
- Configure HTTPS before production use.
- Retain database backups and test recovery procedures.
- Review IAM permissions and security group rules regularly.

## 13. Cleanup

When the environment is no longer required, review the Terraform resources before destroying them.

From the Terraform directory:

```bash
terraform plan -destroy
```

If you intend to remove the infrastructure, execute:

```bash
terraform destroy
```

Review the proposed destruction and confirm only when you are ready to remove the AWS resources.

**Warning:** The RDS database has deletion protection and requires a final snapshot. Review the RDS deletion settings and backup requirements before attempting to destroy the environment. Do not disable deletion protection or delete the database unless you have explicitly decided to retire it and have secured the required backups.

## 14. Deployment Scope and Remaining Work

The project has successfully migrated the WordPress database from EC2-hosted MySQL to private Amazon RDS.

The following items remain:

- Complete exact row-count validation for all 12 migrated tables.
- Verify any remaining WordPress media files, themes, and plugins.
- Configure HTTPS using SSL/TLS.
- Restrict SSH access to trusted IP addresses.
- Implement and test database backup recovery.
- Review disaster recovery procedures.
- Add monitoring and centralized logging.
- Introduce CI/CD automation.
- Retire the original EC2-hosted MySQL database after the rollback period.

