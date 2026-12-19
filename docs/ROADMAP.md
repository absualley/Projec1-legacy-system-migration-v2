# Project Roadmap

## Overview

This roadmap outlines the development and modernization of the Legacy WordPress Deployment on AWS project.

The project has successfully deployed WordPress using Terraform and Ansible and migrated its database from EC2-hosted MySQL to a private Amazon RDS MySQL database.

The project also includes GitHub Actions continuous integration, CloudWatch monitoring and alarms, and a completed database snapshot restoration test.

Future work focuses on security hardening, completing application migration validation, strengthening operational reliability, improving centralized logging, and expanding deployment automation.

## Phase 1 — Core Deployment

**Status: Completed**

- [x] Provision AWS networking infrastructure using Terraform.
- [x] Create an Ubuntu EC2 instance.
- [x] Configure security groups.
- [x] Install Apache and PHP.
- [x] Install and configure the initial local MySQL database.
- [x] Create the WordPress database and user.
- [x] Deploy WordPress using Ansible.
- [x] Validate application availability.
- [x] Encrypt Ansible variables using Ansible Vault.
- [x] Document deployment procedures.

## Phase 2 — Security Improvements

**Status: In Progress**

- [x] Configure private RDS database access.
- [x] Enable RDS storage encryption.
- [x] Restrict RDS MySQL access to the EC2 application security group.
- [x] Store sensitive database configuration in Ansible Vault.
- [ ] Restrict SSH access to trusted IP addresses.
- [ ] Configure HTTPS using a valid TLS certificate.
- [ ] Review IAM permissions and apply least privilege.
- [ ] Review database access permissions.
- [ ] Establish a credential rotation procedure.
- [ ] Review file ownership and permissions.
- [ ] Secure application configuration files.

## Phase 3 — Database Modernization

**Status: Completed**

- [x] Provision Amazon RDS for MySQL.
- [x] Configure private database connectivity.
- [x] Configure an RDS subnet group across two Availability Zones.
- [x] Configure Multi-AZ database deployment.
- [x] Configure RDS automated backups.
- [x] Create a backup of the original EC2-hosted WordPress database.
- [x] Migrate existing WordPress database content to RDS.
- [x] Update WordPress database configuration to use the RDS endpoint.
- [x] Validate database connectivity and application functionality.
- [x] Confirm all 12 WordPress database tables exist in RDS.
- [x] Compare exact row counts for all 12 WordPress database tables.
- [x] Test database snapshot restoration and verify restored data.

## Phase 4 — Application Migration

**Status: In Progress**

- [x] Back up the original WordPress database.
- [x] Migrate the WordPress database to Amazon RDS.
- [x] Update WordPress configuration to connect to RDS.
- [x] Verify the WordPress homepage loads successfully.
- [ ] Inventory the existing WordPress application.
- [ ] Identify and verify installed themes and plugins.
- [ ] Verify media uploads and application files.
- [ ] Validate migrated pages, users, media, and functionality.
- [ ] Plan DNS cutover and rollback procedures.
- [ ] Retire the original EC2-hosted MySQL database after the rollback period.

## Phase 5 — Monitoring and Reliability

**Status: In Progress**

- [x] Enable RDS automated backups with a seven-day retention period.
- [x] Enable RDS deletion protection.
- [x] Configure RDS Multi-AZ deployment.
- [x] Configure Amazon CloudWatch monitoring for EC2 and RDS.
- [x] Create operational alarms for EC2 and RDS metrics.
- [x] Configure Amazon SNS email notifications for alarms.
- [x] Perform a database snapshot restoration test.
- [x] Verify restored database contents against the original database.
- [ ] Centralize application and system logs.
- [ ] Establish complete backup and recovery procedures.
- [ ] Test recovery from an application failure.
- [ ] Document disaster recovery procedures.
- [ ] Define and measure production recovery objectives (RTO and RPO).

## Phase 6 — CI/CD and Automation

**Status: In Progress**

- [x] Integrate the GitHub repository with GitHub Actions.
- [x] Add Terraform formatting checks to CI.
- [x] Add Terraform initialization and validation checks to CI.
- [x] Automate Ansible playbook syntax validation.
- [x] Add Bash deployment script syntax validation.
- [x] Validate the CI workflow through a successful GitHub Actions run.
- [x] Maintain a local deployment script that runs Ansible deployment checks and application deployment.
- [ ] Introduce automated application testing.
- [ ] Implement controlled deployment approvals.
- [ ] Implement automated application deployment through a CI/CD pipeline.
- [ ] Add deployment status reporting.
- [ ] Review and update Ansible roles for the RDS architecture.

**Current Automation Model**

- GitHub Actions performs continuous integration and repository validation.
- Application deployment is initiated manually from the local machine using `./deploy.sh`.
- GitHub Actions does not currently trigger application deployment automatically.

## Long-Term Goal

Develop a secure, maintainable, and scalable AWS-hosted WordPress environment with automated infrastructure provisioning, application deployment, managed database services, monitoring, backup and recovery, and CI/CD capabilities.

The long-term objective is to demonstrate a practical legacy application modernization process using AWS, Terraform, Ansible, and managed cloud services.
