// Limpia los JSON de la EDICION PUBLICA antes de publicarlos (lo usa .github/workflows/manana.yml).
//   node herramientas/limpiar-publico.js publico/datos
// - Quita lo personal: inversiones del parte, proyectos y, en los AAAA-MM-DD.auto.json, el bloque
//   "cartera" (Mi espacio; solo se crea en local, esto es una red de seguridad). El bloque
//   "seguimiento" (activos publicos) solo se queda si herramientas/activos-publicos.json tiene
//   "autorizado": true, y solo con nombre, simbolo, fechas e importes (nunca cantidades).
//   El tiempo, el mercado general y LaLiga de los .auto.json son datos publicos y no se tocan.
// - Regla de CONSENSO (noticias y videojuegos): solo se publica lo que cuentan 2+ fuentes distintas
//   (al menos una, medio de referencia: herramientas/fuentes-referencia.json)
//   que coinciden, o la fuente oficial; con fecha reciente (noticias: hasta 3 dias; videojuegos: 14).
//   Lo que aparece en una sola fuente, las redes sociales sin confirmar, rumores, filtraciones,
//   especulaciones y desmentidos se descartan.
// Mismas reglas que plantilla/periodico.plantilla.html (funcion "confirmacion").
"use strict";
const fs = require("fs");
const path = require("path");

const DIAS_NOTICIAS = 3;
const DIAS_GAMING = 14;

function lista(x) {
  if (x == null) return [];
  if (Array.isArray(x)) return x.filter(Boolean).map(String);
  return String(x).split(/[,;·]/).map((s) => s.trim()).filter(Boolean);
}
function plano(s) {
  return String(s || "").toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");
}
// Redes sociales: sirven de pista, pero no cuentan como fuente salvo que sea la cuenta oficial
const RED_SOCIAL = /^(x|twitter|instagram|tiktok|facebook|reddit|threads|bluesky|youtube|telegram|whatsapp)\b/;
// Medios de referencia (herramientas/fuentes-referencia.json): entre las 2+ fuentes tiene que haber al menos uno
let REF = { exactas: [], prefijos: [] };
try { REF = JSON.parse(fs.readFileSync(path.join(__dirname, "fuentes-referencia.json"), "utf8").replace(/^﻿/, "")); }
catch (e) { REF = null; }   // sin lista: basta con 2+ fuentes distintas
function deReferencia(clave) {
  if (!REF) return true;
  return (REF.exactas || []).indexOf(clave) >= 0 || (REF.prefijos || []).some((p) => clave.indexOf(p) === 0);
}
function contarFuentes(x, oficial) {
  const vistas = new Set();
  let ref = 0;
  for (const f of lista(x.fuentes || x.fuente)) {
    const p = plano(f).replace(/^www\./, "").replace(/\.(com|es|net|org)\b.*$/, "").replace(/[^a-z0-9@]/g, " ").trim();
    if (!p || (!oficial && RED_SOCIAL.test(p))) continue;
    const clave = p.replace(/\s+/g, "");
    if (vistas.has(clave)) continue;
    vistas.add(clave);
    if (deReferencia(clave)) ref++;
  }
  return { n: vistas.size, ref };
}
function fuentesDistintas(x, oficial) { return contarFuentes(x, oficial).n; }
function aDia(iso) {
  const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(String(iso || ""));
  return m ? Date.UTC(+m[1], +m[2] - 1, +m[3]) : NaN;
}
function fechaValida(edicion, fecha, max) {
  const d = Math.round((aDia(edicion) - aDia(fecha)) / 86400000);
  return d >= 0 && d <= max;
}
// Frases que delatan un dato dudoso o de relleno
function dudoso(v) {
  return /sin contrastar|fuente única|una sola fuente|un solo medio|no confirmad|sin confirmar|no verificad|no se han? podido (contrastar|confirmar|verificar)|se contradicen|rumor|filtraci|especula/i.test(String(v || ""));
}
// Titulares en condicional o "según X podría…": no son hechos
function especulativo(t) {
  return /(^|[^a-záéíóúñ])(podr[ií]an?|apunta a que|se rumorea|seg[uú]n (rumores|filtraciones|fuentes no)|habr[ií]an?)([^a-záéíóúñ]|$)/i.test(String(t || ""));
}
function util(v) {
  return v != null && v !== "" && !/^\s*(no confirmado|no he podido|no disponible|sin confirmar|n\/d)/i.test(String(v)) && !dudoso(v);
}

// Devuelve el nivel de confirmacion ({nivel, n}) o null si no pasa la regla de consenso
function confirmacion(x, ed, maxDias, porDefecto) {
  if (!x || !x.titulo) return null;
  const est = plano(x.estado || porDefecto || "");
  if (/rumor|bulo|desmentid|filtraci|especula|no.?confirmad|dudos/.test(est)) return null;
  if (!fechaValida(ed, x.fecha, maxDias)) return null;
  if (dudoso(x.titulo) || dudoso(x.texto) || especulativo(x.titulo)) return null;
  const oficial = est === "oficial";
  const { n, ref } = contarFuentes(x, oficial);
  if (oficial && n >= 1) return { nivel: "oficial", n };
  if (ref < 1) return null;   // dos blogs que coinciden no bastan: hace falta un medio de referencia
  if (n >= 3) return { nivel: "consenso", n };
  if (n >= 2) return { nivel: "confirmado", n };
  return null;
}
const noticiaValida = (n, ed) => !!confirmacion(n, ed, DIAS_NOTICIAS, null);
const gamingValido = (x, ed, porDefecto) => !!confirmacion(x, ed, DIAS_GAMING, porDefecto);

function limpiar(d) {
  const ed = d.fecha;
  d.inversiones = null;
  delete d.proyectos;
  d.avisos = (d.avisos || []).filter((a) => a && !dudoso(a));
  d.vistazo = (d.vistazo || []).filter((v) => v && v.texto && !dudoso(v.texto) && !especulativo(v.texto));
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
      d.gaming.gta6.oficial = (d.gaming.gta6.oficial || []).filter((x) => gamingValido(x, ed, null));
      delete d.gaming.gta6.rumores;
      if (!util(d.gaming.gta6.nota) || especulativo(d.gaming.gta6.nota)) d.gaming.gta6.nota = null;
    }
    d.gaming.otras = (d.gaming.otras || []).filter((x) => gamingValido(x, ed, null));
  }
  return d;
}

// Activos que Alex ha autorizado publicar (herramientas/activos-publicos.json)
let PUB = null;
try { PUB = JSON.parse(fs.readFileSync(path.join(__dirname, "activos-publicos.json"), "utf8").replace(/^﻿/, "")); } catch (e) { PUB = null; }

if (require.main === module) {
  const dir = process.argv[2] || "publico/datos";
  let total = 0;
  for (const f of fs.readdirSync(dir).filter((f) => /^\d{4}-\d{2}-\d{2}\.auto\.json$/.test(f))) {
    // Red de seguridad: los datos automaticos publicos nunca llevan tu cartera
    const ruta = path.join(dir, f);
    try {
      const a = JSON.parse(fs.readFileSync(ruta, "utf8").replace(/^﻿/, ""));
      if (!a) continue;
      const antes = JSON.stringify(a);
      delete a.cartera;
      // Activos publicos: solo si Alex los ha autorizado, y solo nombre, simbolo, fechas y numeros
      if (a.seguimiento !== undefined) {
        const ok = PUB && PUB.autorizado === true;
        const autorizados = ok ? (PUB.activos || []).map((x) => String(x.nombre) + "|" + String(x.simbolo)) : [];
        const fecha = (f) => /^\d{4}-\d{2}-\d{2}$/.test(String(f));
        const pos = ok ? (a.seguimiento.posiciones || [])
          .filter((p) => p && autorizados.indexOf(String(p.nombre) + "|" + String(p.simbolo)) >= 0)
          .map((p) => ({
            nombre: String(p.nombre), simbolo: String(p.simbolo),
            serie: (p.serie || []).filter((x) => x && typeof x.eur === "number" && fecha(x.f)).map((x) => ({ f: String(x.f), eur: x.eur })),
            ref: p.ref && fecha(p.ref.f) && typeof p.ref.precio_eur === "number" ? { f: String(p.ref.f), precio_eur: p.ref.precio_eur } : null,
          })) : [];
        if (pos.length) a.seguimiento = { generado: String(a.seguimiento.generado || ""), posiciones: pos };
        else delete a.seguimiento;
      }
      const despues = JSON.stringify(a);
      if (despues !== antes) { fs.writeFileSync(ruta, despues, "utf8"); total++; }
    } catch (e) { console.error("JSON no valido, se deja igual: " + f); }
  }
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
module.exports = { limpiar, confirmacion, noticiaValida, gamingValido, dudoso, especulativo, fuentesDistintas, contarFuentes, deReferencia };
