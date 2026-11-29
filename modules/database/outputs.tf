output "db_address" {
  description = "Nom DNS de la base de donnees (accessible uniquement depuis les instances)"
  value       = aws_db_instance.main.address
}