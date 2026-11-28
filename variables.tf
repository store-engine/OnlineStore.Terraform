# Basic cluster configuration
variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "online-store-rg"
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "dev-onlinestore-cluster"
}

variable "location" {
  description = "Azure region where resources will be created"
  type        = string
  default     = "uksouth"
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.32"
}

# Node pool configuration
variable "node_count" {
  description = "Initial number of nodes in the default node pool"
  type        = number
  default     = 2
}

variable "node_vm_size" {
  description = "VM size for the nodes"
  type        = string
  default     = "Standard_B2s"
}

variable "enable_auto_scaling" {
  description = "Enable auto scaling for the node pool"
  type        = bool
  default     = true
}

variable "min_count" {
  description = "Minimum number of nodes when auto scaling is enabled"
  type        = number
  default     = 1
}

variable "max_count" {
  description = "Maximum number of nodes when auto scaling is enabled"
  type        = number
  default     = 3
}

variable "os_disk_size_gb" {
  description = "OS disk size in GB"
  type        = number
  default     = 128
}

variable "os_disk_type" {
  description = "OS disk type"
  type        = string
  default     = "Managed"
}

variable "max_pods" {
  description = "Maximum number of pods per node"
  type        = number
  default     = 250
}

variable "node_labels" {
  description = "Node labels"
  type        = map(string)
  default     = {}
}

variable "node_taints" {
  description = "Node taints"
  type        = list(string)
  default     = []
}

variable "max_surge" {
  description = "Maximum number of nodes that can be created during an upgrade"
  type        = string
  default     = "10%"
}

# Network configuration
variable "network_plugin" {
  description = "Network plugin to use for networking"
  type        = string
  default     = "azure"
}

variable "network_plugin_mode" {
  description = "Network plugin mode"
  type        = string
  default     = "overlay"
}

variable "network_policy" {
  description = "Network policy to use"
  type        = string
  default     = "azure"
}

variable "dns_service_ip" {
  description = "IP address within the Kubernetes service address range that will be used by cluster service discovery"
  type        = string
  default     = "10.0.0.10"
}

variable "service_cidr" {
  description = "The Network Range used by the Kubernetes service"
  type        = string
  default     = "10.0.0.0/16"
}

variable "pod_cidr" {
  description = "The CIDR to use for pod IP addresses"
  type        = string
  default     = "10.244.0.0/16"
}

variable "outbound_type" {
  description = "The outbound (egress) routing method"
  type        = string
  default     = "loadBalancer"
}

variable "load_balancer_sku" {
  description = "SKU of the load balancer"
  type        = string
  default     = "standard"
}

variable "managed_outbound_ip_count" {
  description = "Count of desired managed outbound IPs"
  type        = number
  default     = 1
}

# Linux profile
variable "admin_username" {
  description = "The admin username for Linux VMs"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for Linux VMs"
  type        = string
  default     = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQD0/prIJS8rZww6p/fq999h8OdWFXi8uh7hF8D1A/af1rI9Ny1bF5rgpZmKVhFSoE+SVYF2DOLadbFhF9SeLS+wIjr6yQvg04Hf6r9LrwqcR4AdpsCiYPnQOTDeIMn1++i5G17xtpJ21fZtR0f/Zmomph/oDsq5FsY9DvdH1hpavdIQ94DR8JQNpx5c9AqiVcBpCKsr1VJPm1IDhh+kqt3aHmOAqGswucnC2ztH0VD3+H06NlMb6IywMYv7p7koDPfhDofFxqUbShJhVzNnF4H0/Zvv+dvt+aFBvDyVI3xkY8zmIkPMPPc4Z+8R2a6muEBUwxOLuW5gfYcxyVToT7H/h dmitr@Dmitriy"
}

# Auto scaler profile
variable "balance_similar_node_groups" {
  description = "Detect similar node groups and balance the number of nodes between them"
  type        = bool
  default     = false
}

variable "expander" {
  description = "Expander to use"
  type        = string
  default     = "random"
}

variable "max_graceful_termination_sec" {
  description = "Maximum number of seconds the cluster autoscaler waits for pod termination when trying to scale down a node"
  type        = string
  default     = "600"
}

variable "max_node_provision_time" {
  description = "Maximum time the autoscaler waits for a node to be provisioned"
  type        = string
  default     = "15m"
}

variable "max_unready_nodes" {
  description = "Maximum Number of allowed unready nodes"
  type        = number
  default     = 3
}

variable "max_unready_percentage" {
  description = "Maximum percentage of unready nodes"
  type        = number
  default     = 45
}

variable "new_pod_scale_up_delay" {
  description = "For scenarios like burst/batch scale where you don't want CA to act before the kubernetes scheduler could schedule all the pods"
  type        = string
  default     = "0s"
}

variable "scale_down_delay_after_add" {
  description = "How long after the scale up of AKS nodes the scale down evaluation resumes"
  type        = string
  default     = "10m"
}

variable "scale_down_delay_after_delete" {
  description = "How long after node deletion that scale down evaluation resumes"
  type        = string
  default     = "10s"
}

variable "scale_down_delay_after_failure" {
  description = "How long after scale down failure that scale down evaluation resumes"
  type        = string
  default     = "3m"
}

variable "scan_interval" {
  description = "How often the AKS Cluster should be re-evaluated for scale up/down"
  type        = string
  default     = "10s"
}

variable "scale_down_unneeded" {
  description = "How long a node should be unneeded before it is eligible for scale down"
  type        = string
  default     = "10m"
}

variable "scale_down_unready" {
  description = "How long an unready node should be unneeded before it is eligible for scale down"
  type        = string
  default     = "20m"
}

variable "scale_down_utilization_threshold" {
  description = "Node utilization level, defined as sum of requested resources divided by capacity, below which a node can be considered for scale down"
  type        = string
  default     = "0.5"
}

variable "empty_bulk_delete_max" {
  description = "Maximum number of empty nodes that can be deleted at the same time"
  type        = string
  default     = "10"
}

variable "skip_nodes_with_local_storage" {
  description = "If true cluster autoscaler will never delete nodes with pods with local storage"
  type        = bool
  default     = false
}

variable "skip_nodes_with_system_pods" {
  description = "If true cluster autoscaler will never delete nodes with pods from kube-system"
  type        = bool
  default     = true
}

# Security profile
variable "oidc_issuer_enabled" {
  description = "Enable or Disable the OIDC issuer URL"
  type        = bool
  default     = true
}

variable "workload_identity_enabled" {
  description = "Specifies whether Azure AD Workload Identity should be enabled for the Cluster"
  type        = bool
  default     = true
}

# Storage profile
variable "blob_driver_enabled" {
  description = "Is the Blob CSI driver enabled?"
  type        = bool
  default     = false
}

variable "disk_driver_enabled" {
  description = "Is the Disk CSI driver enabled?"
  type        = bool
  default     = true
}

variable "file_driver_enabled" {
  description = "Is the File CSI driver enabled?"
  type        = bool
  default     = true
}

variable "snapshot_controller_enabled" {
  description = "Is the Snapshot Controller enabled?"
  type        = bool
  default     = true
}

# Auto upgrade
variable "automatic_channel_upgrade" {
  description = "The upgrade channel for this Kubernetes Cluster"
  type        = string
  default     = null
}

variable "node_os_channel_upgrade" {
  description = "The upgrade channel for this Kubernetes Cluster Nodes' OS Image"
  type        = string
  default     = "NodeImage"
}

# RBAC
variable "rbac_enabled" {
  description = "Enable Role Based Access Control"
  type        = bool
  default     = true
}

# Tags
variable "tags" {
  description = "A mapping of tags to assign to the resource"
  type        = map(string)
  default = {
    Environment = "development"
    Env         = "dev"
    Project     = "onlinestore"
    ManagedBy   = "terraform"
  }
}

# Legacy ACR rollback inputs. GHCR authentication is configured in Kubernetes.
# variable "acr_id" {
#   description = "Azure Container Registry ID for AcrPull role assignment"
#   type        = string
#   default     = null
# }
#
# variable "acr_name" {
#   description = "Name of the Azure Container Registry"
#   type        = string
#   default     = "onlinestorecr"
# }
