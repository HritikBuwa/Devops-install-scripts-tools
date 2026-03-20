# 🗑️ 08 — Uninstall Scripts

## ⚠️ Warning

These scripts **permanently delete** all data for the tool.
Back up anything important before running.

---

## Scripts

| Script | What it removes |
|--------|----------------|
| `uninstall-jenkins.sh` | Jenkins service, packages, all job data |
| `uninstall-docker.sh` | Docker, all containers, images, volumes |
| `uninstall-sonarqube.sh` | SonarQube service, files, sonar user |
| `uninstall-argocd.sh` | ArgoCD CLI and/or ArgoCD from Kubernetes |

---

## How to Run

```bash
# Remove Jenkins
sudo bash scripts/uninstall-jenkins.sh

# Remove Docker
sudo bash scripts/uninstall-docker.sh

# Remove SonarQube
sudo bash scripts/uninstall-sonarqube.sh

# Remove ArgoCD (CLI or Kubernetes or both)
bash scripts/uninstall-argocd.sh
```

All scripts ask you to type **YES** before doing anything destructive.

---

## Quick Remove Commands (if you prefer manual)

```bash
# Jenkins
sudo systemctl stop jenkins
sudo apt-get remove --purge jenkins -y
sudo rm -rf /var/lib/jenkins

# Docker
sudo apt-get remove --purge docker-ce docker-ce-cli containerd.io -y
sudo rm -rf /var/lib/docker

# SonarQube
sudo systemctl stop sonarqube
sudo rm -rf /opt/sonarqube

# ArgoCD (Kubernetes)
kubectl delete namespace argocd

# ArgoCD (CLI)
sudo rm -f /usr/local/bin/argocd
```
