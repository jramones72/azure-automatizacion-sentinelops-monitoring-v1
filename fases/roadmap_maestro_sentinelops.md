# SentinelOps — Roadmap Maestro del Proyecto (Mercately)

Este documento sirve como guía estratégica para el despliegue completo del ecosistema de monitoreo, observabilidad y seguridad SentinelOps.

---

## 🟢 Fase 0: Discovery & Audit (FINALIZADA)
**Objetivo:** Entender el estado actual de la infraestructura y detectar brechas.
*   [x] Escaneo completo de recursos en Azure.
*   [x] Identificación de Gaps en Tags y Backups.
*   [x] Reporte Ejecutivo de Auditoría (PDF).
*   [x] Mapa Lógico de Arquitectura Inicial.

---

## 🟡 Fase 1: Foundation - Cimentación (EN PROCESO)
**Objetivo:** Construir la base segura y escalable en Azure.
*   [ ] Despliegue de **Azure Key Vault** (Seguridad de secretos).
*   [ ] Configuración de **Storage Accounts** (Persistencia de logs).
*   [ ] Creación de la **Autopista de Datos** (Event Hub).
*   [ ] Aplicación de **Gobernanza Automatizada** (Tags obligatorios).
*   [ ] Configuración de Action Groups básicos (Notificaciones nativas de Azure).

---

## ⚪ Fase 2: Data Ingestion - Conectividad
**Objetivo:** Hacer que los servidores hablen con el sistema de monitoreo.
*   [ ] Despliegue del Agente de Azure Monitor (AMA).
*   [ ] Configuración de **Data Collection Rules (DCR)**.
*   [ ] Instalación de **Vector.dev** como pipeline de logs de alto rendimiento.
*   [ ] Conexión de logs de Syslog, Auth y aplicaciones (Postgres, MongoDB, Rails).

---

## ⚪ Fase 3: Intelligence - El "Cerebro" Visual
**Objetivo:** Centralizar la información en un solo tablero de mando.
*   [ ] Instalación del stack de observabilidad (Grafana + Loki + VictoriaMetrics).
*   [ ] Creación de **Dashboards Ejecutivos** (Vistas generales de salud).
*   [ ] Creación de **Dashboards Técnicos** (CPU, Memoria, Disco, Latencia).
*   [ ] Integración con logs de bases de datos.

---

## ⚪ Fase 4: Observability & Alerting - Respuesta a Incidentes
**Objetivo:** Detectar problemas antes que los usuarios y notificar al equipo.
*   [ ] **Grafana Alerting:** Definición de reglas de alerta (Ej: Disco > 90%, Error 500 detectado).
*   [ ] **Contact Points:** Integración con **Telegram, Slack y Email**.
*   [ ] **Notification Policies:** Definición de quién recibe cada alerta según su criticidad.
*   [ ] **Synthetic Monitoring:** Pruebas automáticas de navegación en los sitios de Mercately desde el exterior.

---

## ⚪ Fase 5: Resilience - Protección Total
**Objetivo:** Asegurar la continuidad del negocio.
*   [ ] Configuración de **Azure Backup** para todas las VMs identificadas.
*   [ ] Automatización de Snapshots de discos.
*   [ ] Plan de Recuperación ante Desastres (DRP) básico.

---

**Estado Actual:** Iniciando Fase 1.
**Última Actualización:** 15/05/2026
