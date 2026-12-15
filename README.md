# TechUStart - Servidor de Desarrollo en Azure con Terraform

Proyecto de Infraestructura como Código (IaC) para **TechUStart** que automatiza el aprovisionamiento de un servidor de desarrollo Linux (Ubuntu 22.04 LTS) con Apache2 en Microsoft Azure mediante Terraform, garantizando reproducibilidad, seguridad y control de versiones de proveedores.

## 1. Objetivo de la práctica

Automatizar la creación de una infraestructura básica y segura en Microsoft Azure utilizando Terraform, fijando la versión del proveedor `hashicorp/azurerm` (`~> 4.0`) para evitar cambios incompatibles en futuras actualizaciones, e instalando automáticamente un servidor web Apache mediante `custom_data`.

## 2. Arquitectura de la infraestructura

La configuración despliega los siguientes recursos en la región configurada (`eastus` por defecto):

- **Resource Group (`azurerm_resource_group`)**: Agrupa todos los recursos del entorno de desarrollo (`rg-techustart-dev`).
- **Virtual Network (`azurerm_virtual_network`)**: Red virtual `10.0.0.0/16`.
- **Subnet (`azurerm_subnet`)**: Subred `10.0.1.0/24` donde se conecta la máquina virtual.
- **Public IP (`azurerm_public_ip`)**: Dirección IP pública estática con SKU Standard.
- **Network Security Group (`azurerm_network_security_group`)**: Firewall de red que permite **únicamente** el tráfico entrante HTTP (puerto `80/TCP`). El puerto SSH (`22`) permanece cerrado públicamente por seguridad.
- **Network Interface (`azurerm_network_interface`)**: Interfaz de red con IP privada dinámica, IP pública asociada y vinculada al NSG.
- **Linux Virtual Machine (`azurerm_linux_virtual_machine`)**: Máquina virtual Ubuntu 22.04 LTS (`Standard_B1s`), autenticación exclusiva por clave pública SSH y aprovisionamiento inicial con `user_data.sh`.

### Acceso seguro por SSH (sin abrir el puerto 22 públicamente)

Por buenas prácticas de seguridad, el puerto 22 no se expone a Internet. Si se requiere acceso administrativo por SSH, se recomienda:
- **Azure Bastion**: Conectarse directamente desde el portal de Azure a través de TLS sin exponer IP pública ni puerto 22.
- **Regla Just-In-Time (JIT)** o regla temporal en el NSG restringida exclusivamente a tu IP pública origen (`/32`).

## 3. Estructura del proyecto

- `main.tf`: Configuración de Terraform, proveedor `azurerm` (`~> 4.0`) y definición de todos los recursos de red, seguridad y cómputo.
- `variables.tf`: Declaración de variables (`azure_region`, `tamano_vm`, `admin_username`, `ssh_public_key_path`).
- `outputs.tf`: Salida `ip_publica_vm` con la IP pública asignada a la VM.
- `terraform.tfvars`: Valores iniciales no sensibles (`azure_region = "eastus"`, `tamano_vm = "Standard_B1s"`).
- `user_data.sh`: Script Bash ejecutado en el primer arranque para instalar Apache2 y publicar la página de bienvenida de TechUStart.
- `.terraform.lock.hcl`: Archivo de bloqueo generado por `terraform init`. Registra la versión **exacta** del proveedor (p. ej. `4.81.0`) y sus hashes; se sube a Git para que todos usen la misma versión y una actualización automática no rompa la infraestructura.
- `.gitattributes`: Fuerza finales de línea LF en `user_data.sh` (con CRLF de Windows el script fallaría en Linux).
- `.gitignore`: Excluye archivos de estado (`.tfstate`), `.terraform/`, planes, claves privadas y archivos temporales. Incluye la excepción `!terraform.tfvars` porque en esta práctica solo contiene parámetros públicos no sensibles (en entornos reales con secretos, se debe usar un `terraform.tfvars.example` e ignorar `*.tfvars`).
- `README.md`: Documentación completa del proyecto.

## 4. Tecnologías utilizadas

- **Terraform** (`>= 1.5.0`)
- **Proveedor HashiCorp AzureRM** (`~> 4.0`)
- **Microsoft Azure** (Compute, Networking)
- **Ubuntu Server 22.04 LTS** + **Apache2**
- **Azure CLI** y **Git**

## 5. Requisitos previos

1. **Cuenta de Azure** con una suscripción activa.
2. **Azure CLI** instalado en Windows.
3. **Terraform** instalado y añadido al `PATH`.
4. **Git** instalado.
5. **Clave pública SSH** en `~/.ssh/id_rsa.pub` (en Windows: `C:\Users\<usuario>\.ssh\id_rsa.pub`). Si no existe, genérala en PowerShell:
   ```powershell
   ssh-keygen -t rsa -b 4096
   ```
   Terraform solo lee la clave **pública** (`.pub`); la clave privada nunca sale de tu equipo ni se sube al repositorio.

### Nota importante sobre AzureRM 4.x

Desde la versión 4.0, el proveedor `azurerm` **exige el ID de la suscripción** (`subscription_id`). Para no escribirlo en el código, se pasa con la variable de entorno `ARM_SUBSCRIPTION_ID` (ver el paso de autenticación). Sin ella, `terraform plan` falla porque no hay suscripción especificada.

Además, requiere que la suscripción esté seleccionada correctamente en Azure CLI y que los **Resource Providers** necesarios (`Microsoft.Compute` y `Microsoft.Network`) estén registrados en tu suscripción. Si es una suscripción nueva, puedes registrarlos con:

```powershell
az provider register --namespace Microsoft.Compute
az provider register --namespace Microsoft.Network
```

## 6. Ejecución paso a paso desde PowerShell (Windows)

### Autenticación en Azure

1. Inicia sesión en tu cuenta de Azure (abre el navegador para autenticarte):
   ```powershell
   az login
   ```
2. Verifica que estás usando la suscripción correcta (si tienes varias, cámbiala con `az account set --subscription "<nombre o id>"`):
   ```powershell
   az account show
   ```
3. Exporta el ID de la suscripción para el proveedor AzureRM 4.x (solo dura lo que la sesión actual de PowerShell; repítelo si abres otra ventana):
   ```powershell
   $env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv
   ```

### Flujo de trabajo con Terraform

4. **Inicializar Terraform**: Descarga el proveedor `hashicorp/azurerm` (`~> 4.0`) y prepara el directorio de trabajo.
   ```powershell
   terraform init
   ```

5. **Formatear el código**: Da formato estándar a todos los archivos `.tf`.
   ```powershell
   terraform fmt
   ```

6. **Validar la configuración**: Comprueba la sintaxis y consistencia interna de los archivos Terraform.
   ```powershell
   terraform validate
   ```

7. **Generar el plan de ejecución**: Muestra los recursos que se van a crear, modificar o destruir sin aplicar cambios aún.
   ```powershell
   terraform plan
   ```

8. **Desplegar la infraestructura**: Aplica los cambios y crea los recursos en Azure (escribe `yes` cuando lo solicite).
   ```powershell
   terraform apply
   ```

9. **Obtener la IP pública de la VM**: Muestra el valor del output `ip_publica_vm`.
   ```powershell
   terraform output ip_publica_vm
   ```

10. **Comprobar Apache en el navegador**: Abre tu navegador web y accede a `http://<IP_PUBLICA_OBTENIDA>`. Espera de 2 a 5 minutos tras el `apply`: cloud-init tarda en instalar Apache durante el primer arranque. Deberías ver el mensaje:
   > Bienvenido a TechUStart - Servidor Apache desplegado automáticamente con Terraform en Azure

11. **Destruir los recursos**: Elimina toda la infraestructura creada en Azure para evitar cargos innecesarios.
    ```powershell
    terraform destroy
    ```

## 7. Validación local vs. despliegue real

- **Validación local** (`terraform fmt`, `terraform validate`): comprueba la sintaxis y las referencias entre recursos sin contactar con Azure. No crea nada.
- **Plan** (`terraform plan`): consulta Azure con tus credenciales, pero no crea recursos.
- **Despliegue real** (`terraform apply`): crea los recursos y genera costes hasta que ejecutes `terraform destroy`.

## 8. Publicar en GitHub

```powershell
git add .
git commit -m "Infraestructura TechUStart en Azure con Terraform"
git branch -M main
git remote add origin https://github.com/<tu-usuario>/<tu-repo>.git
git push -u origin main
```

Antes del push, comprueba con `git status` que no aparezcan `terraform.tfstate`, la carpeta `.terraform/` ni ninguna clave privada.
