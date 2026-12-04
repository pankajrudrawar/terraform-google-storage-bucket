terraform {
  required_version = ">= 1.5.7"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0"
    }
  }
}

provider "google" {
  project = var.project_id
}

variable "project_id" {
  description = "Project that owns the bucket"
  type        = string
}

variable "location" {
  description = "Bucket location"
  type        = string
  default     = "us-central1"
}

module "storage_bucket" {
  source = "../.."

  name       = "${var.project_id}-example-bucket"
  project_id = var.project_id
  location   = var.location

  versioning_enabled = true

  lifecycle_rules = [
    {
      action_type           = "SetStorageClass"
      action_storage_class  = "NEARLINE"
      age                   = 30
      matches_storage_class = ["STANDARD"]
    },
    {
      action_type                = "Delete"
      with_state                 = "ARCHIVED"
      days_since_noncurrent_time = 60
    },
  ]

  labels = {
    environment = "example"
    managed-by  = "terraform"
  }
}

output "bucket_url" {
  value = module.storage_bucket.url
}
