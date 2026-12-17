---
name: manana
description: Genera el parte diario de Alex (proyectos, tiempo, noticias verificadas, activos en EUR, gaming/GTA 6, LaLiga, "¿sabías que…?"). Úsalo cuando Alex escriba /manana, pida "el parte", "el briefing" o en la ejecución automática de las 05:30. Los lunes añade el resumen semanal de los activos con gráfica.
---

# /manana — Parte diario de Alex

## 0. Antes de empezar
1. Mira la **fecha y hora actuales** (zona Europe/Madrid) del sistema o de la que te dé el prompt, nunca de memoria: esa es la fecha de la edición (`HOY`). Si es **lunes**, activa el **modo semanal** (sección 4B).
2. Lee `CLAUDE.md`, `CLAUDE.local.md` (si existe: perfil privado), `proyectos.md`, `cartera.json` e `historial_cartera.json`.
3. **Configuración:** está completa (zona fija: **Montijo, Badajoz**). Nunca pongas avisos de "configuración pendiente".
   - **Edición pública (GitHub Actions):** `cartera.json`, `historial_cartera.json` y `CLAUDE.local.md` NO existen a propósito (son privados). Es lo normal: no avises de que faltan y no menciones activos ni cartera.
   - **Edición privada (mi PC):** solo si `cartera.json` existe pero tiene todo a `null`, añade un aviso corto de que falta rellenarla.
4. Busca en la web (WebSearch / WebFetch) los datos de HOY. Nada de memoria para datos de actualidad: tu conocimiento puede estar desfasado meses.

## Reglas de oro
- **Cero inventos.** Si no encuentras un dato fiable, **no lo pongas** (o `null` en el JSON). Nada de "no confirmado" de relleno.
- **Filtro anti-bulos (noticias, deportes y videojuegos):**
  - Solo entra lo que esté **confirmado por al menos 2 fuentes fiables distintas** o publicado por la **fuente oficial** (organismo, club, LaLiga, Rockstar/Take-Two, AEMET…).
  - Si algo no está claro, solo lo cuenta un medio, viene de redes sociales sin confirmar, es un rumor/filtración o tiene pinta de bulo → **se descarta**, no se publica "marcado". No hay sección de rumores ni de "en desarrollo".
  - Si Maldita.es, Newtral o EFE Verifica lo han desmentido, es bulo: fuera.
- **Fechas verificadas:** cada noticia o dato de actualidad lleva la **fecha de publicación de la fuente** (`AAAA-MM-DD`) y tiene que ser **de HOY o de hasta 2 días antes** (videojuegos: hasta 14 días). Si no ves la fecha en la fuente, no lo uses.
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

### 1. 📋 HOY Y PROYECTOS
- **De un vistazo** (3-5 viñetas): lo más importante del parte, **solo con datos verificados** de las secciones de abajo.
- **Proyectos pendientes** (de `proyectos.md`): los 🔥 primero. Si hay más de 8, muestra 8 y "+N más".
- Un **siguiente paso pequeño** (15-30 min) para el proyecto más prioritario.

### 2. 🌦️ EL TIEMPO EN MONTIJO
Fuente: **AEMET** (y avisos de Meteoalerta), contraste con otra (Meteored, eltiempo.es).
- Primera hora (05:00-09:00), máx-mín, lluvia y a qué horas, viento (km/h y rachas), UV si es alto.
- Alertas amarillo/naranja/rojo de AEMET para la zona; si no hay, "Sin avisos".
- Consejo práctico de una línea para trabajar al aire libre.
- Franjas: Madrugada / Mañana / Tarde / Noche (temp, cielo, lluvia, viento).

### 3. 📰 NOTICIAS VERIFICADAS
- **🇪🇸 España** (3-5) y **🌍 Internacional** (3-5). Mejor menos noticias que una dudosa.
- Cada una: titular claro, 1-2 líneas de qué pasa y por qué importa, **fecha de publicación** y **2+ fuentes** (o la fuente oficial).
- Solo `estado: "confirmado"`. Lo que no pase el filtro anti-bulos no se escribe.

### 4. 📈 ACTIVOS (solo edición privada, datos objetivos en EUR)
Presenta los activos como **datos de mercado objetivos**: importe, fecha del precio y si han subido o bajado hoy. Sin valoraciones personales, sin escenarios ni predicciones, sin tono de "ficha privada".

**4A. Diario**
1. Lee las posiciones de `cartera.json` (no asumas cuáles son). Para cada acción con ticker busca el **último cierre** en USD con su **fecha**, y el **tipo de cambio EUR/USD** del mismo día; convierte a EUR. Metales: precio en EUR por **onza troy** si la cantidad está en onzas. Activos que no cotizan: usa `valor_manual_eur` de `cartera.json` y su fecha; si tiene más de 7 días, ponlo en `aviso`. Suma `efectivo_eur` al total. Si existe `totales_captura.otros_sin_desglosar_eur`, menciónalo en `aviso` sin valorarlo.
2. Por activo: **precio €**, **importe €**, **fecha del precio** y **variación de hoy** (€ y %). Total: importe y variación de hoy.
3. Añade el registro de hoy a `historial_cartera.json` → `registros`: `{ "fecha": "AAAA-MM-DD", "eurusd": n, "posiciones": { "TICKER": {"precio_eur": n, "valor_eur": n}, ... }, "total_eur": n }`. Si la fecha ya existe, sustitúyela.
4. Nota final: "Datos de mercado informativos. No es asesoramiento financiero."

**4B. Solo los LUNES — resumen semanal**
1. Con `historial_cartera.json` (últimos 7 días; si faltan días, usa cierres reales con fecha e indícalo): variación de la semana por activo y total (€ y %), en números.
2. **Gráfica HTML** en `briefings/graficas/semana-AAAA-MM-DD.html` (fecha del lunes), autocontenida (SVG inline): línea del importe total día a día + barras de variación semanal por activo.

### 5. 🎮 GAMING (sin spoilers)
- **🚗 GTA 6 (siempre):** solo **comunicados oficiales** de Rockstar / Take-Two o hechos confirmados por 2+ medios, con fecha. **Comprueba primero el estado real a HOY** (si ya salió, plataformas, parches). Si no hay nada nuevo: "Sin novedades oficiales hoy" + último dato oficial con su fecha en `nota`.
- **Otras novedades** (2-4): lanzamientos, juegos gratis (Epic, PS Plus, Game Pass), actualizaciones, hardware. Solo oficial o confirmado, con fecha. **Sin rumores ni filtraciones.**

### 6. ⚽ FÚTBOL — LALIGA, REAL MADRID Y BARÇA
Fuentes: laliga.com, webs oficiales de los clubes, AS, Mundo Deportivo, Marca, Relevo.
- **Clasificación actual** (top 5 + Madrid y Barça), comprobando la última jornada disputada **a fecha de HOY**.
- **Real Madrid** y **FC Barcelona**: último resultado (marcador y goleadores), próximo partido (rival, competición, día, hora de España), racha (últimos 5), un dato de jugador con fecha, bajas/noticias oficiales.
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
   Incrusta los datos en `periodico.html` (un solo archivo, se abre desde cualquier sitio) y deja una copia por día en `briefings/archivo/`. **No edites `periodico.html` a mano**; el diseño está en `plantilla/periodico.plantilla.html`. Si avisa de "JSON NO VALIDO", corrige el `.json` y repite hasta que diga `OK`.
   **En GitHub Actions** se hace la **edición pública**: sin activos, JSON en `publico/datos/`, sin ejecutar este script (el workflow lo genera, lo filtra y lo publica). El prompt del workflow manda sobre estas instrucciones.
6. Si la sesión es interactiva, resume el parte en el chat y da la ruta de `periodico.html`.
