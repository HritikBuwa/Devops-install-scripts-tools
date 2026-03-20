# ⚙️ 01 — Jenkins Installation

## 📌 What This Does
Installs **Jenkins LTS** on a fresh Ubuntu 20.04 / 22.04 server.

---

## 🔧 What You Need to Change

Open `scripts/install-jenkins.sh` and look for these 2 lines at the top:

```bash
JAVA_VERSION="17"    # ← Change to "11" only if your project needs Java 11
JENKINS_PORT="8080"  # ← Change to another port if 8080 is already in use
```

> ✅ If you are unsure — **leave both as-is**. The defaults work for most cases.

---

## ▶️ How to Run

```bash
# On your Ubuntu server:
sudo bash scripts/install-jenkins.sh
```

---

## 📋 Step-by-Step (what the script does)

| Step | Action |
|------|--------|
| 1 | Installs Java 17 (Jenkins requires Java) |
| 2 | Downloads the Jenkins GPG key (for security) |
| 3 | Adds the Jenkins apt repository |
| 4 | Installs Jenkins via apt |
| 5 | Enables Jenkins to start on boot + starts it |
| 6 | Prints the one-time admin password |

---

## 🌐 After Install

1. Open your browser → `http://YOUR_SERVER_IP:8080`
2. Paste the password the script printed
3. Click **Install suggested plugins**
4. Create your admin account

---

## 🛠️ Useful Commands

```bash
# Check if Jenkins is running
sudo systemctl status jenkins

# Restart Jenkins
sudo systemctl restart jenkins

# View Jenkins logs (useful for debugging)
sudo journalctl -u jenkins -f

# Get password again if you missed it
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

---

## ❓ Troubleshooting

| Problem | Fix |
|---------|-----|
| Port 8080 already in use | Change `JENKINS_PORT` in the script |
| Jenkins not starting | Run `sudo journalctl -u jenkins -n 50` |
| Can't reach the URL | Check firewall: `sudo ufw allow 8080` |
