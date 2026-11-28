# OnlineStore Terraform — Agent Instructions

## Project Overview

Terraform configuration that provisions an **Azure Kubernetes Service (AKS)** cluster for the OnlineStore platform. Infrastructure-only — microservice deployments live in a separate Helm repository.

- **Cloud**: Azure (UK South, `uksouth`)
- **Resource Group**: `online-store-rg`
- **Cluster**: `qa-onlinestore-cluster`
- **Kubernetes**: 1.32.x
- **CI/CD Branch**: `QA` (push triggers GitHub Actions deploy)

## Repository Structure

| File/Folder | Purpose |
|---|---|
| `main.tf` | AKS cluster + provider config |
| `variables.tf` | All variable definitions |
| `outputs.tf` | Cluster outputs (many `sensitive = true`) |
| `terraform.tfvars` | Environment values — edit here for config changes |
| `k8s-manifests/` | Reserved for raw Kubernetes manifests |
| `.github/workflows/terraform-deploy.yml` | CI pipeline (plan + auto-apply on QA push) |

See [ARCHITECTURE.md](ARCHITECTURE.md) for the infrastructure vs Helm separation of concerns.  
See [DEPLOYMENT_SUMMARY.md](DEPLOYMENT_SUMMARY.md) for full resource inventory.

## Common Commands

```bash
# Authenticate first
az login

# Standard workflow
terraform init
terraform validate
terraform fmt            # must pass in CI
terraform plan -out=QA.tfplan
terraform apply QA.tfplan

# Get cluster credentials after apply
az aks get-credentials --resource-group online-store-rg --name qa-onlinestore-cluster
```

## Provider Versions

- `hashicorp/azurerm ~> 3.0`
- `hashicorp/kubernetes ~> 2.0`

Do **not** upgrade major versions without testing; the `kubernetes` provider is wired directly to the AKS cluster's `kube_config`.

## Conventions

- All variables have defaults in `variables.tf`; override in `terraform.tfvars` only
- Tag resources via the `tags` variable — keep consistent across all resources
- Sensitive outputs (certs, keys, kubeconfig) are marked `sensitive = true` — never print them directly
- Network CIDRs are fixed to avoid conflicts with the existing cluster:
  - Service CIDR: `10.0.0.0/16`, DNS: `10.0.0.10`
  - Pod CIDR: `10.244.0.0/16`
- Node pool auto-scaling is currently **disabled** in `terraform.tfvars` (`enable_auto_scaling = false`, counts fixed at 2)

## CI/CD Workflow

- Triggers on push to `QA` branch for `**/*.tf`, `**/*.tfvars`, or the workflow file
- Uses `AZURE_CREDENTIALS` GitHub secret (service principal JSON) for `azure/login@v2`
- Plan artifact is uploaded; apply runs **auto-approve** on push — no manual gate
- `concurrency.cancel-in-progress: false` prevents concurrent applies

## Known Issues & Pitfalls

> ⚠️ **Local Terraform state** — `terraform.tfstate` is committed locally. Concurrent applies will corrupt state. Migrate to an Azure Storage backend before team use.

> ⚠️ **SSH public key in `terraform.tfvars`** — The `ssh_public_key` value is committed in plain text. Move it to a GitHub Actions secret and pass via `-var` flag or environment variable for production.

> ⚠️ **`temp_key` / `temp_key.pub`** — Private key files present in the workspace. Do not commit private keys; ensure these are in `.gitignore`.

> ⚠️ **`tfplan` binary in repo** — Plan files contain state snapshots and should not be committed. Add to `.gitignore`.

## What Terraform Does NOT Manage

Managed by a **separate Helm repository**:
- Microservice deployments (auth, gateway, product, order, manager, ui)
- Ingress controller (Project Contour) and routing rules
- Horizontal Pod Autoscalers for application pods
- Container image versions
