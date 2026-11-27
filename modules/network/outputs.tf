output "vpc_id" {
  description = "ID du VPC"
  value       = aws_vpc.main.id
  /*output "vpc_id" : le nom de la valeur. 
  Les autres modules la liront sous la forme module.network.vpc_id*/
}

output "public_subnet_ids" {
  description = "IDs des sous-réseaux publics (Load Balancer)"
  value       = aws_subnet.public[*].id
}

output "private_app_subnet_ids" {
  description = "IDs des sous-réseaux privés applicatifs (instances)"
  value       = aws_subnet.private_app[*].id
}

output "private_db_subnet_ids" {
  description = "IDs des sous-réseaux privés de base de données (RDS)"
  value       = aws_subnet.private_db[*].id
}