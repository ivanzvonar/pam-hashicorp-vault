# Privileged Access Management System with HashiCorp Vault

A PAM system designed and implemented using HashiCorp Vault on Kali Linux. The project demonstrates secrets management, access control policies, user authentication, and audit logging — core components of any modern privileged access management solution.

---

## Overview

PAM systems control access to privileged accounts and sensitive resources within an organization's IT environment. This implementation uses HashiCorp Vault as the core tool, showcasing:

- Vault installation, configuration, and the Seal/Unseal mechanism
- User creation with USERPASS authentication
- Role-based access policies (admin, operator, auditor)
- Secrets creation and access testing per user role
- Audit log analysis

---

## Project Structure

```
pam-hashicorp-vault/
│
├── config/
│   └── vault-config.hcl       # Vault server configuration
│
├── policies/
│   ├── admin-pol.hcl           # Admin access policy
│   ├── operator-pol.hcl        # Operator access policy
│   └── auditor-pol.hcl         # Auditor access policy
│
├── docs/
│   └── audit-log-analysis.md  # Explanation of Vault audit logs
│
└── README.md
```

---

## Technology Stack

| Tool | Purpose |
|---|---|
| HashiCorp Vault v1.13.0 | Secrets management, access control, audit logging |
| Kali Linux | Host environment |
| Vault Web UI | Visual management interface |
| Vault CLI | Command-line operations |

---

## Key Concepts

| Term | Description |
|---|---|
| **PAM** | Privileged Access Management — controls who can access sensitive systems and data |
| **Least Privilege** | Users receive only the permissions required for their specific tasks |
| **Seal/Unseal** | Vault starts in a locked (sealed) state; requires Shamir key shares to unlock |
| **Shamir's Secret Sharing** | Master key is split into N shares; a threshold of shares (e.g. 3 of 5) is required to reconstruct it |
| **Secrets Engine** | Vault module that stores or generates secrets (e.g. KV, database, PKI) |
| **Policy** | HCL file defining which paths a user can access and what operations they can perform |
| **USERPASS** | Vault authentication method using username + password |
| **Token** | Session credential issued after successful authentication; carries policy assignments |

---

## Implementation Steps

### 1. Configuration

Create `vault-config.hcl` and start the server:

```bash
vault server -config=./config/vault-config.hcl
```

Key configuration parameters:
- Storage: `raft` (built-in, stores data at `./vault/data`)
- Listener: TCP on `0.0.0.0:8200` (TLS disabled for local dev)
- UI: enabled at `http://localhost:8200`

### 2. Initialize and Unseal

```bash
# Initialize — generates 5 Shamir key shares and a root token
vault operator init

# Unseal — repeat 3 times with different key shares
vault operator unseal <key_share_1>
vault operator unseal <key_share_2>
vault operator unseal <key_share_3>

# Verify
vault status
```

After unsealing, `Sealed` changes from `true` to `false`.

### 3. Login as Root

```bash
export VAULT_ADDR='http://127.0.0.1:8200'
vault login
# Enter root token when prompted
```

### 4. Enable USERPASS Authentication

```bash
vault auth enable userpass
vault auth list
```

### 5. Upload Policies

```bash
vault policy write admin-pol    ./policies/admin-pol.hcl
vault policy write operator-pol ./policies/operator-pol.hcl
vault policy write auditor-pol  ./policies/auditor-pol.hcl
vault policy list
```

### 6. Create Users

```bash
vault write auth/userpass/users/admin    password="admin123"    policies="admin-pol"
vault write auth/userpass/users/operator password="operator123" policies="operator-pol"
vault write auth/userpass/users/auditor  password="auditor123"  policies="auditor-pol"
```

### 7. Enable KV Secrets Engine and Create a Secret

```bash
# Login as admin
vault login -method=userpass username=admin password=admin123

# Enable KV secrets engine
vault secrets enable -path=secret kv

# Create a secret
vault kv put secret/data/ops/db_credentials username="admin_ops_user" password="admin123"

# Read the secret
vault kv get secret/data/ops/db_credentials
```

### 8. Test Access Control

```bash
# Login as operator
vault login -method=userpass username=operator password=operator123

# Allowed — operator can read ops secrets
vault kv get secret/data/ops/db_credentials

# Denied — operator cannot list policies
vault policy list
# Error: permission denied

# Allowed — operator can update ops secrets
vault kv put secret/data/ops/db_credentials username="ops_user" password="new_password"
```

```bash
# Login as auditor
vault login -method=userpass username=auditor password=auditor123

# Allowed — auditor can read
vault kv get secret/data/ops/db_credentials

# Denied — auditor cannot write
vault kv put secret/data/ops/db_credentials username="auditor_user" password="auditor_password"
# Error: permission denied
```

---

## User Roles Summary

| User | Policy | Can Read | Can Write | Can Delete | Can List Policies |
|---|---|---|---|---|---|
| root | root | All | All | All | Yes |
| admin | admin-pol | All secrets | All secrets | All secrets | Yes |
| operator | operator-pol | ops secrets | ops secrets | ops secrets | No |
| auditor | auditor-pol | webui + user secrets | No | No | No |

---

## Vault Status Reference

```
Key             Value
---             -----
Seal Type       shamir
Initialized     true
Sealed          false       ← Vault is ready
Total Shares    5
Threshold       3
Version         1.13.0
Storage Type    raft
HA Enabled      true
```

---

## References

- [HashiCorp Vault — What is Vault?](https://developer.hashicorp.com/vault/docs/what-is-vault)
- [HashiCorp Vault — Secrets Engines](https://developer.hashicorp.com/vault/docs/secrets)
- [HashiCorp Vault — Seal/Unseal](https://developer.hashicorp.com/vault/docs/concepts/seal)
- [Microsoft — What is PAM?](https://www.microsoft.com/en-us/security/business/security-101/what-is-privileged-access-management-pam)
- [Delinea — What is PAM?](https://delinea.com/what-is/privileged-access-management-pam)
- [senhasegura — PAM Complete Guide](https://senhasegura.com/post/privileged-access-management-pam-a-complete-guide)
