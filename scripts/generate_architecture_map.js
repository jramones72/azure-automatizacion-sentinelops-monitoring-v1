const fs = require('fs');
const path = require('path');

const outputDir = path.join(__dirname, '..', 'inventory', 'outputs');

// Find latest execution date by looking at inventory_*
const files = fs.readdirSync(outputDir);
const inventoryFiles = files.filter(f => f.startsWith('inventory_') && f.endsWith('.json'));
if (inventoryFiles.length === 0) {
    console.error("No se encontraron archivos de inventario.");
    process.exit(1);
}
const latestInventory = inventoryFiles.sort().pop();
const dateArg = latestInventory.replace('inventory_', '').replace('.json', '');

const loadJson = (prefix) => {
    try {
        const file = path.join(outputDir, `${prefix}_${dateArg}.json`);
        return JSON.parse(fs.readFileSync(file, 'utf8')).data || [];
    } catch (e) { return []; }
};

const vms = loadJson('vms_detail');
const networks = loadJson('networks');
const paas = loadJson('paas');

const vnets = networks.filter(n => n.type.toLowerCase().includes('virtualnetworks'));
const lbs = paas.filter(p => p.type.toLowerCase().includes('loadbalancers'));
const storage = paas.filter(p => p.type.toLowerCase().includes('storageaccounts'));

// Grouping by Resource Group
const rgs = {};

const addToRg = (rg, type, item) => {
    const r = rg || 'Unassigned_RG';
    if (!rgs[r]) rgs[r] = { vms: [], vnets: [], lbs: [], storage: [] };
    rgs[r][type].push(item);
};

vms.forEach(vm => addToRg(vm.resourceGroup, 'vms', vm));
vnets.forEach(v => addToRg(v.resourceGroup, 'vnets', v));
lbs.forEach(lb => addToRg(lb.resourceGroup, 'lbs', lb));
storage.forEach(s => addToRg(s.resourceGroup, 'storage', s));

let mmd = "graph TD\n";

for (const [rgName, resources] of Object.entries(rgs)) {
    // Only process RGs that have something interesting (to avoid clutter)
    if (resources.vms.length === 0 && resources.vnets.length === 0 && resources.lbs.length === 0) continue;
    
    const safeRgName = rgName.replace(/[^a-zA-Z0-9_]/g, '_');
    mmd += `    subgraph RG_${safeRgName} ["Resource Group: ${rgName}"]\n`;
    
    // Add VNETs
    resources.vnets.forEach(vnet => {
        const safeVnet = vnet.name.replace(/[^a-zA-Z0-9_]/g, '_');
        mmd += `        subgraph VNET_${safeVnet} ["VNET: ${vnet.name}"]\n`;
        // Put VMs that don't have explicit VNET info inside the VNET for now if they share RG
        // (A more complex mapping would parse properties.networkProfile)
        resources.vms.forEach(vm => {
            const safeVm = vm.name.replace(/[^a-zA-Z0-9_]/g, '_');
            mmd += `            VM_${safeVm}("💻 ${vm.name}")\n`;
        });
        mmd += `        end\n`;
    });
    
    // If RG has VMs but no VNETs discovered in the same RG, list them directly
    if (resources.vnets.length === 0) {
        resources.vms.forEach(vm => {
            const safeVm = vm.name.replace(/[^a-zA-Z0-9_]/g, '_');
            mmd += `        VM_${safeVm}("💻 ${vm.name}")\n`;
        });
    }

    // Add LBs
    resources.lbs.forEach(lb => {
        const safeLb = lb.name.replace(/[^a-zA-Z0-9_]/g, '_');
        mmd += `        LB_${safeLb}{{"⚖️ ${lb.name}"}}\n`;
    });

    // Add Storage
    resources.storage.slice(0, 10).forEach(st => { // Limit storage to top 10 per RG to avoid massive clutter
        const safeSt = st.name.replace(/[^a-zA-Z0-9_]/g, '_');
        mmd += `        ST_${safeSt}[("🗄️ ${st.name}")]\n`;
    });

    mmd += `    end\n`;
}

// Add some connections for visual flair (all LBs point to all VMs in the same RG as a generalization for the map)
for (const [rgName, resources] of Object.entries(rgs)) {
    if (resources.lbs.length > 0 && resources.vms.length > 0) {
        resources.lbs.forEach(lb => {
            const safeLb = lb.name.replace(/[^a-zA-Z0-9_]/g, '_');
            // connect to max 3 VMs to avoid exploding the graph rendering
            resources.vms.slice(0, 3).forEach(vm => {
                const safeVm = vm.name.replace(/[^a-zA-Z0-9_]/g, '_');
                mmd += `    LB_${safeLb} -.-> VM_${safeVm}\n`;
            });
        });
    }
}

const mdContent = `# Mapa Arquitectónico (Mermaid)\n\nCopia y pega el siguiente código en [Mermaid Live Editor](https://mermaid.live/) o visualízalo en una extensión compatible.\n\n\`\`\`mermaid\n${mmd}\n\`\`\`\n`;

const outPath = path.join(outputDir, `Mercately_Architecture_Map_${dateArg}.md`);
fs.writeFileSync(outPath, mdContent);
console.log(`Mapa arquitectónico guardado en: ${outPath}`);
