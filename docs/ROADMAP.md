# Project Roadmap

## Overview

This roadmap outlines the planned improvements for the Legacy WordPress Deployment on AWS project.

The initial implementation successfully provisions AWS infrastructure using Terraform and deploys a fresh WordPress installation using Ansible.

Future work focuses on security, reliability, scalability, automation, and completing the migration of existing WordPress content.

## Phase 1 — Core Deployment

**Status: Completed**

- [x] Provision AWS networking infrastructure using Terraform.
- [x] Create an Ubuntu EC2 instance.
- [x] Configure security groups.
- [x] Install Apache and PHP.
- [x] Install and configure MySQL.
- [x] Create the WordPress database and user.
- [x] Deploy WordPress using Ansible.
- [x] Validate application availability.
- [x] Encrypt Ansible variables using Ansible Vault.
- [x] Document deployment procedures.

## Phase 2 — Security Improvements

**Status: Planned**

- [ ] Restrict SSH access to trusted IP addresses.
- [ ] Configure HTTPS using a valid TLS certificate.
- [ ] Review IAM permissions and apply least privilege.
- [ ] Review database access permissions.
- [ ] Establish a credential rotation procedure.
- [ ] Review file ownership and permissions.
- [ ] Secure application configuration files.

## Phase 3 — Database Modernization

**Status: Planned**

- [ ] Provision Amazon RDS for MySQL.
- [ ] Configure private database connectivity.
- [ ] Migrate existing WordPress database content.
- [ ] Update WordPress database configuration.
- [ ] Validate database connectivity and application functionality.
- [ ] Implement automated database backups.

## Phase 4 — Application Migration

**Status: Planned**

- [ ] Inventory the existing WordPress application.
- [ ] Identify installed themes and plugins.
- [ ] Back up existing website files and database.
- [ ] Migrate media uploads and application files.
- [ ] Import historical WordPress database content.
- [ ] Validate migrated pages, users, media, and functionality.
- [ ] Plan DNS cutover and rollback procedures.

## Phase 5 — Monitoring and Reliability

**Status: Planned**

- [ ] Configure Amazon CloudWatch monitoring.
- [ ] Create operational alarms.
- [ ] Centralize application and system logs.
- [ ] Establish backup and recovery procedures.
- [ ] Test recovery from an application failure.

## Phase 6 — CI/CD and Automation

**Status: Planned**

- [ ] Integrate deployment with GitHub.
- [ ] Introduce automated testing.
- [ ] Add Terraform validation to CI.
- [ ] Automate Ansible syntax checks.
- [ ] Implement controlled deployment approvals.
- [ ] Add deployment status reporting.

## Long-Term Goal

Develop a secure, maintainable, scalable AWS-hosted WordPress environment with automated infrastructure provisioning, application deployment, database management, monitoring, and recovery capabilities.
