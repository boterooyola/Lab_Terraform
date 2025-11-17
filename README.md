# Azure Function HTTP con Terraform

Implementación de Azure Function serverless con trigger HTTP usando Terraform. Runtime Node.js 18 en plan de consumo.

## Arquitectura

Recursos desplegados:
- Resource Group
- Storage Account (Standard LRS, TLS 1.2+)
- App Service Plan (Consumo Y1)
- Windows Function App (Node.js 18)
- HTTP Function (GET/POST, auth anonymous)

## Requisitos

- Terraform >= 1.6.0
- Azure CLI >= 2.50.0
- Cuenta Azure con permisos Contributor

Verificar instalación:
```bash
terraform version
az version
```

Autenticarse:
```bash
az login
az account set --subscription <SUBSCRIPTION_ID>
```

## Estructura del proyecto

```
Lab_Terraform/
├── infrastructure/
│   ├── provider.tf      # Configuración de providers (azurerm, random)
│   ├── variables.tf     # Declaración de variables de entrada
│   ├── main.tf          # Recursos principales de infraestructura
│   └── outputs.tf       # Valores de salida después del despliegue
├── function/
│   └── index.js         # Código de la función HTTP (Node.js)
├── .gitignore
└── README.md
```

## Configuración

Crear archivo `infrastructure/terraform.tfvars`:

```hcl
azure_subscription_id = "00000000-0000-0000-0000-000000000000"
app_name              = "myfunction"
environment           = "dev"
azure_region          = "Brazil South"
```

Variables disponibles:
- `azure_subscription_id` (requerido): ID de suscripción
- `app_name` (requerido): Nombre base (3-15 caracteres)
- `environment`: dev, staging o prod (default: dev)
- `azure_region`: Región Azure (default: Brazil South)
- `function_runtime`: Versión Node.js (default: ~18)
- `tags`: Tags adicionales (opcional)

## Despliegue

### Con script automatizado
```bash
./deploy.sh
```

### Manual
```bash
cd infrastructure
terraform init -upgrade
terraform validate
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

Obtener URL:
```bash
terraform output -raw function_url
```

## Pruebas

```bash
# Guardar URL
FUNCTION_URL=$(cd infrastructure && terraform output -raw function_url)

# GET sin parámetros
curl -i "$FUNCTION_URL"
# Respuesta: {"message":"Function executed successfully...", "method":"GET", "timestamp":"..."}

# GET con parámetro
curl -s "$FUNCTION_URL?name=Azure"
# Respuesta: {"id":"Azure", "method":"GET", "timestamp":"..."}

# POST con JSON
curl -s -X POST "$FUNCTION_URL" \
  -H "Content-Type: application/json" \
  -d '{"name":"Terraform"}'
# Respuesta: {"id":"Terraform", "method":"POST", "timestamp":"..."}
```

Prueba local (requiere Node.js):
```bash
cd function
node test.js
```

## Actualización

Modificar `function/index.js` y aplicar:
```bash
cd infrastructure
terraform apply -var-file="terraform.tfvars"
```

## Destrucción

```bash
./destroy.sh
```

O manualmente:
```bash
cd infrastructure
terraform destroy -var-file="terraform.tfvars" -auto-approve
```

## Solución de Problemas

### Error: subscription ID not determined
```bash
az login
az account set --subscription <SUBSCRIPTION_ID>
```
O configura `azure_subscription_id` en `terraform.tfvars`

### Error: nombre duplicado
El proyecto genera sufijos aleatorios automáticamente. Si persiste:
```bash
terraform destroy -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

### Error: permisos insuficientes
Verifica rol Contributor:
```bash
az role assignment list --assignee <tu-email> --output table
```

### Timeout en apply
- Cambiar región más cercana
- Verificar estado Azure: https://status.azure.com
- Reintentar después de unos minutos

## Scripts Incluidos

- `check-setup.sh`: Verifica requisitos y configuración
- `deploy.sh`: Despliegue automatizado
- `destroy.sh`: Destrucción de recursos

## Estructura del Proyecto

```
Lab_Terraform/
├── infrastructure/
│   ├── provider.tf              # Providers (azurerm, random)
│   ├── variables.tf             # Variables con validaciones
│   ├── main.tf                  # Recursos Azure
│   ├── outputs.tf               # Outputs
│   └── terraform.tfvars.example # Plantilla
├── function/
│   ├── index.js                 # Código función HTTP
│   ├── test.js                  # Pruebas locales
│   ├── host.json                # Config Functions
│   └── local.settings.json      # Settings locales
├── .github/workflows/           # CI/CD
├── check-setup.sh
├── deploy.sh
├── destroy.sh
├── INSTALL.md                   # Instalación herramientas
├── QUICKSTART.md                # Guía rápida
└── README.md
```

## Detalles Técnicos

**Nomenclatura**: `{app_name}-{environment}-{random_suffix}-{tipo}`
- Ejemplo: `myapp-dev-a1b2c3-app`

**Storage Account**: Nombre sin guiones, máximo 24 caracteres

**Seguridad**:
- CORS: Cualquier origen (*) - cambiar en producción
- Auth: anonymous - configurar según necesidad
- TLS 1.2+ en Storage Account

**Runtime**: Functions v4, Node.js ~18

## Referencias

- [Azure Functions](https://learn.microsoft.com/azure/azure-functions/)
- [Terraform azurerm Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure CLI](https://learn.microsoft.com/cli/azure/)