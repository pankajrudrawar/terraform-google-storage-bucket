################################################################################
# Bucket
################################################################################

resource "google_storage_bucket" "this" {
  count = var.create ? 1 : 0

  name          = var.name
  project       = var.project_id
  location      = var.location
  storage_class = var.storage_class
  force_destroy = var.force_destroy
  labels        = var.labels

  uniform_bucket_level_access = var.uniform_bucket_level_access
  public_access_prevention    = var.public_access_prevention

  versioning {
    enabled = var.versioning_enabled
  }

  dynamic "autoclass" {
    for_each = var.autoclass != null ? [var.autoclass] : []

    content {
      enabled                = true
      terminal_storage_class = autoclass.value.terminal_storage_class
    }
  }

  dynamic "encryption" {
    for_each = var.kms_key_name != null ? [var.kms_key_name] : []

    content {
      default_kms_key_name = encryption.value
    }
  }

  dynamic "soft_delete_policy" {
    for_each = var.soft_delete_retention_seconds != null ? [var.soft_delete_retention_seconds] : []

    content {
      retention_duration_seconds = soft_delete_policy.value
    }
  }

  dynamic "retention_policy" {
    for_each = var.retention_policy != null ? [var.retention_policy] : []

    content {
      retention_period = retention_policy.value.retention_period
      is_locked        = retention_policy.value.is_locked
    }
  }

  dynamic "logging" {
    for_each = var.logging != null ? [var.logging] : []

    content {
      log_bucket        = logging.value.log_bucket
      log_object_prefix = logging.value.log_object_prefix
    }
  }

  dynamic "lifecycle_rule" {
    for_each = var.lifecycle_rules

    content {
      action {
        type          = lifecycle_rule.value.action_type
        storage_class = lifecycle_rule.value.action_storage_class
      }

      condition {
        age                        = lifecycle_rule.value.age
        created_before             = lifecycle_rule.value.created_before
        with_state                 = lifecycle_rule.value.with_state
        matches_storage_class      = lifecycle_rule.value.matches_storage_class
        matches_prefix             = lifecycle_rule.value.matches_prefix
        num_newer_versions         = lifecycle_rule.value.num_newer_versions
        days_since_noncurrent_time = lifecycle_rule.value.days_since_noncurrent_time
      }
    }
  }

  dynamic "cors" {
    for_each = var.cors

    content {
      origin          = cors.value.origin
      method          = cors.value.method
      response_header = cors.value.response_header
      max_age_seconds = cors.value.max_age_seconds
    }
  }

  lifecycle {
    precondition {
      condition     = var.public_access_prevention == "inherited" || var.uniform_bucket_level_access
      error_message = "Enforcing public access prevention needs uniform_bucket_level_access = true. Turn it back on or set public_access_prevention to inherited."
    }

    precondition {
      condition     = var.autoclass == null || var.storage_class == "STANDARD"
      error_message = "Autoclass manages storage classes itself. Leave storage_class as STANDARD when autoclass is set."
    }
  }
}

################################################################################
# IAM
################################################################################

resource "google_storage_bucket_iam_member" "this" {
  for_each = var.create ? var.iam_members : {}

  bucket = google_storage_bucket.this[0].name
  role   = each.value.role
  member = each.value.member
}
