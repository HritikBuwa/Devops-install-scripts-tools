#!/bin/bash
# =====================================================
#  install-argocd-cli-on-jenkins-host.sh
#  Installs the ArgoCD CLI tool on the Jenkins server
#  so Jenkins pipelines can trigger deployments.
#
#  HOW TO RUN:
#    sudo bash install-argocd-cli-on-jenkins-host.sh
#
#  WHAT TO CHANGE:
#    See CONFIG — you MUST set your ArgoCD server address
# =====================================================

# ── ⚙️  CONFIG  (change these) ──────────────────────
ARGOCD_SERVER="argocd.example.com"  # ← CHANGE THIS to your ArgoCD server IP or domain
                                    #   Example: "192.168.1.100:8080"
                                    #   Example: "argocd.mycompany.com"
# ────────────────────────────────────────────────────

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   ArgoCD CLI — Install on Jenkins    ║"
echo "╚══════════════════════════════════════╝"
echo ""

echo "▶ Step 1/4 — Detecting latest ArgoCD version..."
ARGOCD_VERSION=$(curl -s \
  https://api.github.com/repos/argoproj/argo-cd/releases/latest \
  | grep '"tag_name"' | cut -d'"' -f4)
echo "  ✅ Will install: ${ARGOCD_VERSION}"

echo ""
echo "▶ Step 2/4 — Downloading ArgoCD CLI binary..."
curl -sSL \
  "https://github.com/argoproj/argo-cd/releases/download/${ARGOCD_VERSION}/argocd-linux-amd64" \
  -o /tmp/argocd
echo "  ✅ Downloaded"

echo ""
echo "▶ Step 3/4 — Installing to /usr/local/bin/argocd..."
sudo install -m 555 /tmp/argocd /usr/local/bin/argocd
rm /tmp/argocd
echo "  ✅ Installed"

echo ""
echo "▶ Step 4/4 — Verifying..."
argocd version --client
echo "  ✅ ArgoCD CLI ready"

echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║  ✅  ARGOCD CLI IS INSTALLED                             ║"
echo "╠══════════════════════════════════════════════════════════╣"
echo "║  NEXT: Add ArgoCD token in Jenkins                       ║"
echo "║  1. Login to ArgoCD UI → Settings → Accounts             ║"
echo "║  2. Generate a token                                     ║"
echo "║  3. In Jenkins UI:                                       ║"
echo "║     Manage Jenkins → Credentials → Global → Add          ║"
echo "║     Kind      : Secret text                              ║"
echo "║     Secret    : <paste your token>                       ║"
echo "║     ID        : argocd-token                             ║"
echo "╠══════════════════════════════════════════════════════════╣"
echo "║  SAMPLE JENKINSFILE STAGE — copy into your pipeline:     ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
cat <<'SAMPLE'
  stage('Deploy with ArgoCD') {
    steps {
      withCredentials([string(credentialsId: 'argocd-token', variable: 'ARGOCD_TOKEN')]) {
        sh """
          argocd login ARGOCD_SERVER \
            --auth-token \$ARGOCD_TOKEN \
            --insecure

          argocd app sync my-app --force
          argocd app wait my-app --health --timeout 120
        """
      }
    }
  }
SAMPLE
echo ""
echo "  Replace  ARGOCD_SERVER  with: ${ARGOCD_SERVER}"
echo "  Replace  my-app         with your ArgoCD application name"
