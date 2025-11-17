# Guía de Inicio Rápido

Despliega tu Azure Function en minutos.

## 1. Verificar Requisitos

```bash
./check-setup.sh
```

Si falta algo, consulta [INSTALL.md](INSTALL.md).

## 2. Autenticación

```bash
az login
az account set --subscription <SUBSCRIPTION_ID>

# Obtener Subscription ID
az account show --query id --output tsv
```

## 3. Configurar Variables

```bash
cp infrastructure/terraform.tfvars.example infrastructure/terraform.tfvars
nano infrastructure/terraform.tfvars
```

Editar:
```hcl
azure_subscription_id = "tu-subscription-id"
app_name              = "miapp"
environment           = "dev"
azure_region          = "Brazil South"
```

## 4. Desplegar

Automático:
```bash
./deploy.sh
```

O manual:
```bash
cd infrastructure
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

## 5. Probar

```bash
export FUNCTION_URL=$(cd infrastructure && terraform output -raw function_url)
curl -s "$FUNCTION_URL?name=Test"
```

## 6. Limpiar

```bash
./destroy.sh
```

## Problemas Comunes

**Error de autenticación**:
```bash
az login
```

**Nombre duplicado**: Cambiar `app_name` en `terraform.tfvars`

**Región no disponible**:
```bash
az account list-locations --query "[].name" -o table
```
