# Azure SentinelOps – Alert Severity Model & Governance
**Versión:** 1.0.0  
**Clasificación:** Confidencial - Operaciones IT

## 1. Matriz de Severidades (SLA de Respuesta)

| Severidad | Nombre | Descripción | Tiempo de Respuesta | Escalación |
| :--- | :--- | :--- | :--- | :--- |
| **Sev0** | 🔴 CRÍTICO | Servicio caído (Producción). Impacto financiero real. | < 5 min | NOC + Slack @here + Telegram + Email |
| **Sev1** | 🟠 ALTO | Degradación severa. Sin redundancia. | < 15 min | NOC + Slack @channel + Email |
| **Sev2** | 🟡 MEDIO | Degradación moderada. Funcionalidad secundaria. | < 1 hora | Slack + Email |
| **Sev3** | 🔵 BAJO | Alerta informativa. Revisión necesaria. | < 4 horas | Email (Horario Laboral) |
| **Sev4** | ⚪ INFO | Métricas de tendencia / Capacity Planning. | Próximo Sprint | Reporte Tri-semanal |

## 2. Prohibiciones Absolutas (Leyes de Seguridad)
- **Bloqueo de Humanos:** Queda estrictamente prohibido el uso de cuentas de usuario con rol `Owner` o `Contributor` en Producción fuera de ventanas PIM.
- **Identidades:** Solo se permite el uso de **Managed Identities** para la comunicación entre servicios.
- **Red:** Ningún servicio de datos (Key Vault, Storage, Event Hub) debe tener acceso público habilitado.
