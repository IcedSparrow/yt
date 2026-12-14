// „5 dźwięków samochodu” – rdzeń: zasoby, kadrowanie zdjęć/klipów, nagłówek usterki, tracker, oscyloskop, napisy, typografia.
// Przestrzeń projektowa 1080×1920. Wszystko deterministyczne: klatka = f(t).
const DUR = 91.98;
const OR = C.orange, RED = C.red, CY = C.cyan, LINE = '#C9D2DC', STEEL = '#AEB6C0', BLUE = C.blue;
const FLEN = [1.6, 2.2, 1.8, 1.6, 1.7];                 // długości dźwięków usterek (audio/faults.py)
const FT = k => TIM.gaps[k][0] - 0.08;                 // start dźwięku usterki k – identycznie jak w audio/build_audio.py

// ---------- zdjęcia i klipy ----------
const IMGS = ['img_hook_car2', 'img_brake', 'img_disc_worn', 'img_hub', 'img_wheel_lock', 'img_cv_boot', 'img_towtruck', 'img_engine_bay',
  'img_belt', 'img_steam2', 'img_coolant_leak', 'img_head_gasket', 'img_radio_knob'];
const CLIPS = { brake: { dir: 'assets/frames/brake', n: 150, t0: 10.45, rate: 1 }, hw: { dir: 'assets/frames/highway_wheel', n: 150, t0: 22.38, rate: 0.82 } };
const FR = new Map();
const clipIdx = (c, t) => clamp(Math.floor((t - c.t0) * c.rate * 30), 0, c.n - 1) + 1;
const clipSrc = (c, t) => `${c.dir}/${String(clipIdx(c, t)).padStart(3, '0')}.jpg`;
async function prepare(t) {
  const need = [];
  for (const c of Object.values(CLIPS)) { const end = c.t0 + c.n / 30 / c.rate; if (t > c.t0 - 1.2 && t < end + 1.2) need.push(clipSrc(c, t)); }
  await Promise.all(need.map(src => FR.has(src) ? null : new Promise(res => { const i = new Image(); i.onload = () => { FR.set(src, i); res(); }; i.onerror = () => res(); i.src = src; })));
  while (FR.size > 24) FR.delete(FR.keys().next().value);
}
const clipImg = (name, t) => FR.get(clipSrc(CLIPS[name], t));
const loadImg = src => new Promise((res, rej) => { const i = new Image(); i.onload = () => res(i); i.onerror = rej; i.src = src; });

// kadrowanie „cover” z ruchem kamery; zwraca mapowanie obraz→ekran
function cover(ctx, img, k, o = {}) {
  if (!img) return null;
  const { x = 0, y = 0, w = W, h = H, z0 = 1.0, z1 = 1.08, fx = 0.5, fy = 0.5, ax = x + w / 2, ay = y + h / 2, alpha = 1, dx = 0, dy = 0, free = false } = o;
  const iw = img.naturalWidth || img.width, ih = img.naturalHeight || img.height;
  const s = Math.max(w / iw, h / ih) * lerp(z0, z1, k), dw = iw * s, dh = ih * s;
  let ox = ax - fx * dw + dx * k, oy = ay - fy * dh + dy * k;
  if (!free) { ox = clamp(ox, x + w - dw, x); oy = clamp(oy, y + h - dh, y); }
  if (alpha > 0.001) { ctx.save(); ctx.globalAlpha *= alpha; ctx.beginPath(); ctx.rect(x, y, w, h); ctx.clip(); ctx.drawImage(img, ox, oy, dw, dh); ctx.restore(); }
  return { ox, oy, s, iw, ih, pt: (u, v) => [ox + u * iw * s, oy + v * ih * s] };
}
// kolor filmowy: lekkie przyciemnienie + gradienty pod tekst + winieta
function grade(ctx, o = {}) {
  const { dark = 0.12, top = 0.9, bottom = 0.92 } = o;
  if (dark > 0) { ctx.fillStyle = `rgba(6,7,9,${dark})`; ctx.fillRect(0, 0, W, H); }
  ctx.save(); ctx.globalAlpha = top; ctx.drawImage(A.gTop, 0, 0); ctx.globalAlpha = bottom; ctx.drawImage(A.gBot, 0, 0); ctx.globalAlpha = 1; ctx.drawImage(A.vig, 0, 0); ctx.restore();
}
function studio(ctx, cool = 0) {
  ctx.drawImage(A.bgWarm, 0, 0);
  if (cool > 0) { ctx.save(); ctx.globalAlpha = cool; ctx.drawImage(A.bgCool, 0, 0); ctx.restore(); }
  ctx.save(); ctx.globalAlpha = 1 - cool; ctx.drawImage(A.grid, 0, 0); ctx.restore();
}
// ziarno filmowe (stałe, przesuwane deterministycznie)
function grain(ctx, t) {
  const f = Math.floor(t * 30), ox = Math.floor(hash(f) * 256), oy = Math.floor(hash(f + 7.3) * 256);
  ctx.save(); ctx.globalAlpha = 0.05; ctx.globalCompositeOperation = 'overlay'; ctx.translate(-ox, -oy);
  ctx.fillStyle = A.grainPat; ctx.fillRect(0, 0, W + 512, H + 512); ctx.restore();
}

// ---------- dane dźwięków (obwiednia z waves.js – te same próbki co w miksie) ----------
const ENV = [], BARS = [], CLICKS = [];
function buildWaves() {
  ['01', '02', '03', '04', '05'].forEach((key, k) => {
    const a = window.WAVES[key], sr = window.WAVES.sr, hop = sr / 100, n = Math.floor(a.length / hop), e = new Float32Array(n);
    let mx = 1e-9; for (let i = 0; i < n; i++) { let m = 0; for (let j = 0; j < hop; j++) m = Math.max(m, Math.abs(a[i * hop + j] || 0)); e[i] = m; mx = Math.max(mx, m); }
    for (let i = 0; i < n; i++) e[i] /= mx; ENV[k] = e;
    const nb = 84, b = []; for (let i = 0; i < nb; i++) { let m = 0; const i0 = Math.floor(i * n / nb), i1 = Math.floor((i + 1) * n / nb); for (let j = i0; j < i1; j++) m = Math.max(m, e[j]); b.push(m); } BARS[k] = b;
  });
  // kliknięcia przegubu: lokalne maksima obwiedni
  const e = ENV[2]; let last = -1; for (let i = 1; i < e.length - 1; i++) if (e[i] > 0.42 && e[i] >= e[i - 1] && e[i] >= e[i + 1] && (last < 0 || i - last > 7)) { CLICKS.push(i / 100); last = i; }
}
const envAt = (k, t) => { const e = ENV[k], i = Math.floor((t - FT(k)) * 100); return i >= 0 && i < e.length ? e[i] : 0; };
const smoothEnv = (k, t) => Math.max(envAt(k, t), envAt(k, t - 0.01) * 0.92, envAt(k, t - 0.02) * 0.85, envAt(k, t - 0.04) * 0.7);
// fragment fali (wartości ze znakiem) do rysowania oscylogramu
function waveSample(k, tt) { const a = window.WAVES[['01', '02', '03', '04', '05'][k]], i = Math.floor(tt * window.WAVES.sr); return i >= 0 && i < a.length ? a[i] : 0; }

// panel „przykładowy dźwięk” – synchroniczny z miksem
function faultScope(ctx, t, k, o = {}) {
  const t0 = FT(k), t1 = t0 + FLEN[k], vis2 = P(t, t0 - 0.3, t0) * (1 - P(t, t1 + 0.05, t1 + 0.35));
  if (vis2 <= 0) return;
  const { y = 1150, col = OR } = o, x = 80, w = 920, h = 170;
  ctx.save(); ctx.globalAlpha = vis2; ctx.translate(0, (1 - eo(P(t, t0 - 0.3, t0))) * 30);
  panel(ctx, x, y, w, h, { r: 22, fill: 'rgba(12,13,16,0.86)', border: hexA(col, 0.35) });
  // ikona głośnika pulsująca z obwiednią
  const ev = smoothEnv(k, t);
  ctx.save(); ctx.translate(x + 70, y + h / 2); ctx.strokeStyle = col; ctx.fillStyle = col; ctx.lineWidth = 4; ctx.lineJoin = 'round';
  ctx.beginPath(); ctx.moveTo(-26, -12); ctx.lineTo(-12, -12); ctx.lineTo(6, -28); ctx.lineTo(6, 28); ctx.lineTo(-12, 12); ctx.lineTo(-26, 12); ctx.closePath(); ctx.fill();
  for (let i = 0; i < 3; i++) { ctx.globalAlpha = vis2 * clamp(ev * 2.2 - i * 0.45); ctx.beginPath(); ctx.arc(10, 0, 18 + i * 12, -0.8, 0.8); ctx.stroke(); }
  ctx.restore();
  text(ctx, 'PRZYKŁADOWY DŹWIĘK · ' + ['01', '02', '03', '04', '05'][k], x + 130, y + 46, { f: F.MONO, size: 20, color: col, align: 'left', ls: 3 });
  text(ctx, 'WIZUALIZACJA POGLĄDOWA', x + w - 30, y + 46, { f: F.MONO, size: 16, color: '#6B717B', align: 'right', ls: 2 });
  const bx = x + 130, bw = w - 160, by = y + 112, bars = BARS[k], n = bars.length, step = bw / n, play = P(t, t0, t1);
  for (let i = 0; i < n; i++) { const hh = 4 + bars[i] * 46, on = i / n <= play; rr(ctx, bx + i * step + 1, by - hh / 2, Math.max(2, step - 3), hh, 2); ctx.fillStyle = on ? col : 'rgba(255,255,255,0.16)'; ctx.fill(); }
  if (play > 0 && play < 1) { ctx.fillStyle = C.white; ctx.fillRect(bx + bw * play - 1, by - 34, 2, 68); }
  ctx.restore();
}
// fala dźwiękowa rozchodząca się z miejsca usterki (zsynchronizowana z obwiednią)
function ripple(ctx, t, k, x, y, o = {}) {
  const t0 = FT(k), t1 = t0 + FLEN[k]; if (t < t0 - 0.05 || t > t1 + 0.6) return;
  const { col = OR, r0 = 40, spread = 260 } = o;
  ctx.save(); ctx.lineWidth = 3;
  for (let i = 0; i < 4; i++) { const ph = ((t - t0) * 1.6 + i / 4) % 1, ts = t - ph / 1.6, a = clamp(smoothEnv(k, ts) * 1.4) * (1 - ph) * (t <= t1 + ph / 1.6 ? 1 : 0);
    if (a <= 0.01) continue; ctx.globalAlpha = a * 0.8; ctx.strokeStyle = col; ctx.beginPath(); ctx.arc(x, y, r0 + spread * ph, 0, 7); ctx.stroke(); }
  ctx.restore();
}

// ---------- nagłówek usterki + tracker 01–05 ----------
const FAULTS = [
  { n: '01', title: 'METALICZNY PISK', sub: 'PODCZAS HAMOWANIA', a: 10.5, b: 22.45, tIn: 10.58, tT: 11.68 },
  { n: '02', title: 'BUCZENIE', sub: 'NARASTA Z PRĘDKOŚCIĄ', a: 22.45, b: 31.4, tIn: 22.62, tT: 23.5 },
  { n: '03', title: 'CYKANIE NA SKRĘCIE', sub: 'PRZY RUSZANIU', a: 31.4, b: 41.65, tIn: 31.42, tT: 32.7 },
  { n: '04', title: 'PISK SPOD MASKI', sub: 'SZCZEGÓLNIE NA ZIMNYM SILNIKU', a: 41.65, b: 49.95, tIn: 41.7, tT: 42.56 },
  { n: '05', title: 'SYK I PARA', sub: 'SPOD MASKI', a: 49.95, b: 66.72, tIn: 49.96, tT: 51.1 },
];
const TR_Y = 205, HD_Y = 372;
function tracker(ctx, t) {
  const a = P(t, 10.3, 10.7) * (1 - P(t, 66.6, 67.0)); if (a <= 0) return;
  const x0 = 80, gap = 14, sw = (920 - gap * 4) / 5;
  ctx.save(); ctx.globalAlpha = a;
  FAULTS.forEach((f, i) => {
    const x = x0 + i * (sw + gap), on = t >= f.a && t < f.b, past = t >= f.b, k = on ? P(t, f.a, f.b) : past ? 1 : 0;
    const col = on ? OR : past ? 'rgba(255,255,255,0.55)' : 'rgba(255,255,255,0.28)';
    text(ctx, f.n, x, TR_Y - 16, { f: F.MONO, size: 24, color: on ? OR : past ? '#9AA0A8' : '#5A6068', align: 'left', ls: 2 });
    if (past) icon(ctx, 'check', x + 56, TR_Y - 25, 18, '#9AA0A8', 3);
    rr(ctx, x, TR_Y, sw, 6, 3); ctx.fillStyle = 'rgba(255,255,255,0.12)'; ctx.fill();
    if (k > 0) { rr(ctx, x, TR_Y, sw * k, 6, 3); ctx.fillStyle = on ? OR : col; ctx.fill(); }
  });
  ctx.restore();
}
function header(ctx, t) {
  FAULTS.forEach((f, i) => {
    if (t < f.tIn - 0.05 || t > f.b + 0.05) return;
    const out = P(t, f.b - 0.32, f.b), kin = P(t, f.tIn, f.tIn + 0.4);
    ctx.save(); ctx.globalAlpha = 1 - out; ctx.translate(0, -eio(out) * 40);
    mtext(ctx, f.n, 80, HD_Y, kin, { f: F.X, size: 150, color: OR, align: 'left' });
    const nx = 80 + tw(ctx, f.n, F.X, 150) + 30, kt = P(t, f.tT, f.tT + 0.5);
    titleFx(ctx, t, i, f.title, nx, HD_Y - 58, kt);
    typeLabel(ctx, t, f.sub, nx - 14, HD_Y - 12, P(t, f.tT + 0.2, f.tT + 0.9), { color: '#9AA0A8', size: 24, box: false });
    ctx.restore();
  });
}
// indywidualne animacje typograficzne tytułów
function titleFx(ctx, t, i, s, x, y, k) {
  if (k <= 0) return;
  const size = 80;
  if (i === 0) { // METALICZNY PISK – metaliczny połysk przesuwa się po literach
    mtext(ctx, s, x, y, k, { f: F.X, size, color: C.white, align: 'left' });
    const w = tw(ctx, s, F.X, size), sw = P(t, FAULTS[0].tT + 0.25, FAULTS[0].tT + 1.25);
    if (sw > 0 && sw < 1) { ctx.save(); ctx.font = font(F.X, size); ctx.textAlign = 'left'; const gx = x - 200 + (w + 400) * eio(sw);
      const g = ctx.createLinearGradient(gx - 90, 0, gx + 90, 0); g.addColorStop(0, 'rgba(255,255,255,0)'); g.addColorStop(0.5, 'rgba(160,210,255,0.95)'); g.addColorStop(1, 'rgba(255,255,255,0)');
      ctx.fillStyle = g; ctx.globalCompositeOperation = 'source-atop'; ctx.fillText(s, x, y); ctx.restore(); }
  } else if (i === 1) { // BUCZENIE – pod napisem narasta niski „szum”
    mtext(ctx, s, x, y, k, { f: F.X, size, color: C.white, align: 'left' });
    const w = tw(ctx, s, F.X, size), amp = 3 + 9 * eio(P(t, 24.3, 26.0)), pts = [];
    for (let j = 0; j <= 80; j++) { const u = j / 80; pts.push([x + w * u, y + 16 + Math.sin(u * 38 - t * 9) * amp * Math.sin(Math.PI * u)]); }
    ctx.save(); ctx.globalAlpha = 0.9 * eo(k); ctx.strokeStyle = OR; ctx.lineWidth = 3; poly(ctx, pts, eo(k)); ctx.restore();
  } else if (i === 2) { // CYKANIE – litery wskakują w rytmie kliknięć
    const word = 'CYKANIE', rest = ' NA SKRĘCIE', t0 = FAULTS[2].tT; let cx = x;
    [...word].forEach((ch, j) => { const kk = P(t, t0 + j * 0.075, t0 + j * 0.075 + 0.06); const cw = tw(ctx, ch, F.X, size);
      if (kk > 0) { text(ctx, ch, cx, y, { f: F.X, size, color: C.white, align: 'left', alpha: kk });
        const tick = P(t, t0 + j * 0.075, t0 + j * 0.075 + 0.25); if (tick < 1) { ctx.save(); ctx.globalAlpha = 1 - tick; ctx.fillStyle = OR; ctx.fillRect(cx + cw / 2 - 2, y - size * 0.95 - 14 * eo(tick), 4, 10); ctx.restore(); } }
      cx += cw; });
    mtext(ctx, rest, cx, y, P(t, t0 + 0.6, t0 + 1.0), { f: F.X, size, color: C.white, align: 'left' });
  } else if (i === 4) { // SYK I PARA – wyostrzenie jak z pary
    const kk = eo(k); ctx.save(); ctx.filter = `blur(${(1 - kk) * 14}px)`; text(ctx, s, x, y - (1 - kk) * 16, { f: F.X, size, color: C.white, align: 'left', alpha: clamp(k * 1.6) }); ctx.restore();
  } else mtext(ctx, s, x, y, k, { f: F.X, size, color: C.white, align: 'left' });
}

// ---------- elementy UI ----------
function typeLabel(ctx, t, s, x, y, k, o = {}) {
  const { color = LINE, size = 22, align = 'left', alpha = 1, box = true } = o; if (k <= 0) return;
  const n = Math.round([...s].length * clamp(k)), sub = [...s].slice(0, n).join('');
  ctx.save(); ctx.globalAlpha *= alpha; ctx.font = font(F.MONO, size); ctx.letterSpacing = '2px';
  const full = ctx.measureText(s).width, w = full + 28, h = size * 1.6, x0 = align === 'left' ? x : x - w;
  if (box) { rr(ctx, x0, y - h / 2, w, h, 6); ctx.fillStyle = 'rgba(12,13,16,0.9)'; ctx.fill(); ctx.lineWidth = 1.5; ctx.strokeStyle = hexA(color, 0.7); ctx.stroke(); }
  ctx.fillStyle = color; ctx.textBaseline = 'middle'; ctx.textAlign = 'left'; ctx.fillText(sub, x0 + 14, y + 1);
  if (k < 1) { const cw = ctx.measureText(sub).width; ctx.fillRect(x0 + 16 + cw, y - size * 0.45, size * 0.5, size * 0.9); }
  ctx.restore();
}
// etykieta z linią do punktu ekranu
function callout(ctx, t, p, label, k, o = {}) {
  if (k <= 0) return;
  const { side = -1, dx = 150, dy = 0, color = LINE, out = 0 } = o, [sx, sy] = p, a = clamp(k * 3) * (1 - out);
  if (a <= 0) return;
  ctx.font = font(F.MONO, 22); ctx.letterSpacing = '2px'; const lw = ctx.measureText(label).width + 30; ctx.letterSpacing = '0px';
  let ex2 = sx + side * dx; if (side > 0) ex2 = Math.min(ex2, 1000 - lw); else ex2 = Math.max(ex2, 80 + lw);
  const ey = sy + dy;
  ctx.save(); ctx.globalAlpha *= a;
  ctx.beginPath(); ctx.arc(sx, sy, 6, 0, 7); ctx.fillStyle = color; ctx.fill();
  ctx.beginPath(); ctx.arc(sx, sy, 13, 0, 7); ctx.strokeStyle = hexA(color, 0.5); ctx.lineWidth = 1.5; ctx.stroke();
  ctx.strokeStyle = hexA(color, 0.85); ctx.lineWidth = 1.6; poly(ctx, [[sx, sy], [lerp(sx, ex2, 0.4), ey], [ex2, ey]], eo(P(k, 0, 0.35)));
  ctx.restore();
  typeLabel(ctx, t, label, ex2 + (side < 0 ? -4 : 4), ey, P(k, 0.3, 1), { color, align: side < 0 ? 'right' : 'left', alpha: 1 - out });
}
function tagAI(ctx, a = 1) { if (a > 0) text(ctx, 'WIZUALIZACJA POGLĄDOWA', 80, 1300, { f: F.MONO, size: 16, color: 'rgba(255,255,255,0.42)', align: 'left', ls: 3, alpha: a }); }
function warnChip(ctx, label, x, y, k, o = {}) { // chip „MOŻLIWE ZUŻYCIE …”
  if (k <= 0) return; const { color = OR, size = 30 } = o;
  ctx.save(); ctx.globalAlpha *= clamp(k * 1.5); ctx.translate(0, (1 - eo(k)) * 18);
  const w = tw(ctx, label, F.S, size, 2.5) + 96, h = size * 1.75, x0 = x - w / 2;
  rr(ctx, x0, y - h / 2, w, h, h / 2); ctx.fillStyle = 'rgba(12,13,16,0.9)'; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = color; ctx.stroke();
  // trójkąt ostrzegawczy
  ctx.save(); ctx.translate(x0 + 40, y); ctx.strokeStyle = color; ctx.lineWidth = 3; ctx.lineJoin = 'round';
  ctx.beginPath(); ctx.moveTo(0, -14); ctx.lineTo(14, 11); ctx.lineTo(-14, 11); ctx.closePath(); ctx.stroke(); ctx.fillStyle = color; ctx.fillRect(-1.5, -5, 3, 9); ctx.fillRect(-1.5, 6, 3, 3); ctx.restore();
  text(ctx, label, x0 + 66, y + size * 0.36, { f: F.S, size, color: C.white, align: 'left', ls: 2.5 });
  ctx.restore();
}
// duży napis odsłaniany słowami (dla „specjalnych” haseł)
function bigWords(ctx, t, words, x, y, o = {}) { // words: [[tekst, kolor, czasStartu], ...] w jednej linii
  const { size = 100, f = F.X, align = 'center', out = 0 } = o, gap = size * 0.24;
  const ws = words.map(w => tw(ctx, w[0], f, size)), total = ws.reduce((a, b) => a + b, 0) + gap * (words.length - 1);
  let cx = align === 'center' ? x - total / 2 : x;
  words.forEach((w, i) => { mtext(ctx, w[0], cx, y, P(t, w[2], w[2] + 0.32), { f, size, color: w[1], align: 'left' }, out); cx += ws[i] + gap; });
}

// ---------- napisy (jeden styl, aktywne słowo w kolorze marki) ----------
const CAP_Y = 1405, CAP_SIZE = 68;
const KEYZ = [[9.12, 10.1], [61.6, 63.3]];
const semColor = t => (t >= 70.3 ? CY : OR);
function captions(ctx, t) {
  const ws = TIM.words, gs = TIM.groups;
  let gi = -1; for (let i = 0; i < gs.length; i++) { if (t >= ws[gs[i][0]].s - 0.06) gi = i; else break; }
  if (gi < 0) return;
  const g = gs[gi], gStart = ws[g[0]].s - 0.06, gEnd = ws[g[g.length - 1]].e;
  const next = gs[gi + 1] ? ws[gs[gi + 1][0]].s - 0.06 : 1e9, endT = Math.min(next, gEnd + 0.45);
  if (t > endT) return;
  const kin = eo(P(t, gStart, gStart + 0.16)), kout = next - endT > 0.01 ? P(t, endT - 0.15, endT) : 0;
  const size = CAP_SIZE, gap = size * 0.3, labels = g.map(i => ws[i].w.replace(/ –$/, '')), widths = labels.map(s => tw(ctx, s, F.B, size));
  const total = widths.reduce((a, b) => a + b, 0) + gap * (labels.length - 1);
  let x = 540 - total / 2; const y = CAP_Y + (1 - kin) * 12, acc = semColor(t);
  ctx.save(); ctx.globalAlpha *= kin * (1 - kout);
  let zk = 0; for (const [a0, a1] of KEYZ) zk = Math.max(zk, eo(P(t, a0 - 0.05, a0 + 0.2)) * (1 - eio(P(t, a1, a1 + 0.3))));
  if (zk > 0) { const sc = 1 + 0.08 * zk; ctx.translate(540, y - size * 0.3); ctx.scale(sc, sc); ctx.translate(-540, -(y - size * 0.3)); }
  g.forEach((wi, j) => {
    const w = ws[wi], nx = ws[wi + 1], active = t >= w.s - 0.04 && t < (nx ? Math.min(nx.s - 0.04, w.e + 0.3) : w.e + 0.3), past = t >= w.s - 0.04;
    if (active) { const ka = eo(P(t, w.s - 0.04, w.s + 0.08)); ctx.save(); ctx.globalAlpha *= ka; rr(ctx, x - 12, y - size * 0.86, widths[j] + 24, size * 1.12, 10);
      ctx.fillStyle = hexA(acc, 0.14); ctx.fill(); ctx.lineWidth = 3; ctx.strokeStyle = acc; ctx.stroke(); ctx.restore(); }
    text(ctx, labels[j], x + 2, y + 3, { f: F.B, size, color: '#000', align: 'left', alpha: 0.55 });
    text(ctx, labels[j], x, y, { f: F.B, size, color: active ? acc : past ? C.white : '#6E737C', align: 'left' });
    x += widths[j] + gap;
  });
  ctx.restore();
}

// ---------- ikony dodatkowe ----------
function glyph(ctx, kind, x, y, s, color, lw = 4) {
  ctx.save(); ctx.translate(x, y); ctx.scale(s / 100, s / 100); ctx.strokeStyle = color; ctx.fillStyle = color; ctx.lineWidth = lw * 100 / s; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  const L = (...p) => { ctx.beginPath(); ctx.moveTo(p[0], p[1]); for (let i = 2; i < p.length; i += 2) ctx.lineTo(p[i], p[i + 1]); ctx.stroke(); };
  const O = (cx, cy, r) => { ctx.beginPath(); ctx.arc(cx, cy, r, 0, 7); ctx.stroke(); };
  switch (kind) {
    case 'disc': O(0, 0, 44); O(0, 0, 16); for (let i = 0; i < 6; i++) { const a = i * Math.PI / 3; ctx.beginPath(); ctx.arc(Math.cos(a) * 30, Math.sin(a) * 30, 3, 0, 7); ctx.fill(); }
      rr(ctx, 26, -30, 26, 60, 8); ctx.stroke(); break;
    case 'bearing': O(0, 0, 44); O(0, 0, 18); for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4; O(Math.cos(a) * 31, Math.sin(a) * 31, 7); } break;
    case 'cv': L(-48, 0, -10, 0); ctx.beginPath(); ctx.arc(14, 0, 26, Math.PI * 0.62, Math.PI * 1.38, true); ctx.stroke(); O(10, 0, 10); L(40, 0, 50, 0); L(-30, -10, -22, 10); L(-20, -12, -12, 12); break;
    case 'belt': O(-22, 18, 24); O(26, -24, 16); L(-44, 10, 12, -34); L(0, 34, 40, -14); break;
    case 'radiator': rr(ctx, -40, -34, 80, 60, 6); ctx.stroke(); for (let i = -24; i <= 24; i += 12) L(i, -28, i, 20);
      ctx.beginPath(); ctx.moveTo(0, 32); ctx.bezierCurveTo(8, 42, 8, 50, 0, 50); ctx.bezierCurveTo(-8, 50, -8, 42, 0, 32); ctx.fill(); break;
    case 'bookmark': ctx.beginPath(); ctx.moveTo(-30, -44); ctx.lineTo(30, -44); ctx.lineTo(30, 46); ctx.lineTo(0, 22); ctx.lineTo(-30, 46); ctx.closePath(); ctx.stroke(); break;
    case 'triangle': ctx.beginPath(); ctx.moveTo(0, -42); ctx.lineTo(46, 38); ctx.lineTo(-46, 38); ctx.closePath(); ctx.stroke(); L(0, -12, 0, 12); ctx.beginPath(); ctx.arc(0, 25, 3.5, 0, 7); ctx.fill(); break;
    case 'power': ctx.beginPath(); ctx.arc(0, 4, 36, -Math.PI * 0.32, Math.PI * 1.32); ctx.stroke(); L(0, -44, 0, -6); break;
    case 'cap': rr(ctx, -34, -8, 68, 26, 6); ctx.stroke(); rr(ctx, -22, -30, 44, 22, 6); ctx.stroke(); L(-16, 18, -16, 34); L(16, 18, 16, 34);
      for (let i = -1; i <= 1; i++) { ctx.beginPath(); ctx.moveTo(i * 14, -40); ctx.bezierCurveTo(i * 14 + 8, -48, i * 14 - 8, -56, i * 14, -64); ctx.stroke(); } break;
    case 'speaker': ctx.beginPath(); ctx.moveTo(-40, -16); ctx.lineTo(-18, -16); ctx.lineTo(8, -40); ctx.lineTo(8, 40); ctx.lineTo(-18, 16); ctx.lineTo(-40, 16); ctx.closePath(); ctx.stroke();
      ctx.beginPath(); ctx.arc(14, 0, 20, -0.9, 0.9); ctx.stroke(); ctx.beginPath(); ctx.arc(14, 0, 36, -0.9, 0.9); ctx.stroke(); break;
    case 'thermo': rr(ctx, -9, -44, 18, 64, 9); ctx.stroke(); O(0, 32, 15); L(12, -30, 24, -30); L(12, -16, 24, -16); L(12, -2, 24, -2); break;
    case 'snow': for (let i = 0; i < 3; i++) { const a = i * Math.PI / 3; L(-Math.cos(a) * 40, -Math.sin(a) * 40, Math.cos(a) * 40, Math.sin(a) * 40); } break;
    case 'repair': L(-36, 36, 8, -8); ctx.beginPath(); ctx.arc(20, -20, 18, Math.PI * 0.75, Math.PI * 2.25); ctx.stroke(); break;
  }
  ctx.restore();
}

// ---------- ładowanie ----------
async function loadAll(base = '') {
  await loadAssets(base);
  A.img = {}; await Promise.all(IMGS.map(async n => { A.img[n] = await loadImg(base + 'assets/ai/' + n + '.jpg'); }));
  A.grid = (() => { const c = mkCanvas(W, H), g = c.getContext('2d');
    for (let x = 0; x <= W; x += 40) { g.fillStyle = x % 200 === 0 ? 'rgba(100,169,222,0.05)' : 'rgba(100,169,222,0.022)'; g.fillRect(x, 0, 1, H); }
    for (let y = 0; y <= H; y += 40) { g.fillStyle = y % 200 === 0 ? 'rgba(100,169,222,0.05)' : 'rgba(100,169,222,0.022)'; g.fillRect(0, y, W, 1); }
    const v = g.createRadialGradient(W / 2, H * 0.42, 200, W / 2, H * 0.5, 1100); v.addColorStop(0, 'rgba(0,0,0,0)'); v.addColorStop(1, 'rgba(0,0,0,1)');
    g.globalCompositeOperation = 'destination-out'; g.fillStyle = v; g.fillRect(0, 0, W, H); return c; })();
  A.gTop = (() => { const c = mkCanvas(W, H), g = c.getContext('2d'), gr = g.createLinearGradient(0, 0, 0, 640);
    gr.addColorStop(0, 'rgba(5,5,7,0.97)'); gr.addColorStop(0.45, 'rgba(5,5,7,0.78)'); gr.addColorStop(1, 'rgba(5,5,7,0)'); g.fillStyle = gr; g.fillRect(0, 0, W, 640); return c; })();
  A.gBot = (() => { const c = mkCanvas(W, H), g = c.getContext('2d'), gr = g.createLinearGradient(0, 1080, 0, H);
    gr.addColorStop(0, 'rgba(5,5,7,0)'); gr.addColorStop(0.35, 'rgba(5,5,7,0.72)'); gr.addColorStop(1, 'rgba(5,5,7,0.97)'); g.fillStyle = gr; g.fillRect(0, 1080, W, H - 1080); return c; })();
  A.vig = (() => { const c = mkCanvas(W, H), g = c.getContext('2d'), v = g.createRadialGradient(W / 2, H * 0.47, 380, W / 2, H * 0.5, 1180);
    v.addColorStop(0, 'rgba(0,0,0,0)'); v.addColorStop(1, 'rgba(0,0,0,0.55)'); g.fillStyle = v; g.fillRect(0, 0, W, H); return c; })();
  A.grainPat = (() => { const c = mkCanvas(512, 512), g = c.getContext('2d'), d = g.createImageData(512, 512);
    for (let i = 0; i < d.data.length; i += 4) { const v = 128 + (hash(i * 0.37) - 0.5) * 255; d.data[i] = d.data[i + 1] = d.data[i + 2] = v; d.data[i + 3] = 255; }
    g.putImageData(d, 0, 0); return g.createPattern(c, 'repeat'); })();
  A.blob = (() => { const c = mkCanvas(128, 128), g = c.getContext('2d'), r = g.createRadialGradient(64, 64, 0, 64, 64, 64);
    r.addColorStop(0, 'rgba(235,238,242,0.55)'); r.addColorStop(0.5, 'rgba(225,230,236,0.22)'); r.addColorStop(1, 'rgba(220,225,230,0)'); g.fillStyle = r; g.fillRect(0, 0, 128, 128); return c; })();
  A.steamBlur = (() => { const c = mkCanvas(W, H), g = c.getContext('2d'); g.filter = 'blur(22px) brightness(0.55)'; cover(g, A.img.img_steam2, 0, { fx: 0.6, fy: 0.5, z0: 1.1, z1: 1.1 }); return c; })();
  buildWaves();
}
