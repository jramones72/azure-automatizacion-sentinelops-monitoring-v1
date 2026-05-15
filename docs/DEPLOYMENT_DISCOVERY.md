# SentinelOps - Fase 0: Módulo de Descubrimiento (Discovery)

El módulo de Discovery (`scripts/discovery.sh`) es el cimiento de SentinelOps. Su objetivo principal es extraer una radiografía exhaustiva de todos los componentes desplegados en la suscripción de Azure, documentar su estado, identificar brechas de configuración e inventariar políticas críticas de observabilidad antes de cualquier intervención técnica.

## 🛠️ Arquitectura del Motor de Descubrimiento

El proceso se divide en **10 submódulos** que utilizan consultas a **Azure Resource Graph (KQL)** para un rendimiento inmediato en la extracción de datos de la plataforma.

1. **Inventario General y Brechas Base (`inventory.json`):** Extrae contadores totales de recursos, separando Máquinas Virtuales, Componentes de Red (incluyendo natGateways), Storage y PaaS.
2. **Backups (`backups.json`):** Audita el Recovery Services Vault para comprobar el `protectionState` de las VMs. Un estado sin protección levanta alertas inmediatas.
3. **Alertas de Azure Monitor (`alerts.json`):** Busca en todo el tenant reglas de `metricalerts` y `scheduledqueryrules` para verificar si el entorno tiene notificaciones proactivas activadas.
4. **Anatomía de Cómputo (`vms_detail.json`):** Extrae metadata profunda de las Máquinas Virtuales: SKU (`vmSize`), SO (`osType`), Etiquetas (`tags`), y detalles de la imagen base.
5. **Topología de Redes (`networks.json`):** Inventaría VNETs, Subnets, Tablas de Rutas, NSGs, e IPs públicas para visualizar la segmentación.
6. **Servicios PaaS (`paas.json`):** Descubre componentes como Load Balancers y Cuentas de Almacenamiento.
7. **FinOps y Azure Advisor (`advisor.json`):** Recopila recomendaciones activas de costos, confiabilidad y seguridad directamente desde Microsoft Advisor.
8. **Asignaciones de Roles (RBAC) (`rbac.json`):** Exporta los permisos concedidos en la suscripción (`roleAssignments`) identificando quiénes (`User` o `ServicePrincipal`) tienen roles aplicados y sus IDs.
9. **Generación del Reporte HTML/PDF (`generate_report.js`):** Script de Node.js que unifica todos los JSON. Utiliza un diseño corporativo responsivo (`CSS`) y convierte estructuras aplanadas (`properties_xxx`) a tablas ejecutivas. Convierte el HTML final a PDF mediante **Microsoft Edge Headless**, previniendo problemas de paginación mediante el uso de `page-break-inside: avoid;` a nivel de fila (`tr`).
10. **Mapeador Arquitectónico Mermaid (`generate_architecture_map.js`):** Escanea las agrupaciones por Resource Group y renderiza un código de diagrama dinámico (`Mermaid`) relacionando VMs, Load Balancers y Cuentas de Almacenamiento lógicamente.

## 📦 Artefactos Generados

Cada ejecución (ejecutando `bash scripts/deploy_by_phase.sh 0`) inyectará automáticamente una fecha a los archivos. Todos se almacenan en el directorio `inventory/outputs/`:

*   `Mercately_Cloud_Assessment_FECHA_HORA_FINAL.pdf`: **(Entregable Principal)** Documento PDF corporativo que consolida el análisis.
*   `Mercately_Cloud_Assessment_FECHA_HORA.html`: Archivo fuente web con la estructura pura y estilos visuales.
*   `Mercately_Architecture_Map_FECHA_HORA.md`: Código nativo Mermaid. Puede previsualizarse en VS Code o en el [Mermaid Live Editor](https://mermaid.live).
*   `*_FECHA_HORA.json`: 10 archivos crudos de datos para ingesta en otros sistemas de inteligencia.

## 🧠 Consideraciones Técnicas Importantes

*   **Aplanamiento de Azure Graph:** Las consultas KQL (ej. `project properties.category`) aplanan los nombres de los nodos JSON cuando se guardan a disco (`properties_category`). Este detalle está gestionado nativamente en el renderizador de Javascript.
*   **Edge Headless:** La renderización de tablas largas con CSS se realiza a través de MS Edge (`msedge.exe`). Esto soluciona problemas de colapso de memoria de bibliotecas node clásicas en documentos extensos.
*   **Clean Up:** Se recomienda realizar una purga ocasional en la carpeta `inventory/outputs/` para mantener únicamente la auditoría vigente del mes.
