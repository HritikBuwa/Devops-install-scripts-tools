# 🚀 DevOps Install Scripts

> One script per job. Every script has a **CONFIG block at the top** — that's the only part you need to change.
> Step-by-step READMEs in every folder.

---

## 📁 Folder Guide

| # | Folder | What's inside |
|---|--------|--------------|
| 01 | `01-jenkins/` | Install Jenkins on Ubuntu |
| 02 | `02-docker/` | Install Docker on Jenkins host OR Kubernetes |
| 03 | `03-sonarqube/` | Install SonarQube on Jenkins host OR Kubernetes |
| 04 | `04-argocd/` | Install ArgoCD CLI (Jenkins) OR full server (Kubernetes) |
| 05 | `05-usermod-and-socket/` | Fix permissions so Jenkins can run Docker |
| 06 | `06-jenkins-container/` | Run Jenkins itself as a Docker container |
| 07 | `07-jenkinsfile-examples/` | Ready-made pipeline scripts to copy into your repo |
| 08 | `08-uninstall/` | Clean removal of each tool |
| 09 | `09-troubleshooting/` | Fix for the most common errors |

---

## ⚡ Quick Start

```bash
# 1. Clone the repo
git clone https://github.com/YOUR_USERNAME/devops-install-scripts.git
cd devops-install-scripts

# 2. Go to the folder you need
cd 01-jenkins

# 3. Read the README.md inside that folder — it tells you exactly what to change

# 4. Open the script, update the CONFIG block at the top

# 5. Run it
sudo bash scripts/install-jenkins.sh
```

---

## 🗺️ Recommended Setup Order (fresh Ubuntu server)

```
1. sudo bash 01-jenkins/scripts/install-jenkins.sh
   → Installs Jenkins

2. sudo bash 02-docker/scripts/install-docker-on-jenkins-host.sh
   → Installs Docker

3. sudo bash 05-usermod-and-socket/scripts/fix-usermod.sh
   → Lets Jenkins use Docker

4. sudo bash 05-usermod-and-socket/scripts/fix-docker-socket.sh
   → Fixes docker.sock permissions

5. sudo bash 03-sonarqube/scripts/install-sonarqube-on-jenkins-host.sh
   → Installs SonarQube

6. bash 04-argocd/scripts/install-argocd-in-kubernetes.sh
   → Installs ArgoCD on your cluster

7. sudo bash 04-argocd/scripts/install-argocd-cli-on-jenkins-host.sh
   → Installs ArgoCD CLI on Jenkins server

8. Copy a pipeline from 07-jenkinsfile-examples/ into your app repo
```

---

## 📜 All Scripts at a Glance

| Script | Platform | Run with |
|--------|----------|----------|
| `01-jenkins/scripts/install-jenkins.sh` | Ubuntu host | `sudo bash` |
| `02-docker/scripts/install-docker-on-jenkins-host.sh` | Ubuntu host | `sudo bash` |
| `02-docker/scripts/install-docker-in-kubernetes.sh` | Kubernetes | `bash` |
| `03-sonarqube/scripts/install-sonarqube-on-jenkins-host.sh` | Ubuntu host | `sudo bash` |
| `03-sonarqube/scripts/install-sonarqube-in-kubernetes.sh` | Kubernetes | `bash` |
| `04-argocd/scripts/install-argocd-cli-on-jenkins-host.sh` | Ubuntu host | `sudo bash` |
| `04-argocd/scripts/install-argocd-in-kubernetes.sh` | Kubernetes | `bash` |
| `05-usermod-and-socket/scripts/fix-usermod.sh` | Ubuntu host | `sudo bash` |
| `05-usermod-and-socket/scripts/fix-docker-socket.sh` | Ubuntu host | `sudo bash` |
| `06-jenkins-container/scripts/run-jenkins-as-container.sh` | Ubuntu host | `bash` |
| `08-uninstall/scripts/uninstall-jenkins.sh` | Ubuntu host | `sudo bash` |
| `08-uninstall/scripts/uninstall-docker.sh` | Ubuntu host | `sudo bash` |
| `08-uninstall/scripts/uninstall-sonarqube.sh` | Ubuntu host | `sudo bash` |
| `08-uninstall/scripts/uninstall-argocd.sh` | Ubuntu/K8s | `bash` |

---

## ✅ Requirements

- **Host scripts** → Ubuntu 20.04 or 22.04 with `sudo` access
- **Kubernetes scripts** → `kubectl` connected to your cluster + `helm` installed
- **Jenkins container** → Docker installed first (see `02-docker`)

---

## 🆘 Something not working?

Check `09-troubleshooting/README.md` — it covers the most common errors for every tool.
