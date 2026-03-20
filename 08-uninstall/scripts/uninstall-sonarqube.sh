#!/bin/bash
# =====================================================
#  uninstall-sonarqube.sh
#  Removes SonarQube installed as a systemd service.
#
#  HOW TO RUN:
#    sudo bash uninstall-sonarqube.sh
# =====================================================

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   Uninstall SonarQube (host install) ║"
echo "╚══════════════════════════════════════╝"
echo ""
read -rp "  Are you sure? Type YES to continue: " CONFIRM
[ "$CONFIRM" = "YES" ] || { echo "  Cancelled."; exit 0; }
echo ""

echo "▶ Step 1/3 — Stopping SonarQube service..."
sudo systemctl stop sonarqube 2>/dev/null || true
sudo systemctl disable sonarqube 2>/dev/null || true
sudo rm -f /etc/systemd/system/sonarqube.service
sudo systemctl daemon-reload
echo "  ✅ Service stopped and removed"

echo ""
echo "▶ Step 2/3 — Removing SonarQube files..."
sudo rm -rf /opt/sonarqube
echo "  ✅ Files removed"

echo ""
echo "▶ Step 3/3 — Removing sonar user..."
sudo userdel sonar 2>/dev/null || true
echo "  ✅ User removed"

echo ""
echo "  To remove from Kubernetes (Helm): "
echo "    helm uninstall sonarqube -n sonarqube"
echo "    kubectl delete namespace sonarqube"
echo ""
echo "╔══════════════════════════════════════╗"
echo "║  ✅  SonarQube has been removed      ║"
echo "╚══════════════════════════════════════╝"
