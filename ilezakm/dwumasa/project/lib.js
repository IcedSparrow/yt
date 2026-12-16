// IleZaKm – „Stuka Ci dwumasa?” · biblioteka: branding, easing, typografia, karty, ikony.
const W = 1080, H = 1920;
const C = {
  bg: '#0E0F12', card: '#1A1D23', line: '#2A2E36', orange: '#FF6A1A', green: '#2ED3A0', red: '#FF3B3B',
  white: '#F5F5F7', mute: '#8A8F98', dim: '#4C515B', steel: '#9AA0A8',
};
// czcionki: 'rodzina|grubość'
const F = { H: 'MONT|800', HB: 'MONT|700', CAP: 'INTER|600', IB: 'INTER|700', IM: 'INTER|500', M: 'JBM|500' };
const font = (f, s) => { const [n, w] = f.split('|'); return `${w} ${s}px ${n}`; };

// ---------- matematyka / easing ----------
const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
const P = (t, a, b) => clamp((t - a) / (b - a));
const eo = x => 1 - Math.pow(1 - x, 3);
const eio = x => (x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2);
const es = x => x * x * (3 - 2 * x);
const lerp = (a, b, k) => a + (b - a) * k;
const vis = (t, a, b, fi = 0.35, fo = 0.3) => eo(P(t, a, a + fi)) * (1 - eio(P(t, b - fo, b)));
const hash = n => { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); };
const noise1 = x => { const i = Math.floor(x), f = x - i, u = f * f * (3 - 2 * f); return lerp(hash(i), hash(i + 1), u); };
function hexA(hex, a) { const n = parseInt(hex.slice(1), 16); return `rgba(${n >> 16},${(n >> 8) & 255},${n & 255},${a})`; }
function mix(h1, h2, k) {
  const a = parseInt(h1.slice(1), 16), b = parseInt(h2.slice(1), 16);
  const r = Math.round(lerp(a >> 16, b >> 16, k)), g = Math.round(lerp((a >> 8) & 255, (b >> 8) & 255, k)), bl = Math.round(lerp(a & 255, b & 255, k));
  return '#' + ((1 << 24) | (r << 16) | (g << 8) | bl).toString(16).slice(1);
}

// ---------- ścieżki (rysowanie linii w czasie) ----------
function plen(p) { let L = 0; for (let i = 1; i < p.length; i++) L += Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]); return L; }
function polyAt(p, k) {
  const L = plen(p) * clamp(k); let acc = 0;
  for (let i = 1; i < p.length; i++) { const d = Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]);
    if (acc + d >= L) { const f = d ? (L - acc) / d : 0; return [lerp(p[i - 1][0], p[i][0], f), lerp(p[i - 1][1], p[i][1], f)]; } acc += d; }
  return p[p.length - 1];
}
function poly(ctx, p, k = 1, k0 = 0) {
  if (k <= k0) return; const L = plen(p), a = L * k0, b = L * clamp(k); ctx.beginPath(); let acc = 0, st = false;
  for (let i = 1; i < p.length; i++) { const p0 = p[i - 1], p1 = p[i], d = Math.hypot(p1[0] - p0[0], p1[1] - p0[1]), s = acc, e = acc + d; acc = e;
    if (e < a || d === 0) continue; if (s > b) break; const f0 = clamp((a - s) / d), f1 = clamp((b - s) / d);
    if (!st) { ctx.moveTo(lerp(p0[0], p1[0], f0), lerp(p0[1], p1[1], f0)); st = true; } ctx.lineTo(lerp(p0[0], p1[0], f1), lerp(p0[1], p1[1], f1)); }
  ctx.stroke();
}
function arcPts(cx, cy, r, a0, a1, n = 64) { const o = []; for (let i = 0; i <= n; i++) { const a = lerp(a0, a1, i / n); o.push([cx + Math.cos(a) * r, cy + Math.sin(a) * r]); } return o; }
function rr(ctx, x, y, w, h, r) { ctx.beginPath(); ctx.roundRect(x, y, w, h, r); }
function rrPts(x, y, w, h, r, n = 8) {
  const o = [], c = (cx, cy, a0) => { for (let i = 0; i <= n; i++) { const a = a0 + Math.PI / 2 * i / n; o.push([cx + Math.cos(a) * r, cy + Math.sin(a) * r]); } };
  o.push([x + r, y]); c(x + w - r, y + r, -Math.PI / 2); c(x + w - r, y + h - r, 0); c(x + r, y + h - r, Math.PI / 2); c(x + r, y + r, Math.PI); o.push([x + r, y]); return o;
}

// ---------- typografia ----------
function tw(ctx, s, f, size, ls = 0) { ctx.font = font(f, size); ctx.letterSpacing = '0px'; return ctx.measureText(s).width + ls * Math.max(0, [...s].length - 1); }
function text(ctx, s, x, y, o = {}) {
  const { f = F.H, size = 80, color = C.white, align = 'left', alpha = 1, ls = 0 } = o; if (alpha <= 0.002) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.font = font(f, size); ctx.fillStyle = color; ctx.textBaseline = 'alphabetic';
  ctx.letterSpacing = ls + 'px'; ctx.textAlign = align; ctx.fillText(s, x, y); ctx.restore();
}
// fragmenty kolorowe w jednej linii: parts = [[tekst, kolor], ...]
function richW(ctx, parts, f, size) { const gap = size * 0.26; return parts.reduce((a, p) => a + tw(ctx, p[0], f, size), 0) + gap * (parts.length - 1); }
function rich(ctx, parts, x, y, o = {}) {
  const { f = F.H, size = 80, align = 'left', alpha = 1 } = o, gap = size * 0.26, tot = richW(ctx, parts, f, size);
  let cx = align === 'center' ? x - tot / 2 : align === 'right' ? x - tot : x;
  for (const p of parts) { text(ctx, p[0], cx, y, { f, size, color: p[1], alpha }); cx += tw(ctx, p[0], f, size) + gap; }
}
// maska: wjazd od dołu (k) / wyjazd w górę (out)
function mask(ctx, x, y, w, h, k, out, fn) {
  if (k <= 0 || out >= 1) return; ctx.save(); ctx.beginPath(); ctx.rect(x, y, w, h); ctx.clip();
  ctx.translate(0, (1 - eo(k)) * h * 0.9 - eio(out) * h * 0.9); ctx.globalAlpha *= clamp(k * 1.5) * (1 - out); fn(); ctx.restore();
}

// ---------- karty, pigułki ----------
function card(ctx, x, y, w, h, o = {}) {
  const { r = 24, alpha = 1, fill = C.card, border = C.line, shadow = true, bw = 1.5 } = o; if (alpha <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha;
  if (shadow) { ctx.shadowColor = 'rgba(0,0,0,0.55)'; ctx.shadowBlur = 60; ctx.shadowOffsetY = 26; }
  rr(ctx, x, y, w, h, r); ctx.fillStyle = fill; ctx.fill(); ctx.shadowColor = 'transparent';
  // subtelny połysk górnej krawędzi
  const g = ctx.createLinearGradient(0, y, 0, y + h); g.addColorStop(0, 'rgba(255,255,255,0.035)'); g.addColorStop(0.4, 'rgba(255,255,255,0)');
  ctx.fillStyle = g; ctx.fill(); ctx.lineWidth = bw; ctx.strokeStyle = border; ctx.stroke(); ctx.restore();
}
function pill(ctx, label, x, y, o = {}) {
  const { color = C.orange, size = 28, k = 1, align = 'center', f = F.IB, ls = 1.5, alpha = 1, solid = false, icon: ic = null } = o; if (k <= 0) return 0;
  const icw = ic ? size * 1.15 : 0, w = tw(ctx, label, f, size, ls) + size * 1.4 + icw, h = size * 1.9;
  const x0 = align === 'center' ? x - w / 2 : align === 'right' ? x - w : x;
  ctx.save(); ctx.globalAlpha *= alpha * clamp(k * 1.6); const s = lerp(0.92, 1, eo(k)); ctx.translate(x0 + w / 2, y); ctx.scale(s, s); ctx.translate(-(x0 + w / 2), -y);
  rr(ctx, x0, y - h / 2, w, h, h / 2); ctx.fillStyle = solid ? color : hexA(color, 0.12); ctx.fill(); ctx.lineWidth = 1.5; ctx.strokeStyle = hexA(color, solid ? 1 : 0.75); ctx.stroke();
  if (ic) glyph(ctx, ic, x0 + size * 0.7 + icw * 0.35, y, size * 0.95, solid ? C.bg : color, 3);
  text(ctx, label, x0 + size * 0.7 + icw, y + size * 0.36, { f, size, color: solid ? C.bg : color, ls });
  ctx.restore(); return w;
}
function kicker(ctx, s, x, y, o = {}) { text(ctx, s, x, y, { f: F.M, size: o.size || 22, color: o.color || C.orange, ls: o.ls ?? 5, alpha: o.alpha ?? 1 }); }

// ---------- ikony line-art ----------
function glyph(ctx, kind, x, y, s, color, lw = 4) {
  ctx.save(); ctx.translate(x, y); ctx.scale(s / 100, s / 100); ctx.strokeStyle = color; ctx.fillStyle = color; ctx.lineWidth = lw * 100 / s; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  const L = (...p) => { ctx.beginPath(); ctx.moveTo(p[0], p[1]); for (let i = 2; i < p.length; i += 2) ctx.lineTo(p[i], p[i + 1]); ctx.stroke(); };
  const O = (cx, cy, r, a0 = 0, a1 = 7) => { ctx.beginPath(); ctx.arc(cx, cy, r, a0, a1); ctx.stroke(); };
  const D = (cx, cy, r) => { ctx.beginPath(); ctx.arc(cx, cy, r, 0, 7); ctx.fill(); };
  switch (kind) {
    case 'play': O(0, 0, 44); L(-10, -18, 18, 0, -10, 18, -10, -18); break; // luz: obrót w dwie strony
    case 'luz': O(0, 0, 40, Math.PI * 1.15, Math.PI * 1.85); L(-30, -40, -26, -22, -44, -18); O(0, 0, 40, Math.PI * 0.15, Math.PI * 0.85); L(30, 40, 26, 22, 44, 18); D(0, 0, 6); break;
    case 'knock': L(-44, 0, -30, 0, -24, -26, -14, 30, -6, -40, 4, 36, 10, -12, 16, 0, 44, 0); break;
    case 'vibe': for (const yy of [-22, 0, 22]) L(-44, yy, -30, yy - 9, -15, yy + 9, 0, yy - 9, 15, yy + 9, 30, yy - 9, 44, yy); break;
    case 'jerk': L(-44, 20, -16, 20, -6, -24, 6, 24, 16, -10, 44, -10); L(32, -22, 44, -10, 32, 2); break;
    case 'mount': rr(ctx, -40, -14, 80, 28, 8); ctx.stroke(); L(-24, -14, -24, -40); L(24, -14, 24, -40); L(-44, 30, 44, 30); L(0, 14, 0, 30); break;
    case 'injector': L(0, -46, 0, -30); rr(ctx, -14, -30, 28, 40, 6); ctx.stroke(); L(-8, 10, -4, 30, 4, 30, 8, 10); L(-12, 40, 0, 32, 12, 40); L(0, 32, 0, 46); break;
    case 'tensioner': O(-14, 10, 26); O(-14, 10, 8); L(-14, 10, 26, -26); O(26, -26, 10); break;
    case 'pedal': L(-20, -44, 4, 18); rr(ctx, -10, 14, 42, 20, 6); ctx.stroke(); D(-20, -44, 6); break;
    case 'check': L(-30, 2, -8, 24, 32, -22); break;
    case 'cross': L(-24, -24, 24, 24); L(24, -24, -24, 24); break;
    case 'minus': L(-24, 0, 24, 0); break;
    case 'warn': ctx.beginPath(); ctx.moveTo(0, -42); ctx.lineTo(46, 38); ctx.lineTo(-46, 38); ctx.closePath(); ctx.stroke(); L(0, -12, 0, 12); D(0, 25, 4); break;
    case 'comment': rr(ctx, -44, -36, 88, 62, 14); ctx.stroke(); L(-18, 26, -26, 44, 2, 26); break;
    case 'wrench': ctx.rotate(-Math.PI / 4); L(0, -14, 0, 46); ctx.beginPath(); ctx.arc(0, -30, 18, Math.PI * 0.35, Math.PI * 2.65); ctx.stroke(); break;
    case 'fuel': rr(ctx, -40, -44, 50, 88, 6); ctx.stroke(); rr(ctx, -31, -34, 32, 24, 3); ctx.stroke(); L(10, -20, 26, -20, 34, -10, 34, 26, 40, 30, 46, 26, 46, -22, 36, -36); break;
    case 'drop': ctx.beginPath(); ctx.moveTo(0, -44); ctx.bezierCurveTo(30, -6, 34, 8, 34, 16); ctx.arc(0, 16, 34, 0, Math.PI); ctx.bezierCurveTo(-34, 8, -30, -6, 0, -44); ctx.stroke(); break;
    case 'road': L(-40, 44, -12, -44); L(40, 44, 12, -44); L(0, 36, 0, 18); L(0, 0, 0, -14); L(0, -28, 0, -36); break;
    case 'wallet': rr(ctx, -42, -30, 84, 62, 10); ctx.stroke(); rr(ctx, 12, -10, 34, 22, 6); ctx.stroke(); L(-34, -30, 22, -46, 30, -30); break;
    case 'calendar': rr(ctx, -42, -34, 84, 76, 10); ctx.stroke(); L(-42, -12, 42, -12); L(-20, -46, -20, -26); L(20, -46, 20, -26); for (let i = 0; i < 3; i++) for (let j = 0; j < 2; j++) D(-22 + i * 22, 6 + j * 20, 4); break;
    case 'bell': ctx.beginPath(); ctx.moveTo(-36, 24); ctx.quadraticCurveTo(-28, 14, -28, -6); ctx.arc(0, -6, 28, Math.PI, 0); ctx.quadraticCurveTo(28, 14, 36, 24); ctx.closePath(); ctx.stroke(); L(-10, 36, 10, 36); break;
    case 'user': O(0, -14, 18); ctx.beginPath(); ctx.arc(0, 40, 36, Math.PI * 1.1, Math.PI * 1.9); ctx.stroke(); L(-40, -40, 40, 40); break;
    case 'send': L(-40, 0, 40, 0); L(14, -26, 40, 0, 14, 26); break;
    case 'bookmark': ctx.beginPath(); ctx.moveTo(-30, -44); ctx.lineTo(30, -44); ctx.lineTo(30, 46); ctx.lineTo(0, 22); ctx.lineTo(-30, 46); ctx.closePath(); ctx.stroke(); break;
    case 'spring': L(-44, 0, -34, 0, -28, -18, -16, 18, -4, -18, 8, 18, 20, -18, 32, 18, 38, 0, 44, 0); break;
  }
  ctx.restore();
}

// ---------- zasoby ----------
const A = { logo: null };
function mkCanvas(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; }
let TIM = null, BG = null;
async function loadAssets(base = '') {
  for (const [n, f, w] of [['MONT', 'Montserrat.ttf', '100 900'], ['INTER', 'Inter.ttf', '100 900'], ['JBM', 'JetBrainsMono-Medium.ttf', '500']]) {
    const ff = new FontFace(n, `url(${base}fonts/${f})`, { weight: w }); await ff.load(); document.fonts.add(ff);
  }
  A.logo = await new Promise((res, rej) => { const i = new Image(); i.onload = () => res(i); i.onerror = rej; i.src = base + 'assets/logo_ilezakm.png'; });
  // studio: grafit #0E0F12, delikatne światło z góry, bez ziarna
  BG = mkCanvas(W, H); const g = BG.getContext('2d');
  g.fillStyle = C.bg; g.fillRect(0, 0, W, H);
  const r = g.createRadialGradient(540, 760, 40, 540, 820, 900); r.addColorStop(0, 'rgba(40,46,58,0.55)'); r.addColorStop(0.55, 'rgba(26,30,38,0.28)'); r.addColorStop(1, 'rgba(14,15,18,0)');
  g.fillStyle = r; g.fillRect(0, 0, W, H);
  const v = g.createLinearGradient(0, 0, 0, H); v.addColorStop(0, 'rgba(0,0,0,0.25)'); v.addColorStop(0.25, 'rgba(0,0,0,0)'); v.addColorStop(0.75, 'rgba(0,0,0,0)'); v.addColorStop(1, 'rgba(0,0,0,0.35)');
  g.fillStyle = v; g.fillRect(0, 0, W, H);
  TIM = window.TIMINGS;
}
function logoImg(ctx, cx, cy, size, o = {}) {
  const { alpha = 1, radius = 0.22 } = o; if (alpha <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(cx, cy);
  ctx.shadowColor = 'rgba(0,0,0,0.5)'; ctx.shadowBlur = size * 0.2; ctx.shadowOffsetY = size * 0.06;
  rr(ctx, -size / 2, -size / 2, size, size, size * radius); ctx.fillStyle = '#04121C'; ctx.fill(); ctx.shadowColor = 'transparent';
  ctx.save(); rr(ctx, -size / 2, -size / 2, size, size, size * radius); ctx.clip(); ctx.drawImage(A.logo, -size / 2, -size / 2, size, size); ctx.restore();
  ctx.restore();
}
// czas słowa ze skryptu: W('słowo', n) – n-te wystąpienie (od 1)
function Wd(word, nth = 1, end = false) {
  let c = 0; for (const w of TIM.words) { if (w.w.replace(/[.,!?]/g, '').toLowerCase() === word.toLowerCase() && ++c === nth) return end ? w.e : w.s; }
  throw new Error('brak słowa ' + word + ' #' + nth);
}
