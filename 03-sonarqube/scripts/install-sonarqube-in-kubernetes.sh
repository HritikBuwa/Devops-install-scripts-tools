#!/bin/bash
# =====================================================
#  install-sonarqube-in-kubernetes.sh
#  Deploys SonarQube on Kubernetes using Helm.
#
#  HOW TO RUN:
#    bash install-sonarqube-in-kubernetes.sh
#
#  WHAT TO CHANGE:
#    See CONFIG section below
# =====================================================

# ── ⚙️  CONFIG  (change these if needed) ────────────
NAMESPACE="sonarqube"       # ← CHANGE THIS to your preferred namespace
STORAGE_SIZE="10Gi"         # ← CHANGE THIS — increase for production (e.g. "50Gi")
SERVICE_TYPE="LoadBalancer" # ← CHANGE THIS to "NodePort" if no LoadBalancer support
                            #   (e.g. on bare-metal / local clusters use "NodePort")
# ────────────────────────────────────────────────────

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   SonarQube — Kubernetes (Helm)      ║"
echo "╚══════════════════════════════════════╝"
echo ""

echo "▶ Step 1/6 — Checking kubectl + helm..."
kubectl cluster-info --request-timeout=5s | head -1 || { echo "  ❌ kubectl not connected."; exit 1; }
helm version --short || { echo "  ❌ Helm not found. Install from https://helm.sh"; exit 1; }
echo "  ✅ kubectl and helm ready"

echo ""
echo "▶ Step 2/6 — Creating namespace '${NAMESPACE}'..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -
echo "  ✅ Namespace ready"

echo ""
echo "▶ Step 3/6 — Adding SonarSource Helm repository..."
helm repo add sonarqube https://SonarSource.github.io/helm-chart-sonarqube
helm repo update
echo "  ✅ Helm repo added"

echo ""
echo "▶ Step 4/6 — Installing SonarQube via Helm..."
helm upgrade --install sonarqube sonarqube/sonarqube \
  --namespace ${NAMESPACE} \
  --set service.type=${SERVICE_TYPE} \
  --set persistence.enabled=true \
  --set persistence.size=${STORAGE_SIZE} \
  --set resources.requests.memory="2Gi" \
  --set resources.requests.cpu="500m" \
  --set resources.limits.memory="4Gi" \
  --timeout=10m \
  --wait
echo "  ✅ Helm install complete"

echo ""
echo "▶ Step 5/6 — Waiting for pods to be ready..."
kubectl rollout status deployment/sonarqube-sonarqube \
  -n ${NAMESPACE} --timeout=300s
echo "  ✅ SonarQube pod is running"

echo ""
echo "▶ Step 6/6 — Getting access URL..."
if [ "${SERVICE_TYPE}" = "LoadBalancer" ]; then
  echo "  ⏳ Waiting for external IP (up to 60s)..."
  for i in {1..12}; do
    IP=$(kubectl get svc sonarqube-sonarqube -n ${NAMESPACE} \
      -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)
    [ -n "$IP" ] && break
    sleep 5
  done
  ACCESS_URL="http://${IP:-<pending>}:9000"
else
  NODE_PORT=$(kubectl get svc sonarqube-sonarqube -n ${NAMESPACE} \
    -o jsonpath='{.spec.ports[0].nodePort}' 2>/dev/null || echo "unknown")
  ACCESS_URL="http://<NODE_IP>:${NODE_PORT}"
fi

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║  ✅  SONARQUBE IS RUNNING ON KUBERNETES              ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║  URL      : ${ACCESS_URL}              ║"
echo "║  Username : admin                                    ║"
echo "║  Password : admin  ← CHANGE THIS on first login!    ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║  Check pods   : kubectl get pods -n ${NAMESPACE}    ║"
echo "║  Check service: kubectl get svc  -n ${NAMESPACE}    ║"
echo "║  Uninstall    : helm uninstall sonarqube -n sonarqube║"
echo "╚══════════════════════════════════════════════════════╝"
