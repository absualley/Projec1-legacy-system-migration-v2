alhajisualley@Alhajis-MacBook-Air Project1-legacy-system-migration-v2 % bash -n deploy.sh
alhajisualley@Alhajis-MacBook-Air Project1-legacy-system-migration-v2 % git status
On branch main
# Legacy WordPress Deployment on AWS with Terraform and Ansible

## Project Overview

This project demonstrates the deployment of a WordPress application on Amazon Web Services (AWS) using Infrastructure as Code (IaC) and configuration management.

Terraform provisions the AWS infrastructure, while Ansible automates the configuration of the Ubuntu server and deployment of WordPress.

The project demonstrates how a repeatable deployment process can support an organization's modernization of a legacy application environment.

**Project status:** Core infrastructure and WordPress deployment completed. Documentation and repository cleanup in progress.

## Business Scenario

An organization wants to modernize its legacy WordPress hosting environment by moving its application infrastructure to AWS.

As the Cloud/DevOps Engineer, the objectives are to:

- Provision cloud infrastructure using Terraform.
- Deploy and configure an Ubuntu EC2 instance.
- Install Apache, PHP, and MySQL.
- Configure the WordPress database.
- Deploy and configure WordPress.
- Automate server configuration using Ansible.
- Validate application availability and database connectivity.
- Document the deployment and troubleshooting process.

**Scope clarification:** The current implementation deploys a fresh WordPress installation. Importing an existing website's historical database, media uploads, themes, and plugins is a planned migration activity, not a completed part of this deployment.

## Architecture

The deployment uses the following components:

| Component | Purpose |
|---|---|
| AWS VPC | Isolated cloud network |
| Public subnet | Hosts the application server |
| Internet Gateway | Provides internet connectivity |
| Security Group | Controls inbound and outbound traffic |
| Ubuntu EC2 | Runs the WordPress application |
| Apache | Web server |
| PHP | WordPress application runtime |
| MySQL | WordPress database |
| Terraform | AWS infrastructure provisioning |
| Ansible | Server configuration and application deployment |
| Ansible Vault | Encrypts sensitive Ansible variables |
| Git/GitHub | Source control and project documentation |

## Technology Stack

- Amazon Web Services (AWS)
- Terraform
- Ansible
- Ubuntu Linux
- Amazon EC2
- Apache HTTP Server
- PHP
- MySQL
- WordPress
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

## Deployment Workflow

1. Terraform initializes the AWS provider.
2. Terraform validates and provisions the AWS infrastructure.
3. Terraform outputs the EC2 public DNS.
4. The deployment script updates the Ansible inventory.
5. Ansible checks connectivity to the EC2 instance.
6. Ansible configures Apache, PHP, and MySQL.
7. Ansible deploys WordPress and configures its database.
8. The application is validated through HTTP and database checks.

## Deployment Validation

The following checks were successfully completed:

- Terraform infrastructure provisioning.
- Ansible connectivity test using the ping module.
- Successful Ansible playbook execution.
- Apache and MySQL services confirmed active.
- WordPress database and tables confirmed present.
- HTTP request returned `200 OK`.
- WordPress installation completed through the browser.
- WordPress administrative dashboard successfully accessed.

## Security Considerations

- AWS access credentials should be managed securely.
- SSH private keys must never be committed to GitHub.
- Terraform state files and local variable files should remain excluded from source control.
- Ansible sensitive variables are encrypted using Ansible Vault.
- The Ansible Vault password file is stored outside the repository.
- Production deployments should restrict SSH access to trusted IP addresses.
- HTTPS should be configured before production use.
- Database credentials should be managed and rotated according to an appropriate security policy.

## Documentation

Additional project documentation:

- [Architecture](docs/ARCHITECTURE.md)
- [Deployment Guide](docs/DEPLOYMENT.md)
- [Changelog](docs/CHANGELOG.md)
- [Roadmap](docs/ROADMAP.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)

## Future Improvements

- Configure HTTPS with a valid TLS certificate.
- Restrict SSH access to trusted IP addresses.
- Implement backups and recovery procedures.
- Migrate existing WordPress database content and media.
- Improve monitoring and centralized logging.
- Add automated deployment validation to a CI/CD pipeline.

## Author

Cloud / DevOps Engineering Project

## License

See the [LICENSE](LICENSE) file.
