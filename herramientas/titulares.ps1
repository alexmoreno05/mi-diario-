# Recolecta titulares recientes de muchas fuentes y los agrupa por tema para ver en cuales COINCIDEN
# varias fuentes distintas (regla de consenso del parte). No decide que se publica: deja una lista
# de candidatos que Claude comprueba despues (WebSearch/WebFetch) antes de escribir nada.
#   pwsh ./herramientas/titulares.ps1 -Salida .cache/titulares.json
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\herramientas\titulares.ps1 -Salida .cache\titulares.json
# Fuentes: RSS de medios (con fecha) + Google News (portada y busquedas; cada noticia de Google News
# trae ademas la lista de otros medios que cuentan lo mismo). Redes sociales (X, Instagram, Reddit,
# busqueda de Bluesky) no dejan leer sin cuenta desde un script: no se fuerzan.
param(
  [Parameter(Mandatory = $true)][string]$Salida,
  [int]$Dias = 3,          # noticias, deportes: hasta 3 dias
  [int]$DiasGaming = 14    # videojuegos: hasta 14 dias
)

$ErrorActionPreference = "Stop"
$inv = [Globalization.CultureInfo]::InvariantCulture
$cab = @{ "User-Agent" = "Mozilla/5.0 (asistente-matutino)" }
$gn = "&hl=es&gl=ES&ceid=ES:es"

# seccion: espana | internacional | deportes | gaming | verificacion | general
$Feeds = @(
  @{ n = "Europa Press";     s = "espana";        u = "https://www.europapress.es/rss/rss.aspx" },
  @{ n = "El Pais";          s = "espana";        u = "https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/portada" },
  @{ n = "El Pais";          s = "internacional"; u = "https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/section/internacional/portada" },
  @{ n = "El Mundo";         s = "espana";        u = "https://e00-elmundo.uecdn.es/elmundo/rss/portada.xml" },
  @{ n = "ABC";              s = "espana";        u = "https://www.abc.es/rss/2.0/portada/" },
  @{ n = "La Vanguardia";    s = "espana";        u = "https://www.lavanguardia.com/rss/home.xml" },
  @{ n = "20minutos";        s = "espana";        u = "https://www.20minutos.es/rss/" },
  @{ n = "elDiario.es";      s = "espana";        u = "https://www.eldiario.es/rss/" },
  @{ n = "Euronews";         s = "internacional"; u = "https://es.euronews.com/rss" },
  @{ n = "BBC Mundo";        s = "internacional"; u = "https://feeds.bbci.co.uk/mundo/rss.xml" },
  @{ n = "Maldita";          s = "verificacion";  u = "https://maldita.es/feed/" },
  @{ n = "Newtral";          s = "verificacion";  u = "https://www.newtral.es/feed/" },
  @{ n = "AS";               s = "deportes";      u = "https://as.com/rss/futbol/portada.xml" },
  @{ n = "Mundo Deportivo";  s = "deportes";      u = "https://www.mundodeportivo.com/rss/home.xml" },
  @{ n = "3DJuegos";         s = "gaming";        u = "https://www.3djuegos.com/feedburner.xml" },
  # Google News: la fuente real va en <source> de cada noticia
  @{ n = "";                 s = "general";       u = "https://news.google.com/rss?hl=es&gl=ES&ceid=ES:es" },
  @{ n = "";                 s = "internacional"; u = "https://news.google.com/rss/headlines/section/topic/WORLD?hl=es&gl=ES&ceid=ES:es" },
  @{ n = "";                 s = "deportes";      u = "https://news.google.com/rss/search?q=Real%20Madrid%20when:2d$gn" },
  @{ n = "";                 s = "deportes";      u = "https://news.google.com/rss/search?q=FC%20Barcelona%20when:2d$gn" },
  @{ n = "";                 s = "deportes";      u = "https://news.google.com/rss/search?q=LaLiga%20when:2d$gn" },
  @{ n = "";                 s = "gaming";        u = "https://news.google.com/rss/search?q=%22GTA%206%22%20OR%20Rockstar%20when:14d$gn" },
  @{ n = "";                 s = "gaming";        u = "https://news.google.com/rss/search?q=videojuegos%20lanzamiento%20when:3d$gn" },
  @{ n = "";                 s = "espana";        u = "https://news.google.com/rss/search?q=Badajoz%20OR%20Extremadura%20when:3d$gn" }
)

function ConvertTo-Plano([string]$s) {
  # minusculas y sin tildes, para comparar titulares de medios distintos
  $d = $s.ToLowerInvariant().Normalize([Text.NormalizationForm]::FormD)
  return ([regex]::Replace($d, '\p{Mn}', ''))
}
$vacias = @{}
("de la que el en y a los se del las un por con no una su para es al lo como mas o pero sus le ha me si sin sobre este ya entre cuando todo esta ser son dos tambien fue habia era muy anos hasta desde " +
 "esta estas este estos nos durante uno ni contra ese eso hay donde quien tras ante bajo segun cual cuales tiene tienen hace puede pueden nuevo nueva nuevos nuevas despues antes ahora hoy ayer manana " +
 "the of and to in for on with at by from as is are was were be has have its after over new says said will what how why who video directo ultima hora asi").Split(" ") | ForEach-Object { $vacias[$_] = 1 }
function Get-Claves([string]$t) {
  $set = New-Object 'System.Collections.Generic.HashSet[string]'
  foreach ($w in [regex]::Split((ConvertTo-Plano $t), '[^a-z0-9]+')) { if ($w.Length -ge 4 -and -not $vacias.ContainsKey($w)) { [void]$set.Add($w) } }
  return ,$set
}
function Get-Fecha([string]$s) {
  if (-not $s) { return $null }
  $s = $s.Trim() -replace '\s(GMT|UT|UTC)$', ' +0000'
  $d = [DateTimeOffset]::MinValue
  if ([DateTimeOffset]::TryParse($s, $inv, [Globalization.DateTimeStyles]::AllowWhiteSpaces, [ref]$d)) { return $d }
  return $null
}
function Get-Texto($nodo) { if ($null -eq $nodo) { return "" }; if ($nodo -is [string]) { return $nodo }; return [string]$nodo.InnerText }

$ahora = [DateTimeOffset]::Now
$items = New-Object System.Collections.ArrayList
$estadoFeeds = New-Object System.Collections.ArrayList
foreach ($f in $Feeds) {
  try {
    $r = Invoke-WebRequest $f.u -UseBasicParsing -Headers $cab -TimeoutSec 25
    $bytes = $r.RawContentStream.ToArray()
    $txt = [Text.Encoding]::UTF8.GetString($bytes)
    if ($txt -match '^\s*<\?xml[^>]*encoding="(iso-8859-1|windows-1252)"') { $txt = [Text.Encoding]::GetEncoding(28591).GetString($bytes) }
    $txt = $txt.TrimStart([char]0xFEFF)
    $x = New-Object Xml.XmlDocument
    $x.XmlResolver = $null
    $x.LoadXml($txt)
    $nodos = @($x.SelectNodes("//*[local-name()='item' or local-name()='entry']"))
    $n = 0
    foreach ($it in $nodos) {
      $titulo = (Get-Texto $it.title).Trim()
      $fuente = $f.n
      $src = $it.SelectSingleNode("*[local-name()='source']")
      if (-not $fuente -and $src) { $fuente = (Get-Texto $src).Trim() }
      if (-not $fuente -or -not $titulo) { continue }
      if ($titulo.EndsWith(" - $fuente")) { $titulo = $titulo.Substring(0, $titulo.Length - $fuente.Length - 3) }
      $fecha = Get-Fecha (Get-Texto $it.pubDate)
      if (-not $fecha) { $fecha = Get-Fecha (Get-Texto $it.updated) }
      if (-not $fecha) { $fecha = Get-Fecha (Get-Texto $it.published) }
      if (-not $fecha) { continue }                                  # sin fecha no se usa
      $max = if ($f.s -eq "gaming") { $DiasGaming } else { $Dias }
      if (($ahora - $fecha).TotalDays -gt $max -or ($fecha - $ahora).TotalHours -gt 6) { continue }
      $enlace = Get-Texto $it.link
      if (-not $enlace -and $it.link -and $it.link.href) { $enlace = [string]$it.link.href }
      # Google News: otros medios que cuentan lo mismo (lista dentro de la descripcion)
      $otros = @()
      $desc = Get-Texto $it.description
      if ($f.u -like "*news.google.com*" -and $desc) {
        foreach ($m in [regex]::Matches($desc, '<a [^>]*>([^<]+)</a>(?:&nbsp;|\s)*<font[^>]*>([^<]+)</font>')) {
          $otros += [ordered]@{ t = [Net.WebUtility]::HtmlDecode($m.Groups[1].Value).Trim(); fuente = [Net.WebUtility]::HtmlDecode($m.Groups[2].Value).Trim() }
        }
      }
      [void]$items.Add([ordered]@{ t = $titulo; fuente = $fuente; seccion = $f.s; fecha = $fecha.ToString("yyyy-MM-ddTHH:mmzzz", $inv); link = $enlace.Trim(); otros = $otros })
      $n++
    }
    [void]$estadoFeeds.Add("$(if ($f.n) { $f.n } else { 'Google News' }) ($($f.s)): $n")
  } catch {
    [void]$estadoFeeds.Add("$(if ($f.n) { $f.n } else { 'Google News' }) ($($f.s)): FALLA")
    Write-Warning "No se ha podido leer $($f.u): $($_.Exception.Message)"
  }
}

# ---- Agrupar por tema (union-find sobre palabras clave comunes) ----
$N = $items.Count
$claves = @(); foreach ($it in $items) { $claves += ,(Get-Claves $it.t) }
# Palabras demasiado frecuentes ("madrid", "gobierno"...) unirian temas distintos en cadena: fuera
$df = @{}
foreach ($k in $claves) { foreach ($w in $k) { $df[$w] = 1 + [int]$df[$w] } }
$tope = [math]::Max(8, [int]($N * 0.015))
foreach ($k in $claves) { foreach ($w in @($k)) { if ($df[$w] -gt $tope) { [void]$k.Remove($w) } } }
$padre = 0..([math]::Max($N - 1, 0))
function Get-Raiz([int]$i) { while ($padre[$i] -ne $i) { $padre[$i] = $padre[$padre[$i]]; $i = $padre[$i] }; return $i }
for ($i = 0; $i -lt $N; $i++) {
  $a = $claves[$i]; if ($a.Count -lt 2) { continue }
  for ($j = $i + 1; $j -lt $N; $j++) {
    $b = $claves[$j]; if ($b.Count -lt 2) { continue }
    $c = 0; foreach ($w in $a) { if ($b.Contains($w)) { $c++ } }
    if ($c -lt 2) { continue }
    $ov = $c / [math]::Min($a.Count, $b.Count)
    if (($c -ge 3 -and $ov -ge 0.45) -or ($ov -ge 0.67)) {
      $ra = Get-Raiz $i; $rb = Get-Raiz $j; if ($ra -ne $rb) { $padre[$rb] = $ra }
    }
  }
}
$grupos = @{}
for ($i = 0; $i -lt $N; $i++) { $r = Get-Raiz $i; if (-not $grupos.ContainsKey($r)) { $grupos[$r] = New-Object System.Collections.ArrayList }; [void]$grupos[$r].Add($items[$i]) }

function Get-NombreFuente([string]$s) { return ((ConvertTo-Plano $s) -replace '^(www\.)|(\.(com|es|net|org))$', '' -replace '[^a-z0-9]', '') }
# Medios de referencia (herramientas/fuentes-referencia.json): un tema necesita al menos uno
$ref = $null
$rutaRef = Join-Path $PSScriptRoot "fuentes-referencia.json"
if (Test-Path $rutaRef) { try { $ref = [IO.File]::ReadAllText($rutaRef, [Text.Encoding]::UTF8).TrimStart([char]0xFEFF) | ConvertFrom-Json } catch { $ref = $null } }
function Test-Referencia([string]$clave) {
  if ($null -eq $ref) { return $true }
  if (@($ref.exactas) -contains $clave) { return $true }
  foreach ($p in @($ref.prefijos)) { if ($clave.StartsWith($p)) { return $true } }
  return $false
}
$temas = New-Object System.Collections.ArrayList
$aislados = 0
$sinReferencia = 0
foreach ($g in $grupos.Values) {
  $fu = [ordered]@{}
  foreach ($it in $g) {
    $fu[(Get-NombreFuente $it.fuente)] = $it.fuente
    foreach ($o in $it.otros) { $fu[(Get-NombreFuente $o.fuente)] = $o.fuente }
  }
  if ($fu.Count -lt 2) { $aislados++; continue }                  # una sola fuente: no hay consenso
  $nRef = @($fu.Keys | Where-Object { Test-Referencia $_ }).Count
  if ($nRef -lt 1) { $sinReferencia++; continue }                  # solo blogs o webs menores: no basta
  $secs = @($g | Group-Object { $_.seccion } | Sort-Object Count -Descending)
  $sec = $secs[0].Name; if ($sec -eq "general" -and $secs.Count -gt 1) { $sec = $secs[1].Name }
  $ord = @($g | Sort-Object { $_.fecha } -Descending)
  $tit = @($ord | Select-Object -First 6 | ForEach-Object { [ordered]@{ t = $_.t; fuente = $_.fuente; fecha = $_.fecha; link = $_.link } })
  foreach ($o in @($g | ForEach-Object { $_.otros } | Select-Object -First 4)) { $tit += [ordered]@{ t = $o.t; fuente = $o.fuente } }
  [void]$temas.Add([ordered]@{ seccion = $sec; n_fuentes = $fu.Count; n_referencia = $nRef; fuentes = @($fu.Values); ultima = $ord[0].fecha; primera = $ord[-1].fecha; titulares = $tit })
}
$temas = @($temas | Sort-Object @{ e = { $_.n_fuentes }; Descending = $true }, @{ e = { $_.ultima }; Descending = $true })
# Los 15 temas con mas fuentes de cada seccion, con 3 titulares de muestra (para que se lea rapido)
$temas = @($temas | Group-Object { $_.seccion } | ForEach-Object { $_.Group | Select-Object -First 15 } |
  ForEach-Object { $_.titulares = @($_.titulares | Select-Object -First 3); $_.fuentes = @($_.fuentes | Select-Object -First 10); $_ } |
  Sort-Object @{ e = { $_.n_fuentes }; Descending = $true })

$salidaAbs = if ([IO.Path]::IsPathRooted($Salida)) { $Salida } else { Join-Path (Get-Location) $Salida }
New-Item -ItemType Directory -Force (Split-Path $salidaAbs -Parent) | Out-Null
$out = [ordered]@{
  generado = $ahora.ToString("yyyy-MM-ddTHH:mmzzz", $inv)
  regla = "Cada tema agrupa titulares parecidos de medios distintos. n_fuentes = medios distintos que lo cuentan; n_referencia = cuantos son medios de referencia (fuentes-referencia.json; se exige 1+). Es una pista, no una verificacion: comprueba el hecho y su fecha en las fuentes antes de publicarlo. Si dos medios copian la misma agencia, cuenta como una."
  feeds = @($estadoFeeds); titulares_leidos = $N; temas_de_una_sola_fuente = $aislados; temas_sin_medio_de_referencia = $sinReferencia
  temas = $temas
}
# Un tema por linea: se lee bien con cualquier herramienta (sin lineas gigantes)
$out.temas = @()
$cabecera = ($out | ConvertTo-Json -Depth 4 -Compress)
$lineas = @($temas | ForEach-Object { "  " + ($_ | ConvertTo-Json -Depth 6 -Compress) })
$json = $cabecera.Substring(0, $cabecera.Length - '"temas":[]}'.Length) + "`n" + '"temas":[' + "`n" + ($lineas -join ",`n") + "`n]}`n"
[IO.File]::WriteAllText($salidaAbs, $json, (New-Object System.Text.UTF8Encoding $false))
Write-Host "OK: $N titulares leidos, $($temas.Count) temas con 2+ fuentes, $aislados de una sola fuente -> $Salida"
