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
  description = "ID du VPC où créer le Target Group"
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs des sous-réseaux publics où placer le Load Balancer (au moins deux)"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "Il faut au moins deux sous-réseaux publics, dans deux zones différentes."
  }
}

variable "alb_security_group_id" {
  description = "ID du Security Group du Load Balancer"
  type        = string
}

variable "target_port" {
  description = "Port sur lequel les instances reçoivent le trafic"
  type        = number
  default     = 80

  validation {
    condition     = var.target_port >= 1 && var.target_port <= 65535
    error_message = "target_port doit être compris entre 1 et 65535."
  }
}

variable "health_check_path" {
  description = "Chemin interrogé par le health check"
  type        = string
  default     = "/"
}