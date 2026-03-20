#!/bin/bash
# =====================================================
#  install-docker-in-kubernetes.sh
#  Deploys Docker-in-Docker (DinD) as a pod inside
#  your Kubernetes cluster. Useful when your Jenkins
#  agents run inside Kubernetes and need to build
#  Docker images.
#
#  HOW TO RUN:
#    bash install-docker-in-kubernetes.sh
#
#  WHAT TO CHANGE:
#    See CONFIG section below
# =====================================================

# ── ⚙️  CONFIG  (change these if needed) ────────────
NAMESPACE="docker-dind"    # ← CHANGE THIS to your preferred namespace name
REPLICAS="1"               # ← CHANGE THIS to 2 or more for high availability
# ────────────────────────────────────────────────────

set -euo pipefail
echo ""
echo "╔══════════════════════════════════════╗"
echo "║   Docker DinD — Kubernetes Deploy    ║"
echo "╚══════════════════════════════════════╝"
echo ""

echo "▶ Step 1/5 — Checking kubectl connection..."
kubectl cluster-info --request-timeout=5s | head -1 || { echo "  ❌ Cannot connect to cluster. Check your kubeconfig."; exit 1; }
echo "  ✅ Cluster connected"

echo ""
echo "▶ Step 2/5 — Creating namespace '${NAMESPACE}'..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -
echo "  ✅ Namespace ready"

echo ""
echo "▶ Step 3/5 — Deploying Docker-in-Docker pod..."
kubectl apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: docker-dind
  namespace: ${NAMESPACE}
spec:
  replicas: ${REPLICAS}
  selector:
    matchLabels:
      app: docker-dind
  template:
    metadata:
      labels:
        app: docker-dind
    spec:
      containers:
      - name: dind
        image: docker:24-dind
        securityContext:
          privileged: true
        env:
        - name: DOCKER_TLS_CERTDIR
          value: ""
        ports:
        - containerPort: 2375
        resources:
          requests:
            memory: "512Mi"
            cpu: "250m"
          limits:
            memory: "1Gi"
            cpu: "500m"
EOF
echo "  ✅ Deployment applied"

echo ""
echo "▶ Step 4/5 — Creating Service (ClusterIP on port 2375)..."
kubectl apply -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: docker-dind
  namespace: ${NAMESPACE}
spec:
  selector:
    app: docker-dind
  ports:
  - port: 2375
    targetPort: 2375
  type: ClusterIP
EOF
echo "  ✅ Service created"

echo ""
echo "▶ Step 5/5 — Waiting for pod to be Running..."
kubectl rollout status deployment/docker-dind -n ${NAMESPACE} --timeout=120s
echo "  ✅ Pod is running"

echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  ✅  DOCKER DinD IS READY IN KUBERNETES                  ║"
echo "╠═══════════════════════════════════════════════════════════╣"
echo "║  Pods    : kubectl get pods -n ${NAMESPACE}              ║"
echo "║                                                           ║"
echo "║  To use in other pods, set this env var:                  ║"
echo "║  DOCKER_HOST=tcp://docker-dind.${NAMESPACE}.svc:2375    ║"
echo "╚═══════════════════════════════════════════════════════════╝"
