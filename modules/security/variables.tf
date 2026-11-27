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

variable "vpc_id" {
  description = "ID du VPC où créer les Security Groups"
  type        = string
}

variable "app_port" {
  description = "Port sur lequel les instances applicatives reçoivent le trafic web"
  type        = number
  default     = 80

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "app_port doit être compris entre 1 et 65535."
  }
}

variable "db_port" {
  description = "Port de la base de données (3306 pour MySQL, 5432 pour PostgreSQL)"
  type        = number
  default     = 3306

  validation {
    condition     = var.db_port >= 1 && var.db_port <= 65535
    error_message = "db_port doit être compris entre 1 et 65535."
  }
}
variable "instance_profile_name" {
  description = "Nom de l'instance profile IAM existant attribue aux instances"
  type        = string
  default     = "LabInstanceProfile"
}