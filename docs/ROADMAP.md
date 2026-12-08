# Project Roadmap

## Overview

This roadmap outlines the development and modernization of the Legacy WordPress Deployment on AWS project.

The project has successfully deployed WordPress using Terraform and Ansible and migrated its database from EC2-hosted MySQL to a private Amazon RDS MySQL database.

Future work focuses on improving security, completing application migration validation, strengthening reliability, introducing monitoring, and implementing CI/CD automation.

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
- [x] Compare exact row counts for six important WordPress tables.
- [ ] Complete exact row-count validation for all 12 tables.
- [ ] Test database backup restoration and recovery procedures.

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
- [ ] Configure Amazon CloudWatch monitoring.
- [ ] Create operational alarms.
- [ ] Centralize application and system logs.
- [ ] Establish complete backup and recovery procedures.
- [ ] Test recovery from a database failure.
- [ ] Test recovery from an application failure.
- [ ] Document disaster recovery procedures.

## Phase 6 — CI/CD and Automation

**Status: Planned**

- [ ] Integrate deployment with GitHub.
- [ ] Introduce automated testing.
- [ ] Add Terraform validation to CI.
- [ ] Automate Ansible syntax checks.
- [ ] Implement controlled deployment approvals.
- [ ] Review and update Ansible roles for the RDS architecture.
- [ ] Implement automated application deployment.
- [ ] Add deployment status reporting.

## Long-Term Goal

Develop a secure, maintainable, and scalable AWS-hosted WordPress environment with automated infrastructure provisioning, application deployment, managed database services, monitoring, backup and recovery, and CI/CD capabilities.

The long-term objective is to demonstrate a practical legacy application modernization process using AWS, Terraform, Ansible, and managed cloud services.
