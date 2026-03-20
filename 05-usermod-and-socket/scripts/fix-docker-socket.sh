#!/bin/bash
# =====================================================
#  fix-docker-socket.sh
#  Fixes /var/run/docker.sock permissions so Jenkins
#  can communicate with Docker daemon.
#  Also shows how to mount socket into a container.
#
#  HOW TO RUN:
#    sudo bash fix-docker-socket.sh
#
#  WHAT TO CHANGE:
#    JENKINS_USER — only if Jenkins uses a different user
# =====================================================

# ── ⚙️  CONFIG  (change if needed) ──────────────────
JENKINS_USER="jenkins"   # ← CHANGE THIS only if Jenkins runs as a different user
# ────────────────────────────────────────────────────

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   docker.sock — Permission Fix       ║"
echo "╚══════════════════════════════════════╝"
echo ""
echo "  📌 What is docker.sock?"
echo "     /var/run/docker.sock is how programs talk"
echo "     to the Docker daemon. Jenkins needs access"
echo "     to this file to run Docker commands."
echo ""

echo "▶ Step 1/4 — Checking docker.sock exists..."
if [ ! -S /var/run/docker.sock ]; then
  echo "  ❌ /var/run/docker.sock not found."
  echo "     Is Docker installed and running?"
  echo "     Run: sudo systemctl start docker"
  exit 1
fi
echo "  ✅ Found: $(ls -la /var/run/docker.sock)"

echo ""
echo "▶ Step 2/4 — Setting correct group ownership..."
sudo chown root:docker /var/run/docker.sock
sudo chmod 660 /var/run/docker.sock
echo "  ✅ Fixed: $(ls -la /var/run/docker.sock)"

echo ""
echo "▶ Step 3/4 — Adding '${JENKINS_USER}' to docker group..."
sudo usermod -aG docker ${JENKINS_USER}
echo "  ✅ Groups: $(groups ${JENKINS_USER})"

echo ""
echo "▶ Step 4/4 — Restarting Jenkins..."
sudo systemctl restart jenkins
sleep 3
sudo systemctl is-active jenkins && echo "  ✅ Jenkins restarted"

echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║  ✅  DOCKER SOCKET IS FIXED                              ║"
echo "╠══════════════════════════════════════════════════════════╣"
echo "║  Test: sudo -u jenkins docker ps                         ║"
echo "╠══════════════════════════════════════════════════════════╣"
echo "║  Running Jenkins as a DOCKER CONTAINER?                  ║"
echo "║  Use this docker run command instead:                    ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
echo "  docker run -d \\"
echo "    --name jenkins \\"
echo "    -p 8080:8080 \\"
echo "    -p 50000:50000 \\"
echo "    -v /var/run/docker.sock:/var/run/docker.sock \\"
echo "    -v jenkins_home:/var/jenkins_home \\"
echo "    jenkins/jenkins:lts"
echo ""
echo "  The key line is:  -v /var/run/docker.sock:/var/run/docker.sock"
echo "  This mounts the socket INTO the Jenkins container."
