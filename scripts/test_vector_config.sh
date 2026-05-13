#!/bin/bash
# ================================================================
# SentinelOps — Test Específico de Configuración Vector YAML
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
echo -e "${BOLD}${CYAN}  🛡️ Test de Configuración Vector YAML${NC}"
echo -e "${BOLD}${CYAN}================================================================${NC}"
echo ""

# Variables
VECTOR_YAML="config/vector.yaml"
TEST_LOG="/tmp/vector_yaml_test_$(date +%s).log"

# Función para test
test_yaml() {
    local test_name="$1"
    local command="$2"
    
    echo -n "Testing: $test_name... "
    if eval "$command" 2>&1 | tee -a "$TEST_LOG" | tail -1 | grep -q "PASS"; then
        echo -e "${GREEN}PASS${NC}"
        return 0
    else
        echo -e "${RED}FAIL${NC}"
        return 1
    fi
}

# Limpiar log anterior
> "$TEST_LOG"

echo -e "${BOLD}🔍 Verificando archivo config/vector.yaml...${NC}"
echo ""

# Test 1: Archivo existe
if [ -f "$VECTOR_YAML" ]; then
    echo -e "${GREEN}✅ Archivo existe${NC}"
    echo "  Tamaño: $(wc -c < "$VECTOR_YAML") bytes"
    echo "  Líneas: $(wc -l < "$VECTOR_YAML")"
else
    echo -e "${RED}❌ Archivo no existe${NC}"
    exit 1
fi

echo ""

# Test 2: Estructura básica YAML
echo -e "${BOLD}📄 Verificando estructura YAML...${NC}"

# Verificar que tiene las secciones principales
SECTIONS=("sources:" "transforms:" "sinks:")

for section in "${SECTIONS[@]}"; do
    if grep -q "^$section" "$VECTOR_YAML"; then
        echo -e "  ${GREEN}✅ Sección '$section' encontrada${NC}"
    else
        echo -e "  ${RED}❌ Sección '$section' NO encontrada${NC}"
    fi
done

echo ""

# Test 3: Expresión regular corregida
echo -e "${BOLD}🔤 Verificando expresión regular corregida...${NC}"

REGEX_PATTERN="parse_regex.*r'^\\[.*\\]'"

if grep -q "$REGEX_PATTERN" "$VECTOR_YAML"; then
    echo -e "  ${GREEN}✅ Expresión regular encontrada${NC}"
    
    # Mostrar la línea completa
    REGEX_LINE=$(grep "$REGEX_PATTERN" "$VECTOR_YAML")
    echo "  Línea: $REGEX_LINE"
    
    # Verificar que está completa (no truncada)
    if [[ "$REGEX_LINE" == *") ?? {}"* ]]; then
        echo -e "  ${GREEN}✅ Expresión regular COMPLETA${NC}"
    else
        echo -e "  ${RED}❌ Expresión regular posiblemente truncada${NC}"
    fi
else
    echo -e "  ${RED}❌ Expresión regular NO encontrada${NC}"
fi

echo ""

# Test 4: Variables de entorno
echo -e "${BOLD}🌐 Verificando variables de entorno...${NC}"

if grep -q '\${EVENTHUB_CONNECTION_STRING}' "$VECTOR_YAML"; then
    echo -e "  ${GREEN}✅ Variable EVENTHUB_CONNECTION_STRING encontrada${NC}"
else
    echo -e "  ${YELLOW}⚠️  Variable EVENTHUB_CONNECTION_STRING NO encontrada${NC}"
fi

echo ""

# Test 5: Configuración de sinks
echo -e "${BOLD}🎯 Verificando configuración de sinks...${NC}"

if grep -q 'type: "loki"' "$VECTOR_YAML"; then
    echo -e "  ${GREEN}✅ Sink Loki configurado${NC}"
    
    # Verificar endpoint
    if grep -q 'endpoint: "http://loki-internal:3100"' "$VECTOR_YAML"; then
        echo -e "  ${GREEN}✅ Endpoint Loki correcto${NC}"
    else
        echo -e "  ${YELLOW}⚠️  Endpoint Loki diferente al esperado${NC}"
    fi
else
    echo -e "  ${RED}❌ Sink Loki NO configurado${NC}"
fi

echo ""

# Test 6: Validación manual de YAML (simple)
echo -e "${BOLD}🧪 Validación manual de sintaxis...${NC}"

# Contar llaves y corchetes (aproximación simple)
OPEN_BRACES=$(grep -o '{' "$VECTOR_YAML" | wc -l)
CLOSE_BRACES=$(grep -o '}' "$VECTOR_YAML" | wc -l)

if [ "$OPEN_BRACES" -eq "$CLOSE_BRACES" ]; then
    echo -e "  ${GREEN}✅ Llaves balanceadas ($OPEN_BRACES/{$CLOSE_BRACES})${NC}"
else
    echo -e "  ${RED}❌ Llaves DESBALANCEADAS ($OPEN_BRACES/{$CLOSE_BRACES})${NC}"
fi

# Verificar indentación consistente
INDENT_PROBLEMS=$(grep -n '^[[:space:]]*[^[:space:]#-]' "$VECTOR_YAML" | grep -v '^[[:space:]]*[a-z]' || true)

if [ -z "$INDENT_PROBLEMS" ]; then
    echo -e "  ${GREEN}✅ Indentación consistente${NC}"
else
    echo -e "  ${YELLOW}⚠️  Posibles problemas de indentación${NC}"
    echo "$INDENT_PROBLEMS" | head -5 | while read line; do
        echo "    Línea $line"
    done
fi

echo ""

# Test 7: Contenido VRL (Vector Remap Language)
echo -e "${BOLD}💻 Verificando código VRL...${NC}"

VRL_FUNCTIONS=("parse_json" "parse_regex" "merge" "to_int")

for func in "${VRL_FUNCTIONS[@]}"; do
    if grep -q "$func" "$VECTOR_YAML"; then
        echo -e "  ${GREEN}✅ Función VRL '$func' encontrada${NC}"
    else
        echo -e "  ${YELLOW}⚠️  Función VRL '$func' NO encontrada${NC}"
    fi
done

echo ""

# Test 8: Metadata y tags
echo -e "${BOLD}🏷️ Verificando metadata...${NC}"

if grep -q 'metadata.project = "Mercately-SentinelOps"' "$VECTOR_YAML"; then
    echo -e "  ${GREEN}✅ Metadata del proyecto configurada${NC}"
else
    echo -e "  ${YELLOW}⚠️  Metadata del proyecto NO configurada${NC}"
fi

echo ""

# RESUMEN FINAL
echo -e "${BOLD}${CYAN}================================================================${NC}"
echo -e "${BOLD}📊 RESUMEN DEL TEST${NC}"
echo -e "${CYAN}================================================================${NC}"

# Contar tests
TOTAL_TESTS=8
PASSED_TESTS=0
FAILED_TESTS=0

# Evaluación simple basada en los checks anteriores
if [ -f "$VECTOR_YAML" ]; then PASSED_TESTS=$((PASSED_TESTS + 1)); else FAILED_TESTS=$((FAILED_TESTS + 1)); fi
if grep -q "^sources:" "$VECTOR_YAML"; then PASSED_TESTS=$((PASSED_TESTS + 1)); else FAILED_TESTS=$((FAILED_TESTS + 1)); fi
if grep -q "$REGEX_PATTERN" "$VECTOR_YAML"; then PASSED_TESTS=$((PASSED_TESTS + 1)); else FAILED_TESTS=$((FAILED_TESTS + 1)); fi
if grep -q '\${EVENTHUB_CONNECTION_STRING}' "$VECTOR_YAML"; then PASSED_TESTS=$((PASSED_TESTS + 1)); else FAILED_TESTS=$((FAILED_TESTS + 1)); fi
if grep -q 'type: "loki"' "$VECTOR_YAML"; then PASSED_TESTS=$((PASSED_TESTS + 1)); else FAILED_TESTS=$((FAILED_TESTS + 1)); fi
if [ "$OPEN_BRACES" -eq "$CLOSE_BRACES" ]; then PASSED_TESTS=$((PASSED_TESTS + 1)); else FAILED_TESTS=$((FAILED_TESTS + 1)); fi
if grep -q "parse_json" "$VECTOR_YAML"; then PASSED_TESTS=$((PASSED_TESTS + 1)); else FAILED_TESTS=$((FAILED_TESTS + 1)); fi
if grep -q 'metadata.project' "$VECTOR_YAML"; then PASSED_TESTS=$((PASSED_TESTS + 1)); else FAILED_TESTS=$((FAILED_TESTS + 1)); fi

echo -e "Total de tests: ${BOLD}$TOTAL_TESTS${NC}"
echo -e "${GREEN}✅ Aprobados: $PASSED_TESTS${NC}"
echo -e "${RED}❌ Fallados: $FAILED_TESTS${NC}"

SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
echo -e "\n${BOLD}Tasa de éxito: ${SUCCESS_RATE}%${NC}"

if [ "$SUCCESS_RATE" -ge 90 ]; then
    echo -e "${GREEN}🎉 Configuración Vector YAML VALIDADA${NC}"
    echo -e "El archivo está listo para uso en producción."
elif [ "$SUCCESS_RATE" -ge 70 ]; then
    echo -e "${YELLOW}⚠️ Configuración Vector YAML ACEPTABLE${NC}"
    echo -e "Revisar los warnings antes de desplegar."
else
    echo -e "${RED}🚨 Configuración Vector YAML CON PROBLEMAS${NC}"
    echo -e "Corregir los issues antes de continuar."
fi

echo ""
echo -e "${BOLD}📄 Log detallado:${NC} $TEST_LOG"
echo -e "${BOLD}📁 Archivo probado:${NC} $VECTOR_YAML"

echo -e "\n${CYAN}================================================================${NC}"
echo -e "${BOLD}🛡️ Test completado a las $(date +%H:%M:%S)${NC}"
echo -e "${CYAN}================================================================${NC}"

# Código de salida
if [ "$SUCCESS_RATE" -ge 80 ]; then
    exit 0
else
    exit 1
fi