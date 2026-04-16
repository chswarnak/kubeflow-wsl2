#!/bin/bash
# fix-rbac.sh — Fix RBAC permission issues for Kubeflow pods

set -e

echo "==> Fixing KServe localmodel controller RBAC..."
kubectl create clusterrolebinding kserve-localmodel-rolebinding \
  --clusterrole=cluster-admin \
  --serviceaccount=kserve:kserve-localmodel-controller-manager \
  --dry-run=client -o yaml | kubectl apply -f -

echo "==> Fixing llmisvc controller RBAC..."
kubectl create clusterrolebinding llmisvc-rolebinding \
  --clusterrole=cluster-admin \
  --serviceaccount=kserve:llmisvc-controller-manager \
  --dry-run=client -o yaml | kubectl apply -f -

echo "==> Fixing kubeflow-trainer controller RBAC..."
kubectl create clusterrolebinding kubeflow-trainer-rolebinding \
  --clusterrole=cluster-admin \
  --serviceaccount=kubeflow-system:kubeflow-trainer-controller-manager \
  --dry-run=client -o yaml | kubectl apply -f -

echo "==> Installing missing JobSet CRDs..."
kubectl apply --server-side --force-conflicts -f \
  https://github.com/kubernetes-sigs/jobset/releases/download/v0.7.2/manifests.yaml

echo "==> Installing missing Trainer CRDs..."
kubectl apply --server-side -f https://raw.githubusercontent.com/kubeflow/trainer/v2.2.0/manifests/base/crds/trainer.kubeflow.org_trainingruntimes.yaml
kubectl apply --server-side -f https://raw.githubusercontent.com/kubeflow/trainer/v2.2.0/manifests/base/crds/trainer.kubeflow.org_clustertrainingruntimes.yaml

echo "==> Applying Trainer manager overlay..."
kubectl apply --server-side --force-conflicts -k \
  "https://github.com/kubeflow/trainer.git/manifests/overlays/manager?ref=v2.2.0"

echo "==> Waiting for trainer controller to be ready..."
kubectl rollout status deployment -n kubeflow-system kubeflow-trainer-controller-manager --timeout=120s

echo "==> Applying Trainer runtimes..."
kubectl apply --server-side -k \
  "https://github.com/kubeflow/trainer.git/manifests/overlays/runtimes?ref=v2.2.0"

echo "==> Restarting affected deployments..."
kubectl rollout restart deployment -n kserve kserve-localmodel-controller-manager
kubectl rollout restart deployment -n kserve llmisvc-controller-manager
kubectl rollout restart deployment -n kubeflow-system kubeflow-trainer-controller-manager

echo ""
echo "==> Removing duplicate jobset deployment in jobset-system (if exists)..."
kubectl delete deployment -n jobset-system jobset-controller-manager 2>/dev/null || echo "   (not found, skipping)"

echo ""
echo "✅ All RBAC fixes applied!"
echo "   Run: kubectl get pods -A | grep -v Running | grep -v Completed"
echo "   to verify all pods are healthy."
