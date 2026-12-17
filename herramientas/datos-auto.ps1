# Datos automaticos del dia, sacados de APIs publicas y gratuitas (sin Claude y sin claves):
#   - Tiempo en Montijo (Badajoz): Open-Meteo (actual, maxima/minima, cielo, lluvia, viento, por horas).
#   - Mercados: cierres diarios de los ultimos ~3 meses (Yahoo Finance, cotizacion diferida), con la
#     fecha de la sesion en la zona horaria de su bolsa y el cambio EUR/USD de cada dia.
# Deja un JSON junto al del dia (AAAA-MM-DD.auto.json) que generar-periodico.ps1 incrusta en la pagina.
#
# Edicion publica (GitHub Actions):
#   pwsh ./herramientas/datos-auto.ps1 -Salida publico/datos/2026-12-18.auto.json
# Edicion privada (tu PC; -Cartera anade los tickers de tus posiciones, solo en local):
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\herramientas\datos-auto.ps1 -Salida briefings\datos\2026-12-18.auto.json -Cartera cartera.json
#
# Nunca falla por un dato suelto: si una API no responde, ese bloque se queda vacio y se avisa.
param(
  [Parameter(Mandatory = $true)][string]$Salida,
  [string]$Cartera = "",
  [string]$Lugar = "Montijo (Badajoz)",
  [double]$Lat = 38.908,
  [double]$Lon = -6.617
)

$ErrorActionPreference = "Stop"
$inv = [Globalization.CultureInfo]::InvariantCulture
$cabeceras = @{ "User-Agent" = "Mozilla/5.0 (asistente-matutino)" }

# Lista publica de mercados (datos generales, nada personal). Cambiala aqui si quieres otros.
#   tipo: indice (puntos) | accion | materia | divisa
$Lista = @(
  @{ id = "^IBEX";    nombre = "IBEX 35";     tipo = "indice";  mercado = "BME Madrid" },
  @{ id = "^GSPC";    nombre = "S&P 500";     tipo = "indice";  mercado = "EE. UU." },
  @{ id = "^NDX";     nombre = "Nasdaq 100";  tipo = "indice";  mercado = "Nasdaq (EE. UU.)" },
  @{ id = "NVDA";     nombre = "NVIDIA";      tipo = "accion";  mercado = "Nasdaq (EE. UU.)" },
  @{ id = "AAPL";     nombre = "Apple";       tipo = "accion";  mercado = "Nasdaq (EE. UU.)" },
  @{ id = "MSFT";     nombre = "Microsoft";   tipo = "accion";  mercado = "Nasdaq (EE. UU.)" },
  @{ id = "AMZN";     nombre = "Amazon";      tipo = "accion";  mercado = "Nasdaq (EE. UU.)" },
  @{ id = "GOOGL";    nombre = "Alphabet";    tipo = "accion";  mercado = "Nasdaq (EE. UU.)" },
  @{ id = "META";     nombre = "Meta";        tipo = "accion";  mercado = "Nasdaq (EE. UU.)" },
  @{ id = "TSLA";     nombre = "Tesla";       tipo = "accion";  mercado = "Nasdaq (EE. UU.)" },
  @{ id = "GC=F";     nombre = "Oro (onza)";  tipo = "materia"; mercado = "COMEX (EE. UU.)" },
  @{ id = "EURUSD=X"; nombre = "EUR/USD";     tipo = "divisa";  mercado = "Divisas" }
)

function Get-Json([string]$url) {
  for ($i = 1; $i -le 3; $i++) {
    try { return Invoke-RestMethod $url -Headers $cabeceras -TimeoutSec 25 }
    catch { if ($i -eq 3) { throw }; Start-Sleep -Seconds (2 * $i) }
  }
}
function Get-Redondeo([object]$n, [int]$dec = 2) { if ($null -eq $n) { return $null }; return [math]::Round([double]$n, $dec) }
function Get-Ahora { return (Get-Date).ToString("yyyy-MM-ddTHH:mm", $inv) }
# pwsh 7 (Linux, GitHub Actions) convierte los textos con fecha del JSON en DateTime: se vuelven a ISO
function Get-Iso([object]$v) { if ($v -is [datetime]) { return $v.ToString("yyyy-MM-ddTHH:mm", $inv) }; return [string]$v }
# En GitHub Actions los avisos salen como anotaciones visibles en la ejecucion
function Write-Aviso([string]$t) { if ($env:GITHUB_ACTIONS) { Write-Host "::warning title=datos-auto::$t" } else { Write-Warning $t } }

$avisos = New-Object System.Collections.ArrayList

# ---------------- 1) Tiempo (Open-Meteo) ----------------
$tiempo = $null
try {
  $url = "https://api.open-meteo.com/v1/forecast?latitude=$($Lat.ToString($inv))&longitude=$($Lon.ToString($inv))" +
    "&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m,wind_gusts_10m,wind_direction_10m,precipitation" +
    "&hourly=temperature_2m,weather_code,precipitation_probability,wind_speed_10m" +
    "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,precipitation_sum,wind_speed_10m_max,wind_gusts_10m_max,wind_direction_10m_dominant,uv_index_max,sunrise,sunset" +
    "&timezone=Europe%2FMadrid&forecast_days=3&wind_speed_unit=kmh"
  $o = Get-Json $url
  $c = $o.current
  $dias = @()
  for ($i = 0; $i -lt $o.daily.time.Count; $i++) {
    $dias += [ordered]@{
      fecha = (Get-Iso $o.daily.time[$i]).Substring(0, 10); codigo = $o.daily.weather_code[$i]
      max = Get-Redondeo $o.daily.temperature_2m_max[$i] 1; min = Get-Redondeo $o.daily.temperature_2m_min[$i] 1
      lluvia_prob = $o.daily.precipitation_probability_max[$i]; lluvia_mm = Get-Redondeo $o.daily.precipitation_sum[$i] 1
      viento_max = Get-Redondeo $o.daily.wind_speed_10m_max[$i] 0; rachas_max = Get-Redondeo $o.daily.wind_gusts_10m_max[$i] 0
      dir = $o.daily.wind_direction_10m_dominant[$i]; uv = Get-Redondeo $o.daily.uv_index_max[$i] 1
      amanece = (Get-Iso $o.daily.sunrise[$i]).Substring(11, 5); anochece = (Get-Iso $o.daily.sunset[$i]).Substring(11, 5)
    }
  }
  # Proximas 24 horas desde la hora actual
  $horaActual = (Get-Iso $c.time).Substring(0, 13)
  $desde = 0
  for ($i = 0; $i -lt $o.hourly.time.Count; $i++) { if ((Get-Iso $o.hourly.time[$i]).Substring(0, 13) -ge $horaActual) { $desde = $i; break } }
  $horas = @()
  for ($i = $desde; $i -lt [math]::Min($desde + 24, $o.hourly.time.Count); $i++) {
    $horas += [ordered]@{ h = Get-Iso $o.hourly.time[$i]; temp = Get-Redondeo $o.hourly.temperature_2m[$i] 1; codigo = $o.hourly.weather_code[$i]
      lluvia_prob = $o.hourly.precipitation_probability[$i]; viento = Get-Redondeo $o.hourly.wind_speed_10m[$i] 0 }
  }
  $tiempo = [ordered]@{
    lugar = $Lugar; lat = $Lat; lon = $Lon; fuente = "Open-Meteo"; generado = Get-Ahora
    actual = [ordered]@{ hora = Get-Iso $c.time; temp = Get-Redondeo $c.temperature_2m 1; sensacion = Get-Redondeo $c.apparent_temperature 1
      humedad = $c.relative_humidity_2m; codigo = $c.weather_code; viento = Get-Redondeo $c.wind_speed_10m 0; rachas = Get-Redondeo $c.wind_gusts_10m 0
      dir = $c.wind_direction_10m; precip = Get-Redondeo $c.precipitation 1 }
    dias = $dias; horas = $horas
  }
  Write-Host "Tiempo: OK ($Lugar, $($c.temperature_2m) grados ahora)."
} catch {
  [void]$avisos.Add("Tiempo: la API no ha respondido")
  Write-Aviso "Tiempo: no se ha podido descargar ($($_.Exception.Message))."
}

# ---------------- 2) Mercados (cierres diarios) ----------------
$activos = $Lista | ForEach-Object { $_.Clone() }
if ($Cartera -and (Test-Path $Cartera)) {
  # Solo en local: anade los tickers de cartera.json que coticen y no esten ya en la lista
  $carteraJson = [IO.File]::ReadAllText((Resolve-Path $Cartera), [Text.Encoding]::UTF8) | ConvertFrom-Json
  foreach ($p in @($carteraJson.posiciones)) {
    $t = [string]$p.ticker
    if (-not $t) { continue }
    if ($t -eq "XAU" -or [string]$p.tipo -notin @("accion", "etf")) { continue }   # el oro ya va como GC=F; lo que no cotiza, fuera
    if (@($activos | Where-Object { $_.id -eq $t }).Count) { continue }
    $activos += @{ id = $t; nombre = [string]$p.nombre; tipo = "accion"; mercado = ""; opcional = $true }
  }
}

function Get-Serie([hashtable]$a) {
  $sym = [uri]::EscapeDataString($a.id)
  $r = (Get-Json "https://query1.finance.yahoo.com/v8/finance/chart/${sym}?range=3mo&interval=1d").chart.result[0]
  $m = $r.meta
  $off = [int]$m.gmtoffset
  $cierres = $r.indicators.quote[0].close
  $serie = New-Object System.Collections.ArrayList
  for ($i = 0; $i -lt $r.timestamp.Count; $i++) {
    if ($null -eq $cierres[$i]) { continue }
    # Fecha de la sesion en la hora de SU bolsa (no la de Espana)
    $f = [DateTimeOffset]::FromUnixTimeSeconds([long]$r.timestamp[$i] + $off).UtcDateTime.ToString("yyyy-MM-dd", $inv)
    if ($serie.Count -and $serie[$serie.Count - 1].f -eq $f) { $serie[$serie.Count - 1].c = Get-Redondeo $cierres[$i] 4; continue }
    [void]$serie.Add([ordered]@{ f = $f; c = Get-Redondeo $cierres[$i] 4 })
  }
  $ahora = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
  $reg = $m.currentTradingPeriod.regular
  $abierto = ($reg -and $ahora -ge [long]$reg.start -and $ahora -lt [long]$reg.end)
  return [ordered]@{
    id = $a.id; nombre = $a.nombre; tipo = $a.tipo
    mercado = $(if ($a.mercado) { $a.mercado } else { [string]$m.fullExchangeName })
    bolsa = [string]$m.exchangeName; zona = [string]$m.exchangeTimezoneName; moneda = [string]$m.currency
    abierto = [bool]$abierto
    hora_precio = [DateTimeOffset]::FromUnixTimeSeconds([long]$m.regularMarketTime + $off).UtcDateTime.ToString("yyyy-MM-ddTHH:mm", $inv)
    serie = $serie
  }
}

$mercados = $null
$lista = New-Object System.Collections.ArrayList
foreach ($a in $activos) {
  try { [void]$lista.Add((Get-Serie $a)) }
  catch { if (-not $a.opcional) { [void]$avisos.Add("Sin datos de $($a.nombre)") }; Write-Aviso "Mercados: sin datos de $($a.id) ($($_.Exception.Message))." }
  Start-Sleep -Milliseconds 300
}
if ($lista.Count) {
  # Cambio EUR/USD de cada dia (para pasar a euros lo que cotiza en dolares)
  $fx = @($lista | Where-Object { $_.id -eq "EURUSD=X" })[0]
  $tipos = @{}
  if ($fx) { foreach ($p in $fx.serie) { $tipos[$p.f] = $p.c } }
  $fechasFx = @($tipos.Keys | Sort-Object)
  foreach ($a in $lista) {
    if ($a.moneda -ne "USD" -or $a.tipo -in @("indice", "divisa") -or -not $fechasFx.Count) { continue }
    foreach ($p in $a.serie) {
      # tipo del mismo dia o, si ese dia no hubo, el ultimo anterior
      $k = $null; foreach ($f in $fechasFx) { if ($f -le $p.f) { $k = $f } else { break } }
      if (-not $k) { $k = $fechasFx[0] }
      $p.eur = Get-Redondeo ($p.c / $tipos[$k]) 4
    }
  }
  $mercados = [ordered]@{
    fuente = "Yahoo Finance (cotizacion diferida)"; generado = Get-Ahora
    eurusd = $(if ($fx -and $fx.serie.Count) { [ordered]@{ valor = $fx.serie[-1].c; fecha = $fx.serie[-1].f } } else { $null })
    activos = $lista
  }
  Write-Host "Mercados: OK ($($lista.Count) activos)."
}

# ---------------- 3) Guardar ----------------
$salidaAbs = if ([IO.Path]::IsPathRooted($Salida)) { $Salida } else { Join-Path (Get-Location) $Salida }
New-Item -ItemType Directory -Force (Split-Path $salidaAbs -Parent) | Out-Null
$todo = [ordered]@{ generado = Get-Ahora; tiempo = $tiempo; mercados = $mercados; avisos = @($avisos) }
$json = $todo | ConvertTo-Json -Depth 12 -Compress
[IO.File]::WriteAllText($salidaAbs, $json, (New-Object System.Text.UTF8Encoding $false))
Write-Host "OK: $Salida guardado."
