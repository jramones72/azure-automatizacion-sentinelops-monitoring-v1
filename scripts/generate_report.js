const fs = require('fs');
const path = require('path');

const dateArg = process.argv[2];
if (!dateArg) {
    console.error("Error: Se debe proporcionar la fecha como argumento.");
    process.exit(1);
}

const outputDir = path.join(__dirname, '..', 'inventory', 'outputs');
const logoUri = '../../logo/logo-mercately.png';

// Formatear la fecha '14_05_2026_13_35_43' a '14/05/2026 13:35:43'
const now = new Date();
const formattedDate = now.toLocaleDateString('es-ES', { day: '2-digit', month: '2-digit', year: 'numeric' }) + ' ' + 
                     now.toLocaleTimeString('es-ES', { hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: false });

const advisorTranslations = {
    "Machines should be configured to periodically check for missing system updates": "Las máquinas deben configurarse para buscar periódicamente actualizaciones pendientes",
    "Consider virtual machine reserved instance to save over the on-demand costs": "Considerar Instancias Reservadas (RI) para optimizar costos bajo demanda",
    "Right-size or shutdown underutilized virtual machines": "Ajustar el tamaño o apagar máquinas virtuales subutilizadas",
    "Enable soft delete to protect your backup data": "Habilitar 'Soft Delete' para proteger datos de respaldo",
    "Fault tolerance should be enabled for your disks": "La tolerancia a fallos debe estar habilitada para los discos",
    "Storage accounts should migrate to new Azure Resource Manager resources": "Las cuentas de almacenamiento deben migrar a nuevos recursos de ARM",
    "Linux virtual machines should enable Azure Disk Encryption or EncryptionAtHost.": "Las máquinas virtuales Linux deben habilitar Azure Disk Encryption o EncryptionAtHost",
    "Enable Trusted Launch foundational excellence, and modern security for Existing Generation 2 VM(s)": "Habilitar Inicio Seguro (Trusted Launch) para seguridad moderna en VMs Gen 2",
    "Enable Backups on your Virtual Machines": "Habilitar Backups en sus máquinas virtuales",
    "Migrate workload to Virtual Machine Scale Sets Flex": "Migrar cargas de trabajo a Virtual Machine Scale Sets Flex",
    "Virtual machines and virtual machine scale sets should have encryption at host enabled": "Habilitar el cifrado en el host para VMs y Conjuntos de Escalas",
    "Guest Configuration extension should be installed on machines": "La extensión 'Guest Configuration' debe estar instalada en las máquinas",
    "Enable Soft Delete to protect your blob data": "Habilitar Soft Delete para proteger sus datos de blobs",
    "Azure Backup should be enabled for virtual machines": "Azure Backup debe estar habilitado para las máquinas virtuales",
    "Subscriptions should have a contact email address for security issues": "Las suscripciones deben tener un correo de contacto para temas de seguridad",
    "Security": "Seguridad",
    "Cost": "Costos",
    "Performance": "Rendimiento",
    "High availability": "Alta Disponibilidad",
    "HighAvailability": "Alta Disponibilidad",
    "Operational Excellence": "Excelencia Operativa",
    "OperationalExcellence": "Excelencia Operativa",
    "High": "Alto",
    "Medium": "Medio",
    "Low": "Bajo"
};

const translateText = (text) => advisorTranslations[text] || text;

const loadJson = (prefix) => {
    try {
        const file = path.join(outputDir, `${prefix}_${dateArg}.json`);
        const content = fs.readFileSync(file, 'utf8');
        return JSON.parse(content).data || [];
    } catch (e) { return []; }
};

const inventory = loadJson('inventory');
const gaps_tags = loadJson('gaps_tags');
const vms = loadJson('vms_detail');
const networks = loadJson('networks');
const paas = loadJson('paas');
const advisor = loadJson('advisor');
const schedules = loadJson('schedules');
const rbac = loadJson('rbac');
const backups = loadJson('backups');
const alerts = loadJson('alerts');

const vnets = networks.filter(n => n.type.toLowerCase().includes('virtualnetworks'));
const nsgs = networks.filter(n => n.type.toLowerCase().includes('networksecuritygroups'));
const publicIps = networks.filter(n => n.type.toLowerCase().includes('publicipaddresses'));
const natGateways = networks.filter(n => n.type.toLowerCase().includes('natgateways'));

const lbs = paas.filter(p => p.type.toLowerCase().includes('loadbalancers'));
const storage = paas.filter(p => p.type.toLowerCase().includes('storageaccounts'));

const html = `
<style>
  body { font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; color: #2d3748; line-height: 1.6; margin: 0; padding: 20px 40px; }
  h1, h2, h3 { color: #1a365d; }
  .header { text-align: center; border-bottom: 4px solid #3182ce; padding-bottom: 20px; margin-bottom: 30px; }
  .header img { max-width: 250px; margin-bottom: 10px; }
  .header h1 { margin: 0; font-size: 28px; }
  .header p { color: #718096; margin: 5px 0 0 0; }
  
  .narrative { background-color: #f7fafc; border-left: 4px solid #4299e1; padding: 15px; margin: 20px 0; border-radius: 4px; font-size: 14px; }
  .intro, .conclusion { font-size: 14px; margin-bottom: 20px; text-align: justify; }
  
  .toc { background-color: #f8fafc; border: 1px solid #e2e8f0; padding: 20px; border-radius: 8px; margin-bottom: 30px; }
  .toc h2 { margin-top: 0; border-bottom: none; }
  .toc ul { list-style-type: none; padding-left: 0; }
  .toc li { margin-bottom: 8px; font-weight: 500; color: #2b6cb0; }
  
  h2 { border-bottom: 2px solid #edf2f7; margin-top: 40px; padding-bottom: 5px; color: #2b6cb0; page-break-after: avoid; }
  table { width: 100%; border-collapse: collapse; margin-top: 15px; font-size: 13px; box-shadow: 0 1px 3px rgba(0,0,0,0.1); page-break-inside: auto; }
  tr { page-break-inside: avoid; page-break-after: auto; }
  thead { display: table-header-group; }
  th, td { padding: 10px 12px; border: 1px solid #e2e8f0; text-align: left; }
  th { background-color: #ebf8ff; color: #2b6cb0; font-weight: 600; text-transform: uppercase; font-size: 11px; }
  tr:nth-child(even) { background-color: #f8fafc; }
  .badge { padding: 4px 8px; border-radius: 4px; font-size: 11px; font-weight: bold; }
  .badge-danger { background-color: #fed7d7; color: #c53030; }
  .badge-warning { background-color: #feebc8; color: #c05621; }
  .badge-success { background-color: #c6f6d5; color: #276749; }
  .badge-info { background-color: #bee3f8; color: #2b6cb0; }
  
  .summary-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 15px; margin-top: 20px; }
  .stat-card { background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 15px; text-align: center; box-shadow: 0 2px 4px rgba(0,0,0,0.05); }
  .stat-card h3 { margin: 0 0 5px 0; font-size: 12px; color: #718096; text-transform: uppercase; }
  .stat-card .value { font-size: 28px; font-weight: bold; color: #2d3748; }
  
  .footer { margin-top: 50px; text-align: center; font-size: 12px; color: #a0aec0; border-top: 1px solid #e2e8f0; padding-top: 20px; }
  .page-break { page-break-before: always; }
  @media print {
    @page { margin: 15mm; }
    body { -webkit-print-color-adjust: exact; print-color-adjust: exact; margin: 0; }
    .footer { display: none; }
  }
</style>

<div class="header">
    <img src="${logoUri}" alt="Logo Mercately" />
    <h2 style="color: #3182ce; font-weight: 600; margin-bottom: 5px; border: none; text-transform: uppercase; font-size: 16px;">Fase 0 - Infrastructure Discovery & Audit</h2>
    <h1 style="margin-top: 0;">Cloud Assessment & Architecture Audit</h1>
    <p>Documento Oficial de Inteligencia y Auditoría de Infraestructura Azure</p>
    <p>Fecha de Corte: <strong>${formattedDate}</strong></p>
</div>

<div class="toc">
    <h2>Índice</h2>
    <ul>
        <li>I. Introducción y Propósito</li>
        <li>II. Resumen Ejecutivo (Dashboard)</li>
        <li>III. Topología de Red y Seguridad Perimetral</li>
        <li>IV. Cómputo: Anatomía de Máquinas Virtuales</li>
        <li>V. Servicios Administrados (PaaS) y Almacenamiento</li>
        <li>VI. Identidad y Accesos (RBAC)</li>
        <li>VII. Observabilidad, Backups y Alertas</li>
        <li>VIII. Finanzas y Recomendaciones (Advisor & Tags)</li>
        <li>IX. Conclusiones y Recomendaciones Estratégicas</li>
    </ul>
</div>

<div class="page-break"></div>

<h2 id="intro">I. Introducción y Propósito</h2>
<div class="intro">
    <p>El presente documento constituye una <strong>Auditoría Arquitectónica y de Postura Técnica</strong> del entorno Cloud de Mercately hospedado en Microsoft Azure. Ha sido generado de forma automatizada (Fase 0 - SentinelOps Discovery) utilizando Azure Resource Graph para extraer metadatos profundos de red, cómputo, almacenamiento y seguridad.</p>
    <p>El propósito principal es proporcionar visibilidad absoluta sobre el estado actual de la infraestructura antes de emprender iniciativas de modernización, optimización de costos o despliegues de automatización. Cada sección aborda pilares del <em>Azure Well-Architected Framework</em>: Seguridad, Fiabilidad, Excelencia Operativa y Optimización de Costos.</p>
</div>

<h2 id="dashboard">II. Resumen Ejecutivo (Dashboard)</h2>
<div class="summary-grid">
    <div class="stat-card"><h3>Total Recursos</h3><div class="value">${inventory.length}</div></div>
    <div class="stat-card"><h3>Máquinas Virtuales</h3><div class="value">${vms.length}</div></div>
    <div class="stat-card"><h3>Redes (VNETs)</h3><div class="value">${vnets.length}</div></div>
    <div class="stat-card"><h3>IPs Públicas</h3><div class="value">${publicIps.length}</div></div>
    <div class="stat-card"><h3>NAT Gateways</h3><div class="value">${natGateways.length}</div></div>
    <div class="stat-card"><h3>Storage Accounts</h3><div class="value">${storage.length}</div></div>
    <div class="stat-card"><h3>Load Balancers</h3><div class="value">${lbs.length}</div></div>
    <div class="stat-card"><h3>Políticas Backup</h3><div class="value" style="${backups.length === 0 ? 'color: #e53e3e;' : ''}">${backups.length}</div></div>
    <div class="stat-card"><h3>Reglas de Alerta</h3><div class="value" style="${alerts.length === 0 ? 'color: #e53e3e;' : ''}">${alerts.length}</div></div>
    <div class="stat-card"><h3>Recomendaciones</h3><div class="value">${advisor.length}</div></div>
</div>
<div style="font-size: 11px; color: #e53e3e; margin-top: 5px; font-weight: bold;">
    * Los valores en rojo (0) indican una ausencia crítica de configuración que debe ser remediada.
</div>

<div class="page-break"></div>

<h2 id="networks">III. Topología de Red y Seguridad Perimetral</h2>
<div class="narrative">
    La red es la columna vertebral del entorno. Aquí detallamos las Redes Virtuales (VNETs), Grupos de Seguridad (NSGs), Puertas de Enlace NAT e IPs Públicas. Una cantidad elevada de IPs Públicas asignadas directamente a VMs puede representar un riesgo de seguridad, por lo que se recomienda el uso centralizado de Bastion, NAT Gateways o Application Gateways.
</div>

<div style="text-align: center; margin: 25px 0; page-break-inside: avoid;">
    <img src="../../diagramas_de_infraestructura/diagrama_descubrimiento/diagrama_arquitectura_fc_v2.png" style="max-width: 100%; border-radius: 8px; border: 1px solid #e2e8f0; box-shadow: 0 4px 6px rgba(0,0,0,0.1);" alt="Arquitectura Lógica SentinelOps" />
    <p style="font-size: 11px; color: #718096; margin-top: 8px; font-style: italic;">Figura 1: Mapa Lógico de Arquitectura y Flujo de Red (Mercately Cloud Environment)</p>
</div>

<table>
    <tr><th>Recurso de Red</th><th>Tipo de Componente</th><th>Ubicación</th><th>Grupo de Recursos</th></tr>
    ${networks.length === 0 ? '<tr><td colspan="4">No se detectaron componentes de red.</td></tr>' : 
    networks.map(r => `<tr><td><strong>${r.name}</strong></td><td>${r.type.split('/').pop()}</td><td>${r.location}</td><td>${r.resourceGroup}</td></tr>`).join('')}
</table>

<h2 id="compute">IV. Cómputo: Anatomía de Máquinas Virtuales (VMs)</h2>
<div class="narrative">
    El inventario de cómputo revela el tamaño (CPU/RAM) y el Sistema Operativo subyacente de cada nodo. Se deben revisar las SKU utilizadas para evitar el sobre-dimensionamiento (Oversizing) y confirmar que las imágenes base cuentan con soporte vigente y parches de seguridad.
</div>
<table>
    <tr><th>Nombre de Máquina</th><th>Tamaño (SKU)</th><th>SO</th><th>Etiquetas (Tags)</th><th>Grupo de Recursos</th></tr>
    ${vms.length === 0 ? '<tr><td colspan="5">No se detectaron VMs.</td></tr>' : 
    vms.map(r => {
        const vmSize = r.properties_hardwareProfile_vmSize || r['properties.hardwareProfile.vmSize'] || r['properties_hardwareProfile']?.vmSize || 'Desconocido';
        const osType = r.properties_storageProfile_osDisk_osType || r['properties.storageProfile.osDisk.osType'] || 'Desconocido';
        const tags = r.tags && Object.keys(r.tags).length > 0 ? Object.entries(r.tags).map(([k,v]) => `${k}:${v}`).join(', ') : '<i>(Sin etiquetas)</i>';
        return `<tr><td><strong>${r.name}</strong></td><td><span class="badge badge-info">${vmSize}</span></td><td>${osType}</td><td><span style="font-size:10px;color:#718096">${tags}</span></td><td>${r.resourceGroup}</td></tr>`;
    }).join('')}
</table>

<h2 id="paas">V. Servicios Administrados (PaaS) y Almacenamiento</h2>
<div class="narrative">
    Inventario de servicios nativos de nube, incluyendo cuentas de almacenamiento y balanceadores de carga. Es vital asegurar que los Storage Accounts tengan el acceso público deshabilitado si alojan información sensible.
</div>
<table>
    <tr><th>Nombre del Servicio</th><th>Tipo de Recurso</th><th>Ubicación</th></tr>
    ${paas.length === 0 ? '<tr><td colspan="3">No se detectaron servicios PaaS.</td></tr>' : 
    paas.map(r => `<tr><td><strong>${r.name}</strong></td><td>${r.type.split('/').pop()}</td><td>${r.location}</td></tr>`).join('')}
</table>

<div class="page-break"></div>

<h2 id="identity">VI. Identidad y Accesos (Role Assignments / RBAC)</h2>
<div class="narrative">
    Visualización de las asignaciones de roles. Permite auditar quién tiene acceso a qué recursos. Se recomienda aplicar el principio de Privilegios Mínimos (Zero Trust) y depurar usuarios o Service Principals inactivos con acceso de nivel "Contributor" u "Owner".
</div>
<table>
    <tr><th>Asignación (ID)</th><th>Tipo de Principal</th><th>Definición de Rol</th></tr>
    ${rbac.length === 0 ? '<tr><td colspan="3">No se pudieron extraer las asignaciones de roles (requiere privilegios de Owner/User Access Administrator) o no hay custom roles.</td></tr>' : 
    rbac.slice(0, 30).map(r => `<tr><td>${r.name}</td><td>${r.properties_principalType || 'Unknown'}</td><td>${(r.properties_roleDefinitionId || '').split('/').pop()}</td></tr>`).join('')}
</table>

<h2 id="observability">VII. Observabilidad, Backups y Alertas</h2>
<div class="narrative">
    Este bloque consolida los mecanismos de fiabilidad y observabilidad del sistema: Políticas de Respaldo (para mitigación contra Ransomware/Pérdida de datos) y Reglas de Alertas en Azure Monitor.
</div>
<h3>A. Resiliencia de Datos (Backups)</h3>
<table>
    <tr><th>Elemento Protegido</th><th>Estado</th></tr>
    ${backups.length === 0 ? '<tr><td colspan="2">⚠️ CRÍTICO: No se encontraron políticas de respaldo (Recovery Services Vault). El entorno es altamente vulnerable a pérdida de datos irreversible.</td></tr>' : 
    backups.map(r => `<tr><td>${r.name}</td><td><span class="badge badge-${r.properties_protectionState === 'Protected' ? 'success' : 'danger'}">${r.properties_protectionState || 'Unknown'}</span></td></tr>`).join('')}
</table>

<h3>B. Reglas de Azure Monitor (Alertas)</h3>
<table>
    <tr><th>Nombre de la Alerta</th><th>Descripción</th><th>Estado</th></tr>
    ${alerts.length === 0 ? '<tr><td colspan="3">⚠️ CRÍTICO: <strong>0 Alertas configuradas.</strong> Azure Monitor no posee reglas activas de notificación (CPU, Memoria, Logs). El entorno es ciego ante fallas en tiempo real.</td></tr>' : 
    alerts.map(r => `<tr><td>${r.name}</td><td>${r.properties_description || 'N/A'}</td><td><span class="badge badge-${r.properties_enabled ? 'success' : 'danger'}">${r.properties_enabled ? 'Activa' : 'Inactiva'}</span></td></tr>`).join('')}
</table>

<h2 id="finance">VIII. Finanzas y Recomendaciones (Advisor & Tags)</h2>
<div class="narrative">
    Las recomendaciones de Azure Advisor apuntan a mejoras de seguridad y optimización de costos. Adicionalmente, se listan los recursos que carecen de etiquetas (Tags), lo cual dificulta la facturación segmentada.
</div>
<h3>A. Recomendaciones Nativas (Azure Advisor)</h3>
<table>
    <tr><th>Recomendación</th><th>Categoría</th><th>Impacto</th></tr>
    ${(function() {
        if (advisor.length === 0) return '<tr><td colspan="3">No hay recomendaciones activas en Azure Advisor o no se tienen los permisos necesarios para leerlas.</td></tr>';
        
        const seen = new Set();
        const uniqueAdvisor = advisor.filter(r => {
            const prob = r.properties_shortDescription?.problem || r.properties_shortDescription_problem || r.name;
            if (seen.has(prob)) return false;
            seen.add(prob);
            return true;
        });

        const highs = uniqueAdvisor.filter(r => r.properties_impact === 'High').slice(0, 5);
        const mediums = uniqueAdvisor.filter(r => r.properties_impact === 'Medium').slice(0, 5);
        const lows = uniqueAdvisor.filter(r => r.properties_impact === 'Low').slice(0, 5);
        const topAdvisor = [...highs, ...mediums, ...lows];
        
        return topAdvisor.map(r => {
            const impact = r.properties_impact || 'Low';
            const category = r.properties_category || 'General';
            const problem = r.properties_shortDescription?.problem || r.properties_shortDescription_problem || r.name;
            const badgeClass = impact === 'High' ? 'danger' : (impact === 'Medium' ? 'warning' : 'info');
            return `<tr><td>${translateText(problem)}</td><td>${translateText(category)}</td><td><span class="badge badge-${badgeClass}">${translateText(impact)}</span></td></tr>`;
        }).join('');
    })()}
</table>

<h3>B. Recursos sin Etiquetar (Tagging Gaps)</h3>
<table>
    <tr><th>Recurso sin Etiqueta Institucional</th><th>Tipo</th></tr>
    ${(function() {
        const ignoredTypes = ['extensions', 'datacollectionrules', 'networkinterfaces', 'disks'];
        const filteredGaps = gaps_tags.filter(r => {
            const t = (r.type || '').toLowerCase();
            return !ignoredTypes.some(it => t.includes(it));
        });

        if (filteredGaps.length === 0) return '<tr><td colspan="2">Todos los recursos principales escaneados tienen etiquetas (Tags) asignadas.</td></tr>';
        
        const tagCounts = {};
        filteredGaps.forEach(r => {
            const typeStr = (r.type || 'Unknown').split('/').pop();
            const key = `${r.name}|${typeStr}`;
            if (!tagCounts[key]) tagCounts[key] = { name: r.name, type: typeStr, count: 0 };
            tagCounts[key].count++;
        });
        
        const groupedTags = Object.values(tagCounts).sort((a,b) => b.count - a.count);
        return groupedTags.slice(0, 30).map(r => `<tr><td><strong>${r.name}</strong> ${r.count > 1 ? `<span style="font-size:11px;color:#718096">(x${r.count} recursos)</span>` : ''}</td><td>${r.type}</td></tr>`).join('');
    })()}
</table>

<div class="page-break"></div>

<h2 id="conclusion">IX. Conclusiones y Recomendaciones Estratégicas</h2>
<div class="conclusion">
    <p>Tras la ejecución del <em>Discovery Automatizado</em>, se han detectado oportunidades críticas para fortalecer la postura técnica y operativa de la infraestructura de Mercately en Azure:</p>
    <ul>
        <li><strong>Configuración Inmediata de Observabilidad:</strong> Actualmente existen <strong>0 alertas habilitadas</strong> en Azure Monitor, dejando la plataforma completamente ciega ante saturación de CPU, fallos en bases de datos o caídas en la red. Se debe ejecutar la Fase 1 del proyecto SentinelOps para desplegar políticas de métricas automatizadas.</li>
        <li><strong>Implementación de Vault de Respaldo:</strong> No se han detectado componentes bajo el estado de protección en Recovery Services Vault. Se exige con urgencia la configuración de Backups inmutables para mitigar riesgos de Ransomware o corrupción de datos en producción.</li>
        <li><strong>Ordenamiento Financiero (FinOps):</strong> Existe un volumen considerable de componentes sin etiquetar. Es prioritario implementar Azure Policies que fuercen el uso de Tags (como "Environment" y "Project") para poder trazar con precisión el origen de los gastos de facturación.</li>
        <li><strong>Auditoría de IPs Públicas:</strong> Hay varias IPs públicas directas. A nivel arquitectónico, se sugiere centralizar el acceso de administración mediante Azure Bastion y consolidar el tráfico de entrada web a través de un Load Balancer (ya existente) o Application Gateway para cerrar puertos externos en VMs.</li>
    </ul>
    <p><strong>Siguiente Paso:</strong> Autorizar la ejecución de los módulos de remediación automatizada para corregir las brechas identificadas de acuerdo al Azure Well-Architected Framework.</p>
</div>

<div style="border: 2px solid #e53e3e; padding: 20px; border-radius: 8px; background-color: #fff5f5; text-align: center; margin-top: 50px; page-break-inside: avoid;">
    <h2 style="color: #c53030; border-bottom: none; margin-top: 0;">⚠️ AVISO DE CONFIDENCIALIDAD ESTRICTA</h2>
    <p style="color: #742a2a; font-size: 14px; font-weight: bold; margin-bottom: 5px;">
        DOCUMENTO CLASIFICADO - USO EXCLUSIVO DE MERCATELY
    </p>
    <p style="color: #742a2a; font-size: 13px; margin-top: 0;">
        Este informe técnico contiene mapas de infraestructura, direcciones IP, y topología de red sensible. Queda estrictamente prohibida su reproducción, divulgación, o distribución parcial o total a terceros ajenos a la organización. Diseñado únicamente para los equipos de Ingeniería, Seguridad y Gerencia interna.
    </p>
</div>

<div class="footer">
    Mercately Cloud Assessment Report • Generado por SentinelOps Discovery • Fase 0
</div>
`;

const mdFilePath = path.join(outputDir, `Mercately_Cloud_Assessment_${dateArg}.html`);
fs.writeFileSync(mdFilePath, html);
console.log(`Cloud Assessment HTML guardado en: ${mdFilePath}`);
