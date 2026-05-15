#!/bin/bash
# SentinelOps Discovery Script - Full Cloud Assessment
# Objetivo: Inventariar TODO (VMs detalladas, Redes, PaaS, Advisor, FinOps, Observabilidad)

set -euo pipefail

USER_HOME_WIN="/mnt/c/Users/Jose Ramones"
USER_HOME_BASH="/c/Users/Jose Ramones"
if [[ -d "$USER_HOME_WIN/bin" ]]; then export PATH="$PATH:$USER_HOME_WIN/bin"; elif [[ -d "$USER_HOME_BASH/bin" ]]; then export PATH="$PATH:$USER_HOME_BASH/bin"; fi
WINGET_JQ_WIN="/mnt/c/Users/Jose Ramones/AppData/Local/Microsoft/WinGet/Packages/jqlang.jq_Microsoft.Winget.Source_8wekyb3d8bbwe"
WINGET_JQ_BASH="/c/Users/Jose Ramones/AppData/Local/Microsoft/WinGet/Packages/jqlang.jq_Microsoft.Winget.Source_8wekyb3d8bbwe"
if [[ -d "$WINGET_JQ_WIN" ]]; then export PATH="$PATH:$WINGET_JQ_WIN"; elif [[ -d "$WINGET_JQ_BASH" ]]; then export PATH="$PATH:$WINGET_JQ_BASH"; fi

OUTPUT_DIR="./inventory/outputs"
DATE=$(date +%d_%m_%Y_%H_%M_%S)
mkdir -p $OUTPUT_DIR

echo "--- Iniciando FULL Cloud Assessment (Auditoría Maestra) ---"

# 1. Básicos de Observabilidad
echo "[1/10] Ejecutando Inventario General y Brechas Base..."
az graph query -q "Resources | project name, type, resourceGroup, location, tags | order by type asc" --first 1000 --output json > $OUTPUT_DIR/inventory_$DATE.json
az graph query -q "Resources | where isnotnull(tags) == false or tags['Project'] == '' | project name, type, resourceGroup" --first 1000 --output json > $OUTPUT_DIR/gaps_tags_$DATE.json
az graph query -q "Resources | where type =~ 'Microsoft.Compute/virtualMachines' | extend hasAMA = isnotnull(properties.resources) | where hasAMA == false | project name, resourceGroup" --first 1000 --output json > $OUTPUT_DIR/gaps_ama_$DATE.json
az graph query -q "Resources | where type in~ ('Microsoft.Compute/virtualMachines','Microsoft.Sql/servers') | project name, type, resourceGroup" --first 1000 --output json > $OUTPUT_DIR/gaps_diag_$DATE.json

# 2. Backups y Alertas
echo "[2/10] Inventariando Políticas de Backup y Alertas..."
az graph query -q "Resources | where type =~ 'microsoft.recoveryservices/vaults/backupfabrics/protectioncontainers/protecteditems' | project name, properties.protectionState, properties.sourceResourceId" --first 1000 --output json > $OUTPUT_DIR/backups_$DATE.json
az graph query -q "Resources | where type in~ ('microsoft.insights/metricalerts', 'microsoft.insights/scheduledqueryrules') | project name, type, properties.description, properties.enabled" --first 1000 --output json > $OUTPUT_DIR/alerts_$DATE.json

# 3. VMs Detalladas (OS, Size, Disks)
echo "[3/10] Extrayendo Anatomía de Máquinas Virtuales..."
az graph query -q "Resources | where type =~ 'Microsoft.Compute/virtualMachines' | project name, tags, location, resourceGroup, properties.hardwareProfile.vmSize, properties.storageProfile.osDisk.osType, properties.networkProfile, properties.storageProfile.imageReference" --first 1000 --output json > $OUTPUT_DIR/vms_detail_$DATE.json

# 4. Redes (VNETs, Subnets, NSGs, Public IPs)
echo "[4/10] Mapeando Topología de Redes y Seguridad..."
az graph query -q "Resources | where type in~ ('Microsoft.Network/virtualNetworks', 'Microsoft.Network/networkSecurityGroups', 'Microsoft.Network/routeTables', 'Microsoft.Network/publicIPAddresses', 'Microsoft.Network/natGateways') | project name, type, location, resourceGroup, properties" --first 1000 --output json > $OUTPUT_DIR/networks_$DATE.json

# 5. PaaS y Tráfico (LBs, Storage, WebApps, Functions)
echo "[5/10] Descubriendo Servicios PaaS y Balanceadores..."
az graph query -q "Resources | where type in~ ('Microsoft.Storage/storageAccounts', 'Microsoft.Web/sites', 'Microsoft.Network/loadBalancers', 'Microsoft.Network/applicationGateways') | project name, type, location, resourceGroup, properties" --first 1000 --output json > $OUTPUT_DIR/paas_$DATE.json

# 6. Azure Advisor y FinOps
echo "[6/10] Consultando Recomendaciones de Azure Advisor..."
az graph query -q "advisorresources | where type =~ 'microsoft.advisor/recommendations' | project name, properties.category, properties.impact, properties.shortDescription" --first 1000 --output json > $OUTPUT_DIR/advisor_$DATE.json || echo "{ \"data\": [] }" > $OUTPUT_DIR/advisor_$DATE.json

# 7. Apagados Automáticos
echo "[7/10] Verificando Reglas de Apagado Automático..."
az graph query -q "Resources | where type =~ 'microsoft.devtestlab/schedules' | project name, properties.status, properties.targetResourceId" --first 1000 --output json > $OUTPUT_DIR/schedules_$DATE.json

# 8. Entra ID / RBAC (Asignaciones de Roles)
echo "[8/10] Extrayendo Asignaciones de Roles (RBAC)..."
az graph query -q "authorizationresources | where type =~ 'microsoft.authorization/roleassignments' | project name, properties.principalType, properties.roleDefinitionId" --first 1000 --output json > $OUTPUT_DIR/rbac_$DATE.json || echo "{ \"data\": [] }" > $OUTPUT_DIR/rbac_$DATE.json

# 9. Construcción de Reporte Avanzado
NODE_CMD="node"
if ! command -v node &> /dev/null && command -v node.exe &> /dev/null; then NODE_CMD="node.exe"; fi

if command -v $NODE_CMD &> /dev/null; then
    echo "[9/10] Construyendo Análisis Documental HTML (Node.js)..."
    $NODE_CMD scripts/generate_report.js "$DATE"

    echo "[10/10] Renderizando Mapa Arquitectónico (Mermaid)..."
    $NODE_CMD scripts/generate_architecture_map.js "$DATE"
    
    echo "[11/11] Renderizando PDF Final Institucional (Edge Headless)..."
    "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" --headless --disable-gpu --print-to-pdf="$OUTPUT_DIR/Mercately_Cloud_Assessment_${DATE}_FINAL.pdf" "file://$(pwd)/$OUTPUT_DIR/Mercately_Cloud_Assessment_$DATE.html"
else
    echo "⚠️ Node.js no detectado. Saltando el Reporte Avanzado."
fi

echo "--- Cloud Assessment Finalizado. Archivos en $OUTPUT_DIR ---"
