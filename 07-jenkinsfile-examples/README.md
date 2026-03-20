# 📄 07 — Jenkinsfile Examples

## 📌 What's Inside

| File | Purpose |
|------|---------|
| `Jenkinsfile.docker-build-push` | Build a Docker image + push to Docker Hub |
| `Jenkinsfile.sonarqube-scan` | Run SonarQube code scan + quality gate check |
| `Jenkinsfile.full-cicd-pipeline` | Full pipeline: SonarQube → Docker build → Push → ArgoCD deploy |

---

## 🔧 How to Use Any of These

### Step 1 — Add the file to your Git repo

Copy the Jenkinsfile you want into the **root** of your application repo:

```
your-app/
├── src/
├── Dockerfile
├── Jenkinsfile          ← paste the contents here (rename to just "Jenkinsfile")
```

---

### Step 2 — Change the values at the top of the file

Every Jenkinsfile has a `CONFIGURE` block at the top. Open the file and fill in your values:

**For `Jenkinsfile.docker-build-push`:**
```groovy
def DOCKER_HUB_USER  = "your-dockerhub-username"  // ← your Docker Hub username
def IMAGE_NAME       = "your-app-name"             // ← what you want to call the image
def CREDENTIAL_ID    = "dockerhub-creds"           // ← must match step 3 below
```

**For `Jenkinsfile.sonarqube-scan`:**
```groovy
def SONAR_SERVER_NAME = "SonarQube"         // ← must match Jenkins → System → SonarQube name
def PROJECT_KEY       = "my-project"        // ← unique ID, no spaces
def PROJECT_NAME      = "My Project"        // ← display name in SonarQube UI
```

**For `Jenkinsfile.full-cicd-pipeline`:**
```groovy
// Change ALL values — Docker Hub, SonarQube, AND ArgoCD settings
def ARGOCD_SERVER = "argocd.example.com"  // ← your ArgoCD server IP or domain
def ARGOCD_APP    = "my-app"              // ← your ArgoCD application name
```

---

### Step 3 — Add credentials in Jenkins

Go to **Manage Jenkins → Credentials → Global → Add Credentials**

**For Docker Hub:**
- Kind: `Username with password`
- Username: your Docker Hub username
- Password: your Docker Hub password or access token
- ID: `dockerhub-creds`  ← must match what's in the Jenkinsfile

**For ArgoCD:**
- Kind: `Secret text`
- Secret: your ArgoCD API token
- ID: `argocd-token`  ← must match what's in the Jenkinsfile

---

### Step 4 — Create a Jenkins Pipeline Job

1. Jenkins dashboard → **New Item**
2. Name your job, select **Pipeline** → OK
3. Scroll to **Pipeline** section
4. Definition: `Pipeline script from SCM`
5. SCM: `Git`
6. Repository URL: your Git repo URL
7. Branch: `*/main` (or `*/master`)
8. Script Path: `Jenkinsfile` (or whichever filename you used)
9. Click **Save**
10. Click **Build Now**

---

## 📋 Pipeline Stages Explained

### Full CI/CD Pipeline flow:

```
Checkout → SonarQube scan → Quality Gate → Build image → Push to Hub → ArgoCD sync → Cleanup
    ↓            ↓               ↓              ↓              ↓              ↓
  Get code   Analyse code   Pass or fail?   docker build   docker push   Deploy to K8s
```

---

## ❓ Common Issues

| Problem | Fix |
|---------|-----|
| `docker: command not found` | Run `05-usermod-and-socket/scripts/fix-usermod.sh` |
| `sonar-scanner: command not found` | Install SonarQube Scanner plugin in Jenkins |
| `argocd: command not found` | Run `04-argocd/scripts/install-argocd-cli-on-jenkins-host.sh` |
| Credentials error | Double-check the credential ID in Jenkinsfile matches the one in Jenkins |
| Quality gate timeout | Increase the `timeout(time: 5)` value or check SonarQube is reachable |
