#!/bin/bash
# =====================================================
#  install-sonarqube-on-jenkins-host.sh
#  Installs SonarQube Community Edition on Ubuntu
#  as a background systemd service.
#
#  HOW TO RUN:
#    sudo bash install-sonarqube-on-jenkins-host.sh
#
#  WHAT TO CHANGE:
#    See CONFIG section below — especially SONAR_VERSION
# =====================================================

# ── ⚙️  CONFIG  (change these if needed) ────────────
SONAR_VERSION="10.4.0.87286"  # ← CHANGE THIS to latest version from:
                               #   https://www.sonarsource.com/products/sonarqube/downloads/
SONAR_PORT="9000"              # ← CHANGE THIS if port 9000 is already in use
INSTALL_DIR="/opt/sonarqube"   # ← CHANGE THIS to install in a different folder
# ────────────────────────────────────────────────────

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   SonarQube — Install on Jenkins     ║"
echo "║   Host (Ubuntu)                      ║"
echo "╚══════════════════════════════════════╝"
echo ""

echo "▶ Step 1/8 — Installing Java 17..."
sudo apt-get update -y -q
sudo apt-get install -y -q openjdk-17-jdk unzip wget
echo "  ✅ Java: $(java -version 2>&1 | head -1)"

echo ""
echo "▶ Step 2/8 — Setting kernel parameters for Elasticsearch..."
# SonarQube runs Elasticsearch internally — it needs this
sudo sysctl -w vm.max_map_count=262144
if ! grep -q "vm.max_map_count" /etc/sysctl.conf; then
  echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf
fi
echo "  ✅ vm.max_map_count=262144 set"

echo ""
echo "▶ Step 3/8 — Creating 'sonar' system user..."
sudo useradd --system --no-create-home --shell /bin/false sonar 2>/dev/null \
  || echo "  ℹ️  sonar user already exists"
echo "  ✅ sonar user ready"

echo ""
echo "▶ Step 4/8 — Downloading SonarQube ${SONAR_VERSION}..."
cd /tmp
wget -q --show-progress \
  "https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-${SONAR_VERSION}.zip" \
  -O sonarqube.zip
echo "  ✅ Download complete"

echo ""
echo "▶ Step 5/8 — Extracting to ${INSTALL_DIR}..."
sudo rm -rf ${INSTALL_DIR}
sudo unzip -q /tmp/sonarqube.zip -d /opt
sudo mv /opt/sonarqube-${SONAR_VERSION} ${INSTALL_DIR}
sudo chown -R sonar:sonar ${INSTALL_DIR}
rm /tmp/sonarqube.zip
echo "  ✅ Files ready at ${INSTALL_DIR}"

echo ""
echo "▶ Step 6/8 — Creating systemd service..."
sudo tee /etc/systemd/system/sonarqube.service > /dev/null <<UNIT
[Unit]
Description=SonarQube
After=network.target

[Service]
Type=forking
ExecStart=${INSTALL_DIR}/bin/linux-x86-64/sonar.sh start
ExecStop=${INSTALL_DIR}/bin/linux-x86-64/sonar.sh stop
User=sonar
Group=sonar
Restart=on-failure
LimitNOFILE=65536
LimitNPROC=4096

[Install]
WantedBy=multi-user.target
UNIT
echo "  ✅ systemd service created"

echo ""
echo "▶ Step 7/8 — Starting SonarQube..."
sudo systemctl daemon-reload
sudo systemctl enable sonarqube
sudo systemctl start sonarqube
echo "  ⏳ Waiting 40 seconds for SonarQube to boot..."
sleep 40
sudo systemctl is-active sonarqube \
  && echo "  ✅ SonarQube is running" \
  || echo "  ⚠️  Still starting — check: sudo journalctl -u sonarqube -n 30"

echo ""
echo "▶ Step 8/8 — Opening firewall port ${SONAR_PORT}..."
sudo ufw allow ${SONAR_PORT}/tcp 2>/dev/null || true
echo "  ✅ Port ${SONAR_PORT} open"

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║  ✅  SONARQUBE IS READY                              ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║  URL      : http://$(hostname -I | awk '{print $1}'):${SONAR_PORT}              ║"
echo "║  Username : admin                                    ║"
echo "║  Password : admin  ← CHANGE THIS on first login!    ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║  JENKINS PLUGIN SETUP:                               ║"
echo "║  Manage Jenkins → Plugins → Available                ║"
echo "║  → Search: SonarQube Scanner → Install               ║"
echo "║                                                      ║"
echo "║  Then: Manage Jenkins → System → SonarQube Servers   ║"
echo "║  → Name: SonarQube                                   ║"
echo "║  → URL: http://localhost:${SONAR_PORT}                        ║"
echo "╚══════════════════════════════════════════════════════╝"
