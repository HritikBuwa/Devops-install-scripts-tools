#!/bin/bash
# =====================================================
#  uninstall-argocd.sh
#  Removes ArgoCD CLI from host and/or ArgoCD server
#  from Kubernetes.
#
#  HOW TO RUN:
#    sudo bash uninstall-argocd.sh
# =====================================================

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   Uninstall ArgoCD                   ║"
echo "╚══════════════════════════════════════╝"
echo ""
echo "  What do you want to remove?"
echo "  1) ArgoCD CLI only (from this server)"
echo "  2) ArgoCD server from Kubernetes"
echo "  3) Both"
read -rp "  Enter 1, 2, or 3: " CHOICE
echo ""

if [[ "$CHOICE" == "1" || "$CHOICE" == "3" ]]; then
  echo "▶ Removing ArgoCD CLI..."
  sudo rm -f /usr/local/bin/argocd
  echo "  ✅ CLI removed"
fi

if [[ "$CHOICE" == "2" || "$CHOICE" == "3" ]]; then
  echo ""
  echo "▶ Removing ArgoCD from Kubernetes..."
  read -rp "  Namespace to remove [argocd]: " NS
  NS="${NS:-argocd}"
  kubectl delete namespace "$NS" 2>/dev/null \
    && echo "  ✅ Namespace '$NS' deleted" \
    || echo "  ⚠️  Namespace not found or kubectl not connected"
fi

echo ""
echo "╔══════════════════════════════════════╗"
echo "║  ✅  ArgoCD removal complete         ║"
echo "╚══════════════════════════════════════╝"
