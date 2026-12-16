// Grafiki 2.5D/line-art rysowane w kodzie: koło dwumasowe, koło jednomasowe, układ napędowy, zegar, kontrolka biegu, pedał, telefon.
const TAU = Math.PI * 2;

// metaliczny dysk: gradient stożkowy + cieniowanie promieniowe
function metalDisc(ctx, cx, cy, r, o = {}) {
  const { base = 0.5, rot = 0, r0 = 0 } = o;
  const cg = ctx.createConicGradient(rot - 0.6, cx, cy), s = v => { const c = Math.round(lerp(20, 190, clamp(v * base * 2))); return `rgb(${c},${c + 3},${c + 9})`; };
  [[0, 0.32], [0.12, 0.62], [0.22, 0.38], [0.38, 0.22], [0.5, 0.42], [0.62, 0.7], [0.74, 0.34], [0.88, 0.24], [1, 0.32]].forEach(([k, v]) => cg.addColorStop(k, s(v)));
  ctx.beginPath(); ctx.arc(cx, cy, r, 0, TAU); if (r0 > 0) ctx.arc(cx, cy, r0, 0, TAU, true); ctx.fillStyle = cg; ctx.fill('evenodd');
  const rg = ctx.createRadialGradient(cx - r * 0.25, cy - r * 0.3, r * 0.05, cx, cy, r);
  rg.addColorStop(0, 'rgba(255,255,255,0.10)'); rg.addColorStop(0.7, 'rgba(0,0,0,0)'); rg.addColorStop(1, 'rgba(0,0,0,0.35)');
  ctx.fillStyle = rg; ctx.fill('evenodd');
}
function ring(ctx, cx, cy, r, w, color, lw = 1.5) { ctx.beginPath(); ctx.arc(cx, cy, r, 0, TAU); ctx.lineWidth = lw; ctx.strokeStyle = color; ctx.stroke(); }

// sprężyna łukowa: zwoje wzdłuż łuku a0→a1 (promień rc, grubość h)
function arcSpring(ctx, cx, cy, rc, h, a0, a1, coils, color, lw, k = 1) {
  // zwoje jako pochylone elipsy wzdłuż łuku (wygląd sprężyny śrubowej w przekroju)
  const n = Math.max(1, Math.round(coils * k));
  for (let i = 0; i < n; i++) { const u = (i + 0.5) / coils, a = lerp(a0, a1, u), step = (a1 - a0) / coils * rc;
    const x = cx + Math.cos(a) * rc, y = cy + Math.sin(a) * rc;
    ctx.save(); ctx.translate(x, y); ctx.rotate(a + 0.32);
    ctx.beginPath(); ctx.ellipse(0, 0, h / 2, Math.abs(step) * 0.42, 0, 0, TAU);
    ctx.lineWidth = lw * 1.8; ctx.strokeStyle = 'rgba(0,0,0,0.6)'; ctx.stroke();
    const g = ctx.createLinearGradient(-h / 2, 0, h / 2, 0); g.addColorStop(0, mix(color, '#000000', 0.45)); g.addColorStop(0.5, mix(color, '#FFFFFF', 0.25)); g.addColorStop(1, mix(color, '#000000', 0.45));
    ctx.lineWidth = lw; ctx.strokeStyle = g; ctx.stroke(); ctx.restore(); }
}
/* Koło dwumasowe (widok z przodu, od strony skrzyni).
   o: spin – obrót całości, phi – skręt masy wtórnej względem pierwotnej (rad), cut 0..1 – wycięcie pokazujące kanał sprężyn,
      mass2 0..1 – widoczność masy wtórnej, springs 0..1, sCol – kolor sprężyn, wear 0..1, single – koło jednomasowe,
      line 0..1 – rysunek liniowy (draw-on), fill 0..1 – wypełnienie metalem, alpha, glow */
function flywheel(ctx, cx, cy, R, o = {}) {
  const { spin = 0, phi = 0, cut = 0, mass2 = 1, springs = 1, sCol = C.orange, wear = 0, single = false, line = 1, fill = 1, alpha = 1, shadow = true } = o;
  if (alpha <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha;
  // cień pod obiektem
  if (shadow && fill > 0) { ctx.save(); ctx.globalAlpha *= fill * 0.8; const sg = ctx.createRadialGradient(cx, cy + R * 0.12, R * 0.6, cx, cy + R * 0.12, R * 1.18);
    sg.addColorStop(0, 'rgba(0,0,0,0.65)'); sg.addColorStop(1, 'rgba(0,0,0,0)'); ctx.fillStyle = sg; ctx.fillRect(cx - R * 1.3, cy - R * 1.1, R * 2.6, R * 2.5); ctx.restore(); }
  const rT = R, rG = R * 0.935, rCh0 = R * 0.6, rCh1 = R * 0.84, rM2 = single ? R * 0.6 : R * 0.6, rF0 = R * 0.3, rHub = R * 0.2;
  // --- wypełnienie metalem
  if (fill > 0) {
    ctx.save(); ctx.globalAlpha *= fill;
    // wieniec zębaty
    ctx.save(); ctx.translate(cx, cy); ctx.rotate(spin); const nT = 132; ctx.beginPath();
    for (let i = 0; i < nT; i++) { const a = i / nT * TAU, d = TAU / nT; ctx.lineTo(Math.cos(a) * rG, Math.sin(a) * rG); ctx.lineTo(Math.cos(a + d * 0.22) * rT, Math.sin(a + d * 0.22) * rT);
      ctx.lineTo(Math.cos(a + d * 0.55) * rT, Math.sin(a + d * 0.55) * rT); ctx.lineTo(Math.cos(a + d * 0.77) * rG, Math.sin(a + d * 0.77) * rG); }
    ctx.closePath(); const tg = ctx.createConicGradient(-0.6, 0, 0); tg.addColorStop(0, '#3A3F47'); tg.addColorStop(0.15, '#A7ADB5'); tg.addColorStop(0.3, '#4A5058'); tg.addColorStop(0.6, '#8C929A'); tg.addColorStop(0.8, '#33373E'); tg.addColorStop(1, '#3A3F47');
    ctx.fillStyle = tg; ctx.fill(); ctx.restore();
    // masa pierwotna
    metalDisc(ctx, cx, cy, rG * 0.995, { base: 0.42, rot: spin });
    for (const k of [0.9, 0.87]) ring(ctx, cx, cy, R * k, 1, 'rgba(255,255,255,0.10)');
    // otwory wyważające na masie pierwotnej
    for (let i = 0; i < 8; i++) { const a = spin + i / 8 * TAU + 0.2; ctx.beginPath(); ctx.arc(cx + Math.cos(a) * R * 0.885, cy + Math.sin(a) * R * 0.885, R * 0.018, 0, TAU); ctx.fillStyle = 'rgba(0,0,0,0.55)'; ctx.fill(); }
    // kanał sprężyn (wycięcie)
    if (!single && cut > 0) {
      ctx.save(); ctx.beginPath(); ctx.arc(cx, cy, rCh1, 0, TAU); ctx.arc(cx, cy, rCh0, 0, TAU, true); ctx.clip('evenodd');
      ctx.globalAlpha *= cut; const ig = ctx.createRadialGradient(cx, cy, rCh0, cx, cy, rCh1); ig.addColorStop(0, '#07080A'); ig.addColorStop(0.5, '#15181D'); ig.addColorStop(1, '#07080A');
      ctx.fillStyle = ig; ctx.fillRect(cx - R, cy - R, 2 * R, 2 * R); ctx.restore();
      ring(ctx, cx, cy, rCh1, R * 0.006, hexA('#FFFFFF', 0.12 * cut)); ring(ctx, cx, cy, rCh0, R * 0.006, hexA('#FFFFFF', 0.12 * cut));
      // sprężyny łukowe: 2 × ~150°, oparcia na masie pierwotnej (stałe) i zabierak masy wtórnej (phi)
      if (springs > 0) { ctx.save(); ctx.globalAlpha *= cut;
        const rc = (rCh0 + rCh1) / 2, h = (rCh1 - rCh0) * 0.72, wc = mix(sCol, '#6B4A3A', wear);
        for (const b of [0, Math.PI]) { const a0 = spin + b + 0.2, a1 = spin + b + Math.PI - 0.2 - phi;
          arcSpring(ctx, cx, cy, rc, h * (1 - wear * 0.15), a0, a1, 17, wc, Math.max(2, R * 0.016), springs);
          // oparcia (stopki)
          for (const [aa, col] of [[spin + b + 0.12, '#59606A'], [spin + b + Math.PI - 0.12 - phi, '#8A9099']]) { ctx.save(); ctx.translate(cx + Math.cos(aa) * rc, cy + Math.sin(aa) * rc); ctx.rotate(aa);
            rr(ctx, -h * 0.55, -R * 0.03, h * 1.1, R * 0.06, 4); ctx.fillStyle = col; ctx.fill(); ctx.restore(); } }
        ctx.restore(); }
    }
    // masa wtórna (powierzchnia cierna + piasta)
    if (mass2 > 0) {
      ctx.save(); ctx.globalAlpha *= mass2; const r2 = (single ? R * 0.84 : rM2) * lerp(0.85, 1, eo(mass2)), sp2 = spin + phi;
      ctx.shadowColor = 'rgba(0,0,0,0.6)'; ctx.shadowBlur = R * 0.06; ctx.beginPath(); ctx.arc(cx, cy, r2, 0, TAU); ctx.fillStyle = '#16181C'; ctx.fill(); ctx.shadowColor = 'transparent';
      metalDisc(ctx, cx, cy, r2, { base: 0.55, rot: sp2 + 0.9 });
      // szczotkowana powierzchnia cierna
      ctx.save(); ctx.beginPath(); ctx.arc(cx, cy, r2 * 0.94, 0, TAU); ctx.arc(cx, cy, Math.max(rF0, r2 * 0.5), 0, TAU, true); ctx.clip('evenodd');
      for (let i = 0; i < 40; i++) ring(ctx, cx, cy, lerp(r2 * 0.5, r2 * 0.94, i / 40), 1, `rgba(255,255,255,${0.025 + hash(i) * 0.04})`); ctx.restore();
      ring(ctx, cx, cy, r2 * 0.94, 1.2, 'rgba(255,255,255,0.18)'); ring(ctx, cx, cy, r2 * 0.5, 1.2, 'rgba(0,0,0,0.5)');
      // otwory mocujące docisk
      for (let i = 0; i < 6; i++) { const a = sp2 + i / 6 * TAU; const x = cx + Math.cos(a) * r2 * 0.97, y = cy + Math.sin(a) * r2 * 0.97;
        ctx.beginPath(); ctx.arc(x, y, R * 0.022, 0, TAU); ctx.fillStyle = '#0B0C0E'; ctx.fill(); }
      // piasta
      metalDisc(ctx, cx, cy, Math.max(rHub, r2 * 0.36), { base: 0.36, rot: sp2 + 2 });
      for (let i = 0; i < 8; i++) { const a = sp2 + i / 8 * TAU + 0.2, rb = R * 0.13; const x = cx + Math.cos(a) * rb, y = cy + Math.sin(a) * rb;
        ctx.beginPath(); ctx.arc(x, y, R * 0.024, 0, TAU); ctx.fillStyle = '#0A0B0D'; ctx.fill(); ctx.lineWidth = 1; ctx.strokeStyle = 'rgba(255,255,255,0.18)'; ctx.stroke(); }
      ctx.beginPath(); ctx.arc(cx, cy, R * 0.065, 0, TAU); ctx.fillStyle = '#050506'; ctx.fill();
      ctx.restore();
    }
    // odblask krawędzi
    ctx.beginPath(); ctx.arc(cx, cy, rT - 1, Math.PI * 1.05, Math.PI * 1.6); ctx.lineWidth = 2; ctx.strokeStyle = 'rgba(255,255,255,0.35)'; ctx.stroke();
    ctx.restore();
  }
  // --- rysunek liniowy (najpierw się rysuje, potem gaśnie pod metalem)
  const la = line * (1 - fill * 0.85);
  if (line > 0 && la > 0.01) {
    ctx.save(); ctx.globalAlpha *= clamp(la * 1.2); ctx.strokeStyle = C.orange; ctx.lineWidth = 2; ctx.lineCap = 'round';
    const D = (r, k0, k1) => poly(ctx, arcPts(cx, cy, r, -Math.PI / 2 + spin, -Math.PI / 2 + spin + TAU, 160), clamp((line - k0) / (k1 - k0)));
    D(rT, 0, 0.45); D(rG, 0.08, 0.5); D(R * 0.84, 0.18, 0.62); D(R * 0.5, 0.28, 0.72); D(R * 0.3, 0.36, 0.8); D(R * 0.065, 0.5, 0.9);
    // osie konstrukcyjne
    ctx.setLineDash([10, 10]); ctx.globalAlpha *= 0.5; poly(ctx, [[cx - R * 1.12, cy], [cx + R * 1.12, cy]], clamp((line - 0.4) / 0.5)); poly(ctx, [[cx, cy - R * 1.12], [cx, cy + R * 1.12]], clamp((line - 0.45) / 0.5)); ctx.setLineDash([]);
    ctx.restore();
  }
  ctx.restore();
}

// odnośnik z etykietą: kropka na obiekcie → linia łamana → tekst (k 0..1)
function callout(ctx, x0, y0, x1, y1, label, sub, k, o = {}) {
  if (k <= 0) return; const { color = C.white, side = 1, alpha = 1, dot = C.orange } = o; const xe = x1 + side * 40;
  ctx.save(); ctx.globalAlpha *= alpha;
  ctx.beginPath(); ctx.arc(x0, y0, 7 * eo(clamp(k * 3)), 0, TAU); ctx.fillStyle = dot; ctx.fill(); ctx.beginPath(); ctx.arc(x0, y0, 14 * eo(clamp(k * 3)), 0, TAU); ctx.lineWidth = 1.5; ctx.strokeStyle = hexA(dot, 0.5); ctx.stroke();
  ctx.strokeStyle = hexA(C.white, 0.55); ctx.lineWidth = 1.5; poly(ctx, [[x0, y0], [x1, y1], [xe, y1]], clamp((k - 0.15) / 0.5));
  const tk = clamp((k - 0.55) / 0.45), al = side > 0 ? 'left' : 'right', tx = xe + side * 14;
  mask(ctx, side > 0 ? tx - 4 : tx - 600, y1 - 46, 604, sub ? 92 : 62, tk, 0, () => {
    text(ctx, label, tx, y1 + 11, { f: F.H, size: 32, color, align: al });
    if (sub) text(ctx, sub, tx, y1 + 44, { f: F.M, size: 19, color: C.mute, align: al, ls: 2 });
  });
  ctx.restore();
}

// półokrągły zegar obrotów 0–5 ×1000 (styl cienkiej linii)
function gauge(ctx, cx, cy, r, val, o = {}) {
  const { alpha = 1, zones = [], needle = C.white, label = '×1000 OBR/MIN', draw = 1, max = 5 } = o; if (alpha <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha; const a0 = Math.PI, a1 = TAU, ang = v => lerp(a0, a1, clamp(v / max));
  ctx.lineCap = 'butt'; ctx.lineWidth = r * 0.07; ctx.strokeStyle = '#23262D'; poly(ctx, arcPts(cx, cy, r, a0, a1, 90), draw);
  for (const [v0, v1, col, k = 1] of zones) { if (k <= 0) continue; ctx.strokeStyle = col; ctx.lineWidth = r * 0.07; poly(ctx, arcPts(cx, cy, r, ang(v0), lerp(ang(v0), ang(v1), eo(k)), 60)); }
  for (let i = 0; i <= max * 4; i++) { const v = i / 4, a = ang(v), maj = i % 4 === 0, k = clamp((draw - i / (max * 4) * 0.8) * 4); if (k <= 0) continue;
    const r1 = r * 0.9, r2 = r * (maj ? 0.8 : 0.85); ctx.globalAlpha = alpha * k; ctx.beginPath(); ctx.moveTo(cx + Math.cos(a) * r1, cy + Math.sin(a) * r1); ctx.lineTo(cx + Math.cos(a) * r2, cy + Math.sin(a) * r2);
    ctx.lineWidth = maj ? 3 : 1.5; ctx.strokeStyle = maj ? C.white : C.mute; ctx.stroke();
    if (maj) text(ctx, String(v), cx + Math.cos(a) * r * 0.68, cy + Math.sin(a) * r * 0.68 + 10, { f: F.M, size: 30, color: C.mute, align: 'center' }); }
  ctx.globalAlpha = alpha * clamp(draw * 2 - 1);
  text(ctx, label, cx, cy + 62, { f: F.M, size: 20, color: C.mute, align: 'center', ls: 3 });
  const a = ang(val); ctx.beginPath(); ctx.moveTo(cx - Math.cos(a) * r * 0.1, cy - Math.sin(a) * r * 0.1); ctx.lineTo(cx + Math.cos(a) * r * 0.86, cy + Math.sin(a) * r * 0.86);
  ctx.lineWidth = 5; ctx.lineCap = 'round'; ctx.strokeStyle = needle; ctx.stroke();
  ctx.beginPath(); ctx.arc(cx, cy, 14, 0, TAU); ctx.fillStyle = C.bg; ctx.fill(); ctx.lineWidth = 4; ctx.stroke();
  ctx.restore();
}
// kontrolka biegu: przewijanie cyfr (g – liczba ułamkowa, np. 5 → 4 → 3)
function gearBox(ctx, cx, cy, g, o = {}) {
  const { alpha = 1, color = C.orange, s = 1 } = o; if (alpha <= 0) return; const w = 150 * s, h = 170 * s;
  ctx.save(); ctx.globalAlpha *= alpha; card(ctx, cx - w / 2, cy - h / 2, w, h, { r: 22 * s, shadow: false, border: hexA(color, 0.6), bw: 2 });
  kicker(ctx, 'BIEG', cx - w / 2 + 22 * s, cy - h / 2 + 36 * s, { size: 17 * s, color: C.mute, ls: 4 });
  ctx.save(); rr(ctx, cx - w / 2, cy - h / 2 + 44 * s, w, h - 50 * s, 0); ctx.clip();
  const lo = Math.floor(g), f = g - lo, dy = (h - 50 * s) * 0.92;
  for (const [v, off] of [[lo, f * dy], [lo + 1, f * dy - dy]]) text(ctx, String(v), cx, cy + 56 * s + off, { f: F.M, size: 112 * s, color, align: 'center' });
  ctx.restore(); ctx.restore();
}
// pedał sprzęgła (bok), press 0..1
function clutchPedal(ctx, x, y, s, press, o = {}) {
  const { alpha = 1, color = C.white } = o; ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(x, y);
  const ang = lerp(0.18, 0.62, eio(press)), L = 300 * s;
  ctx.strokeStyle = hexA(C.white, 0.25); ctx.lineWidth = 2; ctx.setLineDash([6, 8]); ctx.beginPath(); ctx.arc(0, 0, L, Math.PI / 2 - 0.62, Math.PI / 2 - 0.12); ctx.stroke(); ctx.setLineDash([]);
  ctx.rotate(-ang); ctx.lineWidth = 7 * s; ctx.lineCap = 'round'; ctx.strokeStyle = color; ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(0, L); ctx.stroke();
  ctx.translate(0, L); ctx.rotate(ang * 0.4); rr(ctx, -70 * s, -10 * s, 140 * s, 34 * s, 10 * s); ctx.lineWidth = 4 * s; ctx.strokeStyle = C.orange; ctx.stroke(); ctx.fillStyle = hexA(C.orange, 0.15); ctx.fill();
  ctx.restore(); ctx.save(); ctx.globalAlpha *= alpha; ctx.beginPath(); ctx.arc(x, y, 12 * s, 0, TAU); ctx.fillStyle = C.bg; ctx.fill(); ctx.lineWidth = 4; ctx.strokeStyle = color; ctx.stroke(); ctx.restore();
}
// fala dźwięku/drgań w panelu: fn(u) -> -1..1
function wave(ctx, x, y, w, h, fn, o = {}) {
  const { color = C.orange, lw = 3, k = 1, n = 260 } = o; const pts = [];
  for (let i = 0; i <= n; i++) { const u = i / n; pts.push([x + u * w, y + fn(u) * h / 2]); }
  ctx.save(); ctx.lineWidth = lw; ctx.strokeStyle = color; ctx.lineJoin = 'round'; poly(ctx, pts, k); ctx.restore(); return pts;
}
// telefon (tylko ramka + ekran z logo – bez wymyślonego interfejsu)
function phone(ctx, x, y, w, h, o = {}) {
  const { alpha = 1, screen = null } = o; if (alpha <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.shadowColor = 'rgba(0,0,0,0.6)'; ctx.shadowBlur = 70; ctx.shadowOffsetY = 30;
  rr(ctx, x, y, w, h, w * 0.14); ctx.fillStyle = '#1C1F25'; ctx.fill(); ctx.shadowColor = 'transparent';
  const bg = ctx.createLinearGradient(x, y, x + w, y + h); bg.addColorStop(0, '#3A3F48'); bg.addColorStop(0.5, '#1A1C21'); bg.addColorStop(1, '#2E323A');
  ctx.lineWidth = 3; ctx.strokeStyle = bg; ctx.stroke();
  const b = w * 0.04, sx = x + b, sy = y + b, sw = w - 2 * b, sh = h - 2 * b;
  ctx.save(); rr(ctx, sx, sy, sw, sh, w * 0.11); ctx.clip(); ctx.fillStyle = '#080A0D'; ctx.fillRect(sx, sy, sw, sh); if (screen) screen(sx, sy, sw, sh); ctx.restore();
  rr(ctx, x + w / 2 - w * 0.14, sy + w * 0.035, w * 0.28, w * 0.075, w * 0.04); ctx.fillStyle = '#000'; ctx.fill();
  ctx.restore();
}

// układ napędowy z boku (line-art): silnik → dwumasa → sprzęgło → skrzynia
function drivetrain(ctx, x, y, s, k, hi = 0, o = {}) {
  const { alpha = 1 } = o; ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(x, y); ctx.scale(s, s);
  ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  const L = (pts, kk, col = hexA(C.white, 0.7), lw = 2.5) => { ctx.strokeStyle = col; ctx.lineWidth = lw / s; poly(ctx, pts, kk); };
  const seg = (a, b) => clamp((k - a) / (b - a));
  // blok silnika + 4 cylindry
  L(rrPts(-430, -170, 300, 300, 26), seg(0, 0.35));
  for (let i = 0; i < 4; i++) L(rrPts(-410 + i * 70, -250, 52, 80, 10), seg(0.1 + i * 0.04, 0.4 + i * 0.04));
  L([[-430, 60], [-130, 60]], seg(0.2, 0.45), hexA(C.white, 0.3));
  // wał
  L([[-130, 0], [560, 0]], seg(0.3, 0.7), hexA(C.white, 0.35), 2);
  // dwumasa (z boku – dwa dyski + sprężyny)
  const dk = seg(0.35, 0.65), col = mix('#BFC3C9', C.orange, hi);
  ctx.save(); if (hi > 0) { ctx.shadowColor = hexA(C.orange, 0.6 * hi); ctx.shadowBlur = 30; }
  L(rrPts(-110, -200, 34, 400, 10), dk, col, 3); L(rrPts(-66, -170, 30, 340, 10), dk, col, 3);
  ctx.restore();
  if (dk > 0.5) { ctx.save(); ctx.globalAlpha *= clamp((dk - 0.5) * 2); for (const yy of [-130, 130]) { ctx.strokeStyle = col; ctx.lineWidth = 2.5 / s;
    ctx.beginPath(); for (let i = 0; i <= 8; i++) ctx.lineTo(-76 + (i % 2 ? 8 : -8), yy - 40 + i * 10); ctx.stroke(); } ctx.restore(); }
  // sprzęgło
  L(rrPts(-20, -150, 22, 300, 8), seg(0.45, 0.72), hexA(C.white, 0.6));
  // skrzynia biegów (trapez)
  L([[20, -190], [300, -120], [520, -70], [520, 70], [300, 120], [20, 190], [20, -190]], seg(0.5, 0.95));
  L([[300, -120], [300, 120]], seg(0.7, 0.95), hexA(C.white, 0.25));
  ctx.restore();
}
