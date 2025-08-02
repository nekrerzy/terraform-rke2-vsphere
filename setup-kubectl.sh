#!/bin/bash
set -e

echo "🔧 Setting up kubectl access to RKE2 cluster..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if kubeconfig exists
if [ ! -f "./kubeconfig" ]; then
    echo -e "${RED}❌ kubeconfig file not found. Run 'terraform apply' first.${NC}"
    exit 1
fi

# Backup existing kubeconfig if it exists
if [ -f "$HOME/.kube/config" ]; then
    echo -e "${YELLOW}📋 Backing up existing kubeconfig...${NC}"
    cp "$HOME/.kube/config" "$HOME/.kube/config.backup.$(date +%Y%m%d_%H%M%S)"
fi

# Create .kube directory if it doesn't exist
mkdir -p "$HOME/.kube"

# Get cluster name from terraform output or default
CLUSTER_NAME="rke2-cluster"
if command -v terraform &> /dev/null; then
    CLUSTER_NAME=$(terraform output -raw cluster_name 2>/dev/null || echo "rke2-cluster")
fi

# Install kubeconfig
echo -e "${BLUE}📥 Installing kubeconfig for cluster: ${CLUSTER_NAME}${NC}"

# Method 1: Replace existing config (recommended for single cluster)
if [ ! -f "$HOME/.kube/config" ] || [ "$1" = "--replace" ]; then
    cp "./kubeconfig" "$HOME/.kube/config"
    echo -e "${GREEN}✅ Kubeconfig installed as default config${NC}"
else
    # Method 2: Merge with existing config (for multiple clusters)
    echo -e "${YELLOW}⚠️  Existing kubeconfig found. Choose installation method:${NC}"
    echo "1) Replace existing config (recommended)"
    echo "2) Merge with existing config" 
    echo "3) Cancel"
    read -p "Enter choice [1-3]: " choice
    
    case $choice in
        1)
            cp "./kubeconfig" "$HOME/.kube/config"
            echo -e "${GREEN}✅ Kubeconfig replaced${NC}"
            ;;
        2)
            # Use kubectl config to merge
            export KUBECONFIG="$HOME/.kube/config:./kubeconfig"
            kubectl config view --flatten > "$HOME/.kube/config.merged"
            mv "$HOME/.kube/config.merged" "$HOME/.kube/config"
            echo -e "${GREEN}✅ Kubeconfig merged${NC}"
            ;;
        3)
            echo -e "${YELLOW}⏹️  Installation cancelled${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}❌ Invalid choice${NC}"
            exit 1
            ;;
    esac
fi

# Set proper permissions
chmod 600 "$HOME/.kube/config"

# Set context
kubectl config use-context "$CLUSTER_NAME" 2>/dev/null || true

# Test connection
echo -e "${BLUE}🔍 Testing cluster connection...${NC}"
if kubectl cluster-info >/dev/null 2>&1; then
    echo -e "${GREEN}✅ Successfully connected to cluster!${NC}"
    echo ""
    echo -e "${BLUE}📊 Cluster Status:${NC}"
    kubectl get nodes -o wide
    echo ""
    echo -e "${BLUE}💾 Storage Classes:${NC}"
    kubectl get storageclass
    echo ""
    echo -e "${GREEN}🎉 Setup complete! You can now use 'kubectl' commands.${NC}"
else
    echo -e "${RED}❌ Failed to connect to cluster. Check your network connection.${NC}"
    exit 1
fi

# Show quick start commands
echo ""
echo -e "${BLUE}🚀 Quick Start Commands:${NC}"
echo "  kubectl get nodes                 # View cluster nodes"
echo "  kubectl get pods -A               # View all pods"
echo "  kubectl create namespace test     # Create a test namespace"
echo "  kubectl get storageclass          # View storage classes"
echo ""
echo -e "${YELLOW}💡 Pro tip: Use 'kubectl config get-contexts' to see all available clusters${NC}"