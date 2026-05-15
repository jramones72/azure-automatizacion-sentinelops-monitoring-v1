$latest = Get-ChildItem 'inventory/outputs/inventory_*.json' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
Write-Host "Analizando archivo: $($latest.Name)" -ForegroundColor Cyan

$inv = Get-Content $latest.FullName | ConvertFrom-Json
Write-Host "`n=== RESUMEN DE FASE 0 - DISCOVERY ===" -ForegroundColor Yellow
Write-Host "Total recursos escaneados: $($inv.data.Count)" -ForegroundColor White

$vms = $inv.data | Where-Object { $_.type -eq 'microsoft.compute/virtualmachines' }
Write-Host "Total VMs detectadas:      $($vms.Count)" -ForegroundColor Green

$dbs = $inv.data | Where-Object { $_.name -match 'postgresql|mongodb|redis|pg-' }
Write-Host "Servidores de BD:          $($dbs.Count)" -ForegroundColor Magenta

$noTags = $inv.data | Where-Object { $null -eq $_.tags -or $_.tags.PSObject.Properties.Count -eq 0 }
Write-Host "Recursos SIN tags:         $($noTags.Count)" -ForegroundColor Red

Write-Host "`n--- VMs detectadas ---" -ForegroundColor Cyan
$vms | Select-Object name, resourceGroup | Format-Table -AutoSize

Write-Host "`n--- Servidores de Base de Datos ---" -ForegroundColor Cyan
$dbs | Select-Object name, type, resourceGroup | Format-Table -AutoSize
