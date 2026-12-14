// „5 dźwięków samochodu” – sceny i oś czasu. Czasy = czas filmu (lektor z 1-s lukami na dźwięki usterek).

// ---------- warstwy (przenikanie / maska kołowa) ----------
let LAYER = null;
function layerDraw(ctx, alpha, fn, clip) {
  if (alpha <= 0.001) return;
  if (alpha >= 0.999 && !clip) { ctx.save(); fn(ctx); ctx.restore(); return; }
  const Sx = ctx.getTransform().a;
  if (!LAYER || LAYER.width !== Math.round(W * Sx)) LAYER = mkCanvas(Math.round(W * Sx), Math.round(H * Sx));
  const g = LAYER.getContext('2d'); g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, LAYER.width, LAYER.height); g.setTransform(Sx, 0, 0, Sx, 0, 0);
  g.save(); fn(g); g.restore();
  ctx.save(); ctx.globalAlpha = alpha; if (clip) { clip(ctx); ctx.clip(); } ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.drawImage(LAYER, 0, 0); ctx.restore();
}

// ---------- para (cząsteczki) i światła awaryjne ----------
function steam(ctx, m, t, inten = 1, o = {}) {
  const { u0 = 0.5, u1 = 0.84, v = 0.45, n = 46, rise = 520 } = o;
  for (let i = 0; i < n; i++) {
    const life = 2.1 + hash(i * 3.1) * 1.2, p = ((t / life) + hash(i)) % 1, u = lerp(u0, u1, hash(i * 7.7)), [bx, by] = m.pt(u, v - hash(i * 2.3) * 0.03);
    const x = bx + (p * 140 + Math.sin(t * 0.8 + i) * 30) * (0.6 + hash(i * 5.1)), y = by - rise * p * (0.7 + hash(i * 9.3) * 0.6), s = lerp(70, 330, p);
    const a = Math.pow(Math.sin(Math.PI * p), 1.3) * 0.55 * inten; if (a < 0.01) continue;
    ctx.globalAlpha = a; ctx.drawImage(A.blob, x - s / 2, y - s / 2, s, s);
  }
  ctx.globalAlpha = 1;
}
function hazard(ctx, m, t, pts, a = 1) {
  const on = clamp((Math.cos(t * Math.PI * 2 * 1.25) + 0.2) * 2.2); if (on <= 0 || a <= 0) return;
  ctx.save(); ctx.globalCompositeOperation = 'lighter';
  for (const [u, v] of pts) { const [x, y] = m.pt(u, v), g = ctx.createRadialGradient(x, y, 0, x, y, 85);
    g.addColorStop(0, `rgba(255,176,70,${0.32 * on * a})`); g.addColorStop(1, 'rgba(255,140,30,0)'); ctx.fillStyle = g; ctx.fillRect(x - 85, y - 85, 170, 170); }
  ctx.restore();
}

// =====================================================================
//  HOOK
// =====================================================================
const HS = [[0.54, 0.76, 'HAMULCE'], [0.86, 0.72, 'ŁOŻYSKO'], [0.465, 0.695, 'PRZEGUB'], [0.31, 0.585, 'PASEK'], [0.19, 0.715, 'CHŁODZENIE']];
const HS_T = i => 1.15 + i * 0.42;  // = wtrącenia dźwięków w audio/build_audio.py
function hookEnv(tt) { for (let i = 0; i < 5; i++) { const s = HS_T(i); if (tt >= s && tt < s + 0.34) { const e = ENV[i], j = Math.floor((0.25 + tt - s) * 100); return (e[j] || 0) * 0.95; } } return 0; }
function hookScope(ctx, t, y, a = 1) {
  const x0 = 80, w = 920, n = 184, win = 1.8;
  ctx.save(); ctx.globalAlpha *= a;
  for (let i = 0; i < n; i++) { const u = i / (n - 1), tt = t - (1 - u) * win, e = hookEnv(tt), idle = 0.05 + 0.03 * noise1(tt * 40 + i * 0.3);
    const hh = 4 + Math.max(e, idle) * 88; rr(ctx, x0 + u * w - 1.5, y - hh / 2, 3, hh, 1.5); ctx.fillStyle = e > 0.02 ? hexA(OR, 0.35 + 0.65 * u) : 'rgba(255,255,255,0.18)'; ctx.fill(); }
  ctx.restore();
}
function hookCarDraw(ctx, t, z0 = 1270, focus = null) {
  ctx.fillStyle = '#0C0C0E'; ctx.fillRect(0, 0, W, H);
  const img = A.img.img_hook_car2, z = z0 * lerp(1.0, 1.05, eio(P(t, 0, 7.4)));
  let x0 = 540 - 0.505 * z, y0 = 905 - 0.66 * z;
  if (focus) { const [fu, fv, k] = focus, zz = lerp(1, 2.2, k); const px = x0 + fu * z, py = y0 + fv * z; x0 = px + (x0 - px) * zz + (540 - px) * k; y0 = py + (y0 - py) * zz + (900 - py) * k; return draw(z * zz); }
  return draw(z);
  function draw(zz) {
    ctx.drawImage(img, x0, y0, zz, zz);
    const gb = ctx.createLinearGradient(0, y0 + zz - 260, 0, y0 + zz); gb.addColorStop(0, 'rgba(12,12,14,0)'); gb.addColorStop(1, 'rgba(12,12,14,1)'); ctx.fillStyle = gb; ctx.fillRect(0, y0 + zz - 260, W, 262);
    ctx.fillStyle = '#0C0C0E'; ctx.fillRect(0, y0 + zz, W, H);
    return (u, v) => [x0 + u * zz, y0 + v * zz];
  }
}
function hotspots(ctx, t, pt, a = 1) {
  HS.forEach(([u, v, lab], i) => {
    const s = HS_T(i), k = P(t, s - 0.05, s + 0.25); if (k <= 0) return;
    const [x, y] = pt(u, v), up = i === 3 || i === 2;
    ctx.save(); ctx.globalAlpha *= a * clamp(k * 1.6);
    const pr = P(t, s, s + 0.7); if (pr < 1) { ctx.beginPath(); ctx.arc(x, y, 30 + 70 * eo(pr), 0, 7); ctx.strokeStyle = hexA(OR, 0.7 * (1 - pr)); ctx.lineWidth = 3; ctx.stroke(); }
    ctx.beginPath(); ctx.arc(x, y, 34 * lerp(0.6, 1, eo(k)), 0, 7); ctx.fillStyle = 'rgba(12,13,16,0.85)'; ctx.fill(); ctx.lineWidth = 3; ctx.strokeStyle = OR; ctx.stroke();
    text(ctx, '0' + (i + 1), x, y + 8, { f: F.MONO, size: 22, color: C.white });
    const ly = up ? y - 56 : y + 72; text(ctx, lab, x, ly, { f: F.MONO, size: 20, color: '#D9DEE4', ls: 2, alpha: P(t, s + 0.1, s + 0.4) });
    ctx.restore();
  });
}
function hookTitle(ctx, t, out = 0) {
  if (out >= 1) return;
  ctx.save(); ctx.globalAlpha *= 1 - out; ctx.translate(0, -eio(out) * 60);
  const s5 = lerp(1.05, 1, eo(P(t, 0, 0.7)));
  ctx.save(); ctx.translate(170, 430); ctx.scale(s5, s5); text(ctx, '5', 0, 128, { f: F.X, size: 370, color: OR }); ctx.restore();
  text(ctx, 'DŹWIĘKÓW,', 300, 398, { f: F.X, size: 124, color: C.white, align: 'left' });
  text(ctx, 'KTÓRYCH NIE WOLNO', 302, 474, { f: F.B, size: 64, color: LINE, align: 'left', ls: 1 });
  text(ctx, 'IGNOROWAĆ', 300, 568, { f: F.X, size: 104, color: C.white, align: 'left' });
  const u = eo(P(t, 0.25, 0.85)); ctx.fillStyle = OR; ctx.fillRect(302, 588, tw(ctx, 'IGNOROWAĆ', F.X, 104) * u, 7);
  ctx.restore();
}
function hookShot(ctx, t, opt) {
  const hook = opt.hook || 'A';
  if (t < 4.2 && hook === 'B') return hookB(ctx, t);
  if (t < 4.2 && hook === 'C') return hookC(ctx, t);
  const pt = hookCarDraw(ctx, t, 1270, t > 6.95 ? [HS[4][0], HS[4][1], eio(P(t, 6.95, 7.5))] : null);
  grade(ctx, { dark: 0, top: 0.95, bottom: 0.6 });
  const dim = eio(P(t, 4.15, 4.5)) * (1 - eio(P(t, 6.4, 6.95)));
  if (dim > 0) { ctx.fillStyle = `rgba(6,7,9,${0.62 * dim})`; ctx.fillRect(0, 0, W, H); }
  hotspots(ctx, t, pt, 1 - 0.6 * dim);
  hookScope(ctx, t, 1258, 1 - P(t, 4.0, 4.4));
  hookTitle(ctx, t, P(t, 6.85, 7.25));
  // ZAPISZ – zakładka
  const sk = P(t, 4.22, 4.55) * (1 - P(t, 6.4, 6.8));
  if (sk > 0) {
    ctx.save(); ctx.globalAlpha = clamp(sk * 1.4); const s = lerp(0.9, 1, eo(sk)); ctx.translate(540, 905); ctx.scale(s, s);
    ctx.beginPath(); ctx.arc(0, 0, 150, 0, 7); ctx.fillStyle = 'rgba(14,15,18,0.92)'; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = 'rgba(255,255,255,0.1)'; ctx.stroke();
    const fill = eio(P(t, 4.5, 5.0));
    ctx.save(); ctx.beginPath(); ctx.moveTo(-48, -70); ctx.lineTo(48, -70); ctx.lineTo(48, 72); ctx.lineTo(0, 34); ctx.lineTo(-48, 72); ctx.closePath(); ctx.clip();
    ctx.fillStyle = OR; ctx.fillRect(-60, 80 - 160 * fill, 120, 160 * fill); ctx.restore();
    glyph(ctx, 'bookmark', 0, 0, 160, fill > 0.98 ? OR : C.white, 4.5);
    const pr = P(t, 5.0, 5.6); if (pr > 0 && pr < 1) { ctx.beginPath(); ctx.arc(0, 0, 150 + 60 * eo(pr), 0, 7); ctx.strokeStyle = hexA(OR, 0.5 * (1 - pr)); ctx.lineWidth = 3; ctx.stroke(); }
    ctx.restore();
    chip(ctx, 'ZAPISZ', 540, 1120, { k: P(t, 4.35, 4.7), color: OR, size: 34, alpha: clamp(sk * 1.4) });
  }
}
function hookB(ctx, t) { // Mechanical Sound Reveal
  studio(ctx);
  text(ctx, '5 DŹWIĘKÓW', 540, 470, { f: F.X, size: 168, color: C.white });
  text(ctx, 'KTÓRYCH NIE WOLNO IGNOROWAĆ', 540, 555, { f: F.B, size: 60, color: OR, ls: 1 });
  const kinds = ['disc', 'bearing', 'cv', 'belt', 'radiator'], labs = ['HAMULCE', 'ŁOŻYSKO', 'PRZEGUB', 'PASEK', 'CHŁODZENIE'];
  kinds.forEach((kd, i) => { const x = 140 + i * 200, s = HS_T(i), k = P(t, s - 0.1, s + 0.2), hot = smoothHook(t, i);
    ctx.save(); ctx.globalAlpha = 0.35 + 0.65 * clamp(k * 1.5);
    panel(ctx, x - 82, 780, 164, 200, { r: 20, fill: 'rgba(16,18,21,0.94)', border: k > 0 ? hexA(OR, 0.25 + 0.6 * hot) : 'rgba(255,255,255,0.08)' });
    glyph(ctx, kd, x, 860, 86, k > 0 ? (hot > 0.2 ? OR : C.white) : '#4A4F57', 4);
    text(ctx, '0' + (i + 1), x, 815, { f: F.MONO, size: 17, color: k > 0 ? OR : '#4A4F57' });
    text(ctx, labs[i], x, 955, { f: F.MONO, size: 16, color: k > 0 ? LINE : '#4A4F57', ls: 1 });
    ctx.restore(); });
  hookScope(ctx, t, 1130, 1);
}
function smoothHook(t, i) { const s = HS_T(i); return t >= s && t < s + 0.6 ? 1 - P(t, s + 0.2, s + 0.6) : 0; }
function hookC(ctx, t) { // Financial Danger
  const m = cover(ctx, A.img.img_steam2, eio(P(t, 0, 4.2)), { fx: 0.62, fy: 0.5, z0: 1.12, z1: 1.04 });
  ctx.save(); steam(ctx, m, t, 0.9); ctx.restore(); hazard(ctx, m, t, [[0.417, 0.583], [0.79, 0.558]]);
  grade(ctx, { dark: 0.45, top: 1, bottom: 0.9 });
  text(ctx, 'TE DŹWIĘKI', 540, 520, { f: F.X, size: 126, color: C.white });
  text(ctx, 'MOGĄ KOSZTOWAĆ CIĘ', 540, 612, { f: F.B, size: 70, color: LINE, ls: 1 });
  text(ctx, 'TYSIĄCE', 540, 830, { f: F.X, size: 230, color: OR });
  ctx.fillStyle = RED; ctx.fillRect(540 - 220 * eo(P(t, 0.2, 0.8)), 862, 440 * eo(P(t, 0.2, 0.8)), 5);
  const kinds = ['disc', 'bearing', 'cv', 'belt', 'radiator'];
  kinds.forEach((kd, i) => { const x = 220 + i * 160, k = P(t, HS_T(i) - 0.1, HS_T(i) + 0.2), hot = smoothHook(t, i);
    ctx.save(); ctx.globalAlpha = 0.4 + 0.6 * clamp(k * 1.5); ctx.beginPath(); ctx.arc(x, 1060, 62, 0, 7); ctx.fillStyle = 'rgba(14,15,18,0.85)'; ctx.fill();
    ctx.lineWidth = 2.5; ctx.strokeStyle = k > 0 ? hexA(OR, 0.4 + 0.6 * hot) : 'rgba(255,255,255,0.1)'; ctx.stroke();
    glyph(ctx, kd, x, 1060, 64, k > 0 ? (hot > 0.2 ? OR : C.white) : '#4A4F57', 3.5); ctx.restore(); });
  hookScope(ctx, t, 1230, 1);
}
// zapowiedź piątej usterki + NAWET TYSIĄCE ZŁOTYCH
function teaserShot(ctx, t) {
  const m = cover(ctx, A.img.img_steam2, eio(P(t, 7.0, 10.9)), { fx: 0.62, fy: 0.5, z0: 1.22, z1: 1.04 });
  steam(ctx, m, t, 0.95); hazard(ctx, m, t, [[0.417, 0.583], [0.79, 0.558]]);
  const money = eio(P(t, 8.45, 8.9));
  grade(ctx, { dark: 0.1 + 0.45 * money, top: 0.9, bottom: 0.9 });
  const [hx, hy] = m.pt(0.66, 0.46), rk = P(t, 7.35, 7.7) * (1 - P(t, 8.4, 8.8));
  if (rk > 0) { ctx.save(); ctx.globalAlpha = clamp(rk * 1.5); ctx.beginPath(); ctx.arc(hx, hy, 34, 0, 7); ctx.fillStyle = 'rgba(12,13,16,0.85)'; ctx.fill(); ctx.lineWidth = 3; ctx.strokeStyle = OR; ctx.stroke();
    text(ctx, '05', hx, hy + 7, { f: F.MONO, size: 21, color: C.white }); const pr = (t * 0.9) % 1; ctx.beginPath(); ctx.arc(hx, hy, 34 + 60 * pr, 0, 7); ctx.strokeStyle = hexA(OR, 0.5 * (1 - pr)); ctx.lineWidth = 2; ctx.stroke(); ctx.restore(); }
  tagAI(ctx, 1 - money);
  // NAWET / TYSIĄCE / ZŁOTYCH – litery „tysięcy” wjeżdżają po kolei
  const out = P(t, 10.25, 10.55);
  mtext(ctx, 'NAWET', 540, 800, P(t, 8.46, 8.8), { f: F.B, size: 84, color: LINE, ls: 6 }, out);
  const word = 'TYSIĄCE', size = 214, ws = [...word].map(ch => tw(ctx, ch, F.X, size)), tot = ws.reduce((a, b) => a + b, 0); let x = 540 - tot / 2;
  ctx.save(); ctx.beginPath(); ctx.rect(0, 1010 - size * 1.0, W, size * 1.3); ctx.clip();
  [...word].forEach((ch, i) => { const k = P(t, 9.12 + i * 0.035, 9.12 + i * 0.035 + 0.3); if (k > 0 && out < 1) text(ctx, ch, x, 1010 + (1 - eo(k)) * size * 0.9 - eio(out) * size, { f: F.X, size, color: OR, align: 'left', alpha: clamp(k * 1.8) * (1 - out) }); x += ws[i]; });
  ctx.restore();
  mtext(ctx, 'ZŁOTYCH', 540, 1150, P(t, 9.55, 9.9), { f: F.X, size: 128, color: C.white }, out);
}

// =====================================================================
//  01 – HAMULCE
// =====================================================================
function brakeVidShot(ctx, t) {
  cover(ctx, clipImg('brake', t), P(t, 10.45, 15.4), { z0: 1.0, z1: 1.06, fy: 0.45 });
  const gap = P(t, FT(0) - 0.2, FT(0)) * (1 - P(t, FT(0) + 1.3, FT(0) + 1.6));
  grade(ctx, { dark: 0.08 + 0.25 * gap });
  ripple(ctx, t, 0, 470, 860, { r0: 50, spread: 300 });
  faultScope(ctx, t, 0); tagAI(ctx, 1 - gap);
}
function brakeCutShot(ctx, t) {
  studio(ctx);
  ctx.save(); ctx.translate(540, 800); ctx.scale(1.22, 1.22); ctx.translate(-540, -800);
  const yT = 560, yB = 1080, py0 = 700, py1 = 960;
  const cols = [{ cx: 330, worn: 0, lab: 'NOWY KLOCEK', col: LINE }, { cx: 770, worn: eio(P(t, 16.0, 16.6)), lab: 'ZUŻYTY KLOCEK', col: OR }];
  let tab = null;
  cols.forEach((c, i) => {
    const a = eo(P(t, 15.15 + i * 0.12, 15.55 + i * 0.12)); if (a <= 0) return;
    ctx.save(); ctx.globalAlpha *= a; ctx.translate(0, (1 - a) * 30);
    const dx = c.cx - 160, dw = 58;
    const g = ctx.createLinearGradient(dx, 0, dx + dw, 0); g.addColorStop(0, '#50565E'); g.addColorStop(0.5, '#C9CFD6'); g.addColorStop(1, '#5E646C');
    ctx.fillStyle = g; ctx.fillRect(dx, yT, dw, yB - yT);
    ctx.fillStyle = 'rgba(10,11,13,0.82)'; for (let y = yT + 18; y < yB - 24; y += 34) ctx.fillRect(dx + 19, y, dw - 38, 20);
    text(ctx, 'TARCZA', dx + dw / 2, yB + 40, { f: F.MONO, size: 18, color: '#8A8F98', ls: 2 });
    const fr = lerp(120, 26, c.worn), x1 = dx + dw + 4;
    // okładzina
    const fg = ctx.createLinearGradient(x1, 0, x1 + fr, 0); fg.addColorStop(0, '#4A433D'); fg.addColorStop(1, '#2E2925');
    rr(ctx, x1, py0, fr, py1 - py0, 6); ctx.fillStyle = fg; ctx.fill();
    ctx.fillStyle = 'rgba(255,255,255,0.10)'; for (let j = 0; j < 70; j++) { const u = hash(j * 1.7 + i), v = hash(j * 3.1 + i); if (u * 120 < fr - 6) ctx.fillRect(x1 + 3 + u * 120, py0 + 6 + v * (py1 - py0 - 12), 2.5, 2.5); }
    // płytka, tłoczek, jarzmo
    const bx = x1 + fr; ctx.fillStyle = '#8E959D'; rr(ctx, bx, py0 - 26, 26, py1 - py0 + 52, 4); ctx.fill();
    ctx.fillStyle = '#3F454D'; rr(ctx, bx + 26, 750, 66, 160, 10); ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,0.15)'; ctx.lineWidth = 1.5; ctx.stroke();
    ctx.strokeStyle = hexA(LINE, 0.35); ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(dx - 30, py0 - 70); ctx.lineTo(bx + 120, py0 - 70); ctx.lineTo(bx + 120, py1 + 70); ctx.lineTo(dx - 30, py1 + 70); ctx.stroke();
    // wskaźnik zużycia (blaszka) – dotyka tarczy, gdy okładzina się zetrze
    const tipX = Math.max(dx + dw, bx - 52); ctx.strokeStyle = '#C9CFD6'; ctx.lineWidth = 4; ctx.lineJoin = 'round';
    ctx.beginPath(); ctx.moveTo(bx + 4, py0 - 22); ctx.lineTo(bx - 10, py0 - 40); ctx.lineTo(tipX, py0 - 40); ctx.lineTo(tipX, py0 - 18); ctx.stroke();
    if (i === 1) tab = [tipX, py0 - 18];
    if (i === 1 && c.worn > 0.95) for (let r = 0; r < 3; r++) { const ph = (t * 1.8 + r / 3) % 1; ctx.beginPath(); ctx.arc(tipX, py0 - 18, 14 + 70 * ph, 0, 7); ctx.strokeStyle = hexA(OR, 0.7 * (1 - ph)); ctx.lineWidth = 2.5; ctx.stroke(); }
    // wymiar okładziny
    const yd = py1 + 56; ctx.strokeStyle = hexA(c.col, 0.9); ctx.lineWidth = 2; ctx.beginPath(); ctx.moveTo(x1, yd); ctx.lineTo(x1 + fr, yd); ctx.moveTo(x1, yd - 12); ctx.lineTo(x1, yd + 12); ctx.moveTo(x1 + fr, yd - 12); ctx.lineTo(x1 + fr, yd + 12); ctx.stroke();
    text(ctx, 'OKŁADZINA', x1 + 60, yd + 36, { f: F.MONO, size: 18, color: c.col, ls: 2 });
    text(ctx, c.lab, c.cx, 512, { f: F.MONO, size: 25, color: c.col, ls: 3 });
    ctx.restore();
  });
  ctx.restore();
  if (tab) tab = [540 + (tab[0] - 540) * 1.22, 800 + (tab[1] - 800) * 1.22];
  if (tab) callout(ctx, t, tab, 'WSKAŹNIK ZUŻYCIA', P(t, 16.7, 17.3), { side: -1, dx: 160, dy: -70, color: OR, out: P(t, 17.6, 17.9) });
  bigWords(ctx, t, [['KLOCKI', C.white, 16.5], ['HAMULCOWE', OR, 16.82]], 540, 1290, { size: 98, out: P(t, 17.7, 18.0) });
}
function discShot(ctx, t) {
  cover(ctx, A.img.img_disc_worn, P(t, 17.85, 22.9), { fx: 0.4, fy: 0.5, z0: 1.06, z1: 1.18 });
  grade(ctx, { dark: 0.2 }); tagAI(ctx, 1 - P(t, 19.1, 19.4));
  const ck = P(t, 19.15, 19.55); if (ck <= 0) return;
  const size = 104, gp = size * 0.24, wK = tw(ctx, 'KLOCKI', F.X, size), wP = tw(ctx, '+', F.X, size), wT = tw(ctx, 'TARCZE', F.X, size);
  const kT = eio(P(t, 21.5, 21.9)), tot = lerp(wK, wK + gp + wP + gp + wT, kT), x0 = 540 - tot / 2, cw = Math.max(tot, 420) + 130;
  ctx.save(); ctx.globalAlpha = clamp(ck * 1.5) * (1 - P(t, 22.1, 22.42)); ctx.translate(0, (1 - eo(ck)) * 40);
  panel(ctx, 540 - cw / 2, 880, cw, 250, { r: 26, fill: 'rgba(12,13,16,0.9)', border: kT > 0.5 ? hexA(OR, 0.5) : 'rgba(255,255,255,0.12)' });
  text(ctx, 'ZAKRES WYMIANY', 540, 938, { f: F.MONO, size: 22, color: '#9AA0A8', ls: 4 });
  mtext(ctx, 'KLOCKI', x0, 1068, P(t, 19.86, 20.2), { f: F.X, size, color: C.white, align: 'left' });
  mtext(ctx, '+', x0 + wK + gp, 1068, P(t, 21.55, 21.85), { f: F.X, size, color: '#9AA0A8', align: 'left' });
  mtext(ctx, 'TARCZE', x0 + wK + gp + wP + gp, 1068, P(t, 21.6, 21.95), { f: F.X, size, color: OR, align: 'left' });
  ctx.restore();
}

// =====================================================================
//  02 – ŁOŻYSKO KOŁA
// =====================================================================
const hwWheel = t => { const k = P(t, 22.38, 28.5); return [lerp(390, 450, k), lerp(1080, 1065, k)]; };
function highwayShot(ctx, t) {
  cover(ctx, clipImg('hw', t), P(t, 22.4, 28.9), { z0: 1.0, z1: 1.04 });
  const gap = P(t, FT(1) - 0.2, FT(1)) * (1 - P(t, FT(1) + 1.6, FT(1) + 2.0));
  grade(ctx, { dark: 0.08 + 0.22 * gap });
  const [wx, wy] = hwWheel(t); ripple(ctx, t, 1, wx, wy, { r0: 60, spread: 300 });
  // prędkościomierz + narastający szum
  const ga = P(t, 23.4, 23.8) * (1 - P(t, 26.3, 26.6));
  if (ga > 0) {
    const cx = 790, cy = 650, r = 150, sp = lerp(0.22, 0.88, eio(P(t, 24.3, 25.9)));
    ctx.save(); ctx.globalAlpha = ga; ctx.translate(0, (1 - eo(ga)) * 20);
    ctx.beginPath(); ctx.arc(cx, cy, r + 34, 0, 7); ctx.fillStyle = 'rgba(12,13,16,0.82)'; ctx.fill(); ctx.lineWidth = 1.5; ctx.strokeStyle = 'rgba(255,255,255,0.1)'; ctx.stroke();
    const a0 = Math.PI * 0.75, a1 = Math.PI * 2.25;
    for (let i = 0; i <= 20; i++) { const a = lerp(a0, a1, i / 20), r2 = i % 5 === 0 ? r - 22 : r - 12; ctx.strokeStyle = i / 20 <= sp ? OR : 'rgba(255,255,255,0.3)'; ctx.lineWidth = i % 5 === 0 ? 4 : 2;
      ctx.beginPath(); ctx.moveTo(cx + Math.cos(a) * r, cy + Math.sin(a) * r); ctx.lineTo(cx + Math.cos(a) * r2, cy + Math.sin(a) * r2); ctx.stroke(); }
    const an = lerp(a0, a1, sp); ctx.strokeStyle = C.white; ctx.lineWidth = 5; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(cx, cy); ctx.lineTo(cx + Math.cos(an) * (r - 30), cy + Math.sin(an) * (r - 30)); ctx.stroke();
    ctx.beginPath(); ctx.arc(cx, cy, 12, 0, 7); ctx.fillStyle = OR; ctx.fill();
    text(ctx, 'PRĘDKOŚĆ', cx, cy + 92, { f: F.MONO, size: 19, color: LINE, ls: 3 });
    const pts = []; for (let j = 0; j <= 120; j++) { const u = j / 120; pts.push([600 + 380 * u, 905 + Math.sin(u * 60 - t * 14) * (4 + 34 * sp) * Math.sin(Math.PI * u) * (0.75 + 0.25 * noise1(u * 9 + t * 3))]); }
    ctx.strokeStyle = OR; ctx.lineWidth = 3; poly(ctx, pts, 1);
    text(ctx, 'BUCZENIE', 790, 975, { f: F.MONO, size: 19, color: OR, ls: 3 });
    ctx.restore();
  }
  // obciążenie na zakręcie
  const ca = P(t, 26.55, 26.95) * (1 - P(t, FT(1) - 0.05, FT(1) + 0.25));
  if (ca > 0) cornerInset(ctx, t, ca);
  faultScope(ctx, t, 1); tagAI(ctx, 1 - gap);
}
function carTop(ctx, x, y, h, steer, s = 1, o = {}) {
  const { hl = -1, col = OR, alpha = 1 } = o;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(x, y); ctx.rotate(h + Math.PI / 2); ctx.scale(s, s);
  const wheel = (wx, wy, a, hot) => { ctx.save(); ctx.translate(wx, wy); ctx.rotate(a); rr(ctx, -17, -42, 34, 84, 8); ctx.fillStyle = hot ? hexA(col, 0.9) : '#15171A'; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = hot ? col : '#5E646C'; ctx.stroke(); ctx.restore(); };
  wheel(-124, -150, steer, hl === 0); wheel(124, -150, steer, hl === 1); wheel(-124, 150, 0, hl === 2); wheel(124, 150, 0, hl === 3);
  rr(ctx, -112, -228, 224, 456, 62); ctx.fillStyle = '#23272D'; ctx.fill(); ctx.lineWidth = 2.5; ctx.strokeStyle = hexA(LINE, 0.6); ctx.stroke();
  rr(ctx, -86, -86, 172, 230, 34); ctx.fillStyle = '#121418'; ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,0.12)'; ctx.stroke();
  ctx.strokeStyle = 'rgba(255,255,255,0.10)'; ctx.beginPath(); ctx.moveTo(-60, -210); ctx.quadraticCurveTo(0, -226, 60, -210); ctx.stroke();
  ctx.restore();
}
function cornerInset(ctx, t, a) {
  const x = 590, y = 450, w = 410, h = 470, cxp = x + w - 30, cyp = y + h - 30, R = 250;
  ctx.save(); ctx.globalAlpha = a; ctx.translate(0, (1 - eo(a)) * 24);
  panel(ctx, x, y, w, h, { r: 24, fill: 'rgba(12,13,16,0.88)', border: 'rgba(255,255,255,0.12)' });
  ctx.save(); rr(ctx, x, y, w, h, 24); ctx.clip();
  ctx.strokeStyle = 'rgba(255,255,255,0.22)'; ctx.lineWidth = 2; [R - 95, R + 95].forEach(rr2 => { ctx.beginPath(); ctx.arc(cxp, cyp, rr2, Math.PI, Math.PI * 1.5); ctx.stroke(); });
  ctx.setLineDash([16, 14]); ctx.lineDashOffset = -t * 40; ctx.beginPath(); ctx.arc(cxp, cyp, R, Math.PI, Math.PI * 1.5); ctx.stroke(); ctx.setLineDash([]);
  const th = Math.PI * 1.12 + 0.3 * eio(P(t, 26.6, 28.2)), px = cxp + Math.cos(th) * R, py = cyp + Math.sin(th) * R, hd = th + Math.PI / 2;
  carTop(ctx, px, py, hd, 0.32, 0.42, { hl: -1 });
  // obciążenie: kółka zewnętrzne (lewa strona przy skręcie w prawo)
  const fwd = [Math.cos(hd), Math.sin(hd)], lft = [Math.sin(hd), -Math.cos(hd)];
  [[-150, 0], [150, 2]].forEach(([fo]) => { const wx = px + fwd[0] * fo * 0.42 + lft[0] * 124 * 0.42, wy = py + fwd[1] * fo * 0.42 + lft[1] * 124 * 0.42;
    ctx.beginPath(); ctx.arc(wx, wy, 22 + 6 * Math.sin(t * 6), 0, 7); ctx.strokeStyle = hexA(OR, 0.9); ctx.lineWidth = 3; ctx.stroke();
    const ex = wx + lft[0] * 70, ey = wy + lft[1] * 70; ctx.beginPath(); ctx.moveTo(wx + lft[0] * 26, wy + lft[1] * 26); ctx.lineTo(ex, ey); ctx.stroke();
    ctx.fillStyle = OR; ctx.beginPath(); ctx.moveTo(ex + lft[0] * 14, ey + lft[1] * 14); ctx.lineTo(ex - lft[1] * 9, ey + lft[0] * 9); ctx.lineTo(ex + lft[1] * 9, ey - lft[0] * 9); ctx.closePath(); ctx.fill(); });
  ctx.restore();
  text(ctx, 'ZAKRĘT', x + 30, y + 52, { f: F.MONO, size: 20, color: '#9AA0A8', align: 'left', ls: 3 });
  text(ctx, 'ZMIANA OBCIĄŻENIA', x + 30, y + h - 30, { f: F.MONO, size: 20, color: OR, align: 'left', ls: 2 });
  ctx.restore();
}
function bearingShot(ctx, t) {
  studio(ctx);
  const cx = 540, cy = 790, k = eo(P(t, 28.42, 29.1)), rot = t * 2.6;
  ctx.save(); ctx.translate(cx, cy); const sc = lerp(0.82, 1, k); ctx.scale(sc, sc);
  // kołnierz piasty
  let g = ctx.createRadialGradient(0, -60, 60, 0, 0, 300); g.addColorStop(0, '#3A3F46'); g.addColorStop(1, '#1C1F23');
  ctx.beginPath(); ctx.arc(0, 0, 296, 0, 7); ctx.fillStyle = g; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = 'rgba(255,255,255,0.14)'; ctx.stroke();
  for (let i = 0; i < 5; i++) { const a = rot + i * Math.PI * 2 / 5, x = Math.cos(a) * 248, y = Math.sin(a) * 248;
    const sg = ctx.createRadialGradient(x - 8, y - 8, 2, x, y, 30); sg.addColorStop(0, '#D7DCE2'); sg.addColorStop(1, '#6C737B'); ctx.beginPath(); ctx.arc(x, y, 28, 0, 7); ctx.fillStyle = sg; ctx.fill();
    ctx.beginPath(); ctx.arc(x, y, 11, 0, 7); ctx.fillStyle = '#2A2E33'; ctx.fill(); }
  // pierścień zewnętrzny (nieruchomy)
  g = ctx.createRadialGradient(0, 0, 168, 0, 0, 212); g.addColorStop(0, '#9EA5AD'); g.addColorStop(0.5, '#D5DAE0'); g.addColorStop(1, '#6E757D');
  ctx.beginPath(); ctx.arc(0, 0, 212, 0, 7); ctx.arc(0, 0, 176, 0, 7, true); ctx.fillStyle = g; ctx.fill();
  // strefa zużycia na bieżni
  const wz0 = -0.75, wz1 = 0.15, hot = 0.65 + 0.35 * Math.max(Math.sin(t * 5) * 0.5 + 0.5, smoothEnv(1, t));
  ctx.save(); ctx.shadowColor = OR; ctx.shadowBlur = 24; ctx.strokeStyle = hexA(OR, hot); ctx.lineWidth = 7; ctx.beginPath(); ctx.arc(0, 0, 179, wz0, wz1); ctx.stroke(); ctx.restore();
  ctx.fillStyle = 'rgba(30,20,12,0.85)'; for (let j = 0; j < 26; j++) { const a = lerp(wz0, wz1, hash(j * 2.1)), r = 182 + hash(j * 4.3) * 24; ctx.beginPath(); ctx.arc(Math.cos(a) * r, Math.sin(a) * r, 2 + hash(j) * 2.5, 0, 7); ctx.fill(); }
  // pierścień wewnętrzny + kulki + koszyk
  g = ctx.createRadialGradient(0, 0, 110, 0, 0, 142); g.addColorStop(0, '#6E757D'); g.addColorStop(0.5, '#CDD2D8'); g.addColorStop(1, '#8E959D');
  ctx.beginPath(); ctx.arc(0, 0, 142, 0, 7); ctx.arc(0, 0, 108, 0, 7, true); ctx.fillStyle = g; ctx.fill();
  ctx.strokeStyle = 'rgba(255,255,255,0.18)'; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(0, 0, 159, 0, 7); ctx.stroke();
  for (let i = 0; i < 13; i++) { const a = rot * 0.42 + i * Math.PI * 2 / 13, x = Math.cos(a) * 159, y = Math.sin(a) * 159, an = ((a % (Math.PI * 2)) + Math.PI * 3) % (Math.PI * 2) - Math.PI, inZ = an > wz0 && an < wz1;
    const bg = ctx.createRadialGradient(x - 5, y - 6, 1, x, y, 17); bg.addColorStop(0, '#FFFFFF'); bg.addColorStop(1, inZ ? '#B0703A' : '#7C838B');
    ctx.beginPath(); ctx.arc(x, y, 16.5, 0, 7); ctx.fillStyle = bg; ctx.fill(); if (inZ) { ctx.strokeStyle = hexA(OR, 0.9); ctx.lineWidth = 2; ctx.stroke(); } }
  // wielowypust
  ctx.save(); ctx.rotate(rot); ctx.beginPath(); for (let i = 0; i < 48; i++) { const a = i * Math.PI * 2 / 48, r = i % 2 ? 72 : 82; ctx.lineTo(Math.cos(a) * r, Math.sin(a) * r); } ctx.closePath();
  ctx.fillStyle = '#3B4047'; ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,0.2)'; ctx.lineWidth = 1.5; ctx.stroke(); ctx.beginPath(); ctx.arc(0, 0, 30, 0, 7); ctx.fillStyle = '#16181B'; ctx.fill(); ctx.restore();
  // drgania przy strefie zużycia
  for (let i = 0; i < 3; i++) { const ph = (t * 1.4 + i / 3) % 1; ctx.strokeStyle = hexA(OR, 0.55 * (1 - ph)); ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(0, 0, 306 + ph * 70, -0.55, -0.05); ctx.stroke(); }
  ctx.restore();
  const L = (p, s, a0, o) => callout(ctx, t, p, s, P(t, a0, a0 + 0.5), { ...o, out: P(t, 31.1, 31.4) });
  L([cx - 205 * sc, cy - 40], 'BIEŻNIA', 28.9, { side: -1, dx: 120, dy: -180, color: LINE });
  L([cx + Math.cos(0.9) * 159 * sc, cy + Math.sin(0.9) * 159 * sc], 'KULKI', 29.1, { side: 1, dx: 260, dy: 170, color: LINE });
  warnChip(ctx, 'MOŻLIWE ZUŻYCIE ŁOŻYSKA', 540, 1135, P(t, 29.62, 30.0) * (1 - P(t, 31.15, 31.4)));
  bigWords(ctx, t, [['ŁOŻYSKO', C.white, 30.6], ['KOŁA', OR, 31.05]], 540, 1282, { size: 96, out: P(t, 31.2, 31.45) });
}

// =====================================================================
//  03 – PRZEGUB
// =====================================================================
function wheelLockShot(ctx, t) {
  cover(ctx, A.img.img_wheel_lock, P(t, 31.4, 34.1), { fx: 0.42, fy: 0.62, z0: 1.04, z1: 1.14 });
  grade(ctx); tagAI(ctx);
}
const CVP = [1000, 1030], CVR = 520;
function cvState(t) { const th = Math.PI + (38 * Math.PI / 180) * eio(P(t, 33.7, 36.95)), x = CVP[0] + Math.cos(th) * CVR, y = CVP[1] + Math.sin(th) * CVR, h = th + Math.PI / 2;
  const f = [Math.cos(h), Math.sin(h)], l = [Math.sin(h), -Math.cos(h)]; return { x, y, h, th, wheel: [x + f[0] * 150 + l[0] * 124, y + f[1] * 150 + l[1] * 124] }; }
function clickTimes(t) { // pseudo-kliknięcia przy ruszaniu + prawdziwe z dźwięku w luce
  const out = []; for (let c = 33.95; c < FT(2) - 0.1; c += 0.34) out.push(c); CLICKS.forEach(c => out.push(FT(2) + c)); return out; }
function cvTopShot(ctx, t) {
  studio(ctx);
  ctx.save(); ctx.strokeStyle = 'rgba(255,255,255,0.16)'; ctx.lineWidth = 2; [CVR - 240, CVR + 240].forEach(r => { ctx.beginPath(); ctx.arc(CVP[0], CVP[1], r, Math.PI * 0.92, Math.PI * 1.6); ctx.stroke(); });
  ctx.setLineDash([22, 18]); ctx.beginPath(); ctx.arc(CVP[0], CVP[1], CVR, Math.PI * 0.92, Math.PI * 1.6); ctx.stroke(); ctx.setLineDash([]); ctx.restore();
  const s = cvState(t), s0 = cvState(33.7);
  // ślad koła zewnętrznego
  const rW = Math.hypot(s.wheel[0] - CVP[0], s.wheel[1] - CVP[1]), a0 = Math.atan2(s0.wheel[1] - CVP[1], s0.wheel[0] - CVP[0]), a1 = Math.atan2(s.wheel[1] - CVP[1], s.wheel[0] - CVP[0]);
  if (a1 > a0 + 0.01) { ctx.save(); ctx.strokeStyle = hexA(OR, 0.6); ctx.lineWidth = 3; ctx.setLineDash([8, 10]); ctx.beginPath(); ctx.arc(CVP[0], CVP[1], rW, a0, a1); ctx.stroke(); ctx.restore(); }
  carTop(ctx, s.x, s.y, s.h, 0.42, 1, { hl: 0 });
  for (const c of clickTimes(t)) { const ph = P(t, c, c + 0.4); if (ph > 0 && ph < 1) { ctx.beginPath(); ctx.arc(s.wheel[0], s.wheel[1], 50 + 90 * eo(ph), 0, 7); ctx.strokeStyle = hexA(OR, 0.85 * (1 - ph)); ctx.lineWidth = 3; ctx.stroke(); } }
  callout(ctx, t, s.wheel, 'SKRĘCONE KOŁA', P(t, 34.25, 34.8), { side: -1, dx: 130, dy: -150, color: OR, out: P(t, 35.6, 35.9) });
  faultScope(ctx, t, 2);
}
function cvCutShot(ctx, t) {
  studio(ctx);
  const k = eo(P(t, 36.85, 37.4)), J = [600, 800], sy = 800, alpha = (17 * Math.PI / 180) * eio(P(t, 37.15, 38.0)), spin = t * 4;
  ctx.save(); ctx.globalAlpha *= k; ctx.translate(0, (1 - k) * 30);
  // półoś
  let g = ctx.createLinearGradient(0, sy - 22, 0, sy + 22); g.addColorStop(0, '#6E757D'); g.addColorStop(0.45, '#D5DAE0'); g.addColorStop(1, '#50565E');
  ctx.fillStyle = g; rr(ctx, 70, sy - 22, J[0] - 70, 44, 8); ctx.fill();
  ctx.save(); rr(ctx, 70, sy - 22, J[0] - 70, 44, 8); ctx.clip(); ctx.fillStyle = 'rgba(255,255,255,0.18)'; for (let i = 0; i < 16; i++) { const x = 70 + ((i * 44 + spin * 40) % 704); ctx.fillRect(x, sy - 22, 5, 44); } ctx.restore();
  // osłona (miech) – przekrój
  const bx0 = 380, bx1 = 548, rp = x => lerp(34, 92, (x - bx0) / (bx1 - bx0)) + 15 * Math.pow(Math.sin((x - bx0) / (bx1 - bx0) * Math.PI * 4.5), 2);
  const top = [], bot = []; for (let x = bx0; x <= bx1; x += 3) { top.push([x, sy - rp(x)]); bot.push([x, sy + rp(x)]); }
  ctx.beginPath(); top.forEach(([x, y], i) => (i ? ctx.lineTo(x, y) : ctx.moveTo(x, y))); bot.slice().reverse().forEach(([x, y]) => ctx.lineTo(x, y)); ctx.closePath();
  ctx.fillStyle = 'rgba(30,32,36,0.6)'; ctx.fill(); ctx.strokeStyle = '#6A7078'; ctx.lineWidth = 2.5; ctx.stroke();
  // część zewnętrzna (obudowa, czop, piasta) – przegina się o kąt alpha
  ctx.save(); ctx.translate(J[0], J[1]); ctx.rotate(-alpha);
  g = ctx.createLinearGradient(0, -130, 0, 130); g.addColorStop(0, '#7C838B'); g.addColorStop(0.4, '#D5DAE0'); g.addColorStop(1, '#5A6068');
  ctx.beginPath(); ctx.arc(0, 0, 128, -1.95, 1.95); ctx.arc(0, 0, 98, 1.95, -1.95, true); ctx.closePath(); ctx.fillStyle = g; ctx.fill();
  ctx.fillStyle = g; rr(ctx, 118, -34, 130, 68, 10); ctx.fill();
  rr(ctx, 240, -180, 38, 360, 10); ctx.fillStyle = '#9EA5AD'; ctx.fill(); ctx.fillStyle = '#5A6068'; for (let i = -2; i <= 2; i++) ctx.fillRect(278, i * 64 - 8, 20, 16);
  ctx.restore();
  // bieżnia wewnętrzna + koszyk + kulki (płaszczyzna dwusiecznej: alpha/2)
  ctx.save(); ctx.translate(J[0], J[1]);
  ctx.beginPath(); ctx.arc(0, 0, 50, 0, 7); g = ctx.createRadialGradient(-12, -14, 4, 0, 0, 52); g.addColorStop(0, '#E2E6EA'); g.addColorStop(1, '#6E757D'); ctx.fillStyle = g; ctx.fill();
  ctx.rotate(-alpha / 2);
  ctx.strokeStyle = 'rgba(255,255,255,0.25)'; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(0, 0, 74, -1.9, -1.24); ctx.stroke(); ctx.beginPath(); ctx.arc(0, 0, 74, 1.24, 1.9); ctx.stroke();
  const cl = Math.max(...clickTimes(t).map(c => (t >= c && t < c + 0.35 ? 1 - (t - c) / 0.35 : 0)), 0, Math.max(0, Math.sin(t * 9)) * P(t, 37.5, 38.0));
  [[0, -74], [0, 74]].forEach(([x, y]) => { const bg = ctx.createRadialGradient(x - 6, y - 7, 1, x, y, 23); bg.addColorStop(0, '#FFFFFF'); bg.addColorStop(1, mix('#7C838B', OR, cl));
    ctx.beginPath(); ctx.arc(x, y, 22, 0, 7); ctx.fillStyle = bg; ctx.fill(); if (cl > 0.05) { ctx.beginPath(); ctx.arc(x, y, 22 + 26 * cl, 0, 7); ctx.strokeStyle = hexA(OR, 0.6 * cl); ctx.lineWidth = 2.5; ctx.stroke(); } });
  ctx.restore(); ctx.restore();
  const ball = [J[0] - Math.sin(alpha / 2) * 74, J[1] - Math.cos(alpha / 2) * 74];
  const L = (p, s, a0, o) => callout(ctx, t, p, s, P(t, a0, a0 + 0.5), { ...o, out: P(t, 39.15, 39.45) });
  L([230, sy - 22], 'PÓŁOŚ', 37.0, { side: 1, dx: 40, dy: -170, color: LINE });
  L([470, sy + rp(470)], 'OSŁONA PRZEGUBU', 37.25, { side: -1, dx: 60, dy: 190, color: LINE });
  L(ball, 'KULKI', 37.45, { side: 1, dx: 200, dy: -210, color: OR });
  warnChip(ctx, 'MOŻLIWE ZUŻYCIE PRZEGUBU', 540, 1135, P(t, 37.5, 37.9) * (1 - P(t, 39.15, 39.4)));
  const pk = P(t, 38.5, 38.95), po = P(t, 39.15, 39.4);
  if (pk > 0 && po < 1) { ctx.save(); ctx.beginPath(); ctx.rect(80, 1170, 920, 160); ctx.clip(); text(ctx, 'PRZEGUB', 540 - (1 - eo(pk)) * 300, 1285 - eio(po) * 130, { f: F.X, size: 118, color: C.white, alpha: clamp(pk * 1.6) * (1 - po) });
    ctx.fillStyle = OR; ctx.fillRect(540 - 160, 1302 - eio(po) * 130, 320 * eo(P(t, 38.7, 39.1)), 6); ctx.restore(); }
}
function towShot(ctx, t) {
  cover(ctx, A.img.img_towtruck, P(t, 39.35, 42.1), { fx: 0.48, fy: 0.45, z0: 1.12, z1: 1.22 });
  grade(ctx, { dark: 0.15 }); tagAI(ctx, 1 - P(t, 40.4, 40.6));
  mtext(ctx, 'HOLOWANIE', 540, 1240, P(t, 40.5, 40.85), { f: F.X, size: 136, color: C.white }, P(t, 41.4, 41.65));
  ctx.fillStyle = OR; const u = eo(P(t, 40.7, 41.1)) * (1 - P(t, 41.4, 41.65)); ctx.fillRect(540 - 200 * u, 1262, 400 * u, 6);
}

// =====================================================================
//  04 – PASEK OSPRZĘTU
// =====================================================================
function bayShot(ctx, t) {
  cover(ctx, A.img.img_engine_bay, P(t, 41.65, 45.95), { fx: 0.5, fy: 0.5, z0: 1.24, z1: 1.32 });
  grade(ctx, { dark: 0.12, bottom: 0.97 }); tagAI(ctx);
  const sk = P(t, 44.34, 44.7) * (1 - P(t, 45.4, 45.65));
  if (sk > 0) { ctx.save(); ctx.globalAlpha = clamp(sk * 1.5); ctx.translate(0, (1 - eo(sk)) * 20);
    const w = 470; panel(ctx, 540 - w / 2, 1120, w, 110, { r: 55, fill: 'rgba(12,13,16,0.9)', border: hexA(BLUE, 0.7) });
    ctx.save(); ctx.translate(390, 1175); ctx.rotate(t * 0.4); glyph(ctx, 'snow', 0, 0, 64, BLUE, 4); ctx.restore();
    text(ctx, 'ZIMNY SILNIK', 440, 1196, { f: F.X, size: 60, color: C.white, align: 'left' }); ctx.restore(); }
}
function beltPhotoShot(ctx, t) {
  const m = cover(ctx, A.img.img_belt, P(t, 45.55, 47.2), { fx: 0.62, fy: 0.55, z0: 1.12, z1: 1.3 });
  const gap = P(t, FT(3) - 0.2, FT(3)); grade(ctx, { dark: 0.1 + 0.2 * gap });
  const [x, y] = m.pt(0.52, 0.42); ripple(ctx, t, 3, x, y, { r0: 40, spread: 260 });
  faultScope(ctx, t, 3); tagAI(ctx, 1 - gap);
}
// geometria paska: pętla zgodnie z ruchem wskazówek zegara; s=+1 koło wewnątrz pętli, −1 na zewnątrz (napinacz)
const PUL = { crank: { c: [470, 950], r: 104, s: 1 }, alt: { c: [320, 560], r: 56, s: 1 }, tens: { c: [560, 490], r: 42, s: -1 }, pump: { c: [800, 585], r: 66, s: 1 }, ac: { c: [820, 905], r: 78, s: 1 } };
const ORDER = ['crank', 'alt', 'tens', 'pump', 'ac'];
function tangent(A1, B1) {
  const D = [B1.c[0] - A1.c[0], B1.c[1] - A1.c[1]], L = Math.hypot(...D), d = [D[0] / L, D[1] / L], mR = [-d[1], d[0]];
  const k = (B1.s * B1.r - A1.s * A1.r) / L, q = Math.sqrt(1 - k * k), nR = [k * d[0] + q * mR[0], k * d[1] + q * mR[1]];
  return [[A1.c[0] - A1.s * A1.r * nR[0], A1.c[1] - A1.s * A1.r * nR[1]], [B1.c[0] - B1.s * B1.r * nR[0], B1.c[1] - B1.s * B1.r * nR[1]]];
}
function beltPath(pul) {
  const segs = ORDER.map((n, i) => tangent(pul[n], pul[ORDER[(i + 1) % ORDER.length]])), pts = [];
  ORDER.forEach((n, i) => {
    const p = pul[n], inc = segs[(i - 1 + ORDER.length) % ORDER.length][1], out = segs[i][0];
    let a0 = Math.atan2(inc[1] - p.c[1], inc[0] - p.c[0]), a1 = Math.atan2(out[1] - p.c[1], out[0] - p.c[0]);
    if (p.s > 0) { while (a1 < a0) a1 += Math.PI * 2; } else { while (a1 > a0) a1 -= Math.PI * 2; }
    const n2 = Math.max(4, Math.ceil(Math.abs(a1 - a0) * p.r / 8)); for (let j = 0; j <= n2; j++) { const a = lerp(a0, a1, j / n2); pts.push([p.c[0] + Math.cos(a) * p.r, p.c[1] + Math.sin(a) * p.r]); }
  });
  pts.push(pts[0]); return pts;
}
function pulley(ctx, p, ang, o = {}) {
  const { hot = 0, label } = o, [x, y] = p.c, r = p.r;
  ctx.save(); ctx.translate(x, y);
  const g = ctx.createRadialGradient(-r * 0.3, -r * 0.35, r * 0.1, 0, 0, r); g.addColorStop(0, '#59606A'); g.addColorStop(1, '#23272C');
  ctx.beginPath(); ctx.arc(0, 0, r - 6, 0, 7); ctx.fillStyle = g; ctx.fill();
  ctx.strokeStyle = 'rgba(255,255,255,0.14)'; ctx.lineWidth = 1.5; [0.8, 0.62].forEach(f => { ctx.beginPath(); ctx.arc(0, 0, r * f, 0, 7); ctx.stroke(); });
  ctx.rotate(ang); for (let i = 0; i < (r > 70 ? 5 : 3); i++) { const a = i * Math.PI * 2 / (r > 70 ? 5 : 3); ctx.beginPath(); ctx.arc(Math.cos(a) * r * 0.46, Math.sin(a) * r * 0.46, r * 0.11, 0, 7); ctx.fillStyle = '#121418'; ctx.fill(); }
  ctx.fillStyle = OR; ctx.fillRect(r * 0.62, -3, r * 0.22, 6);
  ctx.beginPath(); for (let i = 0; i < 6; i++) { const a = i * Math.PI / 3; ctx.lineTo(Math.cos(a) * r * 0.2, Math.sin(a) * r * 0.2); } ctx.closePath(); ctx.fillStyle = '#9EA5AD'; ctx.fill();
  ctx.restore();
  if (hot > 0) { ctx.save(); ctx.shadowColor = OR; ctx.shadowBlur = 26; ctx.strokeStyle = hexA(OR, hot); ctx.lineWidth = 5; ctx.beginPath(); ctx.arc(x, y, r + 10, 0, 7); ctx.stroke(); ctx.restore(); }
}
function beltShot(ctx, t) {
  studio(ctx);
  const k = eo(P(t, 46.8, 47.3)), wob = (noise1(t * 7) - 0.5) * 10 * P(t, 48.9, 49.4), arm = [690, 400];
  const pul = { ...PUL, tens: { ...PUL.tens, c: [PUL.tens.c[0] + wob * 0.5, PUL.tens.c[1] + wob] } };
  const v = 380, pos = v * t, slipT = Math.max(P(t, 46.75, 47.0) * (1 - P(t, 48.0, 48.4)), smoothEnv(3, t));
  ctx.save(); ctx.globalAlpha *= k;
  // ramię napinacza
  const tensHot = P(t, 49.05, 49.4);
  ctx.strokeStyle = mix('#7C838B', OR, tensHot); ctx.lineWidth = 26; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(...arm); ctx.lineTo(...pul.tens.c); ctx.stroke();
  ctx.beginPath(); ctx.arc(arm[0], arm[1], 22, 0, 7); ctx.fillStyle = '#3B4047'; ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,0.2)'; ctx.lineWidth = 2; ctx.stroke();
  // sprężyna
  ctx.strokeStyle = hexA(LINE, 0.5); ctx.lineWidth = 2.5; ctx.beginPath(); for (let i = 0; i <= 14; i++) { const u = i / 14; ctx.lineTo(lerp(arm[0] + 30, 900, u), arm[1] - 10 + (i % 2 ? -12 : 12) * (i > 0 && i < 14)); } ctx.stroke();
  // koła
  const labs = { crank: 'WAŁ KORBOWY', alt: 'ALTERNATOR', pump: 'POMPA CIECZY', ac: 'SPRĘŻARKA KLIMATYZACJI', tens: '' };
  ORDER.forEach(n => { const p = pul[n], extra = n === 'crank' ? slipT * t * 9 : 0; pulley(ctx, p, p.s * pos / p.r + extra, { hot: n === 'crank' ? slipT * 0.9 : n === 'tens' ? tensHot * 0.9 : 0 }); });
  // pasek
  const path = beltPath(pul);
  ctx.lineJoin = 'round'; ctx.strokeStyle = '#121316'; ctx.lineWidth = 18; poly(ctx, path, 1);
  ctx.strokeStyle = '#4A4F57'; ctx.lineWidth = 10; ctx.setLineDash([10, 9]); ctx.lineDashOffset = -pos * (1 - 0.35 * slipT); poly(ctx, path, 1); ctx.setLineDash([]);
  const beltHot = P(t, 47.72, 48.1) * (1 - P(t, 49.0, 49.3));
  if (beltHot > 0) { ctx.save(); ctx.shadowColor = OR; ctx.shadowBlur = 20; ctx.strokeStyle = hexA(OR, 0.85 * beltHot); ctx.lineWidth = 4; poly(ctx, path, 1); ctx.restore(); }
  // poślizg na kole wału
  if (slipT > 0.05) { const c = pul.crank.c; for (let i = 0; i < 3; i++) { const ph = (t * 2 + i / 3) % 1; ctx.strokeStyle = hexA(OR, 0.6 * slipT * (1 - ph)); ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(c[0], c[1], pul.crank.r + 16 + ph * 50, Math.PI * 0.55, Math.PI * 1.15); ctx.stroke(); } }
  ctx.restore();
  ORDER.forEach((n, i) => { if (!labs[n]) return; const p = pul[n], sd = p.c[0] < 540 ? -1 : 1;
    const yy = n === 'crank' ? p.c[1] + p.r + 26 : n === 'alt' ? p.c[1] - p.r - 24 : n === 'pump' ? p.c[1] - p.r - 24 : p.c[1] + p.r + 30;
    text(ctx, labs[n], p.c[0], yy, { f: F.MONO, size: 17, color: '#9AA0A8', ls: 2, alpha: k * P(t, 47.0 + i * 0.08, 47.3 + i * 0.08) }); });
  if (slipT > 0.3) text(ctx, 'POŚLIZG', PUL.crank.c[0] - 200, PUL.crank.c[1] + 10, { f: F.MONO, size: 20, color: OR, ls: 3, alpha: slipT });
  callout(ctx, t, pul.tens.c, 'NAPINACZ', P(t, 49.1, 49.6), { side: 1, dx: 160, dy: 90, color: OR });
  // PASEK OSPRZĘTU – podkreślenie jak bieżący pasek
  const pk = P(t, 47.72, 48.1), po = P(t, 49.0, 49.3), ys = 1282;
  if (pk > 0 && po < 1) {
    mtext(ctx, 'PASEK OSPRZĘTU', 540, ys, pk, { f: F.X, size: 104, color: C.white }, po);
    const w = tw(ctx, 'PASEK OSPRZĘTU', F.X, 104) * eo(P(t, 47.9, 48.4)); ctx.save(); ctx.globalAlpha = 1 - po; ctx.fillStyle = '#1A1C20'; ctx.fillRect(540 - w / 2, ys + 18, w, 12);
    ctx.beginPath(); ctx.rect(540 - w / 2, ys + 18, w, 12); ctx.clip(); ctx.fillStyle = OR; for (let x = -40; x < w + 40; x += 22) ctx.fillRect(540 - w / 2 + x + ((t * 160) % 22), ys + 20, 11, 8); ctx.restore();
  }
  const nk = P(t, 49.1, 49.5);
  if (nk > 0) { ctx.save(); const sx = lerp(1.14, 1, eo(nk)); ctx.translate(540, ys); ctx.scale(sx, 1); text(ctx, 'NAPINACZ', 0, 0, { f: F.X, size: 120, color: OR, alpha: clamp(nk * 1.8) * (1 - P(t, 49.75, 49.95)) }); ctx.restore(); }
  chip(ctx, 'TO NIE PASEK ROZRZĄDU', 540, 1150, { k: P(t, 48.2, 48.5) * (1 - P(t, 49.75, 49.95)), color: '#9AA0A8', size: 24, f: F.MONO, ls: 2, fill: 0.06 });
}

// =====================================================================
//  05 – UKŁAD CHŁODZENIA
// =====================================================================
const HAZ = [[0.417, 0.583], [0.79, 0.558]];
function steamShot(ctx, t) {
  const m = cover(ctx, A.img.img_steam2, P(t, 49.95, 55.5), { fx: 0.6, fy: 0.5, z0: 1.0, z1: 1.09 });
  const gap = P(t, FT(4) - 0.2, FT(4)) * (1 - P(t, FT(4) + 1.4, FT(4) + 1.8));
  steam(ctx, m, t, 0.75 + 0.5 * Math.max(gap, smoothEnv(4, t))); hazard(ctx, m, t, HAZ);
  grade(ctx, { dark: 0.06 + 0.2 * gap });
  const [x, y] = m.pt(0.66, 0.44); ripple(ctx, t, 4, x, y, { r0: 60, spread: 280, col: OR });
  const chips = [['SYK', 51.12], ['SŁODKI ZAPACH', 52.36], ['PARA', 53.5]], out = P(t, FT(4) + 1.3, FT(4) + 1.6);
  const wsz = chips.map(c => tw(ctx, c[0], F.S, 32, 2.5) + 32 * 1.2), tot = wsz.reduce((a, b) => a + b, 0) + 2 * 22; let cx = 540 - tot / 2;
  chips.forEach(([l, ts], i) => { chip(ctx, l, cx + wsz[i] / 2, 1060, { k: P(t, ts, ts + 0.3), color: i === 2 ? OR : C.white, size: 32, alpha: 1 - out, fill: 0.1 }); cx += wsz[i] + 22; });
  faultScope(ctx, t, 4); tagAI(ctx, 1 - gap);
}
function bez(p0, c1, c2, p1, u) { const v = 1 - u; return [v * v * v * p0[0] + 3 * v * v * u * c1[0] + 3 * v * u * u * c2[0] + u * u * u * p1[0], v * v * v * p0[1] + 3 * v * v * u * c1[1] + 3 * v * u * u * c2[1] + u * u * u * p1[1]]; }
function coolingShot(ctx, t) {
  studio(ctx);
  const k = eo(P(t, 55.1, 55.6));
  ctx.save(); ctx.globalAlpha *= k;
  // silnik
  panel(ctx, 110, 600, 330, 380, { r: 30, fill: '#1E2126', border: 'rgba(255,255,255,0.14)' });
  for (let i = 0; i < 4; i++) { ctx.beginPath(); ctx.arc(170 + i * 70, 820, 26, 0, 7); ctx.strokeStyle = 'rgba(255,255,255,0.12)'; ctx.lineWidth = 2; ctx.stroke(); }
  ctx.fillStyle = 'rgba(237,166,63,0.10)'; rr(ctx, 130, 620, 290, 120, 20); ctx.fill();
  text(ctx, 'SILNIK', 275, 940, { f: F.MONO, size: 22, color: '#9AA0A8', ls: 4 });
  // chłodnica
  panel(ctx, 650, 560, 300, 470, { r: 16, fill: '#1A1D21', border: 'rgba(255,255,255,0.16)' });
  ctx.fillStyle = 'rgba(255,255,255,0.07)'; for (let x = 672; x < 930; x += 14) ctx.fillRect(x, 610, 2, 370);
  ctx.fillStyle = '#2A2E34'; rr(ctx, 650, 560, 300, 46, 14); ctx.fill(); rr(ctx, 650, 984, 300, 46, 14); ctx.fill();
  // zbiornik wyrównawczy
  rr(ctx, 470, 440, 150, 112, 18); ctx.fillStyle = 'rgba(100,169,222,0.10)'; ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,0.3)'; ctx.lineWidth = 2; ctx.stroke();
  ctx.fillStyle = hexA(BLUE, 0.55); rr(ctx, 474, 500, 142, 48, 12); ctx.fill(); ctx.fillStyle = '#8E959D'; rr(ctx, 520, 424, 50, 18, 5); ctx.fill();
  // przewody
  const up = [[440, 660], [540, 600], [590, 590], [650, 610]], lo = [[650, 990], [590, 1050], [520, 1010], [440, 930]], tk = [[600, 552], [620, 580], [640, 590], [690, 560]];
  [[up, '#4A3A2A'], [lo, '#243445'], [tk, '#2A2E34']].forEach(([b, c], i) => { ctx.strokeStyle = c; ctx.lineWidth = i === 2 ? 10 : 26; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(...b[0]); ctx.bezierCurveTo(...b[1], ...b[2], ...b[3]); ctx.stroke(); });
  for (let i = 0; i < 9; i++) { const u = ((t * 0.55 + i / 9) % 1); const [x, y] = bez(...up, u); ctx.beginPath(); ctx.arc(x, y, 6, 0, 7); ctx.fillStyle = OR; ctx.fill();
    const [x2, y2] = bez(...lo, u); ctx.beginPath(); ctx.arc(x2, y2, 6, 0, 7); ctx.fillStyle = BLUE; ctx.fill(); }
  for (let i = 0; i < 6; i++) { const u = ((t * 0.35 + i / 6) % 1); ctx.fillStyle = hexA(mix(OR, BLUE, u), 0.6); ctx.fillRect(690 + i * 40, lerp(620, 975, u), 4, 22); }
  // wyciek
  const L = bez(...lo, 0.18), lk = P(t, 55.85, 56.2);
  if (lk > 0) {
    ctx.beginPath(); ctx.arc(L[0], L[1], 20 + 4 * Math.sin(t * 6), 0, 7); ctx.strokeStyle = hexA(RED, 0.9 * lk); ctx.lineWidth = 3; ctx.stroke();
    for (let i = 0; i < 3; i++) { const ph = ((t - 55.85) * 1.4 + i / 3) % 1; if (t - 55.85 < i / 3 / 1.4) continue; const y = L[1] + 16 + ph * 110;
      ctx.fillStyle = hexA(BLUE, 0.9 * (1 - ph * 0.5)); ctx.beginPath(); ctx.moveTo(L[0], y - 12); ctx.bezierCurveTo(L[0] + 8, y - 2, L[0] + 8, y + 8, L[0], y + 8); ctx.bezierCurveTo(L[0] - 8, y + 8, L[0] - 8, y - 2, L[0], y - 12); ctx.fill(); }
    const pw = 50 + 50 * eo(P(t, 56.0, 57.4)); ctx.fillStyle = hexA(BLUE, 0.35); ctx.beginPath(); ctx.ellipse(L[0], L[1] + 140, pw, pw * 0.16, 0, 0, 7); ctx.fill();
  }
  ctx.restore();
  const C2 = (p, s, a0, o) => callout(ctx, t, p, s, P(t, a0, a0 + 0.5), { ...o, out: P(t, 57.35, 57.6) });
  C2([800, 583], 'CHŁODNICA', 55.3, { side: 1, dx: 10, dy: -80, color: LINE });
  C2([470, 496], 'ZBIORNIK WYRÓWNAWCZY', 55.45, { side: -1, dx: 60, dy: -70, color: LINE });
  C2(L, 'MIEJSCE WYCIEKU', 56.05, { side: -1, dx: 240, dy: 70, color: RED });
  // MOŻLIWY / WYCIEK PŁYNU / CHŁODNICZEGO – tekst „wypełnia się” jak płyn
  const out = P(t, 57.35, 57.6);
  text(ctx, 'MOŻLIWY', 540, 1132, { f: F.MONO, size: 26, color: OR, ls: 8, alpha: P(t, 55.6, 55.9) * (1 - out) });
  const wk = P(t, 55.82, 56.3);
  if (wk > 0 && out < 1) { ctx.save(); ctx.globalAlpha = 1 - out; ctx.beginPath(); ctx.rect(0, 1150, W, 102 * eo(wk)); ctx.clip(); text(ctx, 'WYCIEK PŁYNU', 540, 1238, { f: F.X, size: 104, color: C.white }); ctx.restore(); }
  mtext(ctx, 'CHŁODNICZEGO', 540, 1296, P(t, 56.55, 56.9), { f: F.X, size: 50, color: LINE, ls: 4 }, out);
}
function gaugeShot(ctx, t) {
  studio(ctx);
  const cx = 540, cy = 940, r = 330, a0 = Math.PI * (200 / 180), a1 = Math.PI * (340 / 180), red0 = Math.PI * (316 / 180);
  const v = lerp(0.5, 0.9, eio(P(t, 58.2, 59.05))), an = lerp(a0, a1, v), inRed = an > red0;
  const k = eo(P(t, 57.65, 58.1));
  ctx.save(); ctx.globalAlpha *= k; ctx.translate(0, (1 - k) * 30);
  ctx.lineCap = 'butt'; ctx.lineWidth = 30; ctx.strokeStyle = '#23272C'; ctx.beginPath(); ctx.arc(cx, cy, r, a0, a1); ctx.stroke();
  const g = ctx.createLinearGradient(cx - r, 0, cx + r, 0); g.addColorStop(0, BLUE); g.addColorStop(0.55, '#D9DEE4'); g.addColorStop(1, '#D9DEE4');
  ctx.strokeStyle = g; ctx.beginPath(); ctx.arc(cx, cy, r, a0, Math.min(an, red0)); ctx.stroke();
  ctx.strokeStyle = hexA(RED, inRed ? 1 : 0.45); ctx.beginPath(); ctx.arc(cx, cy, r, red0, a1); ctx.stroke();
  for (let i = 0; i <= 14; i++) { const a = lerp(a0, a1, i / 14), r1 = r - 34, r2 = r - (i % 7 === 0 ? 72 : 52); ctx.strokeStyle = 'rgba(255,255,255,0.35)'; ctx.lineWidth = i % 7 === 0 ? 4 : 2;
    ctx.beginPath(); ctx.moveTo(cx + Math.cos(a) * r1, cy + Math.sin(a) * r1); ctx.lineTo(cx + Math.cos(a) * r2, cy + Math.sin(a) * r2); ctx.stroke(); }
  text(ctx, 'C', cx + Math.cos(a0) * (r + 56), cy + Math.sin(a0) * (r + 56) + 18, { f: F.X, size: 54, color: BLUE });
  text(ctx, 'H', cx + Math.cos(a1) * (r + 56), cy + Math.sin(a1) * (r + 56) + 18, { f: F.X, size: 54, color: RED });
  if (inRed) { ctx.save(); ctx.shadowColor = RED; ctx.shadowBlur = 40; ctx.strokeStyle = hexA(RED, 0.6); ctx.lineWidth = 8; ctx.beginPath(); ctx.arc(cx, cy, r + 26, red0, a1); ctx.stroke(); ctx.restore(); }
  ctx.save(); ctx.translate(cx, cy); ctx.rotate(an); ctx.fillStyle = inRed ? RED : C.white; ctx.beginPath(); ctx.moveTo(-30, -9); ctx.lineTo(r - 50, -2); ctx.lineTo(r - 50, 2); ctx.lineTo(-30, 9); ctx.closePath(); ctx.fill(); ctx.restore();
  ctx.beginPath(); ctx.arc(cx, cy, 34, 0, 7); ctx.fillStyle = '#16181B'; ctx.fill(); ctx.strokeStyle = 'rgba(255,255,255,0.2)'; ctx.lineWidth = 2; ctx.stroke();
  glyph(ctx, 'thermo', cx, cy - 150, 90, inRed ? RED : LINE, 4);
  text(ctx, 'TEMPERATURA SILNIKA', cx, cy + 96, { f: F.MONO, size: 24, color: '#9AA0A8', ls: 4 });
  ctx.restore();
  warnChip(ctx, 'RYZYKO PRZEGRZANIA', 540, 1160, P(t, 58.55, 58.9) * (1 - P(t, 59.25, 59.45)), { color: RED });
}
function safetyShot(ctx, t) {
  ctx.drawImage(A.steamBlur, 0, 0); grade(ctx, { dark: 0.3 });
  const cards = [
    { n: '01', ic: 'triangle', lines: [['BEZPIECZNIE', 59.36], ['SIĘ ZATRZYMAJ', 59.68]], y: 450, col: OR },
    { n: '02', ic: 'power', lines: [['WYŁĄCZ', 60.68], ['SILNIK', 60.98]], y: 670, col: OR },
    { n: '03', ic: 'cap', lines: [['NIE ODKRĘCAJ', 61.6], ['GORĄCEGO KORKA', 62.4]], y: 890, col: RED },
  ];
  const act = t >= 61.55 ? 2 : t >= 60.6 ? 1 : 0;
  cards.forEach((c, i) => {
    const k = P(t, c.lines[0][1] - 0.1, c.lines[0][1] + 0.3) * (1 - P(t, 63.05, 63.32)); if (k <= 0) return;
    const dim = i === act ? 1 : 0.5 + 0.5 * (1 - P(t, cards[Math.min(2, i + 1)].lines[0][1] - 0.1, cards[Math.min(2, i + 1)].lines[0][1] + 0.3));
    ctx.save(); ctx.globalAlpha = clamp(k * 1.5) * (i === act ? 1 : Math.max(0.55, dim)); ctx.translate((1 - eo(k)) * 80, 0);
    panel(ctx, 90, c.y, 900, 196, { r: 26, fill: 'rgba(12,13,16,0.92)', border: hexA(c.col, i === act ? 0.8 : 0.3) });
    text(ctx, c.n, 150, c.y + 122, { f: F.X, size: 78, color: c.col, align: 'left' });
    ctx.beginPath(); ctx.arc(320, c.y + 98, 56, 0, 7); ctx.fillStyle = hexA(c.col, 0.12); ctx.fill();
    glyph(ctx, c.ic, 320, c.y + 98 + (c.ic === 'cap' ? 12 : 0), 74, c.col, 4.5);
    if (c.ic === 'cap') { const s = eo(P(t, 62.95, 63.25)); ctx.strokeStyle = RED; ctx.lineWidth = 6; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(280, c.y + 58); ctx.lineTo(280 + 80 * s, c.y + 58 + 80 * s); ctx.stroke(); }
    c.lines.forEach(([s, ts], j) => {
      if (i === 2 && j === 0) { mtext(ctx, 'NIE', 410, c.y + 88, P(t, 61.6, 61.9), { f: F.X, size: 66, color: RED, align: 'left' });
        mtext(ctx, 'ODKRĘCAJ', 410 + tw(ctx, 'NIE ', F.X, 66), c.y + 88, P(t, 61.82, 62.12), { f: F.X, size: 66, color: C.white, align: 'left' }); }
      else if (i === 2) { mtext(ctx, 'GORĄCEGO', 410, c.y + 160, P(t, 62.4, 62.7), { f: F.X, size: 66, color: C.white, align: 'left' });
        mtext(ctx, 'KORKA', 410 + tw(ctx, 'GORĄCEGO ', F.X, 66), c.y + 160, P(t, 62.96, 63.26), { f: F.X, size: 66, color: C.white, align: 'left' }); }
      else mtext(ctx, s, 410, c.y + 88 + j * 72, P(t, ts, ts + 0.3), { f: F.X, size: 66, color: C.white, align: 'left' });
    });
    ctx.restore();
  });
}
function gasketShot(ctx, t) {
  cover(ctx, A.img.img_head_gasket, P(t, 63.3, 67.1), { fx: 0.45, fy: 0.45, z0: 1.1, z1: 1.22 });
  grade(ctx, { dark: 0.32 }); tagAI(ctx, 1 - P(t, 63.3, 63.5));
  // PRZEGRZANIE SILNIKA – ciepło wypełnia litery od dołu
  const hk = P(t, 63.36, 63.7), ho = P(t, 64.9, 65.15), hf = eio(P(t, 63.5, 64.5));
  if (hk > 0 && ho < 1) {
    const draw = (s, y, size) => { mtext(ctx, s, 540, y, hk, { f: F.X, size, color: C.white }, ho);
      if (hf > 0) { ctx.save(); ctx.globalAlpha = 1 - ho; ctx.beginPath(); ctx.rect(0, y - size * hf * 0.78, W, size); ctx.clip(); ctx.font = font(F.X, size); ctx.textAlign = 'center';
        const g = ctx.createLinearGradient(0, y - size * 0.75, 0, y); g.addColorStop(0, OR); g.addColorStop(1, RED); ctx.fillStyle = g; ctx.fillText(s, 540, y - eio(ho) * size * 1.2); ctx.restore(); } };
    draw('PRZEGRZANIE', 960, 150); draw('SILNIKA', 1078, 104);
  }
  const ck = P(t, 65.05, 65.4);
  if (ck > 0) { ctx.save(); ctx.globalAlpha = clamp(ck * 1.5) * (1 - P(t, 66.42, 66.7)); ctx.translate(0, (1 - eo(ck)) * 40);
    panel(ctx, 90, 860, 900, 270, { r: 26, fill: 'rgba(12,13,16,0.92)', border: hexA(RED, 0.5) });
    ctx.fillStyle = RED; ctx.fillRect(130, 860, 820 * eo(P(t, 65.2, 65.7)), 4);
    text(ctx, 'MOŻLIWY SKUTEK PRZEGRZANIA', 540, 920, { f: F.MONO, size: 20, color: '#9AA0A8', ls: 3 });
    mtext(ctx, 'KOSZTOWNY REMONT SILNIKA', 540, 1010, P(t, 65.08, 65.4), { f: F.X, size: 72, color: C.white });
    mtext(ctx, 'NAWET TYSIĄCE ZŁOTYCH', 540, 1088, P(t, 65.6, 65.95), { f: F.X, size: 62, color: OR });
    ctx.restore(); }
}

// =====================================================================
//  RADIO
// =====================================================================
const RAD = [0.553, 0.47];
function radioShot(ctx, t) {
  const R0 = 66.78, img = A.img.img_radio_knob, kz = P(t, 66.7, 70.8);
  const m = cover(ctx, img, kz, { fx: RAD[0], fy: RAD[1], ax: 540, ay: 880, z0: 1.0, z1: 1.05 });
  // pokrętło obraca się w krokach zsynchronizowanych z klikami
  const steps = [...Array(7).keys()].map(i => R0 + 0.55 + i * 0.16), st = steps.reduce((a, c) => a + eo(P(t, c, c + 0.12)), 0);
  const [kx, ky] = m.pt(RAD[0], RAD[1]), kr = 0.215 * m.iw * m.s;
  ctx.save(); ctx.beginPath(); ctx.arc(kx, ky, kr, 0, 7); ctx.clip(); ctx.translate(kx, ky); ctx.rotate(st * 0.32); ctx.translate(-kx, -ky); ctx.drawImage(img, m.ox, m.oy, m.iw * m.s, m.ih * m.s); ctx.restore();
  const msg = eio(P(t, 68.4, 68.8));
  grade(ctx, { dark: 0.12 + 0.55 * msg });
  // pierścień głośności
  const lit = 5 + st * 2.7, n = 24, va = 1 - msg * 0.75;
  for (let i = 0; i < n; i++) { const a = Math.PI * (0.82 + 1.36 * i / (n - 1)), on = i < lit; ctx.save(); ctx.globalAlpha = va * (on ? 1 : 0.35); ctx.translate(kx + Math.cos(a) * (kr + 60), ky + Math.sin(a) * (kr + 60)); ctx.rotate(a);
    rr(ctx, -16, -5, 32, 10, 4); ctx.fillStyle = on ? (i > 18 ? OR : C.white) : 'rgba(255,255,255,0.4)'; ctx.fill(); ctx.restore(); }
  text(ctx, 'GŁOŚNOŚĆ', kx, ky - kr - 110, { f: F.MONO, size: 22, color: LINE, ls: 5, alpha: va * P(t, 66.9, 67.2) });
  // dźwięk usterki – nie znika
  const fa = P(t, 66.85, 67.2) * (1 - P(t, 70.1, 70.4));
  if (fa > 0) { ctx.save(); ctx.globalAlpha = fa; const y = 1235, x0 = 120, w = 840;
    text(ctx, 'DŹWIĘK USTERKI', 540, y - 58, { f: F.MONO, size: 20, color: OR, ls: 4 });
    for (let i = 0; i < 120; i++) { const u = i / 119, tt = (t * 0.9 + u * 0.6) % FLEN[1], e = ENV[1][Math.floor(tt * 100)] || 0, hh = 6 + e * 56;
      rr(ctx, x0 + u * w - 2, y - hh / 2, 4, hh, 2); ctx.fillStyle = hexA(OR, 0.75); ctx.fill(); }
    ctx.restore(); }
  // GŁOŚNIEJSZE RADIO ≠ NAPRAWIONY SAMOCHÓD
  const mo = P(t, 69.95, 70.28);
  if (msg > 0 && mo < 1) {
    ctx.save(); ctx.globalAlpha = 1 - mo;
    const sk = P(t, 68.45, 68.8); ctx.save(); ctx.globalAlpha *= clamp(sk * 1.5); glyph(ctx, 'speaker', 540, 500, 120, C.white, 4.5);
    const s = eo(P(t, 68.85, 69.2)); ctx.strokeStyle = RED; ctx.lineWidth = 7; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(470, 430); ctx.lineTo(470 + 140 * s, 430 + 140 * s); ctx.stroke(); ctx.restore();
    mtext(ctx, 'GŁOŚNIEJSZE RADIO', 540, 760, P(t, 68.5, 68.85), { f: F.X, size: 96, color: C.white });
    mtext(ctx, '≠', 540, 905, P(t, 68.85, 69.15), { f: F.X, size: 150, color: OR });
    mtext(ctx, 'NAPRAWIONY SAMOCHÓD', 540, 1045, P(t, 69.3, 69.65), { f: F.X, size: 96, color: C.white });
    ctx.restore();
  }
}

// =====================================================================
//  APLIKACJA + CTA
// =====================================================================
const PH = { x: 290, y: 300, w: 500, h: 1010 };
function phoneFrame(ctx, t, draw) {
  const { x, y, w, h } = PH;
  ctx.save(); ctx.shadowColor = 'rgba(0,0,0,0.6)'; ctx.shadowBlur = 60; ctx.shadowOffsetY = 20; rr(ctx, x, y, w, h, 72); ctx.fillStyle = '#0A0C0F'; ctx.fill(); ctx.restore();
  rr(ctx, x, y, w, h, 72); ctx.lineWidth = 3; ctx.strokeStyle = '#3A4048'; ctx.stroke();
  rr(ctx, x + 4, y + 4, w - 8, h - 8, 68); ctx.lineWidth = 1.5; ctx.strokeStyle = 'rgba(255,255,255,0.08)'; ctx.stroke();
  const sx = x + 18, sy = y + 18, sw = w - 36, sh = h - 36;
  ctx.save(); rr(ctx, sx, sy, sw, sh, 56); ctx.clip();
  const bg = ctx.createLinearGradient(0, sy, 0, sy + sh); bg.addColorStop(0, '#0B1C27'); bg.addColorStop(1, '#060B10'); ctx.fillStyle = bg; ctx.fillRect(sx, sy, sw, sh);
  draw(sx, sy, sw, sh);
  text(ctx, '9:41', sx + 52, sy + 44, { f: F.B, size: 26, color: C.white, align: 'left' });
  rr(ctx, sx + sw / 2 - 62, sy + 14, 124, 36, 18); ctx.fillStyle = '#000'; ctx.fill();
  ctx.restore();
}
function appHeader(ctx, sx, sy, title, sub) { text(ctx, title, sx + 36, sy + 128, { f: F.X, size: 50, color: C.white, align: 'left' }); if (sub) text(ctx, sub, sx + 36, sy + 166, { f: F.MONO, size: 17, color: '#7F95A3', align: 'left', ls: 2 }); }
function appCard(ctx, x, y, w, h) { rr(ctx, x, y, w, h, 18); ctx.fillStyle = 'rgba(255,255,255,0.045)'; ctx.fill(); ctx.lineWidth = 1; ctx.strokeStyle = 'rgba(255,255,255,0.08)'; ctx.stroke(); }
function fab(ctx, sx, sy, sw, sh) { rr(ctx, sx + sw - 130, sy + sh - 250, 90, 90, 45); ctx.fillStyle = CY; ctx.fill(); ctx.fillStyle = '#04121C'; ctx.fillRect(sx + sw - 88, sy + sh - 225, 6, 40); ctx.fillRect(sx + sw - 105, sy + sh - 208, 40, 6); }
function screenRepairs(ctx, t, ts, sx, sy, sw, sh) {
  appHeader(ctx, sx, sy, 'Naprawy', 'HISTORIA SERWISU');
  const rows = [['12.12', 'Klocki hamulcowe – przód', '148 200 km'], ['03.11', 'Pasek osprzętu', '146 900 km'], ['18.09', 'Płyn chłodniczy', '144 300 km'], ['22.07', 'Łożysko koła', '142 800 km']];
  rows.forEach((r, i) => { const yy = sy + 200 + i * 130, k = P(t, ts + 0.05 + i * 0.09, ts + 0.4 + i * 0.09);
    ctx.save(); ctx.globalAlpha *= k; ctx.translate((1 - eo(k)) * 30, 0); appCard(ctx, sx + 30, yy, sw - 60, 112);
    ctx.beginPath(); ctx.arc(sx + 82, yy + 56, 26, 0, 7); ctx.fillStyle = 'rgba(44,198,238,0.15)'; ctx.fill(); icon(ctx, 'wrench', sx + 82, yy + 56, 30, CY, 3.5);
    text(ctx, r[1], sx + 128, yy + 48, { f: F.B, size: 28, color: C.white, align: 'left' });
    text(ctx, r[0] + '  ·  ' + r[2], sx + 128, yy + 84, { f: F.MONO, size: 18, color: '#7F95A3', align: 'left' }); ctx.restore(); });
  fab(ctx, sx, sy, sw, sh);
}
function screenFuel(ctx, t, ts, sx, sy, sw) {
  appHeader(ctx, sx, sy, 'Spalanie', 'RZECZYWISTE · OSTATNIE 8 TANKOWAŃ');
  appCard(ctx, sx + 30, sy + 200, sw - 60, 200);
  text(ctx, 'ŚREDNIO', sx + 56, sy + 245, { f: F.MONO, size: 17, color: '#7F95A3', align: 'left', ls: 2 });
  const v = lerp(0, 6.4, eo(P(t, ts + 0.1, ts + 0.8)));
  text(ctx, v.toFixed(1).replace('.', ','), sx + 56, sy + 345, { f: F.X, size: 96, color: C.white, align: 'left' });
  text(ctx, 'l/100 km', sx + 200, sy + 345, { f: F.B, size: 34, color: CY, align: 'left' });
  appCard(ctx, sx + 30, sy + 420, sw - 60, 300);
  const vals = [7.1, 6.8, 6.9, 6.3, 6.6, 6.2, 6.5, 6.4], gx = sx + 60, gy = sy + 680, gw = sw - 120, gh = 200, pts = vals.map((vv, i) => [gx + i * gw / 7, gy - (vv - 5.8) / 1.5 * gh]);
  ctx.strokeStyle = 'rgba(255,255,255,0.06)'; ctx.lineWidth = 1; for (let i = 0; i < 4; i++) { ctx.beginPath(); ctx.moveTo(gx, gy - i * gh / 3); ctx.lineTo(gx + gw, gy - i * gh / 3); ctx.stroke(); }
  const pk = P(t, ts + 0.3, ts + 1.1); ctx.strokeStyle = CY; ctx.lineWidth = 4; poly(ctx, pts, eio(pk));
  pts.forEach((p, i) => { if (pk * 7 >= i) { ctx.beginPath(); ctx.arc(p[0], p[1], 6, 0, 7); ctx.fillStyle = CY; ctx.fill(); } });
  appCard(ctx, sx + 30, sy + 740, sw - 60, 110);
  text(ctx, 'Koszt paliwa / km', sx + 56, sy + 790, { f: F.S, size: 28, color: '#B7C3CA', align: 'left' }); text(ctx, '0,42 zł', sx + sw - 56, sy + 800, { f: F.X, size: 44, color: C.white, align: 'right' });
}
function screenCosts(ctx, t, ts, sx, sy, sw) {
  appHeader(ctx, sx, sy, 'Koszty', 'UTRZYMANIE · GRUDZIEŃ');
  const cx = sx + sw / 2, cy = sy + 400, r = 140, parts = [[0.48, CY, 'Paliwo'], [0.22, C.yellow, 'Serwis'], [0.18, '#5BD08A', 'OC / AC'], [0.12, '#9FB3BF', 'Inne']];
  let a0 = -Math.PI / 2; const k = eio(P(t, ts + 0.1, ts + 0.9));
  ctx.lineWidth = 34; parts.forEach(([f, c]) => { const a1 = a0 + f * Math.PI * 2 * k; ctx.strokeStyle = c; ctx.beginPath(); ctx.arc(cx, cy, r, a0 + 0.02, Math.max(a0 + 0.02, a1 - 0.02)); ctx.stroke(); a0 = a1; });
  text(ctx, '1 240 zł', cx, cy + 12, { f: F.X, size: 54, color: C.white }); text(ctx, 'W TYM MIESIĄCU', cx, cy + 48, { f: F.MONO, size: 16, color: '#7F95A3', ls: 2 });
  parts.forEach(([f, c, l], i) => { const yy = sy + 640 + i * 66, kk = P(t, ts + 0.5 + i * 0.1, ts + 0.8 + i * 0.1);
    ctx.save(); ctx.globalAlpha *= kk; ctx.beginPath(); ctx.arc(sx + 66, yy, 9, 0, 7); ctx.fillStyle = c; ctx.fill();
    text(ctx, l, sx + 90, yy + 10, { f: F.S, size: 30, color: '#B7C3CA', align: 'left' }); text(ctx, Math.round(f * 1240) + ' zł', sx + sw - 56, yy + 10, { f: F.B, size: 32, color: C.white, align: 'right' }); ctx.restore(); });
}
function screenBudget(ctx, t, ts, sx, sy, sw) {
  appHeader(ctx, sx, sy, 'Budżet', 'PLAN · GRUDZIEŃ');
  appCard(ctx, sx + 30, sy + 200, sw - 60, 220);
  text(ctx, 'BUDŻET MIESIĘCZNY', sx + 56, sy + 248, { f: F.MONO, size: 17, color: '#7F95A3', align: 'left', ls: 2 });
  text(ctx, '1 500 zł', sx + 56, sy + 320, { f: F.X, size: 64, color: C.white, align: 'left' });
  const k = eio(P(t, ts + 0.2, ts + 0.8)) * 0.68;
  rr(ctx, sx + 56, sy + 360, sw - 112, 18, 9); ctx.fillStyle = 'rgba(255,255,255,0.08)'; ctx.fill(); rr(ctx, sx + 56, sy + 360, (sw - 112) * k, 18, 9); ctx.fillStyle = CY; ctx.fill();
  text(ctx, Math.round(k * 100) + '% wykorzystane', sx + 56, sy + 405, { f: F.S, size: 24, color: '#B7C3CA', align: 'left' });
  [['Paliwo', '600 zł'], ['Wymiana oleju', '350 zł'], ['Opony zimowe', '160 zł']].forEach(([l, v], i) => { const yy = sy + 450 + i * 110, kk = P(t, ts + 0.3 + i * 0.08, ts + 0.55 + i * 0.08);
    ctx.save(); ctx.globalAlpha *= kk; appCard(ctx, sx + 30, yy, sw - 60, 92); text(ctx, l, sx + 56, yy + 56, { f: F.S, size: 30, color: C.white, align: 'left' }); text(ctx, v, sx + sw - 56, yy + 56, { f: F.B, size: 32, color: C.yellow, align: 'right' }); ctx.restore(); });
}
function screenRemind(ctx, t, ts, sx, sy, sw) {
  appHeader(ctx, sx, sy, 'Przypomnienia', 'NADCHODZĄCE');
  [['Przegląd techniczny', 'za 14 dni', 83.0], ['Ubezpieczenie OC', 'za 32 dni', 83.82], ['Wymiana oleju', 'za 1 200 km', 84.94]].forEach(([l, s, t1], i) => { const yy = sy + 210 + i * 150, k = P(t, t1, t1 + 0.3);
    ctx.save(); ctx.globalAlpha *= clamp(k * 1.5); ctx.translate(0, (1 - eo(k)) * -40); appCard(ctx, sx + 30, yy, sw - 60, 128);
    ctx.beginPath(); ctx.arc(sx + 90, yy + 64, 32, 0, 7); ctx.fillStyle = 'rgba(247,194,27,0.14)'; ctx.fill();
    ctx.save(); ctx.translate(sx + 90, yy + 64); ctx.rotate(Math.sin(t * 26) * 0.25 * (1 - P(t, t1 + 0.2, t1 + 0.8))); icon(ctx, 'bell', 0, 0, 36, C.yellow, 3.5); ctx.restore();
    text(ctx, l, sx + 140, yy + 56, { f: F.B, size: 32, color: C.white, align: 'left' }); text(ctx, s, sx + 140, yy + 94, { f: F.MONO, size: 19, color: C.yellow, align: 'left' }); ctx.restore(); });
}
const FEAT = [[76.46, 'NAPRAWY', 'wrench', screenRepairs], [77.6, 'SPALANIE', 'fuel', screenFuel], [78.94, 'KOSZTY', 'wallet', screenCosts], [80.9, 'BUDŻET', 'calendar', screenBudget], [81.88, 'PRZYPOMNIENIA', 'bell', screenRemind]];
function appShot(ctx, t) {
  studio(ctx, 1);
  // TWOJE AUTO. TWOJE WYDATKI. TWOJA KONTROLA.
  const ho = P(t, 72.7, 73.0);
  if (t < 73.1) {
    logoImg(ctx, 540, 520, 110, { alpha: P(t, 70.45, 70.8) * (1 - ho), radius: 0.22 });
    [[['TWOJE', 'AUTO.'], 70.36, 760], [['TWOJE', 'WYDATKI.'], 70.84, 885], [['TWOJA', 'KONTROLA.'], 72.02, 1010]].forEach(([w2, ts, y]) =>
      bigWords(ctx, t, [[w2[0], C.white, ts], [w2[1], CY, ts + 0.08]], 540, y, { size: 108, out: ho }));
  }
  // POBIERZ DARMOWĄ APLIKACJĘ ILEZAKM
  const dk = P(t, 72.9, 73.3), dout = P(t, 76.15, 76.45);
  if (dk > 0 && dout < 1) {
    bigWords(ctx, t, [['POBIERZ', C.white, 72.92], ['DARMOWĄ', CY, 73.36]], 540, 330, { size: 92, out: dout });
    bigWords(ctx, t, [['APLIKACJĘ', C.white, 73.84]], 540, 430, { size: 92, out: dout });
    ctx.save(); ctx.globalAlpha = clamp(dk * 1.4) * (1 - dout);
    logoImg(ctx, 540, 760 + (1 - eo(dk)) * 50 - eio(dout) * 40, lerp(330, 370, eo(P(t, 72.9, 74.0))), { radius: 0.22, sweep: P(t, 74.95, 75.8) });
    const lk = P(t, 74.98, 75.6), ls = lerp(60, 10, eo(lk));
    text(ctx, 'ILEZAKM', 540 + ls * 3, 1110, { f: F.X, size: 128, color: C.white, ls, alpha: clamp(lk * 1.5) });
    ctx.fillStyle = CY; const u = eo(P(t, 75.3, 75.8)); ctx.fillRect(540 - 150 * u, 1140, 300 * u, 6);
    ctx.restore();
  }
  // telefon z funkcjami
  const pk = P(t, 76.3, 76.75), pout = P(t, 85.55, 85.95);
  if (pk > 0 && pout < 1) {
    let cur = 0; FEAT.forEach((f, i) => { if (t >= f[0] - 0.25) cur = i; });
    // nagłówek funkcji
    const fk = P(t, FEAT[cur][0] - 0.25, FEAT[cur][0] + 0.1);
    ctx.save(); ctx.globalAlpha = clamp(pk * 1.5) * (1 - pout);
    const lab = FEAT[cur][1], lw = tw(ctx, lab, F.X, 66) + 70, lx = 540 - lw / 2;
    ctx.save(); ctx.globalAlpha *= clamp(fk * 1.6); ctx.translate(0, (1 - eo(fk)) * 16);
    icon(ctx, FEAT[cur][2], lx + 22, 210, 44, CY, 4); text(ctx, lab, lx + 70, 232, { f: F.X, size: 66, color: C.white, align: 'left' }); ctx.restore();
    FEAT.forEach((f, i) => { ctx.beginPath(); ctx.arc(540 + (i - 2) * 26, 272, i === cur ? 6 : 4, 0, 7); ctx.fillStyle = i === cur ? CY : 'rgba(255,255,255,0.25)'; ctx.fill(); });
    ctx.translate(540, 800); const s = lerp(0.93, 1, eo(pk)); ctx.scale(s, s); ctx.translate(-540, -800 + (1 - eo(pk)) * 100 + eio(pout) * 80);
    phoneFrame(ctx, t, (sx, sy, sw, sh) => {
      const ts = FEAT[cur][0], sl = cur > 0 ? eio(P(t, ts - 0.3, ts)) : 1;
      if (cur > 0 && sl < 1) { ctx.save(); ctx.translate(-sw * sl, 0); FEAT[cur - 1][3](ctx, t, FEAT[cur - 1][0], sx, sy, sw, sh); ctx.restore(); }
      ctx.save(); ctx.translate(sw * (1 - sl), 0); FEAT[cur][3](ctx, t, ts, sx, sy, sw, sh); ctx.restore();
      const tabs = ['wrench', 'fuel', 'wallet', 'calendar', 'bell'];
      ctx.fillStyle = 'rgba(6,14,20,0.96)'; ctx.fillRect(sx, sy + sh - 120, sw, 120); ctx.fillStyle = 'rgba(255,255,255,0.07)'; ctx.fillRect(sx, sy + sh - 120, sw, 1);
      tabs.forEach((ic, i) => icon(ctx, ic, sx + 48 + i * (sw - 96) / 4, sy + sh - 66, 34, i === cur ? CY : '#5E6F7A', 3.5));
    });
    ctx.restore();
    text(ctx, 'Makieta poglądowa · dane przykładowe', 540, 1336, { f: F.MONO, size: 16, color: '#4E5C66', alpha: clamp(pk * 1.5) * (1 - pout) });
  }
  // CTA – Zaobserwuj IleZaKm (bez symulacji kliknięć i statystyk profilu)
  const ek = P(t, 85.82, 86.35);
  if (ek > 0) {
    ctx.save(); ctx.globalAlpha = clamp(ek * 1.4); const push = lerp(1, 1.025, eio(P(t, 86.3, DUR))); ctx.translate(540, 900); ctx.scale(push, push); ctx.translate(-540, -900 + (1 - eo(ek)) * 70);
    panel(ctx, 130, 560, 820, 640, { r: 44, fill: 'rgba(8,28,40,0.94)', border: 'rgba(44,198,238,0.35)', glow: 'rgba(44,198,238,0.18)' });
    logoImg(ctx, 540, 745, 230, { radius: 0.22, sweep: P(t, 86.75, 87.7) });
    rich(ctx, [['Zaobserwuj', C.white], ['IleZaKm', CY]], 540, 975, { f: F.X, size: 92 });
    text(ctx, 'Motoryzacyjne ciekawostki i praktyczne', 540, 1050, { f: F.M, size: 40, color: '#A9BCC7' });
    text(ctx, 'porady dla kierowców.', 540, 1100, { f: F.M, size: 40, color: '#A9BCC7' });
    ctx.restore();
  }
}

// =====================================================================
//  OŚ CZASU
// =====================================================================
const WIPE = (cx, cy) => ({ cx, cy });
const SHOTS = [
  [0, 7.5, 0, hookShot],
  [7.0, 10.95, 0.45, teaserShot],
  [10.5, 15.45, 0.4, brakeVidShot],
  [15.0, 18.3, WIPE(470, 860), brakeCutShot],
  [17.85, 22.9, 0.4, discShot],
  [22.45, 28.85, 0.4, highwayShot],
  [28.4, 31.85, { fn: t => ({ cx: hwWheel(t)[0], cy: hwWheel(t)[1] }) }, bearingShot],
  [31.4, 34.1, 0.4, wheelLockShot],
  [33.65, 37.25, 0.4, cvTopShot],
  [36.8, 39.8, { fn: () => ({ cx: cvState(36.8).wheel[0], cy: cvState(36.8).wheel[1] }) }, cvCutShot],
  [39.35, 42.1, 0.4, towShot],
  [41.65, 45.95, 0.4, bayShot],
  [45.55, 47.2, 0.45, beltPhotoShot],
  [46.75, 50.4, WIPE(470, 950), beltShot],
  [49.95, 55.5, 0.45, steamShot],
  [55.05, 58.0, 0.4, coolingShot],
  [57.6, 59.75, 0.35, gaugeShot],
  [59.3, 63.75, 0.4, safetyShot],
  [63.3, 67.1, 0.4, gasketShot],
  [66.7, 70.75, 0.4, radioShot],
  [70.3, 92.5, 0.6, appShot],
];
function scene(ctx, t, opt) {
  for (const [a, b, tr, fn] of SHOTS) {
    if (t < a || t >= b) continue;
    if (typeof tr === 'number') layerDraw(ctx, tr > 0 ? eo(P(t, a, a + tr)) : 1, g => fn(g, t, opt));
    else { const d = 0.55, k = eio(P(t, a, a + d)), c = tr.fn ? tr.fn(t) : tr;
      if (k >= 1) layerDraw(ctx, 1, g => fn(g, t, opt));
      else layerDraw(ctx, 1, g => fn(g, t, opt), c2 => { c2.beginPath(); c2.arc(c.cx, c.cy, Math.max(0.1, 2300 * k), 0, 7); }); }
  }
}
function renderFrame(ctx, t, opt = {}) {
  ctx.save();
  if (opt.cover) {
    scene(ctx, t, opt); ctx.fillStyle = 'rgba(5,5,7,0.6)'; ctx.fillRect(0, 1480, W, 440);
    logoImg(ctx, 400, 1620, 120, { radius: 0.22 }); text(ctx, 'IleZaKm', 480, 1646, { f: F.X, size: 76, color: C.white, align: 'left' });
    ctx.restore(); return;
  }
  scene(ctx, t, opt);
  if (!opt.noProgress) tracker(ctx, t);
  header(ctx, t);
  if (opt.captions !== false) captions(ctx, t);
  grain(ctx, t);
  ctx.restore();
}
window.FILM = { W, H, DUR, renderFrame, prepare, loadAssets: loadAll };
