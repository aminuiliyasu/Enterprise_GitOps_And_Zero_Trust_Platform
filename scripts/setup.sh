#!/bin/bash

# Enterprise GitOps & Zero-Trust Platform Setup Script
# This script helps you set up the platform step by step

set -e

echo "Enterprise GitOps & Zero-Trust Platform Setup"
echo "=================================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
check_prerequisites() {
    echo "Checking prerequisites..."
    
    local missing=0
    
    if ! command -v terraform &> /dev/null; then
        echo -e "${RED}[ERROR] Terraform is not installed${NC}"
        missing=1
    else
        echo -e "${GREEN}[OK] Terraform installed${NC}"
    fi
    
    if ! command -v kubectl &> /dev/null; then
        echo -e "${RED}[ERROR] kubectl is not installed${NC}"
        missing=1
    else
        echo -e "${GREEN}[OK] kubectl installed${NC}"
    fi
    
    if ! command -v gcloud &> /dev/null; then
        echo -e "${YELLOW}[WARN] gcloud CLI is not installed (needed for GKE)${NC}"
    else
        echo -e "${GREEN}[OK] gcloud CLI installed${NC}"
    fi
    
    if [ $missing -eq 1 ]; then
        echo -e "${RED}Please install missing prerequisites before continuing.${NC}"
        exit 1
    fi
}

# Setup Terraform
setup_terraform() {
    echo ""
    echo "Setting up Terraform infrastructure..."
    cd terraform
    
    if [ ! -d ".terraform" ]; then
        echo "Initializing Terraform..."
        terraform init
    fi
    
    echo "Planning Terraform changes..."
    terraform plan -out=tfplan
    
    read -p "Do you want to apply these changes? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        terraform apply tfplan
        echo -e "${GREEN}[OK] Infrastructure deployed${NC}"
    else
        echo -e "${YELLOW}[SKIP] Skipping infrastructure deployment${NC}"
    fi
    
    cd ..
}

# Configure kubectl
configure_kubectl() {
    echo ""
    echo "Configuring kubectl..."
    
    if command -v gcloud &> /dev/null; then
        CLUSTER_NAME=$(terraform -chdir=terraform output -raw cluster_name 2>/dev/null || echo "enterprise-gitops-cluster")
        LOCATION=$(terraform -chdir=terraform output -raw cluster_location 2>/dev/null || echo "us-central1-a")
        PROJECT_ID=$(gcloud config get-value project 2>/dev/null || echo "enterprise-gitops-project")
        
        echo "Getting cluster credentials..."
        gcloud container clusters get-credentials "$CLUSTER_NAME" \
            --location "$LOCATION" \
            --project "$PROJECT_ID" 2>/dev/null || \
            echo -e "${YELLOW}[WARN] Could not get credentials. Please configure manually.${NC}"
        
        echo -e "${GREEN}[OK] kubectl configured${NC}"
    else
        echo -e "${YELLOW}[WARN] gcloud not available. Please configure kubectl manually.${NC}"
    fi
}

# Install ArgoCD
install_argocd() {
    echo ""
    echo "Installing ArgoCD..."
    
    kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
    kubectl apply -n argocd -f kubernetes/argocd/namespace.yaml
    kubectl apply -n argocd -f kubernetes/argocd/install.yaml
    
    echo "Waiting for ArgoCD to be ready..."
    kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd || true
    
    echo -e "${GREEN}[OK] ArgoCD installed${NC}"
    echo -e "${YELLOW}[INFO] Access ArgoCD UI: kubectl port-forward svc/argocd-server -n argocd 8080:443${NC}"
}

# Install Vault
install_vault() {
    echo ""
    echo "Installing HashiCorp Vault..."
    
    kubectl create namespace vault --dry-run=client -o yaml | kubectl apply -f -
    kubectl apply -n vault -f kubernetes/vault/namespace.yaml
    kubectl apply -n vault -f kubernetes/vault/config.yaml
    kubectl apply -n vault -f kubernetes/vault/deployment.yaml
    kubectl apply -n vault -f kubernetes/vault/csi-driver.yaml
    
    echo "Waiting for Vault to be ready..."
    kubectl wait --for=condition=available --timeout=300s deployment/vault -n vault || true
    
    echo -e "${GREEN}[OK] Vault installed${NC}"
    echo -e "${YELLOW}[INFO] Access Vault UI: kubectl port-forward svc/vault -n vault 8200:8200${NC}"
    echo -e "${YELLOW}[WARN] Remember to change the root token in production!${NC}"
}

# Install Karpenter
install_karpenter() {
    echo ""
    echo "Installing Karpenter..."
    
    kubectl create namespace karpenter --dry-run=client -o yaml | kubectl apply -f -
    kubectl apply -n karpenter -f kubernetes/karpenter/namespace.yaml
    kubectl apply -n karpenter -f kubernetes/karpenter/install.yaml
    kubectl apply -n karpenter -f kubernetes/karpenter/config.yaml
    
    echo "Waiting for Karpenter to be ready..."
    kubectl wait --for=condition=available --timeout=300s deployment/karpenter -n karpenter || true
    
    echo -e "${GREEN}[OK] Karpenter installed${NC}"
}

# Deploy sample application
deploy_sample_app() {
    echo ""
    echo "Deploying sample application..."
    
    kubectl apply -f kubernetes/apps/sample-app/deployment.yaml
    kubectl apply -f kubernetes/apps/sample-app/vault-secret-provider.yaml
    kubectl apply -f kubernetes/hpa/sample-app-hpa.yaml
    
    echo "Waiting for sample app to be ready..."
    kubectl wait --for=condition=available --timeout=300s deployment/sample-app || true
    
    echo -e "${GREEN}[OK] Sample application deployed${NC}"
}

# Create ArgoCD application
create_argocd_app() {
    echo ""
    echo "Creating ArgoCD application..."
    
    kubectl apply -f kubernetes/argocd/applications/sample-app.yaml
    
    echo -e "${GREEN}[OK] ArgoCD application created${NC}"
}

# Main execution
main() {
    check_prerequisites
    
    read -p "Do you want to set up infrastructure with Terraform? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        setup_terraform
        configure_kubectl
    fi
    
    read -p "Do you want to install ArgoCD? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_argocd
    fi
    
    read -p "Do you want to install Vault? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_vault
    fi
    
    read -p "Do you want to install Karpenter? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_karpenter
    fi
    
    read -p "Do you want to deploy the sample application? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        deploy_sample_app
        create_argocd_app
    fi
    
    echo ""
    echo -e "${GREEN}[OK] Setup complete!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Access ArgoCD UI: kubectl port-forward svc/argocd-server -n argocd 8080:443"
    echo "2. Access Vault UI: kubectl port-forward svc/vault -n vault 8200:8200"
    echo "3. Check application status: kubectl get pods"
    echo "4. Check HPA: kubectl get hpa"
    echo ""
}

main
