#!/bin/zsh

PROJECT_DIR="$(cd "$PWD/.." && pwd)"
PYTHON="/opt/homebrew/Cellar/ansible/14.4.0/libexec/bin/python"

if [[ ! -f "$PROJECT_DIR/ansible/group_vars/all.yml" ]]; then
  echo "ERROR: Ansible Vault file not found."
  return 1
fi

VAULT_DATA=$(ansible-vault view \
  "$PROJECT_DIR/ansible/group_vars/all.yml" \
  --vault-password-file "$HOME/.ansible/vault_pass") || {
    echo "ERROR: Could not read Ansible Vault."
    return 1
  }

export VAULT_DATA

CREDENTIAL_EXPORTS=$("$PYTHON" -c '
import yaml, os, shlex

data = yaml.safe_load(os.environ["VAULT_DATA"])

keys = (
    "rds_master_username",
    "rds_master_password",
    "wordpress_database",
    "wordpress_db_user",
    "wordpress_db_password"
)

for key in keys:
    if not data.get(key):
        raise ValueError("Required database credential missing")
    env_name = "TF_VAR_" + key if key.startswith("rds_master_") else key.upper()
    print("export " + env_name + "=" + shlex.quote(str(data[key])))
') || {
  unset VAULT_DATA
  echo "ERROR: Could not load credentials."
  return 1
}

eval "$CREDENTIAL_EXPORTS"
unset VAULT_DATA CREDENTIAL_EXPORTS

echo "RDS and WordPress database credentials loaded successfully."
 
