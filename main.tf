# 1. BALANCEADOR DE CARGA (ALB): Abierto al público para recibir visitas
resource "aws_security_group" "alb_sg" {
  name        = "alb_security_group"
  description = "Permite trafico HTTP y HTTPS desde el exterior"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP desde internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # El balanceador DEBE ser público
  }

  ingress {
    description = "HTTPS desde internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Permite salida a cualquier destino"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "alb-sg-obligatorio" }
}

# 2. SERVIDORES DE APLICACIÓN (EC2 / ASG): Totalmente aislados del exterior
resource "aws_security_group" "web_sg" {
  name        = "web_app_security_group"
  description = "Permite trafico SOLO desde el ALB"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Trafico web originado UNICAMENTE en el ALB"
    from_port       = 80 # Cambiar a 80 si la app corre en puerto 80. El e-commerce de la ORT usa comunmente el 3000.
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id] # <-- ¡ESTA ES LA MAGIA! Bloquea todo excepto el ALB
  }

  # NOTA: Removimos el puerto 22 abierto al mundo para cumplir con "restringir al maximo"

  egress {
    description = "Permite salida para descargar paquetes (npm install, git clone) y hablar con RDS"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "web-app-sg-obligatorio" }
}

# 3. BASE DE DATOS (RDS): Máxima seguridad
resource "aws_security_group" "rds_sg" {
  name        = "rds_security_group"
  description = "Permite conexiones SQL SOLO desde los servidores de aplicacion"
  vpc_id      = var.vpc_id
 

  ingress {
    description     = "MySQL desde la capa de aplicacion"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web_sg.id] # <-- ¡SOLO las máquinas de la app pueden entrar!
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "rds-sg-obligatorio" }
}