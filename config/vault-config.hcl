# vault-config.hcl
# HashiCorp Vault server configuration
# Environment: Kali Linux (local development)

# Disable mlock — allows Vault to run in environments where
# the mlock syscall is not available (e.g. some Linux environments)
#mlock = true
disable_mlock = true

# Storage backend — raft is Vault's built-in integrated storage
storage "raft" {
  path    = "./vault/data"
  node_id = "node1"
}

# Enable the Web UI
ui = true

# TCP listener — Vault accessible on all interfaces at port 8200
# TLS is disabled for local development (enable in production)
listener "tcp" {
  address     = "0.0.0.0:8200"
  tls_disable = true
}

# API address (used by Vault clients)
api_addr = "http://localhost:8200"

# Cluster address (used for Vault HA cluster communication)
cluster_addr = "http://127.0.0.1:8201"
