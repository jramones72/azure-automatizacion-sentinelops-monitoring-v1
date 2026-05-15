
<div align="center">
  <img src="logo/logo-mercately.png" alt="Mercately Logo" width="280"/>

  # 🛡️ SentinelOps
  ### Observabilidad de Misión Crítica para Mercately

  *Un enfoque arquitectónico basado en datos para lograr la máxima observabilidad, confiabilidad y control de costos.*

  ![Azure](https://img.shields.io/badge/Microsoft%20Azure-0089D6?style=flat-square&logo=microsoft-azure&logoColor=white) ![Security](https://img.shields.io/badge/Security-Zero%20Trust-black?style=flat-square&logo=shield&logoColor=white) ![Status](https://img.shields.io/badge/Status-Production%20Ready-brightgreen?style=flat-square) ![Framework](https://img.shields.io/badge/Framework-Well%20Architected-blueviolet?style=flat-square) ![FinOps](https://img.shields.io/badge/FinOps-Optimizado-orange?style=flat-square) ![IaC](https://img.shields.io/badge/IaC-Terraform-7B42BC?style=flat-square&logo=terraform&logoColor=white) ![PDF Reports](https://img.shields.io/badge/Reports-PDF_Automated-red?style=flat-square&logo=adobe-acrobat-reader)
</div>

---

## 📖 Índice (Table of Contents)

1. [💎 Visión Ejecutiva](#-visión-ejecutiva-executive-summary)
2. [🏗️ Arquitectura Maestra](#-arquitectura-maestra-azure-cloud-vs-external-services)
3. [📋 Requisitos Previos](#-requisitos-previos-pre-requisites)
4. [🛠️ Stack Tecnológico](#-stack-tecnológico-tools--languages)
5. [📂 Estructura del Proyecto](#-estructura-del-proyecto-project-tree)
6. [🧪 POC: Arquitectura Shipper-Aggregator](#-poc-arquitectura-shipper-aggregator-para-logs-multilínea)
7. [🚀 Cómo Funciona SentinelOps](#-cómo-funciona-sentinelops-explicación-minuciosa)
8. [🔔 Modelo de Severidades y Alertas](#-modelo-de-severidades-y-alertas-sev0---sev4)
9. [📈 Reportes Ejecutivos](#-reportes-ejecutivos-reporting--analytics)
10. [📊 Estrategia de Visibilidad](#-estrategia-de-visibilidad-dashboards)
11. [🛤️ Guía de Ejecución por Fases](#-guía-de-ejecución-paso-a-paso-faseado)
12. [🔒 Seguridad y Gobernanza](#-seguridad-y-gobernanza)
13. [🏷️ Estrategia de Etiquetado (Tags)](#-estrategia-de-etiquetado-tags)
14. [💰 Estimación de Costos FinOps](#-estimación-de-costos-finops-azure-pricing-calculator)
15. [📘 Manuales de Despliegue (Faseado)](#-manuales-de-despliegue-faseado)

---

SentinelOps no es solo un conjunto de scripts; es el **sistema inmune** de la infraestructura de Mercately. 

### ¿Por qué existe SentinelOps?
En entornos de producción complejos como el de Mercately, los logs en formato plano (especialmente los de Ruby on Rails) son "ruido" difícil de procesar. Cuando ocurre un incidente, los desarrolladores pierden tiempo valioso navegando entre miles de líneas de texto inconexas. 

SentinelOps resuelve esto bajo el paradigma de **SRE (Site Reliability Engineering)** y los 5 pilares del **Azure Well-Architected Framework**, garantizando que:
1.  **Lo invisible se vuelva visible:** Transformamos texto plano en JSON estructurado y métricas accionables.
2.  **Detección proactiva:** Identificamos fallos de infraestructura y bases de datos antes de que afecten al usuario.
3.  **Control Financiero (FinOps):** Optimizamos cada dólar invertido mediante una estrategia inteligente de almacenamiento híbrido.

Esta solución unifica el análisis de logs, la salud de la plataforma Azure y el control financiero en un solo ecosistema automatizado y de alta eficiencia.

---

## 🏗️ Arquitectura Maestra (Azure Cloud vs External Services)

El siguiente diagrama muestra la separación clara entre la infraestructura interna de Azure y los servicios de notificación externos (Telegram, Slack y Correo).

![Arquitectura SentinelOps](docs/images/architecture.png)

> **Flujo de Datos:** Ruby Apps & Databases (PaaS/IaaS) → Event Hub → Vector (Aggregator) → Loki → Grafana
> **Flujo de Métricas:** Azure Resources (VMs, DBs, Network) → Azure Monitor → IT Health Workbook
> **Flujo de Alertas:** Logic App → Telegram / Slack / Office 365 (Omnicanal)

---

## 📋 Requisitos Previos (Pre-requisites)

> [!IMPORTANT]
> **Debes cumplir con TODOS estos puntos antes de iniciar cualquier fase de despliegue.**

### ☁️ Acceso a Azure
- [ ] **Suscripción Activa:** Con permisos de `Owner` o `Contributor + User Access Administrator`.
- [ ] **Service Principal:** Creado con rol `Reader` para el script de Discovery (Fase 0).

### 💻 Herramientas Locales
- [ ] **Terraform CLI:** Versión `1.5+` instalada y en el PATH del sistema.
- [ ] **Azure CLI (`az`):** Para autenticación y ejecución del script de Discovery.
- [ ] **Git Bash:** Recomendado en Windows para ejecutar los scripts `.sh`.
- [ ] **Node.js / npx (Opcional):** Requerido únicamente si deseas que los scripts generen los reportes de auditoría y despliegue final en formato **PDF** automáticamente.

### 🔔 Integraciones de Notificaciones

- [ ] **Telegram Bot Token:** Creado vía `@BotFather` en Telegram.
  ```
  # Ejemplo de formato real:
  TELEGRAM_BOT_TOKEN="REPLACE_WITH_YOUR_TELEGRAM_TOKEN"
  #                   └─ ID del Bot ─┘└──────── Token secreto (46 chars) ────────┘
  ```

- [ ] **Telegram Chat ID:** ID numérico del grupo o canal donde llegarán las alertas Sev0.
  ```
  # Ejemplo para un grupo (siempre negativo):
  TELEGRAM_CHAT_ID="-1001987654321"

  # Ejemplo para un chat personal (siempre positivo):
  TELEGRAM_CHAT_ID="123456789"

  # 💡 Cómo obtenerlo: Agrega @userinfobot a tu grupo y envíale cualquier mensaje.
  ```

- [ ] **Slack Webhook URL:** Configurada en el espacio de trabajo de Mercately.
  ```
  # Ejemplo de formato real (obtenida desde api.slack.com/apps):
  SLACK_WEBHOOK_URL="REPLACE_WITH_YOUR_SLACK_WEBHOOK_URL"
  #                                                    └─ Team ─┘└─ Canal ─┘└─── Token secreto ────┘
  ```

- [ ] **Email:** Dirección de distribución del equipo IT para reportes tri-semanales.
  ```
  # Ejemplo: Puede ser una lista de distribución o un correo individual
  ALERT_EMAIL="it-alerts@mercately.com"
  REPORT_EMAIL="cto@mercately.com, platform-team@mercately.com"
  ```

### 🌐 Datos de Red Existente (Brownfield)
- [ ] Nombre de la **Virtual Network (VNet)** existente.
- [ ] Nombre de la **Subnet** donde vivirán los Private Endpoints.
- [ ] IDs de las **VMs de Ruby** a monitorear *(el script de Discovery los detecta automáticamente)*.

---

## 🛠️ Stack Tecnológico (Tools & Languages)

| Categoría | Herramientas | Lenguajes / Formatos |
| :--- | :--- | :--- |
| **☁️ Infraestructura** | Microsoft Azure, Terraform | HCL, JSON |
| **📥 Ingestión & Pipeline** | Vector (Shipper & Aggregator), Azure Event Hub | VRL (Vector Remap Language), YAML |
| **💾 Almacenamiento** | Grafana Loki (Hot), Azure Blob Storage (Cold) | - |
| **📊 Visualización** | Grafana, Azure Monitor Workbooks | KQL (Kusto Query Language), PromQL |
| **⚙️ Automatización** | Azure Logic Apps, Bash Scripts, VM Extensions | Bash, Workflow JSON |
| **🔔 Notificaciones** | Telegram Bot API, Slack Webhooks, Office 365 | REST API, JSON |
| **🔒 Seguridad** | Azure Key Vault, Managed Identities, Private Link | RBAC, ARM |

---

## 📂 Estructura del Proyecto (Project Tree)

El proyecto está organizado de forma modular, separando la configuración de la infraestructura (Terraform), la instalación de software (Vector/Loki) y la orquestación (Scripts).

```text
📦 azure-automatizacion
 ┣ 📂 config              # Plantillas de software (Tier 2)
 ┃ ┣ 📜 loki.yaml         # Configuración del Backend Loki
 ┃ ┣ 📜 vector.yaml       # Configuración VRL del Aggregator
 ┃ ┗ 📜 vector_edge.yaml  # Configuración del Agente Shipper (Multilínea)
 ┣ 📂 docs                # Documentación en profundidad
 ┃ ┣ 📂 images            # Diagramas de arquitectura
 ┃ ┣ 📜 ALERT_SEVERITY_MODEL.md
 ┃ ┣ 📜 AUTH_GUIDE.md
 ┃ ┣ 📜 DEPLOYMENT_DISCOVERY.md      # Manual de Fase 0
 ┃ ┣ 📜 DEPLOYMENT_IMPLEMENTATION.md # Manual de Fases 1-7
 ┃ ┣ 📜 EVENTHUB_INJECTION.md
 ┃ ┗ 📜 SOFTWARE_INSTALLATION.md
 ┣ 📂 estimacion_costo    # FinOps y Análisis
 ┃ ┗ 📜 SentinelOps-Azure-Cost-Estimate.md
 ┣ 📂 fases               # Gestión de Proyectos por Etapas
 ┃ ┣ 📂 fase_1            # Planificación detallada de Fundación
 ┃ ┃ ┗ 📜 plan_implementacion_fase_1.md
 ┃ ┗ 📜 roadmap_maestro_sentinelops.md # Guía maestra de las 5 fases
 ┣ 📂 infra               # Código Terraform (Tier 1)
 ┃ ┣ 📂 environments      
 ┃ ┃ ┗ 📂 prod            # Orquestador Principal (main.tf)
 ┃ ┗ 📂 modules           # 9 submódulos independientes (compute, backup, monitoring, etc.)
 ┣ 📂 inventory           # Carpeta generada dinámicamente (Fase 0)
 ┃ ┗ 📂 outputs           # Reportes de brechas en Markdown y PDF corporativo (Versión FINAL)
 ┣ 📂 report              # Documentación Ejecutiva y Reportes
 ┃ ┣ 📜 HLD-Azure-SentinelOps.md # Diseño de Alto Nivel (High Level Design)
 ┃ ┗ 📜 deployment_report_*.pdf  # Reporte As-Built (PDF generado dinámicamente)
 ┣ 📂 scripts             # Orquestación y Automatización
 ┃ ┣ 📜 deploy_by_phase.sh # Ejecuta Terraform por fases
 ┃ ┣ 📜 discovery.sh       # Auditoría y detección de brechas (Fase 0)
 ┃ ┣ 📜 generate_final_report.sh # Genera PDF As-Built de la infraestructura
 ┃ ┣ 📜 install_software.sh# Asistente Zero-Touch para instalar Vector/Loki (Fase 6)
 ┃ ┗ 📜 setup.sh           # Asistente interactivo inicial de despliegue
 ┣ 📜 .gitignore          # Bloqueo de estado, secrets y basura
 ┗ 📜 README.md           # Documentación principal
```

---

## 🧪 POC: Arquitectura Shipper-Aggregator para Logs Multilínea

### Sección 1: Resumen del Problema / Objetivo *(Qué y Por Qué)*

Actualmente, la emisión de logs en **formato plano** dificulta la trazabilidad y el análisis de eventos complejos, especialmente **excepciones multilínea** de Ruby on Rails (Stacktraces). Dado que no es factible modificar el código fuente de las aplicaciones para emitir JSON nativo, es necesario trasladar la lógica de estructuración a la **infraestructura**.

El objetivo de este POC es validar la arquitectura **Vector (Edge) → Vector (Aggregator) → Loki** para centralizar, agrupar *(multiline merge)* y transformar logs planos en eventos JSON estructurados, mejorando la capacidad de respuesta ante incidentes y la eficiencia del almacenamiento.

### Sección 2: Contexto Técnico *(Dónde y Cómo)*

| Componente | Rol | Ubicación |
| :--- | :--- | :--- |
| **Shipper (Edge)** | Agente binario de Vector en el origen | Servidores mirrors, webhooks, shops |
| **Aggregator (Middleware)** | Procesamiento pesado: Grok / VRL | VM central de Vector |
| **Backend (Destino)** | Indexación y consulta | Grafana Loki |

**Reto principal:** Configurar el `multiline` en el origen para evitar la fragmentación de eventos y aplicar transformaciones **VRL (Vector Remap Language)** en el Aggregator para extraer campos clave como `status_code`, `path` y `duration_ms`.

### Sección 3: Tareas de Implementación *(Pasos Sugeridos)*

1.  **Instalación en Edge:** Desplegar el binario de Vector en un servidor de prueba (Staging).
2.  **Configuración de Source:** Configurar `file source` en Vector Edge con lógica `multiline.start_pattern` para agrupar logs de aplicación.
3.  **Configuración de Sink (Edge):** Enviar datos vía protocolo `vector` hacia el nodo Aggregator.
4.  **Configuración del Aggregator:**
    - Levantar instancia central de Vector.
    - Implementar transformaciones `remap` usando VRL para parsear texto plano a JSON.
    - Extraer métricas básicas (status codes, latencias) desde los logs parseados.
5.  **Configuración del Destino:** Configurar el sink final hacia Loki para indexación.
6.  **Validación:** Verificar en Grafana que los logs aparecen como **campos filtrables** y no como strings planos.

### ✅ Criterios de Aceptación (Acceptance Criteria)

- [ ] **Agrupación Multilínea:** El agente en el Edge agrupa correctamente los Stacktraces de Ruby en un solo mensaje.
- [ ] **Estructuración JSON:** El Aggregator convierte exitosamente los datos planos a JSON estructurado.
- [ ] **Extracción de Campos:** Se logran extraer al menos **3 campos clave** (`status_code`, `path`, `level`) mediante Regex/Grok.
- [ ] **Visibilidad en Backend:** Los logs son visibles y consultables por etiquetas/campos en Grafana.
- [ ] **Eficiencia de Recursos:** El impacto en CPU/RAM del agente Edge es `< 1%` de uso sostenido.

> 📚 **GUÍA DE INSTALACIÓN (Tier 2):** Para ver los comandos exactos de cómo instalar y configurar los binarios de Vector y Grafana Loki dentro de las VMs provisionadas, consulta la [Guía de Instalación de Software](docs/SOFTWARE_INSTALLATION.md).

---

## 🚀 Cómo Funciona SentinelOps (Explicación Minuciosa)

### A. La Capa de Ingestión Inteligente (Modo Dual)
SentinelOps ofrece dos modos de captura diseñados para cubrir el 100% de la superficie tecnológica de Mercately:

- **Modo Agentless *(El enfoque de "Cero Fricción")*:**
    Este modo utiliza **Azure Diagnostic Settings**. Es como "conectar un cable" directamente desde el servicio de Azure hacia nuestro bus de datos. 
    *   **Bases de Datos (PostgreSQL / MongoDB / MySQL):** Captura automáticamente logs de errores y consultas lentas (*Slow Queries*) sin instalar nada en el motor.
    *   **Servicios PaaS:** Ideal para Load Balancers, API Management y App Services.
- **Modo Shipper *(El enfoque de "Máxima Visibilidad")*:**
    Instalamos el binario de **Vector** (agente ultra-ligero en Rust) directamente donde nacen los logs. 
    *   **El Reto de Rails:** Vector detecta cuándo un error ocupa múltiples líneas (Stacktraces) y las "pega" en un solo evento antes de enviarlas. Esto evita que un solo error aparezca fragmentado en 50 partes en Grafana.
    *   **Bases de Datos en VM:** Si corres MongoDB o Postgres manualmente en una VM, el Shipper lee los archivos de log directamente del disco.

### B. El Bus de Datos Resiliente (Event Hub)
El **Azure Event Hub** actúa como el **amortiguador (Shock Absorber)** del sistema. 
*   Si Mercately experimenta un pico masivo de tráfico o un evento viral, los logs pueden inundar el sistema. 
*   El Event Hub retiene estos datos de forma segura (hasta por 7 días) hasta que el procesador esté listo. 
*   **Resultado:** Cero pérdida de datos, incluso durante incidentes críticos.

### C. El Procesador Central (Vector Aggregator)
Es el **corazón y traductor** del sistema. Recibe la "sopa de letras" de los logs y aplica transformaciones **VRL** en tiempo real:
1.  **Parseo:** Identifica si el mensaje es JSON o texto.
2.  **Enriquecimiento:** Extrae campos vitales como `status_code`, `path` y `duration_ms`.
3.  **Estructuración:** Entrega eventos JSON perfectos que permiten hacer filtros rápidos (ej: *"Muéstrame todos los errores 500 de los últimos 10 minutos"*).

### D. Almacenamiento Híbrido e Inteligente (Estrategia FinOps)
Guardar logs es caro si no se hace con inteligencia. SentinelOps aplica **Hot & Cold Tiering**:
- **🔥 Hot Tier (Loki en SSD):** Los logs de los últimos 15 días están en discos de alta velocidad para búsquedas instantáneas durante crisis.
- **❄️ Cold Tier (Azure Blob Storage):** Los datos históricos se mueven automáticamente a almacenamiento de bajo costo. 
- **Ahorro:** Esto reduce la factura de almacenamiento hasta en un **70%** comparado con soluciones tradicionales.

### E. El Puente de Notificaciones Omnicanal (Logic App)
La **Azure Logic App** es el motor de orquestación de alertas. Cruza la frontera de Azure para notificar al equipo de Mercately a través de múltiples canales según la criticidad definida en **Azure Monitor**:
- **Telegram:** Alertas Sev0 (Críticas) enviadas al bot oficial.
- **Slack:** Notificaciones de degradación de servicio y performance.
- **Email:** Reportes ejecutivos y auditorías de costos.

### F. Generación de Reportes Ejecutivos (PDF & Base64)
Para mantener a los stakeholders informados, el sistema cuenta con automatización de reportes (Fase 0 y Fase 7). Ambos procesos generan automáticamente **PDFs con estilo corporativo**, inyectando el logo de Mercately convertido a **Base64** para evitar errores de renderizado. Los archivos se guardan dinámicamente con la fecha exacta (`nombre_DD_MM_YYYY_HH_MM_SS.pdf`).

---

## 🔔 Modelo de Severidades y Alertas (Sev0 - Sev4)

| Severidad | Ícono | Canal de Notificación | SLA de Respuesta | Ejemplo de Impacto |
| :--- | :---: | :--- | :--- | :--- |
| **Sev0 - Crítico** | 🔴 | **Telegram Bot** + Slack | `< 5 minutos` | Servicio caído / Pérdida de ingresos |
| **Sev1 - Alto** | 🟠 | Slack + Email | `< 15 minutos` | Degradación severa de API |
| **Sev2 - Medio** | 🟡 | Slack | `< 1 hora` | Funcionalidad secundaria afectada |
| **Sev3 - Bajo** | 🔵 | Email | `< 4 horas` | Anomalía detectada sin impacto inmediato |
| **Sev4 - Info** | ⚪ | Reporte Tri-semanal | Programado | Tendencias y análisis FinOps |

### 📲 Ejemplos Reales de Alertas por Canal

**🔴 Telegram (Sev0 - Crítico):**
```
🚨 [SEV0 - CRÍTICO] SentinelOps Alert
━━━━━━━━━━━━━━━━━━━━━━━━━━
📛 Alerta:    VM-RUBY-PROD está caída
🕐 Hora:      2026-05-11 18:00:00 UTC
🌍 Recurso:   vm-ruby-app-prod-001
📊 Métrica:   Heartbeat perdido por > 5 min
💥 Impacto:   CRÍTICO — Pérdida de ingresos
━━━━━━━━━━━━━━━━━━━━━━━━━━
👉 Acción requerida en < 5 minutos
🔗 Portal Azure: https://portal.azure.com
```

**🟠 Slack (Sev1 - Alto):**
```
[SentinelOps] 🟠 SEV1 — Degradación Detectada

Alerta:   CPU > 90% sostenido por 10 minutos
Servidor: vm-ruby-app-prod-001
Hora:     2026-05-11 18:05:00 UTC
Impacto:  Degradación severa de API
SLA:      Responder en < 15 minutos

Ver detalles → https://grafana.mercately.com
```

**📧 Email (Reporte Tri-semanal - Sev4):**
```
Asunto: [SentinelOps] Reporte Ejecutivo — Mercately Cloud | Lun 11 May 2026

Resumen Ejecutivo:
  ✅ Disponibilidad general:     99.95%
  📊 Logs procesados (48h):      1,234,567 eventos
  💰 Gasto Cloud acumulado:      $87.42 / $100.00 (87%)
  🔴 Alertas Sev0 en período:    0
  🟠 Alertas Sev1 en período:    2 (resueltas)

Informe completo adjunto en PDF.
```

---

## 📈 Reportes Ejecutivos (Reporting & Analytics)

SentinelOps no solo monitorea, sino que **comunica resultados** a la gerencia de forma automatizada:

- **📅 Reporte Tri-semanal Automatizado:** La Logic App envía un correo electrónico cada **Lunes, Miércoles y Viernes a las 8:00 AM** con el resumen de SLA, disponibilidad de servicios y consumo del presupuesto Cloud (FinOps).
- **📄 Exportación Multiformato:** Los paneles de Grafana y Azure Monitor permiten exportar métricas, logs e informes de salud a formatos:
  - **Microsoft Word** — Para presentaciones ejecutivas
  - **PDF** — Para auditorías externas y cumplimiento
  - **CSV** — Para análisis de datos y reportes financieros

---

## 📊 Estrategia de Visibilidad (Dashboards)

### 🛰️ Panel de Salud IT (Azure Monitor Workbook)
Diseñado para el equipo de infraestructura. Muestra la salud del Cloud, CPU, tráfico de red, estado de los servicios PaaS y el **gasto mensual acumulado** en tiempo real.

![Azure Monitor Dashboard](docs/images/azure_monitor.png)

### 📊 Panel de Operaciones SRE (Grafana Loki)
Diseñado para desarrolladores y SREs. Permite analizar excepciones de Ruby, la latencia de las APIs, los códigos de estado HTTP estructurados y buscar cualquier evento histórico de los últimos 15 días en caliente.

![Grafana Dashboard](docs/images/grafana.png)

---

## 🛤️ Guía de Ejecución Paso a Paso (Faseado)

### ⚡ PASO PREVIO — Setup Interactivo (Obligatorio)

Antes de cualquier fase, ejecuta el asistente de configuración. Te pedirá **cada parámetro de forma interactiva** y generará el `terraform.tfvars` automáticamente:

```bash
# 1. Autenticarse en Azure
az login

# 2. Ejecutar el asistente de configuración interactivo
bash scripts/setup.sh
```

El script te guiará por **6 bloques**:

| Bloque | Qué solicita |
| :---: | :--- |
| **1** | Subscription ID, Tenant ID, Resource Group, Región |
| **2** | ¿Tienes VNet/Subnet? → A) Existentes B) Crear nuevas C) Solo Subnet |
| **3** | SSH Key para las VMs (genera una si no tienes) |
| **4** | Email Google Workspace + App Password, Telegram Bot, Slack Webhook |
| **5** | Genera `terraform.tfvars` automáticamente |
| **6** | Carga los secrets al Key Vault de forma segura |

Al finalizar, el script te indica exactamente qué ejecutar a continuación. ✅

---

El despliegue está dividido en **5 fases independientes** para minimizar el riesgo y permitir validaciones en cada etapa.

| Fase | Nombre | Descripción | Estado |
| :---: | :--- | :--- | :--- |
| **0** | 🔍 Discovery | Inventario profundo, detección de brechas y reporte PDF corporativo en español. | ✅ Completada |
| **1** | 🏗️ Foundation | Despliegue de Key Vault, Storage, Event Hub y Gobernanza (Tags). | 🟡 En Proceso |
| **2** | 📥 Ingestion | Instalación de agentes (Vector/AMA) y recolección de logs en servidores. | ⚪ Pendiente |
| **3-4** | 🧠 Intelligence | Dashboard de Grafana, Loki y Alertas (Telegram, Slack, Alert Rules). | ⚪ Pendiente |
| **5** | 🛡️ Resilience | Backup inmutable, Snapshots y plan de recuperación ante desastres. | ⚪ Pendiente |
| **6** | 📦 Software (Tier 2)| Instalación interactiva de Vector y Loki en las VMs vía Azure CLI. | `bash scripts/install_software.sh` |
| **7** | 📄 Reporte As-Built | Extracción de IPs y generación de PDF ejecutivo del despliegue final. | `bash scripts/generate_final_report.sh` |

### 📌 FASE 0 — Discovery (Obligatoria antes de todo)
```bash
# Autenticarse en Azure
az login

# Crear Service Principal de solo lectura para el Discovery
az ad sp create-for-rbac --name "SentinelOps-Reader" \
  --role Reader \
  --scopes /subscriptions/TU_SUBSCRIPTION_ID

# Ejecutar el inventario completo
bash scripts/deploy_by_phase.sh 0
```

> **¿Qué genera la Fase de Discovery?**  
> El script `discovery.sh` ejecuta múltiples consultas profundas mediante *Azure Resource Graph (KQL)* y genera una carpeta en `inventory/outputs/` con un inventario completo de recursos, redes, VMs y roles.
> 
> **Artefactos Principales Generados:**
> 1. **Cloud Assessment Report (PDF y HTML):** Un documento ejecutivo con tablas detalladas de toda la infraestructura, recomendaciones de Advisor, políticas de Backups, reglas de Azure Monitor y etiquetas de VMs, formateado corporativamente y renderizado de forma nativa a PDF mediante Microsoft Edge Headless (`Mercately_Cloud_Assessment_FECHA_FINAL.pdf`).
> 2. **Mapa Arquitectónico (Mermaid):** Un diagrama dinámico en código Mermaid (`Mercately_Architecture_Map_FECHA.md`) agrupado por *Resource Groups*, ilustrando conexiones lógicas entre VMs, Redes, Balanceadores de Carga y Storage.
> 3. **Raw Data (JSONs):** 10 archivos JSON (ej: `networks.json`, `rbac.json`) útiles para ingesta automatizada.

### 📌 FASE 1-2 — Foundation (Cimientos de la Infraestructura)
```bash
# Editar las variables con los datos obtenidos en el Discovery
# Archivo: infra/environments/prod/terraform.tfvars

# Inicializar Terraform
cd infra/environments/prod
terraform init

# Ver qué se va a crear (sin ejecutar)
terraform plan

# Desplegar la Fundación (VMs, Storage, Event Hub)
bash scripts/deploy_by_phase.sh 1
```

### 📌 FASE 3-4 — Intelligence (Alertas y Notificaciones)
```bash
# Subir los tokens al Key Vault antes de ejecutar
az keyvault secret set --vault-name kv-sentinel-prd \
  --name telegram-bot-token --value "TU_BOT_TOKEN"

az keyvault secret set --vault-name kv-sentinel-prd \
  --name slack-webhook-url --value "TU_WEBHOOK_URL"

# Desplegar la capa de Inteligencia y Alertas
bash scripts/deploy_by_phase.sh 3
```

### 📌 FASE 5 — Resilience (Backups Inmutables y Restauración)

```bash
# Activar el Recovery Services Vault y protección de ambas VMs
bash scripts/deploy_by_phase.sh 5

# Verificar que ambas VMs están protegidas
az backup item list \
  --vault-name rsv-sentinel-prd-001 \
  --resource-group rg-mercately-sentinel \
  --output table
```

### 📌 FASE 6 — Software Configuration (Tier 2)

Una vez que la infraestructura Cloud está creada, instala Vector y Loki:

```bash
# Ejecutar el asistente de instalación interactivo
bash scripts/install_software.sh
# -> Selecciona "Azure CLI" para una instalación automática Zero-Touch.
```

### 📌 FASE 7 — Reporte Ejecutivo Final (As-Built PDF)

Para entregar formalmente la plataforma, extrae las IPs dinámicas generadas por Azure y empaquétalas en un PDF:

```bash
# Extrae outputs de Terraform y compila el documento
bash scripts/generate_final_report.sh
```

> **📄 Vista Previa del PDF Generado (`report/deployment_report.pdf`):**
> 
> ```markdown
> # 🛡️ SentinelOps - Reporte de Implementación (As-Built)
> **Fecha de Generación:** 2026-05-11 15:00:00
> 
> ## 1. Resumen Ejecutivo
> La infraestructura de observabilidad para Mercately ha sido desplegada exitosamente.
> 
> ## 2. Inventario de Recursos Desplegados
> ### 🖥️ Nodos de Cómputo 
> - **Vector Aggregator:** vm-vector-prd-eus-001 (IP Pública: 20.10.5.12)
> - **Loki Ingestor:** vm-loki-prd-eus-001 (IP Pública: 20.10.8.44)
> 
> ### 🔐 Seguridad y Gobernanza
> - **Key Vault Central:** https://kv-sentinel-prd-001.vault.azure.net/
> - **Customer Managed Key (CMK):** des-sentinel-prd-001
> ```

### 🔄 Guía de Restauración de VM (Disaster Recovery)

> **SLA de Restauración:** < 1 hora para una VM completa desde el último punto de restauración.

**Paso 1 — Identificar el punto de restauración disponible:**
```bash
az backup recoverypoint list \
  --vault-name rsv-sentinel-prd-001 \
  --resource-group rg-mercately-sentinel \
  --container-name "IaasVMContainer;iaasvmcontainerv2;rg-mercately-sentinel;vm-vector-prd-eus-001" \
  --item-name "vm-vector-prd-eus-001" \
  --output table
```

**Paso 2 — Restaurar la VM al último punto de backup:**
```bash
az backup restore restore-disks \
  --vault-name rsv-sentinel-prd-001 \
  --resource-group rg-mercately-sentinel \
  --container-name "IaasVMContainer;iaasvmcontainerv2;rg-mercately-sentinel;vm-vector-prd-eus-001" \
  --item-name "vm-vector-prd-eus-001" \
  --rp-name "PUNTO_DE_RESTAURACION" \
  --storage-account stobsprdeus001 \
  --target-resource-group rg-mercately-sentinel
```

**Paso 3 — Verificar el estado del trabajo de restauración:**
```bash
az backup job list \
  --vault-name rsv-sentinel-prd-001 \
  --resource-group rg-mercately-sentinel \
  --status InProgress \
  --output table
```

### 📋 Política de Backup Configurada

| Parámetro | Valor |
| :--- | :--- |
| **Frecuencia** | Diaria a las 23:00 UTC |
| **Retención Diaria** | 30 puntos de restauración |
| **Retención Semanal** | 4 semanas (domingo) |
| **Retención Mensual** | 12 meses (primer domingo) |
| **VMs protegidas** | vm-vector-prd-eus-001 + vm-loki-prd-eus-001 |
| **Soft Delete** | ✅ Activo (14 días protección extra) |
| **Vault** | rsv-sentinel-prd-001 (Standard) |



---

## 🔒 Seguridad y Gobernanza

| Principio | Implementación |
| :--- | :--- |
| **Zero Trust** | Ningún usuario humano tiene permisos de escritura directa. Todo cambio es vía IaC. |
| **Zero Credentials** | Sin contraseñas ni Access Keys. 100% **Managed Identities + RBAC**. |
| **Red Privada** | Todos los servicios se comunican vía **Private Endpoints**. Sin exposición pública. |
| **Inmutabilidad** | Los backups están protegidos contra Ransomware en el **Recovery Services Vault**. |
| **FinOps** | Alerta de presupuesto configurada. Reporte automático de gasto tri-semanal. |

---

## 🏷️ Estrategia de Etiquetado (Tags)

Para garantizar un control de costos (FinOps) y una auditoría impecable, SentinelOps aplica obligatoriamente las siguientes etiquetas a **todos** los recursos creados:

| Etiqueta | Ejemplo | Propósito |
| :--- | :--- | :--- |
| `Cliente` | `Mercately` | Identificación de propiedad del recurso. |
| `DeploymentDay` | `2026-05-12` | Fecha automatizada del despliegue para cálculo de ciclos de vida. |
| `BillingModel` | `PayAsYouGo` | Identifica el modelo financiero (PAYG, Reserved, Spot). |
| `CostCenter` | `IT-Infra-001` | Centro de costo para facturación interna. |
| `Department` | `Engineering` | Departamento responsable de la operación. |
| `Project` | `SentinelOps` | Nombre del proyecto de observabilidad. |
| `ManagedBy` | `Terraform` | Indica que el recurso no debe ser modificado manualmente. |

> 💡 **Automatización:** Estos tags se solicitan de forma interactiva durante la ejecución de `scripts/setup.sh` y se propagan automáticamente a través de todos los módulos de Terraform.

---

## 💰 Estimación de Costos FinOps (Azure Pricing Calculator)

> **Fuente:** [Azure Pricing Calculator](https://azure.microsoft.com/en-us/pricing/calculator/) | Región: East US | Pay-as-you-go | Archivo detallado: [`estimacion_costo/SentinelOps-Azure-Cost-Estimate.md`](estimacion_costo/SentinelOps-Azure-Cost-Estimate.md)

### 📊 Resumen Ejecutivo de Costos

| Métrica | Valor |
| :--- | ---: |
| **Costo Mensual Total Estimado** | **$183.07 USD** |
| **Costo Anual Proyectado** | **$2,196.84 USD** |
| **Presupuesto Configurado** | **$200.00 USD/mes** |
| **Margen de Seguridad** | $16.93 USD (8.5%) |
| **Alerta Budget 80%** | $160.00 USD → Sev3 (Email) |
| **Alerta Budget 95%** | $190.00 USD → Sev1 (Slack + Email) |
| **Fuente** | Azure Pricing Calculator — East US — Pay-as-you-go |

### 🧾 Desglose por Recurso

| # | Recurso | Módulo Terraform | SKU | Total/mes |
| :---: | :--- | :--- | :--- | ---: |
| 1 | VM Vector Aggregator | `compute` | Standard_B2s Linux | $30.37 |
| 2 | VM Loki Ingestor | `compute` | Standard_B2ms Linux | $60.74 |
| 3 | Disco SSD Premium (Hot 15d) | `compute` | P10 128GB | $19.71 |
| 4 | Event Hubs Namespace | `event_hub` | Standard, 1TU auto-inflate | $21.90 |
| 5 | Storage Account (Cold Tier) | `storage` | GPv2 LRS ~100GB | $1.84 |
| 6 | Azure Logic Apps | `notifications` | Consumption ~5k acciones | $0.25 |
| 7 | Recovery Services Vault + 2 VMs | `backup` | Standard, 30d + 4w + 12m | $20.00 |
| 8 | Azure Monitor Alerts | `monitoring` | 8 reglas × $0.10 | $0.80 |
| 9 | Private Endpoints (×2) | `main.tf` | Standard | $14.40 |
| 10 | **Key Vault Standard** | `key_vault` | Standard, 10k ops/mes | $0.03 |
| 11 | **OS Disk Encryption (CMK)** | `key_vault` | Customer-Managed Key | $0.00 |
| 12 | **Snapshots OS Disk ×2 VMs** | `snapshots` | E10 128GiB Standard SSD | $19.20 |
| 13 | **Snapshot Transactions** | `snapshots` | 100 units × $0.002 | $0.20 |
| 14 | Budget Alert | `governance` | Gratuito | $0.00 |
| | | | **TOTAL REAL** | **$183.07** |

### 💡 Estrategia FinOps — Ahorros Aplicados

| Optimización | Impacto |
| :--- | :--- |
| Lifecycle Management Blob (30d Cool / 180d Delete) | **-70%** en Storage |
| Auto-inflate Event Hub (escala solo cuando se necesita) | Evita sobreaprovisionamiento |
| Logic App Consumption (paga por uso) | $0 cuando no hay alertas |
| Doble alerta de budget (80% y 95%) | Prevención proactiva de sobrecosto |

### 🏆 Comparativa de Alternativas

| Solución | Costo/mes | Observación |
| :--- | ---: | :--- |
| **SentinelOps (este proyecto)** | **$183.07** | ✅ Optimizado, modular, IaC, Zero Lock-in |
| Azure Sentinel (nativo) | ~$300–500 | Más costoso, menos control |
| Datadog | ~$400+ | Alta visibilidad, vendor lock-in |
| New Relic | ~$350+ | Buena cobertura, costoso en escala |
| Sin monitoreo | $0 | ❌ Riesgo operacional crítico |

### 📅 Proyección Anual (Mayo 2026 — Abril 2027)

| Período | Costo Mensual | Acumulado |
| :---: | ---: | ---: |
| Mayo — Agosto 2026 | $183.07 × 4 | $732.28 |
| Sep — Dic 2026 | $183.07 × 4 | $1,464.56 |
| Ene — Abr 2027 | $183.07 × 4 | $2,196.84 |
| **TOTAL AÑO** | | **$2,196.84 USD** |

### 🔔 Cobertura Total: 10 Alertas Configuradas

| # | Alerta | Sev | Canal | Threshold |
| :---: | :--- | :---: | :--- | :--- |
| 1 | VM Vector Down | 🔴 Sev0 | Telegram + Slack | `VmAvailabilityMetric < 1` |
| 2 | CPU Saturada | 🟠 Sev1 | Slack + Email | `CPU > 90%` por 10 min |
| 3 | Memoria Baja | 🟠 Sev1 | Slack + Email | `Memoria < 500MB` |
| 4 | Disco IOPS Alto | 🟠 Sev1 | Slack + Email | `IOPS > 85%` |
| 5 | VM Loki Down | 🔴 Sev0 | Telegram + Slack | `VmAvailabilityMetric < 1` |
| 6 | Event Hub Throttling | 🟡 Sev2 | Slack | `ThrottledRequests > 0` |
| 7 | Logic App Fallida | 🟠 Sev1 | Slack + Email | `RunsFailed > 0` |
| 8 | Storage Egress Alto | 🟡 Sev2 | Slack | `Egress > 5GB/hora` |
| 9 | Budget 80% ($160) | 🔵 Sev3 | Email | `GreaterThan 80%` |
| 10 | Budget 95% ($190) | 🟠 Sev1 | Slack + Email | `GreaterThan 95%` |

---

## 📘 Manuales de Despliegue (Faseado)

Para una ejecución exitosa, sigue estas guías detalladas:
*   [🔍 Manual de Fase 0 (Descubrimiento)](docs/DEPLOYMENT_DISCOVERY.md)
*   [🚀 Manual de Fases 1-7 (Implementación)](docs/DEPLOYMENT_IMPLEMENTATION.md)

---

<div align="center">

  ![Mercately](logo/logo-mercately.png)

  **Mercately Cloud Engineering | José Ramones (SRE Site Reliability Engineer)**  
  📧 [j.ramones@mercately.com](mailto:j.ramones@mercately.com)

  *SentinelOps — Built with ❤️ for Reliability*

  **Versión:** 1.1.0 (Phase 1 Ready)  
  **Fecha de Actualización:** 15 de Mayo de 2026

</div>
