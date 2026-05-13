#!/bin/bash
# ================================================================
# SentinelOps — Despliegue por Fases
# Descripción: Ejecuta el despliegue de infraestructura de manera modular
# Uso: bash scripts/deploy_by_phase.sh <fase>
# ================================================================

set -euo pipefail

# --- Colores ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

FASE=${1:-""}

if [[ -z "$FASE" ]]; then
  echo -e "${RED}❌ Error: Debes especificar el número de la fase a ejecutar.${NC}"
  echo "Ejemplo: bash scripts/deploy_by_phase.sh 1"
  exit 1
fi

echo -e "${BOLD}${CYAN}================================================================${NC}"
echo -e "${BOLD}${CYAN}  🚀 SentinelOps — Ejecutando FASE $FASE${NC}"
echo -e "${BOLD}${CYAN}================================================================${NC}"
echo ""

case "$FASE" in
  0)
    echo -e "${YELLOW}▶ Fase 0: Discovery de Infraestructura...${NC}"
    bash scripts/discovery.sh
    ;;
  1|2)
    echo -e "${YELLOW}▶ Fase 1-2: Foundation (Redes, VMs, Storage, Event Hub)...${NC}"
    cd infra/environments/prod
    # Ejecuta terraform apply con target a los módulos core
    terraform apply -target=module.event_hub -target=module.storage -target=module.notifications -target=module.governance -target=module.key_vault -target=module.compute -target=azurerm_key_vault_access_policy.vector_vm -target=azurerm_key_vault_access_policy.loki_vm -auto-approve
    ;;
  3|4)
    echo -e "${YELLOW}▶ Fase 3-4: Intelligence (Monitoreo, Alertas, Logic Apps)...${NC}"
    cd infra/environments/prod
    # Ejecuta terraform apply con target a la capa de inteligencia
    terraform apply -target=module.monitoring -target=module.notifications -target=module.governance -auto-approve
    ;;
  5)
    echo -e "${YELLOW}▶ Fase 5: Resilience (Backup y Snapshots)...${NC}"
    cd infra/environments/prod
    # Ejecuta terraform apply completo para asegurar backups
    terraform apply -target=module.backup -target=module.snapshots -auto-approve
    ;;
  *)
    echo -e "${RED}❌ Error: Fase $FASE no reconocida. Fases válidas: 0, 1, 3, 5.${NC}"
    exit 1
    ;;
esac

echo ""
echo -e "${GREEN}✅ ¡Fase $FASE completada con éxito!${NC}"
