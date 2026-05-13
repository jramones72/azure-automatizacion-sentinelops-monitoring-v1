# 🏷️ Módulo de Optimización de Costos (FinOps)

## 📋 Descripción
Este módulo implementa estrategias avanzadas de FinOps para optimizar el gasto en Azure del proyecto SentinelOps. Incluye exportación de costos, alertas de presupuesto mejoradas, recomendaciones de Azure Advisor y herramientas para análisis de costos.

## 🎯 Objetivos
1. **Visibilidad completa**: Exportar datos de costos para análisis
2. **Control proactivo**: Alertas de presupuesto con forecast
3. **Optimización**: Recomendaciones de Azure Advisor (aplicación manual o Policy documentada)
4. **Ahorro garantizado**: Recomendaciones de reservas y right-sizing

## 🏗️ Arquitectura

```mermaid
graph TB
    A[Azure Cost Management] --> B[Export Monthly]
    B --> C[Storage Account]
    C --> D[Power BI / Excel]
    
    E[Azure Advisor] --> F[Revision manual o Policy documentada]
    
    H[Consumption Budget] --> I[Alertas 50%, 80%, 95%]
    I --> J[Email + Slack]
    
    K[Reservations] --> L[~40% savings]
    
    M[Auto-shutdown] --> N[Dev environments only]
```

## 📊 Características

### 1. Exportación de Costos
- **Frecuencia**: Mensual
- **Formato**: CSV
- **Destino**: Azure Blob Storage
- **Contenido**: Uso actual + Forecast

### 2. Alertas de Presupuesto Mejoradas
- **Actual**: 50%, 80%, 95% del presupuesto
- **Forecast**: 100% de proyección
- **Canales**: Email + Action Groups
- **Granularidad**: Por resource group

### 3. Azure Policy (Advisor)
- La asignación automática de **Policy** con un `policySetDefinitionId` genérico fue **retirada** del módulo hasta disponer de una initiative válida en la suscripción.
- Aplicar manualmente recomendaciones de **Azure Advisor** desde el portal o con una policy documentada por el equipo de cloud.

### 4. Auto-shutdown y reservas
- **Auto-shutdown**: Solo cuando `environment = "dev"` (recursos `azurerm_dev_test_global_vm_shutdown_schedule`).
- **Reservations**: Ver outputs `reservation_recommendations` y Azure Portal.

### 5. Dashboard y Reporting
- **URL directa**: Cost Analysis en Azure Portal
- **Integración**: Power BI, Excel, Tableau
- **KPIs**: Utilización, tendencias, anomalías
- **Recomendaciones**: Accionables con ROI estimado

## 🚀 Uso

### Variables Requeridas
```hcl
module "cost_optimization" {
  source               = "../../modules/cost_optimization"
  rg_id                = data.azurerm_resource_group.main.id
  storage_account_name = module.storage.st_name
  monthly_budget       = 200.0
  alert_emails         = ["team@example.com"]
  action_group_id      = module.notifications.action_group_id
  subscription_id      = var.subscription_id
  location             = "eastus"
  environment          = "prod"  # dev, staging, prod
  vector_vm_id         = module.compute.vector_vm_id
  loki_vm_id           = module.compute.loki_vm_id
  slack_webhook_url    = var.slack_webhook_url
  tags                 = var.tags
}
```

### Outputs Disponibles
```hcl
# URL para análisis de costos
cost_analysis_url = "https://portal.azure.com/..."

# Recomendaciones de reservas
reservation_recommendations = {
  vector_vm = {
    estimated_savings = "~$145.78 anuales"
    recommendation    = "Considerar reserva de 1 año"
  }
}

# Proyección mensual
monthly_forecast = {
  current_month = {
    estimated_cost = "~$160"
    status         = "within_budget"
  }
}
```

## 💰 Ahorros Esperados

| Estrategia | Ahorro Estimado | Esfuerzo | Timeline |
|------------|-----------------|----------|----------|
| Reservas de VMs | 40% | Medio | 1 mes |
| Right-sizing | 15-20% | Bajo | 2 semanas |
| Storage Tier Optimization | 20-30% | Medio | 1 mes |
| Delete Unattached Resources | 5-10% | Bajo | 1 semana |
| Spot Instances (dev) | 60-70% | Alto | 2 meses |

## 🔧 Mantenimiento

### Revisión Mensual
1. **Día 1**: Revisar exportación de costos
2. **Día 3**: Analizar recomendaciones de Azure Advisor
3. **Día 5**: Ajustar presupuesto si es necesario
4. **Día 10**: Revisar utilización de reservas

### Acciones Trimestrales
1. **Right-sizing**: Revisar tamaño de VMs
2. **Reservations**: Evaluar nuevas reservas
3. **Policy Updates**: Actualizar políticas de optimización
4. **Budget Review**: Ajustar presupuesto anual

## 🛡️ Consideraciones de Seguridad

### Acceso a Datos de Costos
- **RBAC**: Solo lectores de costos
- **Storage**: Encriptación en reposo y tránsito
- **Export**: SAS tokens con expiración
- **Logging**: Audit trail completo

### Compliance
- **GDPR**: Anonimización de datos personales
- **SOX**: Controles de aprobación de gastos
- **HIPAA**: Segregación de datos de salud
- **PCI DSS**: Protección de datos financieros

## 📈 Métricas de Éxito

| KPI | Target | Frecuencia | Responsable |
|-----|--------|------------|-------------|
| Costo por GB de log | < $0.10/GB | Mensual | Platform Team |
| Budget Utilization | 70-90% | Mensual | FinOps Lead |
| Savings Realized | > 20% | Trimestral | Cloud Architect |
| Recommendation Adoption | > 80% | Mensual | SRE Team |
| Forecast Accuracy | ±10% | Mensual | Data Analyst |

## 🔗 Recursos Adicionales

- [Azure Cost Management Docs](https://docs.microsoft.com/azure/cost-management-billing/)
- [Azure Advisor Best Practices](https://docs.microsoft.com/azure/advisor/advisor-cost-recommendations)
- [FinOps Foundation](https://www.finops.org/)
- [Cloud Financial Management](https://aws.amazon.com/aws-cost-management/)

## 📝 Notas de Versión

### v1.0.0 (2026-05-11)
- ✅ Exportación mensual de costos
- ✅ Alertas de presupuesto mejoradas
- ✅ Recomendaciones de Azure Advisor
- ✅ Auto-shutdown para dev
- ✅ Dashboard integrado

### Roadmap
- v1.1.0: Integración con Power BI
- v1.2.0: Machine Learning para forecast
- v1.3.0: Auto-remediation de recursos huérfanos
- v2.0.0: Multi-cloud cost optimization

---

**Última Actualización:** 2026-05-11  
**Mantenido por:** Equipo Cloud Engineering - Mercately  
**SLA:** 99.9% disponibilidad, <24h response time