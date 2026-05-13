#!/bin/bash
# ================================================================
# SentinelOps — Setup Interactivo de Deployment
# Autor: Mercately Cloud Engineering
# Descripción: Solicita todos los parámetros necesarios de forma
#              interactiva y genera el terraform.tfvars listo para
#              usar, además de cargar los secrets al Key Vault.
# Uso: bash scripts/setup.sh
# ================================================================

set -euo pipefail

# --- Colores ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# --- Helpers ---
print_header() {
  echo ""
  echo -e "${BOLD}${BLUE}================================================================${NC}"
  echo -e "${BOLD}${BLUE}  $1${NC}"
  echo -e "${BOLD}${BLUE}================================================================${NC}"
  echo ""
}

print_step() {
  echo -e "${CYAN}▶ $1${NC}"
}

print_ok() {
  echo -e "${GREEN}✅ $1${NC}"
}

print_warn() {
  echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
  echo -e "${RED}❌ $1${NC}"
}

ask() {
  local prompt="$1"
  local default="${2:-}"
  local var_name="$3"
  local value

  if [[ -n "$default" ]]; then
    echo -ne "${BOLD}  $prompt ${NC}${YELLOW}[default: $default]${NC}: "
  else
    echo -ne "${BOLD}  $prompt${NC}: "
  fi

  read -r value
  value="${value:-$default}"

  if [[ -z "$value" ]]; then
    print_error "Este campo es obligatorio."
    ask "$prompt" "$default" "$var_name"
    return
  fi

  eval "$var_name='$value'"
}

ask_secret() {
  local prompt="$1"
  local var_name="$2"
  local value

  echo -ne "${BOLD}  $prompt ${NC}${YELLOW}(oculto)${NC}: "
  read -rs value
  echo ""

  if [[ -z "$value" ]]; then
    print_error "Este campo es obligatorio."
    ask_secret "$prompt" "$var_name"
    return
  fi

  eval "$var_name='$value'"
}

ask_choice() {
  local prompt="$1"
  local var_name="$2"
  shift 2
  local options=("$@")
  local choice

  echo -e "${BOLD}  $prompt${NC}"
  for i in "${!options[@]}"; do
    echo -e "    ${CYAN}$(( i + 1 ))${NC}) ${options[$i]}"
  done
  echo -ne "${BOLD}  Tu opción${NC}: "
  read -r choice

  if ! [[ "$choice" =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#options[@]} )); then
    print_error "Opción inválida. Elige entre 1 y ${#options[@]}."
    ask_choice "$prompt" "$var_name" "${options[@]}"
    return
  fi

  eval "$var_name='${options[$(( choice - 1 ))]}'"
}

# ================================================================
print_header "🛡️  SentinelOps — Setup Interactivo de Deployment"
echo -e "  Este asistente configurará todos los parámetros necesarios"
echo -e "  y generará el ${BOLD}terraform.tfvars${NC} listo para desplegar."
echo ""
echo -e "  ${YELLOW}Presiona ENTER para aceptar los valores por defecto.${NC}"
# ================================================================

TFVARS_FILE="infra/environments/prod/terraform.tfvars"

# ================================================================
print_header "📦 BLOQUE 1 — Identidad Azure"
# ================================================================

print_step "Obteniendo datos de tu cuenta Azure..."
if az account show &>/dev/null; then
  AUTO_SUB_ID=$(az account show --query "id" -o tsv)
  AUTO_TENANT_ID=$(az account show --query "tenantId" -o tsv)
  AUTO_SUB_NAME=$(az account show --query "name" -o tsv)
  print_ok "Sesión activa: ${AUTO_SUB_NAME}"
  echo ""
  ask "Subscription ID" "$AUTO_SUB_ID" SUBSCRIPTION_ID
  ask "Tenant ID" "$AUTO_TENANT_ID" TENANT_ID
else
  print_warn "No hay sesión activa. Ejecuta 'az login' primero."
  ask "Subscription ID" "" SUBSCRIPTION_ID
  ask "Tenant ID" "" TENANT_ID
fi

echo ""
print_step "Resource Groups disponibles:"
az group list --query "[].{Nombre:name, Region:location}" --output table 2>/dev/null || true
echo ""
ask "Nombre del Resource Group" "rg-mercately-sentinel" RG_NAME
ask "Región Azure" "eastus" LOCATION

# ================================================================
print_header "🌐 BLOQUE 2 — Red (VNet y Subnet)"
# ================================================================

ask_choice "¿Tienes VNet y Subnet ya creadas en Azure?" NET_OPTION \
  "A) ✅ Sí, ya existen — solo dame los nombres" \
  "B) ❌ No — crearlas desde cero (Terraform las crea)" \
  "C) 🔶 Tengo VNet pero no Subnet"

case "$NET_OPTION" in
  A*)
    print_step "VNets disponibles en ${RG_NAME}:"
    az network vnet list --resource-group "$RG_NAME" --query "[].name" -o table 2>/dev/null || true
    echo ""
    ask "Nombre de la VNet existente" "" VNET_NAME
    print_step "Subnets disponibles:"
    az network vnet subnet list --resource-group "$RG_NAME" --vnet-name "$VNET_NAME" --query "[].name" -o table 2>/dev/null || true
    echo ""
    ask "Nombre de la Subnet existente" "" SUBNET_NAME
    CREATE_NETWORK="false"
    ;;
  B*)
    ask "CIDR de la VNet nueva" "10.10.0.0/16" VNET_CIDR
    ask "CIDR de la Subnet nueva" "10.10.1.0/24" SUBNET_CIDR
    VNET_NAME="vnet-sentinel-prd-eus-001"
    SUBNET_NAME="snet-sentinel-data-001"
    CREATE_NETWORK="true"
    print_ok "Se crearán: VNet ${VNET_NAME} y Subnet ${SUBNET_NAME}"
    ;;
  C*)
    print_step "VNets disponibles en ${RG_NAME}:"
    az network vnet list --resource-group "$RG_NAME" --query "[].name" -o table 2>/dev/null || true
    echo ""
    ask "Nombre de la VNet existente" "" VNET_NAME
    ask "CIDR de la Subnet nueva" "10.10.1.0/24" SUBNET_CIDR
    SUBNET_NAME="snet-sentinel-data-001"
    CREATE_NETWORK="subnet_only"
    print_ok "Se creará la Subnet ${SUBNET_NAME} en ${VNET_NAME}"
    ;;
esac

# ================================================================
print_header "🔑 BLOQUE 3 — Seguridad (SSH Key)"
# ================================================================

ask_choice "¿Tienes una SSH Key pública generada?" SSH_OPTION \
  "A) ✅ Sí — tengo el contenido de la clave pública" \
  "B) ❌ No — generarla ahora"

case "$SSH_OPTION" in
  A*)
    ask "Pega tu clave pública SSH (ssh-rsa AAAA...)" "" SSH_PUBLIC_KEY
    ;;
  B*)
    print_step "Generando SSH Key..."
    SSH_KEY_PATH="$HOME/.ssh/sentinelops_rsa"
    ssh-keygen -t rsa -b 4096 -C "sentinelops@mercately" -f "$SSH_KEY_PATH" -N "" -q
    SSH_PUBLIC_KEY=$(cat "${SSH_KEY_PATH}.pub")
    print_ok "SSH Key generada en: ${SSH_KEY_PATH}"
    print_warn "Guarda la clave privada: ${SSH_KEY_PATH}"
    ;;
esac

# ================================================================
print_header "📧 BLOQUE 4 — Notificaciones"
# ================================================================

# Email Google Workspace
print_step "Configuración de Email (Google Workspace)"
ask "Email de destino para alertas" "it-alerts@mercately.com" ADMIN_EMAIL
ask "Email de envío (cuenta Google Workspace)" "alertas@mercately.com" GMAIL_SMTP_USER
ask_secret "App Password de Google Workspace (16 chars)" GMAIL_APP_PASSWORD

# Telegram
echo ""
ask_choice "¿Tienes configurado el Bot de Telegram?" TG_OPTION \
  "A) ✅ Sí — tengo el Bot Token" \
  "B) ❌ No — placeholder en tfvars (actualizar antes de apply)"

if [[ "$TG_OPTION" == A* ]]; then
  ask_secret "Telegram Bot Token" TELEGRAM_BOT_TOKEN
else
  TELEGRAM_BOT_TOKEN="PENDIENTE"
  print_warn "Configura telegram_bot_token en terraform.tfvars antes del apply."
fi

# Slack
echo ""
ask_choice "¿Tienes configurado el Slack Webhook?" SLACK_OPTION \
  "A) ✅ Sí — tengo la URL del Webhook" \
  "B) ❌ No — lo saltamos por ahora"

if [[ "$SLACK_OPTION" == A* ]]; then
  ask_secret "Slack Webhook URL" SLACK_WEBHOOK_URL
else
  SLACK_WEBHOOK_URL="PENDIENTE"
  print_warn "Recuerda configurar Slack antes del despliegue."
fi

# ================================================================
print_header "🏷️  BLOQUE 5 — Tags de Gobernanza"
# ================================================================

CURRENT_DATE=$(date '+%Y-%m-%d')
print_step "Configurando etiquetas corporativas para Mercately..."
ask "Cliente" "Mercately" TAG_CLIENTE
ask "Departamento" "Engineering-Cloud" TAG_DEPT
ask "Centro de Costo" "IT-Infrastructure-001" TAG_COST_CENTER
ask "Modelo de Facturación (PayAsYouGo/Reserved/Spot)" "PayAsYouGo" TAG_BILLING
print_ok "Fecha de Deployment detectada: ${CURRENT_DATE}"

# ================================================================
print_header "📝 BLOQUE 6 — Generando terraform.tfvars"
# ================================================================

print_step "Escribiendo ${TFVARS_FILE}..."

cat > "$TFVARS_FILE" <<EOF
# ================================================================
# SentinelOps — terraform.tfvars
# Generado automáticamente por scripts/setup.sh
# Fecha: $(date '+%Y-%m-%d %H:%M:%S')
# ⚠️  NO versionar este archivo en Git (.gitignore lo protege)
# ================================================================

# --- IDENTIDAD AZURE ---
subscription_id             = "${SUBSCRIPTION_ID}"
tenant_id                   = "${TENANT_ID}"

# --- INFRAESTRUCTURA ---
existing_resource_group_name = "${RG_NAME}"
existing_vnet_name           = "${VNET_NAME}"
existing_subnet_data_name    = "${SUBNET_NAME}"
location                     = "${LOCATION}"

ssh_public_key = "${SSH_PUBLIC_KEY}"

admin_email             = "${ADMIN_EMAIL}"
gmail_smtp_user         = "${GMAIL_SMTP_USER}"
gmail_smtp_app_password = "${GMAIL_APP_PASSWORD}"
telegram_bot_token      = "${TELEGRAM_BOT_TOKEN}"
slack_webhook_url       = "${SLACK_WEBHOOK_URL}"

# --- TAGS DE GOBERNANZA ---
tags = {
  Cliente       = "${TAG_CLIENTE}"
  Environment   = "prd"
  Department    = "${TAG_DEPT}"
  CostCenter    = "${TAG_COST_CENTER}"
  BillingModel  = "${TAG_BILLING}"
  DeploymentDay = "${CURRENT_DATE}"
  Project       = "SentinelOps"
  ManagedBy     = "Terraform"
}
EOF

print_ok "terraform.tfvars generado correctamente."

# ================================================================
print_header "🔐 BLOQUE 7 — Cargando Secrets al Key Vault (opcional)"
# ================================================================

KV_NAME="kv-sentinel-prd-001"

print_step "Verificando si el Key Vault existe..."
if az keyvault show --name "$KV_NAME" &>/dev/null; then
  print_ok "Key Vault encontrado: ${KV_NAME}"

  print_step "Cargando Gmail App Password..."
  az keyvault secret set --vault-name "$KV_NAME" \
    --name "gmail-smtp-app-password" --value "$GMAIL_APP_PASSWORD" --output none
  print_ok "gmail-smtp-app-password → Key Vault"

  if [[ "$TELEGRAM_BOT_TOKEN" != "PENDIENTE" ]]; then
    az keyvault secret set --vault-name "$KV_NAME" \
      --name "telegram-bot-token" --value "$TELEGRAM_BOT_TOKEN" --output none
    print_ok "telegram-bot-token → Key Vault"
  fi

  if [[ "$SLACK_WEBHOOK_URL" != "PENDIENTE" ]]; then
    az keyvault secret set --vault-name "$KV_NAME" \
      --name "slack-webhook-url" --value "$SLACK_WEBHOOK_URL" --output none
    print_ok "slack-webhook-url → Key Vault"
  fi
else
  print_warn "Key Vault aún no existe (se creará en terraform apply)."
  print_warn "Ejecuta este script nuevamente después del primer apply para cargar los secrets."
fi

# ================================================================
print_header "🚀 ¡Todo listo! Próximos pasos"
# ================================================================

echo -e "  ${GREEN}1.${NC} Revisa el archivo generado:"
echo -e "     ${CYAN}cat ${TFVARS_FILE}${NC}"
echo ""
echo -e "  ${GREEN}2.${NC} Inicializa Terraform:"
echo -e "     ${CYAN}cd infra/environments/prod && terraform init${NC}"
echo ""
echo -e "  ${GREEN}3.${NC} Valida el plan:"
echo -e "     ${CYAN}terraform plan${NC}"
echo ""
echo -e "  ${GREEN}4.${NC} Despliega por fases:"
echo -e "     ${CYAN}bash scripts/deploy_by_phase.sh 1${NC}"
echo ""
echo -e "  ${BOLD}${GREEN}SentinelOps está listo para proteger Mercately. 🛡️${NC}"
echo ""
