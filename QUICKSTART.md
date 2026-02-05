# Quick Start Guide

Get up and running with the Enterprise GitOps & Zero-Trust Platform in 15 minutes!

## Prerequisites Check

```bash
# Check if you have the required tools
terraform version
kubectl version --client
gcloud --version  # Optional, only for GKE
```

## Step 1: Configure Terraform (2 minutes)

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your GCP project ID
```

## Step 2: Deploy Infrastructure (5 minutes)

```bash
terraform init
terraform plan
terraform apply
```

## Step 3: Get Cluster Credentials (1 minute)

```bash
gcloud container clusters get-credentials enterprise-gitops-cluster \
  --location us-central1-a \
  --project your-project-id
```

## Step 4: Install Components (5 minutes)

### Option A: Use the Setup Script (Recommended)

```bash
cd ..
chmod +x scripts/setup.sh
./scripts/setup.sh
```

### Option B: Manual Installation

```bash
# Install ArgoCD
kubectl create namespace argocd
kubectl apply -n argocd -f kubernetes/argocd/

# Install Vault
kubectl create namespace vault
kubectl apply -n vault -f kubernetes/vault/

# Install Karpenter
kubectl create namespace karpenter
kubectl apply -n karpenter -f kubernetes/karpenter/

# Deploy sample app
kubectl apply -f kubernetes/apps/sample-app/
kubectl apply -f kubernetes/hpa/sample-app-hpa.yaml
```

## Step 5: Verify Installation (2 minutes)

```bash
# Check all pods are running
kubectl get pods --all-namespaces

# Check ArgoCD
kubectl get pods -n argocd

# Check Vault
kubectl get pods -n vault

# Check Karpenter
kubectl get pods -n karpenter

# Check sample app
kubectl get pods -l app=sample-app
kubectl get hpa
```

## Step 6: Access UIs

### ArgoCD UI
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
# Open http://localhost:8080 in your browser
# Default username: admin
# Get password: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### Vault UI
```bash
kubectl port-forward svc/vault -n vault 8200:8200
# Open http://localhost:8200 in your browser
# Token: root-token-change-in-production (change this!)
```

## Next Steps

1. **Read the Learning Guide**: `docs/learning-guide.md`
2. **Understand the Architecture**: `docs/architecture.md`
3. **Explore the Code**: Review the Kubernetes manifests and Terraform configs
4. **Set up GitHub Actions**: Push to GitHub to trigger CI/CD workflows

## Troubleshooting

### Pods not starting?
```bash
kubectl describe pod <pod-name> -n <namespace>
kubectl logs <pod-name> -n <namespace>
```

### ArgoCD not syncing?
```bash
kubectl get applications -n argocd
kubectl describe application <app-name> -n argocd
```

### Vault not accessible?
```bash
kubectl get svc -n vault
kubectl logs deployment/vault -n vault
```

## Common Commands

```bash
# View all resources
kubectl get all --all-namespaces

# Check HPA status
kubectl get hpa

# View Karpenter nodes
kubectl get nodes -l karpenter.sh/nodepool

# Check Terraform state
cd terraform && terraform show

# View ArgoCD sync status
kubectl get applications -n argocd
```

## Need Help?

- Check the full README.md
- Review docs/learning-guide.md
- Check component-specific documentation
- Review GitHub Issues (if any)

Happy learning! 🚀
