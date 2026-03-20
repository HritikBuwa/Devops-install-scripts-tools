# 🩺 09 — Troubleshooting Guide

Quick fixes for the most common problems.

---

## Jenkins

### ❌ Can't open Jenkins in browser

```bash
# 1. Check if Jenkins is running
sudo systemctl status jenkins

# 2. Check which port Jenkins is on
sudo ss -tlnp | grep java

# 3. Open the port in firewall
sudo ufw allow 8080

# 4. Check server IP
hostname -I
```

### ❌ Forgot the admin password

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

### ❌ Jenkins won't start

```bash
# See the last 50 lines of logs
sudo journalctl -u jenkins -n 50

# Common cause: Java not installed
java -version

# Common cause: port conflict
sudo ss -tlnp | grep 8080
```

### ❌ Plugin install fails / Jenkins is slow

```bash
# Restart Jenkins
sudo systemctl restart jenkins

# Check disk space (Jenkins needs free space)
df -h
```

---

## Docker

### ❌ `permission denied` when running docker commands

```bash
# Fix: add your user to docker group
sudo usermod -aG docker $USER

# For Jenkins user specifically
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins

# Apply immediately (without logout)
newgrp docker
```

### ❌ Docker daemon not running

```bash
sudo systemctl start docker
sudo systemctl status docker
```

### ❌ `Cannot connect to Docker daemon`

```bash
# Check socket exists
ls -la /var/run/docker.sock

# Fix permissions
sudo chown root:docker /var/run/docker.sock
sudo chmod 660 /var/run/docker.sock
```

### ❌ Out of disk space (Docker images filling up)

```bash
# See what's taking space
docker system df

# Remove unused images, containers, volumes
docker system prune -a

# Remove specific image
docker rmi IMAGE_NAME:TAG
```

---

## SonarQube

### ❌ SonarQube won't start

```bash
# Check logs
sudo journalctl -u sonarqube -n 50

# Most common fix — Elasticsearch needs this
sudo sysctl -w vm.max_map_count=262144

# Make it permanent
echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf
```

### ❌ Can't reach SonarQube on port 9000

```bash
# Check if it's running
sudo systemctl status sonarqube

# Open firewall
sudo ufw allow 9000

# Check port
sudo ss -tlnp | grep 9000
```

### ❌ Quality gate always fails

```bash
# 1. Log into SonarQube UI (http://SERVER:9000)
# 2. Go to: Quality Gates → your gate → check the conditions
# 3. Look at the Issues tab for your project
# 4. Fix the code issues or adjust the quality gate thresholds
```

### ❌ Jenkins can't connect to SonarQube

```bash
# 1. Check the URL in Jenkins → System → SonarQube Servers
#    It should be: http://localhost:9000  (if same server)
#    or: http://SONAR_IP:9000  (if different server)

# 2. Generate a new token in SonarQube:
#    My Account → Security → Generate Token

# 3. Update the token in Jenkins Credentials
```

---

## ArgoCD

### ❌ Can't login to ArgoCD

```bash
# Start port-forward (in a separate terminal)
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Get the password
kubectl get secret argocd-initial-admin-secret -n argocd \
  -o jsonpath='{.data.password}' | base64 -d

# Login
argocd login localhost:8080 --username admin --password YOUR_PASSWORD --insecure
```

### ❌ ArgoCD pods not starting

```bash
# Check pod status
kubectl get pods -n argocd

# Check pod events
kubectl describe pod -n argocd POD_NAME

# Check logs
kubectl logs -n argocd POD_NAME
```

### ❌ App stuck in `Progressing` or `Degraded`

```bash
# Get app details
argocd app get my-app

# Force sync
argocd app sync my-app --force

# Check Kubernetes events
kubectl get events -n YOUR_APP_NAMESPACE --sort-by='.lastTimestamp'
```

### ❌ ArgoCD CLI `command not found`

```bash
# Install the CLI
sudo bash 04-argocd/scripts/install-argocd-cli-on-jenkins-host.sh

# Or manual quick install
VERSION=$(curl -s https://api.github.com/repos/argoproj/argo-cd/releases/latest | grep tag_name | cut -d'"' -f4)
sudo curl -sSL -o /usr/local/bin/argocd \
  https://github.com/argoproj/argo-cd/releases/download/${VERSION}/argocd-linux-amd64
sudo chmod +x /usr/local/bin/argocd
```

---

## Kubernetes

### ❌ `kubectl` not connected

```bash
# Check config
kubectl config current-context
kubectl cluster-info

# If using a cloud cluster — re-run the login command:
# AWS EKS:  aws eks update-kubeconfig --name CLUSTER --region REGION
# GKE:      gcloud container clusters get-credentials CLUSTER --zone ZONE
# AKS:      az aks get-credentials --resource-group RG --name CLUSTER
```

### ❌ Pod stuck in `Pending`

```bash
# See why
kubectl describe pod POD_NAME -n NAMESPACE

# Common causes:
# - Not enough CPU/memory on nodes
# - PersistentVolumeClaim not bound
# - Image pull failing (wrong image name or private registry)
```

### ❌ `helm: command not found`

```bash
curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
helm version
```
