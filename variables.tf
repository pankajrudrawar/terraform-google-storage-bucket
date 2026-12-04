variable "create" {
  description = "Controls whether any resources are created by this module"
  type        = bool
  default     = true
}

variable "name" {
  description = "Globally unique bucket name. Lowercase letters, numbers, dashes, underscores and dots, 3 to 63 characters"
  type        = string

  validation {
    condition     = length(var.name) >= 3 && length(var.name) <= 63
    error_message = "The bucket name must be 3 to 63 characters long."
  }
}

variable "project_id" {
  description = "Project that owns the bucket. Uses the provider project when null"
  type        = string
  default     = null
}

variable "location" {
  description = "Bucket location: a region such as `us-central1`, a multi-region such as `US`, or a dual-region such as `NAM4`"
  type        = string
}

variable "storage_class" {
  description = "Default storage class for new objects"
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "NEARLINE", "COLDLINE", "ARCHIVE"], var.storage_class)
    error_message = "storage_class must be STANDARD, NEARLINE, COLDLINE or ARCHIVE."
  }
}

variable "force_destroy" {
  description = "Delete all objects when the bucket is destroyed. Leave false for anything that holds data you care about"
  type        = bool
  default     = false
}

variable "uniform_bucket_level_access" {
  description = "Use IAM only for access control and disable object ACLs"
  type        = bool
  default     = true
}

variable "public_access_prevention" {
  description = "`enforced` blocks all public access to the bucket, `inherited` follows the organization policy"
  type        = string
  default     = "enforced"

  validation {
    condition     = contains(["enforced", "inherited"], var.public_access_prevention)
    error_message = "public_access_prevention must be enforced or inherited."
  }
}

variable "versioning_enabled" {
  description = "Keep noncurrent versions of overwritten and deleted objects"
  type        = bool
  default     = true
}

variable "autoclass" {
  description = "Enable Autoclass so Cloud Storage moves objects between storage classes by access pattern. Leave `storage_class` as STANDARD when this is set"
  type = object({
    terminal_storage_class = optional(string)
  })
  default = null
}

variable "kms_key_name" {
  description = "Cloud KMS key used as the bucket default encryption key, in the form `projects/P/locations/L/keyRings/R/cryptoKeys/K`. Google-managed keys are used when null"
  type        = string
  default     = null
}

variable "soft_delete_retention_seconds" {
  description = "How long soft-deleted objects stay recoverable, in seconds. 0 disables soft delete. Keeps the provider default of 7 days when null"
  type        = number
  default     = null
}

variable "retention_policy" {
  description = "Minimum retention period for every object. Setting `is_locked` to true is permanent and cannot be undone"
  type = object({
    retention_period = number
    is_locked        = optional(bool, false)
  })
  default = null

  validation {
    condition     = var.retention_policy == null ? true : var.retention_policy.retention_period >= 1
    error_message = "retention_period must be at least 1 second."
  }
}

variable "logging" {
  description = "Send access logs to another bucket"
  type = object({
    log_bucket        = string
    log_object_prefix = optional(string)
  })
  default = null
}

variable "lifecycle_rules" {
  description = "Lifecycle rules. `action_type` is Delete, SetStorageClass or AbortIncompleteMultipartUpload. Conditions left null are not sent"
  type = list(object({
    action_type          = string
    action_storage_class = optional(string)

    age                        = optional(number)
    created_before             = optional(string)
    with_state                 = optional(string)
    matches_storage_class      = optional(list(string), [])
    matches_prefix             = optional(list(string), [])
    num_newer_versions         = optional(number)
    days_since_noncurrent_time = optional(number)
  }))
  default = []

  validation {
    condition     = alltrue([for r in var.lifecycle_rules : contains(["Delete", "SetStorageClass", "AbortIncompleteMultipartUpload"], r.action_type)])
    error_message = "Each lifecycle rule action_type must be Delete, SetStorageClass or AbortIncompleteMultipartUpload."
  }

  validation {
    condition     = alltrue([for r in var.lifecycle_rules : r.action_type != "SetStorageClass" || r.action_storage_class != null])
    error_message = "A SetStorageClass lifecycle rule needs action_storage_class."
  }
}

variable "cors" {
  description = "Cross-origin resource sharing rules"
  type = list(object({
    origin          = list(string)
    method          = list(string)
    response_header = optional(list(string), [])
    max_age_seconds = optional(number)
  }))
  default = []
}

variable "iam_members" {
  description = "Map of bucket IAM grants keyed by a static name. `member` looks like `serviceAccount:name@project.iam.gserviceaccount.com`"
  type = map(object({
    role   = string
    member = string
  }))
  default = {}
}

variable "labels" {
  description = "Labels applied to the bucket"
  type        = map(string)
  default     = {}
}
