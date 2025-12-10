# Proyecto Final Linux – TechSolutions

Este repositorio contiene la solución del proyecto final de Programación y Administración de Linux. El objetivo es aprovisionar, asegurar y respaldar un servidor Linux usando Bash, Docker y Docker Compose, aplicando principios de DevSecOps e Infraestructura como Código.

---

## 1. Guía de despliegue

### 1.1. Requisitos previos

- Servidor Linux basado en Ubuntu (probado en Ubuntu 24.04).
- Usuario con permisos de sudo.
- Conectividad a Internet para instalar paquetes y descargar el docker-compose.yml.

### 1.2. Clonar el repositorio

```bash
git clone https://github.com/CONY96/Linux-final-Constanza.git
cd Linux-final-Constanza

La estructura principal es:

deploy/
  setup.sh
  docker-compose.yml
security/
  hardening.sh
maintenance/
  backup.sh
evidence/
  ufw_status.png
  web_access.png
  ssh_config.png
README.md

 Orden estricto de ejecución

1.- Módulo 1 – Aprovisionamiento

cd deploy
sudo ./setup.sh

Esto realiza:

- Actualización de repositorios (apt-get update).
- Instalación de git, curl, ufw, docker.io y Docker Compose.
- Creación de /opt/webapp/html.
- Descarga de docker-compose.yml a /opt/webapp.
- Creación del archivo /opt/webapp/html/index.html con el mensaje:
	 Servidor Seguro Propiedad de Constanza Alarcon Acceso Restringido
- Creación del usuario sysadmin y agregándolo al grupo docker.

2.- Despliegue de la aplicación en contenedor:

cd /opt/webapp
sudo docker-compose up -d

El servicio quedará disponible en: http://localhost:8080.

3.- Módulo 2 – Hardening del sistema
Desde la raíz del repositorio:

cd ~/linux-final/linux-final/security
sudo ./hardening.sh

Este script:

- Configura ufw con política por defecto deny (incoming).
- Habilita únicamente los puertos 22/tcp (SSH) y 8080/tcp (web).
- Modifica /etc/ssh/sshd_config para establecer PermitRootLogin no.
- Ajusta permisos mínimos de seguridad:

	- deploy/setup.sh → 700
	- deploy/docker-compose.yml → 600
	- security/hardening.sh → 700
	- maintenance/backup.sh → 700

4.- Módulo 3 – Respaldo

cd ~/linux-final/linux-final/maintenance
sudo ./backup.sh

El script:

- Comprime /opt/webapp/html en un archivo .tar.gz con timestamp:
	backup_web_YYYY-MM-DD_HHMM.tar.gz.

- Copia el archivo a /var/backups/webapp/ usando rsync.

- Simula una transferencia remota usando scp hacia backup@localhost.

2. Justificación de Seguridad

Deshabilitar el acceso directo del usuario root mediante PermitRootLogin no es una medida fundamental de hardening en servidores Linux. El usuario root es un objetivo muy atractivo para ataques de fuerza bruta, ya que existe en todos los sistemas y, si su contraseña es comprometida, el atacante obtiene control total. Al exigir que la administración se realice a través de usuarios normales con sudo, se agrega una capa adicional de autenticación y trazabilidad: cada acción privilegiada queda asociada a un usuario específico.

El filtrado de puertos mediante ufw también es clave para reducir la superficie de ataque. Al establecer la política por defecto en “deny incoming” y abrir solo los puertos 22/tcp y 8080/tcp, se bloquean servicios innecesarios que podrían contener vulnerabilidades o configuraciones débiles. De esta forma se aplica el principio de “exposición mínima”: el servidor solo publica exactamente lo que necesita (SSH para administración y el puerto 8080 para la aplicación web). En conjunto, estas prácticas fortalecen la confidencialidad, integridad y disponibilidad del servicio desplegado.

3. Evidencias

Las siguientes imágenes se encuentran en la carpeta evidence/:

- ufw_status.png: salida de sudo ufw status verbose, mostrando:
	-Política por defecto deny (incoming).
	-Puertos abiertos 22/tcp y 8080/tcp (IPv4 e IPv6).
- web_access.png: captura del navegador accediendo a http://localhost:8080 donde se visualiza el mensaje del archivo index.html.
- ssh_config.png: sección del archivo /etc/ssh/sshd_config donde se confirma PermitRootLogin no después del hardening.

Este repositorio representa una solución reproducible, automatizada y documentada para el despliegue seguro de la aplicación web de TechSolutions.
