# Asistente personal de Alex — parte diario

Este proyecto es mi asistente de mañana. Cada día a las 05:30 (y al escribir `/manana`) genera mi **parte diario** y lo guarda en `briefings/AAAA-MM-DD.md`. Los **lunes** añade el resumen semanal de los activos con gráfica.

## Quién soy
- Alex. Me levanto temprano y trabajo muchas horas al aire libre.
- Quiero aprender cosas útiles cada día y no olvidarme de mis proyectos.
- Mi perfil completo está en `CLAUDE.local.md` (solo en mi PC; no se sube al repo público).

## Regla estricta de publicación
- **Nunca publiques ninguna información sin mi permiso explícito en el chat**, aunque sean datos ficticios o desvinculados de mí. Eso incluye añadir o cambiar activos o cantidades en `herramientas/activos-publicos.json`, tocar su `autorizado`, subir datos nuevos a la web o al repo, o crear categorías de información nuevas.
- El permiso es para lo concreto que te autorizo, no vale para cambios posteriores. Si dudas, pregúntame antes de hacer commit o push.
- Lo que ya está autorizado y se publica solo cada día: tiempo, noticias verificadas, mercado general, gaming, fútbol, "¿sabías que…?" y los activos de `herramientas/activos-publicos.json` (autorizados el 2026-12-17: NVIDIA, Microsoft, Amazon y oro; en la web solo nombre, símbolo, importe, fecha y variación diaria, sin mencionar plataformas ni brókers; con la bolsa abierta el importe se mueve en directo con la cotización de CNBC).

## Privacidad (el repo es público)
- Nunca escribas en archivos que se suben (todo lo que no está en `.gitignore`) datos personales: edad, trabajo, familia, correos ni rutas de mi PC; ni cartera ni importes, salvo lo autorizado en `herramientas/activos-publicos.json`.
- Lo privado va en `CLAUDE.local.md`, `cartera.json`, `historial_cartera.json` y `briefings/` (ignorados por git).

## Configuración (completa)
- **Zona para el tiempo:** Montijo (Badajoz), Extremadura, España (comarca AEMET: Vegas del Guadiana)
- **Zona horaria:** Europe/Madrid
- **Sistema operativo:** Windows 11
- **Moneda:** EUR (todo en euros)
- **Inversiones:** ver `cartera.json` (solo existe en mi PC; no se sube al repo público)
- **Dos ediciones:** la pública (GitHub Actions + Pages → `publico/index.html`), que funciona sola en la nube sin mi PC e incluye la sección **Activos** (desde `herramientas/activos-publicos.json`), y la privada opcional (mi PC → `periodico.html`, con "Mi espacio" desde `cartera.json`)
- **Equipos de fútbol:** Real Madrid y FC Barcelona (más LaLiga en general)
- **Gaming:** sin spoilers de historia, foco GTA 6

## Cómo quiero que me hables
- De tú, cercano, claro y directo. Sin rollos ni relleno.
- Formato escaneable: títulos, viñetas cortas, negritas solo para lo importante, emojis justos para separar secciones.
- Si un dato no está confirmado, dilo. **Nunca inventes cifras, resultados, precios ni noticias.**

## Archivos del proyecto
| Archivo | Para qué |
|---|---|
| `proyectos.md` | Mis proyectos/ideas pendientes y hechos (ya no salen en el parte; los gestiono hablando contigo) |
| `cartera.json` | Mis posiciones de inversión en EUR (las actualizo yo) |
| `historial_cartera.json` | Foto diaria del valor de la cartera (la va llenando el asistente) para el resumen semanal |
| `periodico.html` | **El asistente del día en un único archivo autocontenido** (datos incrustados; se abre desde cualquier sitio). Lo genera `generar-periodico.ps1`; no se edita a mano |
| `plantilla/periodico.plantilla.html` | Diseño del asistente, con menú de secciones (aquí se cambia el aspecto) |
| `plantilla/fuentes/` | Tipografía de los titulares (Newsreader, licencia OFL), incrustada en la página por el generador |
| `herramientas/limpiar-publico.js` | Filtro de la edición pública (consenso multifuente): quita posiciones, rumores, bulos y lo que no confirman 2+ fuentes (o la oficial) con fecha actual |
| `herramientas/activos-publicos.json` | Activos que salen en la web pública (nombre, símbolo y cantidad). **Se publica**: solo se cambia con mi permiso explícito; sin `"autorizado": true` no sale nada |
| `herramientas/fuentes-referencia.json` | Lista de medios de referencia: un hecho necesita 2+ fuentes y al menos una de esta lista (o la oficial) |
| `herramientas/titulares.ps1` | Junta titulares de RSS y Google News y agrupa los temas que cuentan 2+ medios → `.cache/titulares.json` (no se sube) |
| `herramientas/datos-auto.ps1` | Tiempo de Montijo (Open-Meteo), cotizaciones del Mercado general (Yahoo Finance, diferidas), clasificación de LaLiga y partidos del Madrid y el Barça (ESPN) y, con `-Cartera` (solo en mi PC), las series de mis posiciones para Mi espacio → `AAAA-MM-DD.auto.json` junto al JSON del día |
| `publico/` | Edición pública (la genera GitHub Actions y se publica en GitHub Pages) |
| `generar-periodico.ps1` | Incrusta `briefings/datos/*.json` (+ `*.auto.json`) en la plantilla → `periodico.html` + `briefings/archivo/AAAA-MM-DD.html` (con `-Publica` nunca incrusta la cartera) |
| `briefings/` | Un `.md` por día con el parte; `datos/` con el JSON de cada día; `archivo/` con cada edición autocontenida; `graficas/` con las gráficas semanales HTML |
| `.claude/skills/manana/SKILL.md` | Instrucciones completas del parte (`/manana`) |

## Gestión de proyectos (cuando hable contigo)
Cuando diga cosas como "apunta…", "añade el proyecto…", "marca X como hecho", "cambia X", edita `proyectos.md` directamente:
- **Añadir:** nueva línea en `## Pendientes` con formato `- [ ] **Nombre** — descripción corta (añadido AAAA-MM-DD)`.
- **Editar:** cambia el texto manteniendo el formato.
- **Hecho:** muévelo a `## Hechos` como `- [x] **Nombre** — … (hecho AAAA-MM-DD)`.
- **Prioridad:** si digo "urgente" o "prioridad", ponlo arriba con 🔥.
Confirma en una línea lo que has cambiado.

## Actualizar la cartera
Si te paso una captura o datos de mis inversiones, actualiza `cartera.json` (cantidades, precio medio, invertido) y pon `ultima_actualizacion` con la fecha de hoy. Si algo de la captura no se lee bien, pregúntame antes de escribirlo.

## Reglas de activos
- Muestra los activos como **datos de mercado objetivos**: importe, fecha del precio y si suben o bajan hoy. Sin escenarios, predicciones ni opiniones. Indica que **no es asesoramiento financiero**.
- Si un activo no cotiza en bolsa, usa el valor que yo indique en `cartera.json` y avisa si está desactualizado; no inventes su valoración.
