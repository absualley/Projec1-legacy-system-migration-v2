# Deployment Guide

## 1. Overview

This guide explains how to provision AWS infrastructure and deploy WordPress using Terraform and Ansible.

The deployment uses an Ubuntu EC2 instance running Apache, PHP, MySQL, and WordPress.

## 2. Prerequisites

Install and configure the following tools on your local machine:

- AWS CLI
- Terraform
- Ansible
- Git
- SSH client

You also need:

- An AWS account with appropriate permissions.
- AWS CLI credentials configured locally.
- An existing EC2 SSH key pair and its private key.
- Access to the project repository.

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

## 5. Configure Ansible

Navigate to the Ansible directory:

```bash
cd ../ansible
```

Create a local variables file from the example if needed:

```bash
cp group_vars/all.yml.example group_vars/all.yml
```

**Important:** If `group_vars/all.yml` already exists as an encrypted Ansible Vault file, do not overwrite it with the example. Use the existing encrypted file.

Configure the Ansible Vault password file outside the repository:

```bash
mkdir -p ~/.ansible
chmod 600 ~/.ansible/vault_pass
```

The Vault password file must contain the password used to encrypt the Ansible variables.

Verify that Ansible can decrypt the variables:

```bash
ansible-vault view group_vars/all.yml \
  --vault-password-file ~/.ansible/vault_pass
```

Do not commit the Vault password file.

## 6. Configure the Inventory

Update the Ansible inventory with the public DNS of the EC2 instance.

The inventory should identify the web server and the correct SSH private key path.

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

## 7. Validate Ansible Connectivity

Test connectivity:

```bash
ansible webservers -m ping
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
ansible-playbook --syntax-check \
  --vault-password-file ~/.ansible/vault_pass \
  playbook.yml
```

## 8. Deploy WordPress

Run the Ansible playbook:

```bash
ansible-playbook \
  --vault-password-file ~/.ansible/vault_pass \
  playbook.yml
```

Ansible installs and configures the required services, prepares the database, and deploys WordPress.

## 9. Validate the Application

Check the web server response:

```bash
curl -I http://YOUR_EC2_PUBLIC_IP
```

A successful response should include:

```text
HTTP/1.1 200 OK
```

Verify Apache and MySQL services:

```bash
ansible webservers -b -m shell \
  -a "systemctl is-active apache2 mysql"
```

Verify the WordPress database tables:

```bash
ansible webservers -b -m shell \
  -a "mysql -e 'SHOW TABLES FROM wordpress_db;'"
```

Open the EC2 public IP address in a browser and complete the WordPress installation if it has not already been completed.

## 10. Automated Deployment

The repository includes a deployment script:

```bash
./deploy.sh
```

The script initializes and validates Terraform, presents the infrastructure plan, requests approval before applying changes, updates the Ansible inventory, checks connectivity, and executes the Ansible playbook.

Run it only when you intend to provision or update infrastructure. Review Terraform's proposed changes before approving them.

## 11. Security Notes

- Never commit AWS credentials or private SSH keys.
- Keep Terraform state and local `.tfvars` files out of Git.
- Use Ansible Vault for sensitive variables.
- Keep the Vault password file outside the repository.
- Restrict SSH access to trusted IP addresses.
- Configure HTTPS before production use.

## 12. Cleanup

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

**Warning:** Destroying infrastructure can permanently remove running services and associated data. Back up anything you need first.

## 13. Deployment Scope

This guide deploys a fresh WordPress installation. Importing an existing site's database, media uploads, themes, and plugins requires additional migration steps not covered by the current deployment.
