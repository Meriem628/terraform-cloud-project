output "bucket_name" {
  description = "Nom du bucket S3 configure par le module"
  value       = aws_s3_bucket_versioning.storage.bucket
}