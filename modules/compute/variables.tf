variable "project_name" {
  description = "Nom du projet, utilisé comme préfixe dans les noms de ressources"
  type        = string
}

variable "environment" {
  description = "Nom de l'environnement (dev, test ou prod)"
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment doit valoir dev, test ou prod."
  }
}

variable "private_app_subnet_ids" {
  description = "IDs des sous-réseaux privés où placer les instances (au moins deux)"
  type        = list(string)

  validation {
    condition     = length(var.private_app_subnet_ids) >= 2
    error_message = "Il faut au moins deux sous-réseaux privés, dans deux zones différentes."
  }
}

variable "app_security_group_id" {
  description = "ID du Security Group des instances applicatives"
  type        = string
}

variable "instance_profile_name" {
  description = "Nom de l'instance profile IAM attribué aux instances"
  type        = string
}

variable "target_group_arn" {
  description = "ARN du Target Group où enregistrer les instances"
  type        = string
}

variable "instance_type" {
  description = "Type des instances EC2"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Nombre minimal d'instances"
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 1
    error_message = "min_size doit être au moins 1."
  }
}

variable "max_size" {
  description = "Nombre maximal d'instances"
  type        = number
  default     = 4

  validation {
    condition     = var.max_size >= 1
    error_message = "max_size doit être au moins 1."
  }
}
variable "tags" {
  description = "Tags communs appliqués aux instances (Project, Environment, Owner, ManagedBy)"
  type        = map(string)
  default     = {}
}