# Formato de `briefings/datos/AAAA-MM-DD.json`

**JSON puro** (un único objeto). El ejemplo de abajo lleva comentarios `//` solo para explicarlo: en el archivo real **no puede haber comentarios** ni comas finales. El campo `fecha` tiene que coincidir con el nombre del archivo. Todo el texto es texto plano (sin HTML ni markdown). Números con punto decimal (`12.5`). Si un dato no se ha podido confirmar, pon `null` o quítalo; nunca un valor inventado ni un texto de relleno tipo "no confirmado".

Las cifras y nombres del ejemplo son **ficticios**.

**Filtro automático:** la página solo enseña las noticias con `estado: "confirmado"`, **2+ fuentes** y `fecha` de hoy o de hasta 2 días antes; y en gaming lo `oficial`/`confirmado` con fecha de hasta 14 días. Lo demás se descarta (y en la edición pública se borra del JSON).

```jsonc
{
  "fecha": "2026-12-18",                 // AAAA-MM-DD (= fecha de la edición)
  "hora": "05:34",                       // hora de generación
  "edicion": "Edición de las 05:30",     // o "Edición semanal (lunes)" / "Edición pública (automática)"
  "frase": "Frase corta para arrancar el día",
  "avisos": ["Aviso importante del día (p. ej. alerta meteorológica)"],   // [] si no hay; nunca "configuración pendiente"
  "vistazo": [ { "icono": "🌧️", "texto": "Lluvia desde las 10:00 (AEMET)" } ],  // 3-5, solo datos verificados

  "proyectos": {
    "pendientes": [ { "nombre": "Nombre del proyecto", "desc": "texto corto", "urgente": false } ],  // máx 8, urgentes primero
    "mas": 0,
    "siguiente_paso": "Acción concreta de 15-30 min"
  },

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
      { "titulo": "...", "texto": "1-2 líneas", "estado": "confirmado",
        "fecha": "2026-12-18",            // fecha de PUBLICACIÓN en la fuente (hoy o hasta 2 días antes)
        "fuentes": ["Europa Press", "El País"] }   // 2+ fuentes distintas (o la oficial + 1)
    ],
    "internacional": [ { "titulo": "...", "texto": "...", "estado": "confirmado", "fecha": "2026-12-17", "fuentes": ["BBC", "El País"] } ]
  },

  // SOLO edición privada (en la pública: null). Datos objetivos, sin escenarios ni opiniones.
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
    "otras": [ { "titulo": "...", "texto": "...", "estado": "confirmado", "fecha": "2026-12-17", "fuentes": ["3DJuegos", "IGN España"] } ]  // estado: oficial (1 fuente oficial) | confirmado (2+)
  },

  "futbol": {
    "actualizado": "2026-12-17",          // fecha de los datos (última jornada comprobada)
    "jornada": "Jornada 17",
    "clasificacion": [ { "pos": 1, "equipo": "Equipo A", "pj": 16, "pts": 39, "dg": "+22" } ],  // top 5 + Madrid y Barça si no están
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
