# Datos automaticos del dia, sacados de APIs publicas y gratuitas (sin Claude y sin claves):
#   - Tiempo en Montijo (Badajoz): Open-Meteo (actual, maxima/minima, cielo, lluvia, viento, por horas).
#   - Mercado general: cierres diarios de los ultimos ~3 meses (Yahoo Finance, cotizacion diferida), con la
#     fecha de la sesion en la zona horaria de su bolsa y el cambio EUR/USD de cada dia.
#   - LaLiga: clasificacion completa y ultimo/proximo partido del Real Madrid y el Barca (ESPN, sin clave).
#   - Con -Activos (web publica, en la nube): el importe diario en EUR de los activos de
#     herramientas/activos-publicos.json (solo nombre, importe, fecha y variacion; nunca cantidades),
#     y solo si ese archivo tiene "autorizado": true (lo decide Alex).
#   - Solo con -Cartera (en tu PC): tus posiciones con su serie de precios en EUR, para "Mi espacio".
# Deja un JSON junto al del dia (AAAA-MM-DD.auto.json) que generar-periodico.ps1 incrusta en la pagina.
#
# Edicion publica (GitHub Actions):
#   pwsh ./herramientas/datos-auto.ps1 -Salida publico/datos/2026-12-18.auto.json -Activos herramientas/activos-publicos.json
# Edicion privada (tu PC; -Cartera anade los tickers de tus posiciones, solo en local):
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\herramientas\datos-auto.ps1 -Salida briefings\datos\2026-12-18.auto.json -Cartera cartera.json
#
# Nunca falla por un dato suelto: si una API no responde, ese bloque se queda vacio y se avisa.
param(
  [Parameter(Mandatory = $true)][string]$Salida,
  [string]$Cartera = "",
  [string]$Activos = "",
  [string]$Lugar = "Montijo (Badajoz)",
  [double]$Lat = 38.908,
  [double]$Lon = -6.617
)

$ErrorActionPreference = "Stop"
$inv = [Globalization.CultureInfo]::InvariantCulture
$cabeceras = @{ "User-Agent" = "Mozilla/5.0 (asistente-matutino)" }

# Lista publica del MERCADO GENERAL (indices, divisas, materias primas y cripto; nada personal).
# Tus posiciones van aparte, en el bloque "cartera" (solo en local, con -Cartera).
#   tipo: indice (puntos) | materia | divisa | cripto
$Lista = @(
  @{ id = "^IBEX";     nombre = "IBEX 35";        tipo = "indice";  mercado = "BME Madrid" },
  @{ id = "^STOXX50E"; nombre = "Euro Stoxx 50";  tipo = "indice";  mercado = "Eurozona" },
  @{ id = "^GSPC";     nombre = "S&P 500";        tipo = "indice";  mercado = "EE. UU." },
  @{ id = "^NDX";      nombre = "Nasdaq 100";     tipo = "indice";  mercado = "Nasdaq (EE. UU.)" },
  @{ id = "EURUSD=X";  nombre = "EUR/USD";        tipo = "divisa";  mercado = "Divisas" },
  @{ id = "GC=F";      nombre = "Oro (onza)";     tipo = "materia"; mercado = "COMEX (EE. UU.)" },
  @{ id = "BZ=F";      nombre = "Brent";          tipo = "materia"; mercado = "ICE (Londres)" },
  @{ id = "BTC-EUR";   nombre = "Bitcoin";        tipo = "cripto";  mercado = "Cripto (24 h)" }
)
# Simbolo de Yahoo para lo que en tu cartera se llama distinto
$Yahoo = @{ "XAU" = "GC=F" }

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
$defsMercado = $Lista | ForEach-Object { $_.Clone() }
# Solo en local (-Cartera): tus posiciones, con su serie de precios, para "Mi espacio".
# En GitHub Actions no se pasa -Cartera y cartera.json no existe: este bloque no sale nunca en la web publica.
$carteraJson = $null
$carteraActivos = @()
if ($Cartera -and (Test-Path $Cartera)) {
  $carteraJson = [IO.File]::ReadAllText((Resolve-Path $Cartera), [Text.Encoding]::UTF8).TrimStart([char]0xFEFF) | ConvertFrom-Json
  foreach ($p in @($carteraJson.posiciones)) {
    $t = [string]$p.ticker
    if (-not $t) { continue }
    $y = $(if ($p.yahoo) { [string]$p.yahoo } elseif ($Yahoo.ContainsKey($t)) { $Yahoo[$t] } else { $t })
    if ([string]$p.tipo -notin @("accion", "etf", "materia_prima")) { continue }   # lo que no cotiza (p. ej. privada) va con su valor manual
    if (@($carteraActivos | Where-Object { $_.id -eq $y }).Count) { continue }
    $carteraActivos += @{ id = $y; nombre = [string]$p.nombre; tipo = $(if ($p.tipo -eq "materia_prima") { "materia" } else { "accion" }); mercado = ""; opcional = $true }
  }
}

# Con -Activos: activos publicos autorizados por Alex (web publica). Sin "autorizado": true no sale nada.
$pubJson = $null
$pubActivos = @()
if ($Activos -and (Test-Path $Activos)) {
  $pj = [IO.File]::ReadAllText((Resolve-Path $Activos), [Text.Encoding]::UTF8).TrimStart([char]0xFEFF) | ConvertFrom-Json
  if ($pj.autorizado -eq $true) {
    $pubJson = $pj
    foreach ($p in @($pj.activos)) {
      if (-not $p.simbolo -or $null -eq $p.cantidad) { continue }
      $pubActivos += @{ id = [string]$p.simbolo; nombre = [string]$p.nombre; tipo = "accion"; mercado = ""; opcional = $true }
    }
  } else {
    Write-Host "Activos: el archivo no tiene autorizacion de Alex ('autorizado': true); no se publican."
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

function Get-Lista([array]$defs) {
  $l = New-Object System.Collections.ArrayList
  foreach ($a in $defs) {
    # el mismo simbolo no se descarga dos veces (p. ej. el oro en el mercado general y en tu cartera)
    $ya = @($script:descargados | Where-Object { $_.id -eq $a.id })[0]
    if ($ya) { $c = [ordered]@{}; foreach ($k in $ya.Keys) { $c[$k] = $ya[$k] }; $c.nombre = $a.nombre; [void]$l.Add($c); continue }
    try { $s = Get-Serie $a; [void]$l.Add($s); [void]$script:descargados.Add($s) }
    catch { if (-not $a.opcional) { [void]$avisos.Add("Sin datos de $($a.nombre)") }; Write-Aviso "Mercados: sin datos de $($a.id) ($($_.Exception.Message))." }
    Start-Sleep -Milliseconds 300
  }
  return ,$l
}
$script:descargados = New-Object System.Collections.ArrayList
$mercados = $null
$lista = Get-Lista $defsMercado
$listaCartera = Get-Lista $carteraActivos
$listaPub = Get-Lista $pubActivos

# Cambio EUR/USD de cada dia (para pasar a euros lo que cotiza en dolares)
$fx = @($lista | Where-Object { $_.id -eq "EURUSD=X" })[0]
$tipos = @{}
if ($fx) { foreach ($p in $fx.serie) { $tipos[$p.f] = $p.c } }
$fechasFx = @($tipos.Keys | Sort-Object)
foreach ($a in @($script:descargados)) {
  if ($a.moneda -ne "USD" -or $a.tipo -in @("indice", "divisa") -or -not $fechasFx.Count) { continue }
  foreach ($p in $a.serie) {
    # tipo del mismo dia o, si ese dia no hubo, el ultimo anterior
    $k = $null; foreach ($f in $fechasFx) { if ($f -le $p.f) { $k = $f } else { break } }
    if (-not $k) { $k = $fechasFx[0] }
    $p.eur = Get-Redondeo ($p.c / $tipos[$k]) 4
  }
}
if ($lista.Count) {
  $mercados = [ordered]@{
    fuente = "Yahoo Finance (cotizacion diferida)"; generado = Get-Ahora
    eurusd = $(if ($fx -and $fx.serie.Count) { [ordered]@{ valor = $fx.serie[-1].c; fecha = $fx.serie[-1].f } } else { $null })
    activos = $lista
  }
  Write-Host "Mercados: OK ($($lista.Count) activos)."
}

# ---------------- 3) Tu cartera (solo en local) ----------------
$miCartera = $null
if ($carteraJson) {
  $pos = @()
  foreach ($p in @($carteraJson.posiciones)) {
    $t = [string]$p.ticker
    $y = $(if ($p.yahoo) { [string]$p.yahoo } elseif ($Yahoo.ContainsKey($t)) { $Yahoo[$t] } else { $t })
    $cotiza = @($listaCartera | Where-Object { $_.id -eq $y }).Count -gt 0
    $pos += [ordered]@{
      nombre = [string]$p.nombre; ticker = $t; tipo = [string]$p.tipo; cantidad = $p.cantidad; unidad = $p.unidad
      serie = $(if ($cotiza) { $y } else { $null })
      invertido_eur = $p.invertido_eur
      valor_manual_eur = $(if (-not $cotiza) { $(if ($null -ne $p.valor_manual_eur) { $p.valor_manual_eur } else { $p.valor_captura_eur }) } else { $null })
      fecha_valor_manual = $(if (-not $cotiza) { $(if ($p.fecha_valor_manual) { [string]$p.fecha_valor_manual } else { [string]$carteraJson.ultima_actualizacion }) } else { $null })
    }
  }
  $otros = $null
  if ($carteraJson.totales_captura -and $null -ne $carteraJson.totales_captura.otros_sin_desglosar_eur) { $otros = $carteraJson.totales_captura.otros_sin_desglosar_eur }
  $miCartera = [ordered]@{
    plataforma = [string]$carteraJson.plataforma; actualizado = [string]$carteraJson.ultima_actualizacion
    efectivo_eur = $carteraJson.efectivo_eur; otros_sin_desglosar_eur = $otros
    posiciones = $pos; activos = $listaCartera
  }
  Write-Host "Cartera: OK ($($pos.Count) posiciones, $($listaCartera.Count) con serie de precios)."
}

# ---------------- 3b) Activos publicos (solo importes; sin cantidades) ----------------
$seguimiento = $null
if ($pubJson) {
  $pos = @()
  foreach ($p in @($pubJson.activos)) {
    $s = @($listaPub | Where-Object { $_.id -eq [string]$p.simbolo })[0]
    if (-not $s) { continue }
    $imp = New-Object System.Collections.ArrayList
    $ref = $null
    foreach ($x in $s.serie) {
      $pe = $(if ($null -ne $x.eur) { $x.eur } elseif ($s.moneda -eq "EUR") { $x.c } else { $null })
      if ($null -eq $pe) { continue }
      [void]$imp.Add([ordered]@{ f = $x.f; eur = Get-Redondeo ([double]$p.cantidad * [double]$pe) 2 })
      $ref = [ordered]@{ f = $x.f; precio_eur = $pe }
    }
    # Solo nombre, simbolo, fechas y numeros. "ref" (ultimo cierre en EUR) permite a la pagina
    # mover el importe en directo con la cotizacion del momento mientras la bolsa esta abierta.
    if ($imp.Count) { $pos += [ordered]@{ nombre = [string]$p.nombre; simbolo = [string]$p.simbolo; serie = $imp; ref = $ref } }
  }
  if ($pos.Count) {
    $seguimiento = [ordered]@{ generado = Get-Ahora; posiciones = $pos }
    Write-Host "Activos publicos: OK ($($pos.Count) activos, solo importes)."
  }
}

# ---------------- 4) LaLiga (ESPN, publico y gratuito) ----------------
$futbol = $null
try {
  $base = "https://site.api.espn.com/apis"
  $o = Get-Json "$base/v2/sports/soccer/esp.1/standings"
  $grupo = @($o.children)[0]
  $tabla = @()
  foreach ($e in @($grupo.standings.entries)) {
    $s = @{}; foreach ($st in @($e.stats)) { $s[[string]$st.name] = $st.value }
    $tabla += [ordered]@{
      pos = [int]$s["rank"]; equipo = [string]$e.team.displayName; id = [string]$e.team.id
      pj = [int]$s["gamesPlayed"]; g = [int]$s["wins"]; e = [int]$s["ties"]; p = [int]$s["losses"]
      gf = [int]$s["pointsFor"]; gc = [int]$s["pointsAgainst"]; dg = [int]$s["pointDifferential"]; pts = [int]$s["points"]
      zona = $(if ($e.note) { [string]$e.note.description } else { $null })
    }
  }
  $tabla = @($tabla | Sort-Object { $_.pos })
  # Real Madrid (86) y FC Barcelona (83): ultimo resultado, proximo partido y racha en LaLiga
  $equipos = @()
  foreach ($eq in @(@{ id = "86"; nombre = "Real Madrid" }, @{ id = "83"; nombre = "FC Barcelona" })) {
    $jugados = @(); $pendientes = @()
    foreach ($q in @("", "?fixture=true")) {
      try {
        $sc = Get-Json "$base/site/v2/sports/soccer/esp.1/teams/$($eq.id)/schedule$q"
        foreach ($ev in @($sc.events)) {
          $c = @($ev.competitions)[0]
          $loc = @($c.competitors | Where-Object { $_.homeAway -eq "home" })[0]
          $vis = @($c.competitors | Where-Object { $_.homeAway -eq "away" })[0]
          $p = [ordered]@{ fecha = Get-Iso $ev.date; local = [string]$loc.team.displayName; visitante = [string]$vis.team.displayName
            local_id = [string]$loc.team.id; visitante_id = [string]$vis.team.id }
          if ([string]$c.status.type.completed -eq "True") {
            $p.gl = [int]$loc.score.value; $p.gv = [int]$vis.score.value; $jugados += $p
          } elseif ([string]$c.status.type.state -eq "pre") { $pendientes += $p }
        }
      } catch { Write-Aviso "LaLiga: sin calendario de $($eq.nombre) ($($_.Exception.Message))." }
    }
    $jugados = @($jugados | Sort-Object { $_.fecha } -Unique)
    $pendientes = @($pendientes | Sort-Object { $_.fecha })
    $racha = ""
    foreach ($m in @($jugados | Select-Object -Last 5)) {
      $mio = $(if ($m.local_id -eq $eq.id) { $m.gl } else { $m.gv }); $suyo = $(if ($m.local_id -eq $eq.id) { $m.gv } else { $m.gl })
      $racha += $(if ($mio -gt $suyo) { "V" } elseif ($mio -eq $suyo) { "E" } else { "D" })
    }
    $equipos += [ordered]@{ id = $eq.id; nombre = $eq.nombre
      ultimo = $(if ($jugados.Count) { $jugados[-1] } else { $null })
      proximo = $(if ($pendientes.Count) { $pendientes[0] } else { $null })
      racha = $racha }
  }
  $futbol = [ordered]@{ fuente = "ESPN"; generado = Get-Ahora; temporada = [string]$grupo.name; tabla = $tabla; equipos = $equipos }
  Write-Host "LaLiga: OK ($($tabla.Count) equipos)."
} catch {
  [void]$avisos.Add("LaLiga: la clasificacion automatica no ha respondido")
  Write-Aviso "LaLiga: no se ha podido descargar ($($_.Exception.Message))."
}

# ---------------- 5) Guardar ----------------
$salidaAbs = if ([IO.Path]::IsPathRooted($Salida)) { $Salida } else { Join-Path (Get-Location) $Salida }
New-Item -ItemType Directory -Force (Split-Path $salidaAbs -Parent) | Out-Null
$todo = [ordered]@{ generado = Get-Ahora; tiempo = $tiempo; mercados = $mercados; futbol = $futbol; avisos = @($avisos) }
if ($seguimiento) { $todo.seguimiento = $seguimiento }
if ($miCartera) { $todo.cartera = $miCartera }
$json = $todo | ConvertTo-Json -Depth 12 -Compress
[IO.File]::WriteAllText($salidaAbs, $json, (New-Object System.Text.UTF8Encoding $false))
Write-Host "OK: $Salida guardado."
