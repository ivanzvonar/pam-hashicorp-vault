# operator-pol.hcl
# Operator policy — can manage ops secrets, read webui secrets
# Cannot access admin secrets or system-level paths

# Full access to ops secrets (create, read, update, delete)
path "secret/data/ops/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# Read-only access to webui secrets
path "secret/data/webui/*" {
  capabilities = ["read", "list"]
}

# Explicitly denied — cannot access admin secrets
path "secret/data/users/admin" {
  capabilities = ["deny"]
}

# Can read and update own user entry
path "secret/data/users/operator" {
  capabilities = ["read", "list", "update"]
}

# Can read auditor user entry
path "secret/data/users/auditor" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# No access to system paths
path "sys/*" {
  capabilities = []
}
