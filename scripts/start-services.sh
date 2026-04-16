#!/bin/bash
# start-services.sh — Start port-forwards for Kubeflow and MLflow dashboards

echo "==> Starting Kubeflow dashboard on http://localhost:8080 ..."
kubectl port-forward -n istio-system svc/istio-ingressgateway 8080:80 &
KF_PID=$!

echo "==> Starting MLflow dashboard on http://localhost:5001 ..."
kubectl port-forward -n mlflow svc/mlflow 5001:80 &
MLFLOW_PID=$!

echo ""
echo "✅ Services started!"
echo ""
echo "   Kubeflow  → http://localhost:8080"
echo "              Email:    user@example.com"
echo "              Password: 12341234"
echo ""
echo "   MLflow    → http://localhost:5001"
echo ""
echo "Press Ctrl+C to stop all services."
echo ""

trap "echo 'Stopping services...'; kill $KF_PID $MLFLOW_PID 2>/dev/null" SIGINT SIGTERM
wait
