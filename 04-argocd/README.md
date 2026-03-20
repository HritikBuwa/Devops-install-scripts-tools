# 🔄 04 — ArgoCD Installation

## 📌 Two Scripts — Pick One

| Script | Use When |
|--------|----------|
| `install-argocd-cli-on-jenkins-host.sh` | Jenkins is on a VM and needs to **trigger** ArgoCD deployments |
| `install-argocd-in-kubernetes.sh` | You want to **run the ArgoCD server** inside Kubernetes |

> 💡 Most teams do **both**: run the ArgoCD server in Kubernetes AND install the CLI on Jenkins.

---

## Script 1 — ArgoCD CLI on Jenkins Host

### 🔧 What to Change

Open `scripts/install-argocd-cli-on-jenkins-host.sh`:

```bash
ARGOCD_SERVER="argocd.example.com"  # ← CHANGE THIS — required!
                                    #   Put your ArgoCD server IP or domain here
                                    #   Examples:
                                    #     "192.168.1.100:8080"
                                    #     "argocd.mycompany.com"
```

### ▶️ How to Run

```bash
sudo bash scripts/install-argocd-cli-on-jenkins-host.sh
```

### 📋 What It Does

| Step | Action |
|------|--------|
| 1 | Gets the latest ArgoCD version from GitHub |
| 2 | Downloads `argocd-linux-amd64` binary |
| 3 | Installs it to `/usr/local/bin/argocd` |
| 4 | Prints sample Jenkinsfile stage to copy |

### 🔑 Setting Up Jenkins Credentials

After running the script:

1. Go to **ArgoCD UI → Settings → Accounts → Generate Token**
2. Copy the token
3. In Jenkins: **Manage Jenkins → Credentials → Global → Add**
   - Kind: `Secret text`
   - Secret: *(paste token)*
   - ID: `argocd-token`

### 📄 Sample Jenkinsfile Stage

```groovy
stage('Deploy with ArgoCD') {
  steps {
    withCredentials([string(credentialsId: 'argocd-token', variable: 'ARGOCD_TOKEN')]) {
      sh """
        argocd login YOUR_ARGOCD_SERVER \
          --auth-token \$ARGOCD_TOKEN \
          --insecure

        argocd app sync my-app --force
        argocd app wait my-app --health --timeout 120
      """
    }
  }
}
```

---

## Script 2 — ArgoCD Server on Kubernetes

### 🔧 What to Change

Open `scripts/install-argocd-in-kubernetes.sh`:

```bash
NAMESPACE="argocd"           # ← Change if you want a different name (optional)

EXPOSE_TYPE="port-forward"   # ← CHANGE THIS based on your cluster type:
                             #
                             #   "port-forward"  → safest, local access only
                             #                    Use for: testing, local clusters
                             #
                             #   "loadbalancer"  → gets a public IP automatically
                             #                    Use for: AWS EKS, GKE, AKS
                             #
                             #   "nodeport"      → access via server IP + port number
                             #                    Use for: bare-metal, on-prem
```

### ▶️ How to Run

```bash
bash scripts/install-argocd-in-kubernetes.sh
```

### 📋 What It Does

| Step | Action |
|------|--------|
| 1 | Checks kubectl is connected |
| 2 | Creates the `argocd` namespace |
| 3 | Applies the official ArgoCD install manifest |
| 4 | Waits for all pods to be `Available` |
| 5 | Exposes the server (based on your `EXPOSE_TYPE`) |
| 6 | Installs ArgoCD CLI |
| 7 | Retrieves and prints the initial admin password |

---

## 🛠️ Useful Commands

```bash
# Start port-forward to access ArgoCD UI
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Get initial password
kubectl get secret argocd-initial-admin-secret -n argocd \
  -o jsonpath='{.data.password}' | base64 -d

# List all ArgoCD apps
argocd app list

# Sync an app
argocd app sync my-app

# Check app health
argocd app get my-app

# Delete ArgoCD from cluster
kubectl delete namespace argocd
```

---

## ❓ Troubleshooting

| Problem | Fix |
|---------|-----|
| Pods stuck in Pending | Check node resources: `kubectl describe pod -n argocd` |
| Can't login via CLI | Make sure port-forward is running in another terminal |
| Token auth fails | Regenerate token in ArgoCD UI → Settings → Accounts |
