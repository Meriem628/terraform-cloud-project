variable "aws_region" {
  description = "Région AWS où créer les ressources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nom du projet, utilisé comme préfixe dans les noms de ressources"
  type        = string
  default     = "cloud5"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name doit contenir uniquement des minuscules, des chiffres et des tirets."
  }
}

variable "owner" {
  description = "Nom du propriétaire, utilisé dans le tag Owner"
  type        = string
  default     = "Meriem"
}