output "target_group_arn" {
  description = "ARN du Target Group où enregistrer les instances"
  value       = aws_lb_target_group.app.arn
}

output "alb_dns_name" {
  description = "Nom DNS du Load Balancer (URL de l'application)"
  value       = aws_lb.main.dns_name
}