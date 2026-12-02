output "alb_url" {
  description = "URL de l'application (Load Balancer)"
  value       = "http://${module.load_balancer.alb_dns_name}"
}

output "autoscaling_group_name" {
  description = "Nom de l'Auto Scaling Group, pour les tests de panne et de capacite"
  value       = module.compute.autoscaling_group_name
}

output "db_address" {
  description = "Adresse de la base RDS (injoignable depuis Internet)"
  value       = module.database.db_address
}