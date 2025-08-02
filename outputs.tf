output "cluster_name" {
  description = "RKE2 cluster name"
  value       = var.cluster_name
}

output "master_ips" {
  description = "IP addresses of master nodes"
  value       = local.master_ips
}

output "worker_ips" {
  description = "IP addresses of worker nodes"
  value       = local.worker_ips
}

output "master_hostnames" {
  description = "Hostnames of master nodes"
  value       = local.master_hostnames
}

output "worker_hostnames" {
  description = "Hostnames of worker nodes"
  value       = local.worker_hostnames
}

output "rke2_token" {
  description = "RKE2 cluster token"
  value       = random_password.rke2_token.result
  sensitive   = true
}

output "kubeconfig_path" {
  description = "Path to kubeconfig file"
  value       = local_file.kubeconfig.filename
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = "https://${local.master_ips[0]}:6443"
}

output "ssh_connection_commands" {
  description = "SSH commands to connect to nodes"
  value = {
    masters = [for i, ip in local.master_ips : "ssh ubuntu@${ip}"]
    workers = [for i, ip in local.worker_ips : "ssh ubuntu@${ip}"]
  }
}

output "post_deployment_instructions" {
  description = "Instructions for post-deployment setup"
  value = <<-EOT
    🎉 RKE2 Cluster Successfully Deployed!
    
    📊 Cluster Information:
    - Kubernetes Version: v1.32.2+rke2r1 (February 2025)
    - Masters: ${var.master_count} nodes (High Availability)
    - Workers: ${var.worker_count} nodes
    - Container Runtime: containerd 2.0.2
    
    🔧 Quick Start Commands:
    1. Setup kubectl (recommended):
       ./setup-kubectl.sh
    
    2. Or use kubeconfig directly:
       export KUBECONFIG=./kubeconfig
       kubectl get nodes -o wide
    
    3. Test cluster functionality:
       ./test-cluster.sh
    
    4. Test persistent volume:
       kubectl apply -f - <<EOF
       apiVersion: v1
       kind: PersistentVolumeClaim
       metadata:
         name: test-pvc
       spec:
         accessModes: [ReadWriteOnce]
         resources:
           requests:
             storage: 10Gi
         storageClassName: vsphere-ssd
       ---
       apiVersion: v1
       kind: Pod
       metadata:
         name: test-pod
       spec:
         containers:
         - name: test
           image: nginx
           volumeMounts:
           - name: storage
             mountPath: /data
         volumes:
         - name: storage
           persistentVolumeClaim:
             claimName: test-pvc
       EOF
    
    🔐 Access Information:
    - API Endpoint: https://${local.master_ips[0]}:6443
    - SSH Access: ssh ubuntu@<node-ip>
    - Kubeconfig: ./kubeconfig (ready to use)
    
    ✅ Features Auto-Configured:
    - High Availability etcd cluster
    - Canal CNI networking
    - vSphere CSI driver for persistent storage
    - Storage classes: vsphere-ssd (default), vsphere-thin
    - SAN integration ready
    
    🚀 Ready for Production Workloads!
    EOT
}