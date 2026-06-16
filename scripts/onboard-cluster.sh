#!/bin/bash

set -euo pipefail

echo "====================================="
echo "Datadog EKS Fargate Onboarding"
echo "====================================="

echo ""
echo "[1/6] Creating Datadog namespace..."
kubectl create namespace datadog-agent --dry-run=client -o yaml | kubectl apply -f -

echo ""
echo "[2/6] Creating ServiceAccount..."
kubectl apply -f kubernetes/serviceaccount.yaml

echo ""
echo "[3/6] Applying Fargate RBAC..."
kubectl apply -f kubernetes/fargate-rbac.yaml

echo ""
echo "[4/6] Creating Datadog secret..."
./scripts/create-secret.sh

echo ""
echo "[5/6] Installing Datadog..."
./scripts/install-datadog.sh

echo ""
echo "[6/6] Creating workload RBAC..."
./scripts/create-fargate-workload-rbac.sh

echo ""
echo "Running validation..."
./scripts/validate.sh

echo ""
echo "====================================="
echo "Datadog onboarding completed!"
echo "====================================="
