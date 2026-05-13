# 🔍 Manual de Despliegue: Fase 0 — Descubrimiento (Discovery)

Este manual detalla los pasos para ejecutar la auditoría inicial de la infraestructura de Azure. El objetivo es identificar brechas de observabilidad (recursos sin tags, sin monitoreo o sin backups) antes de iniciar la implementación.

## 1. Prerrequisitos

### 🔐 Permisos en Azure
Necesitas una cuenta con permisos de **Lectura** en toda la suscripción. Se recomienda usar un **Service Principal** dedicado.

### 💻 Herramientas Locales
*   **Azure CLI (`az`)**: Instalado y autenticado.
*   **jq**: Instalado para procesar los datos del inventario.
*   **Git Bash**: (Si estás en Windows) para ejecutar los scripts `.sh`.

---

## 2. Configuración de Acceso

Ejecuta los siguientes comandos para preparar la conexión:

```bash
# 1. Autenticación interactiva
az login

# 2. Seleccionar la suscripción de Mercately
az account set --subscription "TU_SUBSCRIPTION_ID"

# 3. Crear Service Principal de solo lectura (Opcional pero recomendado)
az ad sp create-for-rbac --name "SentinelOps-Discovery" \
  --role Reader \
  --scopes /subscriptions/TU_SUBSCRIPTION_ID
```

---

## 3. Ejecución del Descubrimiento

La ejecución se realiza mediante el orquestador de fases:

```bash
# Navegar a la raíz del proyecto
cd azure-automatizacion-sentinelops-monitoring-v1

# Ejecutar la Fase 0
bash scripts/deploy_by_phase.sh 0
```

### ¿Qué hace este script exactamente?
1.  **Auditoría KQL:** Ejecuta consultas de *Azure Resource Graph* para encontrar VMs, Storage Accounts, VNets y Event Hubs.
2.  **Detección de Brechas:** Identifica qué recursos NO tienen etiquetas (*tags*) de gobernanza o no están enviando logs a ninguna parte.
3.  **Generación de Inventario:** Crea un archivo JSON crudo con todos los datos.
4.  **Generación de Reporte:** Crea un documento Markdown y un PDF corporativo con el resumen ejecutivo de las brechas.

---

## 4. Análisis de Resultados

Al finalizar, el manual te indicará la ruta de salida. Busca los archivos en:

📂 `inventory/outputs/`
*   📄 `inventory_raw_YYYYMMDD.json`: Datos técnicos completos.
*   📄 `gaps_report_YYYYMMDD.md`: Resumen de brechas para lectura rápida.
*   📄 `gaps_report_YYYYMMDD.pdf`: Reporte profesional para entregar a gerencia.

### Ejemplo de hallazgo en el reporte:
> 🔴 **VM-WEB-PROD-01:** No tiene configurado *Diagnostic Settings*. Los logs no están siendo capturados.

---

## 5. Próximos Pasos
Una vez revisado el reporte de la Fase 0, tienes la "hoja de ruta" de lo que SentinelOps debe remediar. Estás listo para proceder con el **Manual de Fase de Implementación**.
