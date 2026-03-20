#!/bin/bash
# =====================================================
#  fix-usermod.sh
#  Adds the jenkins user to the docker group so
#  Jenkins pipelines can run Docker commands.
#
#  HOW TO RUN:
#    sudo bash fix-usermod.sh
#
#  WHAT TO CHANGE:
#    JENKINS_USER — only if Jenkins runs as a different user
# =====================================================

# ── ⚙️  CONFIG  (change if needed) ──────────────────
JENKINS_USER="jenkins"   # ← CHANGE THIS only if your Jenkins runs as a different user
                         #   Check with: ps aux | grep jenkins
# ────────────────────────────────────────────────────

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   usermod — Jenkins + Docker Fix     ║"
echo "╚══════════════════════════════════════╝"
echo ""
echo "  📌 What this does:"
echo "     Adds '${JENKINS_USER}' to the 'docker' group"
echo "     so Jenkins pipelines can run Docker commands"
echo "     without needing sudo."
echo ""

echo "▶ Step 1/4 — Checking '${JENKINS_USER}' user exists..."
if ! id "${JENKINS_USER}" &>/dev/null; then
  echo "  ❌ User '${JENKINS_USER}' not found."
  echo "     Install Jenkins first: 01-jenkins/scripts/install-jenkins.sh"
  exit 1
fi
echo "  ✅ Found: $(id ${JENKINS_USER})"

echo ""
echo "▶ Step 2/4 — Checking docker group exists..."
if ! getent group docker &>/dev/null; then
  echo "  ❌ 'docker' group not found."
  echo "     Install Docker first: 02-docker/scripts/install-docker-on-jenkins-host.sh"
  exit 1
fi
echo "  ✅ docker group exists"

echo ""
echo "▶ Step 3/4 — Running: usermod -aG docker ${JENKINS_USER}..."
sudo usermod -aG docker ${JENKINS_USER}
echo "  ✅ Done. Groups now: $(groups ${JENKINS_USER})"

echo ""
echo "▶ Step 4/4 — Restarting Jenkins to apply changes..."
sudo systemctl restart jenkins
sleep 3
sudo systemctl is-active jenkins && echo "  ✅ Jenkins restarted" || echo "  ❌ Jenkins restart failed"

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║  ✅  USERMOD COMPLETE                        ║"
echo "╠══════════════════════════════════════════════╣"
echo "║  Test it:                                    ║"
echo "║    sudo -u ${JENKINS_USER} docker ps                  ║"
echo "║                                              ║"
echo "║  Expected: a table of containers (even empty)║"
echo "║  Error = not fixed yet, re-login or reboot   ║"
echo "╚══════════════════════════════════════════════╝"
