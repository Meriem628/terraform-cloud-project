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

variable "private_db_subnet_ids" {
  description = "IDs des sous-réseaux privés de base de données (au moins deux)"
  type        = list(string)

  validation {
    condition     = length(var.private_db_subnet_ids) >= 2
    error_message = "Il faut au moins deux sous-réseaux, dans deux zones différentes."
  }
}

variable "db_security_group_id" {
  description = "ID du Security Group de la base de données"
  type        = string
}

variable "db_name" {
  description = "Nom de la base de données créée au démarrage"
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Nom de l'utilisateur administrateur de la base"
  type        = string
  default     = "dbadmin"
}

variable "db_password" {
  description = "Mot de passe administrateur de la base (fourni hors du dépôt Git)"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 12
    error_message = "Le mot de passe doit contenir au moins 12 caractères."
  }
}

variable "db_instance_class" {
  description = "Classe de l'instance RDS"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Espace de stockage en Go"
  type        = number
  default     = 20
}

variable "multi_az" {
  description = "Réplique la base dans une seconde zone (double le coût)"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Nombre de jours de conservation des sauvegardes automatiques"
  type        = number
  default     = 1
}
variable "engine_version" {
  description = "Version de MySQL (doit exister dans la région)"
  type        = string
  default     = "8.4.13"
}