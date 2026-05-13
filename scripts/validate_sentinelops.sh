#!/bin/bash
# ================================================================
# SentinelOps — Script de Validación Automatizada
# Valida que todos los componentes estén funcionando correctamente
# ================================================================

set -euo pipefail

# --- Colores ---
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# --- Variables ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
VALIDATION_LOG="$PROJECT_ROOT/validation_report_$(date +%Y%m%d_%H%M%S).log"

echo -e "${BOLD}${CYAN}================================================================${NC}"
echo -e "${BOLD}${CYAN}  🛡️ SentinelOps — Validación Automatizada del Sistema${NC}"
echo -e "${BOLD}${CYAN}================================================================${NC}"
echo ""

# Inicializar contadores
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0
WARNING_TESTS=0

# Función para registrar resultados
log_result() {
    local test_name="$1"
    local status="$2"
    local message="$3"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    
    case "$status" in
        "PASS")
            echo -e "${GREEN}✅ PASS${NC}: $test_name - $message"
            PASSED_TESTS=$((PASSED_TESTS + 1))
            ;;
        "FAIL")
            echo -e "${RED}❌ FAIL${NC}: $test_name - $message"
            FAILED_TESTS=$((FAILED_TESTS + 1))
            ;;
        "WARN")
            echo -e "${YELLOW}⚠️ WARN${NC}: $test_name - $message"
            WARNING_TESTS=$((WARNING_TESTS + 1))
            ;;
    esac
    
    # Log a archivo
    echo "[$(date +%Y-%m-%dT%H:%M:%S)] $status: $test_name - $message" >> "$VALIDATION_LOG"
}

# Función para verificar comando
check_command() {
    local cmd="$1"
    if command -v "$cmd" &> /dev/null; then
        return 0
    else
        return 1
    fi
}

# --- PRUEBA 1: Verificar herramientas requeridas ---
echo -e "${BOLD}🔧 Verificando herramientas requeridas...${NC}"

if check_command "az"; then
    log_result "Azure CLI" "PASS" "Instalado correctamente"
else
    log_result "Azure CLI" "FAIL" "No instalado. Ejecutar: curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash"
fi

if check_command "terraform"; then
    TERRAFORM_VERSION=$(terraform version -json | jq -r '.terraform_version' 2>/dev/null || echo "unknown")
    log_result "Terraform" "PASS" "Instalado (v$TERRAFORM_VERSION)"
else
    log_result "Terraform" "FAIL" "No instalado. Descargar de: https://www.terraform.io/downloads"
fi

if check_command "jq"; then
    log_result "jq" "PASS" "Instalado correctamente"
else
    log_result "jq" "WARN" "Recomendado para procesamiento JSON. Instalar con: sudo apt-get install jq"
fi

# --- PRUEBA 2: Verificar autenticación Azure ---
echo -e "\n${BOLD}🔐 Verificando autenticación Azure...${NC}"

if az account show &> /dev/null; then
    SUBSCRIPTION_NAME=$(az account show --query "name" -o tsv 2>/dev/null || echo "Desconocida")
    SUBSCRIPTION_ID=$(az account show --query "id" -o tsv 2>/dev/null || echo "Desconocido")
    log_result "Azure Auth" "PASS" "Autenticado en suscripción: $SUBSCRIPTION_NAME ($SUBSCRIPTION_ID)"
else
    log_result "Azure Auth" "FAIL" "No autenticado. Ejecutar: az login"
fi

# --- PRUEBA 3: Verificar archivos de configuración ---
echo -e "\n${BOLD}📁 Verificando archivos de configuración...${NC}"

# Vector config
if [ -f "$PROJECT_ROOT/config/vector.yaml" ]; then
    # Verificar que el YAML es válido
    if python3 -c "import yaml; yaml.safe_load(open('$PROJECT_ROOT/config/vector.yaml'))" &> /dev/null; then
        log_result "Vector Config" "PASS" "Archivo YAML válido"
    else
        log_result "Vector Config" "FAIL" "Archivo YAML inválido. Revisar sintaxis."
    fi
else
    log_result "Vector Config" "FAIL" "Archivo no encontrado: config/vector.yaml"
fi

# Loki config
if [ -f "$PROJECT_ROOT/config/loki.yaml" ]; then
    log_result "Loki Config" "PASS" "Archivo encontrado"
else
    log_result "Loki Config" "WARN" "Archivo no encontrado: config/loki.yaml"
fi

# Terraform files
TF_DIR="$PROJECT_ROOT/infra/environments/prod"
if [ -f "$TF_DIR/main.tf" ]; then
    log_result "Terraform Main" "PASS" "Archivo main.tf encontrado"
else
    log_result "Terraform Main" "FAIL" "Archivo main.tf no encontrado"
fi

if [ -f "$TF_DIR/backend.tf" ]; then
    log_result "Terraform Backend" "PASS" "Configuración de backend encontrada"
else
    log_result "Terraform Backend" "WARN" "backend.tf no encontrado. Considerar usar backend remoto."
fi

# --- PRUEBA 4: Verificar sintaxis Terraform ---
echo -e "\n${BOLD}🏗️ Verificando sintaxis Terraform...${NC}"

cd "$TF_DIR"
if terraform init -backend=false &> /dev/null; then
    log_result "Terraform Init" "PASS" "Inicialización exitosa"
    
    # Validar sintaxis
    if terraform validate &> /dev/null; then
        log_result "Terraform Validate" "PASS" "Sintaxis válida"
    else
        log_result "Terraform Validate" "FAIL" "Errores de sintaxis. Ejecutar: terraform validate"
    fi
else
    log_result "Terraform Init" "FAIL" "Error en inicialización"
fi

# --- PRUEBA 5: Verificar scripts de automatización ---
echo -e "\n${BOLD}⚡ Verificando scripts de automatización...${NC}"

SCRIPTS=("setup.sh" "deploy_by_phase.sh" "discovery.sh" "install_software.sh" "generate_final_report.sh")

for script in "${SCRIPTS[@]}"; do
    if [ -f "$PROJECT_ROOT/scripts/$script" ]; then
        if [ -x "$PROJECT_ROOT/scripts/$script" ]; then
            log_result "Script $script" "PASS" "Ejecutable y presente"
        else
            log_result "Script $script" "WARN" "Presente pero no ejecutable. Ejecutar: chmod +x scripts/$script"
        fi
    else
        log_result "Script $script" "WARN" "No encontrado"
    fi
done

# --- PRUEBA 6: Verificar estructura de módulos ---
echo -e "\n${BOLD}📦 Verificando estructura de módulos...${NC}"

MODULES=("compute" "monitoring" "key_vault" "event_hub" "storage" "notifications" "backup" "governance" "snapshots" "cost_optimization")

for module in "${MODULES[@]}"; do
    MODULE_DIR="$PROJECT_ROOT/infra/modules/$module"
    if [ -d "$MODULE_DIR" ]; then
        if [ -f "$MODULE_DIR/main.tf" ] && [ -f "$MODULE_DIR/variables.tf" ] && [ -f "$MODULE_DIR/outputs.tf" ]; then
            log_result "Módulo $module" "PASS" "Completo (main.tf, variables.tf, outputs.tf)"
        else
            log_result "Módulo $module" "WARN" "Faltan algunos archivos"
        fi
    else
        log_result "Módulo $module" "FAIL" "Directorio no encontrado"
    fi
done

# --- PRUEBA 7: Verificar documentación ---
echo -e "\n${BOLD}📚 Verificando documentación...${NC}"

DOCS=("README.md" "docs/OPERATIONS_RUNBOOK.md" "estimacion_costo/SentinelOps-Azure-Cost-Estimate.md")

for doc in "${DOCS[@]}"; do
    if [ -f "$PROJECT_ROOT/$doc" ]; then
        FILE_SIZE=$(wc -c < "$PROJECT_ROOT/$doc")
        if [ "$FILE_SIZE" -gt 100 ]; then
            log_result "Documentación $doc" "PASS" "Presente y con contenido"
        else
            log_result "Documentación $doc" "WARN" "Presente pero muy pequeño ($FILE_SIZE bytes)"
        fi
    else
        log_result "Documentación $doc" "WARN" "No encontrada"
    fi
done

# --- RESUMEN FINAL ---
echo -e "\n${BOLD}${CYAN}================================================================${NC}"
echo -e "${BOLD}📊 RESUMEN DE VALIDACIÓN${NC}"
echo -e "${CYAN}================================================================${NC}"

echo -e "Total de pruebas: ${BOLD}$TOTAL_TESTS${NC}"
echo -e "${GREEN}✅ Aprobadas: $PASSED_TESTS${NC}"
echo -e "${RED}❌ Falladas: $FAILED_TESTS${NC}"
echo -e "${YELLOW}⚠️ Advertencias: $WARNING_TESTS${NC}"

# Calcular porcentaje
if [ "$TOTAL_TESTS" -gt 0 ]; then
    SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
    echo -e "\n${BOLD}Tasa de éxito: ${SUCCESS_RATE}%${NC}"
    
    if [ "$SUCCESS_RATE" -ge 90 ]; then
        echo -e "${GREEN}🎉 Excelente! El sistema está listo para despliegue.${NC}"
    elif [ "$SUCCESS_RATE" -ge 70 ]; then
        echo -e "${YELLOW}⚠️ Aceptable. Revisar las advertencias antes de desplegar.${NC}"
    else
        echo -e "${RED}🚨 Crítico. Corregir los fallos antes de continuar.${NC}"
    fi
fi

echo -e "\n${BOLD}📄 Log detallado:${NC} $VALIDATION_LOG"

# --- RECOMENDACIONES ---
if [ "$FAILED_TESTS" -gt 0 ]; then
    echo -e "\n${BOLD}🔧 Acciones recomendadas:${NC}"
    
    if grep -q "Azure CLI.*FAIL" "$VALIDATION_LOG"; then
        echo "1. Instalar Azure CLI: curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash"
    fi
    
    if grep -q "Azure Auth.*FAIL" "$VALIDATION_LOG"; then
        echo "2. Autenticarse en Azure: az login"
    fi
    
    if grep -q "Vector Config.*FAIL" "$VALIDATION_LOG"; then
        echo "3. Corregir config/vector.yaml: verificar sintaxis YAML"
    fi
    
    if grep -q "Terraform.*FAIL" "$VALIDATION_LOG"; then
        echo "4. Corregir errores de Terraform: ejecutar 'terraform validate' en infra/environments/prod/"
    fi
fi

echo -e "\n${CYAN}================================================================${NC}"
echo -e "${BOLD}🛡️ Validación completada a las $(date +%H:%M:%S)${NC}"
echo -e "${CYAN}================================================================${NC}"

# Código de salida
if [ "$FAILED_TESTS" -eq 0 ]; then
    exit 0
else
    exit 1
fi