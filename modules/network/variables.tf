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

variable "vpc_cidr" {
  description = "Bloc d'adresses IP du VPC"
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr doit être un bloc CIDR valide, par exemple 10.20.0.0/16."
  }
}
variable "availability_zones" {
  description = "Zones de disponibilité utilisées (au moins deux)"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "Il faut au moins deux zones de disponibilité."
  }
}

variable "public_subnet_cidrs" {
  description = "Blocs CIDR des sous-réseaux publics, un par zone"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "private_app_subnet_cidrs" {
  description = "Blocs CIDR des sous-réseaux privés applicatifs, un par zone"
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24"]
}

variable "private_db_subnet_cidrs" {
  description = "Blocs CIDR des sous-réseaux privés de base de données, un par zone"
  type        = list(string)
  default     = ["10.20.21.0/24", "10.20.22.0/24"]
}

variable "enable_nat_gateway" {
  description = "Crée une NAT Gateway pour la sortie Internet des sous-réseaux privés (payant)"
  type        = bool
  default     = true
}