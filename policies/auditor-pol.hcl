# auditor-pol.hcl
# Auditor policy — read-only access for monitoring and compliance
# Cannot create, update, or delete any secrets

# Explicitly denied — no access to ops secrets
path "secret/data/ops/*" {
  capabilities = ["deny"]
}

# Read-only access to webui secrets
path "secret/data/webui/*" {
  capabilities = ["read", "list"]
}

# Explicitly denied — cannot access admin secrets
path "secret/data/users/admin/" {
  capabilities = ["deny"]
}

# Read-only access to operator user secrets
path "secret/data/users/operator/" {
  capabilities = ["list", "read"]
}

# Read-only access to own user entry
path "secret/data/users/auditor/" {
  capabilities = ["list", "read"]
}

# No access to system paths
path "sys/*" {
  capabilities = []
}
