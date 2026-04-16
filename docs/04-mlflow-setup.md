# MLflow Setup on Kubernetes

## Prerequisites
- Kubeflow running
- Helm installed (`curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash`)

## Installation

### 1. Add Helm repo
```bash
helm repo add community-charts https://community-charts.github.io/helm-charts
helm repo update
```

### 2. Install MLflow (SQLite — perfect for practicals)
```bash
helm install mlflow community-charts/mlflow \
  --namespace mlflow \
  --create-namespace \
  --set backendStore.databaseMigration=true \
  --set backendStore.defaultSqlitePath=/mlflow/data/mlflow.db
```

### 3. Verify
```bash
kubectl get pods -n mlflow
kubectl get svc -n mlflow
```

### 4. Access the UI
```bash
kubectl port-forward -n mlflow svc/mlflow 5001:80
```

Open: http://localhost:5001

## Connect from Kubeflow Notebooks

```python
import mlflow
mlflow.set_tracking_uri("http://mlflow.mlflow.svc.cluster.local:80")
mlflow.set_experiment("my-experiment")
```

## Uninstall
```bash
helm uninstall mlflow -n mlflow
kubectl delete namespace mlflow
```
