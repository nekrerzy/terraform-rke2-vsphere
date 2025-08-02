# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-02-08

### 🎉 Initial Release

#### Added
- **Complete Terraform configuration** for RKE2 on vSphere 7
- **RKE2 v1.32.2+rke2r1** with containerd 2.0.2 (February 2025 latest)
- **High Availability** setup with 3 master nodes and etcd clustering
- **Automated cluster health verification** before resource creation
- **vSphere CSI Driver v3.3.1** integration for persistent storage
- **SAN storage support** with 500GB additional SCSI disks per node
- **Canal CNI** networking with proper CIDR configuration
- **Ubuntu 24.04.2 LTS** VM deployment with cloud-init
- **Static IP configuration** with customizable network ranges
- **Storage Classes** (vsphere-ssd default, vsphere-thin)
- **kubectl setup script** (`setup-kubectl.sh`) for easy access
- **Cluster testing script** (`test-cluster.sh`) for validation
- **Comprehensive documentation** with examples and troubleshooting

#### Infrastructure Features
- **6 VMs total**: 3 masters + 3 workers (configurable)
- **VMware Hardware v15+** with pvscsi controllers for optimal SAN performance
- **Automatic VM customization** with hostnames and static IPs
- **SSH access** configuration with public key authentication
- **Resource allocation** customizable per node type

#### Kubernetes Features
- **Production-ready RKE2** deployment
- **TLS encryption** for all cluster communication
- **RBAC** enabled by default
- **External cloud provider** configuration for vSphere integration
- **Persistent volume** support via vSphere CSI
- **Dynamic volume provisioning** from vSphere datastores

#### Automation & Reliability
- **Multi-stage health checks**:
  - API Server readiness (5min timeout)
  - Node readiness verification (5min timeout)  
  - System components health (2.5min timeout)
- **Fail-fast deployment** with clear error messages
- **Idempotent operations** for reliable re-runs
- **Comprehensive logging** during deployment

#### Developer Experience
- **One-command deployment** (`terraform apply`)
- **Automated kubectl setup** with context switching
- **Built-in testing** with sample applications
- **Clear documentation** with production considerations
- **Example configurations** for common scenarios

### Technical Specifications
- **Terraform**: v1.0+ compatibility
- **Providers**: vSphere v2.8+, Kubernetes v2.30+, Time v0.12+, Null v3.2+
- **OS Support**: Ubuntu 20.04/22.04/24.04 LTS
- **vSphere**: v7.0+ required
- **Network**: Static IP with DNS configuration
- **Storage**: VMFS datastores with SAN integration

---

*This project follows semantic versioning. For upgrade instructions and compatibility notes, see the README.*