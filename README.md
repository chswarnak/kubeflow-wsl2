# Kubeflow on WSL2 (K3s) — Complete Setup Guide

> Run a full **Kubeflow + MLflow** ML platform locally on Windows using Ubuntu WSL2 and K3s — no cloud required, no Docker Desktop needed.

![Kubeflow](https://img.shields.io/badge/Kubeflow-2196F3?style=for-the-badge&logo=kubeflow&logoColor=white)
![MLflow](https://img.shields.io/badge/MLflow-0194E2?style=for-the-badge&logo=mlflow&logoColor=white)
![Kubernetes](https://img.shields.io/badge/K3s-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu_WSL2-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)

---

## 📦 Stack

| Component | Version | Purpose |
|-----------|---------|---------|
| Ubuntu WSL2 | 22.04+ | Linux environment on Windows |
| Docker Engine | Latest | Container runtime (no Docker Desktop) |
| K3s | Latest | Lightweight Kubernetes |
| Kubeflow | 1.9+ | ML platform |
| KServe | 0.13+ | Model serving |
| MLflow | 3.x | Experiment tracking & model registry |
| Helm | 3.x | Package manager |

---

## 🗂️ Repository Structure

```
kubeflow-wsl2/
├── README.md                  # This file
├── docs/
│   ├── 01-docker-setup.md     # Docker Engine on WSL2
│   ├── 02-k3s-setup.md        # K3s installation
│   ├── 03-kubeflow-setup.md   # Kubeflow installation
│   ├── 04-mlflow-setup.md     # MLflow installation
│   └── 05-troubleshooting.md  # Common issues & fixes
├── scripts/
│   ├── install-docker.sh      # Docker Engine install script
│   ├── install-k3s.sh         # K3s install script
│   ├── fix-rbac.sh            # Fix RBAC permissions
│   └── start-services.sh      # Start port-forwards
├── manifests/
│   ├── rbac/                  # RBAC fixes for Kubeflow pods
│   └── crds/                  # Missing CRD manifests
├── notebooks/
│   └── mlflow-example.ipynb   # MLflow tracking example notebook
└── mlflow/
    └── mlflow-values.yaml     # Helm values for MLflow
```

---

## 🚀 Quick Start

### Prerequisites
- Windows 10/11 with WSL2 enabled
- Ubuntu 22.04 installed from Microsoft Store
- At least 16GB RAM recommended

### 1. Install Docker (no Docker Desktop needed)
```bash
bash scripts/install-docker.sh
```

### 2. Install K3s
```bash
bash scripts/install-k3s.sh
```

### 3. Install Kubeflow
Follow the detailed guide in [docs/03-kubeflow-setup.md](docs/03-kubeflow-setup.md)

### 4. Install MLflow
```bash
bash scripts/install-mlflow.sh
```

### 5. Access the dashboards
```bash
bash scripts/start-services.sh
```

| Service | URL |
|---------|-----|
| Kubeflow | http://localhost:8080 |
| MLflow | http://localhost:5001 |

**Default credentials:**
- Email: `user@example.com`
- Password: `12341234`

---

## 🔧 Key Fixes Applied

This repo documents real-world fixes encountered during setup:

- **RBAC permissions** for KServe localmodel & llmisvc controllers
- **Missing CRDs** for JobSet and Kubeflow Trainer v2.2.0
- **Webhook conflicts** during server-side apply
- **Duplicate jobset pods** across namespaces
- **gcr.io/kubebuilder image** pull failure workaround

See [docs/05-troubleshooting.md](docs/05-troubleshooting.md) for full details.

---

## 📊 MLflow Integration

Track experiments from Kubeflow Notebooks:

```python
import mlflow
mlflow.set_tracking_uri("http://mlflow.mlflow.svc.cluster.local:80")
mlflow.set_experiment("my-experiment")

with mlflow.start_run():
    mlflow.log_param("learning_rate", 0.01)
    mlflow.log_metric("accuracy", 0.95)
    mlflow.log_artifact("model.pkl")
```

See full example in [notebooks/mlflow-example.ipynb](notebooks/mlflow-example.ipynb)

---

## ⭐ Star this repo if it helped you!

---

*Built and tested on: Windows 11 + Ubuntu 22.04 WSL2 + K3s*
