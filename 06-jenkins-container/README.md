# 🐳 06 — Jenkins as a Docker Container

## 📌 Why Run Jenkins in a Container?

| | Jenkins on OS | Jenkins in Docker |
|--|--------------|------------------|
| Install | Many steps | One command |
| Upgrade | Manual | Change image tag |
| Backup | Tricky | Copy volume |
| Remove | Complex | `docker rm` |
| Portable | No | Yes |

> ✅ Use this if Docker is already installed on your server.

---

## 🔧 What to Change

Open `scripts/run-jenkins-as-container.sh` and find the CONFIG block:

```bash
JENKINS_HTTP_PORT="8080"   # ← Change if port 8080 is already in use

JENKINS_AGENT_PORT="50000" # ← Change if port 50000 is already in use

JENKINS_IMAGE="jenkins/jenkins:lts"
                           # ← "lts" always gets latest stable
                           #   To pin a version use: "jenkins/jenkins:2.440.1-lts"

VOLUME_NAME="jenkins_home" # ← Change if you want a custom name for where
                           #   Jenkins data is stored

CONTAINER_NAME="jenkins"   # ← Change if you need two Jenkins instances
```

> ✅ Default values work for most people — only change what you need.

---

## ▶️ How to Run

```bash
# Docker must be installed first (see 02-docker folder)
bash scripts/run-jenkins-as-container.sh
```

---

## 📋 What It Does (step by step)

| Step | Action |
|------|--------|
| 1 | Checks Docker is running |
| 2 | Removes old `jenkins` container if it exists |
| 3 | Pulls the latest Jenkins LTS image |
| 4 | Starts the container with volume + socket mount |
| 5 | Waits and prints the initial admin password |

---

## 🔌 Key Docker Flags Explained

```bash
-v jenkins_home:/var/jenkins_home
# Stores all Jenkins data (jobs, plugins, config) in a named volume
# Your data survives even if the container is deleted

-v /var/run/docker.sock:/var/run/docker.sock
# Gives Jenkins inside the container access to Docker on the host
# This is how Jenkins can build Docker images in your pipelines

--restart unless-stopped
# Container automatically restarts if the server reboots
```

---

## 🛠️ Useful Commands

```bash
# See if Jenkins is running
docker ps

# View Jenkins logs (live)
docker logs -f jenkins

# Stop Jenkins
docker stop jenkins

# Start Jenkins again
docker start jenkins

# Get admin password
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword

# Open a shell inside Jenkins
docker exec -it jenkins bash

# Update Jenkins to latest LTS
docker stop jenkins
docker rm jenkins
docker pull jenkins/jenkins:lts
bash scripts/run-jenkins-as-container.sh
# Your data is safe — it's in the volume
```

---

## ❓ Troubleshooting

| Problem | Fix |
|---------|-----|
| Port already in use | Change `JENKINS_HTTP_PORT` in the script |
| Container exits immediately | Check logs: `docker logs jenkins` |
| Can't build Docker images in pipelines | The socket mount handles this — check: `docker exec jenkins ls -la /var/run/docker.sock` |
| Data lost after `docker rm` | Data is in volume `jenkins_home` — safe as long as you don't run `docker volume rm jenkins_home` |
