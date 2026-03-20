#!/bin/bash
# =====================================================
#  install-docker-on-jenkins-host.sh
#  Installs Docker CE on the same Ubuntu server
#  where Jenkins is running.
#
#  HOW TO RUN:
#    sudo bash install-docker-on-jenkins-host.sh
#
#  WHAT TO CHANGE:
#    Nothing — works as-is on Ubuntu 20.04 / 22.04
# =====================================================

# ── ⚙️  CONFIG  (change if needed) ──────────────────
JENKINS_USER="jenkins"  # ← CHANGE THIS only if your Jenkins runs as a different user
# ────────────────────────────────────────────────────

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   Docker CE — Install on Jenkins     ║"
echo "║   Host (Ubuntu)                      ║"
echo "╚══════════════════════════════════════╝"
echo ""

echo "▶ Step 1/7 — Removing old Docker versions..."
sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
echo "  ✅ Old versions cleared"

echo ""
echo "▶ Step 2/7 — Installing required packages..."
sudo apt-get update -y -q
sudo apt-get install -y -q ca-certificates curl gnupg lsb-release
echo "  ✅ Packages installed"

echo ""
echo "▶ Step 3/7 — Adding Docker's official GPG key..."
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
echo "  ✅ GPG key added"

echo ""
echo "▶ Step 4/7 — Adding Docker apt repository..."
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
echo "  ✅ Repository added"

echo ""
echo "▶ Step 5/7 — Installing Docker CE..."
sudo apt-get update -y -q
sudo apt-get install -y -q \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin
echo "  ✅ Docker CE installed: $(docker --version)"

echo ""
echo "▶ Step 6/7 — Enabling Docker service..."
sudo systemctl enable docker
sudo systemctl start docker
sudo systemctl is-active docker && echo "  ✅ Docker is running" || echo "  ❌ Docker failed"

echo ""
echo "▶ Step 7/7 — Adding '${JENKINS_USER}' to docker group..."
if id "${JENKINS_USER}" &>/dev/null; then
  sudo usermod -aG docker ${JENKINS_USER}
  sudo systemctl restart jenkins
  echo "  ✅ ${JENKINS_USER} added to docker group — Jenkins restarted"
else
  echo "  ⚠️  User '${JENKINS_USER}' not found yet."
  echo "      Run this manually after Jenkins is installed:"
  echo "      sudo usermod -aG docker jenkins && sudo systemctl restart jenkins"
fi

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║  ✅  DOCKER IS READY                         ║"
echo "╠══════════════════════════════════════════════╣"
echo "║  Test command : docker run hello-world        ║"
echo "║  Jenkins test : sudo -u jenkins docker ps     ║"
echo "╚══════════════════════════════════════════════╝"
