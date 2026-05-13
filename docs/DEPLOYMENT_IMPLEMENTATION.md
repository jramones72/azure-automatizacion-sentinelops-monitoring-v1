# 🚀 Manual de Despliegue: Fases 1 a 7 — Implementación Completa

Este manual guía al equipo de ingeniería a través del despliegue total de la plataforma SentinelOps, desde la creación de la red hasta la entrega de la infraestructura operativa con monitoreo omnicanal.

## 1. Fase de Preparación (Setup Interactivo)

Antes de desplegar, debes preparar las variables y secretos. SentinelOps cuenta con un asistente inteligente para esto.

```bash
# Ejecutar el asistente interactivo
bash scripts/setup.sh
```

**Pasos del Asistente:**
1.  **Azure Context:** Ingresa tu Subscription ID y elige la región (ej: `eastus`).
2.  **Red (VNet/Subnet):** Define si usarás una red existente o si SentinelOps debe crear una nueva.
3.  **Seguridad:** Proporciona tus tokens de Telegram, Slack y credenciales de Gmail SMTP.
4.  **Key Vault:** El script subirá automáticamente estos secretos a Azure Key Vault.

---

## 2. Fase 1-5: Despliegue de Infraestructura (IaC)

Utilizamos el orquestador por fases para minimizar riesgos.

```bash
# Navegar a la carpeta de producción
cd infra/environments/prod

# Fase 1: Desplegar Fundación (Network, Storage, Key Vault, Event Hub, VMs)
bash ../../../scripts/deploy_by_phase.sh 1

# Fase 3: Desplegar Inteligencia (Alertas, Action Groups, Logic Apps)
bash ../../../scripts/deploy_by_phase.sh 3

# Fase 5: Desplegar Resiliencia (Backups e Inmutabilidad)
bash ../../../scripts/deploy_by_phase.sh 5
```

---

## 3. Fase 6: Instalación de Software (Tier 2)

Una vez que las VMs están creadas y protegidas, procedemos a instalar el motor de observabilidad (Vector y Loki).

```bash
# Ejecutar asistente de instalación zero-touch
bash scripts/install_software.sh
```

**¿Qué ocurre en esta fase?**
*   Se instala **Grafana Loki** y se configura para persistir datos en Azure Blob Storage.
*   Se instala **Vector Aggregator** y se configura con la lógica de parseo VRL.
*   Se inyectan las identidades gestionadas (MSI) para que el software no necesite contraseñas.

---

## 4. Fase 7: Validación y Cierre

Finalmente, generamos el reporte técnico final que documenta todo lo construido.

```bash
# Generar reporte As-Built en PDF
bash scripts/generate_final_report.sh
```

### Entregables Finales:
*   ✅ **Loki operativo:** Logs fluyendo y persistidos.
*   ✅ **Alertas activas:** Prueba enviando una alerta de test a Telegram/Slack.
*   ✅ **PDF As-Built:** Documento formal con IPs, recursos y estados de seguridad.

---

## 🛡️ Soporte y Emergencias
En caso de fallo durante el despliegue, consulta el archivo `docs/OPERATIONS_RUNBOOK.md` para procedimientos de recuperación y troubleshooting.
