#!/bin/bash
set -e

echo "Starting k3d cluster..."
k3d cluster create wiki-cluster \
  --servers 1 \
  --agents 1 \
  -p "8080:80@loadbalancer" \
  --wait \
  --k3s-server-arg "--kubelet-arg=eviction-hard=imagefs.available<500Mi,nodefs.available<500Mi@server:*" \
  --k3s-agent-arg "--kubelet-arg=eviction-hard=imagefs.available<500Mi,nodefs.available<500Mi@agent:*"

# Load the FastAPI image into k3d cluster
echo "Loading FastAPI Docker image into k3d..."
k3d image import wiki-service --cluster wiki-cluster

# Deploy the Helm chart
echo "Deploying Helm chart..."
helm upgrade --install wiki wiki-chart --wait

echo "Cluster is running. Exposed on container port 8080."
# Keep container running
tail -f /dev/null
