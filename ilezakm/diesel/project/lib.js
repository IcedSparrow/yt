// Wspólna biblioteka IleZaKm (helpery, typografia, ikony, tło) — przeniesiona z projektu Launch Control.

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
