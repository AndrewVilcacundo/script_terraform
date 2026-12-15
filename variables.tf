variable "azure_region" {
  type        = string
  default     = "eastus"
  description = "Región de Azure donde se desplegarán los recursos."
}

variable "tamano_vm" {
  type        = string
  default     = "Standard_B1s"
  description = "Tamaño de la máquina virtual Linux."
}

variable "admin_username" {
  type        = string
  default     = "azureuser"
  description = "Nombre del usuario administrador Linux para la máquina virtual."
}

variable "ssh_public_key_path" {
  type        = string
  default     = "~/.ssh/id_rsa.pub"
  description = "Ruta local al archivo de clave pública SSH."
}
