#!/bin/bash
# =====================================================
#  run-jenkins-as-container.sh
#  Runs Jenkins as a Docker container on your server.
#  Use this instead of installing Jenkins directly
#  on the OS — easier to manage and upgrade.
#
#  HOW TO RUN:
#    bash run-jenkins-as-container.sh
#
#  WHAT TO CHANGE:
#    See CONFIG section below
# =====================================================

# ── ⚙️  CONFIG  (change these if needed) ────────────
JENKINS_HTTP_PORT="8080"      # ← CHANGE THIS if port 8080 is taken
JENKINS_AGENT_PORT="50000"    # ← CHANGE THIS if port 50000 is taken
JENKINS_IMAGE="jenkins/jenkins:lts"  # ← CHANGE THIS for a specific version
                                     #   e.g. "jenkins/jenkins:2.440.1-lts"
VOLUME_NAME="jenkins_home"    # ← CHANGE THIS to a custom volume name if needed
CONTAINER_NAME="jenkins"      # ← CHANGE THIS if you run multiple Jenkins instances
# ────────────────────────────────────────────────────

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   Jenkins — Run as Docker Container  ║"
echo "╚══════════════════════════════════════╝"
echo ""

echo "▶ Step 1/5 — Checking Docker is running..."
docker info > /dev/null 2>&1 || { echo "  ❌ Docker not running. Start it: sudo systemctl start docker"; exit 1; }
echo "  ✅ Docker is running"

echo ""
echo "▶ Step 2/5 — Removing old container (if any)..."
docker rm -f ${CONTAINER_NAME} 2>/dev/null && echo "  ✅ Old container removed" || echo "  ℹ️  No old container found"

echo ""
echo "▶ Step 3/5 — Pulling latest Jenkins image..."
docker pull ${JENKINS_IMAGE}
echo "  ✅ Image ready"

echo ""
echo "▶ Step 4/5 — Starting Jenkins container..."
docker run -d \
  --name ${CONTAINER_NAME} \
  --restart unless-stopped \
  -p ${JENKINS_HTTP_PORT}:8080 \
  -p ${JENKINS_AGENT_PORT}:50000 \
  -v ${VOLUME_NAME}:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  ${JENKINS_IMAGE}

echo "  ✅ Container started"

echo ""
echo "▶ Step 5/5 — Waiting for Jenkins to start (30s)..."
sleep 30
docker ps --filter "name=${CONTAINER_NAME}" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "▶ Getting initial admin password..."
ADMIN_PASS=$(docker exec ${CONTAINER_NAME} \
  cat /var/jenkins_home/secrets/initialAdminPassword 2>/dev/null \
  || echo "NOT READY YET — wait 30s more and run:")
echo "  docker exec ${CONTAINER_NAME} cat /var/jenkins_home/secrets/initialAdminPassword"

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║  ✅  JENKINS CONTAINER IS RUNNING                    ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║  URL      : http://$(hostname -I | awk '{print $1}'):${JENKINS_HTTP_PORT}              ║"
echo "║  Password : ${ADMIN_PASS}    ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║  USEFUL COMMANDS:                                    ║"
echo "║  View logs  : docker logs -f ${CONTAINER_NAME}               ║"
echo "║  Stop       : docker stop ${CONTAINER_NAME}                  ║"
echo "║  Start again: docker start ${CONTAINER_NAME}                 ║"
echo "║  Shell into : docker exec -it ${CONTAINER_NAME} bash         ║"
echo "╚══════════════════════════════════════════════════════╝"
