#!/bin/bash

set -e

usage() {
  echo "Usage: $0 -n <namespace> -c <cluster-name>"
  exit 1
}

while getopts "n:c:h" opt; do
  case $opt in
    n) NAMESPACE="$OPTARG" ;;
    c) CLUSTER_NAME="$OPTARG" ;;
    h) usage ;;
    *) usage ;;
  esac
done

if [[ -z "$NAMESPACE" || -z "$CLUSTER_NAME" ]]; then
  usage
fi

aws eks update-kubeconfig --name "$CLUSTER_NAME"

kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

DD_API_KEY=$(aws secretsmanager get-secret-value \
  --secret-id datadog/api-key \
  --query SecretString \
  --output text | jq -r '."datadog-api-key"')

CLUSTER_AGENT_TOKEN=$(aws secretsmanager get-secret-value \
  --secret-id datadog/cluster-agent-token \
  --query SecretString \
  --output text)

kubectl create secret generic datadog-secret \
  -n "$NAMESPACE" \
  --from-literal=api-key="$DD_API_KEY" \
  --from-literal=token="$CLUSTER_AGENT_TOKEN" \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f kubernetes/fargate-rbac.yaml

kubectl rollout restart deployment -n "$NAMESPACE" || true

echo "Instrumentation complete."
