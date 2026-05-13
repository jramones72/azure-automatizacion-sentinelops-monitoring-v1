#!/bin/bash
# ================================================================
# SentinelOps — Setup Local para Preparación del Proyecto
# Instala y configura todo lo necesario para trabajar localmente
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
echo -e "${BOLD}${CYAN}  🛡️ SETUP LOCAL - SentinelOps Project Preparation${NC}"
echo -e "${BOLD}${CYAN}================================================================${NC}"
echo ""

# Detectar sistema operativo
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
elif [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
    OS="windows"
else
    OS="unknown"
fi

echo -e "${BOLD}🌍 Sistema operativo detectado:${NC} $OS"
echo ""

# Función para verificar comando
check_command() {
    local cmd="$1"
    if command -v "$cmd" &> /dev/null; then
        echo -e "${GREEN}✅ $cmd instalado${NC}"
        return 0
    else
        echo -e "${RED}❌ $cmd NO instalado${NC}"
        return 1
    fi
}

# Función para instalar en Linux
install_linux() {
    local package="$1"
    echo -e "${YELLOW}Instalando $package...${NC}"
    sudo apt-get update && sudo apt-get install -y "$package"
}

# Función para instalar en macOS
install_macos() {
    local package="$1"
    echo -e "${YELLOW}Instalando $package...${NC}"
    brew install "$package"
}

# --- PASO 1: Verificar herramientas básicas ---
echo -e "${BOLD}${CYAN}🔧 PASO 1: Verificar herramientas básicas${NC}"
echo -e "${CYAN}------------------------------------------------${NC}"

check_command "git" || {
    echo -e "${YELLOW}Instalando Git...${NC}"
    if [ "$OS" = "linux" ]; then
        sudo apt-get update && sudo apt-get install -y git
    elif [ "$OS" = "macos" ]; then
        brew install git
    elif [ "$OS" = "windows" ]; then
        echo "Por favor instala Git desde: https://git-scm.com/download/win"
    fi
}

check_command "curl" || {
    echo -e "${YELLOW}Instalando curl...${NC}"
    if [ "$OS" = "linux" ]; then
        sudo apt-get install -y curl
    elif [ "$OS" = "macos" ]; then
        brew install curl
    fi
}

check_command "jq" || {
    echo -e "${YELLOW}Instalando jq...${NC}"
    if [ "$OS" = "linux" ]; then
        sudo apt-get install -y jq
    elif [ "$OS" = "macos" ]; then
        brew install jq
    elif [ "$OS" = "windows" ]; then
        echo "Por favor instala jq desde: https://stedolan.github.io/jq/download/"
    fi
}

echo ""

# --- PASO 2: Instalar Azure CLI ---
echo -e "${BOLD}${CYAN}☁️ PASO 2: Instalar Azure CLI${NC}"
echo -e "${CYAN}------------------------------------------------${NC}"

if check_command "az"; then
    echo -e "${GREEN}✅ Azure CLI ya está instalado${NC}"
    AZ_VERSION=$(az version --query '"azure-cli"' -o tsv 2>/dev/null || echo "desconocida")
    echo -e "  Versión: $AZ_VERSION"
else
    echo -e "${YELLOW}Instalando Azure CLI...${NC}"
    
    if [ "$OS" = "linux" ]; then
        # Método recomendado para Linux
        curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
    elif [ "$OS" = "macos" ]; then
        # Método para macOS
        brew update && brew install azure-cli
    elif [ "$OS" = "windows" ]; then
        echo "Por favor instala Azure CLI desde:"
        echo "1. MSI installer: https://aka.ms/installazurecliwindows"
        echo "2. O via winget: winget install Microsoft.AzureCLI"
        echo ""
        echo "Después de instalar, reinicia tu terminal."
    else
        echo "Por favor instala Azure CLI manualmente desde: https://docs.microsoft.com/cli/azure/install-azure-cli"
    fi
    
    # Verificar instalación
    if check_command "az"; then
        echo -e "${GREEN}✅ Azure CLI instalado exitosamente${NC}"
    else
        echo -e "${RED}❌ Error instalando Azure CLI${NC}"
        echo "Por favor instálalo manualmente y reinicia la terminal."
    fi
fi

echo ""

# --- PASO 3: Instalar Terraform ---
echo -e "${BOLD}${CYAN}🏗️ PASO 3: Instalar Terraform${NC}"
echo -e "${CYAN}------------------------------------------------${NC}"

if check_command "terraform"; then
    echo -e "${GREEN}✅ Terraform ya está instalado${NC}"
    TF_VERSION=$(terraform version -json | jq -r '.terraform_version' 2>/dev/null || echo "desconocida")
    echo -e "  Versión: $TF_VERSION"
    
    # Verificar versión mínima
    REQUIRED_VERSION="1.5.0"
    if [[ "$TF_VERSION" != "desconocida" ]]; then
        if [[ "$(printf '%s\n' "$REQUIRED_VERSION" "$TF_VERSION" | sort -V | head -n1)" == "$REQUIRED_VERSION" ]]; then
            echo -e "${GREEN}✅ Versión compatible (>= $REQUIRED_VERSION)${NC}"
        else
            echo -e "${YELLOW}⚠️  Versión antigua ($TF_VERSION). Se recomienda >= $REQUIRED_VERSION${NC}"
        fi
    fi
else
    echo -e "${YELLOW}Instalando Terraform...${NC}"
    
    if [ "$OS" = "linux" ]; then
        # Instalar Terraform en Linux
        wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
        echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
        sudo apt update && sudo apt install -y terraform
    elif [ "$OS" = "macos" ]; then
        # Instalar Terraform en macOS
        brew tap hashicorp/tap
        brew install hashicorp/tap/terraform
    elif [ "$OS" = "windows" ]; then
        echo "Por favor instala Terraform desde:"
        echo "1. Chocolatey: choco install terraform"
        echo "2. O manualmente: https://developer.hashicorp.com/terraform/downloads"
        echo ""
        echo "Asegúrate de agregar Terraform al PATH."
    fi
    
    # Verificar instalación
    if check_command "terraform"; then
        echo -e "${GREEN}✅ Terraform instalado exitosamente${NC}"
    else
        echo -e "${RED}❌ Error instalando Terraform${NC}"
        echo "Por favor instálalo manualmente."
    fi
fi

echo ""

# --- PASO 4: Configurar entorno Python (para validación YAML) ---
echo -e "${BOLD}${CYAN}🐍 PASO 4: Configurar entorno Python${NC}"
echo -e "${CYAN}------------------------------------------------${NC}"

if check_command "python3"; then
    echo -e "${GREEN}✅ Python3 ya está instalado${NC}"
    PYTHON_VERSION=$(python3 --version 2>/dev/null || echo "desconocida")
    echo -e "  Versión: $PYTHON_VERSION"
    
    # Verificar pip
    if check_command "pip3"; then
        echo -e "${GREEN}✅ pip3 instalado${NC}"
        
        # Instalar PyYAML para validación
        echo -e "${YELLOW}Instalando PyYAML para validación de archivos YAML...${NC}"
        pip3 install pyyaml --quiet
        if python3 -c "import yaml" &> /dev/null; then
            echo -e "${GREEN}✅ PyYAML instalado correctamente${NC}"
        else
            echo -e "${YELLOW}⚠️  No se pudo instalar PyYAML. Las validaciones YAML serán limitadas.${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  pip3 no está instalado. Instálalo para validaciones YAML completas.${NC}"
    fi
else
    echo -e "${YELLOW}Python3 no está instalado. Instálalo para validaciones avanzadas:${NC}"
    if [ "$OS" = "linux" ]; then
        echo "  sudo apt-get install -y python3 python3-pip"
    elif [ "$OS" = "macos" ]; then
        echo "  brew install python"
    elif [ "$OS" = "windows" ]; then
        echo "  Descarga desde: https://www.python.org/downloads/"
    fi
fi

echo ""

# --- PASO 5: Configurar Git y clonar repositorio ---
echo -e "${BOLD}${CYAN}📦 PASO 5: Configurar Git${NC}"
echo -e "${CYAN}------------------------------------------------${NC}"

# Configurar Git si no está configurado
if ! git config --global user.name &> /dev/null; then
    echo -e "${YELLOW}Configurando Git...${NC}"
    read -p "Tu nombre para Git: " git_name
    read -p "Tu email para Git: " git_email
    git config --global user.name "$git_name"
    git config --global user.email "$git_email"
    echo -e "${GREEN}✅ Git configurado${NC}"
else
    echo -e "${GREEN}✅ Git ya está configurado${NC}"
    echo -e "  Nombre: $(git config --global user.name)"
    echo -e "  Email: $(git config --global user.email)"
fi

# Configurar alias útiles
git config --global alias.co checkout
git config --global alias.br branch
git config --global alias.ci commit
git config --global alias.st status
git config --global alias.unstage 'reset HEAD --'
git config --global alias.last 'log -1 HEAD'

echo -e "${GREEN}✅ Alias de Git configurados${NC}"
echo ""

# --- PASO 6: Verificar estructura del proyecto ---
echo -e "${BOLD}${CYAN}📁 PASO 6: Verificar estructura del proyecto${NC}"
echo -e "${CYAN}------------------------------------------------${NC}"

PROJECT_ROOT="$(pwd)"
echo -e "Directorio actual: ${BOLD}$PROJECT_ROOT${NC}"
echo ""

# Verificar estructura básica
DIRS=("config" "infra" "scripts" "docs" "report")

for dir in "${DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo -e "${GREEN}✅ Directorio $dir encontrado${NC}"
    else
        echo -e "${RED}❌ Directorio $dir NO encontrado${NC}"
    fi
done

echo ""

# Verificar archivos críticos
FILES=("config/vector.yaml" "infra/environments/prod/main.tf" "README.md" "scripts/validate_sentinelops.sh")

for file in "${FILES[@]}"; do
    if [ -f "$file" ]; then
        echo -e "${GREEN}✅ Archivo $file encontrado${NC}"
    else
        echo -e "${RED}❌ Archivo $file NO encontrado${NC}"
    fi
done

echo ""

# --- PASO 7: Configurar variables de entorno ---
echo -e "${BOLD}${CYAN}🔐 PASO 7: Configurar variables de entorno${NC}"
echo -e "${CYAN}------------------------------------------------${NC}"

# Crear archivo .env.example si no existe
if [ ! -f ".env.example" ]; then
    echo -e "${YELLOW}Creando archivo .env.example...${NC}"
    cat > .env.example << 'EOF'
# Azure Configuration
AZURE_SUBSCRIPTION_ID="your-subscription-id"
AZURE_TENANT_ID="your-tenant-id"

# Event Hub Configuration
EVENTHUB_CONNECTION_STRING="Endpoint=sb://..."

# Notification Configuration
TELEGRAM_BOT_TOKEN="your-telegram-bot-token"
TELEGRAM_CHAT_ID="your-chat-id"
SLACK_WEBHOOK_URL="https://hooks.slack.com/services/..."

# Email Configuration
ADMIN_EMAIL="admin@example.com"
GMAIL_SMTP_USER="user@gmail.com"
GMAIL_SMTP_APP_PASSWORD="your-app-password"

# SSH Configuration
SSH_PUBLIC_KEY="ssh-rsa AAAAB3NzaC1yc2E..."

# Environment
ENVIRONMENT="dev"  # dev, staging, prod
EOF
    echo -e "${GREEN}✅ Archivo .env.example creado${NC}"
else
    echo -e "${GREEN}✅ Archivo .env.example ya existe${NC}"
fi

# Crear .env si no existe
if [ ! -f ".env" ]; then
    echo -e "${YELLOW}Creando archivo .env (copia de .env.example)...${NC}"
    cp .env.example .env
    echo -e "${GREEN}✅ Archivo .env creado${NC}"
    echo -e "${YELLOW}⚠️  IMPORTANTE: Edita el archivo .env con tus valores reales${NC}"
else
    echo -e "${GREEN}✅ Archivo .env ya existe${NC}"
fi

echo ""

# --- PASO 8: Hacer scripts ejecutables ---
echo -e "${BOLD}${CYAN}⚡ PASO 8: Hacer scripts ejecutables${NC}"
echo -e "${CYAN}------------------------------------------------${NC}"

SCRIPTS=("validate_sentinelops.sh" "test_corrections.sh" "test_vector_config.sh" "audit_summary.sh")

for script in "${SCRIPTS[@]}"; do
    if [ -f "scripts/$script" ]; then
        chmod +x "scripts/$script"
        echo -e "${GREEN}✅ Script $script hecho ejecutable${NC}"
    else
        echo -e "${YELLOW}⚠️  Script $script no encontrado${NC}"
    fi
done

echo ""

# --- PASO 9: Configurar autenticación Azure ---
echo -e "${BOLD}${CYAN}🔑 PASO 9: Configurar autenticación Azure${NC}"
echo -e "${CYAN}------------------------------------------------${NC}"

echo -e "${YELLOW}Para autenticarte en Azure, ejecuta:${NC}"
echo "  az login"
echo ""
echo -e "${YELLOW}Para verificar tu autenticación:${NC}"
echo "  az account show"
echo ""
echo -e "${YELLOW}Para listar tus suscripciones:${NC}"
echo "  az account list --output table"
echo ""
echo -e "${YELLOW}Para configurar una suscripción por defecto:${NC}"
echo "  az account set --subscription \"NOMBRE_O_ID_DE_SUSCRIPCION\""

echo ""

# --- PASO 10: Validación final ---
echo -e "${BOLD}${CYAN}🎯 PASO 10: Validación final del setup${NC}"
echo -e "${CYAN}------------------------------------------------${NC}"

echo -e "${BOLD}Herramientas instaladas:${NC}"
check_command "git"
check_command "az"
check_command "terraform"
check_command "python3"
check_command "jq"

echo ""
echo -e "${BOLD}Estructura del proyecto:${NC}"
[ -d "config" ] && echo -e "${GREEN}✅ Directorio config/${NC}" || echo -e "${RED}❌ Falta config/${NC}"
[ -d "infra" ] && echo -e "${GREEN}✅ Directorio infra/${NC}" || echo -e "${RED}❌ Falta infra/${NC}"
[ -d "scripts" ] && echo -e "${GREEN}✅ Directorio scripts/${NC}" || echo -e "${RED}❌ Falta scripts/${NC}"

echo ""
echo -e "${BOLD}Scripts ejecutables:${NC}"
[ -x "scripts/validate_sentinelops.sh" ] && echo -e "${GREEN}✅ validate_sentinelops.sh${NC}" || echo -e "${RED}❌ validate_sentinelops.sh no ejecutable${NC}"
[ -x "scripts/test_corrections.sh" ] && echo -e "${GREEN}✅ test_corrections.sh${NC}" || echo -e "${RED}❌ test_corrections.sh no ejecutable${NC}"

echo ""
echo -e "${BOLD}Archivos de configuración:${NC}"
[ -f ".env" ] && echo -e "${GREEN}✅ .env${NC}" || echo -e "${RED}❌ Falta .env${NC}"
[ -f "config/vector.yaml" ] && echo -e "${GREEN}✅ config/vector.yaml${NC}" || echo -e "${RED}❌ Falta config/vector.yaml${NC}"

echo ""

# --- RESUMEN FINAL ---
echo -e "${BOLD}${CYAN}================================================================${NC}"
echo -e "${BOLD}📋 RESUMEN DEL SETUP LOCAL${NC}"
echo -e "${CYAN}================================================================${NC}"

echo -e "${GREEN}✅ Setup local completado${NC}"
echo ""
echo -e "${BOLD}🚀 Próximos pasos:${NC}"
echo "1. ${BOLD}Editar archivo .env${NC} con tus valores reales"
echo "2. ${BOLD}Autenticarte en Azure:${NC} az login"
echo "3. ${BOLD}Ejecutar validación:${NC} ./scripts/validate_sentinelops.sh"
echo "4. ${BOLD}Probar correcciones:${NC} ./scripts/test_corrections.sh"
echo "5. ${BOLD}Revisar documentación:${NC} CORRECCIONES_RESUMEN.md"
echo ""
echo -e "${BOLD}🔧 Comandos útiles:${NC}"
echo "• Validar proyecto: ./scripts/validate_sentinelops.sh"
echo "• Test Vector YAML: ./scripts/test_vector_config.sh"
echo "• Ver resumen: ./scripts/audit_summary.sh"
echo "• Inicializar Terraform: cd infra/environments/prod && terraform init"
echo ""
echo -e "${BOLD}📚 Documentación:${NC}"
echo "• CORRECCIONES_RESUMEN.md - Resumen de correcciones"
echo "• PLAN_ACCION_FINAL.md - Plan de despliegue"
echo "• docs/OPERATIONS_RUNBOOK.md - Runbook operativo"
echo "• README.md - Documentación principal"
echo ""
echo -e "${CYAN}================================================================${NC}"
echo -e "${BOLD}🛡️ SentinelOps - Setup Local Completado${NC}"
echo -e "${CYAN}================================================================${NC}"