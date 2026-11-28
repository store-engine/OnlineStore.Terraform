---
applyTo: "**/*.tf,**/*.tfvars"
---

## Terraform File Conventions

- Variables: define in `variables.tf` with `description`, `type`, and `default`; override values only in `terraform.tfvars`
- Outputs: mark any credential, certificate, key, or kubeconfig output as `sensitive = true`
- Provider constraints: keep `azurerm ~> 3.0` and `kubernetes ~> 2.0` — do not bump major versions
- Run `terraform fmt` before committing; CI fails on format drift (`terraform fmt -check -diff`)
- Run `terraform validate` to catch syntax errors before planning
- Network CIDRs (`10.0.0.0/16` service, `10.244.0.0/16` pod) are fixed — do not change without coordinating with the existing cluster

## Security Rules

- Never hardcode secrets, passwords, or private keys in `.tf` or `.tfvars` files
- SSH public keys and service principal credentials must come from GitHub Actions secrets, not committed files
- Do not commit `terraform.tfstate`, `terraform.tfstate.backup`, `*.tfplan`, `temp_key`, or `temp_key.pub`
- Use `sensitive = true` on all outputs containing auth material

## AKS-Specific Notes

- The `kubernetes` provider block reads credentials directly from `azurerm_kubernetes_cluster.main.kube_config` — ensure AKS is created before any `kubernetes_*` resources
- Identity type is `SystemAssigned`; use `azurerm_kubernetes_cluster.main.identity[0].principal_id` for RBAC role assignments
- OIDC + Workload Identity are enabled — prefer federated credentials over static service principal secrets for workloads
