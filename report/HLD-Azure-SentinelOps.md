# AZURE SENTINELOPS: Well-Architected Monitoring Foundation
**Documento de Diseño Arquitectónico (High-Level Design)**

---
**Preparado para:** Mesa Directiva y CTO de Mercately  
**Estado:** Producción (Production-Ready)  
**Clasificación:** Confidencial  
**Fecha:** 11 de Mayo de 2026  
**Autor:** Antigravity Cloud Architect

---

## 1. Introducción y Visión Ejecutiva
Este proyecto establece la base de observabilidad para las aplicaciones Ruby de Mercately. La visión es eliminar los puntos ciegos operativos mediante una arquitectura **Agentless**, reduciendo el costo de propiedad (TCO) y garantizando que ningún error crítico pase desapercibido.

## 2. Arquitectura Oficial y Diagramas
El flujo de datos se basa en el principio de **Mínimo Privilegio**:
1. **Source:** VMs (Ruby on Rails) emiten telemetría vía Diagnostic Settings.
2. **Transport:** Azure Event Hub actúa como bus de datos resiliente.
3. **Ingestión:** Vector (High-Performance Aggregator) transforma y normaliza.
4. **Storage:** Grafana Loki + Azure Blob Storage (Optimización de costos).

## 3. WAF Compliance y Zero Trust
* **Seguridad:** Uso estricto de Managed Identities. No existen contraseñas ni Access Keys en el código.
* **Red:** Aislamiento total mediante Private Endpoints. Los datos nunca tocan internet pública.

## 4. Gobernanza Financiera (FinOps)
* **Tiering:** Implementación de Hot/Cool storage automático para logs históricos.
* **Presupuesto:** Alerta activa de $200 USD/mes con notificaciones automáticas al CTO.

## 5. Matriz de Alertas Críticas (Anti-Fatigue)
Para evitar la fatiga por alertas, solo notificamos lo accionable:
- **Sev0 (Crítico):** Telegram + Slack + Email (Caída total, Event Hub Lag > 30m).
- **Sev1 (Alto):** Slack + Email.

## 6. Ciclo de Vida y Fases de Implementación
- **Fase 0:** Discovery e Inventario (Obligatorio).
- **Fase 1-4:** Infraestructura, Seguridad y Alertas.
- **Fase 5:** Resiliencia (Backup e Inmutabilidad).

## 7. Paneles de Visualización y Dashboards
* **Grafana (Deep Dive):** Tableros específicos para Ruby on Rails (Latencia, Errores 5xx).
* **Azure Monitor Dashboard:** Vista ejecutiva de la salud de la infraestructura.

## 8. Operación, Idempotencia y Zero Downtime
La arquitectura es **Idempotente** y garantiza que no haya pérdida de logs durante mantenimientos gracias al buffer de Event Hub.

## 9. Conclusión y Siguientes Pasos
SentinelOps posiciona a Mercately en un nivel de madurez técnica superior. Siguiente paso: Ejecución del script de Discovery.
