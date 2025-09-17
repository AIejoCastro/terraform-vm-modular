# Informe técnico: Creación y uso de una máquina virtual modular en Azure con Terraform

**Autor:** Alejandro Castro - A00372470

---

## 1. Introducción
En este informe se documenta la creación de una máquina virtual (VM) modular en Azure usando Terraform, explicando qué es un módulo, por qué se utiliza y cómo aplicar buenas prácticas de modularización.

---

## 2. Conceptos Fundamentales

### 2.1. Máquina Virtual en Azure
Una máquina virtual en Azure es un recurso de cómputo que simula un servidor físico, pero gestionado en la nube.  
Se usa para ejecutar aplicaciones, entornos de desarrollo o cargas de trabajo específicas sin necesidad de infraestructura física propia.

### 2.2. Terraform
Terraform permite describir los recursos en archivos `.tf`.

**Principales ventajas:**
- **Reproducibilidad:** el mismo código crea la misma infraestructura.  
- **Control de versiones:** se integra con Git.  
- **Declaratividad:** definimos el estado deseado, y Terraform se encarga de alcanzarlo.  

### 2.3. Modularización en Terraform
Un módulo en Terraform es un conjunto de recursos agrupados en una carpeta, reutilizables en diferentes proyectos o entornos.  
En lugar de repetir configuraciones largas, creamos una abstracción que se invoca varias veces con parámetros diferentes.

**Ejemplo práctico:**
- **No modular:** cada VM se define como recurso independiente en el archivo principal (`main.tf`).  
- **Modular:** las VMs se definen dentro de un módulo (`modules/vm`) y el archivo principal solo invoca el módulo.  

---

## 3. Arquitectura de la Solución

### 3.1. Flujo de Creación
1. Se crea un grupo de recursos en Azure.  
2. Se define la red virtual, subred y la interfaz de red.  
3. Se invoca el módulo de la VM, pasando como parámetros:  
   - Nombre de la VM  
   - Grupo de recursos  
   - Ubicación  
   - Interfaz de red  
   - Credenciales del administrador  
4. Terraform aplica la configuración y despliega la VM en Azure.  

---

## 4. Implementación Detallada

### 4.1. Módulo de la VM (`modules/vm/main.tf`)
```hcl
resource "azurerm_linux_virtual_machine" "this" {
  name                  = var.vm_name
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  network_interface_ids = [var.network_interface_id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = var.os_disk_type
  }

  source_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = var.image_version
  }

  tags = var.tags
}
```

### 4.2. Variables del Módulo (`modules/vm/variables.tf`)
```hcl
variable "vm_name"            { type = string }
variable "resource_group_name" { type = string }
variable "location"           { type = string }
variable "network_interface_id" { type = string }
variable "vm_size"            { type = string, default = "Standard_B1s" }
variable "admin_username"     { type = string, default = "azureuser" }
variable "admin_password"     { type = string, sensitive = true }
variable "os_disk_type"       { type = string, default = "Standard_LRS" }
variable "image_publisher"    { type = string, default = "Canonical" }
variable "image_offer"        { type = string, default = "0001-com-ubuntu-server-jammy" }
variable "image_sku"          { type = string, default = "22_04-lts-gen2" }
variable "image_version"      { type = string, default = "latest" }
variable "tags"               { type = map(string), default = {} }
```

### 4.3. Outputs del Módulo (`modules/vm/outputs.tf`)
```hcl
output "vm_id" {
  value = azurerm_linux_virtual_machine.this.id
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.this.name
}
```

### 4.4. Uso del Módulo en el Root (`main.tf`)
```hcl
module "vm1" {
  source              = "./modules/vm"
  vm_name             = "modular-vm-1"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  network_interface_id = azurerm_network_interface.nic.id
  admin_password      = var.admin_password
}
```

---

## 5. Ejecución de Terraform
- **Inicializar el proyecto:**  
  ```bash
  terraform init
  ```

- **Validar la sintaxis:**  
  ```bash
  terraform validate
  ```

- **Planear la infraestructura:**  
  ```bash
  terraform plan -out plan.tfplan
  ```

- **Aplicar los cambios:**  
  ```bash
  terraform apply plan.tfplan
  ```

---

## 6. Conexión a la VM
Una vez creada, la conexión se realiza con SSH usando el usuario definido (`azureuser`) y la contraseña configurada en `terraform.tfvars`:
```bash
ssh azureuser@<IP_PUBLICA>
```

---

## 7. Beneficios de la Modularización
- **Reutilización:** el mismo módulo puede desplegar múltiples VMs en distintos entornos.  
- **Escalabilidad:** facilita la creación de clusters o granjas de servidores.  
- **Mantenibilidad:** si se requiere cambiar la configuración base (ej. tamaño de disco), se hace una sola vez en el módulo.  
- **Colaboración:** los equipos trabajan con piezas reutilizables, reduciendo errores.  

---

## 8. Conclusiones
La modularización en Terraform representa una mejora significativa en la gestión de infraestructura en la nube.  
Con un módulo de máquina virtual:  
- Se obtiene un código más limpio y reutilizable.  
- Se minimizan duplicaciones y riesgos de error humano.  
- Se facilita la escalabilidad del sistema.  

En entornos académicos y empresariales, este enfoque es altamente recomendable para proyectos de mediana y gran escala, donde la reutilización y la estandarización de la infraestructura son críticas.
