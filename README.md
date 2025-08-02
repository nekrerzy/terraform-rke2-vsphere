# 🚀 RKE2 Kubernetes Cluster on vSphere 7

[![Terraform](https://img.shields.io/badge/Terraform-1.0+-623CE4?logo=terraform)](https://terraform.io)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-v1.32.2-326CE5?logo=kubernetes)](https://kubernetes.io)
[![RKE2](https://img.shields.io/badge/RKE2-v1.32.2+rke2r1-0075A8?logo=rancher)](https://docs.rke2.io)
[![VMware](https://img.shields.io/badge/vSphere-7.0+-607078?logo=vmware)](https://vmware.com)

Production-ready Terraform configuration for deploying RKE2 Kubernetes clusters on VMware vSphere 7 with comprehensive SAN storage integration.

## ✨ Features

- 🏗️ **Fully Automated Deployment** - One-command cluster creation
- 🔄 **High Availability** - 3 master nodes with etcd clustering  
- 🛡️ **Production Ready** - Built-in health checks and validation
- 💾 **SAN Storage Integration** - vSphere CSI driver with persistent volumes
- 🌐 **Enterprise Networking** - Canal CNI with proper CIDR configuration
- 🔍 **Cluster Verification** - Automated readiness checks before resource creation
- 📊 **Monitoring Ready** - Structured for observability integrations

## 🎯 Quick Start

### Prerequisites

- **vSphere 7.0+** with vCenter access
- **Ubuntu 20.04/22.04** VM template with cloud-init
- **Terraform 1.0+** installed locally
- **kubectl** for cluster management

### 1-2-3 Deploy!

```bash
# 1. Configure
git clone <your-repo>
cd terraform-vsphere-rke2
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your vSphere details

# 2. Deploy  
terraform init
terraform apply

# 3. Use
./setup-kubectl.sh
./test-cluster.sh
```

## 📋 What Gets Deployed

### Infrastructure
- **6 VMs**: 3 masters + 3 workers (customizable)
- **Hardware**: VMware hardware v15+, pvscsi controllers
- **OS**: Ubuntu 24.04.2 LTS with cloud-init
- **Networking**: Static IPs with DNS configuration

### Kubernetes Stack
- **RKE2 v1.32.2+rke2r1** (February 2025 latest)
- **containerd 2.0.2** container runtime
- **Canal CNI** for pod networking
- **etcd** in HA mode across masters

### Storage & Integration  
- **vSphere CSI Driver v3.3.1** for persistent volumes
- **Storage Classes**: `vsphere-ssd` (default), `vsphere-thin`
- **SAN Support**: Direct SCSI access with 500GB additional disks
- **Dynamic Provisioning**: Automatic PV creation from vSphere datastores

## 🔧 Configuration

### Essential Variables

```hcl
# vSphere Connection
vsphere_server     = "vcenter.example.com"
vsphere_user       = "administrator@vsphere.local"  
vsphere_password   = "your-password"
vsphere_datacenter = "Datacenter1"
vsphere_datastore  = "SAN-Datastore"

# Network Configuration
network_cidr     = "192.168.1.0/24"
gateway          = "192.168.1.1"
master_ip_start  = "192.168.1.10"  # Masters: .10-.12
worker_ip_start  = "192.168.1.20"  # Workers: .20-.22

# Your SSH public key
ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2E..."
```

### Cluster Sizing

```hcl
# Scale as needed
master_count = 3    # Minimum 1, recommended 3 for HA
worker_count = 5    # Scale to your workload needs

# Resource allocation per node
master_cpu    = 4    # CPU cores
master_memory = 8192 # MB RAM
worker_cpu    = 8    # CPU cores  
worker_memory = 16384 # MB RAM
```

## 🔍 Health Verification

The deployment includes comprehensive readiness checks:

### 1. **API Server Health** (5min timeout)
- Verifies Kubernetes API responds on port 6443
- Waits for proper authentication setup

### 2. **Node Readiness** (5min timeout)  
- Ensures all nodes reach "Ready" state
- Validates both masters and workers

### 3. **System Components** (2.5min timeout)
- Confirms core pods are running:
  - etcd (3 instances)
  - kube-apiserver (3 instances) 
  - kube-controller-manager (3 instances)
  - kube-scheduler (3 instances)

**Resources are only created after ALL checks pass** ✅

## 🛠️ Post-Deployment

### Setup kubectl Access
```bash
./setup-kubectl.sh    # Configures ~/.kube/config automatically
```

### Test Cluster Functionality  
```bash
./test-cluster.sh     # Comprehensive cluster testing
```

### Verify Storage
```bash
kubectl get storageclass
kubectl get pv,pvc
```

## 📁 Project Structure

```
terraform-vsphere-rke2/
├── main.tf                    # Core infrastructure
├── variables.tf               # Input variables  
├── outputs.tf                 # Deployment outputs
├── versions.tf                # Provider requirements
├── terraform.tfvars.example  # Configuration template
├── setup-kubectl.sh           # kubectl setup script
├── test-cluster.sh            # Cluster testing script
├── templates/                 # Cloud-init & config templates
│   ├── cloud-init-master.yaml
│   ├── cloud-init-worker.yaml
│   ├── csi-vsphere.conf
│   └── vsphere-csi-config.yaml
└── examples/                  # Usage examples
    └── test-cluster.yaml
```

## 🔒 Security Features

- **TLS Encryption**: All cluster communications encrypted
- **RBAC**: Role-based access control enabled  
- **Network Policies**: CNI supports network segmentation
- **Secure Tokens**: Cryptographically secure cluster join tokens
- **VMware Integration**: vSphere authentication & authorization

## 📈 Production Considerations

### Scaling
- **Horizontal**: Add worker nodes by increasing `worker_count`
- **Vertical**: Adjust CPU/memory allocations per node type
- **Storage**: Dynamic volume expansion supported

### Backup & Recovery
- **etcd Snapshots**: Built-in RKE2 snapshot capability
- **Persistent Data**: All cluster data stored on SAN for durability
- **Infrastructure as Code**: Full cluster recreated from Terraform

### Monitoring & Observability
- **Metrics Endpoints**: Built-in Prometheus metrics
- **Structured Logging**: JSON logs for centralized collection
- **Health Checks**: Kubernetes liveness/readiness probes

## 🤝 Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

- **Documentation**: Check the comprehensive README and inline comments
- **Issues**: Report bugs via GitHub Issues
- **Discussions**: Community support via GitHub Discussions

## 🏷️ Version History

- **v1.0.0** - Initial release with RKE2 v1.32.2, automated deployment, and full vSphere integration

---

**Built with ❤️ for production Kubernetes deployments**