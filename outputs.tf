output "ip_publica_vm" {
  description = "Dirección IP pública asignada a la máquina virtual de desarrollo."
  value       = azurerm_public_ip.public_ip.ip_address
}
