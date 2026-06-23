output "alb_sg_id" {
  value       = aws_security_group.alb_sg.id
  description = "ID del Security Group del Balanceador"
}

output "web_sg_id" {
  value       = aws_security_group.web_sg.id
  description = "ID del Security Group de las Instancias de App"
}

output "rds_sg_id" {
  value       = aws_security_group.rds_sg.id
  description = "ID del Security Group de la Base de Datos"
}