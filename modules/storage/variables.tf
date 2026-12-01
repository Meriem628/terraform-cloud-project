variable "bucket_name" {
  description = "Nom du bucket S3 existant a configurer (cree par scripts/create-storage-bucket.ps1)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name doit contenir 3 a 63 caracteres : minuscules, chiffres, points et tirets."
  }
}

variable "noncurrent_version_expiration_days" {
  description = "Nombre de jours apres lesquels les anciennes versions des fichiers sont supprimees"
  type        = number
  default     = 30

  validation {
    condition     = var.noncurrent_version_expiration_days >= 1
    error_message = "noncurrent_version_expiration_days doit etre au moins 1."
  }
}
