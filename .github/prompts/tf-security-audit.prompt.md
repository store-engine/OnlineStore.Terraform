---
name: tf-security-audit
description: Audit Terraform files in this workspace for security issues — hardcoded secrets, missing sensitive markers, insecure resource configurations, and items that should be .gitignored.
---

Review all `*.tf` and `*.tfvars` files in this workspace for the following security concerns:

1. **Hardcoded secrets** — passwords, connection strings, API keys, SSH keys, or service principal credentials committed in plain text
2. **Missing `sensitive = true`** — outputs that expose certificates, keys, kubeconfig, or tokens without the sensitive flag
3. **Insecure AKS settings** — RBAC disabled, OIDC/Workload Identity disabled, or overly permissive network policies
4. **State file exposure** — `terraform.tfstate` or `*.tfplan` files present and not in `.gitignore`
5. **Private key files** — any `temp_key`, `*.pem`, `*.key`, or similar private key files tracked by git

For each issue found, report:
- File and line (if applicable)
- Severity: High / Medium / Low
- Recommended fix

Then provide a summary `.gitignore` snippet covering any files that should be excluded.
