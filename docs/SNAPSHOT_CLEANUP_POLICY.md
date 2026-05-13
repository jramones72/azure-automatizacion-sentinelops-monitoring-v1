# Política de limpieza de snapshots (SentinelOps)

Los recursos `azurerm_snapshot` con nombre estable (`snap-vector-os-disk`, `snap-loki-os-disk`) se actualizan en cada `terraform apply` cuando cambia el disco origen. Para **retención diaria** y eliminación automática de snapshots antiguos:

1. **Preferido:** usar **Azure Backup** (módulo `backup`) como fuente de verdad para retención y restauración.
2. **Alternativa:** asignar una **Azure Policy** que elimine snapshots con tags `RetainDays` / antigüedad mayor a N días.
3. **Alternativa:** Logic App o Automation Account que liste snapshots en el RG y borre por antigüedad.

No ejecutar limpieza manual en producción sin ventana de cambio y backup verificado.
