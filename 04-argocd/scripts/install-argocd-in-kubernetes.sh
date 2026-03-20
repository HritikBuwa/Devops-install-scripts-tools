#!/bin/bash
# =====================================================
#  install-argocd-in-kubernetes.sh
#  Deploys the full ArgoCD server into your
#  Kubernetes cluster.
#
#  HOW TO RUN:
#    bash install-argocd-in-kubernetes.sh
#
#  WHAT TO CHANGE:
#    See CONFIG section below
# =====================================================

# ── ⚙️  CONFIG  (change these if needed) ────────────
NAMESPACE="argocd"           # ← CHANGE THIS to a different namespace if needed
EXPOSE_TYPE="port-forward"   # ← CHANGE THIS:
                             #   "port-forward" = local access only (safe default)
                             #   "loadbalancer" = public IP (cloud clusters)
                             #   "nodeport"     = access via node IP:port (bare-metal)
# ────────────────────────────────────────────────────

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   ArgoCD — Kubernetes Full Install   ║"
echo "╚══════════════════════════════════════╝"
echo ""

echo "▶ Step 1/7 — Checking kubectl..."
kubectl cluster-info --request-timeout=5s | head -1 || { echo "  ❌ kubectl not connected."; exit 1; }
echo "  ✅ Cluster connected"

echo ""
echo "▶ Step 2/7 — Creating namespace '${NAMESPACE}'..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -
echo "  ✅ Namespace ready"

echo ""
echo "▶ Step 3/7 — Applying ArgoCD official install manifest..."
kubectl apply -n ${NAMESPACE} \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
echo "  ✅ Manifest applied"

echo ""
echo "▶ Step 4/7 — Waiting for ArgoCD pods to start (up to 5 min)..."
kubectl wait --for=condition=Available deployment \
  --all -n ${NAMESPACE} --timeout=300s
echo "  ✅ All ArgoCD pods are ready"
kubectl get pods -n ${NAMESPACE}

echo ""
echo "▶ Step 5/7 — Exposing ArgoCD server (${EXPOSE_TYPE})..."
case "${EXPOSE_TYPE}" in
  loadbalancer)
    kubectl patch svc argocd-server -n ${NAMESPACE} \
      -p '{"spec":{"type":"LoadBalancer"}}'
    echo "  ✅ Service type changed to LoadBalancer"
    echo "  ⏳ Waiting for external IP..."
    sleep 20
    kubectl get svc argocd-server -n ${NAMESPACE}
    ;;
  nodeport)
    kubectl patch svc argocd-server -n ${NAMESPACE} \
      -p '{"spec":{"type":"NodePort"}}'
    NODE_PORT=$(kubectl get svc argocd-server -n ${NAMESPACE} \
      -o jsonpath='{.spec.ports[?(@.port==80)].nodePort}')
    echo "  ✅ NodePort: ${NODE_PORT}"
    echo "  Access: http://<ANY_NODE_IP>:${NODE_PORT}"
    ;;
  *)
    echo "  ✅ Using port-forward (run command below to access)"
    ;;
esac

echo ""
echo "▶ Step 6/7 — Installing ArgoCD CLI..."
ARGOCD_VERSION=$(curl -s \
  https://api.github.com/repos/argoproj/argo-cd/releases/latest \
  | grep '"tag_name"' | cut -d'"' -f4)
curl -sSL \
  "https://github.com/argoproj/argo-cd/releases/download/${ARGOCD_VERSION}/argocd-linux-amd64" \
  -o /tmp/argocd
sudo install -m 555 /tmp/argocd /usr/local/bin/argocd
rm /tmp/argocd
echo "  ✅ CLI installed: $(argocd version --client --short)"

echo ""
echo "▶ Step 7/7 — Getting initial admin password..."
ADMIN_PASS=$(kubectl get secret argocd-initial-admin-secret \
  -n ${NAMESPACE} -o jsonpath='{.data.password}' | base64 -d)

echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║  ✅  ARGOCD IS RUNNING IN KUBERNETES                     ║"
echo "╠══════════════════════════════════════════════════════════╣"
echo "║  Username : admin                                        ║"
echo "║  Password : ${ADMIN_PASS}                      ║"
echo "╠══════════════════════════════════════════════════════════╣"
echo "║  NEXT STEPS:                                             ║"
echo "║                                                          ║"
if [ "${EXPOSE_TYPE}" = "port-forward" ]; then
echo "║  1. Start port-forward (run in a separate terminal):     ║"
echo "║     kubectl port-forward svc/argocd-server \\            ║"
echo "║       -n argocd 8080:443                                 ║"
echo "║                                                          ║"
echo "║  2. Open: https://localhost:8080                         ║"
fi
echo "║                                                          ║"
echo "║  3. Login with CLI:                                      ║"
echo "║     argocd login localhost:8080 \\                        ║"
echo "║       --username admin \\                                 ║"
echo "║       --password '${ADMIN_PASS}' \\               ║"
echo "║       --insecure                                         ║"
echo "║                                                          ║"
echo "║  4. Change your password:                                ║"
echo "║     argocd account update-password                       ║"
echo "╚══════════════════════════════════════════════════════════╝"
