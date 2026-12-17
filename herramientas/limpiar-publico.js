// Limpia los JSON de la EDICION PUBLICA antes de publicarlos (lo usa .github/workflows/manana.yml).
//   node herramientas/limpiar-publico.js publico/datos
// - Quita la seccion de activos/inversiones (es privada).
// - Noticias: solo "confirmado", con 2+ fuentes y fecha de hoy o de hasta 2 dias antes de la edicion.
// - Gaming: solo "oficial" (1 fuente oficial) o "confirmado" (2+ fuentes), con fecha de hasta 14 dias.
// - Fuera bulos y rumores. Mismas reglas que plantilla/periodico.plantilla.html.
"use strict";
const fs = require("fs");
const path = require("path");

function lista(x) {
  if (x == null) return [];
  if (Array.isArray(x)) return x.filter(Boolean);
  return String(x).split(/[,;·]/).map((s) => s.trim()).filter(Boolean);
}
function aDia(iso) {
  const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(String(iso || ""));
  return m ? Date.UTC(+m[1], +m[2] - 1, +m[3]) : NaN;
}
function fechaValida(edicion, fecha, max) {
  const d = Math.round((aDia(edicion) - aDia(fecha)) / 86400000);
  return d >= 0 && d <= max;
}
function noticiaValida(n, ed) {
  return !!n && n.estado === "confirmado" && lista(n.fuentes).length >= 2 && fechaValida(ed, n.fecha, 2);
}
function gamingValido(x, ed, porDefecto) {
  if (!x) return false;
  const est = x.estado || porDefecto;
  const nf = lista(x.fuentes || x.fuente).length;
  const ok = est === "oficial" ? nf >= 1 : est === "confirmado" ? nf >= 2 : false;
  return ok && fechaValida(ed, x.fecha, 14);
}

// Frases que delatan un dato dudoso o de relleno (mismas que la plantilla)
function dudoso(v) {
  return /sin contrastar|fuente única|una sola fuente|un solo medio|no confirmad|sin confirmar|no verificad|no se han? podido (contrastar|confirmar|verificar)|se contradicen|rumor|filtraci/i.test(String(v || ""));
}
function util(v) {
  return v != null && v !== "" && !/^\s*(no confirmado|no he podido|no disponible|sin confirmar|n\/d)/i.test(String(v)) && !dudoso(v);
}

function limpiar(d) {
  const ed = d.fecha;
  d.inversiones = null;
  d.avisos = (d.avisos || []).filter((a) => a && !dudoso(a));
  d.vistazo = (d.vistazo || []).filter((v) => v && v.texto && !dudoso(v.texto));
  if (d.futbol) {
    const f = d.futbol;
    if (dudoso(f.jornada)) f.clasificacion = [];   // clasificacion marcada como no contrastada: fuera
    if (!util(f.jornada)) f.jornada = null;
    f.laliga_hoy = (f.laliga_hoy || []).filter(util);
    (f.equipos || []).forEach((e) => {
      ["ultimo", "proximo", "jugador", "noticias"].forEach((k) => { if (!util(e[k])) e[k] = null; });
    });
  }
  if (d.noticias) {
    d.noticias.espana = (d.noticias.espana || []).filter((n) => noticiaValida(n, ed));
    d.noticias.internacional = (d.noticias.internacional || []).filter((n) => noticiaValida(n, ed));
    delete d.noticias.bulo;
  }
  if (d.gaming) {
    if (d.gaming.gta6) {
      d.gaming.gta6.oficial = (d.gaming.gta6.oficial || []).filter((x) => gamingValido(x, ed, "oficial"));
      delete d.gaming.gta6.rumores;
      if (!util(d.gaming.gta6.nota)) d.gaming.gta6.nota = null;
    }
    d.gaming.otras = (d.gaming.otras || []).filter((x) => gamingValido(x, ed, null));
  }
  return d;
}

if (require.main === module) {
  const dir = process.argv[2] || "publico/datos";
  let total = 0;
  for (const f of fs.readdirSync(dir).filter((f) => /^\d{4}-\d{2}-\d{2}\.json$/.test(f))) {
    const ruta = path.join(dir, f);
    const texto = fs.readFileSync(ruta, "utf8").replace(/^﻿/, "");
    let d;
    try { d = JSON.parse(texto); } catch (e) { console.error("JSON no valido, se deja igual: " + f); continue; }
    const despues = JSON.stringify(limpiar(d), null, 2) + "\n";
    if (texto !== despues) { fs.writeFileSync(ruta, despues, "utf8"); total++; }
  }
  console.log("OK: datos publicos revisados (" + total + " archivo(s) actualizados).");
}
module.exports = { limpiar, noticiaValida, gamingValido, dudoso };
