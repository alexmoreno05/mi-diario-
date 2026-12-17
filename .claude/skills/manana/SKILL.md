---
name: manana
description: Genera el parte diario de Alex (tiempo, noticias verificadas, mercado general y su espacio de inversiones en EUR, gaming/GTA 6, LaLiga, "¿sabías que…?"). Úsalo cuando Alex escriba /manana, pida "el parte", "el briefing" o en la ejecución automática de las 05:30. Los lunes añade el resumen semanal de los activos con gráfica.
---

# /manana — Parte diario de Alex

## 0. Antes de empezar
1. Mira la **fecha y hora actuales** (zona Europe/Madrid) del sistema o de la que te dé el prompt, nunca de memoria: esa es la fecha de la edición (`HOY`). Si es **lunes**, activa el **modo semanal** (sección 4B).
2. Lee `CLAUDE.md`, `CLAUDE.local.md` (si existe: perfil privado), `cartera.json` e `historial_cartera.json`. (Los proyectos de `proyectos.md` ya no salen en el parte: se gestionan hablando conmigo.)
3. **Configuración:** está completa (zona fija: **Montijo, Badajoz**). Nunca pongas avisos de "configuración pendiente".
   - **Edición pública (GitHub Actions):** `cartera.json`, `historial_cartera.json` y `CLAUDE.local.md` NO existen a propósito (son privados). Es lo normal: no avises de que faltan y no menciones activos ni cartera.
   - **Edición privada (mi PC):** solo si `cartera.json` existe pero tiene todo a `null`, añade un aviso corto de que falta rellenarla.
4. **Datos automáticos (solo edición privada, en mi PC; en GitHub Actions ya lo hace el workflow):** ejecuta en PowerShell, desde la carpeta del proyecto:
   - `powershell -NoProfile -ExecutionPolicy Bypass -File .\herramientas\titulares.ps1 -Salida .cache\titulares.json` → junta ~1.500 titulares de RSS y Google News de los últimos días y agrupa los **temas que cuentan 2+ medios distintos** (candidatos para noticias, fútbol y gaming).
   - `powershell -NoProfile -ExecutionPolicy Bypass -File .\herramientas\datos-auto.ps1 -Salida briefings\datos\HOY.auto.json -Cartera cartera.json` (con la fecha real en vez de `HOY`) → tiempo de Montijo (Open-Meteo), cotizaciones diarias del **mercado general** (índices, divisas, oro, Brent y bitcoin; Yahoo Finance, diferidas), el bloque privado `cartera` con las series de tus posiciones (por `-Cartera`) y la **clasificación completa de LaLiga** con los partidos del Madrid y el Barça (ESPN). La página lo incrusta solo en El tiempo, **Mercado general**, **Mi espacio** y **Fútbol**.
   Si alguno falla, sigue: no es imprescindible.
5. Busca en la web (WebSearch: búsqueda general tipo Google; WebFetch) los datos de HOY. Nada de memoria para datos de actualidad: tu conocimiento puede estar desfasado meses.

## Reglas de oro
- **Nada se publica sin permiso explícito de Alex.** Aunque sean datos ficticios o desvinculados de él: no añadas activos, cifras, datos de nadie ni categorías nuevas a la web o al repo sin que lo autorice en el chat. Lo ya autorizado está en `CLAUDE.md` ("Regla estricta de publicación").
- **Cero inventos.** Si no encuentras un dato fiable, **no lo pongas** (o `null` en el JSON). Nada de "no confirmado" de relleno.
- **Verificación por consenso multifuente (noticias, deportes y videojuegos):**
  - Se publica un hecho cuando **2 o más medios distintos cuentan lo mismo y al menos uno es de referencia** (lista en `herramientas/fuentes-referencia.json`: agencias, grandes periódicos, BBC/Reuters, prensa deportiva, IGN/3DJuegos/Vandal…; nivel *Confirmada*; 3+ = *Consenso*) o lo publica la **fuente oficial** (organismo, club, LaLiga, Rockstar/Take-Two, AEMET…; nivel *Oficial*, con `estado: "oficial"`). Pon todas las fuentes coincidentes en `fuentes`: la página muestra el nivel solo.
  - Dos blogs o webs menores que coinciden **no bastan**: la página lo descarta. Si un medio fiable no está en la lista y debería, añádelo allí (nombre en minúsculas, sin tildes ni espacios).
  - **Se descarta** lo que solo cuenta una fuente, rumores, filtraciones, titulares condicionales ("podría", "habría", "apunta a que…") y lo que tenga pinta de bulo. No hay sección de rumores ni de "en desarrollo".
  - Punto de partida: `.cache/titulares.json` (temas ya agrupados con 2+ medios, con titulares, fuentes y fechas). Elige lo relevante y contrástalo con WebSearch/WebFetch. Si no existe, busca tú directamente.
  - **Redes sociales** (X, Instagram, TikTok…): solo como **señal** en `senales` (cuenta + qué dice), que no cuenta como fuente; una cuenta **oficial** (club, editora, organismo) sí vale como fuente oficial. Muchas exigen iniciar sesión: no fuerces accesos bloqueados ni inventes publicaciones; usa lo que salga en la búsqueda web o en medios que las citen.
  - Si Maldita.es, Newtral o EFE Verifica lo han desmentido, es bulo: fuera.
  - Mejor pocas noticias que una dudosa, pero **no dejes una sección vacía** si hay hechos que confirman varias fuentes.
- **Fechas verificadas:** cada noticia o dato de actualidad lleva la **fecha de publicación de la fuente** (`AAAA-MM-DD`) y tiene que ser **de HOY o de hasta 3 días antes** (videojuegos: hasta 14 días). Si no ves la fecha en la fuente, no lo uses.
- **Nada desactualizado:** antes de afirmar el estado de algo (un lanzamiento, un fichaje, una lesión, una ley), comprueba cómo está **a fecha de HOY**. Si la fecha prevista de un lanzamiento ya ha pasado, busca si salió y dilo como hecho consumado ("salió el DD/MM/AAAA"), nunca "aún no ha salido" ni "saldrá" sin comprobarlo. Desconfía de artículos antiguos que hablen en futuro.
- **Cita la fuente** de cada dato clave.
- **Brevedad:** todo el parte se lee en 4-6 minutos.
- **Sin spoilers** de historia en videojuegos.

### Fuentes recomendadas (con fecha en cada noticia)
- **RSS con fecha (WebFetch):** Europa Press `https://www.europapress.es/rss/rss.aspx` · El País `https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/portada` e internacional `https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/section/internacional/portada` · La Vanguardia `https://www.lavanguardia.com/rss/home.xml` · 20minutos `https://www.20minutos.es/rss/` · BBC Mundo `https://feeds.bbci.co.uk/mundo/rss.xml` · BBC World `https://feeds.bbci.co.uk/news/world/rss.xml`.
- **Desmentidos:** Maldita `https://maldita.es/feed/` · Newtral `https://www.newtral.es/feed/`.
- **Deportes:** laliga.com, realmadrid.com, fcbarcelona.es · AS `https://as.com/rss/futbol/portada.xml` · Mundo Deportivo `https://www.mundodeportivo.com/rss/home.xml`.
- **Videojuegos:** rockstargames.com/newswire (oficial) · 3DJuegos `https://www.3djuegos.com/feedburner.xml` · IGN España, Vandal, MeriStation.
- **Tiempo:** AEMET (predicción por municipio y Meteoalerta).

## Formato de salida (SIEMPRE en este orden)

```
# ☀️ Buenos días, Alex — {día de la semana} {DD} de {mes} de {AAAA}
> {Frase corta y directa para arrancar el día}
{⚠️ Avisos importantes del día, si los hay (p. ej. alerta meteorológica)}
```

### 1. 👀 DE UN VISTAZO
- 3-5 viñetas con lo más importante del parte, **solo con datos verificados** de las secciones de abajo. (En la página van en la portada, no como sección aparte.)

### 2. 🌦️ EL TIEMPO EN MONTIJO
Las cifras (temperatura actual, máx/mín, cielo, lluvia %, viento y rachas, por horas y mañana) salen solas de `datos-auto.ps1` (Open-Meteo) y la página las refresca en directo si se abre ese mismo día. Tú aporta lo que no da la API: **AEMET** (predicción y avisos de Meteoalerta), contrastado con otra (Meteored, eltiempo.es).
- Primera hora (05:00-09:00), máx-mín, lluvia y a qué horas, viento (km/h y rachas), UV si es alto.
- Alertas amarillo/naranja/rojo de AEMET para la zona; si no hay, "Sin avisos".
- Consejo práctico de una línea para trabajar al aire libre.
- Franjas: Madrugada / Mañana / Tarde / Noche (temp, cielo, lluvia, viento).

### 3. 📰 NOTICIAS VERIFICADAS
- **🇪🇸 España** (3-5) y **🌍 Internacional** (3-5). Mejor menos noticias que una dudosa.
- Cada una: titular claro, 1-2 líneas de qué pasa y por qué importa, **fecha de publicación** y **todas las fuentes coincidentes** (2+, o la fuente oficial con `estado: "oficial"`).
- Lo que no pase la verificación por consenso no se escribe.

### 4. 📈 MERCADO GENERAL Y MI ESPACIO (datos objetivos)
Son **dos secciones separadas** y las dos se montan solas con `datos-auto.ps1`:
- **Mercado general** (pública y privada): IBEX 35, Euro Stoxx 50, S&P 500, Nasdaq 100, EUR/USD, oro, Brent y bitcoin, con gráfico interactivo, cierre de cada sesión en la hora de su bolsa y variación diaria. Aquí no van tus posiciones.
- **Activos** (web pública, en la nube): importe, fecha y variación diaria de los activos de `herramientas/activos-publicos.json`, con gráfico de **cuánto sube o baja cada día** (€). Lo monta el workflow (`datos-auto.ps1 -Activos`, bloque `seguimiento`: solo nombre, símbolo, fechas e importes); la web nunca enseña cantidades ni menciona plataformas o brókers, y con la bolsa abierta mueve el importe en directo (CNBC). Ese archivo **solo se cambia con permiso explícito de Alex** y sin `"autorizado": true` no se publica nada.
- **Mi espacio** (solo edición privada en mi PC, opcional): tus posiciones de `cartera.json` con invertido, desde la compra y efectivo. Sale del bloque `cartera` de `HOY.auto.json` y nunca va a la web.
Presenta todo como **datos de mercado objetivos**: importe, fecha del precio y si han subido o bajado. Sin valoraciones personales, sin escenarios ni predicciones.

**4A. Diario (solo edición privada)** — el bloque `inversiones` del JSON es ahora un **respaldo** (la página lo usa solo si `HOY.auto.json` no trae `cartera`) y sirve para el `.md` y el historial:
1. Lee las posiciones de `cartera.json` (no asumas cuáles son). Para cada acción con ticker usa el **último cierre** con su **fecha** del bloque `cartera.activos[].serie` de `briefings/datos/HOY.auto.json` (trae `eur` ya convertido con el EUR/USD de cada día); si falta, búscalo en la web y convierte a EUR. Metales: precio en EUR por **onza troy** si la cantidad está en onzas. Activos que no cotizan: usa `valor_manual_eur` de `cartera.json` y su fecha; si tiene más de 7 días, ponlo en `aviso`. Suma `efectivo_eur` al total. Si existe `totales_captura.otros_sin_desglosar_eur`, menciónalo en `aviso` sin valorarlo.
2. Por activo: **precio €**, **importe €**, **fecha del precio** y **variación de hoy** (€ y %). Total: importe y variación de hoy.
3. Añade el registro de hoy a `historial_cartera.json` → `registros`: `{ "fecha": "AAAA-MM-DD", "eurusd": n, "posiciones": { "TICKER": {"precio_eur": n, "valor_eur": n}, ... }, "total_eur": n }`. Si la fecha ya existe, sustitúyela.
4. Nota final: "Datos de mercado informativos. No es asesoramiento financiero."

**4B. Solo los LUNES — resumen semanal**
1. Con `historial_cartera.json` (últimos 7 días; si faltan días, usa cierres reales con fecha e indícalo): variación de la semana por activo y total (€ y %), en números.
2. **Gráfica HTML** en `briefings/graficas/semana-AAAA-MM-DD.html` (fecha del lunes), autocontenida (SVG inline): línea del importe total día a día + barras de variación semanal por activo.

### 5. 🎮 GAMING (sin spoilers)
- **🚗 GTA 6 (siempre):** solo **comunicados oficiales** de Rockstar / Take-Two (`estado: "oficial"`) o hechos que cuentan 2+ medios coincidentes (uno de referencia), con fecha. Sin `estado: "oficial"` no se trata como oficial. **Comprueba primero el estado real a HOY** (si ya salió, plataformas, parches). Si no hay nada nuevo: "Sin novedades oficiales hoy" + último dato oficial con su fecha en `nota`.
- **Otras novedades** (2-4): lanzamientos, juegos gratis (Epic, PS Plus, Game Pass), actualizaciones, hardware. Solo oficial o confirmado, con fecha. **Sin rumores ni filtraciones.**

### 6. ⚽ FÚTBOL — LALIGA, REAL MADRID Y BARÇA
Fuentes: laliga.com, webs oficiales de los clubes, AS, Mundo Deportivo, Marca, Relevo.
- **Clasificación completa, último y próximo partido de liga y racha: automáticos** (ESPN, en `HOY.auto.json` → `futbol`). La página además los refresca sola al abrirla con conexión, y la web pública se actualiza por la noche tras los partidos. `futbol.clasificacion` del JSON queda como **respaldo** por si ESPN falla (top 5 + Madrid y Barça, comprobada a fecha de HOY).
- **Real Madrid** y **FC Barcelona**: tú aportas lo que no da la API: goleadores, partidos de otras competiciones si son hoy, un dato de jugador con fecha, bajas/noticias oficiales (`jugador`, `noticias`; `ultimo`/`proximo` solo como respaldo).
- **LaLiga hoy:** partidos del día o resultados recientes.
- Lo que no puedas verificar a fecha de hoy, **no lo pongas** (`null`).

### 7. 💡 ¿SABÍAS QUE…?
3 píldoras cortas de bloques distintos, rotando temas (revisa las últimas ediciones para no repetir):
- 🖥️ Informática · 🤖 IA · 🚗 Coches / 🎮 juegos / 🏟️ deportes · 🏛️ Ciudades e historia (cifras comprobables).
- 💼 **Vida real / trabajo en España** (2-3 veces por semana): SEPE, nóminas, IRPF, contratos, vacaciones, finiquito, albarán vs. factura, IVA, renta, trámites.
Si es un dato legal o de cifras oficiales, que esté vigente y con fuente oficial (BOE, SEPE, Agencia Tributaria, Seguridad Social).

```
---
🕐 Generado a las {HH:MM} · Fuentes consultadas: {lista corta}
```

## Al terminar
1. Guarda el parte completo en `briefings/AAAA-MM-DD.md` (sobrescribe si ya existe el de hoy).
2. **Datos del asistente:** guarda los mismos datos como **JSON puro** en `briefings/datos/AAAA-MM-DD.json` siguiendo EXACTAMENTE [formato-datos.md](formato-datos.md).
3. Actualiza `historial_cartera.json` (paso 4A.3).
4. Los lunes: rellena `inversiones.semanal` (con `serie`) y guarda la gráfica grande en `briefings/graficas/semana-AAAA-MM-DD.html`.
5. **Genera la página autocontenida** ejecutando en PowerShell, desde la carpeta del proyecto:
   `powershell -NoProfile -ExecutionPolicy Bypass -File .\generar-periodico.ps1`
   Incrusta los datos (y `HOY.auto.json`, si existe) en `periodico.html` (un solo archivo, se abre desde cualquier sitio) y deja una copia por día en `briefings/archivo/`. **No edites `periodico.html` a mano**; el diseño está en `plantilla/periodico.plantilla.html`. Si avisa de "JSON NO VALIDO", corrige el `.json` y repite hasta que diga `OK`.
   **En GitHub Actions** se hace la **edición pública**: `inversiones: null` y sin Mi espacio, JSON en `publico/datos/`, sin ejecutar ningún script (el workflow junta titulares, filtra, añade tiempo, mercado general, Activos autorizados y LaLiga, genera con `-Publica` y publica). El prompt del workflow manda sobre estas instrucciones.
6. Si la sesión es interactiva, resume el parte en el chat y da la ruta de `periodico.html`.
