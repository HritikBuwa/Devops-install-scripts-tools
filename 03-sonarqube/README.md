# 🔍 03 — SonarQube Installation

## 📌 Two Scripts — Pick One

| Script | Use When |
|--------|----------|
| `install-sonarqube-on-jenkins-host.sh` | Jenkins runs on an **Ubuntu VM / server** |
| `install-sonarqube-in-kubernetes.sh` | You want SonarQube **inside Kubernetes** |

---

## Script 1 — SonarQube on Jenkins Host (Ubuntu)

### 🔧 What to Change

Open `scripts/install-sonarqube-on-jenkins-host.sh` and find the CONFIG block at the top:

```bash
SONAR_VERSION="10.4.0.87286"  # ← Update to latest version if needed
                               #   Find versions at:
                               #   sonarsource.com/products/sonarqube/downloads/

SONAR_PORT="9000"              # ← Change only if port 9000 is taken

INSTALL_DIR="/opt/sonarqube"   # ← Change only if you want a different install path
```

> ✅ Default values work for most people — only change what you need.

### ▶️ How to Run

```bash
sudo bash scripts/install-sonarqube-on-jenkins-host.sh
```

### 📋 What It Does (step by step)

| Step | Action |
|------|--------|
| 1 | Installs Java 17 (SonarQube requires it) |
| 2 | Sets `vm.max_map_count=262144` (Elasticsearch needs this — SonarQube uses it internally) |
| 3 | Creates a `sonar` Linux user (SonarQube must NOT run as root) |
| 4 | Downloads SonarQube zip from official source |
| 5 | Extracts it to `/opt/sonarqube` |
| 6 | Creates a `systemd` service so it starts on reboot |
| 7 | Starts SonarQube and waits for it to boot |
| 8 | Opens firewall port 9000 |

### 🔌 Connect SonarQube to Jenkins

After install, do this in Jenkins UI:

1. **Manage Jenkins → Plugins → Available**
   - Search: `SonarQube Scanner` → Install

2. **Manage Jenkins → System → SonarQube Servers**
   - Click **Add SonarQube**
   - Name: `SonarQube`
   - URL: `http://localhost:9000`
   - Token: Generate one in SonarQube UI → My Account → Security

---

## Script 2 — SonarQube on Kubernetes (Helm)

### 🔧 What to Change

Open `scripts/install-sonarqube-in-kubernetes.sh`:

```bash
NAMESPACE="sonarqube"       # ← Change if you want a different namespace name

STORAGE_SIZE="10Gi"         # ← Increase for production (e.g., "50Gi")
                            #   This is the disk space SonarQube gets

SERVICE_TYPE="LoadBalancer" # ← Change to "NodePort" if:
                            #   - You're on a local/bare-metal cluster
                            #   - Your cluster doesn't support LoadBalancer
```

### ▶️ How to Run

```bash
bash scripts/install-sonarqube-in-kubernetes.sh
```

### 📋 What It Does (step by step)

| Step | Action |
|------|--------|
| 1 | Checks `kubectl` and `helm` are available |
| 2 | Creates the namespace |
| 3 | Adds the official SonarSource Helm chart repo |
| 4 | Installs SonarQube with persistence and resource limits |
| 5 | Waits for the pod to be `Running` |
| 6 | Prints the access URL |

---

## 🛠️ Useful Commands

```bash
# Check SonarQube service (host install)
sudo systemctl status sonarqube

# Check SonarQube logs (host install)
sudo journalctl -u sonarqube -f

# Check pod (Kubernetes install)
kubectl get pods -n sonarqube
kubectl logs -l app=sonarqube -n sonarqube

# Uninstall (Kubernetes)
helm uninstall sonarqube -n sonarqube
```

---

## ❓ Troubleshooting

| Problem | Fix |
|---------|-----|
| SonarQube not starting | Check logs: `sudo journalctl -u sonarqube -n 50` |
| "max virtual memory areas" error | Run: `sudo sysctl -w vm.max_map_count=262144` |
| Can't reach port 9000 | Run: `sudo ufw allow 9000` |
| Kubernetes pod stuck Pending | Check storage: `kubectl get pvc -n sonarqube` |
