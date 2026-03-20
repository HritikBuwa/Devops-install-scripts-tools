# 🔑 05 — usermod & Docker Socket Fix

## 📌 What This Folder Solves

**The problem:** Jenkins pipelines fail with `permission denied` when running Docker commands.

**The cause:** Jenkins runs as the `jenkins` OS user, which by default has no permission to talk to Docker.

**The fix:** These two scripts solve it.

---

## 📋 Two Scripts — Run Both

| Script | What it fixes |
|--------|--------------|
| `fix-usermod.sh` | Adds `jenkins` user to the `docker` group |
| `fix-docker-socket.sh` | Fixes `/var/run/docker.sock` file permissions |

> ✅ Run `fix-usermod.sh` first, then `fix-docker-socket.sh`.

---

## Script 1 — fix-usermod.sh

### 🔧 What to Change

```bash
JENKINS_USER="jenkins"   # ← Change ONLY if Jenkins runs as a different OS user
                         #   Check with: ps aux | grep jenkins
                         #   Usually you don't need to change this
```

### ▶️ How to Run

```bash
sudo bash scripts/fix-usermod.sh
```

### 📋 What It Does

| Step | Action |
|------|--------|
| 1 | Checks `jenkins` user exists |
| 2 | Checks `docker` group exists |
| 3 | Runs `usermod -aG docker jenkins` |
| 4 | Restarts Jenkins to apply the change |

### ✅ Test

```bash
sudo -u jenkins docker ps
# Should show a table (even if empty) — NOT a permission error
```

---

## Script 2 — fix-docker-socket.sh

### 🔧 What to Change

```bash
JENKINS_USER="jenkins"   # ← Same as above — only change if needed
```

### ▶️ How to Run

```bash
sudo bash scripts/fix-docker-socket.sh
```

### 📋 What It Does

| Step | Action |
|------|--------|
| 1 | Checks `/var/run/docker.sock` exists |
| 2 | Sets ownership to `root:docker` and permissions to `660` |
| 3 | Adds `jenkins` to `docker` group (same as fix-usermod) |
| 4 | Restarts Jenkins |

---

## 🐳 Special Case — Jenkins Running as a Docker Container

If Jenkins itself runs inside Docker, socket group permissions won't help.
Instead, **mount the socket** when starting the container:

```bash
docker run -d \
  --name jenkins \
  -p 8080:8080 \
  -p 50000:50000 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v jenkins_home:/var/jenkins_home \
  jenkins/jenkins:lts
```

The line `-v /var/run/docker.sock:/var/run/docker.sock` gives the Jenkins container access to Docker on the host.

---

## 💡 Explained Simply

```
Without fix:
  Jenkins (jenkins user) → asks Docker → DENIED ❌

After fix:
  Jenkins (jenkins user) → is in docker group → ALLOWED ✅
                        → can read docker.sock → ALLOWED ✅
```

---

## ❓ Troubleshooting

| Problem | Fix |
|---------|-----|
| Still getting permission denied | Log out and back in (or reboot) after running usermod |
| `docker` group doesn't exist | Install Docker first: `02-docker/` |
| `jenkins` user doesn't exist | Install Jenkins first: `01-jenkins/` |
