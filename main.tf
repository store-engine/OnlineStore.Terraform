# Configure the Azure Provider
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~>2.0"
    }
  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {}
}

# Configure the Kubernetes Provider
provider "kubernetes" {
  host                   = azurerm_kubernetes_cluster.main.kube_config.0.host
  client_certificate     = base64decode(azurerm_kubernetes_cluster.main.kube_config.0.client_certificate)
  client_key             = base64decode(azurerm_kubernetes_cluster.main.kube_config.0.client_key)
  cluster_ca_certificate = base64decode(azurerm_kubernetes_cluster.main.kube_config.0.cluster_ca_certificate)
}

# Data source for existing resource group
data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

# Create AKS cluster
resource "azurerm_kubernetes_cluster" "main" {
  name                = var.cluster_name
  location            = var.location
  resource_group_name = data.azurerm_resource_group.main.name
  dns_prefix          = "${var.cluster_name}-${var.resource_group_name}"
  kubernetes_version  = var.kubernetes_version

  # Default node pool
  default_node_pool {
    name                = "nodepool1"
    node_count          = var.enable_auto_scaling ? null : var.node_count
    vm_size             = var.node_vm_size
    type                = "VirtualMachineScaleSets"
    enable_auto_scaling = var.enable_auto_scaling
    min_count           = var.enable_auto_scaling ? var.min_count : null
    max_count           = var.enable_auto_scaling ? var.max_count : null
    os_disk_size_gb     = var.os_disk_size_gb
    os_disk_type        = var.os_disk_type
    max_pods            = var.max_pods
    node_labels         = var.node_labels

    upgrade_settings {
      max_surge = var.max_surge
    }
  }

  # Identity configuration
  identity {
    type = "SystemAssigned"
  }

  # Network profile - using Azure CNI with overlay
  network_profile {
    network_plugin      = var.network_plugin
    network_plugin_mode = var.network_plugin_mode
    network_policy      = var.network_policy
    dns_service_ip      = var.dns_service_ip
    service_cidr        = var.service_cidr
    pod_cidr            = var.pod_cidr
    outbound_type       = var.outbound_type
    load_balancer_sku   = var.load_balancer_sku

    load_balancer_profile {
      managed_outbound_ip_count = var.managed_outbound_ip_count
    }
  }

  # Auto scaler profile
  auto_scaler_profile {
    balance_similar_node_groups      = var.balance_similar_node_groups
    expander                         = var.expander
    max_graceful_termination_sec     = var.max_graceful_termination_sec
    new_pod_scale_up_delay           = var.new_pod_scale_up_delay
    scale_down_delay_after_add       = var.scale_down_delay_after_add
    scale_down_delay_after_delete    = var.scale_down_delay_after_delete
    scale_down_delay_after_failure   = var.scale_down_delay_after_failure
    scan_interval                    = var.scan_interval
    scale_down_unneeded              = var.scale_down_unneeded
    scale_down_unready               = var.scale_down_unready
    scale_down_utilization_threshold = var.scale_down_utilization_threshold
    empty_bulk_delete_max            = var.empty_bulk_delete_max
    skip_nodes_with_local_storage    = var.skip_nodes_with_local_storage
    skip_nodes_with_system_pods      = var.skip_nodes_with_system_pods
  }

  # Security profile
  oidc_issuer_enabled       = var.oidc_issuer_enabled
  workload_identity_enabled = var.workload_identity_enabled

  # Storage profile
  storage_profile {
    blob_driver_enabled         = var.blob_driver_enabled
    disk_driver_enabled         = var.disk_driver_enabled
    file_driver_enabled         = var.file_driver_enabled
    snapshot_controller_enabled = var.snapshot_controller_enabled
  }

  # Auto upgrade profile
  automatic_channel_upgrade = var.automatic_channel_upgrade
  node_os_channel_upgrade   = var.node_os_channel_upgrade

  # RBAC
  role_based_access_control_enabled = var.rbac_enabled

  tags = var.tags
}

# Legacy ACR rollback. GHCR pulls are authenticated by the Kubernetes ghcr-secret
# imagePullSecret and no longer require this Azure role assignment.
# resource "azurerm_role_assignment" "aks_acr_pull" {
#   count                = var.acr_id != null ? 1 : 0
#   scope                = var.acr_id
#   role_definition_name = "AcrPull"
#   principal_id         = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
# }


