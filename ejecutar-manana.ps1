# Ejecuta el parte diario (/manana) sin intervencion y abre el periodico al terminar.
# Plan B: solo hace falta si usas el Programador de tareas de Windows con el CLI de Claude Code.
# (El plan A es la tarea programada de la app de escritorio de Claude.)

$ErrorActionPreference = "Continue"
$proyecto = $PSScriptRoot
Set-Location $proyecto

$hoy  = Get-Date -Format "yyyy-MM-dd"
$logs = Join-Path $proyecto "briefings\logs"
New-Item -ItemType Directory -Force $logs | Out-Null
$log  = Join-Path $logs "$hoy.log"

function Write-Log($texto) { $texto | Out-File $log -Append -Encoding utf8 }

# Busca el ejecutable de claude (PATH o ruta del instalador oficial)
$claude = (Get-Command claude -ErrorAction SilentlyContinue).Source
if (-not $claude) {
  $alt = Join-Path $env:USERPROFILE ".local\bin\claude.exe"
  if (Test-Path $alt) { $claude = $alt }
}
if (-not $claude) { Write-Log "ERROR: no encuentro 'claude'. Instala Claude Code para la terminal."; exit 1 }

Write-Log "[$(Get-Date -Format 'HH:mm:ss')] Iniciando /manana"
$salida = & $claude -p "/manana" --output-format text 2>&1 | Out-String
Write-Log $salida
Write-Log "[$(Get-Date -Format 'HH:mm:ss')] Terminado (codigo $LASTEXITCODE)"

# Regenera periodico.html autocontenido (por si /manana no lo hizo) y lo abre
$gen = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $proyecto "generar-periodico.ps1") 2>&1 | Out-String
Write-Log $gen
$periodico = Join-Path $proyecto "periodico.html"
if (Test-Path (Join-Path $proyecto "briefings\datos\$hoy.json")) { Start-Process $periodico } else { Start-Process $log }
