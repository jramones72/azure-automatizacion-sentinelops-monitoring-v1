# Guía de Instalación y Configuración: Vector y Loki (Tier 2)

Una vez que Terraform finaliza la Fase 1-2 (Foundation) y las Máquinas Virtuales existen en Azure, se debe proceder con la instalación del software en la capa de sistema operativo.

## 🚀 Método Recomendado: Instalación Automatizada (Zero-Touch)

La forma más segura y rápida de instalar el software sin abrir el puerto SSH es utilizando la automatización de Azure CLI. Hemos creado un script interactivo que inyecta la configuración en las VMs de forma remota:

```bash
bash scripts/install_software.sh
```

El script te preguntará si deseas instalar vía **Azure CLI (Opción 1)** o de forma manual. Si eliges la Opción 1, no necesitas hacer nada más.

---

## 🛠️ Método Alternativo: Instalación Manual (Vía SSH)

Esta guía asume que seleccionaste la Opción 2 en el script y te conectaste por SSH a las instancias creadas usando la llave privada generada (`~/.ssh/sentinelops_rsa`).

---

## 1. Instalación en el Aggregator (`vm-vector-prd-eus-001`)

### A. Instalar Vector
Ejecuta el script oficial de instalación en la VM de Vector:

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.vector.dev | bash
```

### B. Aplicar la Configuración de SentinelOps
Copia el archivo que Terraform dejó preparado en tu repositorio local (`config/vector.yaml`) hacia el servidor, e inyecta la conexión al Event Hub:

```bash
# 1. Autenticarse contra el Key Vault localmente para obtener el string
export EVENTHUB_CONNECTION_STRING=$(az keyvault secret show \
  --vault-name "kv-sentinel-prd-001" \
  --name "eventhub-connection-string" \
  --query "value" -o tsv)

# 2. Copiar y reemplazar el archivo de configuración
sudo cp vector.yaml /etc/vector/vector.yaml

# 3. Validar que la configuración VRL (parseo de Ruby) sea correcta
vector validate --config /etc/vector/vector.yaml

# 4. Habilitar y reiniciar el servicio
sudo systemctl enable vector
sudo systemctl restart vector
sudo systemctl status vector
```

---

## 2. Instalación en el Backend (`vm-loki-prd-eus-001`)

### A. Instalar Grafana Loki
En la máquina virtual de Loki, descarga e instala el binario oficial:

```bash
# Descargar Loki v2.9.x
wget https://github.com/grafana/loki/releases/download/v3.0.0/loki-linux-amd64.zip
unzip loki-linux-amd64.zip
sudo mv loki-linux-amd64 /usr/local/bin/loki
sudo chmod +x /usr/local/bin/loki
```

### B. Configuración de Servicio
Crea un archivo de configuración base `/etc/loki/local-config.yaml` optimizado para almacenamiento en el disco SSD Premium (datadisk):

```yaml
auth_enabled: false

server:
  http_listen_port: 3100

ingester:
  lifecycler:
    address: 127.0.0.1
    ring:
      kvstore:
        store: inmemory
      replication_factor: 1
    final_sleep: 0s
  chunk_idle_period: 1h       
  max_chunk_age: 1h           
  chunk_target_size: 1048576  
  chunk_retain_period: 30s    
  max_transfer_retries: 0     

schema_config:
  configs:
    - from: 2020-10-24
      store: boltdb-shipper
      object_store: filesystem
      schema: v11
      index:
        prefix: index_
        period: 24h

storage_config:
  boltdb_shipper:
    active_index_directory: /data/loki/boltdb-shipper-active
    cache_location: /data/loki/boltdb-shipper-cache
    cache_ttl: 24h         
    shared_store: filesystem
  filesystem:
    directory: /data/loki/chunks

limits_config:
  reject_old_samples: true
  reject_old_samples_max_age: 168h
```

### C. Iniciar el Servicio Loki
```bash
# Crear directorio de datos
sudo mkdir -p /data/loki
sudo chown -R $USER:$USER /data/loki

# Crear un servicio systemd para Loki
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
sudo systemctl enable loki
sudo systemctl start loki
```

---

## 3. Instalación en el Origen / Edge (Servidores Ruby)

Si seleccionaste el **Modo Shipper**, debes ejecutar esto en tus servidores origen (webhooks, mirrors, shops):

```bash
# 1. Instalar Vector
curl --proto '=https' --tlsv1.2 -sSf https://sh.vector.dev | bash

# 2. Copiar la configuración Edge
sudo cp config/vector_edge.yaml /etc/vector/vector.yaml

# 3. Iniciar el servicio (el agente empezará a agrupar los stacktraces)
sudo systemctl enable vector
sudo systemctl restart vector
```

✅ **Con esto, la configuración de software está completa y fluyendo hacia Loki.**
