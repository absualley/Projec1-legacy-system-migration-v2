#!/bin/bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT_PASSWORD_FILE="$HOME/.ansible/vault_pass"

echo "======================================"
echo " Legacy System Migration Deployment"
echo "======================================"

for cmd in terraform ansible ansible-playbook; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: Required command not found: $cmd"
        exit 1
    fi
done

if [[ ! -f "$VAULT_PASSWORD_FILE" ]]; then
    echo "ERROR: Ansible Vault password file not found."
    exit 1
fi

echo "[1/7] Initializing Terraform..."
cd "$PROJECT_ROOT/terraform"
terraform init

echo "[2/7] Validating Terraform..."
terraform validate

echo "[3/7] Planning and applying infrastructure..."
terraform plan
terraform apply

echo "[4/7] Retrieving EC2 public DNS..."
EC2_DNS="$(terraform output -raw ec2_public_dns)"
echo "EC2 DNS: $EC2_DNS"

echo "[5/7] Updating Ansible inventory..."
cd "$PROJECT_ROOT/ansible"

printf '[webservers]\n%s\n\n[webservers:vars]\nansible_user=ubuntu\nansible_ssh_private_key_file=~/.ssh/aws/wordpress-key.pem\nansible_python_interpreter=/usr/bin/python3\n' "$EC2_DNS" > inventory

echo "[6/7] Checking Ansible configuration..."
ansible-playbook --syntax-check \
    -i inventory \
    --vault-password-file "$VAULT_PASSWORD_FILE" \
    playbook.yml

ansible webservers -m ping

echo "[7/7] Deploying application configuration..."
ansible-playbook \
    -i inventory \
    --vault-password-file "$VAULT_PASSWORD_FILE" \
    playbook.yml

echo "======================================"
echo "Deployment completed successfully!"
echo "Website: http://$EC2_DNS"
echo "======================================"
