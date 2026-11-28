# OnlineStore AKS Cluster Terraform Configuration

This Terraform configuration creates an Azure Kubernetes Service (AKS) cluster based on the settings from your existing cluster, with the specified customizations for the new cluster.

## Current Cluster Analysis

The configuration was created based on your existing `online-store-cluster` with the following key settings:
- **Location**: UK South
- **Kubernetes Version**: 1.32.5
- **Network Plugin**: Azure CNI with Overlay mode
- **Node Pool**: 2 nodes with Standard_E2ds_v4 VMs
- **Auto Scaling**: Enabled (1-2 nodes)
- **Features**: OIDC, Workload Identity, Storage CSI drivers

## New Cluster Specifications

Your new cluster will be created with these specifications:
- **Resource Group**: `online-store-rg`
- **Cluster Name**: `onlinestore-cluster`
- **Location**: `uksouth`
- **Node Count**: `2`
- **Node VM Size**: `Standard_B2s`
- **Auto Scaling**: Enabled (1-2 nodes)

## Files Created

1. **`main.tf`** - Main Terraform configuration with AKS cluster resource
2. **`variables.tf`** - Variable definitions with defaults from current cluster
3. **`outputs.tf`** - Output values for cluster information
4. **`terraform.tfvars`** - Variable values configured for your specifications

## Key Features Included

- **Network Configuration**: Azure CNI with overlay mode, same network ranges as current cluster
- **Security**: OIDC issuer and Workload Identity enabled
- **Storage**: Disk and File CSI drivers enabled
- **Auto Scaling**: Configured with intelligent scaling policies
- **Identity**: System-assigned managed identity
- **Upgrades**: Automatic node OS image upgrades

## Deployment Steps

### Prerequisites

1. **Azure CLI**: Ensure you're logged in
   ```bash
   az login
   az account set --subscription 4040b8d1-851c-4122-9c07-159fc13d1ad2
   ```

2. **Terraform**: Install Terraform v1.0 or later

### Local Deployment

1. **Initialize Terraform**:
   ```bash
   terraform init
   ```

2. **Validate Configuration**:
   ```bash
   terraform validate
   ```

3. **Format Code**:
   ```bash
   terraform fmt
   ```

4. **Plan Deployment**:
   ```bash
   terraform plan -out=tfplan
   ```

5. **Apply Configuration**:
   ```bash
   terraform apply tfplan
   ```

### CI/CD Deployment (GitHub Actions)

The repository includes automated deployment via GitHub Actions for `DEV` and `QA` branches.

**Setup Steps:**

1. **Create Azure Service Principal**:
   ```bash
   az ad sp create-for-rbac --name "GitHub-OnlineStore-Terraform" \
     --role Contributor \
     --scopes /subscriptions/4040b8d1-851c-4122-9c07-159fc13d1ad2/resourceGroups/online-store-rg \
     --sdk-auth
   ```
   
   Save the output JSON.

2. **Add GitHub Secret**:
   - Go to GitHub repository → Settings → Secrets and variables → Actions
   - Create new secret: `AZURE_CREDENTIALS`
   - Paste the JSON from step 1

3. **Workflow Trigger**:
   - Push changes to `DEV` or `QA` branch
   - Changes to `*.tf` or `*.tfvars` files trigger the workflow
   - Manual trigger via Actions tab → "Terraform AKS Deploy" → Run workflow

**Workflow Actions:**
- ✅ Formats and validates Terraform code
- ✅ Creates execution plan
- ✅ Auto-applies changes on push
- ✅ Uploads plan artifacts
- ✅ Shows cluster summary

## Post-Deployment

### 1. Get Cluster Credentials
```bash
az aks get-credentials --resource-group online-store-rg --name dev-onlinestore-cluster --overwrite-existing
```

### 2. Verify Cluster
```bash
kubectl get nodes
kubectl get namespaces
```

### 3. Verify GHCR Pull Authentication

Terraform no longer manages an ACR `AcrPull` role assignment. The Helm deployment
creates or updates a `ghcr-secret` Kubernetes image pull secret before application
Deployments are upgraded. The legacy Terraform block remains commented in
`main.tf` for deliberate rollback only.

### 4. Verify Protected Resources
```bash
# Check namespace protection
kubectl get namespace onlinestore -o yaml | grep prevent_destroy

# The namespace has lifecycle protection and cannot be deleted via Terraform
```

## Customization

You can modify the `terraform.tfvars` file to adjust:
- Node count and VM sizes
- Network configuration
- Auto scaling parameters
- Security settings
- Tags and metadata

## Important Notes

- **Protected Namespace**: The `onlinestore` namespace has `prevent_destroy = true` and cannot be accidentally deleted
- **Container Registry Integration**: GHCR authentication is managed by the
  Kubernetes `ghcr-secret`; Terraform no longer assigns AKS an Azure `AcrPull` role
- **SSH Key**: The SSH public key from your configuration is included
- **Network Ranges**: Match your existing cluster to avoid conflicts
- **Auto Scaling**: Conservative limits with intelligent scaling policies
- **Security**: OIDC issuer and Workload Identity enabled for secure pod authentication
- **State Management**: Currently using local state. Consider migrating to Azure Storage backend for team collaboration

## Troubleshooting

### Terraform Format Check Fails in CI
Run locally before committing:
```bash
terraform fmt
```

### GHCR Images Cannot Be Pulled
Verify package access, the read-only PAT/SSO authorization, the `ghcr-secret`
Docker registry server (`ghcr.io`), and the Deployment's `imagePullSecrets`.

### GitHub Actions Permission Error
Ensure the service principal has `Contributor` role on the resource group

### Namespace Deletion Protected
This is intentional. To delete, remove `prevent_destroy = true` from `main.tf` first

## Links

- **Azure Portal**: [View AKS Clusters](https://portal.azure.com/#view/HubsExtension/BrowseResource/resourceType/Microsoft.ContainerService%2FmanagedClusters)
- **GitHub Actions**: `.github/workflows/terraform-deploy.yml`
- **Terraform Docs**: [AzureRM Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
 