# Formato de `briefings/datos/AAAA-MM-DD.json`

**JSON puro** (un único objeto). El ejemplo de abajo lleva comentarios `//` solo para explicarlo: en el archivo real **no puede haber comentarios** ni comas finales. El campo `fecha` tiene que coincidir con el nombre del archivo. Todo el texto es texto plano (sin HTML ni markdown). Números con punto decimal (`12.5`). Si un dato no se ha podido confirmar, pon `null` o quítalo; nunca un valor inventado ni un texto de relleno tipo "no confirmado".

Las cifras y nombres del ejemplo son **ficticios**.

**Filtro automático (consenso multifuente):** la página solo enseña noticias, fútbol y gaming con `fecha` válida (noticias: hoy o hasta 3 días antes; gaming: hasta 14) y que cumplan una de estas:
- **2+ fuentes distintas** en `fuentes`, **al menos una de referencia** (`herramientas/fuentes-referencia.json`) → sello "✔ Confirmada · N fuentes" (3+ → "✔ Consenso · N fuentes").
- `estado: "oficial"` con la fuente oficial → sello "Fuente oficial".

Se descarta lo de una sola fuente, `estado` con rumor/filtración/bulo/desmentido/no confirmado y los titulares especulativos ("podría", "habría", "apunta a que…"). Las redes sociales no cuentan como fuente (salvo `estado: "oficial"`): van en `senales`. En la edición pública lo descartado se borra del JSON.

**Datos automáticos:** el tiempo (Open-Meteo), el mercado general (Yahoo Finance), la clasificación de LaLiga con los partidos del Madrid y el Barça (ESPN) y, solo en privado, las series de tu cartera (bloque `cartera`, con `-Cartera`) **no van en este JSON**: los escribe `herramientas/datos-auto.ps1` en `AAAA-MM-DD.auto.json`, junto a este archivo, y `generar-periodico.ps1` los incrusta (con `-Publica` nunca incrusta un `cartera`).

```jsonc
{
  "fecha": "2026-12-18",                 // AAAA-MM-DD (= fecha de la edición)
  "hora": "05:34",                       // hora REAL de generación (la del sistema), no la de la edición programada
  "edicion": "Edición de las 05:30",     // o "Edición semanal (lunes)" / "Edición pública (automática)"
  "frase": "Frase corta para arrancar el día",
  "avisos": ["Aviso importante del día (p. ej. alerta meteorológica)"],   // [] si no hay; nunca "configuración pendiente"
  "vistazo": [ { "icono": "🌧️", "texto": "Lluvia desde las 10:00 (AEMET)" } ],  // 3-5, solo datos verificados (el icono ya no se muestra; puede omitirse)

  "tiempo": {
    "zona": "Montijo (Badajoz)",
    "sub": "AEMET · previsión del día",
    "icono": "🌤️",
    "max": 14, "min": 3,
    "resumen": "Una línea con lo importante",
    "primera_hora": "Cómo estará de 05:00 a 09:00",
    "alertas": [ { "nivel": "amarillo", "texto": "Niebla hasta las 10:00" } ],  // amarillo|naranja|rojo ; [] = sin avisos
    "franjas": [ { "franja": "Madrugada", "temp": "3-5°", "cielo": "Niebla", "lluvia": "0 %", "viento": "5 km/h" } ],
    "consejo": "Qué ponerte / llevar para trabajar fuera",
    "fuentes": ["AEMET"]
  },

  "noticias": {
    "espana": [
      { "titulo": "...", "texto": "1-2 líneas",
        "fecha": "2026-12-18",            // fecha de PUBLICACIÓN en la fuente (hoy o hasta 3 días antes)
        "fuentes": ["Europa Press", "El País", "RTVE"],   // TODAS las fuentes que coinciden (mín. 2)
        "senales": ["X @cuenta: qué dice"] }   // opcional: redes sociales como señal (no cuenta como fuente)
    ],
    "internacional": [ { "titulo": "...", "texto": "...", "fecha": "2026-12-17", "fuentes": ["BBC", "El País"] },
                       { "titulo": "...", "texto": "...", "estado": "oficial", "fecha": "2026-12-17", "fuentes": ["Comisión Europea"] } ]
  },

  // SOLO edición privada (en la pública: null). Datos objetivos, sin escenarios ni opiniones.
  // Respaldo: "Mi espacio" se monta con el bloque cartera del .auto.json; esto solo se usa si falta.
  "inversiones": {
    "fecha_precios": "Cierre del 17/12/2026",
    "eurusd": 1.10,
    "total_eur": 1000.00,                 // importe total (posiciones + efectivo)
    "variacion_dia_eur": 5.00, "variacion_dia_pct": 0.50,
    "posiciones": [
      { "nombre": "Acción de ejemplo", "detalle": "10 acc. · 50,00 $", "precio_eur": 45.45, "valor_eur": 454.50,
        "fecha": "2026-12-17", "dia_pct": 1.20, "dia_eur": 5.39 }
    ],
    "aviso": "Opcional (p. ej. un valor manual con más de 7 días)",
    "semanal": null                       // solo lunes: { "resumen": "1 línea con cifras", "serie": [ { "fecha": "2026-12-14", "total_eur": 990.5 }, ... ], "posiciones": [ { "nombre": "Acción de ejemplo", "semana_pct": 3.1 } ], "grafica": "briefings/graficas/semana-AAAA-MM-DD.html" }
  },

  "gaming": {
    "gta6": {
      "oficial": [ { "titulo": "...", "texto": "...", "estado": "oficial", "fecha": "2026-12-16", "fuentes": ["Rockstar Newswire"] } ],
      "nota": "Estado actual verificado a hoy y último dato oficial con su fecha"
    },
    "otras": [ { "titulo": "...", "texto": "...", "fecha": "2026-12-17", "fuentes": ["3DJuegos", "IGN España"] } ]  // "estado": "oficial" si viene de la fuente oficial; si no, 2+ fuentes
  },

  "futbol": {
    "actualizado": "2026-12-17",          // fecha de los datos (última jornada comprobada)
    "jornada": "Jornada 17",
    "clasificacion": [ { "pos": 1, "equipo": "Equipo A", "pj": 16, "pts": 39, "dg": "+22" } ],  // RESPALDO si ESPN falla (la tabla completa es automática): top 5 + Madrid y Barça
    "equipos": [
      { "nombre": "Real Madrid", "racha": "VVEVD",   // últimos 5, el más reciente al final; solo V/E/D (o null)
        "ultimo": "Real Madrid 2-1 Rival (Goleador 2)", "proximo": "vs Rival · Sáb 20/12 · 21:00",
        "jugador": "Dato verificado con fecha", "noticias": "Bajas o noticias oficiales", "fuentes": ["LaLiga", "AS"] }
    ],
    "laliga_hoy": ["Partidos o resultados verificados"],
    "fuentes": ["laliga.com", "AS"]
  },

  "sabias": [ { "emoji": "🖥️", "tema": "Informática", "texto": "...", "por_que": "...", "fuente": "..." } ],  // 3 píldoras de bloques distintos

  "fuentes": ["AEMET", "Europa Press", "El País", "..."]
}
```

No hace falta ningún índice: el script detecta solo todas las fechas que hay en la carpeta de datos.
