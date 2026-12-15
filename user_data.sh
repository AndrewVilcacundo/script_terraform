#!/bin/bash
# Se ejecuta automáticamente (como root, vía cloud-init) en el primer arranque de la VM.
set -e
export DEBIAN_FRONTEND=noninteractive

# Esperar a que apt quede libre (en el primer arranque Ubuntu puede estar ejecutando actualizaciones automáticas)
while fuser /var/lib/dpkg/lock-frontend /var/lib/apt/lists/lock >/dev/null 2>&1; do
  sleep 5
done

sudo apt update && sudo apt install apache2 -y
sudo systemctl start apache2
sudo systemctl enable apache2

echo "Bienvenido a TechUStart - Servidor Apache desplegado automáticamente con Terraform en Azure" | sudo tee /var/www/html/index.html > /dev/null
