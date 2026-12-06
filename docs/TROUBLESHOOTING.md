# Troubleshooting Guide

## Overview

This document records common issues encountered while provisioning AWS infrastructure and deploying WordPress using Terraform and Ansible.

It includes symptoms, likely causes, and corrective actions.

## 1. Terraform Issues

### Error: No configuration files

**Cause:** Terraform commands were executed from a directory without `.tf` files.

**Resolution:**

Navigate to the Terraform directory:

```bash
cd terraform
```

Run:

```bash
terraform init
terraform validate
terraform plan
```

### Error: No default VPC or subnet detected

**Cause:** The expected default VPC or subnet was unavailable.

**Resolution:**

Create and configure the required VPC, subnet, Internet Gateway, and routing resources through Terraform.

### Error: Invalid AMI ID

**Cause:** The AMI ID was incorrect, unavailable, or belonged to another AWS region.

**Resolution:**

Use an appropriate Ubuntu AMI for the selected AWS region. A Terraform AMI data source can retrieve a suitable image dynamically.

### Error: InvalidKeyPair.NotFound

**Cause:** The EC2 key pair specified in Terraform did not exist in the selected AWS region.

**Resolution:**

Create the key pair in the correct AWS region and verify that the `key_name` variable matches its name.

### Error: InvalidClientTokenId

**Cause:** AWS credentials were missing, invalid, or expired.

**Resolution:**

Verify AWS CLI configuration:

```bash
aws sts get-caller-identity
```

Refresh or correct the credentials if necessary.

### Error: Invalid CIDR block

**Cause:** A placeholder such as `YOUR_PUBLIC_IP/32` was used instead of a valid CIDR.

**Resolution:**

Replace the placeholder with your actual public IP address in CIDR notation.

For example:

```text
203.0.113.10/32
```

Use a restricted trusted IP range rather than opening SSH to the entire internet.

### Error: Terraform state lock or permission denied

**Cause:** Terraform could not access or lock its local state file.

**Resolution:**

Check file permissions and ensure another Terraform process is not running.

Do not manually delete a state lock without first confirming that no active operation depends on it.

## 2. Ansible Issues

### Error: No inventory was parsed

**Cause:** Ansible was executed from the wrong directory or could not locate the inventory file.

**Resolution:**

Navigate to the Ansible directory:

```bash
cd ansible
```

Check the inventory:

```bash
ansible-inventory --list
```

Alternatively, specify the inventory path explicitly:

```bash
ansible -i inventory webservers -m ping
```

### Error: Host unreachable

**Cause:** Possible SSH connectivity problems, incorrect public DNS, security group restrictions, or an incorrect SSH private key.

**Resolution:**

Check the EC2 instance status, public DNS, security group SSH rule, and private key path.

Test SSH manually:

```bash
ssh -i ~/.ssh/aws/wordpress-key.pem ubuntu@YOUR_EC2_PUBLIC_IP
```

### Error: Permission denied (publickey)

**Cause:** The SSH private key did not match the EC2 key pair, or the SSH user was incorrect.

**Resolution:**

Verify the key pair, private key permissions, and Ubuntu SSH username.

Set the private key permissions:

```bash
chmod 400 ~/.ssh/aws/wordpress-key.pem
```

### Error: Ansible command not found

**Cause:** Ansible was not installed or was unavailable in the current shell environment.

**Resolution:**

Install Ansible and verify:

```bash
ansible --version
```

### Error: Ansible playbook syntax failure

**Cause:** Invalid YAML indentation, missing variables, or incorrect task syntax.

**Resolution:**

Run:

```bash
ansible-playbook --syntax-check playbook.yml
```

Correct the reported issue before deployment.

### Error: Ansible Vault password failure

**Cause:** The Vault password file was missing or did not contain the password used to encrypt the variables.

**Resolution:**

Verify the password file location and permissions. Confirm that the correct Vault password is being used.

```bash
ansible-vault view group_vars/all.yml \
  --vault-password-file ~/.ansible/vault_pass
```

## 3. Apache, PHP, and MySQL Issues

### Error: Apache is not running

**Cause:** Apache installation or service startup failed.

**Resolution:**

Check the service:

```bash
sudo systemctl status apache2
```

Restart Apache if appropriate:

```bash
sudo systemctl restart apache2
```

### Error: MySQL service is inactive

**Cause:** MySQL installation, configuration, or service startup failed.

**Resolution:**

Check:

```bash
sudo systemctl status mysql
```

Review service logs:

```bash
sudo journalctl -u mysql --no-pager -n 50
```

### Error: WordPress database connection failed

**Cause:** Possible database name, username, password, host, or MySQL service configuration mismatch.

**Resolution:**

Verify the database configuration in `wp-config.php` and confirm that the MySQL service is active.

Check the database:

```bash
sudo mysql -e "SHOW DATABASES;"
```

Confirm that the WordPress database and user exist.

## 4. WordPress Issues

### Error: HTTP 403 Forbidden

**Cause:** Possible file permissions, ownership, or Apache directory access configuration issue.

**Resolution:**

Check ownership and permissions of the WordPress document root.

Review Apache configuration and error logs:

```bash
sudo tail -n 50 /var/log/apache2/error.log
```

### Error: HTTP 500 Internal Server Error

**Cause:** Possible PHP error, Apache configuration issue, or WordPress plugin/theme problem.

**Resolution:**

Review Apache and PHP logs:

```bash
sudo tail -n 50 /var/log/apache2/error.log
```

Validate Apache configuration:

```bash
sudo apache2ctl configtest
```

### WordPress website does not load

**Cause:** Possible EC2 connectivity, security group, Apache, or application configuration issue.

**Resolution:**

Check Apache:

```bash
sudo systemctl is-active apache2
```

Check the HTTP response:

```bash
curl -I http://YOUR_EC2_PUBLIC_IP
```

Confirm that the EC2 security group permits HTTP traffic.

## 5. Git and GitHub Issues

### Error: Password authentication is not supported

**Cause:** GitHub no longer accepts account passwords for HTTPS Git operations.

**Resolution:**

Use a GitHub Personal Access Token or configure SSH authentication.

### Error: Repository not found

**Cause:** Incorrect remote repository URL or insufficient repository access.

**Resolution:**

Check the configured remote:

```bash
git remote -v
```

Correct it if necessary:

```bash
git remote set-url origin YOUR_GITHUB_REPOSITORY_URL
```

### Sensitive files appear in Git status

**Cause:** Local configuration or secret files are not properly excluded by `.gitignore`.

**Resolution:**

Check ignore rules and ensure Terraform state, local variable files, private keys, and Vault password files are excluded.

## 6. Deployment Validation Checklist

Use these commands after deployment:

```bash
terraform validate
```

```bash
ansible webservers -m ping
```

```bash
ansible-playbook --syntax-check \
  --vault-password-file ~/.ansible/vault_pass \
  playbook.yml
```

```bash
curl -I http://YOUR_EC2_PUBLIC_IP
```

```bash
ansible webservers -b -m shell \
  -a "systemctl is-active apache2 mysql"
```

## 7. Lessons Learned

- Terraform commands must be executed from the correct configuration directory.
- AWS Access Keys and EC2 SSH key pairs serve different purposes.
- Terraform AMI IDs must be valid for the selected AWS region.
- Security group rules must permit the required application and administrative traffic.
- Ansible inventory and SSH settings must match the actual EC2 instance.
- Ansible Vault protects sensitive variables from being stored as plaintext.
- Git ignore rules are essential for protecting local configuration and infrastructure state.
- Infrastructure deployment and application configuration should be independently validated.
- HTTP success alone does not prove that the WordPress database is functioning correctly; database connectivity must also be tested.

## 8. Support and Maintenance

Before making infrastructure changes, review the Terraform plan and confirm the intended resources.

Keep deployment documentation, configuration examples, and troubleshooting records updated as the project evolves.
