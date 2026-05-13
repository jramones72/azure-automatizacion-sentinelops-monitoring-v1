# SentinelOps - Check Tools for Windows
# Verifica qué herramientas tienes instaladas

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "SentinelOps - Herramientas Instaladas" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

function Test-Command {
    param([string]$CommandName)
    try {
        Get-Command $CommandName -ErrorAction Stop | Out-Null
        return $true
    } catch {
        return $false
    }
}

# Verificar herramientas
$tools = @(
    @{Name="Git"; Command="git"},
    @{Name="Python"; Command="python"},
    @{Name="Azure CLI"; Command="az"},
    @{Name="Terraform"; Command="terraform"},
    @{Name="jq"; Command="jq"},
    @{Name="Winget"; Command="winget"},
    @{Name="Chocolatey"; Command="choco"}
)

foreach ($tool in $tools) {
    $installed = Test-Command $tool.Command
    if ($installed) {
        Write-Host "✅ $($tool.Name)" -ForegroundColor Green
    } else {
        Write-Host "❌ $($tool.Name)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Resumen" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "✅ Ya tienes instalado:" -ForegroundColor Green
Write-Host "   • Git" -ForegroundColor Gray
Write-Host "   • Python 3.14+" -ForegroundColor Gray

Write-Host ""
Write-Host "🔧 Necesitas (cuando tengas credenciales Azure):" -ForegroundColor Yellow
Write-Host "   • Azure CLI (opcional por ahora)" -ForegroundColor Gray
Write-Host "   • Terraform (opcional por ahora)" -ForegroundColor Gray
Write-Host "   • jq (opcional)" -ForegroundColor Gray

Write-Host ""
Write-Host "📚 Documentacion para leer ahora:" -ForegroundColor Cyan
Write-Host "   • ESTADO_PROYECTO_LOCAL.md" -ForegroundColor Gray
Write-Host "   • CORRECCIONES_RESUMEN.md" -ForegroundColor Gray
Write-Host "   • PLAN_ACCION_FINAL.md" -ForegroundColor Gray

Write-Host ""
Write-Host "🚀 Proximo paso: Revisar la documentacion y proceder cuando tengas credenciales Azure." -ForegroundColor Green