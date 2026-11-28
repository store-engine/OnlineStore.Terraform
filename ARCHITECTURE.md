# OnlineStore Infrastructure Architecture

## Separation of Concerns

This Terraform configuration is focused on **infrastructure provisioning** only. Application deployments are managed separately using Helm charts.

### What Terraform Manages:
- ✅ **AKS Cluster**: Node pools, networking, scaling, security
- ✅ **Infrastructure Services**: PostgreSQL, Redis, Kafka, Zookeeper (StatefulSets)
- ✅ **Namespaces**: Basic namespace structure
- ✅ **Storage**: Persistent volume configurations

### What Helm Manages (in separate repository):
- 🎯 **Microservice Deployments**: auth, gateway, product, order, manager, ui services
- 🎯 **Container Images & Versions**: Image tags and version management
- 🎯 **Container Registry Access**: GHCR package access and Kubernetes pull secrets
- 🎯 **Ingress Controller**: Contour installation and configuration
- 🎯 **Ingress Rules**: Application routing and load balancing
- 🎯 **Horizontal Pod Autoscaling**: Application-specific scaling policies
- 🎯 **Service Configurations**: Kubernetes services for microservices

### Benefits of This Approach:
1. **Clear Separation**: Infrastructure vs Application concerns
2. **Independent Lifecycle**: Infrastructure changes don't affect application deployments
3. **Version Control**: Application versions managed in dedicated Helm repository
4. **Deployment Flexibility**: Different teams can manage infrastructure vs applications
5. **Environment Consistency**: Same infrastructure, different application configurations per environment

### Deployment Workflow:
1. **Step 1**: Apply Terraform to provision AKS cluster and infrastructure services
2. **Step 2**: Use Helm (from separate repository) to deploy microservices and ingress
3. **Step 3**: Infrastructure services (PostgreSQL, Redis, Kafka) are ready for applications to connect
