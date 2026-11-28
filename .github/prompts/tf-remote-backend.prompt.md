---
name: tf-remote-backend
description: Generate Terraform Azure Storage remote backend configuration for this project, including the Bicep/CLI commands to create the storage account and the backend block to add to main.tf.
---

Generate the configuration needed to migrate this project from local Terraform state to an **Azure Storage remote backend**.

Context:
- Resource group: `online-store-rg`
- Location: `uksouth`
- Existing cluster: `qa-onlinestore-cluster`

Produce:
1. Azure CLI commands to create a storage account and container for Terraform state (with appropriate naming, SKU, and versioning/soft-delete settings)
2. The `backend "azurerm"` block to add inside the `terraform {}` block in `main.tf`
3. The `ARM_*` environment variables (or GitHub Actions secrets) needed for the backend to authenticate
4. Instructions for running `terraform init -migrate-state` to move existing local state to the new backend

Follow Azure security best practices: enable blob versioning, soft delete, and restrict access via Azure RBAC (Storage Blob Data Contributor) rather than access keys where possible.
