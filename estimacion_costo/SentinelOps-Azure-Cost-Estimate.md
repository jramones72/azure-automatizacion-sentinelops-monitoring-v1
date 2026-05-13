# ============================================================
# SentinelOps for Mercately — Estimación de Costos Azure
# Generado: 2026-05-11 | Región: East US | Moneda: USD
# Fuente: Azure Pricing Calculator (https://azure.microsoft.com/pricing/calculator/)
# ============================================================

## RESUMEN EJECUTIVO

| Métrica | Valor |
|:---|---:|
| **Costo Mensual Total Estimado** | **$183.07 USD** |
| **Costo Anual Proyectado** | **$2,196.84 USD** |
| **Presupuesto Configurado** | $200.00 USD/mes |
| **Margen de Seguridad** | $16.93 USD (8.5%) |
| **Alerta Budget 80%** | $160.00 USD → Sev3 |
| **Alerta Budget 95%** | $190.00 USD → Sev1 |
| **Fuente de Precios** | Azure Pricing Calculator (East US, Pay-as-you-go) |

---

## DESGLOSE DE COSTOS POR RECURSO

| # | Recurso | Módulo Terraform | SKU / Configuración | Qty | USD/Unidad | Total USD/mes |
|:---:|:---|:---|:---|:---:|---:|---:|
| 1 | Virtual Machine — Vector Aggregator | `compute` | Standard_B2s (2 vCPU, 4GB) Linux | 1 | $30.37 | **$30.37** |
| 2 | Virtual Machine — Loki Ingestor | `compute` | Standard_B2ms (2 vCPU, 8GB) Linux | 1 | $60.74 | **$60.74** |
| 3 | Managed Disk — SSD Premium (Hot Tier) | `compute` | P10 128GB | 1 | $19.71 | **$19.71** |
| 4 | Event Hubs Namespace | `event_hub` | Standard, 1 TU (auto-inflate max 5TU) | 1 | $21.90 | **$21.90** |
| 5 | Storage Account (Cold Tier) | `storage` | GPv2, LRS, ~100GB logs archivados | 1 | $1.84 | **$1.84** |
| 6 | Azure Logic Apps | `notifications` | Consumption, ~5,000 acciones/mes | 1 | $0.25 | **$0.25** |
| 7 | Recovery Services Vault + 2 VMs | `backup` | Standard, 2 VMs × 500GB, 30d retención | 1 | $20.00 | **$20.00** |
| 8 | Azure Monitor — Alertas Métricas | `monitoring` | 8 reglas × $0.10/regla | 8 | $0.10 | **$0.80** |
| 9 | Private Endpoints | `main.tf` | Standard, 2 endpoints | 2 | $7.20 | **$14.40** |
| 10 | **Key Vault Standard** | `key_vault` | Standard, 10k ops/mes *(precio real calc.)* | 1 | $0.03 | **$0.03** |
| 11 | **Disk Encryption (CMK)** | `key_vault` | Customer-Managed Key vía KV | 1 | $0.00 | **$0.00** |
| 12 | **Snapshots OS Disk ×2 VMs** | `snapshots` | E10 128GiB Standard SSD ×2 *(precio real calc.)* | 2 | $9.60 | **$19.20** |
| 13 | **Snapshot Transactions** | `snapshots` | 100 units × $0.002 | 100 | $0.002 | **$0.20** |
| 14 | Budget Alert | `governance` | Gratuito | — | $0.00 | **$0.00** |
| | | | | | **TOTAL REAL** | **$183.07** |


---

## ESTRATEGIA FINOPS — AHORROS APLICADOS

| Optimización | Impacto Estimado |
|:---|---:|
| Lifecycle Management Blob (30d Cool / 180d Delete) | -70% en Storage |
| Auto-inflate Event Hub (no sobreaprovisionamiento) | -$87.60/mes si no se usa |
| Logic App en Consumption (solo paga por uso) | -$X vs dedicado |
| Alertas de budget al 80% y 95% | Prevención proactiva |

---

## COMPARATIVA DE ALTERNATIVAS

| Solución | Costo Mensual | Observación |
|:---|---:|:---|
| **SentinelOps (este proyecto)** | **$183.07** | ✅ Optimizado, modular, IaC |
| Azure Sentinel (nativo) | ~$300-500 | Más costoso, menos control |
| Datadog | ~$400+ | Alta visibilidad, vendor lock-in |
| New Relic | ~$350+ | Buena cobertura, costoso en escala |
| Sin monitoreo | $0 | ❌ Riesgo operacional alto |

---

## PROYECCIÓN ANUAL

| Mes | Costo Est. | Acumulado |
|:---:|---:|---:|
| Mayo 2026 | $183.07 | $183.07 |
| Junio 2026 | $183.07 | $366.14 |
| Julio 2026 | $183.07 | $549.21 |
| Agosto 2026 | $183.07 | $732.28 |
| Septiembre 2026 | $183.07 | $915.35 |
| Octubre 2026 | $183.07 | $1,098.42 |
| Noviembre 2026 | $183.07 | $1,281.49 |
| Diciembre 2026 | $183.07 | $1,464.56 |
| Enero 2027 | $183.07 | $1,647.63 |
| Febrero 2027 | $183.07 | $1,830.70 |
| Marzo 2027 | $183.07 | $2,013.77 |
| Abril 2027 | $183.07 | $2,196.84 |
| **TOTAL AÑO** | | **$2,196.84** |

---

## ALERTAS DE MONITOREO COSTO (10 Reglas)

| # | Alerta | Severidad | Canal | Threshold |
|:---:|:---|:---:|:---|:---|
| 1 | VM Vector Down | Sev0 | Telegram + Slack | VmAvailabilityMetric < 1 |
| 2 | CPU Saturada | Sev1 | Slack + Email | CPU > 90% por 10 min |
| 3 | Memoria Baja | Sev1 | Slack + Email | Memoria < 500MB |
| 4 | Disco IOPS Alto | Sev1 | Slack + Email | IOPS > 85% |
| 5 | VM Loki Down | Sev0 | Telegram + Slack | VmAvailabilityMetric < 1 |
| 6 | Event Hub Throttling | Sev2 | Slack | ThrottledRequests > 0 |
| 7 | Logic App Fallida | Sev1 | Slack + Email | RunsFailed > 0 |
| 8 | Storage Egress Alto | Sev2 | Slack | Egress > 5GB/hora |
| 9 | Budget 80% ($144) | Sev3 | Email | GreaterThan 80% |
| 10 | Budget 95% ($171) | Sev1 | Slack + Email | GreaterThan 95% |

---

*Estimación generada con Azure Pricing Calculator — East US — Pay-as-you-go*
*Mercately | SentinelOps | Cloud Architecture 2026*
