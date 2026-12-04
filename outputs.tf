output "id" {
  description = "ID of the bucket, which is the same as its name"
  value       = try(google_storage_bucket.this[0].id, null)
}

output "name" {
  description = "Name of the bucket"
  value       = try(google_storage_bucket.this[0].name, null)
}

output "url" {
  description = "The `gs://` URL of the bucket"
  value       = try(google_storage_bucket.this[0].url, null)
}

output "self_link" {
  description = "Self link of the bucket"
  value       = try(google_storage_bucket.this[0].self_link, null)
}

output "location" {
  description = "Location of the bucket"
  value       = try(google_storage_bucket.this[0].location, null)
}
