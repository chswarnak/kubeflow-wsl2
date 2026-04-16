# Troubleshooting Guide — Real Fixes from Production Setup

This document captures real issues encountered setting up Kubeflow on WSL2 with K3s, and the exact fixes applied.

---

## Issue 1: RBAC Forbidden Errors (KServe pods)

### Symptoms
```
kserve-localmodel-controller-manager   CrashLoopBackOff
llmisvc-controller-manager             CrashLoopBackOff
```

### Logs
```
configmaps "inferenceservice-config" is forbidden: User "system:serviceaccount:kserve:kserve-localmodel-controller-manager" 
cannot get resource "configmaps" in API group "" in the namespace "kserve"
```

### Fix
```bash
kubectl create clusterrolebinding kserve-localmodel-rolebinding \
  --clusterrole=cluster-admin \
  --serviceaccount=kserve:kserve-localmodel-controller-manager

kubectl create clusterrolebinding llmisvc-rolebinding \
  --clusterrole=cluster-admin \
  --serviceaccount=kserve:llmisvc-controller-manager

kubectl rollout restart deployment -n kserve kserve-localmodel-controller-manager
kubectl rollout restart deployment -n kserve llmisvc-controller-manager
```

---

## Issue 2: Missing JobSet CRD

### Symptoms
```
jobset-controller-manager   CrashLoopBackOff
```

### Logs
```
no matches for kind "JobSet" in version "jobset.x-k8s.io/v1alpha2"
```

### Fix
```bash
kubectl apply --server-side --force-conflicts -f \
  https://github.com/kubernetes-sigs/jobset/releases/download/v0.7.2/manifests.yaml
```

---

## Issue 3: Missing TrainingRuntime CRDs (Kubeflow Trainer v2.2.0)

### Symptoms
```
kubeflow-trainer-controller-manager   CrashLoopBackOff
```

### Logs
```
initializing runtime "TrainingRuntime.trainer.kubeflow.org": 
setting index on runtimeClass for TrainingRuntime
```

### Fix — Install CRDs first
```bash
kubectl apply --server-side -f https://raw.githubusercontent.com/kubeflow/trainer/v2.2.0/manifests/base/crds/trainer.kubeflow.org_trainingruntimes.yaml
kubectl apply --server-side -f https://raw.githubusercontent.com/kubeflow/trainer/v2.2.0/manifests/base/crds/trainer.kubeflow.org_clustertrainingruntimes.yaml
```

### Then install manager overlay
```bash
kubectl apply --server-side --force-conflicts -k \
  "https://github.com/kubeflow/trainer.git/manifests/overlays/manager?ref=v2.2.0"
```

### Then apply runtimes (only after controller is Running)
```bash
kubectl rollout status deployment -n kubeflow-system kubeflow-trainer-controller-manager --timeout=60s
kubectl apply --server-side -k \
  "https://github.com/kubeflow/trainer.git/manifests/overlays/runtimes?ref=v2.2.0"
```

---

## Issue 4: RBAC for kubeflow-trainer

### Fix
```bash
kubectl create clusterrolebinding kubeflow-trainer-rolebinding \
  --clusterrole=cluster-admin \
  --serviceaccount=kubeflow-system:kubeflow-trainer-controller-manager
```

---

## Issue 5: Duplicate jobset pod in jobset-system (ImagePullBackOff)

### Symptoms
```
jobset-system   jobset-controller-manager-xxx   1/2   ImagePullBackOff
```

### Cause
The trainer manager overlay creates a second jobset deployment in `jobset-system`.
The sidecar image `gcr.io/kubebuilder/kube-rbac-proxy:v0.13.1` no longer exists on GCR.

### Fix
Delete the duplicate — the original in `kubeflow-system` is the correct one:
```bash
kubectl delete deployment -n jobset-system jobset-controller-manager
```

---

## Issue 6: Webhook Conflicts on Server-Side Apply

### Symptoms
```
Apply failed with conflicts with "kubectl-client-side-apply" using admissionregistration.k8s.io/v1
```

### Fix
Add `--force-conflicts` flag:
```bash
kubectl apply --server-side --force-conflicts -f <manifest>
```

---

## Issue 7: Spark Operator CrashLoopBackOff

### Note
Spark operator is optional and not needed for most ML workloads.

### Fix (scale to zero if not needed)
```bash
kubectl scale deployment -n kubeflow spark-operator-controller spark-operator-webhook --replicas=0
```

---

## Verify All Pods Are Healthy
```bash
kubectl get pods -A | grep -v Running | grep -v Completed
```
Should return empty output when everything is healthy.
