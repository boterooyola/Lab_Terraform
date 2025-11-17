#!/bin/bash

# Script de despliegue automatizado para Azure Function con Terraform
# Este script facilita el proceso de despliegue

set -e

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo "=== Despliegue de Azure Function con Terraform ==="
echo ""

# Verificar que estamos en el directorio correcto
if [ ! -d "infrastructure" ]; then
    echo -e "${RED}Error: Ejecuta este script desde la raíz del proyecto${NC}"
    exit 1
fi

# Verificar herramientas
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}Error: Terraform no está instalado${NC}"
    exit 1
fi

if ! command -v az &> /dev/null; then
    echo -e "${RED}Error: Azure CLI no está instalado${NC}"
    exit 1
fi

# Verificar autenticación
if ! az account show &> /dev/null; then
    echo -e "${RED}Error: No estás autenticado en Azure${NC}"
    echo "Ejecuta: az login"
    exit 1
fi

# Verificar archivo de configuración
if [ ! -f "infrastructure/terraform.tfvars" ]; then
    echo -e "${YELLOW}Advertencia: terraform.tfvars no encontrado${NC}"
    echo "¿Deseas crear uno desde el ejemplo? (s/n)"
    read -r response
    if [[ "$response" =~ ^([sS][iI]|[sS])$ ]]; then
        cp infrastructure/terraform.tfvars.example infrastructure/terraform.tfvars
        echo -e "${GREEN}Archivo creado. Edítalo antes de continuar.${NC}"
        exit 0
    else
        exit 1
    fi
fi

cd infrastructure

echo -e "${GREEN}1. Inicializando Terraform...${NC}"
terraform init -upgrade

echo ""
echo -e "${GREEN}2. Validando configuración...${NC}"
terraform validate

echo ""
echo -e "${GREEN}3. Formateando archivos...${NC}"
terraform fmt

echo ""
echo -e "${GREEN}4. Generando plan de ejecución...${NC}"
terraform plan -var-file="terraform.tfvars" -out=tfplan

echo ""
echo -e "${YELLOW}¿Deseas aplicar estos cambios? (s/n)${NC}"
read -r apply_response

if [[ "$apply_response" =~ ^([sS][iI]|[sS])$ ]]; then
    echo ""
    echo -e "${GREEN}5. Aplicando infraestructura...${NC}"
    terraform apply tfplan
    
    echo ""
    echo -e "${GREEN}=== Despliegue completado ===${NC}"
    echo ""
    echo "URL de la función:"
    terraform output -raw function_url
    echo ""
    echo ""
    echo "Para probar la función:"
    echo "  export FUNCTION_URL=\$(cd infrastructure && terraform output -raw function_url)"
    echo "  curl -s \"\$FUNCTION_URL?name=Test\""
    echo ""
else
    echo -e "${YELLOW}Despliegue cancelado${NC}"
    rm -f tfplan
fi
