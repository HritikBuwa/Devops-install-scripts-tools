# 🐳 02 — Docker Installation

## 📌 Two Scripts — Pick One

| Script | Use When |
|--------|----------|
| `install-docker-on-jenkins-host.sh` | Jenkins runs on an **Ubuntu VM / server** |
| `install-docker-in-kubernetes.sh` | Jenkins runs **inside a Kubernetes cluster** |

---

## Script 1 — Docker on Jenkins Host (Ubuntu)

### 🔧 What to Change

Open `scripts/install-docker-on-jenkins-host.sh`, find this line:

```bash
JENKINS_USER="jenkins"   # ← Only change if Jenkins runs as a different OS user
                         #   Default is fine for most setups
```

> ✅ 99% of the time you don't need to change anything.

### ▶️ How to Run

```bash
sudo bash scripts/install-docker-on-jenkins-host.sh
```

### 📋 What It Does (step by step)

| Step | Action |
|------|--------|
| 1 | Removes old Docker versions (prevents conflicts) |
| 2 | Installs `curl`, `gnupg`, `lsb-release` |
| 3 | Adds Docker's official GPG signing key |
| 4 | Adds the Docker apt repository |
| 5 | Installs `docker-ce`, `docker-ce-cli`, `containerd.io` |
| 6 | Enables + starts Docker service |
| 7 | Adds `jenkins` user to `docker` group (so Jenkins can use Docker) |

### ✅ Test After Install

```bash
docker run hello-world
sudo -u jenkins docker ps
```

---

## Script 2 — Docker-in-Docker on Kubernetes

### 🔧 What to Change

Open `scripts/install-docker-in-kubernetes.sh`, find these lines:

```bash
NAMESPACE="docker-dind"  # ← Change to any name you want for the namespace
REPLICAS="1"             # ← Change to "2" for high availability
```

> ✅ Defaults work fine for most setups.

### ▶️ How to Run

```bash
bash scripts/install-docker-in-kubernetes.sh
```

### 📋 What It Does (step by step)

| Step | Action |
|------|--------|
| 1 | Checks your `kubectl` can connect to the cluster |
| 2 | Creates the namespace |
| 3 | Deploys `docker:24-dind` container with `privileged: true` |
| 4 | Creates a `ClusterIP` service on port `2375` |
| 5 | Waits until the pod is Running |

### ✅ Use Docker from other pods

Add this environment variable to any pod that needs Docker:

```yaml
env:
- name: DOCKER_HOST
  value: tcp://docker-dind.docker-dind.svc.cluster.local:2375
```

---

## 🛠️ Useful Commands

```bash
# Check Docker is running
sudo systemctl status docker

# See all running containers
docker ps

# Check DinD pod in Kubernetes
kubectl get pods -n docker-dind
```
