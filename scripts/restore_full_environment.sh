#!/bin/bash
# ================================================================
# SentinelOps — Disaster Recovery: Restore Full Environment
# Descripción: Automatiza la restauración de VMs desde Azure Backup
# Uso: bash scripts/restore_full_environment.sh <vm_name> <resource_group> <vault_name>
# ================================================================

set -euo pipefail

# --- Colores ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

VM_NAME=${1:-""}
RG_NAME=${2:-"rg-mercately-sentinel"}
VAULT_NAME=${3:-"rsv-sentinel-prd-001"}

if [[ -z "$VM_NAME" ]]; then
  echo -e "${RED}❌ Error: Debes especificar el nombre de la VM a restaurar.${NC}"
  echo "Ejemplo: bash scripts/restore_full_environment.sh vm-vector-prd-eus-001"
  exit 1
fi

echo -e "${BOLD}${CYAN}================================================================${NC}"
echo -e "${BOLD}${CYAN}  🛡️ SentinelOps — Iniciando Procedimiento de Restauración${NC}"
echo -e "${BOLD}${CYAN}================================================================${NC}"
echo ""

# 1. Buscar último punto de restauración
echo -e "${YELLOW}🔍 Buscando último punto de restauración para $VM_NAME...${NC}"
RP_NAME=$(az backup recoverypoint list \
  --vault-name "$VAULT_NAME" \
  --resource-group "$RG_NAME" \
  --container-name "IaasVMContainer;iaasvmcontainerv2;$RG_NAME;$VM_NAME" \
  --item-name "$VM_NAME" \
  --query "[0].name" -o tsv)

if [[ -z "$RP_NAME" ]]; then
  echo -e "${RED}❌ Error: No se encontraron puntos de restauración para la VM $VM_NAME.${NC}"
  exit 1
fi

echo -e "${GREEN}✅ Punto de restauración encontrado: $RP_NAME${NC}"

# 2. Obtener Storage Account para restauración (temporal)
# Se asume que existe una storage account para el staging de la restauración
ST_NAME=$(az storage account list --resource-group "$RG_NAME" --query "[0].name" -o tsv)

if [[ -z "$ST_NAME" ]]; then
  echo -e "${YELLOW}⚠️  No se detectó Storage Account en el RG. Intentando buscar en la suscripción...${NC}"
  ST_NAME=$(az storage account list --query "[0].name" -o tsv)
fi

echo -e "${YELLOW}⏳ Iniciando restauración de discos...${NC}"
az backup restore restore-disks \
  --vault-name "$VAULT_NAME" \
  --resource-group "$RG_NAME" \
  --container-name "IaasVMContainer;iaasvmcontainerv2;$RG_NAME;$VM_NAME" \
  --item-name "$VM_NAME" \
  --rp-name "$RP_NAME" \
  --storage-account "$ST_NAME" \
  --target-resource-group "$RG_NAME"

echo ""
echo -e "${GREEN}✅ El proceso de restauración de discos ha sido enviado.${NC}"
echo -e "${CYAN}ℹ️  Puedes monitorear el estado con:${NC}"
echo "   az backup job list --vault-name $VAULT_NAME --resource-group $RG_NAME --status InProgress --output table"
echo ""
echo -e "${YELLOW}⚠️  NOTA: Una vez restaurados los discos, deberás recrear la VM adjuntando los discos restaurados vía Portal o CLI.${NC}"
