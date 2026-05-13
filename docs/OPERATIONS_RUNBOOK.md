# 🛡️ SentinelOps — Runbook de Operaciones

## 📋 Índice
1. [Escalado de Event Hub](#escalado-de-event-hub)
2. [Restauración desde Backup](#restauración-desde-backup)
3. [Troubleshooting de Vector](#troubleshooting-de-vector)
4. [Troubleshooting de Loki](#troubleshooting-de-loki)
5. [Rotación de Credenciales](#rotación-de-credenciales)
6. [Escalado de VMs](#escalado-de-vms)
7. [Monitoreo y Alertas](#monitoreo-y-alertas)
8. [Procedimientos de Emergencia](#procedimientos-de-emergencia)

---

## 1. Escalado de Event Hub

### Detectar necesidad de escalado
```bash
# Ver métricas de throttling
az monitor metrics list \
  --resource /subscriptions/{sub-id}/resourceGroups/{rg}/providers/Microsoft.EventHub/namespaces/{eh-namespace} \
  --metric ThrottledRequests \
  --interval PT5M \
  --output table

# Ver Throughput Units utilizadas
az monitor metrics list \
  --resource /subscriptions/{sub-id}/resourceGroups/{rg}/providers/Microsoft.EventHub/namespaces/{eh-namespace} \
  --metric IncomingMessages \
  --interval PT1H \
  --output table
```

### Escalar manualmente (durante picos)
```bash
# Aumentar TUs a 5 (máximo para Standard)
az eventhubs namespace update \
  --name evhns-obs-prd-eus-001 \
  --resource-group rg-mercately-prod \
  --sku Standard \
  --capacity 5

# Verificar auto-inflate configurado (debería escalar automáticamente)
az eventhubs namespace show \
  --name evhns-obs-prd-eus-001 \
  --resource-group rg-mercately-prod \
  --query '{"Auto-inflate": .isAutoInflateEnabled, "Max TUs": .maximumThroughputUnits}'
```

### Post-escalado (reducir después del pico)
```bash
# Reducir a 1 TU después de 24h sin picos
az eventhubs namespace update \
  --name evhns-obs-prd-eus-001 \
  --resource-group rg-mercately-prod \
  --capacity 1
```

---

## 2. Restauración desde Backup

### Identificar punto de restauración
```bash
# Listar puntos de restauración disponibles
az backup recoverypoint list \
  --vault-name rsv-sentinel-prd-001 \
  --resource-group rg-mercately-prod \
  --container-name "IaasVMContainer;iaasvmcontainerv2;rg-mercately-prod;vm-vector-prd-eus-001" \
  --item-name "vm-vector-prd-eus-001" \
  --output table
```

### Restaurar VM completa
```bash
# Restaurar al último punto
az backup restore restore-disks \
  --vault-name rsv-sentinel-prd-001 \
  --resource-group rg-mercately-prod \
  --container-name "IaasVMContainer;iaasvmcontainerv2;rg-mercately-prod;vm-vector-prd-eus-001" \
  --item-name "vm-vector-prd-eus-001" \
  --rp-name "Latest" \
  --storage-account stobsprdeus001 \
  --target-resource-group rg-mercately-prod \
  --restore-to-staging-storage-account
```

### Monitorear progreso de restauración
```bash
# Ver trabajos de restauración en progreso
az backup job list \
  --vault-name rsv-sentinel-prd-001 \
  --resource-group rg-mercately-prod \
  --status InProgress \
  --output table

# Ver detalles de un trabajo específico
az backup job show \
  --vault-name rsv-sentinel-prd-001 \
  --resource-group rg-mercately-prod \
  --name {job-name}
```

---

## 3. Troubleshooting de Vector

### Verificar estado del servicio
```bash
# Conectarse a la VM (via Azure Bastion o VPN)
ssh adminops@vm-vector-prd-eus-001

# Ver estado del servicio Vector
sudo systemctl status vector

# Ver logs del servicio
sudo journalctl -u vector -f --since "10 minutes ago"

# Ver configuración actual
sudo cat /etc/vector/vector.yaml
```

### Diagnosticar problemas de conexión
```bash
# Test conexión a Event Hub (desde la VM)
# Instalar herramientas Azure si no existen
curl -H "Authorization: $(az account get-access-token --resource https://eventhubs.azure.net --query accessToken -o tsv)" \
  "https://{eh-namespace}.servicebus.windows.net/{eventhub}/messages"

# Ver métricas de Vector (si está exponiendo métricas)
curl http://localhost:8686/metrics 2>/dev/null | grep vector_events
```

### Reiniciar servicio
```bash
# Reinicio seguro (drena conexiones)
sudo systemctl restart vector

# Verificar que se reinició correctamente
sleep 10
sudo systemctl status vector
```

---

## 4. Troubleshooting de Loki

### Verificar estado del servicio
```bash
# Conectarse a la VM Loki
ssh adminops@vm-loki-prd-eus-001

# Ver estado del servicio
sudo systemctl status loki

# Ver logs
sudo journalctl -u loki -f --since "10 minutes ago"

# Ver uso de almacenamiento
df -h /data/loki
du -sh /data/loki/*
```

### Diagnosticar problemas de almacenamiento
```bash
# Ver métricas de Loki
curl http://localhost:3100/metrics 2>/dev/null | grep -E "(loki_ingester|log_messages)"

# Ver readiness probe
curl http://localhost:3100/ready

# Ver health check
curl http://localhost:3100/health
```

### Limpiar espacio si es necesario
```bash
# Ver retention configurado
sudo grep -A5 -B5 "retention" /etc/loki/local-config.yaml

# Forzar compaction (si está habilitado)
# Loki maneja retention automáticamente según configuración
```

---

## 5. Rotación de Credenciales

### Rotar Managed Identity permissions
```bash
# Ver identidades actuales
az vm identity show \
  --name vm-vector-prd-eus-001 \
  --resource-group rg-mercately-prod

# Rotar (eliminar y recrear) - requiere recrear VM
# Alternativa: usar User-Assigned Managed Identity
```

### Rotar secrets en Key Vault
```bash
# Generar nuevo token de Telegram
# 1. Ir a @BotFather en Telegram
# 2. Usar comando /token
# 3. Actualizar en Key Vault

az keyvault secret set \
  --vault-name kv-sentinel-prd-001 \
  --name telegram-bot-token \
  --value "NUEVO_TOKEN_AQUI" \
  --tags "rotated=$(date +%Y-%m-%d)"

# Rotar webhook de Slack
# 1. Ir a api.slack.com/apps
# 2. Regenerar webhook URL
# 3. Actualizar en Key Vault

az keyvault secret set \
  --vault-name kv-sentinel-prd-001 \
  --name slack-webhook-url \
  --value "NUEVA_URL_AQUI" \
  --tags "rotated=$(date +%Y-%m-%d)"
```

### Aplicar cambios sin downtime
```bash
# Las VMs obtienen secrets via Managed Identity
# Al rotar secrets, las VMs seguirán usando la versión antigua hasta:
# 1. Reinicio del servicio Vector/Loki, O
# 2. Expiración de cache (normalmente 1-2 horas)

# Forzar recarga (reiniciar servicios)
ssh adminops@vm-vector-prd-eus-001 "sudo systemctl restart vector"
ssh adminops@vm-loki-prd-eus-001 "sudo systemctl restart loki"
```

---

## 6. Escalado de VMs

### Escalar verticalmente (más CPU/RAM)
```bash
# Detener VM
az vm deallocate \
  --name vm-vector-prd-eus-001 \
  --resource-group rg-mercately-prod

# Cambiar tamaño (ej: de B2s a B4ms)
az vm resize \
  --name vm-vector-prd-eus-001 \
  --resource-group rg-mercately-prod \
  --size Standard_B4ms

# Iniciar VM
az vm start \
  --name vm-vector-prd-eus-001 \
  --resource-group rg-mercately-prod
```

### Consideraciones de escalado
- **Vector Aggregator**: Escalar si CPU > 80% sostenido por 1h
- **Loki Ingestor**: Escalar si RAM > 85% o Disk IO > 80%
- **Siempre**: Tomar snapshot antes de escalar
- **Horario**: Realizar fuera de horario pico (2:00-4:00 AM UTC)

---

## 7. Monitoreo y Alertas

### Ver estado actual de alertas
```bash
# Listar alertas activas
az monitor metrics alert list \
  --resource-group rg-mercately-prod \
  --output table

# Ver historial de alertas (últimas 24h)
az monitor activity-log list \
  --resource-group rg-mercately-prod \
  --offset 24h \
  --query "[?operationName.value=='Microsoft.Insights/alertRules/Activated/action'].{Time:eventTimestamp, Alert:properties.description}" \
  --output table
```

### Test manual de alertas
```bash
# Test alerta de CPU (simular carga)
ssh adminops@vm-vector-prd-eus-001 "stress --cpu 4 --timeout 300"

# Verificar que alerta se dispara (debería en 10-15 min)
az monitor metrics alert show \
  --name "Sev1-CPU-Saturated" \
  --resource-group rg-mercately-prod \
  --query "provisioningState"
```

### Silenciar alertas temporalmente
```bash
# Deshabilitar alerta (mantenimiento)
az monitor metrics alert update \
  --name "Sev1-CPU-Saturated" \
  --resource-group rg-mercately-prod \
  --enabled false

# Re-habilitar después del mantenimiento
az monitor metrics alert update \
  --name "Sev1-CPU-Saturated" \
  --resource-group rg-mercately-prod \
  --enabled true
```

---

## 8. Procedimientos de Emergencia

### Failover completo (Disaster Recovery)
```bash
# 1. Identificar causa raíz
az monitor metrics alert list --resource-group rg-mercately-prod --status "Fired"

# 2. Restaurar ambas VMs desde backup
./scripts/restore_full_environment.sh  # Script a crear

# 3. Verificar servicios
ssh adminops@vm-vector-prd-eus-001 "sudo systemctl status vector"
ssh adminops@vm-loki-prd-eus-001 "sudo systemctl status loki"

# 4. Test pipeline completo
curl -X POST https://{eh-namespace}.servicebus.windows.net/{eventhub}/messages \
  -H "Authorization: Bearer $(az account get-access-token --resource https://eventhubs.azure.net --query accessToken -o tsv)" \
  -H "Content-Type: application/json" \
  -d '{"test": "emergency_recovery", "timestamp": "'$(date -Iseconds)'"}'
```

### Contactos de Emergencia
- **Azure Support**: portal.azure.com → Help + support
- **Equipo Cloud**: cloud-team@mercately.com
- **Architect**: jose.ramones@mercately.com
- **SLA**: 99.9% uptime, <1h recovery time

### Checklist Post-Emergencia
- [ ] Documentar incidente en Confluence
- [ ] Actualizar runbook con lecciones aprendidas
- [ ] Revisar métricas pre/post incidente
- [ ] Programar revisión de arquitectura si aplica

---

## 📊 Métricas Clave de Salud (KPIs)

| Métrica | Umbral Saludable | Frecuencia | Acción |
|---------|------------------|------------|---------|
| CPU Vector | < 70% | 5 min | Escalar si >80% por 1h |
| RAM Loki | < 75% | 5 min | Escalar si >85% por 30min |
| Event Hub Throttling | 0 | 1 min | Escalar TUs si >0 |
| Log Lag (ingestión) | < 60 seg | 1 min | Investigar Vector/Loki |
| Backup Success Rate | 100% | Diario | Investigar fallos inmediatamente |

---

**Última Actualización:** 2026-05-12  
**Responsable:** Equipo Cloud Engineering - Mercately  
**Siguiente Revisión:** 2026-06-11