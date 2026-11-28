# OnlineStore Terraform Configuration Summary

## Overview
This Terraform configuration creates a complete AKS cluster with all the OnlineStore workloads, services, and ingress configuration extracted from your existing cluster.

## Structure

### Core Infrastructure
- **main.tf**: AKS cluster configuration with Azure CNI overlay networking, auto-scaling, and security features
- **variables.tf**: Comprehensive variable definitions for cluster and application configuration  
- **outputs.tf**: Cluster information outputs including identity, endpoints, and certificates
- **terraform.tfvars**: Specific configuration values for your new cluster

### Kubernetes Resources
- **kubernetes-infrastructure.tf**: 
  - Namespaces (onlinestore, projectcontour)
  - StatefulSets for data services (PostgreSQL, Redis, Kafka, Zookeeper, Kafdrop)
  - Persistent volume claims and services

- **kubernetes-microservices.tf**:
  - Deployments for all 6 microservices (auth, gateway, product, order, manager, ui)
  - Horizontal Pod Autoscalers for each service
  - ClusterIP services for internal communication

- **kubernetes-ingress.tf**:
  - Project Contour ingress controller via Helm
  - Ingress configuration with path-based routing
  - Support for both UI frontend and API backend access

- **kubernetes-namespaces.tf**: Reserved for future namespace additions

## Configuration Details

### New Cluster Specifications
- **Name**: onlinestore-cluster
- **Resource Group**: online-store-rg  
- **Location**: UK South
- **Node Size**: Standard_B2s
- **Node Count**: 2 (auto-scaling 1-3)
- **Kubernetes Version**: 1.32

### Extracted Resources
✅ **Namespaces**: onlinestore, projectcontour
✅ **StatefulSets**: postgresql, redis, kafka, zookeeper, kafdrop
✅ **Deployments**: auth-service, gateway-service, product-service, order-service, manager-service, ui-service
✅ **Services**: All ClusterIP services for internal communication
✅ **HPAs**: Horizontal Pod Autoscalers for all microservices
✅ **Ingress**: Complete ingress configuration with Contour controller

### Key Features
- **Auto-scaling**: Both cluster nodes (1-3) and application pods (1-10)
- **Security**: Azure Workload Identity, OIDC issuer, RBAC enabled
- **Networking**: Azure CNI overlay with network policies
- **Storage**: Persistent volumes for stateful services
- **Load Balancing**: Project Contour ingress with path-based routing

## Deployment

### Prerequisites
1. Azure CLI authenticated with appropriate permissions
2. Terraform >= 1.0 installed
3. kubectl configured (optional, for verification)

### Steps
1. **Initialize**: `terraform init`
2. **Plan**: `terraform plan`
3. **Apply**: `terraform apply`
4. **Configure kubectl**: `az aks get-credentials --resource-group online-store-rg --name onlinestore-cluster`

### Customization
Update `terraform.tfvars` or variables in `variables.tf` to customize:
- Container images (currently set to `onlinestore/*:latest`)
- Resource limits and requests
- Ingress hostnames (default: `onlinestore-ui.local`, `onlinestore-api.local`)
- Auto-scaling parameters

## Next Steps
1. Build and push your container images to a registry
2. Update image variables in `terraform.tfvars`
3. Configure DNS for ingress hostnames
4. Review and adjust resource limits based on your requirements
5. Set up monitoring and logging as needed

## Files Generated
- All Terraform configuration files are ready for deployment
- Configuration is validated and syntax-correct
- Extracted complete workload configuration from existing cluster
- Maintained all original service configurations and scaling policies
