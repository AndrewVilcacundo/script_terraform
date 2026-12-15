#!/bin/bash
set -e

sudo apt update && sudo apt install apache2 -y
sudo systemctl start apache2
sudo systemctl enable apache2

echo "Bienvenido a TechUStart - Servidor Apache desplegado automáticamente con Terraform en Azure" | sudo tee /var/www/html/index.html > /dev/null
