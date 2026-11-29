output "autoscaling_group_name" {
  description = "Nom de l'Auto Scaling Group, utile pour les tests de panne et de capacité"
  value       = aws_autoscaling_group.app.name
}