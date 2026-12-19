# Troubleshooting Guide

## Overview

This document records common issues encountered while provisioning AWS infrastructure, deploying WordPress, and migrating the WordPress database from an EC2-hosted MySQL installation to Amazon RDS.

It includes symptoms, likely causes, corrective actions, and lessons learned.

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

### Error: RDS deletion protection prevents deletion

**Cause:** RDS deletion protection is enabled to prevent accidental database removal.

**Resolution:**

Review the database backup and retention requirements before changing deletion protection.

Do not disable deletion protection unless you have explicitly approved the database retirement and secured the required backup.

## 2. AWS Networking and Connectivity Issues

### Error: EC2 cannot connect to RDS

**Cause:** Possible security group restrictions, incorrect database endpoint, incorrect port, or network routing problems.

**Resolution:**

Verify the following:

- RDS is deployed in the intended VPC.
- RDS uses the correct private DB subnet group.
- RDS is not publicly accessible.
- The RDS security group allows inbound TCP port 3306 from the EC2 application security group.
- The EC2 instance can resolve the RDS endpoint.
- The RDS database status is `available`.

Test connectivity from EC2:

```bash
nc -vz YOUR_RDS_ENDPOINT 3306
```

A successful connection indicates that the TCP connection to the database port is reachable.

### Error: Connection timed out

**Cause:** The database port may be blocked by security groups, network ACLs, or routing configuration.

**Resolution:**

Check the EC2 and RDS security groups.

For this architecture, the RDS security group should allow MySQL traffic only from the EC2 application security group.

Do not expose the private database to `0.0.0.0/0`.

### Error: Could not resolve database hostname

**Cause:** The RDS endpoint may be incorrect or DNS resolution may not be working.

**Resolution:**

Verify the RDS endpoint in the AWS RDS console or Terraform outputs.

Test DNS resolution from EC2:

```bash
nslookup YOUR_RDS_ENDPOINT
```

Use the actual RDS endpoint, not an EC2 public IP or an outdated database hostname.

## 3. Ansible Issues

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

Verify the password file location and permissions.

```bash
chmod 600 ~/.ansible/vault_pass
```

Confirm that Ansible can decrypt the variables:

```bash
ansible-vault view group_vars/all.yml \
  --vault-password-file ~/.ansible/vault_pass
```

When running Ansible commands that require encrypted variables, include:

```bash
--vault-password-file ~/.ansible/vault_pass
```

Do not share or commit the Vault password file.

### Important: Original Ansible MySQL role conflicts with RDS architecture

**Cause:** The original MySQL role was designed to install and configure MySQL locally on EC2.

After migration, the database runs on Amazon RDS instead.

**Resolution:**

Review and update the Ansible roles before running the full playbook against the migrated application server.

Do not blindly run the original full playbook against the live RDS-based environment. It may install or configure local MySQL unnecessarily or interfere with the existing application.

For the migrated environment, use the targeted WordPress configuration template deployment when only the database connection settings need to change.

### Error: Local deployment script fails

**Cause:** A prerequisite command, required configuration file, Ansible syntax check, EC2 connectivity test, or playbook execution may have failed.

**Resolution:**

From the project root on your local Mac, run:

```bash
./deploy.sh
```

Review the output to identify the failed stage.

Check that:

- Ansible is installed and available in the local shell.
- Required Ansible configuration and inventory files exist.
- The Ansible Vault password file is available locally.
- The EC2 instance is running and reachable over SSH.
- The configured SSH private key exists and has appropriate permissions.
- The active Ansible playbook passes its syntax check.

The deployment script checks prerequisites, validates Ansible syntax, tests EC2 connectivity, and executes the Ansible playbook.

Do not assume the script provisions or destroys AWS infrastructure. Terraform infrastructure operations are separate from this deployment script.

## 4. Apache, PHP, and MySQL Issues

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

### Error: MySQL service is inactive on EC2

**Cause:** MySQL may not be installed, may have stopped, or may no longer be the active database service after migration.

**Resolution:**

For the original deployment, check:

```bash
sudo systemctl status mysql
```

For the migrated architecture, remember that the application database is hosted on RDS. The EC2 application server does not need to run a local MySQL server for WordPress to use RDS.

Do not restart or reinstall local MySQL simply because the application has moved to RDS.

### Error: WordPress database connection failed

**Cause:** Possible database name, username, password, host, or network connectivity mismatch.

**Resolution:**

Verify the WordPress database settings in `wp-config.php`.

The migrated configuration should use the RDS endpoint:

```php
define('DB_NAME', '{{ wordpress_database }}');
define('DB_USER', '{{ wordpress_db_user }}');
define('DB_PASSWORD', '{{ wordpress_db_password }}');
define('DB_HOST', '{{ wordpress_db_host }}');
```

Check that the RDS endpoint is correct and that the application can reach port 3306.

Also confirm that the database user has the necessary permissions on `wordpress_db`.

## 5. Amazon RDS and Database Migration Issues

### Error: MySQL Access denied for user

**Cause:** Incorrect database username or password, or insufficient database privileges.

**Resolution:**

Verify the credentials stored in Ansible Vault.

Check that the application database user exists in RDS and has the required permissions.

For example, an authorized database administrator can review grants using:

```sql
SHOW GRANTS FOR 'wordpress_user'@'%';
```

Do not place database passwords directly into shell commands or source-controlled files.

### Error: MySQL connection refused

**Cause:** The RDS instance may be unavailable, the endpoint may be incorrect, or the database port may not be reachable.

**Resolution:**

Check the RDS instance status in AWS.

Verify the endpoint and test port connectivity from EC2:

```bash
nc -vz YOUR_RDS_ENDPOINT 3306
```

### Error: Database import fails

**Cause:** Possible connection problems, incorrect database permissions, an incomplete backup, or an incorrect target database.

**Resolution:**

Confirm that:

- The database backup file exists.
- The RDS database is available.
- The target database exists.
- The database user has sufficient privileges.
- The backup file is readable and complete.

Use the original backup file for recovery if necessary.

Do not delete the original database until migration validation and the rollback period are complete.

### Error: Database table counts do not match

**Cause:** The migration may be incomplete, or table row estimates may differ from exact row counts.

**Resolution:**

Use exact SQL queries rather than relying on estimated `information_schema.tables.table_rows` values.

For example:

```sql
SELECT COUNT(*) FROM wp_posts;
SELECT COUNT(*) FROM wp_users;
SELECT COUNT(*) FROM wp_options;
```

For this project, exact SQL row counts were verified for all 12 WordPress database tables.

The validation compared the original EC2-hosted database, the migrated RDS database, and the restored database.

If a future migration produces different row counts, investigate the affected tables before considering the migration complete.

Do not rely on estimated `information_schema.tables.table_rows` values when exact validation is required.

### Error: Cannot connect to private RDS from a local Mac

**Cause:** RDS is private and does not accept direct public internet connections.

**Resolution:**

Create an SSH tunnel through the EC2 application server.

Example:

```bash
ssh -i ~/.ssh/aws/wordpress-key.pem \
  -N \
  -L 3307:YOUR_RDS_ENDPOINT:3306 \
  ubuntu@YOUR_EC2_PUBLIC_IP
```

Keep the SSH tunnel terminal open while using the connection.

In another Mac terminal, connect through the local forwarded port:

```bash
mysql -h 127.0.0.1 -P 3307 -u wordpress_user -p
```

The local port `3307` forwards traffic to RDS port `3306` through EC2.

## 6. WordPress Issues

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

### WordPress homepage loads but database functionality fails

**Cause:** The web server may be working while the database connection or database queries are failing.

**Resolution:**

Test WordPress database connectivity through PHP:

```bash
sudo -u www-data php -r 'require "/var/www/html/wp-load.php"; global $wpdb; echo $wpdb->get_var("SELECT 1") . PHP_EOL;'
```

Expected output:

```text
1
```

A successful result confirms that WordPress can execute a basic database query.

## 7. Git and GitHub Issues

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

Check ignore rules and ensure Terraform state, local variable files, database backups, private keys, and Vault password files are excluded.

### Error: GitHub Actions CI workflow fails

**Cause:** Terraform formatting or validation, Ansible syntax validation, Bash syntax validation, or workflow configuration may contain an error.

**Resolution:**

1. Open the repository on GitHub.
2. Navigate to the Actions tab.
3. Select the failed workflow run.
4. Open the failed job and inspect its logs.
5. Correct the reported configuration or syntax issue.
6. Commit and push the correction to the repository.
7. Confirm that the next workflow run succeeds.

The current GitHub Actions workflow performs CI validation. It does not automatically deploy the WordPress application.

## 8. Deployment Validation Checklist

Use these checks after deployment.

Validate Terraform:

```bash
cd terraform
terraform validate
```

Test Ansible connectivity:

```bash
cd ../ansible

ansible webservers \
  -i inventory \
  -m ping \
  --vault-password-file ~/.ansible/vault_pass
```

Check playbook syntax:

```bash
ansible-playbook --syntax-check \
  --vault-password-file ~/.ansible/vault_pass \
  playbook.yml
```

Check the HTTP response:

```bash
curl -I http://YOUR_EC2_PUBLIC_IP
```

Check Apache:

```bash
ansible webservers \
  -i inventory \
  -b \
  -m shell \
  -a "systemctl is-active apache2"
```

Test WordPress database connectivity using the PHP query described in Section 6.

Verify that the RDS database contains all 12 WordPress tables and compare exact row counts.

## 9. Lessons Learned

- Terraform commands must be executed from the correct configuration directory.
- AWS Access Keys and EC2 SSH key pairs serve different purposes.
- Terraform AMI IDs must be valid for the selected AWS region.
- Security group rules must permit the required application and administrative traffic.
- Ansible inventory and SSH settings must match the actual EC2 instance.
- Ansible Vault protects sensitive variables from being stored as plaintext.
- Git ignore rules are essential for protecting local configuration, database backups, and infrastructure state.
- Infrastructure deployment and application configuration should be independently validated.
- HTTP success alone does not prove that the WordPress database is functioning correctly; database connectivity must also be tested.
- Private RDS databases can be accessed securely from a local workstation through an SSH tunnel.
- Exact SQL row counts are more reliable than estimated table row counts when validating a database migration.
- The application and database tiers should be managed independently.
- The original EC2 database should be retained until migration validation and rollback requirements are satisfied.
- Ansible roles must reflect the actual architecture before being executed against a live environment.
- GitHub Actions CI validation and application deployment are separate processes in this project.
- Deployment scripts should be tested independently from Terraform infrastructure operations.

## 10. Support and Maintenance

Before making infrastructure changes, review the Terraform plan and confirm the intended resources.

Keep deployment documentation, configuration examples, and troubleshooting records updated as the project evolves.

Review database backups, recovery procedures, security group rules, and application connectivity regularly.
