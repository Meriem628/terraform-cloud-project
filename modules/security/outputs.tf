output "alb_security_group_id" {
  description = "ID du Security Group du Load Balancer"
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "ID du Security Group des instances applicatives"
  value       = aws_security_group.app.id
}

output "db_security_group_id" {
  description = "ID du Security Group de la base de donnees"
  value       = aws_security_group.db.id
}
output "instance_profile_name" {
  description = "Nom de l'instance profile IAM des instances applicatives"
  value       = data.aws_iam_instance_profile.app.name
}