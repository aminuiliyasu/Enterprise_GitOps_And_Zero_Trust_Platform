# Enterprise GitOps & Zero-Trust Platform

A production-grade Kubernetes platform demonstrating Infrastructure as Code (IaC), GitOps-based continuous delivery, Zero-Trust security, and automated scaling.

## Project Overview

This project showcases enterprise-level DevOps practices including:

- **Infrastructure as Code (IaC)**: Complete infrastructure provisioning using Terraform
- **GitOps**: Automated deployments with ArgoCD
- **Zero-Trust Security**: HashiCorp Vault for dynamic secret management
- **Auto-Scaling**: Karpenter and HPA for optimal resource utilization
- **CI/CD**: GitHub Actions with automated linting, security scanning, and validation
- **Security Scanning**: Trivy for container and infrastructure security

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    GitHub Repository                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Terraform  │  │  Kubernetes  │  │   ArgoCD     │      │
│  │   Manifests  │  │   Manifests  │  │  App Configs │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                          │
                          │ GitHub Actions
                          │ (Linting, Trivy, Dry-run)
                          ▼
┌─────────────────────────────────────────────────────────────┐
│                    GKE Kubernetes Cluster                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   ArgoCD     │  │    Vault     │  │  Karpenter   │      │
│  │  (GitOps)    │  │ (Secrets)    │  │ (Auto-scale) │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │         Application Workloads (with HPA)             │  │
│  │  - Sample App with Zero-Trust Secret Injection      │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## Project Structure

```
.
├── terraform/                 # Infrastructure as Code
│   ├── main.tf               # Main GKE cluster configuration
│   ├── variables.tf          # Variable definitions
│   ├── outputs.tf            # Output values
│   ├── vault.tf              # Vault infrastructure
│   └── karpenter.tf          # Karpenter configuration
├── kubernetes/               # Kubernetes manifests
│   ├── argocd/              # ArgoCD installation and configs
│   ├── vault/               # Vault installation and integration
│   ├── karpenter/           # Karpenter installation
│   ├── apps/                # Sample applications
│   └── hpa/                 # Horizontal Pod Autoscaler configs
├── .github/
│   └── workflows/           # GitHub Actions CI/CD
│       ├── terraform-lint.yml
│       ├── security-scan.yml
│       └── dry-run-validation.yml
├── docs/                    # Documentation
│   └── architecture.md
└── README.md
```

## Quick Start

### Prerequisites

- Terraform >= 1.0
- kubectl >= 1.24
- gcloud CLI (for GKE)
- Docker (for local testing)
- GitHub account (for Actions)

### 1. Infrastructure Setup

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 2. Configure kubectl

```bash
gcloud container clusters get-credentials aminu-devops-cluster \
  --location us-central1-a \
  --project enterprise-gitops-project
```

### 3. Install ArgoCD

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f kubernetes/argocd/
```

### 4. Install Vault

```bash
kubectl create namespace vault
kubectl apply -n vault -f kubernetes/vault/
```

### 5. Install Karpenter

```bash
kubectl create namespace karpenter
kubectl apply -n karpenter -f kubernetes/karpenter/
```

## Zero-Trust Security Model

This platform implements Zero-Trust principles:

1. **No Hardcoded Secrets**: All secrets are dynamically injected from Vault
2. **Secret Rotation**: Vault manages secret lifecycle automatically
3. **Least Privilege**: RBAC policies restrict access to resources
4. **Network Policies**: Pod-to-pod communication is restricted
5. **Security Scanning**: Trivy scans all container images and IaC

### Vault Integration Example

See `kubernetes/apps/sample-app/` for a complete example of:
- Vault secret injection via CSI driver
- Environment variable injection
- File-based secret mounting

## Auto-Scaling

### Karpenter (Node-Level Scaling)

Karpenter automatically provisions nodes based on pod requirements:
- Scales up when pods are pending
- Scales down when nodes are underutilized
- Supports multiple instance types for cost optimization

### HPA (Pod-Level Scaling)

Horizontal Pod Autoscalers scale application replicas based on:
- CPU utilization
- Memory consumption
- Custom metrics

See `kubernetes/hpa/` for examples.

## GitOps Workflow

1. **Developer** commits changes to Git
2. **GitHub Actions** validates:
   - Terraform formatting and validation
   - Security scanning with Trivy
   - Dry-run validation
3. **ArgoCD** detects changes and syncs to cluster
4. **Applications** are automatically deployed/updated

## Security Scanning

### Trivy Integration

Trivy scans:
- Container images for vulnerabilities
- Terraform files for misconfigurations
- Kubernetes manifests for security issues

See `.github/workflows/security-scan.yml` for configuration.

## Learning Path

### Week 1: Infrastructure Basics
1. Understand Terraform basics
2. Deploy GKE cluster
3. Learn kubectl fundamentals

### Week 2: GitOps with ArgoCD
1. Install and configure ArgoCD
2. Create ArgoCD applications
3. Understand sync policies

### Week 3: Zero-Trust Security
1. Set up HashiCorp Vault
2. Configure Vault CSI driver
3. Implement secret injection

### Week 4: Auto-Scaling
1. Configure Karpenter
2. Create HPA policies
3. Monitor scaling behavior

### Week 5: CI/CD
1. Set up GitHub Actions
2. Configure Trivy scanning
3. Implement validation workflows

## Testing

### Validate Terraform

```bash
cd terraform
terraform validate
terraform fmt -check
```

### Test Kubernetes Manifests

```bash
kubectl apply --dry-run=client -f kubernetes/
```

### Run Security Scan

```bash
trivy fs .
trivy image <your-image>
```

## Monitoring & Observability

- **ArgoCD UI**: Monitor GitOps sync status
- **Vault UI**: Manage secrets and policies
- **Karpenter Metrics**: Node provisioning metrics
- **HPA Metrics**: Pod scaling events

## Key Concepts Demonstrated

1. **Infrastructure as Code**: Version-controlled infrastructure
2. **GitOps**: Declarative, Git-based deployments
3. **Zero-Trust**: No implicit trust, verify everything
4. **Auto-Scaling**: Dynamic resource allocation
5. **Security First**: Automated scanning and validation
6. **CI/CD**: Automated testing and deployment

## Customization

### Variables

Edit `terraform/variables.tf` to customize:
- Cluster name and region
- Node pool configuration
- Network settings

### ArgoCD Applications

Modify `kubernetes/argocd/applications/` to:
- Add new applications
- Change sync policies
- Configure health checks

## Best Practices Implemented

- Infrastructure versioning with Git
- Automated security scanning
- Secret management best practices
- Resource optimization with auto-scaling
- Environment consistency (100% GitOps)
- Automated validation before deployment

## Contributing

This is a learning project. Feel free to:
- Add more sample applications
- Improve documentation
- Add monitoring dashboards
- Enhance security policies

## License

MIT License - feel free to use this for your portfolio!

## Career Impact

This project demonstrates:
- Production-grade Kubernetes expertise
- Security-first mindset (Zero-Trust)
- Automation and efficiency focus
- Modern DevOps practices
- Cost optimization skills

Perfect for showcasing to employers in Big Tech!

---

**Built for learning and career growth**
