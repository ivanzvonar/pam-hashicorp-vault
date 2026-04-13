# admin-pol.hcl
# Admin policy — full access to all system and secret paths

# Full control over system configuration and management
path "sys/*" {
  capabilities = ["create", "read", "update", "delete", "list", "sudo"]
}

# Full control over all secrets
path "secret/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}
