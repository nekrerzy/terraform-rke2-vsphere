variable "vsphere_server" {
  description = "vSphere server FQDN or IP"
  type        = string
}

variable "vsphere_user" {
  description = "vSphere username"
  type        = string
}

variable "vsphere_password" {
  description = "vSphere password"
  type        = string
  sensitive   = true
}

variable "vsphere_datacenter" {
  description = "vSphere datacenter name"
  type        = string
}

variable "vsphere_cluster" {
  description = "vSphere cluster name"
  type        = string
}

variable "vsphere_datastore" {
  description = "vSphere datastore name for VM storage"
  type        = string
}

variable "vsphere_network" {
  description = "vSphere network/port group name"
  type        = string
}

variable "vm_template" {
  description = "VM template name (Ubuntu 20.04/22.04 with cloud-init)"
  type        = string
}

variable "vm_folder" {
  description = "vSphere folder to place VMs"
  type        = string
  default     = ""
}

variable "cluster_name" {
  description = "RKE2 cluster name"
  type        = string
  default     = "rke2-cluster"
}

variable "master_count" {
  description = "Number of master nodes"
  type        = number
  default     = 3
}

variable "worker_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 3
}

variable "master_cpu" {
  description = "CPU count for master nodes"
  type        = number
  default     = 4
}

variable "master_memory" {
  description = "Memory in MB for master nodes"
  type        = number
  default     = 8192
}

variable "worker_cpu" {
  description = "CPU count for worker nodes"
  type        = number
  default     = 4
}

variable "worker_memory" {
  description = "Memory in MB for worker nodes"
  type        = number
  default     = 8192
}

variable "master_disk_size" {
  description = "Disk size in GB for master nodes"
  type        = number
  default     = 100
}

variable "worker_disk_size" {
  description = "Disk size in GB for worker nodes"
  type        = number
  default     = 100
}

variable "additional_disk_size" {
  description = "Additional disk size in GB for SAN storage (per node)"
  type        = number
  default     = 500
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
}

variable "domain_name" {
  description = "Domain name for cluster nodes"
  type        = string
  default     = "local"
}

variable "network_cidr" {
  description = "Network CIDR for static IP assignment"
  type        = string
  default     = "192.168.1.0/24"
}

variable "gateway" {
  description = "Network gateway"
  type        = string
  default     = "192.168.1.1"
}

variable "dns_servers" {
  description = "DNS servers"
  type        = list(string)
  default     = ["8.8.8.8", "8.8.4.4"]
}

variable "master_ip_start" {
  description = "Starting IP for master nodes (e.g., 192.168.1.10)"
  type        = string
  default     = "192.168.1.10"
}

variable "worker_ip_start" {
  description = "Starting IP for worker nodes (e.g., 192.168.1.20)"
  type        = string
  default     = "192.168.1.20"
}

variable "rke2_version" {
  description = "RKE2 version to install"
  type        = string
  default     = "v1.32.2+rke2r1"
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  type        = string
  default     = "v1.32.2"
}

variable "cni" {
  description = "CNI plugin (canal, flannel, calico)"
  type        = string
  default     = "canal"
}

variable "enable_vsphere_csi" {
  description = "Enable vSphere CSI driver for persistent storage"
  type        = bool
  default     = true
}

variable "enable_vsphere_cpi" {
  description = "Enable vSphere Cloud Provider Interface"
  type        = bool
  default     = true
}