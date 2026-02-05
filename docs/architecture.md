# Architecture Documentation

## System Architecture

### High-Level Overview

This Enterprise GitOps & Zero-Trust Platform implements a modern, cloud-native architecture following industry best practices for security, scalability, and automation.

```
┌─────────────────────────────────────────────────────────────────┐
│                         Developer                                │
│                    (Git Workflow)                                │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             │ Git Push/PR
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    GitHub Repository                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │   Terraform  │  │  Kubernetes  │  │   ArgoCD     │         │
│  │   Modules    │  │   Manifests   │  │  App Configs │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             │ GitHub Actions CI/CD
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                  CI/CD Pipeline (GitHub Actions)                │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │   Terraform  │  │    Trivy     │  │   Dry-Run    │         │
│  │    Lint      │  │   Security   │  │  Validation  │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             │ Validated Changes
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              GKE Kubernetes Cluster (GCP)                       │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │              Control Plane Components                    │  │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐            │  │
│  │  │ ArgoCD   │  │  Vault   │  │ Karpenter │            │  │
│  │  │(GitOps)  │  │(Secrets) │  │(Auto-Node)│            │  │
│  │  └──────────┘  └──────────┘  └──────────┘            │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │              Application Workloads                        │  │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐            │  │
│  │  │ Sample   │  │   HPA    │  │  Other    │            │  │
│  │  │   App    │  │ (Pod     │  │   Apps    │            │  │
│  │  │          │  │  Scale)  │  │           │            │  │
│  │  └──────────┘  └──────────┘  └──────────┘            │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │              Node Pool (Managed by Karpenter)             │  │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐            │  │
│  │  │  Node 1  │  │  Node 2  │  │  Node N  │            │  │
│  │  └──────────┘  └──────────┘  └──────────┘            │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

## Component Details

### 1. Infrastructure Layer (Terraform)

**Purpose**: Define and provision all cloud infrastructure as code.

**Components**:
- GKE Cluster with production-grade configuration
- Service Accounts and IAM roles
- Network configuration
- Karpenter service account setup

**Key Features**:
- Version-controlled infrastructure
- Reproducible environments
- Automated provisioning

### 2. GitOps Layer (ArgoCD)

**Purpose**: Continuous deployment using Git as the single source of truth.

**Workflow**:
1. Developer commits changes to Git
2. ArgoCD detects changes
3. ArgoCD syncs changes to cluster
4. Applications are automatically updated

**Benefits**:
- 100% environment consistency
- Audit trail in Git
- Rollback capabilities
- Declarative configuration

### 3. Security Layer (HashiCorp Vault)

**Purpose**: Zero-Trust secret management.

**Features**:
- Dynamic secret injection
- No hardcoded credentials
- Secret rotation
- Audit logging

**Integration Methods**:
- Vault CSI Driver (file-based)
- Kubernetes Secrets (environment variables)
- Direct API calls (advanced)

### 4. Auto-Scaling Layer

#### Karpenter (Node-Level)
- Automatically provisions nodes based on pod requirements
- Supports multiple instance types
- Consolidates nodes for cost optimization
- Scales down when nodes are underutilized

#### HPA (Pod-Level)
- Scales application replicas based on metrics
- CPU and memory utilization
- Custom metrics support
- Configurable scaling policies

### 5. CI/CD Layer (GitHub Actions)

**Workflows**:

1. **Terraform Lint**
   - Format validation
   - Syntax validation
   - Security scanning (tfsec)

2. **Security Scan (Trivy)**
   - Container image scanning
   - Infrastructure scanning
   - Secret detection

3. **Dry-Run Validation**
   - Kubernetes manifest validation
   - Hardcoded secret detection
   - ArgoCD application validation

## Data Flow

### Secret Injection Flow (Zero-Trust)

```
Application Pod
    │
    │ Requests Secret
    ▼
Vault CSI Driver
    │
    │ Authenticates via Service Account
    ▼
HashiCorp Vault
    │
    │ Returns Secret
    ▼
Secret Mounted in Pod
    │
    │ Available as File or Env Var
    ▼
Application Uses Secret
```

### GitOps Sync Flow

```
Git Repository
    │
    │ Change Detected
    ▼
ArgoCD Controller
    │
    │ Validates & Plans
    ▼
Kubernetes API
    │
    │ Applies Changes
    ▼
Cluster State Updated
```

### Auto-Scaling Flow

```
Pod Scheduling Request
    │
    │ No Available Resources
    ▼
Karpenter Controller
    │
    │ Provisions New Node
    ▼
GCP Compute Engine
    │
    │ Node Ready
    ▼
Pod Scheduled
```

## Security Model

### Zero-Trust Principles

1. **Never Trust, Always Verify**
   - All secrets are dynamically fetched
   - No hardcoded credentials
   - Service-to-service authentication

2. **Least Privilege**
   - RBAC policies restrict access
   - Service accounts with minimal permissions
   - Network policies for pod isolation

3. **Continuous Monitoring**
   - Security scanning in CI/CD
   - Audit logs for all operations
   - Vulnerability detection

4. **Defense in Depth**
   - Multiple security layers
   - Encryption in transit and at rest
   - Regular security updates

## Cost Optimization

### Strategies Implemented

1. **Karpenter Node Optimization**
   - Right-sized nodes
   - Spot instance support
   - Automatic node consolidation

2. **HPA Pod Optimization**
   - Scale down during low traffic
   - Resource requests/limits
   - Efficient resource utilization

3. **Expected Savings**: 30% reduction in cloud spend

## Monitoring & Observability

### Metrics to Monitor

- **ArgoCD**: Sync status, application health
- **Vault**: Secret access, authentication events
- **Karpenter**: Node provisioning, consolidation events
- **HPA**: Scaling events, resource utilization
- **Applications**: Pod status, resource usage

### Tools

- Kubernetes Dashboard
- ArgoCD UI
- Vault UI
- Prometheus (can be added)
- Grafana (can be added)

## Disaster Recovery

### Backup Strategy

1. **Infrastructure**: Terraform state in remote backend
2. **Applications**: Git repository (source of truth)
3. **Secrets**: Vault backup/restore procedures
4. **Configuration**: All in Git

### Recovery Procedures

1. Infrastructure: `terraform apply`
2. Applications: ArgoCD auto-sync
3. Secrets: Vault restore from backup

## Best Practices Demonstrated

- Infrastructure as Code
- GitOps methodology
- Zero-Trust security
- Automated scaling
- CI/CD automation
- Security scanning
- Cost optimization
- Environment consistency
- Version control
- Documentation
