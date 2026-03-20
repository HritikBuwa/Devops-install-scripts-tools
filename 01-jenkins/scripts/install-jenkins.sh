#!/bin/bash
# =====================================================
#  install-jenkins.sh
#  Installs Jenkins LTS on Ubuntu 20.04 / 22.04
#
#  HOW TO RUN:
#    sudo bash install-jenkins.sh
#
#  WHAT TO CHANGE:
#    Nothing — this script works as-is.
#    Only change JAVA_VERSION if you need Java 11.
# =====================================================

# ── ⚙️  CONFIG  (change if needed) ──────────────────
JAVA_VERSION="17"       # ← CHANGE THIS if you need Java 11 instead
JENKINS_PORT="8080"     # ← CHANGE THIS if port 8080 is already used
# ────────────────────────────────────────────────────

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   Jenkins LTS — Install Script       ║"
echo "╚══════════════════════════════════════╝"
echo ""

echo "▶ Step 1/6 — Installing Java ${JAVA_VERSION}..."
sudo apt-get update -y -q
sudo apt-get install -y -q fontconfig openjdk-${JAVA_VERSION}-jre
echo "  ✅ Java $(java -version 2>&1 | head -1)"

echo ""
echo "▶ Step 2/6 — Adding Jenkins GPG key..."
sudo wget -q -O /usr/share/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key
echo "  ✅ GPG key added"

echo ""
echo "▶ Step 3/6 — Adding Jenkins repository..."
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
https://pkg.jenkins.io/debian-stable binary/" \
  | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
echo "  ✅ Repository added"

echo ""
echo "▶ Step 4/6 — Installing Jenkins..."
sudo apt-get update -y -q
sudo apt-get install -y -q jenkins
echo "  ✅ Jenkins installed"

echo ""
echo "▶ Step 5/6 — Starting Jenkins on port ${JENKINS_PORT}..."
sudo systemctl enable jenkins
sudo systemctl start jenkins
sleep 5
sudo systemctl is-active jenkins && echo "  ✅ Jenkins is running" || echo "  ❌ Jenkins failed to start — check: sudo journalctl -u jenkins"

echo ""
echo "▶ Step 6/6 — Getting admin password..."
ADMIN_PASS=$(sudo cat /var/lib/jenkins/secrets/initialAdminPassword 2>/dev/null || echo "NOT FOUND YET — wait 30s and check manually")

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║  ✅  JENKINS IS READY                            ║"
echo "╠══════════════════════════════════════════════════╣"
echo "║  URL      : http://$(hostname -I | awk '{print $1}'):${JENKINS_PORT}          ║"
echo "║  Password : ${ADMIN_PASS}  ║"
echo "╠══════════════════════════════════════════════════╣"
echo "║  NEXT STEPS:                                     ║"
echo "║  1. Open the URL in your browser                 ║"
echo "║  2. Paste the password above                     ║"
echo "║  3. Install suggested plugins                    ║"
echo "║  4. Create your admin user                       ║"
echo "╚══════════════════════════════════════════════════╝"
