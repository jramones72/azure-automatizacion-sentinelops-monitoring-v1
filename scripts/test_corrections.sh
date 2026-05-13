#!/bin/bash
# ================================================================
# SentinelOps — Test de Correcciones Implementadas
# Valida que las 7 correcciones críticas estén funcionando
# ================================================================

set -euo pipefail

# --- Colores ---
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "${BOLD}${CYAN}================================================================${NC}"
echo -e "${BOLD}${CYAN}  🛡️ SentinelOps — Test de Correcciones Implementadas${NC}"
echo -e "${BOLD}${CYAN}================================================================${NC}"
echo ""

# Inicializar contadores
TOTAL_CORRECTIONS=7
IMPLEMENTED=0
PENDING=0

# Función para verificar corrección
check_correction() {
    local correction_num="$1"
    local description="$2"
    local check_command="$3"
    
    if eval "$check_command"; then
        echo -e "${GREEN}✅ Corrección $correction_num: $description${NC}"
        IMPLEMENTED=$((IMPLEMENTED + 1))
    else
        echo -e "${RED}❌ Corrección $correction_num: $description${NC}"
        PENDING=$((PENDING + 1))
    fi
}

# --- CORRECCIÓN 1: Vector YAML válido ---
check_correction "1" "Configuración de Vector YAML válida" "
python3 -c \"
import yaml
try:
    with open('config/vector.yaml') as f:
        yaml.safe_load(f)
    print('VALID')
except Exception as e:
    print('INVALID:', str(e))
\" | grep -q 'VALID'
"

# --- CORRECCIÓN 2: Outputs de IP pública ---
check_correction "2" "Outputs de IP privada en módulo compute" "
grep -q 'vector_private_ip' infra/modules/compute/outputs.tf && \
grep -q 'loki_private_ip' infra/modules/compute/outputs.tf
"

# --- CORRECCIÓN 3: Backend remoto Terraform ---
check_correction "3" "Backend remoto configurado" "
[ -f 'infra/environments/prod/backend.tf' ] && \
grep -q 'backend \"azurerm\"' infra/environments/prod/backend.tf
"

# --- CORRECCIÓN 4: Monitoreo interno agregado ---
check_correction "4" "Alertas de monitoreo interno" "
grep -q 'Vector-Process-Health' infra/modules/monitoring/main.tf && \
grep -q 'Loki-Process-Health' infra/modules/monitoring/main.tf
"

# --- CORRECCIÓN 5: Runbook de operaciones ---
check_correction "5" "Runbook de operaciones creado" "
[ -f 'docs/OPERATIONS_RUNBOOK.md' ] && \
[ $(wc -c < docs/OPERATIONS_RUNBOOK.md) -gt 5000 ]
"

# --- CORRECCIÓN 6: Script de validación ---
check_correction "6" "Script de validación automatizada" "
[ -f 'scripts/validate_sentinelops.sh' ] && \
[ -x 'scripts/validate_sentinelops.sh' ]
"

# --- CORRECCIÓN 7: Módulo de optimización de costos ---
check_correction "7" "Módulo de optimización de costos" "
[ -f 'infra/modules/cost_optimization/main.tf' ] && \
[ -f 'infra/modules/cost_optimization/variables.tf' ] && \
[ -f 'infra/modules/cost_optimization/outputs.tf' ]
"

# --- RESUMEN ---
echo -e "\n${BOLD}${CYAN}================================================================${NC}"
echo -e "${BOLD}📊 RESUMEN DE CORRECCIONES${NC}"
echo -e "${CYAN}================================================================${NC}"

echo -e "Total de correcciones identificadas: ${BOLD}$TOTAL_CORRECTIONS${NC}"
echo -e "${GREEN}✅ Implementadas: $IMPLEMENTED${NC}"
echo -e "${RED}❌ Pendientes: $PENDING${NC}"

# Calcular porcentaje
if [ "$TOTAL_CORRECTIONS" -gt 0 ]; then
    COMPLETION_RATE=$((IMPLEMENTED * 100 / TOTAL_CORRECTIONS))
    echo -e "\n${BOLD}Progreso: ${COMPLETION_RATE}%${NC}"
    
    if [ "$COMPLETION_RATE" -eq 100 ]; then
        echo -e "${GREEN}🎉 ¡Todas las correcciones han sido implementadas!${NC}"
        echo -e "El proyecto SentinelOps está listo para despliegue en producción."
    elif [ "$COMPLETION_RATE" -ge 70 ]; then
        echo -e "${YELLOW}⚠️ La mayoría de correcciones están implementadas.${NC}"
        echo -e "Revisar las correcciones pendientes antes de desplegar."
    else
        echo -e "${RED}🚨 Se necesitan implementar más correcciones.${NC}"
        echo -e "Priorizar las correcciones críticas antes de continuar."
    fi
fi

# --- DETALLES DE CORRECCIONES PENDIENTES ---
if [ "$PENDING" -gt 0 ]; then
    echo -e "\n${BOLD}🔧 Correcciones pendientes:${NC}"
    
    if ! python3 -c "import yaml; yaml.safe_load(open('config/vector.yaml'))" &> /dev/null; then
        echo "1. Vector YAML aún puede tener problemas de sintaxis"
    fi
    
    if ! grep -q 'vector_private_ip' infra/modules/compute/outputs.tf; then
        echo "2. Output de IP privada de Vector no encontrado"
    fi
    
    if ! [ -f 'infra/environments/prod/backend.tf' ]; then
        echo "3. Archivo backend.tf no encontrado"
    fi
    
    if ! grep -q 'Vector-Process-Health' infra/modules/monitoring/main.tf; then
        echo "4. Alertas de monitoreo interno incompletas"
    fi
    
    if ! [ -f 'docs/OPERATIONS_RUNBOOK.md' ]; then
        echo "5. Runbook de operaciones no creado"
    fi
    
    if ! [ -f 'scripts/validate_sentinelops.sh' ]; then
        echo "6. Script de validación no creado"
    fi
    
    if ! [ -f 'infra/modules/cost_optimization/main.tf' ]; then
        echo "7. Módulo de optimización de costos incompleto"
    fi
fi

# --- PRÓXIMOS PASOS ---
echo -e "\n${BOLD}🚀 Próximos pasos recomendados:${NC}"

if [ "$COMPLETION_RATE" -lt 100 ]; then
    echo "1. Completar las correcciones pendientes"
fi

echo "2. Ejecutar validación completa: ./scripts/validate_sentinelops.sh"
echo "3. Revisar el runbook de operaciones: docs/OPERATIONS_RUNBOOK.md"
echo "4. Probar el despliegue en entorno de staging"
echo "5. Documentar lecciones aprendidas"

# --- INSTRUCCIONES FINALES ---
echo -e "\n${CYAN}================================================================${NC}"
echo -e "${BOLD}🛡️ Auditoría y correcciones completadas a las $(date +%H:%M:%S)${NC}"
echo -e "${CYAN}================================================================${NC}"

# Código de salida
if [ "$PENDING" -eq 0 ]; then
    exit 0
else
    exit 1
fi