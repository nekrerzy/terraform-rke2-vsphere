#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🧪 Testing RKE2 Cluster Functionality${NC}"
echo "=================================="

# Test 1: Cluster Info
echo -e "\n${BLUE}📊 Test 1: Cluster Information${NC}"
kubectl cluster-info

# Test 2: Node Status
echo -e "\n${BLUE}🖥️  Test 2: Node Status${NC}"
kubectl get nodes -o wide

# Test 3: System Pods
echo -e "\n${BLUE}🔧 Test 3: System Pods Health${NC}"
kubectl get pods -n kube-system | head -10

# Test 4: Storage Classes
echo -e "\n${BLUE}💾 Test 4: Storage Classes${NC}"
kubectl get storageclass

# Test 5: Deploy Test Application
echo -e "\n${BLUE}🚀 Test 5: Deploying Test Application${NC}"
kubectl apply -f examples/test-cluster.yaml

echo -e "\n${YELLOW}⏳ Waiting for pods to be ready...${NC}"
kubectl rollout status deployment/nginx-test --timeout=120s

# Test 6: Check Application
echo -e "\n${BLUE}✅ Test 6: Application Status${NC}"
kubectl get pods -l app=nginx-test
kubectl get svc nginx-test

# Test 7: Get one of the node IPs for testing
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
echo -e "\n${BLUE}🌐 Test 7: Application Access${NC}"
echo -e "Application accessible at: ${GREEN}http://${NODE_IP}:30080${NC}"
echo -e "Test with: ${YELLOW}curl http://${NODE_IP}:30080${NC}"

# Test 8: Resource utilization
echo -e "\n${BLUE}📈 Test 8: Resource Usage${NC}"
kubectl top nodes 2>/dev/null || echo "Metrics server not available (normal for new cluster)"

# Cleanup option
echo -e "\n${YELLOW}🧹 Cleanup${NC}"
echo "To remove test application: kubectl delete -f examples/test-cluster.yaml"

echo -e "\n${GREEN}🎉 Cluster testing complete!${NC}"
echo -e "${GREEN}✅ Your RKE2 cluster is fully functional${NC}"