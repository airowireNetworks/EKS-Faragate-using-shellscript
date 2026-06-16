#!/bin/bash

set -euo pipefail

OUTPUT_FILE="kubernetes/fargate-workload-rbac.yaml"

echo "Creating Datadog Fargate workload RBAC..."

mkdir -p kubernetes

cat > "$OUTPUT_FILE" <<EOF
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: datadog-fargate-workloads
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: datadog-agent-fargate
subjects:
EOF

for ns in $(kubectl get ns -o jsonpath='{.items[*].metadata.name}')
do
  case "$ns" in
    kube-system|kube-public|kube-node-lease|default|datadog-agent)
      continue
      ;;
  esac

  cat >> "$OUTPUT_FILE" <<EOF
- kind: ServiceAccount
  name: default
  namespace: $ns
EOF

done

echo "Generated RBAC:"
cat "$OUTPUT_FILE"

kubectl apply -f "$OUTPUT_FILE"

echo "RBAC applied successfully."
