// IleZaKm — "Czy Launch Control niszczy skrzynię biegów?"
// Cały film jako deterministyczna funkcja czasu: renderFrame(t).
// Przestrzeń projektowa 1080×1920; skala S daje 4K (S=2).
'use strict';

const W = 1080, H = 1920;
const C = {
  bg: '#07080A', orange: '#EDA63F', blue: '#64A9DE', red: '#E5484D', cyan: '#2CC6EE',
  yellow: '#F7C21B', green: '#5BD08A', white: '#FFFFFF', grey: '#8A8F98', dim: '#4A4F57',
  panel: '#121418', petrol: '#011B2B',
};
const F = { X: 'BCX', B: 'BCB', S: 'BCS', M: 'BCM', MONO: 'JBM' };

// ---------- matematyka / easing ----------
const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
const P = (t, a, b) => clamp((t - a) / (b - a));
const eo = x => 1 - Math.pow(1 - x, 3);
const eio = x => (x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2);
const ex = x => (x >= 1 ? 1 : 1 - Math.pow(2, -10 * x));
const lerp = (a, b, k) => a + (b - a) * k;
// widoczność elementu: wejście od a (fi s), wyjście do b (fo s)
const vis = (t, a, b, fi = 0.35, fo = 0.3) => eo(P(t, a, a + fi)) * (1 - eio(P(t, b - fo, b)));
function hexA(hex, a) {
  const n = parseInt(hex.slice(1), 16);
  return `rgba(${n >> 16},${(n >> 8) & 255},${n & 255},${a})`;
}
function mix(h1, h2, k) {
  const a = parseInt(h1.slice(1), 16), b = parseInt(h2.slice(1), 16);
  const r = Math.round(lerp(a >> 16, b >> 16, k)), g = Math.round(lerp((a >> 8) & 255, (b >> 8) & 255, k)),
    bl = Math.round(lerp(a & 255, b & 255, k));
  return '#' + ((1 << 24) | (r << 16) | (g << 8) | bl).toString(16).slice(1);
}
// deterministyczny szum
const hash = n => { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); };
const noise1 = x => { const i = Math.floor(x), f = x - i, u = f * f * (3 - 2 * f); return lerp(hash(i), hash(i + 1), u); };

// ---------- geometria ścieżek (do animowanego rysowania linii) ----------
function plen(pts) { let L = 0; for (let i = 1; i < pts.length; i++) L += Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]); return L; }
function polyAt(pts, k) { // punkt na ścieżce w ułamku k
  const L = plen(pts) * clamp(k); let acc = 0;
  for (let i = 1; i < pts.length; i++) {
    const d = Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]);
    if (acc + d >= L) { const f = d ? (L - acc) / d : 0; return [lerp(pts[i - 1][0], pts[i][0], f), lerp(pts[i - 1][1], pts[i][1], f)]; }
    acc += d;
  }
  return pts[pts.length - 1];
}
function poly(ctx, pts, k = 1, k0 = 0) { // rysuje fragment ścieżki od k0 do k
  if (k <= k0) return;
  const L = plen(pts), a = L * k0, b = L * clamp(k);
  ctx.beginPath(); let acc = 0, started = false;
  for (let i = 1; i < pts.length; i++) {
    const p0 = pts[i - 1], p1 = pts[i], d = Math.hypot(p1[0] - p0[0], p1[1] - p0[1]);
    const s = acc, e = acc + d; acc = e;
    if (e < a || d === 0) continue;
    if (s > b) break;
    const f0 = clamp((a - s) / d), f1 = clamp((b - s) / d);
    const x0 = lerp(p0[0], p1[0], f0), y0 = lerp(p0[1], p1[1], f0), x1 = lerp(p0[0], p1[0], f1), y1 = lerp(p0[1], p1[1], f1);
    if (!started) { ctx.moveTo(x0, y0); started = true; }
    ctx.lineTo(x1, y1);
  }
  ctx.stroke();
}
function arcPts(cx, cy, r, a0, a1, n = 48) { const o = []; for (let i = 0; i <= n; i++) { const a = lerp(a0, a1, i / n); o.push([cx + Math.cos(a) * r, cy + Math.sin(a) * r]); } return o; }
function rrPts(x, y, w, h, r, n = 10) {
  const o = [];
  const c = (cx, cy, a0) => { for (let i = 0; i <= n; i++) { const a = a0 + (Math.PI / 2) * i / n; o.push([cx + Math.cos(a) * r, cy + Math.sin(a) * r]); } };
  c(x + w - r, y + r, -Math.PI / 2); c(x + w - r, y + h - r, 0); c(x + r, y + h - r, Math.PI / 2); c(x + r, y + r, Math.PI);
  o.push(o[0]); return o;
}
function rr(ctx, x, y, w, h, r) { ctx.beginPath(); ctx.roundRect(x, y, w, h, r); }

// ---------- typografia ----------
function font(f, size) { return `${size}px ${f}`; }
function tw(ctx, s, f, size, ls = 0) { ctx.font = font(f, size); return ctx.measureText(s).width + ls * Math.max(0, [...s].length - 1); }
function text(ctx, s, x, y, o = {}) {
  const { f = F.X, size = 80, color = C.white, align = 'center', alpha = 1, ls = 0, base = 'alphabetic' } = o;
  if (alpha <= 0.001) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.font = font(f, size); ctx.fillStyle = color; ctx.textBaseline = base;
  ctx.letterSpacing = ls + 'px'; ctx.textAlign = align; ctx.fillText(s, x, y); ctx.restore();
}
// tekst odsłaniany maską (wjazd od dołu) – k: 0..1 wejście, out: 0..1 wyjście (w górę)
function mtext(ctx, s, x, y, k, o = {}, out = 0) {
  if (k <= 0 || out >= 1) return;
  const size = o.size || 80;
  const w = tw(ctx, s, o.f || F.X, size, o.ls || 0) + 40;
  const align = o.align || 'center';
  const x0 = align === 'center' ? x - w / 2 : align === 'right' ? x - w + 20 : x - 20;
  ctx.save(); ctx.beginPath(); ctx.rect(x0, y - size * 1.05, w, size * 1.38); ctx.clip();
  const dy = (1 - eo(k)) * size * 1.1 - eio(out) * size * 1.2;
  text(ctx, s, x, y + dy, { ...o, alpha: (o.alpha ?? 1) * clamp(k * 1.6) * (1 - out) });
  ctx.restore();
}
// linia tekstu złożona z kolorowych fragmentów [[tekst,kolor],...]
function rich(ctx, parts, x, y, o = {}) {
  const { f = F.X, size = 80, ls = 0, alpha = 1 } = o;
  const gap = size * 0.24;
  const ws = parts.map(p => tw(ctx, p[0], f, size, ls));
  const total = ws.reduce((a, b) => a + b, 0) + gap * (parts.length - 1);
  let cx = x - total / 2;
  parts.forEach((p, i) => { text(ctx, p[0], cx, y, { f, size, ls, color: p[1], align: 'left', alpha: alpha * (p[2] ?? 1) }); cx += ws[i] + gap; });
}
function chip(ctx, label, x, y, o = {}) {
  const { color = C.orange, size = 30, k = 1, align = 'center', fill = 0.12, f = F.S, ls = 2.5, alpha = 1, textColor } = o;
  if (k <= 0) return;
  const w = tw(ctx, label, f, size, ls) + size * 1.2, h = size * 1.55;
  const x0 = align === 'center' ? x - w / 2 : align === 'right' ? x - w : x;
  ctx.save(); ctx.globalAlpha *= alpha * clamp(k * 1.5);
  const s = lerp(0.85, 1, eo(k)); ctx.translate(x0 + w / 2, y); ctx.scale(s, s); ctx.translate(-(x0 + w / 2), -y);
  rr(ctx, x0, y - h / 2, w, h, 8); ctx.fillStyle = hexA(color, fill); ctx.fill();
  ctx.lineWidth = 2; ctx.strokeStyle = color; ctx.stroke();
  text(ctx, label, x0 + w / 2, y + size * 0.36, { f, size, color: textColor || color, ls });
  ctx.restore();
  return w;
}
function panel(ctx, x, y, w, h, o = {}) {
  const { r = 28, alpha = 1, border = 'rgba(255,255,255,0.09)', fill = 'rgba(20,22,26,0.92)', glow } = o;
  ctx.save(); ctx.globalAlpha *= alpha;
  if (glow) { ctx.shadowColor = glow; ctx.shadowBlur = 50; }
  rr(ctx, x, y, w, h, r); ctx.fillStyle = fill; ctx.fill(); ctx.shadowBlur = 0;
  ctx.lineWidth = 2; ctx.strokeStyle = border; ctx.stroke(); ctx.restore();
}

// ---------- zasoby ----------
const A = { logo: null, bgWarm: null, bgCool: null, glowLogo: null };
function mkCanvas(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; }
function buildBg(tint, cone) {
  const c = mkCanvas(W, H), g = c.getContext('2d');
  const base = g.createLinearGradient(0, 0, 0, H);
  base.addColorStop(0, tint[0]); base.addColorStop(1, tint[1]);
  g.fillStyle = base; g.fillRect(0, 0, W, H);
  // snop światła z góry (stożek, rozmyty)
  g.save(); g.filter = 'blur(46px)';
  const cg = g.createLinearGradient(0, 0, 0, 1500);
  cg.addColorStop(0, cone[0]); cg.addColorStop(0.55, cone[1]); cg.addColorStop(1, 'rgba(0,0,0,0)');
  g.fillStyle = cg; g.beginPath(); g.moveTo(450, -40); g.lineTo(630, -40); g.lineTo(980, 1500); g.lineTo(100, 1500); g.closePath(); g.fill();
  g.restore();
  // winieta
  const v = g.createRadialGradient(W / 2, H * 0.42, 300, W / 2, H * 0.5, 1250);
  v.addColorStop(0, 'rgba(0,0,0,0)'); v.addColorStop(1, 'rgba(0,0,0,0.72)');
  g.fillStyle = v; g.fillRect(0, 0, W, H);
  return c;
}
async function loadAssets(base = '') {
  const faces = [['BCX', 'BarlowCondensed-ExtraBold.ttf'], ['BCB', 'BarlowCondensed-Bold.ttf'], ['BCS', 'BarlowCondensed-SemiBold.ttf'],
    ['BCM', 'BarlowCondensed-Medium.ttf'], ['JBM', 'JetBrainsMono-Medium.ttf']];
  for (const [n, f] of faces) { const ff = new FontFace(n, `url(${base}fonts/${f})`); await ff.load(); document.fonts.add(ff); }
  A.logo = await new Promise((res, rej) => { const i = new Image(); i.onload = () => res(i); i.onerror = rej; i.src = base + 'assets/logo_ilezakm.png'; });
  A.bgWarm = buildBg(['#09090B', '#050506'], ['rgba(255,226,190,0.115)', 'rgba(255,214,170,0.045)']);
  A.bgCool = buildBg(['#021624', '#01070D'], ['rgba(140,225,255,0.12)', 'rgba(90,200,240,0.05)']);
  TIM = window.TIMINGS;
}
let TIM = null;

// ---------- ikony line-art ----------
function icon(ctx, kind, x, y, s, color, lw = 4) {
  ctx.save(); ctx.translate(x, y); ctx.scale(s / 100, s / 100); ctx.strokeStyle = color; ctx.fillStyle = color;
  ctx.lineWidth = lw * 100 / s; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  const L = (...p) => { ctx.beginPath(); ctx.moveTo(p[0], p[1]); for (let i = 2; i < p.length; i += 2) ctx.lineTo(p[i], p[i + 1]); ctx.stroke(); };
  switch (kind) {
    case 'wallet': rr(ctx, -42, -30, 84, 62, 10); ctx.stroke(); rr(ctx, 12, -10, 34, 22, 6); ctx.stroke(); L(-34, -30, 22, -46, 30, -30); break;
    case 'fuel': rr(ctx, -40, -44, 50, 88, 6); ctx.stroke(); rr(ctx, -31, -34, 32, 24, 3); ctx.stroke();
      L(10, -20, 26, -20, 34, -10, 34, 26, 40, 30, 46, 26, 46, -22, 36, -36); L(-48, 44, 18, 44); break;
    case 'wrench': ctx.rotate(-Math.PI / 4); L(0, -14, 0, 46); ctx.beginPath(); ctx.arc(0, -30, 18, Math.PI * 0.35, Math.PI * 2.65); ctx.stroke(); break;
    case 'calendar': rr(ctx, -42, -34, 84, 76, 10); ctx.stroke(); L(-42, -12, 42, -12); L(-20, -46, -20, -26); L(20, -46, 20, -26);
      for (let i = 0; i < 3; i++) for (let j = 0; j < 2; j++) { ctx.beginPath(); ctx.arc(-22 + i * 22, 6 + j * 20, 4, 0, 7); ctx.fill(); } break;
    case 'bell': ctx.beginPath(); ctx.moveTo(-36, 24); ctx.quadraticCurveTo(-28, 14, -28, -6); ctx.arc(0, -6, 28, Math.PI, 0); ctx.quadraticCurveTo(28, 14, 36, 24); ctx.closePath(); ctx.stroke();
      L(-10, 34, 10, 34); L(0, -34, 0, -42); break;
    case 'stopwatch': ctx.beginPath(); ctx.arc(0, 8, 40, 0, 7); ctx.stroke(); L(-10, -44, 10, -44); L(0, -44, 0, -32); L(0, 8, 0, -16); L(30, -26, 38, -34); break;
    case 'clutch': for (const r of [42, 30, 16]) { ctx.beginPath(); ctx.arc(0, 0, r, 0, 7); ctx.stroke(); } break;
    case 'shaft': L(-46, 0, 46, 0); ctx.beginPath(); ctx.arc(-34, 0, 9, 0, 7); ctx.stroke(); ctx.beginPath(); ctx.arc(34, 0, 9, 0, 7); ctx.stroke(); break;
    case 'tire': rr(ctx, -24, -44, 48, 88, 12); ctx.stroke(); for (let i = -30; i <= 30; i += 15) L(-24, i, 0, i + 8, 24, i); break;
    case 'book': L(0, -30, 0, 36); ctx.beginPath(); ctx.moveTo(0, -30); ctx.quadraticCurveTo(-22, -40, -44, -32); ctx.lineTo(-44, 30); ctx.quadraticCurveTo(-22, 22, 0, 36);
      ctx.quadraticCurveTo(22, 22, 44, 30); ctx.lineTo(44, -32); ctx.quadraticCurveTo(22, -40, 0, -30); ctx.stroke(); break;
    case 'check': L(-30, 2, -8, 24, 32, -22); break;
    case 'receipt': ctx.beginPath(); ctx.moveTo(-32, -44); ctx.lineTo(32, -44); ctx.lineTo(32, 44);
      for (let i = 0; i < 4; i++) { ctx.lineTo(24 - i * 16, 36); ctx.lineTo(16 - i * 16, 44); } ctx.closePath(); ctx.stroke(); L(-18, -22, 18, -22); L(-18, -6, 18, -6); L(-18, 10, 6, 10); break;
  }
  ctx.restore();
}

// ---------- obrotomierz ----------
function tach(ctx, cx, cy, r, val, o = {}) {
  const { alpha = 1, needle = C.orange, hold = null, glow = 0 } = o;
  const a0 = Math.PI * 0.75, span = Math.PI * 1.5, ang = v => a0 + span * clamp(v / 8);
  ctx.save(); ctx.globalAlpha *= alpha;
  // tarcza
  const g = ctx.createRadialGradient(cx, cy - r * 0.3, r * 0.1, cx, cy, r * 1.05);
  g.addColorStop(0, '#1B1E23'); g.addColorStop(1, '#0B0C0E');
  ctx.beginPath(); ctx.arc(cx, cy, r, 0, 7); ctx.fillStyle = g; ctx.fill();
  ctx.lineWidth = r * 0.025; ctx.strokeStyle = 'rgba(255,255,255,0.10)'; ctx.stroke();
  // strefa czerwona
  ctx.beginPath(); ctx.arc(cx, cy, r * 0.86, ang(6.5), ang(8)); ctx.lineWidth = r * 0.06; ctx.strokeStyle = C.red; ctx.stroke();
  // strefa "launch" (bez liczb)
  if (hold) { ctx.beginPath(); ctx.arc(cx, cy, r * 0.86, ang(hold[0]), ang(hold[1])); ctx.lineWidth = r * 0.06; ctx.strokeStyle = hexA(C.orange, hold[2] ?? 1); ctx.stroke(); }
  // podziałka
  for (let i = 0; i <= 80; i++) {
    const v = i / 10, a = ang(v), major = i % 10 === 0, half = i % 5 === 0;
    if (!major && !half && r < 200) continue;
    const r1 = r * 0.80, r2 = r * (major ? 0.66 : half ? 0.72 : 0.76);
    ctx.beginPath(); ctx.moveTo(cx + Math.cos(a) * r1, cy + Math.sin(a) * r1); ctx.lineTo(cx + Math.cos(a) * r2, cy + Math.sin(a) * r2);
    ctx.lineWidth = major ? r * 0.022 : r * 0.009; ctx.strokeStyle = v >= 6.5 ? C.red : major ? '#E8EAED' : 'rgba(255,255,255,0.45)'; ctx.stroke();
    if (major) text(ctx, String(i / 10), cx + Math.cos(a) * r * 0.54, cy + Math.sin(a) * r * 0.54 + r * 0.06, { f: F.B, size: r * 0.15, color: v >= 6.5 ? C.red : '#E8EAED' });
  }
  text(ctx, '×1000 OBR/MIN', cx, cy + r * 0.42, { f: F.S, size: r * 0.075, color: C.grey, ls: r * 0.008 });
  // wskazówka
  const a = ang(val);
  ctx.save(); if (glow) { ctx.shadowColor = needle; ctx.shadowBlur = r * 0.12 * glow; }
  ctx.beginPath(); ctx.moveTo(cx - Math.cos(a) * r * 0.12, cy - Math.sin(a) * r * 0.12); ctx.lineTo(cx + Math.cos(a) * r * 0.78, cy + Math.sin(a) * r * 0.78);
  ctx.lineWidth = r * 0.03; ctx.lineCap = 'round'; ctx.strokeStyle = needle; ctx.stroke(); ctx.restore();
  ctx.beginPath(); ctx.arc(cx, cy, r * 0.07, 0, 7); ctx.fillStyle = '#0B0C0E'; ctx.fill(); ctx.lineWidth = r * 0.025; ctx.strokeStyle = needle; ctx.stroke();
  ctx.restore();
}

// ---------- układ napędowy (widok z góry, silnik poprzecznie, napęd na przód) ----------
const DT = {
  body: rrPts(250, 430, 580, 820, 150, 14),
  engine: rrPts(372, 512, 226, 132, 18), gearbox: rrPts(606, 512, 112, 138, 18),
  shaftL: [[628, 664], [300, 664]], shaftR: [[692, 664], [780, 664]],
  wheels: { FL: [262, 664], FR: [818, 664], RL: [262, 1064], RR: [818, 1064] },
  flowMain: [[485, 578], [662, 578], [662, 664]],
  flowL: [[662, 664], [262, 664]], flowR: [[662, 664], [818, 664]],
};
function wheel(ctx, cx, cy, col, alpha, k = 1) {
  ctx.save(); ctx.globalAlpha *= alpha; ctx.strokeStyle = col; ctx.lineWidth = 3;
  poly(ctx, rrPts(cx - 32, cy - 76, 64, 152, 16), k);
  ctx.restore();
}
function drivetrain(ctx, t, st) {
  // st: {k (rysowanie 0..1), tint: kolor podzespołów, tintK, eng (0..1 świecenie silnika), clutchHeat (0..1),
  //      shaftK (0..1 podświetlenie półosi), tireK, flow:{color, speed, dens, alpha}, surge:(0..1 pozycja czoła), wheelsK}
  const k = st.k ?? 1, a = st.alpha ?? 1;
  if (a <= 0) return;
  ctx.save(); ctx.globalAlpha *= a; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  const base = st.tint ? mix('#D9DCE1', st.tint, st.tintK ?? 0.5) : '#D9DCE1';
  // nadwozie
  ctx.strokeStyle = 'rgba(255,255,255,0.22)'; ctx.lineWidth = 3; poly(ctx, DT.body, eo(P(k, 0, 0.55)));
  // szyba przednia / tylna (sugestia kształtu)
  ctx.strokeStyle = 'rgba(255,255,255,0.10)'; poly(ctx, [[300, 790], [540, 760], [780, 790]], eo(P(k, 0.3, 0.7)));
  poly(ctx, [[310, 1160], [540, 1180], [770, 1160]], eo(P(k, 0.3, 0.7)));
  // tylne koła i belka (bez napędu)
  ctx.save(); ctx.setLineDash([10, 12]); ctx.strokeStyle = 'rgba(255,255,255,0.18)'; ctx.lineWidth = 3; poly(ctx, [[296, 1064], [784, 1064]], eo(P(k, 0.4, 0.8))); ctx.restore();
  wheel(ctx, ...DT.wheels.RL, 'rgba(255,255,255,0.30)', 1, eo(P(k, 0.4, 0.85))); wheel(ctx, ...DT.wheels.RR, 'rgba(255,255,255,0.30)', 1, eo(P(k, 0.4, 0.85)));
  // silnik
  const engCol = mix(base, C.orange, st.eng || 0);
  ctx.save();
  if (st.eng) { ctx.shadowColor = C.orange; ctx.shadowBlur = 40 * st.eng; }
  ctx.strokeStyle = engCol; ctx.lineWidth = 4; poly(ctx, DT.engine, eo(P(k, 0.15, 0.6)));
  ctx.restore();
  if (st.eng) { rr(ctx, 372, 512, 226, 132, 18); ctx.fillStyle = hexA(C.orange, 0.10 * st.eng); ctx.fill(); }
  for (let i = 0; i < 4; i++) { ctx.strokeStyle = engCol; ctx.lineWidth = 3; poly(ctx, arcPts(415 + i * 46, 578, 17, 0, Math.PI * 2, 24), eo(P(k, 0.35 + i * 0.05, 0.7 + i * 0.05))); }
  text(ctx, 'SILNIK', 485, 690, { f: F.S, size: 26, color: C.grey, ls: 3, alpha: P(k, 0.7, 1) * (st.labels ?? 1) });
  // skrzynia DSG + 2 sprzęgła
  const heat = st.clutchHeat || 0;
  const hc = heat < 0.5 ? mix(base, C.orange, heat * 2) : mix(C.orange, C.red, (heat - 0.5) * 2);
  ctx.strokeStyle = base; ctx.lineWidth = 4; poly(ctx, DT.gearbox, eo(P(k, 0.25, 0.65)));
  if (heat > 0) { const rg = ctx.createRadialGradient(662, 578, 4, 662, 578, 70); rg.addColorStop(0, hexA(heat > 0.5 ? C.red : C.orange, 0.45 * heat)); rg.addColorStop(1, 'rgba(0,0,0,0)'); ctx.fillStyle = rg; ctx.fillRect(590, 500, 150, 160); }
  ctx.strokeStyle = heat ? hc : base; ctx.lineWidth = 3.2;
  poly(ctx, arcPts(662, 578, 38, -Math.PI / 2, Math.PI * 1.5, 40), eo(P(k, 0.45, 0.8)));
  poly(ctx, arcPts(662, 578, 22, -Math.PI / 2, Math.PI * 1.5, 30), eo(P(k, 0.5, 0.85)));
  if ((st.clutchDetail || 0) > 0) { // płytki sprzęgieł widoczne w zbliżeniu
    ctx.save(); ctx.globalAlpha *= st.clutchDetail; ctx.lineWidth = 1.2;
    for (const r of [26, 30, 34, 42, 46]) { ctx.beginPath(); ctx.arc(662, 578, r, 0, 7); ctx.stroke(); }
    ctx.beginPath(); ctx.arc(662, 578, 8, 0, 7); ctx.stroke(); ctx.restore();
  }
  text(ctx, 'DSG', 662, 638, { f: F.S, size: 20, color: C.grey, ls: 3, alpha: P(k, 0.7, 1) * (st.labels ?? 1) });
  // mechanizm różnicowy
  ctx.strokeStyle = base; ctx.lineWidth = 3; poly(ctx, arcPts(662, 664, 14, 0, Math.PI * 2, 20), eo(P(k, 0.5, 0.8)));
  // półosie
  const sk = st.shaftK || 0, shaftCol = sk ? (sk > 1 ? mix(C.orange, C.red, clamp(sk - 1)) : mix(base, C.orange, sk)) : base;
  const vib = (st.shaftVib || 0) * Math.sin(t * 90) * 1.6;
  ctx.save(); ctx.translate(0, vib);
  if (sk) { ctx.shadowColor = shaftCol; ctx.shadowBlur = 24 * clamp(sk); }
  ctx.strokeStyle = shaftCol; ctx.lineWidth = sk ? lerp(4, 7, clamp(sk)) : 4;
  poly(ctx, DT.shaftL, eo(P(k, 0.55, 0.9))); ctx.strokeStyle = (st.shaftLOnly ? base : shaftCol); poly(ctx, DT.shaftR, eo(P(k, 0.55, 0.9)));
  ctx.restore();
  ctx.lineWidth = 3; ctx.strokeStyle = shaftCol;
  for (const x of [310, 618]) poly(ctx, arcPts(x, 664 + vib, 9, 0, Math.PI * 2, 16), eo(P(k, 0.7, 0.95)));
  ctx.strokeStyle = base; for (const x of [706, 770]) poly(ctx, arcPts(x, 664, 9, 0, Math.PI * 2, 16), eo(P(k, 0.7, 0.95)));
  // koła przednie
  const wk = st.wheelsK || 0, tk = st.tireK || 0;
  const wcol = mix('#D9DCE1', C.orange, Math.max(wk, tk));
  ctx.save(); if (wk) { ctx.shadowColor = C.orange; ctx.shadowBlur = 30 * wk; }
  wheel(ctx, ...DT.wheels.FL, wcol, 1, eo(P(k, 0.45, 0.9))); wheel(ctx, ...DT.wheels.FR, mix('#D9DCE1', C.orange, wk), 1, eo(P(k, 0.45, 0.9)));
  ctx.restore();
  // bieżnik (zużycie)
  if (tk > 0) {
    ctx.save(); ctx.globalAlpha *= clamp(tk * 2); const wear = st.wear || 0; const [cx, cy] = DT.wheels.FL;
    ctx.beginPath(); ctx.roundRect(cx - 30, cy - 74, 60, 148, 14); ctx.clip();
    ctx.strokeStyle = hexA(C.orange, lerp(0.9, 0.35, wear)); ctx.lineWidth = lerp(3, 1.2, wear);
    const scroll = (t * 60) % 22;
    for (let y = cy - 90 + scroll; y < cy + 90; y += 22) { const L = lerp(22, 9, wear); ctx.beginPath(); ctx.moveTo(cx - L, y); ctx.lineTo(cx, y + 9); ctx.lineTo(cx + L, y); ctx.stroke(); }
    ctx.restore();
    // drobinki gumy
    ctx.save(); ctx.globalAlpha *= clamp(wear * 2);
    for (let i = 0; i < 26; i++) {
      const ph = (t * 0.9 + hash(i)) % 1, px = cx - 40 + (hash(i + 9) - 0.5) * 60 - ph * 60, py = cy + 80 + ph * 160;
      ctx.fillStyle = hexA('#B9BEC6', 0.7 * (1 - ph)); ctx.beginPath(); ctx.arc(px, py, 1.6 + hash(i + 3) * 2, 0, 7); ctx.fill();
    }
    ctx.restore();
  }
  // linie ruchu przy kołach
  if (wk > 0) {
    ctx.save(); ctx.globalAlpha *= wk; ctx.strokeStyle = C.orange; ctx.lineWidth = 3;
    for (const [cx] of [DT.wheels.FL, DT.wheels.FR]) for (let i = 0; i < 4; i++) {
      const ph = (t * 2.4 + i * 0.25) % 1, y = 760 + ph * 160, side = cx < 540 ? -1 : 1;
      ctx.globalAlpha = wk * (1 - ph) * a; ctx.beginPath(); ctx.moveTo(cx + side * (44 + i * 6), y); ctx.lineTo(cx + side * (44 + i * 6), y + 40); ctx.stroke();
    }
    ctx.restore();
  }
  // przepływ momentu (cząsteczki)
  const fl = st.flow;
  if (fl && fl.alpha > 0) {
    const paths = [[DT.flowMain, 0], [DT.flowL, 1], [DT.flowR, 1]];
    for (const [pts, stage] of paths) {
      const L = plen(pts), n = Math.max(2, Math.round(L / fl.dens));
      for (let i = 0; i < n; i++) {
        let ph = ((t * fl.speed / L) + i / n + stage * 0.37) % 1;
        if (fl.stopAt != null && stage > 0) continue;
        if (fl.stopAt != null && ph > fl.stopAt) continue;
        const [px, py] = polyAt(pts, ph);
        ctx.fillStyle = hexA(fl.color, fl.alpha * (0.5 + 0.5 * Math.sin(ph * Math.PI)));
        ctx.beginPath(); ctx.arc(px, py, fl.r || 5, 0, 7); ctx.fill();
      }
    }
  }
  // fala "launch"
  if (st.surge != null && st.surge > 0 && st.surge < 1.35) {
    const s = st.surge;
    ctx.save(); ctx.shadowColor = C.orange; ctx.shadowBlur = 30; ctx.lineCap = 'round';
    const seg = (pts, a0, a1) => { const head = clamp((s - a0) / (a1 - a0)), tail = clamp(head - 0.55); if (head <= 0 || tail >= 1) return;
      ctx.strokeStyle = hexA('#FFD08A', 0.95); ctx.lineWidth = 9; poly(ctx, pts, head, tail); };
    seg(DT.flowMain, 0, 0.45); seg(DT.flowL, 0.4, 0.95); seg(DT.flowR, 0.4, 0.75);
    ctx.restore();
  }
  ctx.restore();
}

// ---------- rachunek ----------
const RC = { x: 250, y: 470, w: 580, h: 600 };
function receipt(ctx, t, o) {
  const { k = 1, print = 1, stamp = 0, alpha = 1, out = 0 } = o;
  if (k <= 0 || out >= 1) return;
  const { x, w, h } = RC; const y = RC.y + (1 - eo(k)) * 260 + eio(out) * 140;
  ctx.save(); ctx.globalAlpha *= alpha * clamp(k * 1.4) * (1 - out);
  // kształt z ząbkami na dole
  ctx.beginPath(); ctx.moveTo(x + 18, y); ctx.lineTo(x + w - 18, y); ctx.quadraticCurveTo(x + w, y, x + w, y + 18); ctx.lineTo(x + w, y + h);
  const n = 18; for (let i = 0; i < n; i++) { const xx = x + w - (i + 0.5) * w / n; ctx.lineTo(xx, y + h - 16); ctx.lineTo(x + w - (i + 1) * w / n, y + h); }
  ctx.lineTo(x, y + 18); ctx.quadraticCurveTo(x, y, x + 18, y); ctx.closePath();
  ctx.fillStyle = 'rgba(22,24,29,0.96)'; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = 'rgba(255,255,255,0.12)'; ctx.stroke();
  text(ctx, 'RACHUNEK', x + w / 2, y + 74, { f: F.S, size: 34, color: '#C9CDD3', ls: 10 });
  ctx.fillStyle = 'rgba(255,255,255,0.10)'; ctx.fillRect(x + 40, y + 104, w - 80, 2);
  const rows = [0.62, 0.48, 0.70, 0.40, 0.55];
  rows.forEach((rw, i) => {
    const kk = eo(P(print, i / rows.length, (i + 1) / rows.length)); if (kk <= 0) return;
    const yy = y + 150 + i * 54;
    rr(ctx, x + 40, yy, (w - 220) * rw * kk, 16, 8); ctx.fillStyle = 'rgba(255,255,255,0.16)'; ctx.fill();
    rr(ctx, x + w - 40 - 90 * kk, yy, 90 * kk, 16, 8); ctx.fillStyle = 'rgba(255,255,255,0.10)'; ctx.fill();
  });
  const pk = P(print, 0.85, 1);
  ctx.save(); ctx.globalAlpha *= pk; ctx.setLineDash([8, 8]); ctx.strokeStyle = 'rgba(255,255,255,0.18)'; ctx.lineWidth = 2;
  ctx.beginPath(); ctx.moveTo(x + 40, y + 430); ctx.lineTo(x + w - 40, y + 430); ctx.stroke(); ctx.restore();
  text(ctx, 'RAZEM', x + 40, y + 492, { f: F.B, size: 44, color: C.white, align: 'left', alpha: pk });
  // zamaskowana kwota (nie podajemy cen)
  const blocks = [[0, 26], [40, 26], [70, 26], [100, 26]];
  blocks.forEach(([dx, bw], i) => { rr(ctx, x + w - 250 + dx + (i ? 14 : 0), y + 458, bw, 40, 6); ctx.fillStyle = hexA(stamp > 0 ? C.red : '#FFFFFF', (0.30 + 0.25 * stamp) * pk); ctx.fill(); });
  text(ctx, 'zł', x + w - 40, y + 492, { f: F.B, size: 44, color: stamp > 0 ? C.red : C.white, align: 'right', alpha: pk });
  ctx.restore();
  if (stamp > 0) { // pieczątka
    ctx.save(); const sx = x + w / 2, sy = y + 330; ctx.translate(sx, sy); ctx.rotate(-0.10); const s = lerp(1.35, 1, ex(stamp)); ctx.scale(s, s);
    ctx.globalAlpha *= clamp(stamp * 3) * alpha * (1 - out);
    const label = 'KILKA TYSIĘCY ZŁ', fw = tw(ctx, label, F.X, 70, 2) + 60;
    rr(ctx, -fw / 2, -58, fw, 112, 14); ctx.fillStyle = 'rgba(30,10,12,0.88)'; ctx.fill(); ctx.lineWidth = 5; ctx.strokeStyle = C.red; ctx.stroke();
    text(ctx, label, 0, 26, { f: F.X, size: 70, color: C.red, ls: 2 }); ctx.restore();
  }
}

// ---------- sterownik (chip) ----------
function ecu(ctx, t, cx, cy, s, o = {}) {
  const { k = 1, alpha = 1, rec = true } = o; if (k <= 0 || alpha <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(cx, cy); ctx.scale(s, s); ctx.lineCap = 'round';
  const body = rrPts(-150, -105, 300, 210, 22);
  ctx.fillStyle = hexA('#14171C', 0.95 * clamp(k * 2)); rr(ctx, -150, -105, 300, 210, 22); ctx.fill();
  ctx.strokeStyle = '#D9DCE1'; ctx.lineWidth = 4; poly(ctx, body, eo(P(k, 0, 0.6)));
  ctx.lineWidth = 4; ctx.strokeStyle = 'rgba(217,220,225,0.7)';
  for (let i = 0; i < 6; i++) { const y = -75 + i * 30, kk = eo(P(k, 0.4 + i * 0.05, 0.7 + i * 0.05));
    poly(ctx, [[-150, y], [-182, y]], kk); poly(ctx, [[150, y], [182, y]], kk); }
  rr(ctx, -84, -50, 168, 100, 12); ctx.strokeStyle = hexA('#D9DCE1', 0.35 * P(k, 0.6, 1)); ctx.lineWidth = 2; ctx.stroke();
  text(ctx, 'STEROWNIK', 0, 12, { f: F.MONO, size: 26, color: C.grey, ls: 2, alpha: P(k, 0.6, 1) });
  if (rec) { const bl = 0.55 + 0.45 * Math.sin(t * 6); ctx.beginPath(); ctx.arc(120, -76, 9, 0, 7); ctx.fillStyle = hexA(C.red, bl * P(k, 0.7, 1)); ctx.fill(); }
  ctx.restore();
}
// licznik "bębenkowy"
function odometer(ctx, cx, cy, value, size, o = {}) {
  const { digits = 3, color = C.white, alpha = 1, frame = true } = o;
  const dw = size * 0.78, gap = size * 0.14, total = digits * dw + (digits - 1) * gap;
  ctx.save(); ctx.globalAlpha *= alpha;
  for (let i = 0; i < digits; i++) {
    const x = cx - total / 2 + i * (dw + gap);
    const place = Math.pow(10, digits - 1 - i);
    let v = value / place; const whole = Math.floor(v) % 10;
    let frac = 0; if (i === digits - 1) frac = v - Math.floor(v); else { const lower = value % place; frac = lower > place - 1 ? lower - (place - 1) : 0; }
    if (frame) { rr(ctx, x, cy - size * 0.68, dw, size * 1.2, 12); ctx.fillStyle = '#0C0E11'; ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,0.12)'; ctx.lineWidth = 2; ctx.stroke(); }
    ctx.save(); ctx.beginPath(); ctx.rect(x, cy - size * 0.68, dw, size * 1.2); ctx.clip();
    const yo = eio(frac) * size * 1.2;
    text(ctx, String(whole), x + dw / 2, cy + size * 0.36 - yo, { f: F.MONO, size, color });
    text(ctx, String((whole + 1) % 10), x + dw / 2, cy + size * 0.36 - yo + size * 1.2, { f: F.MONO, size, color });
    ctx.restore();
  }
  // cieniowanie bębna
  const g = ctx.createLinearGradient(0, cy - size * 0.68, 0, cy + size * 0.52);
  g.addColorStop(0, 'rgba(0,0,0,0.55)'); g.addColorStop(0.3, 'rgba(0,0,0,0)'); g.addColorStop(0.7, 'rgba(0,0,0,0)'); g.addColorStop(1, 'rgba(0,0,0,0.55)');
  ctx.fillStyle = g; ctx.fillRect(cx - total / 2, cy - size * 0.68, total, size * 1.2);
  ctx.restore();
}

// ---------- hatchback z boku (generyczny, bez znaków marki) ----------
const HB = (() => {
  const body = [[150, 878], [150, 800], [168, 712], [262, 632], [600, 622], [690, 646], [770, 706], [900, 742], [936, 790], [936, 878]];
  const bottom = [[936, 878], [872, 878], ...arcPts(790, 885, 82, -0.05, -Math.PI + 0.05, 24).map(p => p), [372, 878], ...arcPts(290, 885, 82, -0.05, -Math.PI + 0.05, 24), [150, 878]];
  const win = [[282, 702], [302, 652], [592, 644], [728, 708], [282, 702]];
  const pillar = [[470, 648], [470, 704]];
  const door = [[470, 704], [478, 860]];
  return { body, bottom, win, pillar, door };
})();
function hatch(ctx, t, k, o = {}) {
  const { alpha = 1, x = 0, y = 0, s = 1, spin = 0 } = o; if (k <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(540 + x, 800 + y); ctx.scale(s, s); ctx.translate(-540, -800);
  ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  ctx.strokeStyle = '#E3E6EA'; ctx.lineWidth = 4;
  poly(ctx, [...HB.body, ...HB.bottom.slice(1)], eo(P(k, 0, 0.7)));
  ctx.strokeStyle = 'rgba(227,230,234,0.55)'; ctx.lineWidth = 3;
  poly(ctx, HB.win, eo(P(k, 0.35, 0.85))); poly(ctx, HB.pillar, eo(P(k, 0.6, 0.9))); poly(ctx, HB.door, eo(P(k, 0.6, 0.95)));
  poly(ctx, [[880, 760], [918, 764]], eo(P(k, 0.7, 1))); // reflektor
  for (const cx of [290, 790]) {
    ctx.strokeStyle = '#E3E6EA'; ctx.lineWidth = 4; poly(ctx, arcPts(cx, 885, 64, 0, Math.PI * 2, 40), eo(P(k, 0.45, 0.9)));
    ctx.strokeStyle = 'rgba(227,230,234,0.4)'; ctx.lineWidth = 2; poly(ctx, arcPts(cx, 885, 36, 0, Math.PI * 2, 30), eo(P(k, 0.6, 1)));
    for (let i = 0; i < 5; i++) { const a = spin + i * Math.PI * 2 / 5; ctx.globalAlpha = alpha * P(k, 0.7, 1);
      ctx.beginPath(); ctx.moveTo(cx + Math.cos(a) * 10, 885 + Math.sin(a) * 10); ctx.lineTo(cx + Math.cos(a) * 34, 885 + Math.sin(a) * 34); ctx.stroke(); }
    ctx.globalAlpha = alpha;
  }
  ctx.strokeStyle = 'rgba(255,255,255,0.12)'; ctx.lineWidth = 2; poly(ctx, [[90, 952], [990, 952]], eo(P(k, 0.2, 0.9)));
  ctx.restore();
}

// ---------- napisy (karaoke, jeden styl) ----------
const CAP_Y = 1395, CAP_SIZE = 74;
function captions(ctx, t, hideRanges) {
  if (!TIM) return;
  for (const [a, b] of hideRanges) if (t >= a && t < b) return;
  const ws = TIM.words, gs = TIM.groups;
  let gi = -1;
  for (let i = 0; i < gs.length; i++) { const s = ws[gs[i][0]].s - 0.06; if (t >= s) gi = i; else break; }
  if (gi < 0) return;
  const g = gs[gi], gStart = ws[g[0]].s - 0.06, gEnd = ws[g[g.length - 1]].e;
  const next = gs[gi + 1] ? ws[gs[gi + 1][0]].s - 0.06 : 1e9;
  const endT = Math.min(next, gEnd + 0.45);
  if (t > endT) return;
  const kin = eo(P(t, gStart, gStart + 0.16)), kout = next - endT > 0.01 ? P(t, endT - 0.15, endT) : 0;
  const labels = g.map(i => ws[i].w);
  const size = CAP_SIZE, gap = size * 0.36;
  const widths = labels.map(s => tw(ctx, s, F.B, size));
  const total = widths.reduce((a, b) => a + b, 0) + gap * (labels.length - 1);
  let x = W / 2 - total / 2; const y = CAP_Y + (1 - kin) * 14;
  const acc = captionAccent(t);
  ctx.save(); ctx.globalAlpha *= kin * (1 - kout);
  g.forEach((wi, j) => {
    const w = ws[wi], active = t >= w.s - 0.04 && t < (ws[wi + 1] ? Math.min(ws[wi + 1].s - 0.04, w.e + 0.3) : w.e + 0.3);
    const past = t >= w.s - 0.04;
    if (active) {
      const ka = eo(P(t, w.s - 0.04, w.s + 0.08));
      ctx.save(); ctx.globalAlpha *= ka;
      rr(ctx, x - 12, y - size * 0.86, widths[j] + 24, size * 1.12, 10);
      ctx.fillStyle = hexA(acc, 0.12); ctx.fill(); ctx.lineWidth = 3; ctx.strokeStyle = acc; ctx.stroke(); ctx.restore();
    }
    // cień dla czytelności
    text(ctx, labels[j], x + 2, y + 3, { f: F.B, size, color: '#000000', align: 'left', alpha: 0.5 });
    text(ctx, labels[j], x, y, { f: F.B, size, color: active ? acc : past ? C.white : '#6E737C', align: 'left' });
    x += widths[j] + gap;
  });
  ctx.restore();
}
function captionAccent(t) { return t >= 66.3 ? C.cyan : C.orange; }

// ---------- HOOKI (0 – ~4,6 s) ----------
function hookH3(ctx, t) {
  // obrotomierz: trzymanie obrotów → start
  const jit = (noise1(t * 14) - 0.5) * 0.28 + Math.sin(t * 38) * 0.05;
  let v = 4.0 + jit;
  if (t > 2.12) { const k = P(t, 2.12, 2.45); v = lerp(4.0 + jit, 3.1, eo(k)); }
  if (t > 2.45) { v = lerp(3.1, 6.3, eio(P(t, 2.45, 4.3))) + (noise1(t * 9) - 0.5) * 0.08; }
  const out = eio(P(t, 4.35, 5.0));
  const r = 300 * lerp(1, 0.6, out), cy = lerp(880, 760, out);
  tach(ctx, 540, cy, r, v, { alpha: 1 - out, hold: [3.6, 4.4, t < 2.3 ? 1 : 1 - P(t, 2.3, 2.8)], glow: 1 });
  // nagłówek: widoczny od klatki 0
  const settle = eo(P(t, 0, 0.7)), ho = P(t, 2.12, 2.5);
  ctx.save(); ctx.translate(540, 360); const sc = lerp(1.04, 1, settle); ctx.scale(sc, sc); ctx.translate(-540, -360);
  mtext(ctx, 'LAUNCH CONTROL', 540, 330, 1, { size: 132, color: C.white }, ho);
  const red = P(t, 0.86, 1.1);
  mtext(ctx, 'NISZCZY SKRZYNIĘ?', 540, 470, 1, { size: 118, color: mix(C.orange, C.red, red * 0.0) }, ho);
  ctx.restore();
  // podkreślenie na "niszczy"
  const ul = eo(P(t, 0.86, 1.3)) * (1 - ho);
  if (ul > 0) { ctx.fillStyle = C.red; ctx.fillRect(540 - 330 * ul, 500, 660 * ul, 6); }
}
function hookH1(ctx, t) {
  receipt(ctx, t, { k: 1, print: lerp(0.4, 1, eo(P(t, 0, 0.8))), stamp: 0 });
  const ho = P(t, 2.12, 2.5);
  mtext(ctx, 'KILKA SEKUND', 540, 290, 1, { size: 128, color: C.orange }, ho);
  mtext(ctx, '= TYSIĄCE ZŁOTYCH?', 540, 410, 1, { size: 112, color: C.white }, ho);
  // puls kwoty
  const pk = 0.5 + 0.5 * Math.sin(t * 5);
  ctx.save(); ctx.globalAlpha = 0.5 * pk * (1 - P(t, 3.6, 4.4)); rr(ctx, RC.x + RC.w - 262, RC.y + 448, 230, 60, 10); ctx.strokeStyle = C.red; ctx.lineWidth = 3; ctx.stroke(); ctx.restore();
}
function hookH2(ctx, t) {
  const out = eio(P(t, 4.0, 4.6));
  ctx.save(); ctx.globalAlpha = 1 - out;
  panel(ctx, 160, 600, 760, 470, {});
  text(ctx, 'LICZNIK PROCEDUR STARTOWYCH', 540, 680, { f: F.S, size: 40, color: '#C9CDD3', ls: 3 });
  const val = 1 + Math.max(0, t - 0.15) * 3.2;
  odometer(ctx, 540, 840, val, 150, {});
  chip(ctx, 'PRZYKŁADOWA WIZUALIZACJA', 540, 1010, { color: C.grey, size: 24, fill: 0.06 });
  ctx.restore();
  const ho = P(t, 2.12, 2.5);
  mtext(ctx, 'TWÓJ SAMOCHÓD', 540, 330, 1, { size: 124, color: C.white }, ho);
  mtext(ctx, 'PAMIĘTA KAŻDY START?', 540, 460, 1, { size: 112, color: C.orange }, ho);
}

// ---------- GŁÓWNA OŚ CZASU ----------
function scene(ctx, t, opt) {
  const hook = opt.hook || 'H3';
  // ===== 0–5: HOOK + "kilka sekund świetnej zabawy" =====
  if (t < 7.8) {
    if (t >= 5.2 && hook !== 'H1') { mtext(ctx, 'KILKA SEKUND', 540, 330, 1, { size: 128, color: C.orange }, P(t, 7.2, 7.5)); }
  }
  if (t < 5.2) {
    if (hook === 'H3') hookH3(ctx, t);
    else if (hook === 'H1') hookH1(ctx, t);
    else hookH2(ctx, t);
    if (hook !== 'H1') { // nagłówek "KILKA SEKUND ZABAWY"
      const k = P(t, 2.52, 2.9), o = P(t, 4.6, 4.95);
      mtext(ctx, 'KILKA SEKUND', 540, 330, k, { size: 128, color: C.orange }, 0);
      mtext(ctx, 'ŚWIETNEJ ZABAWY', 540, 455, P(t, 3.18, 3.55), { size: 104, color: C.white }, o);
    }
  }
  // ===== 4.7–7.6: rachunek =====
  if (t >= 4.6 && t < 7.8) {
    const k = hook === 'H1' ? 1 : P(t, 4.7, 5.25);
    receipt(ctx, t, { k, print: hook === 'H1' ? 1 : P(t, 4.95, 5.7), stamp: P(t, 5.68, 6.0), out: P(t, 7.25, 7.75) });
  }
  // ===== 7.4–11.6: auto pamięta każdy start =====
  if (t >= 7.4 && t < 11.9) {
    const out = P(t, 11.35, 11.8);
    ecu(ctx, t, 540, 790 - eio(out) * 60, 1.15, { k: P(t, 7.45, 8.6), alpha: 1 - out });
    // komórki pamięci zapalające się kolejno – każdy start
    const n = 10;
    for (let i = 0; i < n; i++) {
      const on = P(t, 9.98 + i * 0.1, 10.08 + i * 0.1), x = 540 - (n - 1) * 34 + i * 68, y = 1060;
      ctx.save(); ctx.globalAlpha = P(t, 8.2, 8.6) * (1 - out);
      rr(ctx, x - 22, y - 22, 44, 44, 8); ctx.fillStyle = on ? hexA(C.orange, 0.85 * on) : 'rgba(255,255,255,0.05)'; ctx.fill();
      ctx.strokeStyle = on ? C.orange : 'rgba(255,255,255,0.18)'; ctx.lineWidth = 2; ctx.stroke(); ctx.restore();
    }
    text(ctx, 'ZAPIS STARTÓW', 540, 1140, { f: F.S, size: 28, color: C.grey, ls: 5, alpha: P(t, 8.4, 8.8) * (1 - out) });
    mtext(ctx, 'TWÓJ SAMOCHÓD', 540, 330, P(t, 8.62, 9.0), { size: 120, color: C.white }, out);
    mtext(ctx, 'PAMIĘTA KAŻDY START', 540, 455, P(t, 9.46, 9.85), { size: 108, color: C.orange }, out);
  }
  // ===== 11.6–31.8: UKŁAD NAPĘDOWY =====
  if (t >= 11.55 && t < 32.2) driveScenes(ctx, t);
  // ===== 31.8–36.3: bilans =====
  if (t >= 31.6 && t < 36.6) balance(ctx, t);
  // ===== 36.4–38.1: NAJCIEKAWSZE =====
  if (t >= 36.3 && t < 38.2) {
    const o = P(t, 37.75, 38.15);
    mtext(ctx, 'I TERAZ', 540, 700, P(t, 36.42, 36.75), { f: F.S, size: 64, color: C.grey, ls: 12 }, o);
    mtext(ctx, 'NAJCIEKAWSZE', 540, 860, P(t, 36.88, 37.25), { size: 170, color: C.orange }, o);
    const ul = eo(P(t, 37.05, 37.6)) * (1 - o); ctx.fillStyle = C.orange; ctx.fillRect(540 - 300 * ul, 900, 600 * ul, 6);
  }
  // ===== 38.0–45.6: sterownik + diagnostyka =====
  if (t >= 37.95 && t < 45.9) diag(ctx, t);
  // ===== 45.7–50.3: Golf GTI / R =====
  if (t >= 45.6 && t < 50.4) golf(ctx, t);
  // ===== 50.3–61.1: werdykt =====
  if (t >= 50.2 && t < 61.2) verdict(ctx, t);
  // ===== 61.1–66.2: morał =====
  if (t >= 61.0 && t < 66.4) moral(ctx, t);
  // ===== 66.3–88.85: AKT APLIKACJI =====
  if (t >= 66.1) appAct(ctx, t);
}

function driveScenes(ctx, t) {
  // kamera
  const cams = [
    [0, { x: 540, y: 800, s: 1.0 }],
    [22.9, { x: 540, y: 800, s: 1.0 }], [24.8, { x: 540, y: 790, s: 1.06 }],
    [25.66, { x: 540, y: 790, s: 1.06 }], [26.15, { x: 662, y: 590, s: 2.3 }],
    [27.16, { x: 662, y: 590, s: 2.3 }], [27.7, { x: 470, y: 660, s: 1.75 }],
    [29.66, { x: 470, y: 660, s: 1.75 }], [30.2, { x: 262, y: 690, s: 2.3 }],
    [31.1, { x: 262, y: 690, s: 2.3 }], [31.9, { x: 540, y: 800, s: 0.8 }],
  ];
  let cam = cams[0][1];
  for (let i = 0; i < cams.length - 1; i++) {
    const [ta, ca] = cams[i], [tb, cb] = cams[i + 1];
    if (t >= ta && t <= tb) { const k = eio(P(t, ta, tb)); cam = { x: lerp(ca.x, cb.x, k), y: lerp(ca.y, cb.y, k), s: lerp(ca.s, cb.s, k) }; break; }
    if (t > tb) cam = cb;
  }
  const alpha = P(t, 11.6, 11.9) * (1 - P(t, 31.4, 31.95));
  // stan układu
  const st = { k: P(t, 11.64, 13.1), alpha, labels: 1 - P(t, 25.4, 25.8) };
  // normalne ruszanie: błękit
  const blue = P(t, 14.08, 14.6) * (1 - P(t, 17.5, 18.0));
  if (blue > 0) { st.tint = C.blue; st.tintK = 0.55 * blue; }
  st.flow = null;
  if (t > 15.2 && t < 18.2) st.flow = { color: C.blue, speed: 120, dens: 70, alpha: P(t, 15.2, 15.6) * (1 - P(t, 17.5, 18.0)), r: 5 };
  // Launch Control: silnik trzyma obroty
  st.eng = P(t, 18.78, 19.2) * (1 - P(t, 25.4, 25.9)) * (0.75 + 0.25 * Math.sin(t * 22));
  // fala
  if (t > 21.9) st.surge = (t - 21.94) / 0.5;
  if (t > 22.4 && t < 25.6) st.flow = { color: C.orange, speed: 900, dens: 34, alpha: P(t, 22.4, 22.7) * (1 - P(t, 25.2, 25.6)), r: 5.5 };
  st.wheelsK = P(t, 24.86, 25.1) * (1 - P(t, 25.5, 25.9));
  // sprzęgła
  st.clutchDetail = P(t, 25.8, 26.2) * (1 - P(t, 27.2, 27.6));
  st.clutchHeat = P(t, 26.1, 26.9) * (1 - P(t, 27.4, 27.9) * 0.6);
  // półosie
  st.shaftK = P(t, 27.16, 27.5) + P(t, 28.1, 28.6) - P(t, 29.6, 30.0) * 2;
  st.shaftK = clamp(st.shaftK, 0, 2); st.shaftLOnly = true;
  st.shaftVib = P(t, 28.1, 28.4) * (1 - P(t, 29.5, 29.8));
  // opony
  st.tireK = P(t, 29.66, 30.0) * (1 - P(t, 31.2, 31.6));
  st.wear = P(t, 30.1, 31.1);

  ctx.save(); ctx.translate(540, 830); ctx.scale(cam.s, cam.s); ctx.translate(-cam.x, -cam.y);
  drivetrain(ctx, t, st);
  // strzałki skręcania na półosi
  const tor = P(t, 27.5, 27.9) * (1 - P(t, 29.6, 29.9));
  if (tor > 0) {
    ctx.save(); ctx.globalAlpha = tor * alpha; ctx.strokeStyle = st.shaftK > 1 ? C.red : C.orange; ctx.lineWidth = 3; ctx.lineCap = 'round';
    for (const x of [380, 520]) {
      const rot = t * 5;
      ctx.beginPath(); ctx.ellipse(x, 664, 14, 34, 0, rot % (Math.PI * 2), rot % (Math.PI * 2) + Math.PI * 1.4); ctx.stroke();
      const ea = rot % (Math.PI * 2) + Math.PI * 1.4, px = x + Math.cos(ea) * 14, py = 664 + Math.sin(ea) * 34;
      ctx.beginPath(); ctx.arc(px, py, 4, 0, 7); ctx.fillStyle = ctx.strokeStyle; ctx.fill();
    }
    ctx.restore();
  }
  ctx.restore();

  // --- elementy w przestrzeni ekranu ---
  // "POD MASKĄ"
  mtext(ctx, 'POD MASKĄ', 540, 330, P(t, 12.7, 13.05), { size: 130, color: C.white }, P(t, 13.45, 13.75));
  // karta obciążenia (13.7–23.3)
  const cardA = P(t, 13.7, 14.1) * (1 - P(t, 23.05, 23.35));
  if (cardA > 0) loadCard(ctx, t, cardA);
  // OGROMNY MOMENT OBROTOWY
  const mo = P(t, 25.3, 25.6);
  mtext(ctx, 'OGROMNY', 540, 300, P(t, 23.22, 23.5), { size: 140, color: C.orange }, mo);
  mtext(ctx, 'MOMENT OBROTOWY', 540, 410, P(t, 23.88, 24.2), { size: 96, color: C.white }, mo);
  // podpisy podzespołów
  const c1 = P(t, 25.66, 25.95) * (1 - P(t, 27.0, 27.2));
  if (c1 > 0) { chip(ctx, 'SPRZĘGŁA · SKRZYNIA DSG', 540, 300, { k: c1, color: C.orange, size: 36 });
    mtext(ctx, 'NAGRZEWAJĄ SIĘ', 540, 420, P(t, 26.2, 26.5), { size: 96, color: mix(C.orange, C.red, P(t, 26.3, 26.9)) }, P(t, 26.95, 27.2));
    thermo(ctx, t, 930, 520, 520, P(t, 26.1, 26.9), c1); }
  const c2 = P(t, 27.16, 27.45) * (1 - P(t, 29.45, 29.7));
  if (c2 > 0) { chip(ctx, 'PÓŁOSIE', 540, 300, { k: c2, color: C.orange, size: 36 });
    mtext(ctx, 'OGROMNE OBCIĄŻENIE', 540, 420, P(t, 28.1, 28.4), { size: 92, color: C.red }, P(t, 29.4, 29.65)); }
  const c3 = P(t, 29.66, 29.95) * (1 - P(t, 31.3, 31.6));
  if (c3 > 0) { chip(ctx, 'OPONY', 540, 300, { k: c3, color: C.orange, size: 36 });
    mtext(ctx, 'SZYBSZE ZUŻYCIE', 540, 420, P(t, 30.1, 30.4), { size: 96, color: C.white }, P(t, 31.25, 31.55)); }
}
function thermo(ctx, t, x, y, h, k, alpha) {
  ctx.save(); ctx.globalAlpha *= alpha;
  rr(ctx, x - 14, y, 28, h, 14); ctx.fillStyle = 'rgba(255,255,255,0.06)'; ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,0.18)'; ctx.lineWidth = 2; ctx.stroke();
  const g = ctx.createLinearGradient(0, y + h, 0, y); g.addColorStop(0, C.blue); g.addColorStop(0.55, C.orange); g.addColorStop(1, C.red);
  const fh = lerp(0.12, 0.92, eo(k)) * h; rr(ctx, x - 9, y + h - fh - 5, 18, fh, 9); ctx.fillStyle = g; ctx.fill();
  text(ctx, 'TEMP.', x, y + h + 44, { f: F.S, size: 24, color: C.grey, ls: 3 });
  ctx.restore();
}
function loadCard(ctx, t, a) {
  const x = 110, y = 190, w = 860, h = 230;
  panel(ctx, x, y, w, h, { alpha: a, r: 24 });
  ctx.save(); ctx.globalAlpha *= a;
  const lc = P(t, 17.54, 17.8);
  text(ctx, 'OBCIĄŻENIE NAPĘDU', x + 36, y + 56, { f: F.S, size: 32, color: '#C9CDD3', align: 'left', ls: 3 });
  // legenda
  chip(ctx, 'NORMALNE RUSZANIE', x + w - 36, y + 48, { k: P(t, 14.08, 14.4), color: C.blue, size: 26, align: 'right', alpha: 1 - lc });
  if (lc > 0) chip(ctx, 'LAUNCH CONTROL', x + w - 36, y + 48, { k: lc, color: C.orange, size: 26, align: 'right' });
  // osie
  const gx = x + 40, gy = y + h - 34, gw = w - 330, gh = 120;
  ctx.strokeStyle = 'rgba(255,255,255,0.22)'; ctx.lineWidth = 2;
  ctx.beginPath(); ctx.moveTo(gx, gy - gh); ctx.lineTo(gx, gy); ctx.lineTo(gx + gw, gy); ctx.stroke();
  text(ctx, 'CZAS', gx + gw, gy + 26, { f: F.S, size: 20, color: C.dim, align: 'right', ls: 3 });
  // krzywa łagodna
  const bp = []; for (let i = 0; i <= 60; i++) { const u = i / 60; bp.push([gx + u * gw, gy - gh * 0.8 * (u * u * (3 - 2 * u)) * 0.85]); }
  ctx.strokeStyle = C.blue; ctx.lineWidth = 5; ctx.lineCap = 'round'; poly(ctx, bp, eio(P(t, 14.64, 17.0)));
  // krzywa launch
  const op = []; for (let i = 0; i <= 60; i++) { const u = i / 60; op.push([gx + u * gw, gy - gh * (1 - Math.exp(-u * 22))]); }
  ctx.save(); ctx.shadowColor = C.orange; ctx.shadowBlur = 14; ctx.strokeStyle = C.orange; poly(ctx, op, ex(P(t, 21.94, 22.7))); ctx.restore();
  // mini obrotomierz – podwyższone obroty
  const tk = P(t, 18.2, 18.6);
  if (tk > 0) {
    const jit = (noise1(t * 14) - 0.5) * 0.25;
    let v = lerp(0.9, 4.0 + jit, eo(P(t, 18.78, 19.3)));
    if (t > 21.36) v = lerp(4 + jit, 3.2, eo(P(t, 21.36, 21.7))) + 2.6 * eio(P(t, 21.7, 23.0));
    tach(ctx, x + w - 120, y + 152, 64, v, { alpha: tk, hold: [3.6, 4.4, 1] });
  }
  ctx.restore();
}
function balance(ctx, t) {
  const a = P(t, 31.75, 32.1) * (1 - P(t, 36.15, 36.45));
  if (a <= 0) return;
  ctx.save(); ctx.globalAlpha = a;
  const tilt = -0.05 * eo(P(t, 32.0, 32.6)) + 0.21 * eio(P(t, 34.04, 34.8));
  const px = 540, py = 820, L = 380;
  // podstawa
  ctx.strokeStyle = 'rgba(255,255,255,0.35)'; ctx.lineWidth = 4; ctx.lineJoin = 'round';
  ctx.beginPath(); ctx.moveTo(px, py); ctx.lineTo(px - 60, py + 300); ctx.lineTo(px + 60, py + 300); ctx.closePath(); ctx.stroke();
  ctx.save(); ctx.translate(px, py); ctx.rotate(tilt);
  ctx.strokeStyle = '#D9DCE1'; ctx.lineWidth = 6; ctx.lineCap = 'round';
  ctx.beginPath(); ctx.moveTo(-L, 0); ctx.lineTo(L, 0); ctx.stroke();
  ctx.beginPath(); ctx.arc(0, 0, 12, 0, 7); ctx.fillStyle = C.bg; ctx.fill(); ctx.stroke();
  // lewa strona: ty – ułamki sekundy
  ctx.save(); ctx.translate(-L + 70, -80); ctx.rotate(-tilt);
  icon(ctx, 'stopwatch', 0, -14, 150, C.orange, 4);
  ctx.restore();
  // prawa: mechanika
  ctx.save(); ctx.translate(L - 90, -70); ctx.rotate(-tilt);
  const mk = P(t, 34.04, 34.4), pay = P(t, 35.46, 35.8);
  const col = mix('#D9DCE1', C.red, pay);
  icon(ctx, 'clutch', -96, -6, 100, col, 4); icon(ctx, 'shaft', 14, -6, 100, col, 4); icon(ctx, 'tire', 110, -6, 100, col, 4);
  ctx.restore();
  ctx.restore();
  // podpisy (ekran)
  const ly = (side) => py + side * Math.sin(tilt) * L + 120;
  mtext(ctx, 'TY', 540 - L + 70, ly(-1) - 2, P(t, 31.86, 32.2), { size: 56, color: C.grey, f: F.S, ls: 4 });
  mtext(ctx, 'UŁAMKI SEKUNDY', 540 - L + 80, ly(-1) + 64, P(t, 32.56, 32.9), { size: 60, color: C.orange });
  mtext(ctx, 'MECHANIKA', 540 + L - 80, ly(1) - 2, mk, { size: 56, color: C.grey, f: F.S, ls: 4 });
  mtext(ctx, pay > 0 ? 'PŁACI' : '', 540 + L - 80, ly(1) + 70, pay, { size: 76, color: C.red });
  // nagłówek
  mtext(ctx, 'ZYSKUJESZ', 540, 330, P(t, 32.0, 32.35), { size: 110, color: C.white }, P(t, 34.0, 34.25));
  mtext(ctx, 'MECHANIKA PŁACI', 540, 330, P(t, 34.6, 34.95), { size: 110, color: C.red }, P(t, 36.1, 36.4));
  ctx.restore();
}
function diag(ctx, t) {
  const out = P(t, 45.3, 45.8);
  const a = P(t, 38.0, 38.4) * (1 - out);
  if (a <= 0) return;
  ctx.save(); ctx.globalAlpha = a;
  // panel wyrasta z chipu sterownika
  const g = eo(P(t, 38.04, 38.8));
  const x = lerp(370, 130, g), y = lerp(560, 420, g), w = lerp(340, 820, g), h = lerp(240, 470, g);
  panel(ctx, x, y - eio(out) * 40, w, h, { r: 28 });
  ctx.save(); ctx.globalAlpha *= P(t, 38.6, 39.0);
  const yy = y - eio(out) * 40;
  ecu(ctx, t, x + 70, yy + 64, 0.22, { k: 1, rec: true });
  text(ctx, 'STEROWNIK', x + 130, yy + 74, { f: F.MONO, size: 28, color: C.grey, align: 'left', ls: 2, alpha: P(t, 39.12, 39.4) });
  chip(ctx, 'ZAPIS', x + w - 40, yy + 64, { k: P(t, 39.6, 39.9), color: C.red, size: 22, align: 'right' });
  ctx.fillStyle = 'rgba(255,255,255,0.08)'; ctx.fillRect(x + 36, yy + 112, w - 72, 2);
  mtext(ctx, 'LICZNIK PROCEDUR STARTOWYCH', 540, yy + 182, P(t, 41.04, 41.35), { f: F.S, size: 44, color: '#E3E6EA', ls: 3 });
  const val = t < 40.14 ? 0 : (t - 40.14) * 2.6;
  odometer(ctx, 540, yy + 300, val, 120, { alpha: P(t, 40.0, 40.3) });
  chip(ctx, 'PRZYKŁADOWA WIZUALIZACJA', 540, yy + 420, { color: C.grey, size: 22, fill: 0.05, k: P(t, 40.2, 40.5) });
  ctx.restore();
  // diagnostyka: laptop + przesył danych
  const lk = P(t, 42.64, 43.0);
  if (lk > 0) {
    const ly = 1000 - eio(out) * 40;
    ctx.save(); ctx.globalAlpha *= lk;
    ctx.strokeStyle = 'rgba(255,255,255,0.25)'; ctx.lineWidth = 3; ctx.setLineDash([6, 10]); poly(ctx, [[540, yy + h], [540, ly]], eo(lk)); ctx.setLineDash([]);
    for (let i = 0; i < 4; i++) { const ph = (t * 1.6 + i / 4) % 1; ctx.beginPath(); ctx.arc(540, lerp(yy + h, ly, ph), 6, 0, 7); ctx.fillStyle = hexA(C.orange, Math.sin(ph * Math.PI) * P(t, 43.3, 43.5) * (1 - P(t, 44.9, 45.1))); ctx.fill(); }
    // laptop
    rr(ctx, 390, ly, 300, 180, 14); ctx.fillStyle = '#101216'; ctx.fill(); ctx.strokeStyle = '#D9DCE1'; ctx.lineWidth = 4; ctx.stroke();
    ctx.beginPath(); ctx.moveTo(350, ly + 196); ctx.lineTo(730, ly + 196); ctx.lineTo(710, ly + 180); ctx.lineTo(370, ly + 180); ctx.closePath(); ctx.stroke();
    text(ctx, 'DIAGNOSTYKA', 540, ly + 60, { f: F.S, size: 30, color: '#C9CDD3', ls: 4 });
    const pk = eio(P(t, 43.3, 44.9));
    rr(ctx, 430, ly + 92, 220, 16, 8); ctx.fillStyle = 'rgba(255,255,255,0.08)'; ctx.fill();
    rr(ctx, 430, ly + 92, 220 * pk, 16, 8); ctx.fillStyle = C.orange; ctx.fill();
    if (t > 44.9) icon(ctx, 'check', 540, ly + 140, 40, C.orange, 4);
    else text(ctx, 'ODCZYT…', 540, ly + 150, { f: F.MONO, size: 22, color: C.grey });
    ctx.restore();
  }
  ctx.restore();
}
function golf(ctx, t) {
  const a = P(t, 45.7, 46.0) * (1 - P(t, 50.0, 50.35));
  if (a <= 0) return;
  ctx.save(); ctx.globalAlpha = a;
  const sh = eio(P(t, 48.48, 49.0));
  hatch(ctx, t, P(t, 45.76, 46.9), { x: lerp(0, -230, sh), y: lerp(0, -60, sh), s: lerp(1, 0.55, sh), spin: t * 0.6 });
  const ck = 1 - sh;
  chip(ctx, 'GOLF GTI', 400, 1080, { k: P(t, 47.04, 47.3), color: C.orange, size: 44, alpha: ck });
  chip(ctx, 'GOLF R', 690, 1080, { k: P(t, 47.7, 47.95), color: C.blue, size: 44, alpha: ck });
  text(ctx, '* wersje wyposażone w Launch Control', 540, 1170, { f: F.M, size: 32, color: C.grey, alpha: P(t, 47.9, 48.2) * ck });
  mtext(ctx, 'KUPUJESZ UŻYWANE?', 540, 360, P(t, 45.9, 46.3), { size: 116, color: C.white }, P(t, 48.4, 48.7));
  // sprawdź licznik
  const ck2 = P(t, 48.6, 49.0);
  if (ck2 > 0) {
    panel(ctx, 600, 640, 360, 300, { alpha: ck2 });
    ctx.save(); ctx.globalAlpha *= ck2;
    text(ctx, 'LICZNIK STARTÓW', 780, 700, { f: F.S, size: 30, color: '#C9CDD3', ls: 3 });
    odometer(ctx, 780, 800, 12 + (t - 48.6) * 2.6, 70);
    const vk = P(t, 49.5, 49.8);
    if (vk > 0) { ctx.beginPath(); ctx.arc(780, 890, 30 * eo(vk), 0, 7); ctx.fillStyle = hexA(C.orange, 0.18); ctx.fill(); ctx.strokeStyle = C.orange; ctx.lineWidth = 3; ctx.stroke(); icon(ctx, 'check', 780, 892, 34 * eo(vk), C.orange, 4); }
    ctx.restore();
    mtext(ctx, 'SPRAWDŹ PRZED ZAKUPEM', 540, 360, P(t, 48.84, 49.2), { size: 100, color: C.orange }, P(t, 50.0, 50.3));
  }
  ctx.restore();
}
function verdict(ctx, t) {
  const a = P(t, 50.3, 50.6) * (1 - P(t, 60.9, 61.2));
  if (a <= 0) return;
  ctx.save(); ctx.globalAlpha = a;
  mtext(ctx, 'CZY LAUNCH CONTROL', 540, 290, P(t, 50.3, 50.6), { f: F.S, size: 60, color: C.grey, ls: 6 }, 0);
  mtext(ctx, 'JEST SZKODLIWY?', 540, 420, P(t, 51.14, 51.5), { size: 124, color: C.white }, 0);
  // suwak
  const x0 = 170, x1 = 910, y = 700;
  const g = ctx.createLinearGradient(x0, 0, x1, 0); g.addColorStop(0, C.blue); g.addColorStop(0.5, C.orange); g.addColorStop(1, C.red);
  const sk = eo(P(t, 50.5, 51.2));
  rr(ctx, x0, y - 7, (x1 - x0) * sk, 14, 7); ctx.fillStyle = g; ctx.fill();
  text(ctx, 'NORMALNE ZUŻYCIE', x0, y + 66, { f: F.S, size: 30, color: C.blue, align: 'left', ls: 3, alpha: sk });
  text(ctx, 'PRZYSPIESZONE ZUŻYCIE', x1, y + 66, { f: F.S, size: 30, color: C.red, align: 'right', ls: 3, alpha: sk });
  let pos = 0.5 + Math.sin(t * 3.2) * 0.04 * (1 - P(t, 52.68, 53.0));
  pos = lerp(pos, 0.12, eio(P(t, 52.68, 53.4)));
  pos = lerp(pos, 0.9, eio(P(t, 57.12, 58.2)));
  const kx = lerp(x0, x1, pos), kc = pos < 0.4 ? C.blue : pos > 0.65 ? C.red : C.orange;
  ctx.beginPath(); ctx.arc(kx, y, 30 * sk, 0, 7); ctx.fillStyle = '#0B0C0E'; ctx.fill(); ctx.lineWidth = 6; ctx.strokeStyle = kc; ctx.stroke();
  ctx.beginPath(); ctx.arc(kx, y, 10 * sk, 0, 7); ctx.fillStyle = kc; ctx.fill();
  // sporadycznie
  const s1 = 1 - P(t, 56.4, 56.7);
  chip(ctx, 'SPORADYCZNIE', 540, 880, { k: P(t, 52.68, 53.0), color: C.blue, size: 40, alpha: s1 });
  if (P(t, 53.74, 54.0) > 0) {
    ctx.save(); ctx.globalAlpha *= s1 * P(t, 53.74, 54.0);
    icon(ctx, 'book', 340, 990, 60, C.blue, 4);
    text(ctx, 'ZGODNIE Z INSTRUKCJĄ', 390, 1006, { f: F.B, size: 52, color: C.white, align: 'left' });
    ctx.restore();
  }
  mtext(ctx, 'NIE MUSI OZNACZAĆ AWARII', 540, 1150, P(t, 54.94, 55.3), { size: 70, color: C.blue }, P(t, 56.4, 56.7));
  // częste, agresywne
  const s2 = P(t, 57.12, 57.4);
  chip(ctx, 'CZĘSTE', 330, 880, { k: s2, color: C.red, size: 40 });
  chip(ctx, 'AGRESYWNE STARTY', 630, 880, { k: P(t, 57.78, 58.05), color: C.red, size: 40 });
  const s3 = P(t, 59.52, 59.85);
  if (s3 > 0) {
    const items = [['clutch', 'SPRZĘGŁA'], ['shaft', 'PÓŁOSIE'], ['tire', 'OPONY']];
    items.forEach(([ic, lb], i) => {
      const cx = 300 + i * 240, kk = P(t, 59.52 + i * 0.12, 59.85 + i * 0.12);
      ctx.save(); ctx.globalAlpha *= kk;
      icon(ctx, ic, cx, 1010, 80, C.red, 4);
      text(ctx, lb, cx, 1098, { f: F.S, size: 28, color: '#C9CDD3', ls: 3 });
      rr(ctx, cx - 70, 1120, 140, 10, 5); ctx.fillStyle = 'rgba(255,255,255,0.08)'; ctx.fill();
      rr(ctx, cx - 70, 1120, 140 * lerp(0.2, 0.92, eio(P(t, 59.9, 60.8))), 10, 5); ctx.fillStyle = C.red; ctx.fill();
      ctx.restore();
    });
  }
  ctx.restore();
}
function moral(ctx, t) {
  const o = P(t, 65.95, 66.35);
  mtext(ctx, 'PAMIĘTAJ', 540, 470, P(t, 61.18, 61.5), { f: F.S, size: 56, color: C.grey, ls: 14 }, o);
  mtext(ctx, 'KILKA SEKUND', 540, 660, P(t, 62.04, 62.4), { size: 150, color: C.orange }, o);
  mtext(ctx, 'ADRENALINY', 540, 770, P(t, 62.74, 63.1), { size: 96, color: C.white }, o);
  const eq = P(t, 63.78, 64.1) * (1 - o);
  if (eq > 0) { ctx.fillStyle = hexA('#FFFFFF', 0.55 * eq); const w = 70 * eo(eq); ctx.fillRect(540 - w, 845, w * 2, 8); ctx.fillRect(540 - w, 873, w * 2, 8); }
  ctx.save();
  const hk = P(t, 64.32, 64.6); const s = lerp(1.12, 1, ex(hk)); ctx.translate(540, 1000); ctx.scale(s, s); ctx.translate(-540, -1000);
  mtext(ctx, 'TYSIĄCE ZŁOTYCH', 540, 1030, hk, { size: 140, color: C.red }, o);
  ctx.restore();
  mtext(ctx, 'WYDATKÓW', 540, 1140, P(t, 65.34, 65.6), { size: 96, color: C.white }, o);
}
// ---------- AKT APLIKACJI ----------
function logoImg(ctx, cx, cy, size, o = {}) {
  const { alpha = 1, rot = 0, radius = 0.2, sweep = -1 } = o; if (alpha <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(cx, cy); ctx.rotate(rot);
  ctx.shadowColor = 'rgba(44,198,238,0.45)'; ctx.shadowBlur = size * 0.16;
  rr(ctx, -size / 2, -size / 2, size, size, size * radius); ctx.fillStyle = '#04121C'; ctx.fill(); ctx.shadowBlur = 0;
  ctx.save(); rr(ctx, -size / 2, -size / 2, size, size, size * radius); ctx.clip();
  // logo ma własną ramkę – lekko powiększamy, by ramka wypełniała kartę
  const z = size * 1.0; ctx.drawImage(A.logo, -z / 2, -z / 2, z, z);
  if (sweep > 0 && sweep < 1) { const sx = lerp(-size, size, sweep); const g = ctx.createLinearGradient(sx - size * 0.3, 0, sx + size * 0.3, 0);
    g.addColorStop(0, 'rgba(255,255,255,0)'); g.addColorStop(0.5, 'rgba(255,255,255,0.22)'); g.addColorStop(1, 'rgba(255,255,255,0)');
    ctx.rotate(0.35); ctx.fillStyle = g; ctx.fillRect(-size, -size, size * 2, size * 2); }
  ctx.restore(); ctx.restore();
}
function appAct(ctx, t) {
  // 66.3–69.9: ile naprawdę kosztuje cię twój samochód
  const o1 = P(t, 69.6, 70.0);
  mtext(ctx, 'SPRAWDŹ', 540, 300, P(t, 66.32, 66.7), { f: F.S, size: 56, color: C.cyan, ls: 14 }, o1);
  mtext(ctx, 'ILE NAPRAWDĘ', 540, 430, P(t, 67.36, 67.7), { size: 128, color: C.white }, o1);
  mtext(ctx, 'KOSZTUJE CIĘ', 540, 545, P(t, 68.2, 68.5), { size: 112, color: C.white }, o1);
  mtext(ctx, 'TWÓJ SAMOCHÓD?', 540, 660, P(t, 68.78, 69.1), { size: 112, color: C.cyan }, o1);
  const gk = P(t, 66.5, 67.2) * (1 - o1);
  if (gk > 0) { // licznik zł/km – nawiązanie do łuku z logo
    ctx.save(); ctx.globalAlpha = gk; const cx = 540, cy = 1010, r = 190;
    const segs = [[C.green, 0], ['#B5D33A', 1], [C.yellow, 2], [C.orange, 3]];
    segs.forEach(([c, i]) => { const a0 = Math.PI * (1.0 + i * 0.25) + 0.03, a1 = Math.PI * (1.0 + (i + 1) * 0.25) - 0.03; ctx.strokeStyle = c; ctx.lineWidth = 22; ctx.lineCap = 'butt'; poly(ctx, arcPts(cx, cy, r, a0, a1, 20), eo(P(t, 66.5 + i * 0.15, 67.0 + i * 0.15))); });
    const na = Math.PI * (1.0 + 0.5 + Math.sin(t * 2.2) * 0.35);
    ctx.strokeStyle = C.white; ctx.lineWidth = 6; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(cx, cy); ctx.lineTo(cx + Math.cos(na) * r * 0.72, cy + Math.sin(na) * r * 0.72); ctx.stroke();
    ctx.beginPath(); ctx.arc(cx, cy, 12, 0, 7); ctx.fillStyle = C.white; ctx.fill();
    text(ctx, '? zł / km', cx, cy + 92, { f: F.X, size: 72, color: C.white });
    ctx.restore();
  }
  // 69.86–73.3: logo + darmowa aplikacja
  const lin = P(t, 69.86, 70.6), lsh = eio(P(t, 72.95, 73.5)), lout = P(t, 82.0, 82.45);
  if (lin > 0 && lout < 1) {
    const size = lerp(440, 190, lsh), cy = lerp(640, 330, lsh) + (1 - eo(lin)) * 80;
    logoImg(ctx, 540, cy, size * lerp(0.86, 1, eo(lin)), { alpha: clamp(lin * 1.6) * (1 - lout), rot: lerp(-0.07, 0, eo(lin)), sweep: P(t, 70.6, 71.5) });
    const ck = 1 - lsh;
    chip(ctx, 'DARMOWA APLIKACJA', 540, 960, { k: P(t, 70.3, 70.6), color: C.cyan, size: 40, alpha: ck });
    mtext(ctx, 'Ile Za Kilometr', 540, 1090, P(t, 71.92, 72.3), { size: 96, color: C.white, f: F.X }, P(t, 72.95, 73.3));
  }
  // 73.4–82.2: funkcje
  const fa = 1 - P(t, 82.0, 82.4);
  if (t > 73.3 && fa > 0) {
    const feats = [['wallet', 'KONTROLA WYDATKÓW', 73.40], ['fuel', 'MONITOROWANIE SPALANIA', 74.56], ['wrench', 'HISTORIA NAPRAW', 75.84],
      ['calendar', 'MIESIĘCZNY BUDŻET', 77.14], ['bell', 'PRZYPOMNIENIA', 78.58]];
    feats.forEach(([ic, lb, ts], i) => {
      const k = P(t, ts - 0.05, ts + 0.3); if (k <= 0) return;
      const y = 490 + i * 132, next = feats[i + 1] ? feats[i + 1][2] : 99, active = t < next - 0.05;
      ctx.save(); ctx.globalAlpha = fa * clamp(k * 1.5); ctx.translate((1 - eo(k)) * 60, 0);
      panel(ctx, 140, y, 800, 112, { r: 22, border: active ? C.cyan : 'rgba(255,255,255,0.10)', fill: active ? 'rgba(10,40,56,0.92)' : 'rgba(14,26,34,0.85)' });
      let ring = 0; if (ic === 'bell') ring = Math.sin(t * 28) * 0.25 * (1 - P(t, 78.6, 79.2));
      ctx.save(); ctx.translate(206, y + 56); ctx.rotate(ring); icon(ctx, ic, 0, 0, 50, active ? C.cyan : '#9FB3BF', 4); ctx.restore();
      text(ctx, lb, 260, y + 74, { f: F.B, size: 50, color: active ? C.white : '#B7C3CA', align: 'left' });
      if (ic === 'bell') { [['PRZEGLĄD', 79.76], ['OC', 80.54], ['OLEJ', 81.28]].reduce((x, [l, tt]) => {
        const w = chip(ctx, l, x, y + 56, { k: P(t, tt, tt + 0.25), color: C.yellow, size: 27, align: 'left' }) || tw(ctx, l, F.S, 27, 2.5) + 32; return x + w + 10; }, 620); }
      ctx.restore();
    });
  }
  // 82.24–88.85: profil – zaobserwuj
  const pk = P(t, 82.24, 82.8);
  if (pk > 0) {
    ctx.save(); ctx.globalAlpha = clamp(pk * 1.5); ctx.translate(0, (1 - eo(pk)) * 80);
    panel(ctx, 170, 470, 740, 640, { r: 44, fill: 'rgba(8,28,40,0.94)', border: 'rgba(44,198,238,0.35)' });
    logoImg(ctx, 540, 640, 230, { radius: 0.5 });
    text(ctx, 'IleZaKm', 540, 860, { f: F.X, size: 92, color: C.white });
    text(ctx, 'Motoryzacyjne ciekawostki i porady', 540, 920, { f: F.M, size: 38, color: '#9FB3BF' });
    const tap = P(t, 82.95, 83.25), on = t >= 83.1;
    const bx = 290, by = 975, bw = 500, bh = 92;
    rr(ctx, bx, by, bw, bh, 46);
    if (!on) { ctx.fillStyle = C.cyan; ctx.fill(); text(ctx, 'OBSERWUJ', 540, by + 62, { f: F.X, size: 50, color: '#03141D', ls: 3 }); }
    else { ctx.fillStyle = 'rgba(44,198,238,0.10)'; ctx.fill(); ctx.lineWidth = 3; ctx.strokeStyle = C.cyan; ctx.stroke();
      text(ctx, 'OBSERWUJESZ', 510, by + 62, { f: F.X, size: 50, color: C.cyan, ls: 3 }); icon(ctx, 'check', 700, by + 46, 30, C.cyan, 4); }
    if (tap > 0 && tap < 1) { ctx.beginPath(); ctx.arc(640, by + 46, 20 + 70 * eo(tap), 0, 7); ctx.strokeStyle = hexA('#FFFFFF', 0.6 * (1 - tap)); ctx.lineWidth = 4; ctx.stroke(); }
    ctx.restore();
    mtext(ctx, 'PO WIĘCEJ CIEKAWOSTEK', 540, 330, P(t, 84.54, 84.9), { size: 96, color: C.white }, 0);
  }
}

// ---------- tło, pasek postępu, kompozycja ----------
function background(ctx, t) {
  ctx.drawImage(A.bgWarm, 0, 0);
  const cool = eio(P(t, 66.0, 67.0));
  if (cool > 0) { ctx.save(); ctx.globalAlpha = cool; ctx.drawImage(A.bgCool, 0, 0); ctx.restore(); }
  // akcent "najciekawsze": jaśniejszy snop
  const b = P(t, 36.4, 36.9) * (1 - P(t, 37.8, 38.3));
  if (b > 0) { ctx.save(); ctx.globalAlpha = 0.6 * b; ctx.globalCompositeOperation = 'lighter'; ctx.drawImage(A.bgWarm, 0, 0); ctx.restore(); }
}
function progress(ctx, t, dur) {
  const col = mix(C.orange, C.cyan, eio(P(t, 66.0, 67.0)));
  ctx.fillStyle = 'rgba(255,255,255,0.08)'; ctx.fillRect(80, 148, 920, 3);
  ctx.fillStyle = col; ctx.fillRect(80, 148, 920 * clamp(t / dur), 3);
}
// Zakresy, w których typografia sceny sama jest napisem (brak podwójnych napisów)
const CAP_HIDE = [[0, 2.45], [36.3, 38.0], [61.1, 66.25], [66.25, 69.82]];
const DUR = 88.85;
function renderFrame(ctx, t, opt = {}) {
  ctx.save();
  background(ctx, t);
  if (opt.cover) { // okładka: kompozycja przesunięta do środka kadru + sygnatura marki
    ctx.save(); ctx.translate(540, 960); ctx.scale(1.08, 1.08); ctx.translate(-540, -760);
    scene(ctx, t, opt); ctx.restore();
    logoImg(ctx, 470, 1610, 110, { radius: 0.22 });
    text(ctx, 'IleZaKm', 540, 1634, { f: F.X, size: 64, color: C.white, align: 'left' });
    ctx.restore(); return;
  }
  scene(ctx, t, opt);
  if (opt.captions !== false) captions(ctx, t, CAP_HIDE);
  if (!opt.noProgress) progress(ctx, t, DUR);
  ctx.restore();
}
window.FILM = { W, H, DUR, loadAssets, renderFrame };
