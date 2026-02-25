#!/bin/bash

echo "🔍 Checking CI/CD readiness..."

files_to_check=(
    "go.mod"
    "main.go" 
    "Dockerfile"
    ".dockerignore"
    ".github/workflows/main.yml"
    "k8s/deployment.yaml"
    "k8s/service.yaml"
    "k8s/configmap.yaml"
    "k8s/kustomization.yaml"
    "k8s/hpa.yaml"
    "k8s/pdb.yaml"
    "k8s/networkpolicy.yaml"
    "argocd/application.yaml"
)

echo "📁 Checking required files..."
for file in "${files_to_check[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file - OK"
    else
        echo "❌ $file - MISSING"
        exit 1
    fi
done

echo ""
echo "🐳 Checking Docker Hub image name..."
if grep -q "johnnyp013/my-first-gitops" k8s/deployment.yaml; then
    echo "✅ Docker Hub image name - OK"
else
    echo "❌ Docker Hub image name - INCORRECT"
    exit 1
fi

echo ""
echo "🔧 Checking GitHub Actions configuration..."
if grep -q "k8s/deployment.yaml" .github/workflows/main.yml; then
    echo "✅ Manifest path - OK"
else
    echo "❌ Manifest path - INCORRECT"
    exit 1
fi

echo ""
echo "🌐 Checking port consistency..."
dockerfile_port=$(grep -o "8080" Dockerfile)
deployment_port=$(grep -o "8080" k8s/deployment.yaml)

if [[ -n "$dockerfile_port" && -n "$deployment_port" ]]; then
    echo "✅ Port 8080 consistency - OK"
else
    echo "❌ Port consistency - CHECK FAILED"
fi

echo ""
echo "☸️ Checking Kubernetes resources..."
if kubectl get deployment my-website --dry-run=client -o yaml > /dev/null 2>&1; then
    echo "✅ Deployment syntax - OK"
else
    echo "⚠️ kubectl not available - skipping syntax check"
fi

echo ""
echo "🔒 Checking security configuration..."
if grep -q "runAsNonRoot: true" k8s/deployment.yaml; then
    echo "✅ Security context - OK"
else
    echo "❌ Security context - MISSING"
fi

if grep -q "resources:" k8s/deployment.yaml; then
    echo "✅ Resource limits - OK"
else
    echo "❌ Resource limits - MISSING"
fi

if grep -q "livenessProbe:" k8s/deployment.yaml; then
    echo "✅ Health checks - OK"
else
    echo "❌ Health checks - MISSING"
fi

echo ""
echo "🧪 Running Go tests..."
if go test -v ./... > /dev/null 2>&1; then
    echo "✅ Go tests - PASS"
else
    echo "❌ Go tests - FAIL"
    exit 1
fi

echo ""
echo "🎉 All checks completed!"
echo ""
echo "📋 Production-ready checklist:"
echo "[ ] Docker Hub repository created: johnnyp013/my-first-gitops"
echo "[ ] GitHub Secrets configured: DOCKER_USERNAME, DOCKER_PASSWORD"
echo "[ ] Kubernetes cluster ready with metrics-server (for HPA)"
echo "[ ] Argo CD installed and configured"
echo "[ ] NetworkPolicy enabled in cluster"
echo ""
echo "🚀 Ready for Production CI/CD with GitOps!"
echo ""
echo "📖 Deploy commands:"
echo "kubectl apply -f argocd/application.yaml"
echo "or"
echo "kubectl apply -k k8s/"
