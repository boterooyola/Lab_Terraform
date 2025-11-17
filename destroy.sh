#!/bin/bash

# Script para destruir la infraestructura de Azure

set -e

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${RED}=== Destrucción de infraestructura ===${NC}"
echo ""
echo -e "${YELLOW}¡ADVERTENCIA!${NC}"
echo "Este script eliminará TODOS los recursos de Azure creados por Terraform."
echo ""

if [ ! -d "infrastructure" ]; then
    echo -e "${RED}Error: Ejecuta este script desde la raíz del proyecto${NC}"
    exit 1
fi

cd infrastructure

if [ ! -f "terraform.tfstate" ]; then
    echo -e "${YELLOW}No se encontró terraform.tfstate. No hay infraestructura que destruir.${NC}"
    exit 0
fi

echo "Recursos actuales:"
terraform state list
echo ""

echo -e "${RED}¿Estás seguro de que deseas destruir estos recursos? (escribe 'si' para confirmar)${NC}"
read -r confirmation

if [ "$confirmation" = "si" ]; then
    echo ""
    echo -e "${GREEN}Destruyendo infraestructura...${NC}"
    terraform destroy -var-file="terraform.tfvars" -auto-approve
    echo ""
    echo -e "${GREEN}Infraestructura eliminada exitosamente${NC}"
else
    echo -e "${YELLOW}Destrucción cancelada${NC}"
fi
