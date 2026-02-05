terraform {
  required_version = ">= 1.0"
  
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.18"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Enable required GCP APIs
resource "google_project_service" "container_api" {
  service            = "container.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "compute_api" {
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "iam_api" {
  service            = "iam.googleapis.com"
  disable_on_destroy = false
}

# GKE Cluster with production-grade configuration
resource "google_container_cluster" "primary" {
  name     = var.cluster_name
  location = var.zone

  # Remove default node pool to use Karpenter for node management
  remove_default_node_pool = var.enable_karpenter
  initial_node_count       = var.enable_karpenter ? 0 : var.initial_node_count

  # Network configuration
  network    = "default"
  subnetwork = "default"

  # Enable workload identity for better security
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  # Enable private cluster for better security (optional, can be enabled)
  # private_cluster_config {
  #   enable_private_nodes    = true
  #   enable_private_endpoint = false
  #   master_ipv4_cidr_block  = "172.16.0.0/28"
  # }

  # Enable vertical pod autoscaling
  vertical_pod_autoscaling {
    enabled = true
  }

  # Enable horizontal pod autoscaling
  addons_config {
    horizontal_pod_autoscaling {
      disabled = false
    }
    http_load_balancing {
      disabled = false
    }
  }

  # Release channel for automatic upgrades
  release_channel {
    channel = "REGULAR"
  }

  # Resource labels
  resource_labels = {
    environment = "production"
    managed-by  = "terraform"
    project     = "enterprise-gitops"
  }

  depends_on = [
    google_project_service.container_api,
    google_project_service.compute_api
  ]
}

# Default node pool (only if Karpenter is disabled)
resource "google_container_node_pool" "default" {
  count    = var.enable_karpenter ? 0 : 1
  name     = "default-pool"
  cluster  = google_container_cluster.primary.name
  location = var.zone

  autoscaling {
    min_node_count = var.min_node_count
    max_node_count = var.max_node_count
  }

  node_config {
    machine_type = var.node_machine_type
    disk_size_gb = 50
    disk_type    = "pd-standard"

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
      "https://www.googleapis.com/auth/compute",
      "https://www.googleapis.com/auth/devstorage.read_write",
    ]

    labels = {
      workload = "default"
    }

    # Enable workload identity
    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }
}

# Service Account for Karpenter (if enabled)
resource "google_service_account" "karpenter" {
  count        = var.enable_karpenter ? 1 : 0
  account_id   = "karpenter-sa"
  display_name = "Karpenter Service Account"
  description  = "Service account for Karpenter node provisioning"
}

# IAM roles for Karpenter
resource "google_project_iam_member" "karpenter_compute" {
  count   = var.enable_karpenter ? 1 : 0
  project = var.project_id
  role    = "roles/compute.instanceAdmin.v1"
  member  = "serviceAccount:${google_service_account.karpenter[0].email}"
}

resource "google_project_iam_member" "karpenter_storage" {
  count   = var.enable_karpenter ? 1 : 0
  project = var.project_id
  role    = "roles/storage.objectViewer"
  member  = "serviceAccount:${google_service_account.karpenter[0].email}"
}

resource "google_project_iam_member" "karpenter_service_account_user" {
  count   = var.enable_karpenter ? 1 : 0
  project = var.project_id
  role    = "roles/iam.serviceAccountUser"
  member  = "serviceAccount:${google_service_account.karpenter[0].email}"
}

# Workload Identity binding for Karpenter
resource "google_service_account_iam_member" "karpenter_workload_identity" {
  count              = var.enable_karpenter ? 1 : 0
  service_account_id = google_service_account.karpenter[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[karpenter/karpenter]"
}
