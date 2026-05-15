# SentinelOps — Plan de Implementación: Fase 1 (Foundation)

Este documento detalla la estrategia técnica para la ejecución de la **Fase 1** del proyecto SentinelOps en el entorno de **Mercately**. El objetivo de esta fase es establecer los cimientos de seguridad, almacenamiento y gobernanza necesarios para soportar el monitoreo avanzado.

---

## 1. Objetivos de la Fase
*   **Centralización de Secretos:** Eliminar contraseñas expuestas mediante el uso de Azure Key Vault.
*   **Persistencia de Logs:** Establecer un almacenamiento inmutable para diagnósticos y auditoría.
*   **Gobernanza Automatizada:** Asegurar que cada nuevo recurso cumpla con los estándares de etiquetado de la organización.
*   **Canales de Notificación:** Configurar la conectividad para alertas críticas.

---

## 2. Acciones Detalladas (¿Qué haremos?)
Se desplegarán los siguientes módulos mediante Terraform:

1.  **Módulo de Seguridad (Key Vault):**
    *   Creación de la bóveda de claves `kv-mercately-prod`.
    *   Configuración de políticas de acceso para administradores y servicios de monitoreo.
2.  **Módulo de Almacenamiento (Storage):**
    *   Despliegue de la cuenta de almacenamiento `stmercatelylogs` para logs de diagnóstico y backups.
3.  **Módulo de Ingesta (Event Hub):**
    *   Creación del Namespace de Event Hub para el procesamiento de telemetría de alta velocidad.
4.  **Módulo de Notificaciones:**
    *   Configuración de **Action Groups** para disparar alertas vía Email y Webhooks (Telegram/Slack).
5.  **Módulo de Gobernanza:**
    *   Implementación de políticas para el cumplimiento de etiquetas institucionales.

---

## 3. Metodología de Ejecución (¿Cómo lo haremos?)
El despliegue se realizará siguiendo el flujo estándar de **Infraestructura como Código (IaC)**:

1.  **Inicialización:** `terraform init` para descargar proveedores y preparar el backend.
2.  **Planificación:** `terraform plan -target=...` para previsualizar exactamente qué recursos se crearán sin modificar nada aún.
3.  **Ejecución:** `terraform apply -auto-approve` con targets específicos para evitar afectar recursos fuera del alcance de la Fase 1.
4.  **Validación:** Verificación post-despliegue de la conectividad y existencia de los recursos en el Portal de Azure.

---

## 4. Estrategia de Almacenamiento
*   **Código Fuente:** Almacenado localmente y sincronizado con el repositorio de GitLab de Mercately.
*   **Estado de Terraform (State):** Inicialmente local (`terraform.tfstate`), con plan de migración a un Backend remoto en Azure Storage para colaboración segura.
*   **Secretos:** No se almacenan en texto plano; se inyectan dinámicamente desde el Key Vault.

---

## 5. Requisitos Técnicos
*   **Sesión de Azure:** Logueo activo mediante `az login`.
*   **Permisos:** Rol de **Colaborador** (Contributor) sobre el Resource Group `rg-produccion-core`.
*   **Proveedores:** Registro activo de `Microsoft.KeyVault`, `Microsoft.Storage`, `Microsoft.EventHub` y `Microsoft.Insights` (Validado exitosamente el 15/05/2026).

---

## 6. Set Completo de Etiquetas Institucionales
Cada recurso creado llevará el siguiente set de metadatos obligatorio:

| Etiqueta | Valor | Descripción |
| :--- | :--- | :--- |
| **Cliente** | `Mercately` | Identificador de la organización. |
| **Environment** | `prd` | Entorno de producción. |
| **CostCenter** | `IT-Infrastructure-001` | Centro de costos para facturación. |
| **Department** | `Engineering-Cloud` | Departamento responsable. |
| **Project** | `SentinelOps-Observability` | Nombre del proyecto maestro. |
| **ManagedBy** | `Terraform` | Indica que el recurso no debe editarse manualmente. |
| **DeploymentDay** | `2026-05-15` | Fecha de creación/despliegue. |
| **BillingModel** | `PayAsYouGo` | Modelo de facturación aplicado. |
| **Criticality** | `High` | Nivel de importancia para el negocio. |

---

**Estado del Plan:** Pendiente de Aprobación por el Usuario.
**Ubicación:** `E:\Mercately\azure-automatizacion-sentinelops-monitoring-v1\fases\fase_1\plan_implementacion_fase_1.md`
