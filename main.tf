provider "vsphere" {
  user                 = var.vsphere_user
  password             = var.vsphere_password
  vsphere_server       = var.vsphere_server
  allow_unverified_ssl = true
}

data "vsphere_datacenter" "dc" {
  name = var.vsphere_datacenter
}

data "vsphere_datastore" "datastore" {
  name          = var.vsphere_datastore
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_compute_cluster" "cluster" {
  name          = var.vsphere_cluster
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_network" "network" {
  name          = var.vsphere_network
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_virtual_machine" "template" {
  name          = var.vm_template
  datacenter_id = data.vsphere_datacenter.dc.id
}

resource "random_password" "rke2_token" {
  length  = 32
  special = false
}

resource "tls_private_key" "rke2_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

locals {
  master_ips = [for i in range(var.master_count) : cidrhost(var.network_cidr, tonumber(split(".", var.master_ip_start)[3]) + i)]
  worker_ips = [for i in range(var.worker_count) : cidrhost(var.network_cidr, tonumber(split(".", var.worker_ip_start)[3]) + i)]
  
  master_hostnames = [for i in range(var.master_count) : "${var.cluster_name}-master-${i + 1}"]
  worker_hostnames = [for i in range(var.worker_count) : "${var.cluster_name}-worker-${i + 1}"]
}

resource "vsphere_folder" "vm_folder" {
  count         = var.vm_folder != "" ? 1 : 0
  path          = var.vm_folder
  type          = "vm"
  datacenter_id = data.vsphere_datacenter.dc.id
}

resource "vsphere_virtual_machine" "master" {
  count            = var.master_count
  name             = local.master_hostnames[count.index]
  resource_pool_id = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id
  folder           = var.vm_folder != "" ? vsphere_folder.vm_folder[0].path : ""

  num_cpus               = var.master_cpu
  memory                 = var.master_memory
  guest_id               = data.vsphere_virtual_machine.template.guest_id
  scsi_type              = "pvscsi"
  hardware_version       = 15
  enable_disk_uuid       = true
  cpu_hot_add_enabled    = true
  memory_hot_add_enabled = true

  network_interface {
    network_id   = data.vsphere_network.network.id
    adapter_type = data.vsphere_virtual_machine.template.network_interface_types[0]
  }

  disk {
    label            = "disk0"
    size             = var.master_disk_size
    eagerly_scrub    = data.vsphere_virtual_machine.template.disks.0.eagerly_scrub
    thin_provisioned = data.vsphere_virtual_machine.template.disks.0.thin_provisioned
  }

  disk {
    label            = "disk1"
    size             = var.additional_disk_size
    unit_number      = 1
    eagerly_scrub    = false
    thin_provisioned = true
  }

  cdrom {
    client_device = true
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.template.id

    customize {
      linux_options {
        host_name = local.master_hostnames[count.index]
        domain    = var.domain_name
      }

      network_interface {
        ipv4_address = local.master_ips[count.index]
        ipv4_netmask = tonumber(split("/", var.network_cidr)[1])
      }

      ipv4_gateway    = var.gateway
      dns_server_list = var.dns_servers
    }
  }

  extra_config = {
    "disk.enableUUID" = "TRUE"
  }

  vapp {
    properties = {
      "user-data" = base64encode(templatefile("${path.module}/templates/cloud-init-master.yaml", {
        hostname        = local.master_hostnames[count.index]
        ssh_public_key  = var.ssh_public_key
        rke2_token      = random_password.rke2_token.result
        rke2_version    = var.rke2_version
        master_ip       = local.master_ips[0]
        node_ip         = local.master_ips[count.index]
        is_first_master = count.index == 0
        cluster_name    = var.cluster_name
        cni            = var.cni
        enable_csi     = var.enable_vsphere_csi
        enable_cpi     = var.enable_vsphere_cpi
      }))
    }
  }

  lifecycle {
    ignore_changes = [
      clone[0].template_uuid,
    ]
  }
}

resource "vsphere_virtual_machine" "worker" {
  count            = var.worker_count
  name             = local.worker_hostnames[count.index]
  resource_pool_id = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id
  folder           = var.vm_folder != "" ? vsphere_folder.vm_folder[0].path : ""

  num_cpus               = var.worker_cpu
  memory                 = var.worker_memory
  guest_id               = data.vsphere_virtual_machine.template.guest_id
  scsi_type              = "pvscsi"
  hardware_version       = 15
  enable_disk_uuid       = true
  cpu_hot_add_enabled    = true
  memory_hot_add_enabled = true

  network_interface {
    network_id   = data.vsphere_network.network.id
    adapter_type = data.vsphere_virtual_machine.template.network_interface_types[0]
  }

  disk {
    label            = "disk0"
    size             = var.worker_disk_size
    eagerly_scrub    = data.vsphere_virtual_machine.template.disks.0.eagerly_scrub
    thin_provisioned = data.vsphere_virtual_machine.template.disks.0.thin_provisioned
  }

  disk {
    label            = "disk1"
    size             = var.additional_disk_size
    unit_number      = 1
    eagerly_scrub    = false
    thin_provisioned = true
  }

  cdrom {
    client_device = true
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.template.id

    customize {
      linux_options {
        host_name = local.worker_hostnames[count.index]
        domain    = var.domain_name
      }

      network_interface {
        ipv4_address = local.worker_ips[count.index]
        ipv4_netmask = tonumber(split("/", var.network_cidr)[1])
      }

      ipv4_gateway    = var.gateway
      dns_server_list = var.dns_servers
    }
  }

  extra_config = {
    "disk.enableUUID" = "TRUE"
  }

  vapp {
    properties = {
      "user-data" = base64encode(templatefile("${path.module}/templates/cloud-init-worker.yaml", {
        hostname       = local.worker_hostnames[count.index]
        ssh_public_key = var.ssh_public_key
        rke2_token     = random_password.rke2_token.result
        rke2_version   = var.rke2_version
        master_ip      = local.master_ips[0]
        node_ip        = local.worker_ips[count.index]
        cluster_name   = var.cluster_name
      }))
    }
  }

  depends_on = [vsphere_virtual_machine.master]

  lifecycle {
    ignore_changes = [
      clone[0].template_uuid,
    ]
  }
}

resource "local_file" "kubeconfig" {
  depends_on = [vsphere_virtual_machine.master]
  filename   = "${path.module}/kubeconfig"
  content = templatefile("${path.module}/templates/kubeconfig.yaml", {
    cluster_name   = var.cluster_name
    master_ip      = local.master_ips[0]
    ca_certificate = base64encode(tls_private_key.rke2_key.public_key_pem)
  })
  file_permission = "0600"
}

resource "local_file" "vsphere_csi_config" {
  count    = var.enable_vsphere_csi ? 1 : 0
  filename = "${path.module}/vsphere-csi-config.yaml"
  content = templatefile("${path.module}/templates/vsphere-csi-config.yaml", {
    vsphere_server     = var.vsphere_server
    vsphere_user       = var.vsphere_user
    vsphere_password   = var.vsphere_password
    vsphere_datacenter = var.vsphere_datacenter
    vsphere_datastore  = var.vsphere_datastore
  })
  file_permission = "0600"
}

# Kubernetes provider configuration
provider "kubernetes" {
  config_path = local_file.kubeconfig.filename
}

# Wait for cluster to be ready - Initial delay
resource "time_sleep" "wait_for_cluster_init" {
  depends_on = [vsphere_virtual_machine.master, vsphere_virtual_machine.worker]
  create_duration = "180s"
}

# Check if API server is responding
resource "null_resource" "wait_for_api_server" {
  depends_on = [time_sleep.wait_for_cluster_init]
  
  provisioner "local-exec" {
    command = <<-EOT
      echo "Waiting for Kubernetes API server to be ready..."
      for i in {1..30}; do
        if curl -k --connect-timeout 5 https://${local.master_ips[0]}:6443/healthz 2>/dev/null | grep -q "ok\|Unauthorized"; then
          echo "✅ API server is responding"
          break
        fi
        echo "⏳ Attempt $i/30: API server not ready, waiting 10s..."
        sleep 10
      done
      
      # Final check
      if ! curl -k --connect-timeout 5 https://${local.master_ips[0]}:6443/healthz 2>/dev/null | grep -q "ok\|Unauthorized"; then
        echo "❌ API server failed to become ready after 5 minutes"
        exit 1
      fi
    EOT
  }
}

# Wait for all nodes to be ready
resource "null_resource" "wait_for_nodes_ready" {
  depends_on = [null_resource.wait_for_api_server]
  
  provisioner "local-exec" {
    command = <<-EOT
      echo "Waiting for all nodes to be Ready..."
      export KUBECONFIG="${path.module}/kubeconfig"
      
      for i in {1..20}; do
        READY_NODES=$(kubectl get nodes --no-headers 2>/dev/null | grep -c " Ready " || echo "0")
        TOTAL_NODES=$((${var.master_count} + ${var.worker_count}))
        
        echo "⏳ Attempt $i/20: $READY_NODES/$TOTAL_NODES nodes ready"
        
        if [ "$READY_NODES" -eq "$TOTAL_NODES" ]; then
          echo "✅ All nodes are Ready!"
          kubectl get nodes -o wide
          break
        fi
        sleep 15
      done
      
      # Final verification
      READY_NODES=$(kubectl get nodes --no-headers 2>/dev/null | grep -c " Ready " || echo "0")
      TOTAL_NODES=$((${var.master_count} + ${var.worker_count}))
      
      if [ "$READY_NODES" -ne "$TOTAL_NODES" ]; then
        echo "❌ Only $READY_NODES/$TOTAL_NODES nodes are ready after 5 minutes"
        kubectl get nodes
        exit 1
      fi
    EOT
  }
}

# Wait for core system components to be ready
resource "null_resource" "wait_for_system_pods" {
  depends_on = [null_resource.wait_for_nodes_ready]
  
  provisioner "local-exec" {
    command = <<-EOT
      echo "Waiting for core system components to be ready..."
      export KUBECONFIG="${path.module}/kubeconfig"
      
      # Wait for kube-system pods to be running
      for i in {1..15}; do
        RUNNING_PODS=$(kubectl get pods -n kube-system --no-headers 2>/dev/null | grep -c "Running" || echo "0")
        TOTAL_PODS=$(kubectl get pods -n kube-system --no-headers 2>/dev/null | wc -l || echo "0")
        
        echo "⏳ Attempt $i/15: $RUNNING_PODS/$TOTAL_PODS system pods running"
        
        # Check if we have enough core components running (etcd, api-server, controller-manager, scheduler)
        CORE_RUNNING=$(kubectl get pods -n kube-system --no-headers 2>/dev/null | grep -E "(etcd|kube-apiserver|kube-controller-manager|kube-scheduler)" | grep -c "Running" || echo "0")
        EXPECTED_CORE=$((${var.master_count} * 4))  # 4 core components per master
        
        if [ "$CORE_RUNNING" -ge "$EXPECTED_CORE" ]; then
          echo "✅ Core system components are ready!"
          kubectl get pods -n kube-system | grep -E "(etcd|kube-apiserver|kube-controller-manager|kube-scheduler)"
          break
        fi
        sleep 10
      done
      
      # Final verification
      CORE_RUNNING=$(kubectl get pods -n kube-system --no-headers 2>/dev/null | grep -E "(etcd|kube-apiserver|kube-controller-manager|kube-scheduler)" | grep -c "Running" || echo "0")
      EXPECTED_CORE=$((${var.master_count} * 4))
      
      if [ "$CORE_RUNNING" -lt "$EXPECTED_CORE" ]; then
        echo "❌ Only $CORE_RUNNING/$EXPECTED_CORE core components are running"
        kubectl get pods -n kube-system
        exit 1
      fi
      
      echo "🎉 Cluster is fully ready for resource creation!"
    EOT
  }
}

# Create vSphere CSI namespace
resource "kubernetes_namespace" "vmware_system_csi" {
  count      = var.enable_vsphere_csi ? 1 : 0
  depends_on = [null_resource.wait_for_system_pods]
  
  metadata {
    name = "vmware-system-csi"
  }
}

# vSphere CSI Secret
resource "kubernetes_secret" "vsphere_config_secret" {
  count      = var.enable_vsphere_csi ? 1 : 0
  depends_on = [kubernetes_namespace.vmware_system_csi]
  
  metadata {
    name      = "vsphere-config-secret"
    namespace = "vmware-system-csi"
  }
  
  type = "Opaque"
  
  data = {
    "csi-vsphere.conf" = templatefile("${path.module}/templates/csi-vsphere.conf", {
      vsphere_server     = var.vsphere_server
      vsphere_user       = var.vsphere_user
      vsphere_password   = var.vsphere_password
      vsphere_datacenter = var.vsphere_datacenter
    })
  }
}

# vSphere SSD Storage Class
resource "kubernetes_storage_class" "vsphere_ssd" {
  count      = var.enable_vsphere_csi ? 1 : 0
  depends_on = [kubernetes_secret.vsphere_config_secret]
  
  metadata {
    name = "vsphere-ssd"
    annotations = {
      "storageclass.kubernetes.io/is-default-class" = "true"
    }
  }
  
  storage_provisioner    = "csi.vsphere.vmware.com"
  volume_binding_mode    = "WaitForFirstConsumer"
  allow_volume_expansion = true
  
  parameters = {
    datastoreurl = "ds:///vmfs/volumes/${var.vsphere_datastore}/"
    fstype       = "ext4"
  }
}

# vSphere Thin Storage Class
resource "kubernetes_storage_class" "vsphere_thin" {
  count      = var.enable_vsphere_csi ? 1 : 0
  depends_on = [kubernetes_secret.vsphere_config_secret]
  
  metadata {
    name = "vsphere-thin"
  }
  
  storage_provisioner    = "csi.vsphere.vmware.com"
  volume_binding_mode    = "WaitForFirstConsumer"
  allow_volume_expansion = true
  
  parameters = {
    datastoreurl        = "ds:///vmfs/volumes/${var.vsphere_datastore}/"
    fstype              = "ext4"
    storagepolicyname   = "vSAN Default Storage Policy"
  }
}