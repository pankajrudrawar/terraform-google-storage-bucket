# terraform-google-storage-bucket

Terraform module for a secure-by-default Google Cloud Storage bucket: public access prevention, uniform access, versioning, lifecycle rules, Autoclass, retention, logging and customer-managed keys.

[![Validate](https://github.com/pankajrudrawar/terraform-google-storage-bucket/actions/workflows/validate.yml/badge.svg)](https://github.com/pankajrudrawar/terraform-google-storage-bucket/actions/workflows/validate.yml)
[![Terraform Registry](https://img.shields.io/badge/registry-pankajrudrawar%2Fstorage--bucket%2Fgoogle-7B42BC?logo=terraform&logoColor=white)](https://registry.terraform.io/modules/pankajrudrawar/storage-bucket/google)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
![Terraform](https://img.shields.io/badge/terraform-%E2%89%A5%201.5.7-7B42BC?logo=terraform&logoColor=white)
![Google Cloud](https://img.shields.io/badge/Google_Cloud-module-4285F4)

## Features

- Public access prevention enforced and uniform bucket-level access on by default
- Versioning on by default, with lifecycle rules for storage class changes and noncurrent version cleanup
- Autoclass, soft delete retention, retention policies and access logging
- Customer-managed encryption key (CMEK) support through `kms_key_name`
- Bucket IAM grants as a map with static keys
- Plan-time checks for incompatible access and Autoclass settings
- `create = false` turns the whole module into a no-op

## Usage

```hcl
module "storage_bucket" {
  source  = "pankajrudrawar/storage-bucket/google"
  version = "~> 0.1"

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
```

A complete, runnable configuration is in [`examples/basic`](examples/basic).

## Notes

- Bucket names are global. A project-prefixed name such as `<project-id>-data` avoids most clashes.
- `force_destroy` is false by default, so destroying a bucket that still holds objects fails until you empty it or opt in.
- A locked retention policy (`is_locked = true`) is permanent. Leave it false until you are sure.
- Lifecycle conditions left as `null` are not sent. An `age` of 0 is not sent either, so use 1 or more.

## Module reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.7 |
| google | >= 6.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| create | Controls whether any resources are created by this module | `bool` | `true` | no |
| name | Globally unique bucket name. Lowercase letters, numbers, dashes, underscores and dots, 3 to 63 characters | `string` | n/a | yes |
| project_id | Project that owns the bucket. Uses the provider project when null | `string` | `null` | no |
| location | Bucket location: a region such as `us-central1`, a multi-region such as `US`, or a dual-region such as `NAM4` | `string` | n/a | yes |
| storage_class | Default storage class for new objects | `string` | `"STANDARD"` | no |
| force_destroy | Delete all objects when the bucket is destroyed. Leave false for anything that holds data you care about | `bool` | `false` | no |
| uniform_bucket_level_access | Use IAM only for access control and disable object ACLs | `bool` | `true` | no |
| public_access_prevention | `enforced` blocks all public access to the bucket, `inherited` follows the organization policy | `string` | `"enforced"` | no |
| versioning_enabled | Keep noncurrent versions of overwritten and deleted objects | `bool` | `true` | no |
| autoclass | Enable Autoclass so Cloud Storage moves objects between storage classes by access pattern. Leave `storage_class` as STANDARD when this is set | `object` | `null` | no |
| kms_key_name | Cloud KMS key used as the bucket default encryption key, in the form `projects/P/locations/L/keyRings/R/cryptoKeys/K`. Google-managed keys are used when null | `string` | `null` | no |
| soft_delete_retention_seconds | How long soft-deleted objects stay recoverable, in seconds. 0 disables soft delete. Keeps the provider default of 7 days when null | `number` | `null` | no |
| retention_policy | Minimum retention period for every object. Setting `is_locked` to true is permanent and cannot be undone | `object` | `null` | no |
| logging | Send access logs to another bucket | `object` | `null` | no |
| lifecycle_rules | Lifecycle rules. `action_type` is Delete, SetStorageClass or AbortIncompleteMultipartUpload. Conditions left null are not sent | `list(object)` | `[]` | no |
| cors | Cross-origin resource sharing rules | `list(object)` | `[]` | no |
| iam_members | Map of bucket IAM grants keyed by a static name. `member` looks like `serviceAccount:name@project.iam.gserviceaccount.com` | `map(object)` | `{}` | no |
| labels | Labels applied to the bucket | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | ID of the bucket, which is the same as its name |
| name | Name of the bucket |
| url | The `gs://` URL of the bucket |
| self_link | Self link of the bucket |
| location | Location of the bucket |
<!-- END_TF_DOCS -->

## Contributing

Issues and pull requests are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first, and ask questions in [Discussions](https://github.com/pankajrudrawar/terraform-google-storage-bucket/discussions). Run `pre-commit run -a` before opening a pull request. It formats the code, validates it, runs TFLint and refreshes the reference tables above with terraform-docs.

Security problems should be reported privately. See [SECURITY.md](SECURITY.md).

## License

Apache 2.0. See [LICENSE](LICENSE).
