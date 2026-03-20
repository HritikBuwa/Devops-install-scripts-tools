#!/bin/bash
# =====================================================
#  uninstall-docker.sh
#  Completely removes Docker from Ubuntu.
#
#  HOW TO RUN:
#    sudo bash uninstall-docker.sh
#
#  ⚠️  WARNING: Removes all containers, images,
#     volumes, and networks. Back up data first.
# =====================================================

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   Uninstall Docker from Ubuntu       ║"
echo "╚══════════════════════════════════════╝"
echo ""
echo "  ⚠️  WARNING: All containers, images, and volumes will be DELETED."
read -rp "  Are you sure? Type YES to continue: " CONFIRM
[ "$CONFIRM" = "YES" ] || { echo "  Cancelled."; exit 0; }
echo ""

echo "▶ Step 1/4 — Stopping and removing all containers..."
docker ps -aq 2>/dev/null | xargs -r docker rm -f || true
echo "  ✅ Containers removed"

echo ""
echo "▶ Step 2/4 — Removing Docker packages..."
sudo apt-get remove --purge -y \
  docker-ce docker-ce-cli containerd.io \
  docker-buildx-plugin docker-compose-plugin \
  docker docker-engine docker.io 2>/dev/null || true
sudo apt-get autoremove -y
echo "  ✅ Packages removed"

echo ""
echo "▶ Step 3/4 — Removing Docker files..."
sudo rm -rf /var/lib/docker
sudo rm -rf /var/lib/containerd
sudo rm -f /etc/apt/sources.list.d/docker.list
sudo rm -f /etc/apt/keyrings/docker.gpg
sudo systemctl daemon-reload
echo "  ✅ Files removed"

echo ""
echo "▶ Step 4/4 — Removing docker group..."
sudo groupdel docker 2>/dev/null || true
echo "  ✅ Group removed"

echo ""
echo "╔══════════════════════════════════════╗"
echo "║  ✅  Docker has been removed         ║"
echo "╚══════════════════════════════════════╝"
