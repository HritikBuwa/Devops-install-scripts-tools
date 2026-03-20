#!/bin/bash
# =====================================================
#  uninstall-jenkins.sh
#  Completely removes Jenkins from Ubuntu.
#
#  HOW TO RUN:
#    sudo bash uninstall-jenkins.sh
#
#  ⚠️  WARNING: This deletes ALL Jenkins data,
#     jobs, plugins, and configuration.
#     Back up /var/lib/jenkins first if you need it.
# =====================================================

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   Uninstall Jenkins from Ubuntu      ║"
echo "╚══════════════════════════════════════╝"
echo ""
echo "  ⚠️  WARNING: This will DELETE all Jenkins data."
read -rp "  Are you sure? Type YES to continue: " CONFIRM
[ "$CONFIRM" = "YES" ] || { echo "  Cancelled."; exit 0; }
echo ""

echo "▶ Step 1/4 — Stopping Jenkins service..."
sudo systemctl stop jenkins 2>/dev/null || true
sudo systemctl disable jenkins 2>/dev/null || true
echo "  ✅ Stopped"

echo ""
echo "▶ Step 2/4 — Removing Jenkins package..."
sudo apt-get remove --purge -y jenkins 2>/dev/null || true
sudo apt-get autoremove -y
echo "  ✅ Package removed"

echo ""
echo "▶ Step 3/4 — Removing Jenkins files and config..."
sudo rm -rf /var/lib/jenkins
sudo rm -rf /var/log/jenkins
sudo rm -f /etc/apt/sources.list.d/jenkins.list
sudo rm -f /usr/share/keyrings/jenkins-keyring.asc
sudo rm -f /etc/systemd/system/jenkins.service
sudo systemctl daemon-reload
echo "  ✅ Files removed"

echo ""
echo "▶ Step 4/4 — Removing Jenkins user..."
sudo userdel jenkins 2>/dev/null || true
echo "  ✅ User removed"

echo ""
echo "╔══════════════════════════════════════╗"
echo "║  ✅  Jenkins has been removed        ║"
echo "╚══════════════════════════════════════╝"
