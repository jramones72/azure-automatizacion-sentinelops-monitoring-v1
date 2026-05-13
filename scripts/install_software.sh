#!/bin/bash
# ================================================================
# SentinelOps — Instalación Interactiva de Software (Tier 2)
# Descripción: Instala Vector y Loki en las VMs usando Azure CLI o SSH
# ================================================================

set -euo pipefail

# --- Colores ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo -e "${BOLD}${CYAN}================================================================${NC}"
echo -e "${BOLD}${CYAN}  📦 SentinelOps — Instalación de Software (Tier 2)${NC}"
echo -e "${BOLD}${CYAN}================================================================${NC}"
echo ""

# Obtener variables básicas (RG Name asumiendo los valores por defecto del tfvars)
RG_NAME="rg-mercately-prod"
VECTOR_VM="vm-vector-prd-eus-001"
LOKI_VM="vm-loki-prd-eus-001"

echo -e "  ¿Cómo deseas instalar Vector y Loki en las VMs de Azure?"
echo -e "    ${CYAN}1)${NC} Azure CLI (Recomendado - Zero Touch / 100% Remoto)"
echo -e "    ${CYAN}2)${NC} SSH (Manual - Entrando servidor por servidor)"
echo ""
echo -ne "${BOLD}  Tu opción (1 o 2): ${NC}"
read -r INSTALL_MODE

if [[ "$INSTALL_MODE" == "1" ]]; then
  echo ""
  echo -e "${GREEN}▶ Iniciando instalación Zero-Touch vía Azure CLI (Run Command)...${NC}"
  
  # 1. Instalar Loki
  echo -e "${YELLOW}⏳ [1/2] Instalando Grafana Loki en ${LOKI_VM}...${NC}"
  LOKI_CONFIG_B64=$(base64 -w 0 config/loki.yaml)
  
  az vm run-command invoke \
    --resource-group "$RG_NAME" \
    --name "$LOKI_VM" \
    --command-id RunShellScript \
    --scripts "
      # Descargar Loki
      wget -q https://github.com/grafana/loki/releases/download/v2.9.2/loki-linux-amd64.zip
      unzip -q -o loki-linux-amd64.zip
      sudo mv loki-linux-amd64 /usr/local/bin/loki
      sudo chmod +x /usr/local/bin/loki
      
      # Inyectar configuración
      sudo mkdir -p /etc/loki /data/loki
      sudo chown -R \$USER:\$USER /data/loki
      echo '$LOKI_CONFIG_B64' | base64 -d | sudo tee /etc/loki/local-config.yaml > /dev/null
      
      # Crear y arrancar servicio
      sudo bash -c 'cat > /etc/systemd/system/loki.service <<EOF
[Unit]
Description=Loki service
After=network.target

[Service]
Type=simple
User=root
ExecStart=/usr/local/bin/loki -config.file=/etc/loki/local-config.yaml
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF'
      sudo systemctl daemon-reload
      sudo systemctl enable loki --now
    " > /dev/null
  echo -e "${GREEN}✅ Loki instalado e iniciado correctamente.${NC}"

  # 2. Instalar Vector
  echo -e "${YELLOW}⏳ [2/2] Instalando Vector Aggregator en ${VECTOR_VM}...${NC}"
  VECTOR_CONFIG_B64=$(base64 -w 0 config/vector.yaml)

  az vm run-command invoke \
    --resource-group "$RG_NAME" \
    --name "$VECTOR_VM" \
    --command-id RunShellScript \
    --scripts "
      # Instalar binario de Vector
      curl --proto '=https' --tlsv1.2 -sSf https://sh.vector.dev | bash -s -- -y
      
      # Inyectar configuración base64
      sudo mkdir -p /etc/vector
      echo '$VECTOR_CONFIG_B64' | base64 -d | sudo tee /etc/vector/vector.yaml > /dev/null
      
      # Reiniciar servicio
      sudo systemctl enable vector --now
      sudo systemctl restart vector
    " > /dev/null
  
  echo -e "${GREEN}✅ Vector instalado e iniciado correctamente.${NC}"
  echo ""
  echo -e "${BOLD}🎉 ¡Instalación de Software completada con éxito vía Azure CLI!${NC}"

elif [[ "$INSTALL_MODE" == "2" ]]; then
  echo ""
  echo -e "${YELLOW}▶ Modo Manual (SSH) seleccionado.${NC}"
  echo -e "  Para realizar la instalación manualmente, por favor abre el archivo de documentación:"
  echo -e "  ${BOLD}cat docs/SOFTWARE_INSTALLATION.md${NC}"
  echo -e "  Y sigue los comandos paso a paso dentro de tus servidores."
else
  echo -e "${RED}❌ Opción inválida. Saliendo.${NC}"
  exit 1
fi
