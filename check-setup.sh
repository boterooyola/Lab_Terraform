#!/bin/bash

# Script de verificación de herramientas necesarias
# Ejecuta este script para verificar que todo esté instalado correctamente

set -e

echo "=== Verificación de herramientas para Azure Function con Terraform ==="
echo ""

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Función para verificar comandos
check_command() {
    if command -v "$1" &> /dev/null; then
        echo -e "${GREEN}✓${NC} $2 instalado"
        return 0
    else
        echo -e "${RED}✗${NC} $2 NO instalado"
        return 1
    fi
}

# Verificar Terraform
if check_command terraform "Terraform"; then
    TERRAFORM_VERSION=$(terraform version | head -n 1)
    echo "  Versión: $TERRAFORM_VERSION"
else
    echo -e "  ${YELLOW}Instalar desde: https://www.terraform.io/downloads${NC}"
fi
echo ""

# Verificar Azure CLI
if check_command az "Azure CLI"; then
    AZ_VERSION=$(az version --query '"azure-cli"' -o tsv 2>/dev/null || echo "unknown")
    echo "  Versión: $AZ_VERSION"
    
    # Verificar autenticación
    echo -n "  Autenticación: "
    if az account show &> /dev/null; then
        echo -e "${GREEN}✓ Autenticado${NC}"
        SUBSCRIPTION=$(az account show --query name -o tsv)
        SUBSCRIPTION_ID=$(az account show --query id -o tsv)
        echo "  Suscripción activa: $SUBSCRIPTION"
        echo "  ID: $SUBSCRIPTION_ID"
    else
        echo -e "${RED}✗ No autenticado${NC}"
        echo -e "  ${YELLOW}Ejecutar: az login${NC}"
    fi
else
    echo -e "  ${YELLOW}Instalar desde: https://docs.microsoft.com/cli/azure/install-azure-cli${NC}"
fi
echo ""

# Verificar Node.js (opcional)
if check_command node "Node.js"; then
    NODE_VERSION=$(node --version)
    echo "  Versión: $NODE_VERSION"
    echo -e "  ${GREEN}Permite ejecutar pruebas locales de la función${NC}"
else
    echo -e "  ${YELLOW}Opcional para pruebas locales${NC}"
fi
echo ""

# Verificar Git
if check_command git "Git"; then
    GIT_VERSION=$(git --version)
    echo "  $GIT_VERSION"
else
    echo -e "  ${YELLOW}Recomendado para control de versiones${NC}"
fi
echo ""

# Verificar curl
check_command curl "curl" > /dev/null
echo ""

# Verificar estructura del proyecto
echo "=== Verificación de estructura del proyecto ==="
echo ""

check_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓${NC} $1"
        return 0
    else
        echo -e "${RED}✗${NC} $1 no encontrado"
        return 1
    fi
}

check_file "infrastructure/provider.tf"
check_file "infrastructure/variables.tf"
check_file "infrastructure/main.tf"
check_file "infrastructure/outputs.tf"
check_file "function/index.js"
check_file ".gitignore"
check_file "README.md"
echo ""

# Verificar archivo de configuración
echo "=== Configuración ==="
echo ""
if [ -f "infrastructure/terraform.tfvars" ]; then
    echo -e "${GREEN}✓${NC} terraform.tfvars configurado"
else
    echo -e "${YELLOW}!${NC} terraform.tfvars no encontrado"
    echo "  Copia el archivo de ejemplo:"
    echo "  cp infrastructure/terraform.tfvars.example infrastructure/terraform.tfvars"
    echo "  Luego edita terraform.tfvars con tus valores"
fi
echo ""

# Resumen
echo "=== Resumen ==="
echo ""
if command -v terraform &> /dev/null && command -v az &> /dev/null && az account show &> /dev/null; then
    echo -e "${GREEN}✓ Todo listo para desplegar${NC}"
    echo ""
    echo "Próximos pasos:"
    echo "  1. cd infrastructure"
    echo "  2. terraform init"
    echo "  3. terraform plan -var-file=\"terraform.tfvars\""
    echo "  4. terraform apply -var-file=\"terraform.tfvars\""
else
    echo -e "${RED}✗ Faltan herramientas o configuración${NC}"
    echo ""
    echo "Revisa los mensajes anteriores e instala lo necesario"
fi
echo ""
