#!/bin/bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT_PASSWORD_FILE="$HOME/.ansible/vault_pass"
ANSIBLE_CONFIG_FILE="$PROJECT_ROOT/ansible/ansible.cfg"
INVENTORY_FILE="$PROJECT_ROOT/ansible/inventory"
PLAYBOOK_FILE="$PROJECT_ROOT/ansible/playbook.yml"

echo "======================================"
echo " Legacy System Migration Deployment"
echo "======================================"

# Check required commands
for cmd in ansible ansible-playbook; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: Required command not found: $cmd"
        exit 1
    fi
done

# Check required files
for file in "$VAULT_PASSWORD_FILE" "$ANSIBLE_CONFIG_FILE" "$INVENTORY_FILE" "$PLAYBOOK_FILE"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Required file not found: $file"
        exit 1
    fi
done

export ANSIBLE_CONFIG="$ANSIBLE_CONFIG_FILE"

echo "[1/4] Checking Ansible syntax..."
ansible-playbook \
    -i "$INVENTORY_FILE" \
    --syntax-check \
    --vault-password-file "$VAULT_PASSWORD_FILE" \
    "$PLAYBOOK_FILE"

echo "[2/4] Testing EC2 connectivity..."
ansible \
    -i "$INVENTORY_FILE" \
    webservers \
    -m ping \
    --vault-password-file "$VAULT_PASSWORD_FILE"

echo "[3/4] Deploying application configuration..."
ansible-playbook \
    -i "$INVENTORY_FILE" \
    --vault-password-file "$VAULT_PASSWORD_FILE" \
    "$PLAYBOOK_FILE"

echo "[4/4] Deployment completed."

echo "======================================"
echo "Deployment completed successfully!"
echo "======================================"
