variable "aws_region" {
  description = "Region AWS de deploiement"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefixe de nommage des ressources"
  type        = string
  default     = "cloud5"
}

variable "environment" {
  description = "Nom de l'environnement"
  type        = string

  validation {
    condition     = var.environment == "test"
    error_message = "Ce dossier est l'environnement test : environment doit valoir test."
  }
}

variable "owner" {
  description = "Proprietaire des ressources (tag Owner)"
  type        = string
  default     = "Meriem"
}

variable "app_port" {
  description = "Port web des instances, partage par le Security Group et le Load Balancer"
  type        = number
  default     = 80
}

variable "instance_type" {
  description = "Type des instances EC2"
  type        = string
}

variable "min_size" {
  description = "Nombre minimal d'instances"
  type        = number
}

variable "max_size" {
  description = "Nombre maximal d'instances"
  type        = number
}

variable "db_instance_class" {
  description = "Classe de l'instance RDS"
  type        = string
}

variable "enable_nat_gateway" {
  description = "Cree la NAT Gateway (payante)"
  type        = bool
}

variable "db_password" {
  description = "Mot de passe administrateur de la base (jamais dans Git)"
  type        = string
  sensitive   = true
}