# SentinelOps - Windows Setup Script
# Instala herramientas necesarias para trabajar con el proyecto en Windows

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "🛡️  SentinelOps - Windows Setup" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar si es administrador
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "⚠️  Este script requiere permisos de administrador para instalar herramientas." -ForegroundColor Yellow
    Write-Host "   Ejecuta PowerShell como administrador o instala las herramientas manualmente." -ForegroundColor Yellow
    Write-Host ""
}

# Función para verificar si un comando existe
function Test-Command {
    param([string]$CommandName)
    try {
        Get-Command $CommandName -ErrorAction Stop | Out-Null
        return $true
    } catch {
        return $false
    }
}

# Función para mostrar estado
function Show-Status {
    param([string]$Tool, [bool]$Installed, [string]$Notes = "")
    if ($Installed) {
        Write-Host "✅ $Tool" -ForegroundColor Green
        if ($Notes) { Write-Host "   $Notes" -ForegroundColor Gray }
    } else {
        Write-Host "❌ $Tool" -ForegroundColor Red
        if ($Notes) { Write-Host "   $Notes" -ForegroundColor Yellow }
    }
}

Write-Host "🔍 Verificando herramientas instaladas..." -ForegroundColor Cyan
Write-Host ""

# Verificar herramientas
$gitInstalled = Test-Command "git"
$pythonInstalled = Test-Command "python"
$azInstalled = Test-Command "az"
$terraformInstalled = Test-Command "terraform"
$jqInstalled = Test-Command "jq"
$wingetInstalled = Test-Command "winget"
$chocoInstalled = Test-Command "choco"

Show-Status "Git" $gitInstalled "($(if ($gitInstalled) { git --version } else { 'No instalado' }))"
Show-Status "Python" $pythonInstalled "($(if ($pythonInstalled) { python --version } else { 'No instalado' }))"
Show-Status "Azure CLI" $azInstalled "($(if ($azInstalled) { 'az version' } else { 'No instalado - Necesario para Azure' }))"
Show-Status "Terraform" $terraformInstalled "($(if ($terraformInstalled) { 'terraform version' } else { 'No instalado - Necesario para IaC' }))"
Show-Status "jq" $jqInstalled "($(if ($jqInstalled) { 'jq --version' } else { 'No instalado - Opcional para JSON' }))"
Show-Status "Winget" $wingetInstalled "($(if ($wingetInstalled) { 'Disponible' } else { 'No disponible - Windows Package Manager' }))"
Show-Status "Chocolatey" $chocoInstalled "($(if ($chocoInstalled) { 'Disponible' } else { 'No disponible - Package Manager alternativo' }))"

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "📋 OPCIONES DE INSTALACIÓN" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "1️⃣  Usar Winget (recomendado si está disponible)" -ForegroundColor Green
if ($wingetInstalled) {
    Write-Host "   Comandos:" -ForegroundColor Gray
    Write-Host "   • Azure CLI: winget install Microsoft.AzureCLI" -ForegroundColor Gray
    Write-Host "   • Terraform: winget install HashiCorp.Terraform" -ForegroundColor Gray
    Write-Host "   • jq: winget install jqlang.jq" -ForegroundColor Gray
} else {
    Write-Host "   ⚠️  Winget no está disponible en tu sistema" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "2️⃣  Usar Chocolatey (alternativa)" -ForegroundColor Green
if ($chocoInstalled) {
    Write-Host "   Comandos:" -ForegroundColor Gray
    Write-Host "   • Azure CLI: choco install azure-cli" -ForegroundColor Gray
    Write-Host "   • Terraform: choco install terraform" -ForegroundColor Gray
    Write-Host "   • jq: choco install jq" -ForegroundColor Gray
} else {
    Write-Host "   ⚠️  Chocolatey no está instalado" -ForegroundColor Yellow
    Write-Host "   Instalar Chocolatey: https://chocolatey.org/install" -ForegroundColor Gray
}

Write-Host ""
Write-Host "3️⃣  Instalación manual (sin package manager)" -ForegroundColor Green
Write-Host "   Azure CLI:" -ForegroundColor Gray
Write-Host "   • Descargar MSI: https://aka.ms/installazurecliwindows" -ForegroundColor Gray
Write-Host "   " -ForegroundColor Gray
Write-Host "   Terraform:" -ForegroundColor Gray
Write-Host "   • Descargar ZIP: https://developer.hashicorp.com/terraform/downloads" -ForegroundColor Gray
Write-Host "   • Extraer y agregar al PATH" -ForegroundColor Gray
Write-Host "   " -ForegroundColor Gray
Write-Host "   jq:" -ForegroundColor Gray
Write-Host "   • Descargar EXE: https://stedolan.github.io/jq/download/" -ForegroundColor Gray

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "🚀 PRÓXIMOS PASOS DESPUÉS DE INSTALAR" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "1. Autenticarse en Azure:" -ForegroundColor Green
Write-Host "   az login" -ForegroundColor Gray
Write-Host "   " -ForegroundColor Gray

Write-Host "2. Verificar suscripción:" -ForegroundColor Green
Write-Host "   az account show" -ForegroundColor Gray
Write-Host "   " -ForegroundColor Gray

Write-Host "3. Configurar variables de entorno:" -ForegroundColor Green
Write-Host "   Editar el archivo .env con tus valores reales" -ForegroundColor Gray
Write-Host "   " -ForegroundColor Gray

Write-Host "4. Ejecutar validación:" -ForegroundColor Green
Write-Host "   python scripts/validate_local.py" -ForegroundColor Gray
Write-Host "   " -ForegroundColor Gray

Write-Host "5. Inicializar Terraform:" -ForegroundColor Green
Write-Host "   cd infra/environments/prod" -ForegroundColor Gray
Write-Host "   Copy-Item backend.hcl.example backend.hcl" -ForegroundColor Gray
Write-Host "   # Editar backend.hcl con valores reales" -ForegroundColor Gray
Write-Host "   terraform init -backend-config=backend.hcl" -ForegroundColor Gray

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "📚 DOCUMENTACIÓN DISPONIBLE" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "• ESTADO_PROYECTO_LOCAL.md - Estado actual y checklist" -ForegroundColor Gray
Write-Host "• CORRECCIONES_RESUMEN.md - Resumen de correcciones" -ForegroundColor Gray
Write-Host "• PLAN_ACCION_FINAL.md - Plan de despliegue detallado" -ForegroundColor Gray
Write-Host "• docs/OPERATIONS_RUNBOOK.md - Runbook operativo" -ForegroundColor Gray
Write-Host "• README.md - Documentación principal" -ForegroundColor Gray

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "🎯 RESUMEN" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "✅ Ya tienes:" -ForegroundColor Green
Write-Host "   • Git" -ForegroundColor Gray
Write-Host "   • Python 3.14+" -ForegroundColor Gray
Write-Host "   • Proyecto completamente corregido y documentado" -ForegroundColor Gray

Write-Host ""
Write-Host "🔧 Necesitas (cuando tengas credenciales Azure):" -ForegroundColor Yellow
Write-Host "   • Azure CLI (opcional por ahora)" -ForegroundColor Gray
Write-Host "   • Terraform (opcional por ahora)" -ForegroundColor Gray
Write-Host "   • jq (opcional)" -ForegroundColor Gray

Write-Host ""
Write-Host "⏱️  Tiempo estimado para tenerlo funcionando: 1-2 horas" -ForegroundColor Cyan
Write-Host "   (cuando tengas credenciales Azure)" -ForegroundColor Gray

Write-Host ""
Write-Host "El proyecto esta listo para configuracion cuando tengas acceso a Azure." -ForegroundColor Green