# Genera el asistente como archivos HTML UNICOS y AUTOCONTENIDOS (sin .js externos).
# Lee los datos de <Datos>/AAAA-MM-DD.json (+ AAAA-MM-DD.auto.json si existe: tiempo y mercados)
# y los incrusta en plantilla/periodico.plantilla.html.
# Si un JSON no es valido, se salta y no toca lo que ya habia.
#
# Edicion PRIVADA (tu PC, con inversiones) - valores por defecto:
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\generar-periodico.ps1
#   -> periodico.html + briefings/archivo/AAAA-MM-DD.html
#
# Edicion PUBLICA (GitHub Pages, sin inversiones) - la usa .github/workflows/manana.yml:
#   pwsh ./generar-periodico.ps1 -Datos publico/datos -Archivo publico/archivo -Salida publico/index.html -Base "archivo/"
param(
  [string]$Datos   = "briefings/datos",     # carpeta con los JSON de cada dia
  [string]$Archivo = "briefings/archivo",   # carpeta donde se deja una pagina por dia
  [string]$Salida  = "periodico.html",      # pagina con la edicion mas reciente
  [string]$Base    = "briefings/archivo/",  # ruta desde $Salida hasta $Archivo (para Anterior/Siguiente)
  [string]$RaizDesdeArchivo = "../../",     # ruta desde $Archivo hasta la raiz del proyecto
  [switch]$Publica                          # edicion publica: nunca incrusta el bloque "cartera" (Mi espacio)
)

$ErrorActionPreference = "Stop"
$raiz      = $PSScriptRoot
$plantilla = Join-Path $raiz "plantilla/periodico.plantilla.html"
$dirDatos  = Join-Path $raiz $Datos
$dirArch   = Join-Path $raiz $Archivo
$rutaSal   = Join-Path $raiz $Salida
$utf8      = New-Object System.Text.UTF8Encoding $false

if (-not (Test-Path $plantilla)) { Write-Error "No encuentro la plantilla: $plantilla"; exit 1 }
New-Item -ItemType Directory -Force $dirArch | Out-Null
New-Item -ItemType Directory -Force (Split-Path $rutaSal -Parent) | Out-Null
$html = [IO.File]::ReadAllText($plantilla, [Text.Encoding]::UTF8)
# Fuente de los titulares (Newsreader, licencia OFL) incrustada en base64: la pagina sigue sin cargar nada de fuera
$rutaFuente = Join-Path $raiz "plantilla/fuentes/newsreader-600-latin.woff2"
$fuente = $(if (Test-Path $rutaFuente) { "data:font/woff2;base64," + [Convert]::ToBase64String([IO.File]::ReadAllBytes($rutaFuente)) } else { "" })
$html = $html.Replace("__FUENTE__", $fuente)
if (-not $html.Contains("__PARTE__") -or -not $html.Contains("__CONFIG__") -or -not $html.Contains("__AUTO__")) { Write-Error "La plantilla no tiene los marcadores __PARTE__ / __CONFIG__ / __AUTO__"; exit 1 }

# 1) Leer y validar todos los dias
$dias = @{}
Get-ChildItem $dirDatos -Filter "????-??-??.json" -File -ErrorAction SilentlyContinue | ForEach-Object {
  $fecha = $_.BaseName
  $texto = [IO.File]::ReadAllText($_.FullName, [Text.Encoding]::UTF8).Trim()
  if ($texto.Length -gt 0 -and [int][char]$texto[0] -eq 0xFEFF) { $texto = $texto.Substring(1) }
  try {
    $null = $texto | ConvertFrom-Json
    # Se comprueba sobre el texto (pwsh 7 convierte fechas en DateTime al leer JSON)
    if ($texto -notmatch ('"fecha"\s*:\s*"' + [regex]::Escape($fecha) + '"')) { throw "el campo 'fecha' no coincide con el nombre del archivo ($fecha)" }
    $dias[$fecha] = $texto
  } catch {
    Write-Warning "JSON NO VALIDO en $fecha.json -> se salta. Detalle: $($_.Exception.Message)"
  }
}
if ($dias.Count -eq 0) { Write-Error "No hay ningun JSON valido en $dirDatos"; exit 1 }

$indice = @($dias.Keys | Sort-Object)
$indiceJson = '[' + (($indice | ForEach-Object { '"' + $_ + '"' }) -join ',') + ']'

# Incrusta JSON dentro de <script type="application/json"> de forma segura: cada '<' pasa a
# la secuencia JSON barra-u-003c, asi un texto como </script> no puede romper la pagina.
$escapeMenor = [string][char]92 + 'u003c'
function Get-JsonSeguro([string]$json) { return $json.Replace('<', $escapeMenor) }

# Datos automaticos del dia (tiempo y mercados), si existen: <Datos>/AAAA-MM-DD.auto.json (herramientas/datos-auto.ps1)
function Get-Auto([string]$fecha) {
  $ruta = Join-Path $dirDatos "$fecha.auto.json"
  if (-not (Test-Path $ruta)) { return "null" }
  $texto = [IO.File]::ReadAllText($ruta, [Text.Encoding]::UTF8).Trim()
  if ($texto.Length -gt 0 -and [int][char]$texto[0] -eq 0xFEFF) { $texto = $texto.Substring(1) }
  if ($Publica -and $texto -match '"cartera"\s*:\s*\{') {
    # Red de seguridad: si por error llega tu cartera a la edicion publica, se sale sin datos automaticos
    Write-Warning "$fecha.auto.json trae el bloque 'cartera' y esta es la edicion publica: no se incrusta."
    return "null"
  }
  try { $null = $texto | ConvertFrom-Json; return $texto }
  catch { Write-Warning "JSON NO VALIDO en $fecha.auto.json -> la pagina sale sin datos automaticos."; return "null" }
}

# Medios de referencia para la regla de consenso (herramientas/fuentes-referencia.json)
$refJson = "null"
$rutaRef = Join-Path $raiz "herramientas/fuentes-referencia.json"
if (Test-Path $rutaRef) {
  try {
    $r = [IO.File]::ReadAllText($rutaRef, [Text.Encoding]::UTF8).TrimStart([char]0xFEFF) | ConvertFrom-Json
    $refJson = (@{ exactas = @($r.exactas); prefijos = @($r.prefijos) } | ConvertTo-Json -Compress)
  } catch { Write-Warning "fuentes-referencia.json no es valido: la pagina solo exigira 2+ fuentes." }
}

function New-Pagina([string]$fecha, [string]$base, [string]$raizRel) {
  $config = '{"indice":' + $indiceJson + ',"base":"' + $base + '","raiz":"' + $raizRel + '","generado":"' + (Get-Date -Format "yyyy-MM-dd HH:mm") + '","referencia":' + $refJson + '}'
  # Primero CONFIG y AUTO, y PARTE el ultimo, para que el texto del parte nunca se confunda con un marcador
  return $html.Replace("__CONFIG__", (Get-JsonSeguro $config)).Replace("__AUTO__", (Get-JsonSeguro (Get-Auto $fecha))).Replace("__PARTE__", (Get-JsonSeguro $dias[$fecha]))
}

# 2) Una pagina autocontenida por dia
foreach ($f in $indice) {
  [IO.File]::WriteAllText((Join-Path $dirArch "$f.html"), (New-Pagina $f "" $RaizDesdeArchivo), $utf8)
}

# 3) La edicion mas reciente
$ultima = $indice[-1]
[IO.File]::WriteAllText($rutaSal, (New-Pagina $ultima $Base ""), $utf8)

Write-Host "OK: $Salida generado con la edicion $ultima ($($indice.Count) ediciones en $Archivo)."
