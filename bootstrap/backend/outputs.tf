output "state_bucket_name" {
  description = "Nom du bucket S3 qui stocke l'état Terraform"
  value       = aws_s3_bucket.tfstate.id
}