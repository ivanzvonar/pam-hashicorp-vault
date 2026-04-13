# Audit Log Analysis

Vault records all requests and responses in structured JSON audit logs. These logs are the foundation of PAM auditing — they provide a complete, tamper-evident record of who accessed what, when, and whether it was allowed.

---

## Log Structure

Each audit log entry contains two main objects:

| Object | Description |
|---|---|
| `request` | Details of the incoming API call (who, what path, what operation) |
| `response` | Vault's decision and any returned data |

Key fields:

| Field | Description |
|---|---|
| `request.id` | Unique identifier for the request |
| `request.operation` | Action performed: `create`, `read`, `update`, `delete`, `list` |
| `request.path` | Vault path targeted (e.g. `secret/data/ops/db_credentials`) |
| `request.data` | Payload sent (passwords shown as HMAC hashes, never plaintext) |
| `request.remote_address` | IP address of the client |
| `auth.display_name` | Authentication method used (e.g. `userpass-admin`) |
| `auth.policies` | Policies assigned to the token making the request |
| `auth.metadata.username` | Username of the authenticated user |
| `response.auth.token_type` | Token type issued (`service` or `batch`) |
| `token_ttl` | Token validity duration in seconds |
| `time` | Timestamp of the event (UTC) |

---

## Log 1 — Admin Creates a Secret

**Action:** Admin creates a new KV secret at `secret/data/webui/credentials`

**What the log shows:**
- `operation: "create"` — a new secret is being written
- `mount_type: "kv"` — the KV secrets engine handled the request
- `path: "secret/data/webui/credentials"` — exact location of the secret
- `data.password` and `data.username` — values shown as HMAC-SHA256 hashes (never stored in plaintext in logs)
- `remote_address: "127.0.0.1"` — local request from within the environment
- `auth.policies: ["admin-pol", "default"]` — admin policy granted the operation
- `policy_results.allowed: true` — request was permitted
- `granting_policies: [{"name": "admin-pol", "type": "acl"}]` — which policy allowed it

**Key insight:** Even though the admin created a secret, the actual secret values in the log are hashed. This protects sensitive data from being exposed through audit logs.

---

## Log 2 — Operator Login and Update

**Action:** Operator authenticates via USERPASS and updates a secret

**What the log shows:**
- `operation: "update"` — updating existing credentials
- `path: "auth/userpass/login/operator"` — login path for USERPASS method
- `mount_type: "userpass"` — authentication method used
- `data.password` — shown as HMAC hash, never plaintext
- `remote_address: "127.0.0.1"` — internal request
- `auth.policies: ["default", "operator-pol"]` — operator policy assigned
- `token_type: "service"` — a persistent session token was issued
- `token_ttl: 2764800` — token valid for ~32 days (2764800 seconds)
- `metadata.username: "operator"` — confirmed identity

**Key insight:** The log confirms that the operator authenticated successfully and received a token scoped to their policy. Any subsequent actions taken with this token will also appear in the audit log, linked to the same entity.

---

## Security Observations

**Hashed sensitive values**

All secret values in audit logs are HMAC-SHA256 hashed using a salt. This means:
- The logs can confirm that a specific value was written/read
- The actual plaintext value is never exposed in the logs
- Two logs referencing the same value will produce the same hash (verifiable), but the value itself cannot be recovered

**IP address tracking**

Both logs show `remote_address: "127.0.0.1"` — indicating local requests. In a production environment, this would show the actual client IP, enabling network-level attribution.

**Token lifecycle visibility**

The logs expose token issuance time (`token_issue_time`) and TTL, making it straightforward to detect:
- Long-lived tokens that should have been rotated
- Tokens used outside their expected time window
- Concurrent sessions from unexpected locations

**Policy enforcement evidence**

The `policy_results` block in each log explicitly records which policy allowed or denied the request. This is critical for compliance reporting — it proves that access control was enforced and documents the exact rule that applied.

---

## Enabling Audit Logging

Vault does not enable audit logging by default. Enable it as root:

```bash
# Log to file
vault audit enable file file_path=/var/log/vault/audit.log

# Verify
vault audit list
```

Once enabled, **Vault will refuse to process requests if it cannot write to the audit log** — this is by design. It ensures no action goes unrecorded.
