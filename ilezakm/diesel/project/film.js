// IleZaKm — „Jak działa silnik diesla” (4 suwy, samozapłon, świece żarowe)
// Cały film = deterministyczna funkcja czasu renderFrame(ctx, t). Wymaga lib.js + timings.js.
'use strict';

const DUR = 87.55;
const AIR = C.blue, HEAT = C.orange, EXH = '#9AA1AB', LINE = '#C9D2DC', FUEL = '#F7C21B';

// =====================================================================
//  MODEL: przekrój jednego cylindra (współrzędne świata, widok z boku)
// =====================================================================
const G = {
  deck: 520, boreL: 370, boreR: 710,
  crank: [540, 1245], r: 190, rod: 420, pinOff: 95, pW: 330, pH: 160,
  camI: [420, 205], camE: [660, 205], camR: 38, lift: 32,
  vI: 420, vE: 660, vR: 48,
  inj: 540, glowTop: [606, 336], glowTip: [576, 538],
};
// pozycja tłoka (góra denka) dla kąta wału θ (stopnie, 0 = GMP)
function pistonTop(th) {
  const a = th * Math.PI / 180, r = G.r, L = G.rod;
  const pinY = G.crank[1] - (r * Math.cos(a) + Math.sqrt(L * L - Math.pow(r * Math.sin(a), 2)));
  return pinY - G.pinOff;
}
function crankPin(th) { const a = th * Math.PI / 180; return [G.crank[0] + G.r * Math.sin(a), G.crank[1] - G.r * Math.cos(a)]; }
const TDC = pistonTop(0), BDC = pistonTop(180);
// fazy rozrządu (kąt wału w cyklu 0–720)
function liftAt(p, a, b) { if (p < a || p > b) return 0; const s = (p - a) / (b - a); return G.lift * Math.pow(Math.sin(Math.PI * s), 1.3); }
const liftI = p => liftAt(p, 0, 215), liftE = p => liftAt(p, 540, 720);

// ---------- oś czasu kąta wału ----------
const THK = [[0, 0], [11.42, 0], [15.6, 180], [20.62, 180], [21.3, 214], [21.4, 214], [24.9, 360], [38.18, 360], [39.5, 500],
  [40.44, 500], [41.4, 540], [44.52, 540], [45.3, 585], [46.24, 585], [47.44, 720], [49.9, 720], [51.7, 2160], [57.4, 2160], [59.4, 2880]];
function theta(t, hook) {
  if (hook === 'B' && t < 4.4) return lerp(180, 360, eio(P(t, 0.35, 2.0)));
  for (let i = 0; i < THK.length - 1; i++) {
    const [ta, a] = THK[i], [tb, b] = THK[i + 1];
    if (t <= tb) return t <= ta ? a : lerp(a, b, eio(P(t, ta, tb)));
  }
  return THK[THK.length - 1][1];
}
// stan gazu w cylindrze
function gas(t, th, hook) {
  const cyc = Math.floor(th / 720), p = ((th % 720) + 720) % 720;
  const g = { fill: 0, out: 0, heat: 0, flash: 0, burnt: 0, grey: 0, mist: 0, p };
  g.fill = p < 180 ? p / 180 : 1;
  if (p >= 540) g.out = (p - 540) / 180;
  const story = cyc === 0 && !(hook === 'B' && t < 4.4);
  if (hook === 'B' && t < 4.4) { g.fill = 1; g.heat = P(t, 1.1, 1.9); return g; }
  if (story) {
    if (t < 11.42) g.fill = 0;
    g.heat = p >= 214 ? P(t, 26.42, 27.0) : 0;
    g.mist = P(t, 32.88, 33.4) * (1 - P(t, 36.16, 36.5));
    g.flash = t >= 36.16 ? Math.exp(-(t - 36.16) / 0.45) * P(t, 36.16, 36.24) : 0;
    g.burnt = P(t, 36.16, 36.3);
    g.grey = P(t, 41.6, 42.6);
  } else { // praca ciągła – stan z fazy
    g.heat = p < 214 ? 0 : p < 360 ? P(p, 250, 350) : 1;
    g.mist = p > 345 && p < 372 ? 1 : 0;
    g.flash = p >= 360 && p < 430 ? Math.exp(-(p - 362) / 28) * P(p, 360, 364) : 0;
    g.burnt = p >= 362 ? 1 : 0;
    g.grey = p >= 362 ? P(p, 420, 540) : 0;
  }
  return g;
}

// ---------- geometria części (ścieżki do rysowania) ----------
const PORT_I = (() => { // kanał dolotowy (zamknięty kształt)
  const up = [], lo = [];
  for (let i = 0; i <= 20; i++) { const s = i / 20; // krzywe kwadratowe
    const q = (p0, c, p1) => [(1 - s) * (1 - s) * p0[0] + 2 * (1 - s) * s * c[0] + s * s * p1[0], (1 - s) * (1 - s) * p0[1] + 2 * (1 - s) * s * c[1] + s * s * p1[1]];
    up.push(q([300, 370], [446, 372], [466, 520])); lo.push(q([300, 452], [368, 454], [374, 520]));
  }
  return { up, lo, shape: [...up, ...lo.slice().reverse(), up[0]], center: up.map((u, i) => [(u[0] + lo[i][0]) / 2, (u[1] + lo[i][1]) / 2]) };
})();
const mirrorX = pts => pts.map(([x, y]) => [1080 - x, y]);
const PORT_E = { up: mirrorX(PORT_I.up), lo: mirrorX(PORT_I.lo), shape: mirrorX(PORT_I.shape), center: mirrorX(PORT_I.center) };

function valvePts(x, L) {
  return [[x - G.vR, 520 + L], [x + G.vR, 520 + L], [x + G.vR, 512 + L], [x + 11, 494 + L], [x + 7, 470 + L], [x + 7, 278 + L],
    [x - 7, 278 + L], [x - 7, 470 + L], [x - 11, 494 + L], [x - G.vR, 512 + L], [x - G.vR, 520 + L]];
}
function camPts(c, psi, win) { // profil krzywki w obrocie psi (rad), styczny z popychaczem
  const pts = [];
  for (let i = 0; i <= 90; i++) {
    const b = i / 90 * Math.PI * 2; // kąt lokalny
    const pDeg = ((2 * (90 - b * 180 / Math.PI)) % 720 + 720) % 720;
    const r = G.camR + win(pDeg);
    pts.push([c[0] + Math.cos(b + psi) * r, c[1] + Math.sin(b + psi) * r]);
  }
  return pts;
}
function pistonPts(yT) {
  const xL = 540 - G.pW / 2, xR = 540 + G.pW / 2;
  const bowl = []; for (let i = 0; i <= 24; i++) { const s = i / 24, x = lerp(445, 635, s); const d = Math.sin(Math.PI * s); const bump = Math.exp(-Math.pow((s - 0.5) / 0.09, 2)) * 16; bowl.push([x, yT + d * 40 - bump]); }
  return [[xL, yT], [445, yT], ...bowl, [xR, yT], [xR, yT + G.pH - 14], [xR - 14, yT + G.pH], [xL + 14, yT + G.pH], [xL, yT + G.pH - 14], [xL, yT]];
}
const GLOW_PTS = (() => { // świeca żarowa – oś od głowicy do komory
  const [x0, y0] = G.glowTop, [x1, y1] = G.glowTip, dx = x1 - x0, dy = y1 - y0, L = Math.hypot(dx, dy), nx = -dy / L, ny = dx / L;
  const at = (s, w) => [x0 + dx * s + nx * w, y0 + dy * s + ny * w];
  return { body: [at(0, -9), at(0.82, -9), at(0.82, -5), at(1, -5), at(1, 5), at(0.82, 5), at(0.82, 9), at(0, 9), at(0, -9)],
    nut: [at(-0.12, -17), at(0.02, -17), at(0.02, 17), at(-0.12, 17), at(-0.12, -17)], tipA: at(0.82, 0), tipB: at(1, 0), at };
})();
const INJ_PTS = [[524, 150], [556, 150], [556, 470], [548, 506], [548, 530], [532, 530], [532, 506], [524, 470], [524, 150]];

// ---------- kamera ----------
const CAM = {
  INTRO: [540, 840, 0.74, 900], FULL: [540, 830, 0.80, 830], COMPACT: [540, 830, 0.60, 690],
  INJ: [552, 520, 2.2, 690], CRANK: [540, 1150, 1.2, 760], GLOW: [582, 470, 2.1, 690], HEAD: [540, 470, 1.45, 700],
};
const CAMK = [
  [0, 'INTRO'], [9.0, 'INTRO'], [9.6, 'FULL'], [15.75, 'FULL'], [16.2, 'INJ'], [17.3, 'INJ'], [17.8, 'FULL'],
  [22.4, 'FULL'], [22.85, 'COMPACT'], [29.3, 'COMPACT'], [29.95, 'INJ'], [36.9, 'INJ'], [37.45, 'FULL'],
  [39.5, 'FULL'], [40.0, 'CRANK'], [41.9, 'CRANK'], [42.5, 'FULL'], [47.2, 'FULL'], [47.6, 'COMPACT'],
  [51.3, 'COMPACT'], [51.75, 'GLOW'], [57.2, 'FULL'], [59.3, 'FULL'], [59.65, 'COMPACT'],
];
function camAt(t) {
  let c = CAM[CAMK[0][1]];
  for (let i = 0; i < CAMK.length - 1; i++) {
    const [ta, a] = CAMK[i], [tb, b] = CAMK[i + 1];
    if (t >= ta && t <= tb) { const k = eio(P(t, ta, tb)), A1 = CAM[a], B1 = CAM[b]; c = A1.map((v, j) => lerp(v, B1[j], k)); break; }
    if (t > tb) c = CAM[b];
  }
  // zbliżenie ★ na samozapłonie
  const push = P(t, 36.0, 36.4) * (1 - P(t, 36.9, 37.4));
  if (push > 0) c = [c[0], c[1], c[2] * (1 + 0.07 * eio(push)), c[3]];
  return { x: c[0], y: c[1], s: c[2], sy: c[3] };
}
const w2s = (cam, [x, y]) => [(x - cam.x) * cam.s + 540, (y - cam.y) * cam.s + cam.sy];

// =====================================================================
//  RYSOWANIE MODELU
// =====================================================================
let HATCH = null;
function hatchPattern(ctx) {
  if (HATCH) return HATCH;
  const c = mkCanvas(14, 14), g = c.getContext('2d');
  g.strokeStyle = 'rgba(201,210,220,0.17)'; g.lineWidth = 1.2; g.beginPath(); g.moveTo(-2, 16); g.lineTo(16, -2); g.moveTo(-2, 2); g.lineTo(2, -2); g.moveTo(12, 16); g.lineTo(16, 12); g.stroke();
  HATCH = ctx.createPattern(c, 'repeat'); return HATCH;
}
function pathOf(pts) { const p = new Path2D(); pts.forEach(([x, y], i) => (i ? p.lineTo(x, y) : p.moveTo(x, y))); p.closePath(); return p; }

// rysuje model; st = { k (rysowanie 0..1), alpha, hl:{part:0..1}, t, th, hook }
function engine(ctx, cam, st) {
  const { t, th } = st, k = st.k ?? 1, A0 = st.alpha ?? 1, hl = st.hl || {};
  if (A0 <= 0) return;
  const p = ((th % 720) + 720) % 720, LI = liftI(p), LE = liftE(p), yT = pistonTop(th);
  const lw = (px) => px / cam.s;
  const rv = (a, b) => eo(P(k, a, b));
  const hcol = (h, base = LINE, acc = HEAT) => mix(base, acc, clamp(h));
  ctx.save(); ctx.globalAlpha *= A0;
  ctx.translate(540, cam.sy); ctx.scale(cam.s, cam.s); ctx.translate(-cam.x, -cam.y);
  ctx.lineCap = 'round'; ctx.lineJoin = 'round';

  // oś cylindra (kreska-kropka)
  ctx.save(); ctx.setLineDash([lw(26), lw(8), lw(4), lw(8)]); ctx.strokeStyle = 'rgba(100,169,222,0.28)'; ctx.lineWidth = lw(1.2);
  poly(ctx, [[540, 90], [540, 1520]], rv(0, 0.25)); ctx.restore();

  // --- przekroje (kreskowanie) ---
  const hk = P(k, 0.55, 0.9);
  if (hk > 0) {
    ctx.save(); ctx.globalAlpha *= hk; ctx.fillStyle = hatchPattern(ctx);
    const head = new Path2D(); head.rect(300, 330, 480, 190); head.addPath(pathOf(PORT_I.shape)); head.addPath(pathOf(PORT_E.shape));
    head.addPath(pathOf([[G.vI - 9, 330], [G.vI + 9, 330], [G.vI + 9, 480], [G.vI - 9, 480]]));
    head.addPath(pathOf([[G.vE - 9, 330], [G.vE + 9, 330], [G.vE + 9, 480], [G.vE - 9, 480]]));
    head.addPath(pathOf(INJ_PTS.map(([x, y]) => [x + (x < 540 ? -3 : 3), y]))); head.addPath(pathOf(GLOW_PTS.body));
    ctx.fill(head, 'evenodd');
    ctx.fillRect(330, 520, 40, 490); ctx.fillRect(710, 520, 40, 490);
    ctx.restore();
  }
  // --- głowica, tuleja, blok ---
  ctx.strokeStyle = LINE; ctx.lineWidth = lw(2.2);
  poly(ctx, [[300, 520], [300, 330], [780, 330], [780, 520]], rv(0.05, 0.35));
  poly(ctx, [[300, 520], [300, 1010], [252, 1110], [252, 1380]], rv(0.15, 0.45)); poly(ctx, [[780, 520], [780, 1010], [828, 1110], [828, 1380]], rv(0.15, 0.45));
  poly(ctx, [[330, 520], [330, 1010]], rv(0.15, 0.4)); poly(ctx, [[750, 520], [750, 1010]], rv(0.15, 0.4));
  ctx.lineWidth = lw(2.6);
  poly(ctx, [[370, 520], [370, 1010]], rv(0.12, 0.4)); poly(ctx, [[710, 520], [710, 1010]], rv(0.12, 0.4));
  poly(ctx, [[300, 520], [374, 520]], rv(0.1, 0.3)); poly(ctx, [[466, 520], [614, 520]], rv(0.1, 0.3)); poly(ctx, [[706, 520], [780, 520]], rv(0.1, 0.3));
  // linia przerwania (zygzak) – przekrój częściowy
  ctx.lineWidth = lw(1.4); ctx.strokeStyle = 'rgba(201,210,220,0.55)';
  const brk = []; for (let i = 0; i <= 16; i++) brk.push([252 + i * 36.0, 1380 + (i % 2 ? 10 : -10)]);
  poly(ctx, brk, rv(0.3, 0.55));
  // kanały
  ctx.strokeStyle = hcol(hl.portI || 0, LINE, AIR); ctx.lineWidth = lw(2.2); poly(ctx, PORT_I.up, rv(0.2, 0.5)); poly(ctx, PORT_I.lo, rv(0.2, 0.5));
  ctx.strokeStyle = hcol(hl.portE || 0, LINE, EXH); poly(ctx, PORT_E.up, rv(0.2, 0.5)); poly(ctx, PORT_E.lo, rv(0.2, 0.5));
  // pokrywa zaworów (linia ukryta)
  ctx.save(); ctx.setLineDash([lw(10), lw(8)]); ctx.strokeStyle = 'rgba(201,210,220,0.35)'; ctx.lineWidth = lw(1.4);
  poly(ctx, [[330, 330], [330, 140], [750, 140], [750, 330]], rv(0.35, 0.6)); ctx.restore();

  // --- gaz w cylindrze (pod tłokiem nic) ---
  if (st.gas) drawGas(ctx, cam, st, yT, LI, LE);

  // --- zawory, krzywki, popychacze, sprężyny ---
  const valve = (x, L, c, win, h, accent, psiSign) => {
    const col = hcol(h, LINE, accent);
    ctx.save(); if (h > 0) { ctx.shadowColor = accent; ctx.shadowBlur = 18 * h; }
    ctx.strokeStyle = col; ctx.lineWidth = lw(h > 0 ? lerp(2.2, 3.4, h) : 2.2);
    poly(ctx, valvePts(x, L), rv(0.45, 0.8)); ctx.restore();
    // sprężyna
    ctx.strokeStyle = 'rgba(201,210,220,0.7)'; ctx.lineWidth = lw(1.5);
    const y0 = 282 + L, y1 = 330, n = 7, sp = [];
    for (let i = 0; i <= n * 2; i++) sp.push([x + (i % 2 ? 26 : -26), lerp(y0, y1, i / (n * 2))]);
    poly(ctx, sp, rv(0.55, 0.85));
    // popychacz (szklanka)
    ctx.strokeStyle = LINE; ctx.lineWidth = lw(2);
    poly(ctx, rrPts(x - 26, G.camR + c[1] + L, 52, 36, 5, 4), rv(0.55, 0.85));
    // krzywka (pół obrotu na obrót wału)
    const psi = psiSign * th / 2 * Math.PI / 180;
    ctx.strokeStyle = LINE; ctx.lineWidth = lw(2.2); poly(ctx, camPts(c, psi, win), rv(0.5, 0.85));
    ctx.beginPath(); ctx.arc(c[0], c[1], 10, 0, 7); ctx.globalAlpha *= rv(0.6, 0.9); ctx.stroke(); ctx.globalAlpha /= Math.max(0.001, rv(0.6, 0.9));
  };
  valve(G.vI, LI, G.camI, liftI, hl.valveI || 0, AIR, 1);
  valve(G.vE, LE, G.camE, liftE, hl.valveE || 0, EXH === '#9AA1AB' ? '#C4CBD4' : EXH, 1);

  // --- wtryskiwacz ---
  ctx.save(); const hi = hl.inj || 0; if (hi > 0) { ctx.shadowColor = FUEL; ctx.shadowBlur = 16 * hi; }
  ctx.strokeStyle = hcol(hi, LINE, FUEL); ctx.lineWidth = lw(hi ? lerp(2.2, 3.2, hi) : 2.2); poly(ctx, INJ_PTS, rv(0.6, 0.9));
  ctx.restore();
  ctx.strokeStyle = 'rgba(201,210,220,0.55)'; ctx.lineWidth = lw(1.4); poly(ctx, [[540, 150], [540, 110], [600, 80], [760, 80]], rv(0.65, 0.9));
  // --- świeca żarowa ---
  const hg = hl.glow || 0, heatG = st.glowHeat || 0;
  ctx.save(); if (hg > 0) { ctx.shadowColor = HEAT; ctx.shadowBlur = 14 * hg; }
  ctx.strokeStyle = hcol(hg, LINE, HEAT); ctx.lineWidth = lw(hg ? lerp(1.8, 3, hg) : 1.8);
  poly(ctx, GLOW_PTS.body, rv(0.65, 0.95)); poly(ctx, GLOW_PTS.nut, rv(0.7, 0.95)); ctx.restore();
  if (heatG > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; const [a, b] = [GLOW_PTS.tipA, GLOW_PTS.tipB];
    const g2 = ctx.createRadialGradient(b[0], b[1], 2, b[0], b[1], 60); g2.addColorStop(0, hexA('#FFB060', 0.9 * heatG)); g2.addColorStop(1, 'rgba(0,0,0,0)');
    ctx.fillStyle = g2; ctx.fillRect(b[0] - 60, b[1] - 60, 120, 120);
    ctx.strokeStyle = hexA('#FFC27A', heatG); ctx.lineWidth = lw(6); ctx.beginPath(); ctx.moveTo(...a); ctx.lineTo(...b); ctx.stroke(); ctx.restore(); }

  // --- tłok, korbowód, wał ---
  const hp = hl.piston || 0;
  ctx.fillStyle = 'rgba(14,16,19,0.92)'; ctx.globalAlpha *= 1; ctx.fill(pathOf(pistonPts(yT)));
  ctx.save(); if (hp > 0) { ctx.shadowColor = HEAT; ctx.shadowBlur = 16 * hp; }
  ctx.strokeStyle = hcol(hp); ctx.lineWidth = lw(2.6); poly(ctx, pistonPts(yT), rv(0.3, 0.7)); ctx.restore();
  ctx.strokeStyle = 'rgba(201,210,220,0.6)'; ctx.lineWidth = lw(1.4);
  for (const dy of [20, 34, 48]) { poly(ctx, [[375, yT + dy], [396, yT + dy]], rv(0.6, 0.8)); poly(ctx, [[684, yT + dy], [705, yT + dy]], rv(0.6, 0.8)); }
  const pin = [540, yT + G.pinOff], cp = crankPin(th);
  // korbowód
  const dx = cp[0] - pin[0], dy = cp[1] - pin[1], L = Math.hypot(dx, dy), nx = -dy / L, ny = dx / L;
  const rodPts = [[pin[0] + nx * 22, pin[1] + ny * 22], [cp[0] + nx * 34, cp[1] + ny * 34], [cp[0] - nx * 34, cp[1] - ny * 34], [pin[0] - nx * 22, pin[1] - ny * 22], [pin[0] + nx * 22, pin[1] + ny * 22]];
  const hc = hl.crank || 0;
  ctx.fillStyle = 'rgba(14,16,19,0.9)'; ctx.fill(pathOf(rodPts));
  ctx.strokeStyle = hcol(hc * 0.6); ctx.lineWidth = lw(2.2); poly(ctx, rodPts, rv(0.4, 0.75));
  ctx.save(); ctx.setLineDash([lw(14), lw(8)]); ctx.strokeStyle = 'rgba(201,210,220,0.3)'; ctx.lineWidth = lw(1); poly(ctx, [pin, cp], rv(0.5, 0.8)); ctx.restore();
  ctx.strokeStyle = hcol(hp * 0.5); ctx.lineWidth = lw(2); poly(ctx, arcPts(pin[0], pin[1], 26, 0, 7, 30), rv(0.45, 0.8));
  poly(ctx, arcPts(pin[0], pin[1], 13, 0, 7, 20), rv(0.5, 0.8));
  // wał: przeciwwaga + czop
  const a = th * Math.PI / 180, cw = [];
  for (let i = 0; i <= 30; i++) { const b = a + (i / 30) * Math.PI; cw.push([G.crank[0] + Math.cos(b) * 150, G.crank[1] + Math.sin(b) * 150]); }
  const ex1 = [G.crank[0] + Math.cos(a - Math.PI / 2 + Math.PI / 2) * 0, 0];
  const web = [...cw, [cp[0] - Math.cos(a) * 46, cp[1] - Math.sin(a) * 46], [cp[0] + Math.cos(a) * 46, cp[1] + Math.sin(a) * 46], cw[0]];
  ctx.save(); if (hc > 0) { ctx.shadowColor = HEAT; ctx.shadowBlur = 18 * hc; }
  ctx.fillStyle = 'rgba(14,16,19,0.9)'; ctx.fill(pathOf(web));
  ctx.strokeStyle = hcol(hc); ctx.lineWidth = lw(hc ? lerp(2.2, 3.2, hc) : 2.2); poly(ctx, web, rv(0.45, 0.85));
  ctx.restore();
  ctx.strokeStyle = hcol(hc); ctx.lineWidth = lw(2.2);
  poly(ctx, arcPts(G.crank[0], G.crank[1], 42, 0, 7, 30), rv(0.5, 0.85)); poly(ctx, arcPts(cp[0], cp[1], 34, 0, 7, 26), rv(0.55, 0.9));
  ctx.beginPath(); ctx.arc(G.crank[0], G.crank[1], 5, 0, 7); ctx.fillStyle = LINE; ctx.globalAlpha *= rv(0.6, 0.9); ctx.fill();
  ctx.restore();
}

// ---------- gaz, mgiełka, rozbłysk ----------
const NP = 230;
function drawGas(ctx, cam, st, yT, LI, LE) {
  const g = st.gas, t = st.t;
  // wnętrze cylindra (clip)
  ctx.save();
  const vol = new Path2D(); vol.rect(371, 521, 338, Math.max(0, yT - 521) + 40); // +40: komora w denku
  ctx.clip(vol);
  // kolor bazowy
  const colOf = (f) => {
    let c = mix(AIR, HEAT, g.heat);
    if (g.burnt) c = mix(c, '#FFB45A', g.burnt);
    if (g.grey) c = mix(c, EXH, g.grey);
    return c;
  };
  const amp = 3 + g.heat * 5 + g.burnt * 3;
  const inX = [G.vI, 528], outX = [G.vE, 528];
  for (let i = 0; i < NP; i++) {
    const f = hash(i * 3.1), u = hash(i * 7.7 + 1), v = hash(i * 1.9 + 5);
    const ein = clamp((g.fill - f * 0.92) / 0.08); if (ein <= 0) continue;
    const eout = clamp((g.out - f * 0.92) / 0.08); if (eout >= 1) continue;
    const tx = 378 + u * 324 + (noise1(t * 1.3 + i) - 0.5) * amp * 2, ty = 528 + v * Math.max(8, yT - 536) + (noise1(t * 1.1 + i * 2.3) - 0.5) * amp * 2;
    let x = lerp(inX[0] + (u - 0.5) * 60, tx, eo(ein)), y = lerp(inX[1], ty, eo(ein));
    if (eout > 0) { x = lerp(x, outX[0] + (u - 0.5) * 60, eio(eout)); y = lerp(y, outX[1], eio(eout)); }
    const c = colOf(f), a = 0.85 * clamp(ein * 2) * (1 - eout);
    ctx.fillStyle = hexA(c, a); ctx.beginPath(); ctx.arc(x, y, 3.3, 0, 7); ctx.fill();
  }
  // mgiełka paliwa
  if (g.mist > 0) {
    const tip = [540, 530];
    for (const ang of [-62, -38, -14, 14, 38, 62]) {
      const r = ang * Math.PI / 180, dir = [Math.sin(r), Math.cos(r)];
      for (let j = 0; j < 26; j++) {
        const s = ((j / 26) + t * 1.6 * (1 + hash(j) * 0.3)) % 1, len = 150 * g.mist;
        const spread = (hash(j * 13 + ang) - 0.5) * 18 * s;
        const x = tip[0] + dir[0] * s * len + dir[1] * spread, y = tip[1] + dir[1] * s * len - dir[0] * spread * 0.2;
        ctx.fillStyle = hexA(FUEL, 0.75 * (1 - s * 0.6) * g.mist); ctx.beginPath(); ctx.arc(x, y, 1.6 + s * 1.6, 0, 7); ctx.fill();
      }
    }
  }
  // rozbłysk samozapłonu
  if (g.flash > 0.002) {
    ctx.save(); ctx.globalCompositeOperation = 'lighter';
    const fg = ctx.createRadialGradient(540, 560, 6, 540, 580, 300);
    fg.addColorStop(0, `rgba(255,240,215,${0.95 * g.flash})`); fg.addColorStop(0.35, `rgba(255,175,80,${0.6 * g.flash})`); fg.addColorStop(1, 'rgba(0,0,0,0)');
    ctx.fillStyle = fg; ctx.fillRect(360, 500, 360, 400); ctx.restore();
  }
  ctx.restore();
  // strumienie w kanałach
  const stream = (path, lift, col, dir, density) => {
    if (lift < 2) return; const k = clamp(lift / G.lift);
    for (let j = 0; j < density; j++) {
      let s = ((j / density) + t * 0.9 * dir + 10) % 1; if (dir < 0) s = 1 - s;
      const [x, y] = polyAt(path, s); const off = (hash(j * 5.3) - 0.5) * 34;
      ctx.fillStyle = hexA(col, 0.8 * k * Math.sin(Math.PI * s)); ctx.beginPath(); ctx.arc(x, y + off * 0.6, 3, 0, 7); ctx.fill();
    }
  };
  stream(PORT_I.center, LI * (st.streamI ?? 1), AIR, 1, 22);
  stream(PORT_E.center.slice().reverse(), LE * (st.streamE ?? 1), EXH, 1, 22);
}

// =====================================================================
//  ELEMENTY UI (etykiety, pigułka, karty)
// =====================================================================
function typeLabel(ctx, t, s, x, y, k, o = {}) { // etykieta wpisuje się sama
  const { color = LINE, size = 24, align = 'left', caret = true, alpha = 1 } = o;
  if (k <= 0) return;
  const n = Math.round([...s].length * clamp(k)), sub = [...s].slice(0, n).join('');
  ctx.save(); ctx.globalAlpha *= alpha;
  ctx.font = font(F.MONO, size); ctx.letterSpacing = '2px';
  const full = ctx.measureText(s).width + 2 * s.length, w = full + 28, h = size * 1.6;
  const x0 = align === 'left' ? x : x - w;
  rr(ctx, x0, y - h / 2, w, h, 6); ctx.fillStyle = 'rgba(14,16,19,0.88)'; ctx.fill(); ctx.lineWidth = 1.5; ctx.strokeStyle = hexA(color, 0.7); ctx.stroke();
  ctx.fillStyle = color; ctx.textBaseline = 'middle'; ctx.textAlign = 'left'; ctx.fillText(sub, x0 + 14, y + 1);
  if (caret && k < 1.0001 && (k < 1 || Math.floor(t * 3) % 2 === 0)) { const cw = ctx.measureText(sub).width + 2 * sub.length; ctx.fillRect(x0 + 15 + cw, y - size * 0.45, size * 0.5, size * 0.9); }
  ctx.restore();
  return x0 + (align === 'left' ? 0 : w);
}
// etykieta z linią odniesienia do punktu świata
function callout(ctx, t, cam, wp, label, k, o = {}) {
  if (k <= 0) return;
  const { side = -1, dx = 150, dy = 0, color = LINE, out = 0 } = o;
  const [sx, sy] = w2s(cam, wp);
  const a = clamp(k * 3) * (1 - out);
  let ex2 = sx + side * dx; const ey = sy + dy;
  ctx.font = font(F.MONO, 24); ctx.letterSpacing = '2px'; const lwid = ctx.measureText(label).width + 2 * label.length + 32;
  if (side > 0) ex2 = Math.min(ex2, 1000 - lwid); else ex2 = Math.max(ex2, 80 + lwid); ctx.letterSpacing = '0px';
  ctx.save(); ctx.globalAlpha *= a;
  ctx.beginPath(); ctx.arc(sx, sy, 6, 0, 7); ctx.fillStyle = color; ctx.fill();
  ctx.beginPath(); ctx.arc(sx, sy, 12, 0, 7); ctx.strokeStyle = hexA(color, 0.5); ctx.lineWidth = 1.5; ctx.stroke();
  ctx.strokeStyle = hexA(color, 0.8); ctx.lineWidth = 1.6; poly(ctx, [[sx, sy], [lerp(sx, ex2, 0.35), ey], [ex2, ey]], eo(P(k, 0, 0.35)));
  ctx.restore();
  typeLabel(ctx, t, label, ex2 + (side < 0 ? -4 : 4), ey, P(k, 0.3, 1), { color, align: side < 0 ? 'right' : 'left', alpha: 1 - out });
}
// pigułka kroku
const STEPS = [[9.2, '1', 'SSANIE', AIR], [17.78, '2', 'SPRĘŻANIE', AIR], [29.22, '3', 'PRACA', HEAT], [42.28, '4', 'WYDECH', EXH]];
function stepPill(ctx, t) {
  if (t < 9.0 || t > 47.4) return;
  let cur = -1; STEPS.forEach((s, i) => { if (t >= s[0] - 0.15) cur = i; }); if (cur < 0) return;
  const [ts, n, lab, col] = STEPS[cur];
  const k = eo(P(t, ts - 0.15, ts + 0.2)), out = P(t, 47.0, 47.4);
  ctx.save(); ctx.globalAlpha = (1 - out);
  // 4 kropki postępu cyklu
  const label = `KROK ${n}/4 · ${lab}`;
  ctx.font = font(F.MONO, 26); ctx.letterSpacing = '3px';
  const w = ctx.measureText(label).width + 3 * label.length + 84, h = 52, x0 = 540 - w / 2, y0 = 186;
  rr(ctx, x0, y0, w, h, 26); ctx.fillStyle = 'rgba(20,22,26,0.92)'; ctx.fill(); ctx.lineWidth = 1.5; ctx.strokeStyle = hexA(col, 0.65); ctx.stroke();
  ctx.beginPath(); ctx.arc(x0 + 30, y0 + h / 2, 14, 0, 7); ctx.fillStyle = col; ctx.fill();
  text(ctx, n, x0 + 30, y0 + h / 2 + 9, { f: F.X, size: 26, color: '#0B0C0E' });
  ctx.save(); ctx.beginPath(); ctx.rect(x0 + 50, y0, w - 50, h); ctx.clip();
  ctx.fillStyle = C.white; ctx.textBaseline = 'middle'; ctx.textAlign = 'left'; ctx.globalAlpha *= k; ctx.fillText(label, x0 + 56, y0 + h / 2 + 1 + (1 - k) * 20);
  ctx.restore();
  ctx.restore();
}
function counterCard(ctx, t, x, y, w, h, o) { panel(ctx, x, y, w, h, { r: 18, alpha: o.alpha, fill: 'rgba(20,22,26,0.94)', border: 'rgba(255,255,255,0.09)' }); }

// =====================================================================
//  ŚWIECA ZAPŁONOWA (hook) i ŻAROWA (duża ilustracja)
// =====================================================================
function sparkPlug(ctx, t, cx, cy, s, o = {}) {
  const { k = 1, alpha = 1, spark = 0, col = LINE } = o; if (alpha <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(cx, cy); ctx.scale(s, s); ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  ctx.strokeStyle = col; ctx.lineWidth = 3 / s * 1.0;
  const R = (a, b) => eo(P(k, a, b));
  poly(ctx, rrPts(-22, -330, 44, 50, 8, 4), R(0, 0.3)); // końcówka
  const ins = [[-30, -280], [30, -280]]; poly(ctx, ins, R(0.1, 0.3));
  for (let i = 0; i < 5; i++) { const y = -270 + i * 30; poly(ctx, [[-38, y], [38, y], [34, y + 22], [-34, y + 22], [-38, y]], R(0.1 + i * 0.05, 0.4 + i * 0.05)); }
  poly(ctx, [[-62, -110], [62, -110], [76, -82], [76, -40], [62, -12], [-62, -12], [-76, -40], [-76, -82], [-62, -110]], R(0.3, 0.6)); // sześciokąt
  poly(ctx, [[-30, -110], [-30, -12]], R(0.4, 0.6)); poly(ctx, [[30, -110], [30, -12]], R(0.4, 0.6));
  poly(ctx, [[-50, -12], [50, -12], [50, 10], [-50, 10], [-50, -12]], R(0.4, 0.65)); // podkładka
  poly(ctx, [[-42, 10], [-42, 120], [42, 120], [42, 10]], R(0.5, 0.75)); // gwint
  for (let y = 20; y < 120; y += 14) poly(ctx, [[-42, y], [42, y + 7]], R(0.55, 0.8));
  poly(ctx, [[0, 120], [0, 150]], R(0.7, 0.9)); poly(ctx, [[30, 120], [30, 168], [-2, 168]], R(0.75, 0.95)); // elektrody
  ctx.restore();
  if (spark > 0) { // iskra – krótkie, poszarpane wyładowanie
    ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.translate(cx, cy); ctx.scale(s, s);
    const ph = Math.floor(t * 18);
    ctx.strokeStyle = `rgba(190,225,255,${0.9 * spark})`; ctx.lineWidth = 2.2 / s * 1.2;
    ctx.shadowColor = '#9fd2ff'; ctx.shadowBlur = 16;
    ctx.beginPath(); ctx.moveTo(0, 150); for (let i = 1; i <= 4; i++) ctx.lineTo((hash(ph * 7 + i) - 0.5) * 10, 150 + i * 4.5); ctx.stroke();
    const g = ctx.createRadialGradient(0, 159, 1, 0, 159, 30); g.addColorStop(0, `rgba(200,230,255,${0.6 * spark})`); g.addColorStop(1, 'rgba(0,0,0,0)');
    ctx.fillStyle = g; ctx.fillRect(-30, 130, 60, 60); ctx.restore();
  }
}
function glowPlugBig(ctx, t, cx, cy, s, o = {}) {
  const { alpha = 1, heat = 0, k = 1 } = o; if (alpha <= 0) return;
  ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(cx, cy); ctx.scale(s, s); ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  ctx.strokeStyle = LINE; ctx.lineWidth = 3 / s;
  const R = (a, b) => eo(P(k, a, b));
  poly(ctx, [[-10, -330], [-10, -280], [10, -280], [10, -330]], R(0, 0.2)); // przyłącze
  poly(ctx, [[-50, -280], [50, -280], [58, -260], [58, -200], [50, -180], [-50, -180], [-58, -200], [-58, -260], [-50, -280]], R(0.1, 0.4)); // sześciokąt
  poly(ctx, [[-30, -180], [-30, 60], [30, 60], [30, -180]], R(0.3, 0.6)); // korpus
  for (let y = -150; y < -40; y += 14) poly(ctx, [[-30, y], [30, y + 7]], R(0.4, 0.7));
  poly(ctx, [[-16, 60], [-16, 230], [16, 230], [16, 60]], R(0.5, 0.85)); // pręt żarowy
  ctx.restore();
  if (heat > 0) {
    ctx.save(); ctx.globalAlpha *= alpha; ctx.translate(cx, cy); ctx.scale(s, s);
    const top = lerp(230, 70, eio(heat));
    const g = ctx.createLinearGradient(0, 230, 0, top);
    g.addColorStop(0, `rgba(255,214,150,${heat})`); g.addColorStop(0.5, `rgba(255,140,40,${heat * 0.9})`); g.addColorStop(1, 'rgba(237,166,63,0)');
    ctx.fillStyle = g; rr(ctx, -15, top, 30, 230 - top, 10); ctx.fill();
    ctx.globalCompositeOperation = 'lighter';
    const rg = ctx.createRadialGradient(0, 200, 4, 0, 200, 110); rg.addColorStop(0, `rgba(255,150,60,${0.45 * heat})`); rg.addColorStop(1, 'rgba(0,0,0,0)');
    ctx.fillStyle = rg; ctx.fillRect(-120, 90, 240, 240);
    ctx.restore();
  }
}
function snowflake(ctx, x, y, r, col, a) {
  ctx.save(); ctx.globalAlpha *= a; ctx.strokeStyle = col; ctx.lineWidth = 2.4; ctx.lineCap = 'round';
  for (let i = 0; i < 6; i++) { const an = i * Math.PI / 3; const ex2 = x + Math.cos(an) * r, ey = y + Math.sin(an) * r;
    ctx.beginPath(); ctx.moveTo(x, y); ctx.lineTo(ex2, ey); ctx.stroke();
    for (const s of [0.55]) { const bx = x + Math.cos(an) * r * s, by = y + Math.sin(an) * r * s;
      for (const d of [-0.6, 0.6]) { ctx.beginPath(); ctx.moveTo(bx, by); ctx.lineTo(bx + Math.cos(an + d) * r * 0.3, by + Math.sin(an + d) * r * 0.3); ctx.stroke(); } } }
  ctx.restore();
}
function frost(ctx, t, x, y, w, h, a) { // szron na krawędziach karty
  if (a <= 0) return;
  ctx.save(); ctx.globalAlpha *= a; ctx.beginPath(); ctx.roundRect(x, y, w, h, 18); ctx.clip();
  for (let i = 0; i < 90; i++) {
    const side = i % 4, s = hash(i * 3.3), d = hash(i * 9.1) * 70 * a;
    const px = side === 0 ? x + s * w : side === 1 ? x + w - d : side === 2 ? x + s * w : x + d;
    const py = side === 0 ? y + d : side === 1 ? y + s * h : side === 2 ? y + h - d : y + s * h;
    ctx.strokeStyle = 'rgba(190,225,255,0.55)'; ctx.lineWidth = 1.2; const L = 6 + hash(i) * 14, an = hash(i * 5) * Math.PI;
    ctx.beginPath(); ctx.moveTo(px - Math.cos(an) * L, py - Math.sin(an) * L); ctx.lineTo(px + Math.cos(an) * L, py + Math.sin(an) * L); ctx.stroke();
  }
  const g = ctx.createLinearGradient(x, y, x, y + 90); g.addColorStop(0, 'rgba(170,215,255,0.20)'); g.addColorStop(1, 'rgba(170,215,255,0)');
  ctx.fillStyle = g; ctx.fillRect(x, y, w, 90);
  ctx.restore();
}

// =====================================================================
//  NAPISY (jeden styl, kolor słowa kluczowego wg znaczenia)
// =====================================================================
const CAP_Y = 1405, CAP_SIZE = 70;
// słowa-klucze z zoomem: bez iskry, dwudziestokrotnie, pięćset stopni, samoczynnie
const KEYZ = [[1.55, 2.0], [24.97, 26.0], [27.6, 28.55], [36.1, 36.85], [59.68, 60.4]];
function semColor(t) {
  if (t >= 67.4) return C.cyan;
  if (t >= 44.3 && t < 50.0) return '#B8C0CA';
  if (t >= 54.8 && t < 56.5) return AIR;
  if (t >= 11.3 && t < 26.4) return AIR;
  return HEAT;
}
function captions(ctx, t) {
  const ws = TIM.words, gs = TIM.groups;
  let gi = -1; for (let i = 0; i < gs.length; i++) { if (t >= ws[gs[i][0]].s - 0.06) gi = i; else break; }
  if (gi < 0) return;
  const g = gs[gi], gStart = ws[g[0]].s - 0.06, gEnd = ws[g[g.length - 1]].e;
  const next = gs[gi + 1] ? ws[gs[gi + 1][0]].s - 0.06 : 1e9, endT = Math.min(next, gEnd + 0.45);
  if (t > endT) return;
  const kin = eo(P(t, gStart, gStart + 0.16)), kout = next - endT > 0.01 ? P(t, endT - 0.15, endT) : 0;
  const size = CAP_SIZE, gap = size * 0.34, labels = g.map(i => ws[i].w), widths = labels.map(s => tw(ctx, s, F.B, size));
  const total = widths.reduce((a, b) => a + b, 0) + gap * (labels.length - 1);
  let x = 540 - total / 2; const y = CAP_Y + (1 - kin) * 12, acc = semColor(t);
  ctx.save(); ctx.globalAlpha *= kin * (1 - kout);
  let zk = 0; for (const [a0, a1] of KEYZ) zk = Math.max(zk, eo(P(t, a0 - 0.05, a0 + 0.2)) * (1 - eio(P(t, a1, a1 + 0.3))));
  if (zk > 0) { const sc = 1 + 0.1 * zk; ctx.translate(540, y - size * 0.3); ctx.scale(sc, sc); ctx.translate(-540, -(y - size * 0.3)); }
  g.forEach((wi, j) => {
    const w = ws[wi], nx = ws[wi + 1], active = t >= w.s - 0.04 && t < (nx ? Math.min(nx.s - 0.04, w.e + 0.3) : w.e + 0.3), past = t >= w.s - 0.04;
    if (active) { const ka = eo(P(t, w.s - 0.04, w.s + 0.08)); ctx.save(); ctx.globalAlpha *= ka; rr(ctx, x - 12, y - size * 0.86, widths[j] + 24, size * 1.12, 10);
      ctx.fillStyle = hexA(acc, 0.13); ctx.fill(); ctx.lineWidth = 3; ctx.strokeStyle = acc; ctx.stroke(); ctx.restore(); }
    text(ctx, labels[j], x + 2, y + 3, { f: F.B, size, color: '#000', align: 'left', alpha: 0.5 });
    text(ctx, labels[j], x, y, { f: F.B, size, color: active ? acc : past ? C.white : '#6E737C', align: 'left' });
    x += widths[j] + gap;
  });
  ctx.restore();
}

// =====================================================================
//  SCENY
// =====================================================================
function hookA(ctx, t) {
  const out = P(t, 3.55, 4.15);
  const settle = eo(P(t, 0, 0.6));
  ctx.save(); ctx.globalAlpha = 1 - out; ctx.translate(0, -eio(out) * 60);
  text(ctx, 'SEKRET SILNIKA DIESLA', 540, 262, { f: F.MONO, size: 30, color: HEAT, ls: 6 });
  ctx.save(); ctx.translate(540, 380); ctx.scale(lerp(1.05, 1, settle), lerp(1.05, 1, settle)); ctx.translate(-540, -380);
  rich(ctx, [['BEZ', C.white], ['ISKRY?', HEAT]], 540, 420, { f: F.X, size: 176 });
  ctx.restore();
  const spark = t < 1.62 ? (Math.floor(t * 9) % 3 !== 2 ? 1 : 0.25) : 0;
  sparkPlug(ctx, t, 540, 1000, 1.05, { spark, col: LINE });
  text(ctx, 'ŚWIECA ZAPŁONOWA', 540, 1250, { f: F.MONO, size: 24, color: C.grey, ls: 4 });
  // przekreślenie
  const sl = eo(P(t, 1.5, 1.95));
  if (sl > 0) { ctx.save(); ctx.strokeStyle = HEAT; ctx.lineWidth = 12; ctx.lineCap = 'round'; ctx.shadowColor = HEAT; ctx.shadowBlur = 12;
    poly(ctx, [[330, 700], [750, 1210]], sl); ctx.restore(); }
  ctx.restore();
}
function hookB(ctx, t) {
  const out = P(t, 3.55, 4.15);
  ctx.save(); ctx.globalAlpha = 1 - out;
  text(ctx, 'SEKRET SILNIKA DIESLA', 540, 262, { f: F.MONO, size: 30, color: HEAT, ls: 6, alpha: 1 });
  text(ctx, 'ZERO ISKRY.', 540, 400, { f: F.X, size: 150, color: C.white });
  mtext(ctx, 'PONAD 500°C', 540, 1310, P(t, 1.95, 2.3), { f: F.X, size: 120, color: HEAT });
  ctx.restore();
}
function hookC(ctx, t) {
  const out = P(t, 3.55, 4.15);
  ctx.save(); ctx.globalAlpha = 1 - out;
  rich(ctx, [['DIESEL', HEAT], ['NIE POTRZEBUJE', C.white]], 540, 330, { f: F.X, size: 92 });
  text(ctx, 'ISKRY', 540, 450, { f: F.X, size: 130, color: C.white });
  // podział
  ctx.fillStyle = 'rgba(255,255,255,0.14)'; ctx.fillRect(539, 560, 2, 760);
  chip(ctx, 'BENZYNA', 300, 600, { color: AIR, size: 34 }); chip(ctx, 'DIESEL', 780, 600, { color: HEAT, size: 34 });
  sparkPlug(ctx, t, 300, 980, 0.72, { spark: Math.floor(t * 9) % 3 !== 2 ? 1 : 0.3 });
  text(ctx, 'ISKRA', 300, 1260, { f: F.MONO, size: 26, color: AIR, ls: 4 });
  // diesel: wtryskiwacz + mgiełka, bez iskry
  ctx.save(); ctx.translate(780, 980); ctx.strokeStyle = LINE; ctx.lineWidth = 3; ctx.lineCap = 'round';
  poly(ctx, [[-22, -300], [22, -300], [22, 40], [10, 90], [10, 120], [-10, 120], [-10, 90], [-22, 40], [-22, -300]], 1);
  for (let i = 0; i < 6; i++) { const yy = -250 + i * 44; poly(ctx, [[-22, yy], [22, yy]], 1); }
  const m = 0.5 + 0.5 * Math.sin(t * 3);
  for (const ang of [-40, -14, 14, 40]) { const r = ang * Math.PI / 180;
    for (let j = 0; j < 18; j++) { const s = ((j / 18) + t * 1.4) % 1; ctx.fillStyle = hexA(FUEL, 0.7 * (1 - s)); ctx.beginPath(); ctx.arc(Math.sin(r) * s * 170, 125 + Math.cos(r) * s * 170, 1.5 + s * 1.5, 0, 7); ctx.fill(); } }
  ctx.restore();
  text(ctx, 'SAMOZAPŁON', 780, 1260, { f: F.MONO, size: 26, color: HEAT, ls: 4 });
  // przekreślona iskra po stronie diesla
  ctx.restore();
}

// ---------- karta: sprężanie + temperatura ----------
function compCard(ctx, t, th) {
  const a = P(t, 22.85, 23.15) * (1 - P(t, 29.25, 29.6)), aHook = 0;
  if (a <= 0) return;
  const x = 90, y = 1075, w = 900, h = 230;
  panel(ctx, x, y, w, h, { r: 18, alpha: a, fill: 'rgba(20,22,26,0.95)' });
  ctx.save(); ctx.globalAlpha *= a;
  ctx.fillStyle = 'rgba(255,255,255,0.08)'; ctx.fillRect(540, y + 30, 1, h - 60);
  // moduł 1: sprężanie
  const yT = pistonTop(th), ratio = clamp((BDC - G.deck) / Math.max(1, yT - G.deck), 1, 20);
  const shown = t < 23.1 ? 1 : ratio;
  text(ctx, 'SPRĘŻANIE POWIETRZA', x + 40, y + 52, { f: F.MONO, size: 22, color: AIR, align: 'left', ls: 3 });
  const em1 = eo(P(t, 24.95, 25.25)) * (1 - 0.4 * P(t, 26.0, 26.4));
  ctx.save(); ctx.translate(x + 40, y + 170); ctx.scale(1 + 0.12 * em1, 1 + 0.12 * em1);
  text(ctx, (shown >= 19.95 ? 'do 20' : shown.toFixed(1).replace('.', ',')) + '×', 0, 0, { f: F.X, size: 104, color: C.white, align: 'left' });
  ctx.restore();
  // pasek objętości (maleje)
  const vk = 1 / ratio; rr(ctx, x + 40, y + 194, 380, 10, 5); ctx.fillStyle = 'rgba(255,255,255,0.07)'; ctx.fill();
  rr(ctx, x + 40, y + 194, 380 * vk, 10, 5); ctx.fillStyle = AIR; ctx.fill();
  // moduł 2: temperatura (czeka na zmianę koloru)
  const tk = P(t, 27.0, 27.5), on = P(t, 26.9, 27.05);
  const temp = Math.round(lerp(20, 500, eio(tk)));
  text(ctx, 'TEMPERATURA', 580, y + 52, { f: F.MONO, size: 22, color: on > 0 ? HEAT : C.dim, align: 'left', ls: 3 });
  const em2 = eo(P(t, 27.55, 27.85));
  ctx.save(); ctx.translate(580, y + 170); ctx.scale(1 + 0.12 * em2, 1 + 0.12 * em2);
  text(ctx, (tk >= 1 ? '500' : String(temp)) + '°C' + (tk >= 1 ? '+' : ''), 0, 0, { f: F.X, size: 104, color: on > 0 ? HEAT : '#3A3F47', align: 'left' });
  ctx.restore();
  // pasek temperatury
  rr(ctx, 580, y + 194, 370, 10, 5); ctx.fillStyle = 'rgba(255,255,255,0.07)'; ctx.fill();
  if (tk > 0) { const g = ctx.createLinearGradient(580, 0, 950, 0); g.addColorStop(0, AIR); g.addColorStop(1, HEAT); ctx.fillStyle = g; rr(ctx, 580, y + 194, 370 * eio(tk), 10, 5); ctx.fill(); }
  ctx.restore();
}
// ---------- pętla cyklu + licznik cykli ----------
function cycleCard(ctx, t, th) {
  const a = P(t, 47.5, 47.85) * (1 - P(t, 51.25, 51.6));
  if (a <= 0) return;
  const x = 90, y = 1075, w = 900, h = 230;
  panel(ctx, x, y, w, h, { r: 18, alpha: a, fill: 'rgba(20,22,26,0.95)' });
  ctx.save(); ctx.globalAlpha *= a;
  const sw = P(t, 49.75, 50.05); // pętla -> licznik
  // pętla 1→2→3→4
  ctx.save(); ctx.globalAlpha *= 1 - sw;
  const nodes = [['1', 'SSANIE', AIR], ['2', 'SPRĘŻANIE', AIR], ['3', 'PRACA', HEAT], ['4', 'WYDECH', EXH]];
  const nx = i => x + 120 + i * 220, ny = y + 100;
  ctx.strokeStyle = 'rgba(255,255,255,0.18)'; ctx.lineWidth = 2;
  ctx.beginPath(); ctx.moveTo(nx(0), ny); ctx.lineTo(nx(3), ny); ctx.stroke();
  ctx.beginPath(); ctx.moveTo(nx(3), ny); ctx.bezierCurveTo(nx(3) + 90, ny, nx(3) + 90, ny + 95, nx(3), ny + 95); ctx.lineTo(nx(0), ny + 95);
  ctx.bezierCurveTo(nx(0) - 90, ny + 95, nx(0) - 90, ny, nx(0), ny); ctx.stroke();
  const lap = eio(P(t, 47.6, 49.6));
  const pos = lap * 4; // kropka biegnąca po pętli
  nodes.forEach(([n, l, c], i) => {
    const lit = pos >= i - 0.05 ? 1 : 0.35;
    ctx.beginPath(); ctx.arc(nx(i), ny, 24, 0, 7); ctx.fillStyle = lit > 0.5 ? c : '#1C1F24'; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = c; ctx.stroke();
    text(ctx, n, nx(i), ny + 10, { f: F.X, size: 28, color: lit > 0.5 ? '#0B0C0E' : c });
    text(ctx, l, nx(i), ny + 64, { f: F.MONO, size: 18, color: lit > 0.5 ? C.white : C.grey, ls: 2 });
  });
  const segX = lerp(nx(0), nx(3), clamp(pos / 3));
  if (pos < 3.02) { ctx.beginPath(); ctx.arc(segX, ny, 8, 0, 7); ctx.fillStyle = C.white; ctx.fill(); }
  else { const k2 = clamp(pos - 3); const pt = polyAt([[nx(3), ny], [nx(3) + 70, ny + 48], [nx(3), ny + 95], [nx(0), ny + 95], [nx(0) - 70, ny + 48], [nx(0), ny]], k2); ctx.beginPath(); ctx.arc(pt[0], pt[1], 8, 0, 7); ctx.fillStyle = C.white; ctx.fill(); }
  ctx.restore();
  // licznik cykli/min
  if (sw > 0) {
    ctx.save(); ctx.globalAlpha *= sw;
    text(ctx, 'CYKLE / MIN', x + 40, y + 52, { f: F.MONO, size: 22, color: HEAT, align: 'left', ls: 3 });
    const v = Math.round(lerp(0, 400, eo(P(t, 49.85, 50.05))));
    text(ctx, (v >= 400 ? '~400' : String(v)), x + 40, y + 170, { f: F.X, size: 104, color: C.white, align: 'left' });
    text(ctx, 'SETKI RAZY', 520, y + 118, { f: F.X, size: 64, color: HEAT, align: 'left' });
    text(ctx, 'NA MINUTĘ', 520, y + 176, { f: F.X, size: 64, color: C.white, align: 'left' });
    text(ctx, 'bieg jałowy ~800 obr/min · 1 cykl = 2 obroty wału', 540, y + h - 14, { f: F.MONO, size: 17, color: C.grey });
    ctx.restore();
  }
  ctx.restore();
}
// ---------- świece żarowe (pełny ekran) ----------
function glowScene(ctx, t) {
  const a = P(t, 52.85, 53.2) * (1 - P(t, 57.05, 57.4));
  if (a <= 0) return;
  ctx.save(); ctx.globalAlpha = a;
  const x = 150, y = 420, w = 780, h = 880;
  panel(ctx, x, y, w, h, { r: 18, fill: 'rgba(20,22,26,0.95)' });
  const heat = eio(P(t, 55.94, 56.6)), fr = (1 - P(t, 56.4, 57.0)) * P(t, 54.86, 55.3);
  glowPlugBig(ctx, t, 540, 820, 1.05, { heat });
  frost(ctx, t, x, y, w, h, fr);
  // brak iskry
  const nk = P(t, 53.16, 53.45);
  if (nk > 0) { ctx.save(); ctx.globalAlpha *= nk;
    ctx.translate(800, 520); ctx.strokeStyle = AIR; ctx.lineWidth = 4; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
    ctx.beginPath(); ctx.moveTo(6, -40); ctx.lineTo(-14, 2); ctx.lineTo(6, 2); ctx.lineTo(-8, 40); ctx.stroke();
    ctx.strokeStyle = HEAT; ctx.lineWidth = 6; poly(ctx, [[-40, -40], [40, 40]], eo(P(t, 53.5, 53.8))); ctx.restore();
    text(ctx, 'BEZ ISKRY', 800, 610, { f: F.MONO, size: 24, color: C.white, ls: 4, alpha: nk }); }
  // zimny start
  const zk = P(t, 54.86, 55.2);
  if (zk > 0) { snowflake(ctx, 280, 520, 34, mix(AIR, HEAT, heat), zk * (1 - heat * 0.6));
    chip(ctx, 'ZIMNY START', 540, 1220, { k: zk, color: mix(AIR, HEAT, heat), size: 36 }); }
  ctx.restore();
  // nagłówek
  mtext(ctx, 'ŚWIECA ŻAROWA', 540, 330, P(t, 52.85, 53.2), { f: F.X, size: 120, color: C.white }, P(t, 57.05, 57.35));
}
// ---------- podsumowanie: 3 karty ----------
function summaryCards(ctx, t) {
  const out = P(t, 63.4, 63.75);
  const cards = [['BEZ ISKRY', 59.62, C.white, 'spark'], ['SPRĘŻANIE', 60.82, AIR, 'press'], ['TEMPERATURA', 62.14, HEAT, 'temp']];
  cards.forEach(([lab, ts, col, ic], i) => {
    const k = P(t, ts, ts + 0.35); if (k <= 0) return;
    const x = 90 + i * 310, y = 1085, w = 280, h = 210;
    ctx.save(); ctx.globalAlpha = clamp(k * 1.5) * (1 - out); ctx.translate(0, (1 - eo(k)) * 40);
    panel(ctx, x, y, w, h, { r: 18, fill: 'rgba(20,22,26,0.95)', border: hexA(col === C.white ? '#FFFFFF' : col, 0.45) });
    const cx = x + w / 2, cy = y + 80;
    ctx.strokeStyle = col; ctx.lineWidth = 4; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
    if (ic === 'spark') { ctx.beginPath(); ctx.moveTo(cx + 6, cy - 38); ctx.lineTo(cx - 14, cy + 2); ctx.lineTo(cx + 6, cy + 2); ctx.lineTo(cx - 8, cy + 38); ctx.stroke();
      ctx.strokeStyle = HEAT; ctx.lineWidth = 5; poly(ctx, [[cx - 36, cy - 36], [cx + 36, cy + 36]], eo(P(t, ts + 0.2, ts + 0.5))); }
    if (ic === 'press') { for (const d of [-1, 1]) { ctx.beginPath(); ctx.moveTo(cx + d * 44, cy - 30); ctx.lineTo(cx + d * 14, cy); ctx.lineTo(cx + d * 44, cy + 30); ctx.stroke(); } ctx.beginPath(); ctx.moveTo(cx, cy - 34); ctx.lineTo(cx, cy + 34); ctx.stroke(); }
    if (ic === 'temp') { rr(ctx, cx - 10, cy - 42, 20, 62, 10); ctx.stroke(); ctx.beginPath(); ctx.arc(cx, cy + 30, 16, 0, 7); ctx.stroke(); ctx.fillStyle = col; ctx.beginPath(); ctx.arc(cx, cy + 30, 9, 0, 7); ctx.fill(); }
    text(ctx, lab, cx, y + 175, { f: F.X, size: 48, color: C.white });
    ctx.restore();
  });
}
// ---------- komentarz ----------
function commentScene(ctx, t) {
  const a = P(t, 63.75, 64.1) * (1 - P(t, 67.3, 67.65));
  if (a <= 0) return;
  ctx.save(); ctx.globalAlpha = a;
  mtext(ctx, 'A TY?', 540, 330, P(t, 63.9, 64.2), { f: F.X, size: 120, color: C.white });
  rich(ctx, [['DIESEL', HEAT, P(t, 64.7, 64.95)], ['czy', C.grey, P(t, 65.1, 65.3)], ['BENZYNA?', AIR, P(t, 65.3, 65.5)]], 540, 470, { f: F.X, size: 96 });
  // karta komentarzy
  const x = 110, y = 700, w = 860, h = 360;
  panel(ctx, x, y, w, h, { r: 18, fill: 'rgba(20,22,26,0.96)' });
  text(ctx, 'KOMENTARZE', x + 40, y + 62, { f: F.MONO, size: 24, color: C.grey, align: 'left', ls: 4 });
  ctx.fillStyle = 'rgba(255,255,255,0.07)'; ctx.fillRect(x + 40, y + 92, w - 80, 1);
  // avatar + pole
  ctx.beginPath(); ctx.arc(x + 84, y + 230, 36, 0, 7); ctx.fillStyle = '#23272E'; ctx.fill();
  ctx.fillStyle = '#5B6068'; ctx.beginPath(); ctx.arc(x + 84, y + 220, 12, 0, 7); ctx.fill(); ctx.beginPath(); ctx.arc(x + 84, y + 252, 20, Math.PI, 0); ctx.fill();
  const fx = x + 140, fy = y + 190, fw = w - 260, fh = 80;
  const focus = P(t, 64.3, 64.5);
  rr(ctx, fx, fy, fw, fh, 40); ctx.fillStyle = '#0E1013'; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = focus ? mix('#2A2F36', HEAT, focus) : '#2A2F36'; ctx.stroke();
  // pisanie
  const typed = (word, a0, a1) => word.slice(0, Math.round(word.length * P(t, a0, a1)));
  let s = '', col = C.white;
  if (t < 65.0) { s = typed('DIESEL', 64.42, 64.85); col = HEAT; }
  else if (t < 65.12) { s = 'DIESEL'.slice(0, Math.round(6 * (1 - P(t, 65.0, 65.12)))); col = HEAT; }
  else { s = typed('BENZYNA', 65.12, 65.42); col = AIR; }
  if (!s && t < 64.42) { text(ctx, 'Dodaj komentarz…', fx + 34, fy + 52, { f: F.M, size: 34, color: '#5B6068', align: 'left' }); }
  text(ctx, s, fx + 34, fy + 55, { f: F.X, size: 46, color: col, align: 'left', ls: 2 });
  if (Math.floor(t * 2.5) % 2 === 0 || (t > 64.4 && t < 65.5)) { const cw = tw(ctx, s, F.X, 46, 2); ctx.fillStyle = col; ctx.fillRect(fx + 38 + cw, fy + 20, 3, 40); }
  // przycisk wyślij
  const bx = x + w - 80, by = fy + 40, press = P(t, 66.7, 66.85) * (1 - P(t, 66.95, 67.15));
  ctx.beginPath(); ctx.arc(bx, by, 36 * (1 - 0.08 * press), 0, 7); ctx.fillStyle = HEAT; ctx.fill();
  ctx.save(); ctx.translate(bx, by); ctx.fillStyle = '#0B0C0E'; ctx.beginPath(); ctx.moveTo(-14, -14); ctx.lineTo(18, 0); ctx.lineTo(-14, 14); ctx.lineTo(-8, 0); ctx.closePath(); ctx.fill(); ctx.restore();
  const rip = P(t, 66.75, 67.25); if (rip > 0 && rip < 1) { ctx.beginPath(); ctx.arc(bx, by, 36 + 50 * eo(rip), 0, 7); ctx.strokeStyle = hexA(HEAT, 0.6 * (1 - rip)); ctx.lineWidth = 3; ctx.stroke(); }
  ctx.restore();
}
// ---------- aplikacja: telefon i ekrany (makiety z przykładowymi danymi) ----------
const PH = { x: 290, y: 270, w: 500, h: 1030 };
function phoneFrame(ctx, t, draw) {
  const { x, y, w, h } = PH;
  ctx.save(); ctx.shadowColor = 'rgba(0,0,0,0.6)'; ctx.shadowBlur = 60; ctx.shadowOffsetY = 20;
  rr(ctx, x, y, w, h, 72); ctx.fillStyle = '#0A0C0F'; ctx.fill(); ctx.restore();
  rr(ctx, x, y, w, h, 72); ctx.lineWidth = 3; ctx.strokeStyle = '#3A4048'; ctx.stroke();
  rr(ctx, x + 4, y + 4, w - 8, h - 8, 68); ctx.lineWidth = 1.5; ctx.strokeStyle = 'rgba(255,255,255,0.08)'; ctx.stroke();
  const sx = x + 18, sy = y + 18, sw = w - 36, sh = h - 36;
  ctx.save(); rr(ctx, sx, sy, sw, sh, 56); ctx.clip();
  const bg = ctx.createLinearGradient(0, sy, 0, sy + sh); bg.addColorStop(0, '#0B1C27'); bg.addColorStop(1, '#060B10'); ctx.fillStyle = bg; ctx.fillRect(sx, sy, sw, sh);
  draw(sx, sy, sw, sh);
  // pasek statusu + wyspa
  text(ctx, '9:41', sx + 52, sy + 44, { f: F.B, size: 26, color: C.white, align: 'left' });
  rr(ctx, sx + sw / 2 - 62, sy + 14, 124, 36, 18); ctx.fillStyle = '#000'; ctx.fill();
  ctx.restore();
}
function appHeader(ctx, sx, sy, sw, title, sub) {
  text(ctx, title, sx + 36, sy + 128, { f: F.X, size: 50, color: C.white, align: 'left' });
  if (sub) text(ctx, sub, sx + 36, sy + 166, { f: F.MONO, size: 17, color: '#7F95A3', align: 'left', ls: 2 });
}
function appCard(ctx, x, y, w, h) { rr(ctx, x, y, w, h, 18); ctx.fillStyle = 'rgba(255,255,255,0.045)'; ctx.fill(); ctx.lineWidth = 1; ctx.strokeStyle = 'rgba(255,255,255,0.08)'; ctx.stroke(); }
function screenFuel(ctx, t, sx, sy, sw, sh) {
  appHeader(ctx, sx, sy, sw, 'Spalanie', 'RZECZYWISTE · OSTATNIE 8 TANKOWAŃ');
  appCard(ctx, sx + 30, sy + 200, sw - 60, 200);
  text(ctx, 'ŚREDNIO', sx + 56, sy + 245, { f: F.MONO, size: 17, color: '#7F95A3', align: 'left', ls: 2 });
  const v = lerp(0, 6.4, eo(P(t, 71.4, 72.2)));
  text(ctx, v.toFixed(1).replace('.', ','), sx + 56, sy + 345, { f: F.X, size: 96, color: C.white, align: 'left' });
  text(ctx, 'l/100 km', sx + 200, sy + 345, { f: F.B, size: 34, color: C.cyan, align: 'left' });
  appCard(ctx, sx + 30, sy + 420, sw - 60, 300);
  const vals = [7.1, 6.8, 6.9, 6.3, 6.6, 6.2, 6.5, 6.4];
  const gx = sx + 60, gy = sy + 680, gw = sw - 120, gh = 200; const pts = vals.map((vv, i) => [gx + i * gw / 7, gy - (vv - 5.8) / 1.5 * gh]);
  ctx.strokeStyle = 'rgba(255,255,255,0.06)'; ctx.lineWidth = 1; for (let i = 0; i < 4; i++) { ctx.beginPath(); ctx.moveTo(gx, gy - i * gh / 3); ctx.lineTo(gx + gw, gy - i * gh / 3); ctx.stroke(); }
  ctx.strokeStyle = C.cyan; ctx.lineWidth = 4; poly(ctx, pts, eio(P(t, 71.7, 72.6)));
  pts.forEach((p, i) => { if (P(t, 71.7, 72.6) * 7 >= i) { ctx.beginPath(); ctx.arc(p[0], p[1], 6, 0, 7); ctx.fillStyle = C.cyan; ctx.fill(); } });
  appCard(ctx, sx + 30, sy + 740, sw - 60, 110);
  text(ctx, 'Koszt paliwa / km', sx + 56, sy + 790, { f: F.S, size: 28, color: '#B7C3CA', align: 'left' });
  text(ctx, '0,42 zł', sx + sw - 56, sy + 800, { f: F.X, size: 44, color: C.white, align: 'right' });
}
function screenFills(ctx, t, sx, sy, sw, sh) {
  appHeader(ctx, sx, sy, sw, 'Tankowania', 'HISTORIA');
  const rows = [['12.12', '42,6 l', '274 zł'], ['28.11', '45,1 l', '291 zł'], ['14.11', '40,3 l', '262 zł'], ['31.10', '44,8 l', '287 zł'], ['17.10', '43,0 l', '276 zł']];
  rows.forEach((r, i) => { const yy = sy + 200 + i * 118, k = P(t, 73.0 + i * 0.08, 73.35 + i * 0.08);
    ctx.save(); ctx.globalAlpha *= k; ctx.translate((1 - eo(k)) * 30, 0);
    appCard(ctx, sx + 30, yy, sw - 60, 100);
    ctx.beginPath(); ctx.arc(sx + 82, yy + 50, 26, 0, 7); ctx.fillStyle = 'rgba(44,198,238,0.15)'; ctx.fill(); icon(ctx, 'fuel', sx + 82, yy + 50, 30, C.cyan, 3.5);
    text(ctx, r[0], sx + 128, yy + 44, { f: F.B, size: 30, color: C.white, align: 'left' });
    text(ctx, r[1], sx + 128, yy + 78, { f: F.MONO, size: 18, color: '#7F95A3', align: 'left' });
    text(ctx, r[2], sx + sw - 56, yy + 62, { f: F.X, size: 38, color: C.white, align: 'right' });
    ctx.restore(); });
  ctx.save(); rr(ctx, sx + sw - 130, sy + sh - 150, 90, 90, 45); ctx.fillStyle = C.cyan; ctx.fill(); ctx.fillStyle = '#04121C'; ctx.fillRect(sx + sw - 88, sy + sh - 125, 6, 40); ctx.fillRect(sx + sw - 105, sy + sh - 108, 40, 6); ctx.restore();
}
function screenCosts(ctx, t, sx, sy, sw, sh) {
  appHeader(ctx, sx, sy, sw, 'Koszty', 'UTRZYMANIE · GRUDZIEŃ');
  const cx = sx + sw / 2, cy = sy + 400, r = 140;
  const parts = [[0.48, C.cyan, 'Paliwo'], [0.22, C.yellow, 'Serwis'], [0.18, '#5BD08A', 'OC / AC'], [0.12, '#9FB3BF', 'Inne']];
  let a0 = -Math.PI / 2; const k = eio(P(t, 74.4, 75.2));
  ctx.lineWidth = 34; parts.forEach(([f, c]) => { const a1 = a0 + f * Math.PI * 2 * k; ctx.strokeStyle = c; ctx.beginPath(); ctx.arc(cx, cy, r, a0 + 0.02, Math.max(a0 + 0.02, a1 - 0.02)); ctx.stroke(); a0 = a0 + f * Math.PI * 2 * k; });
  text(ctx, '1 240 zł', cx, cy + 12, { f: F.X, size: 54, color: C.white });
  text(ctx, 'W TYM MIESIĄCU', cx, cy + 48, { f: F.MONO, size: 16, color: '#7F95A3', ls: 2 });
  parts.forEach(([f, c, l], i) => { const yy = sy + 640 + i * 66; const kk = P(t, 74.9 + i * 0.1, 75.2 + i * 0.1);
    ctx.save(); ctx.globalAlpha *= kk; ctx.beginPath(); ctx.arc(sx + 66, yy, 9, 0, 7); ctx.fillStyle = c; ctx.fill();
    text(ctx, l, sx + 90, yy + 10, { f: F.S, size: 30, color: '#B7C3CA', align: 'left' });
    text(ctx, Math.round(f * 1240) + ' zł', sx + sw - 56, yy + 10, { f: F.B, size: 32, color: C.white, align: 'right' }); ctx.restore(); });
}
function screenBudget(ctx, t, sx, sy, sw, sh) {
  appHeader(ctx, sx, sy, sw, 'Wydatki', 'PLAN · GRUDZIEŃ');
  appCard(ctx, sx + 30, sy + 200, sw - 60, 220);
  text(ctx, 'BUDŻET', sx + 56, sy + 248, { f: F.MONO, size: 17, color: '#7F95A3', align: 'left', ls: 2 });
  text(ctx, '1 500 zł', sx + 56, sy + 320, { f: F.X, size: 64, color: C.white, align: 'left' });
  const k = eio(P(t, 76.4, 76.95)) * 0.68;
  rr(ctx, sx + 56, sy + 360, sw - 112, 18, 9); ctx.fillStyle = 'rgba(255,255,255,0.08)'; ctx.fill();
  rr(ctx, sx + 56, sy + 360, (sw - 112) * k, 18, 9); ctx.fillStyle = C.cyan; ctx.fill();
  text(ctx, Math.round(k * 100) + '% wykorzystane', sx + 56, sy + 405, { f: F.S, size: 24, color: '#B7C3CA', align: 'left' });
  const items = [['Paliwo', '600 zł'], ['Wymiana oleju', '350 zł'], ['Opony zimowe', '160 zł']];
  items.forEach(([l, v], i) => { const yy = sy + 450 + i * 110, kk = P(t, 76.5 + i * 0.08, 76.75 + i * 0.08);
    ctx.save(); ctx.globalAlpha *= kk; appCard(ctx, sx + 30, yy, sw - 60, 92);
    text(ctx, l, sx + 56, yy + 56, { f: F.S, size: 30, color: C.white, align: 'left' }); text(ctx, v, sx + sw - 56, yy + 56, { f: F.B, size: 32, color: C.yellow, align: 'right' }); ctx.restore(); });
}
function screenRemind(ctx, t, sx, sy, sw, sh) {
  appHeader(ctx, sx, sy, sw, 'Przypomnienia', 'NADCHODZĄCE');
  const items = [['Przegląd techniczny', 'za 14 dni', 78.15], ['Ubezpieczenie OC', 'za 32 dni', 79.2], ['Wymiana oleju', 'za 1 200 km', 80.1]];
  items.forEach(([l, s, ts], i) => { const yy = sy + 210 + i * 150, k = P(t, ts, ts + 0.3);
    ctx.save(); ctx.globalAlpha *= clamp(k * 1.5); ctx.translate(0, (1 - eo(k)) * -40);
    appCard(ctx, sx + 30, yy, sw - 60, 128);
    ctx.beginPath(); ctx.arc(sx + 90, yy + 64, 32, 0, 7); ctx.fillStyle = 'rgba(247,194,27,0.14)'; ctx.fill();
    ctx.save(); ctx.translate(sx + 90, yy + 64); ctx.rotate(Math.sin(t * 26) * 0.25 * (1 - P(t, ts + 0.2, ts + 0.8))); icon(ctx, 'bell', 0, 0, 36, C.yellow, 3.5); ctx.restore();
    text(ctx, l, sx + 140, yy + 56, { f: F.B, size: 32, color: C.white, align: 'left' });
    text(ctx, s, sx + 140, yy + 94, { f: F.MONO, size: 19, color: C.yellow, align: 'left' });
    ctx.restore(); });
}
function appScene(ctx, t) {
  // logo + darmowa aplikacja
  const la = P(t, 67.8, 68.4) * (1 - P(t, 70.55, 70.95));
  if (la > 0) {
    ctx.save(); ctx.globalAlpha = clamp(la * 1.4);
    logoImg(ctx, 540, 660 + (1 - eo(P(t, 67.8, 68.4))) * 60, lerp(360, 400, eo(P(t, 67.8, 68.6))), { rot: lerp(-0.06, 0, eo(P(t, 67.8, 68.6))), sweep: P(t, 68.6, 69.5) });
    chip(ctx, 'DARMOWA APLIKACJA', 540, 960, { k: P(t, 68.2, 68.45), color: C.cyan, size: 38 });
    mtext(ctx, 'Ile Za Kilometr', 540, 1100, P(t, 69.7, 70.0), { f: F.X, size: 96, color: C.white });
    ctx.restore();
  }
  // telefon
  const pk = P(t, 70.7, 71.2), pout = P(t, 81.1, 81.45);
  if (pk > 0 && pout < 1) {
    ctx.save(); ctx.globalAlpha = clamp(pk * 1.5) * (1 - pout);
    ctx.translate(540, 785); const s = lerp(0.92, 1, eo(pk)); ctx.scale(s, s); ctx.translate(-540, -785 + (1 - eo(pk)) * 120 + eio(pout) * 80);
    const screens = [[71.26, screenFuel], [73.0, screenFills], [74.38, screenCosts], [76.52, screenBudget], [77.58, screenRemind]];
    phoneFrame(ctx, t, (sx, sy, sw, sh) => {
      let cur = 0; screens.forEach((s2, i) => { if (t >= s2[0] - 0.3) cur = i; });
      const ts = screens[cur][0], sl = cur > 0 ? eio(P(t, ts - 0.3, ts)) : 1;
      if (cur > 0 && sl < 1) { ctx.save(); ctx.translate(-sw * sl, 0); screens[cur - 1][1](ctx, t, sx, sy, sw, sh); ctx.restore(); }
      ctx.save(); ctx.translate(sw * (1 - sl), 0); screens[cur][1](ctx, t, sx, sy, sw, sh); ctx.restore();
      // dolny pasek nawigacji
      const tabs = ['fuel', 'receipt', 'wallet', 'calendar', 'bell'], act = [0, 0, 2, 3, 4][cur];
      ctx.fillStyle = 'rgba(6,14,20,0.96)'; ctx.fillRect(sx, sy + sh - 120, sw, 120); ctx.fillStyle = 'rgba(255,255,255,0.07)'; ctx.fillRect(sx, sy + sh - 120, sw, 1);
      tabs.forEach((ic, i) => icon(ctx, ic, sx + 48 + i * (sw - 96) / 4, sy + sh - 66, 34, i === act ? C.cyan : '#5E6F7A', 3.5));
    });
    ctx.restore();
    text(ctx, 'Makieta poglądowa · dane przykładowe', 540, 1335, { f: F.MONO, size: 16, color: '#4E5C66', alpha: clamp(pk * 1.5) * (1 - pout) });
  }
  // obserwuj
  const ek = P(t, 81.3, 81.8);
  if (ek > 0) {
    mtext(ctx, 'ZAOBSERWUJ', 540, 330, P(t, 81.15, 81.45), { f: F.X, size: 128, color: C.white });
    ctx.save(); ctx.globalAlpha = clamp(ek * 1.5); ctx.translate(0, (1 - eo(ek)) * 80);
    panel(ctx, 170, 470, 740, 640, { r: 44, fill: 'rgba(8,28,40,0.94)', border: 'rgba(44,198,238,0.35)' });
    logoImg(ctx, 540, 640, 230, { radius: 0.5, sweep: t < 84 ? P(t, 82.3, 83.3) : P(t, 85.2, 86.2) });
    text(ctx, 'IleZaKm', 540, 860, { f: F.X, size: 92, color: C.white });
    text(ctx, 'Motoryzacyjne ciekawostki i porady', 540, 920, { f: F.M, size: 38, color: '#9FB3BF' });
    const tap = P(t, 81.85, 82.15), on = t >= 82.0, bx = 290, by = 975, bw = 500, bh = 92;
    rr(ctx, bx, by, bw, bh, 46);
    if (!on) { ctx.fillStyle = C.cyan; ctx.fill(); text(ctx, 'ZAOBSERWUJ', 540, by + 62, { f: F.X, size: 50, color: '#03141D', ls: 3 }); }
    else { ctx.fillStyle = 'rgba(44,198,238,0.10)'; ctx.fill(); ctx.lineWidth = 3; ctx.strokeStyle = C.cyan; ctx.stroke();
      text(ctx, 'OBSERWUJESZ', 510, by + 62, { f: F.X, size: 50, color: C.cyan, ls: 3 }); icon(ctx, 'check', 700, by + 46, 30, C.cyan, 4); }
    if (tap > 0 && tap < 1) { ctx.beginPath(); ctx.arc(640, by + 46, 20 + 70 * eo(tap), 0, 7); ctx.strokeStyle = hexA('#FFFFFF', 0.6 * (1 - tap)); ctx.lineWidth = 4; ctx.stroke(); }
    ctx.restore();
    // treści profilu – pojawiają się przed wypowiedzeniem
    const tags = [['CIEKAWOSTKI', 84.45, C.cyan], ['PORADY', 85.95, C.yellow], ['DLA KIEROWCÓW', 86.3, C.white]];
    let tx = 540 - (tags.reduce((a, g) => a + tw(ctx, g[0], F.S, 32, 2.5) + 32 * 1.2, 0) + 2 * 24) / 2;
    tags.forEach(([lab, ts, col]) => { const w = tw(ctx, lab, F.S, 32, 2.5) + 32 * 1.2;
      chip(ctx, lab, tx + w / 2, 1225, { k: P(t, ts, ts + 0.3), color: col, size: 32 }); tx += w + 24; });
    ctx.save();
    ctx.restore();
  }
}

// ---------- tło ----------
function background(ctx, t) {
  ctx.drawImage(A.bgWarm, 0, 0);
  const cool = eio(P(t, 67.4, 68.2));
  if (cool > 0) { ctx.save(); ctx.globalAlpha = cool; ctx.drawImage(A.bgCool, 0, 0); ctx.restore(); }
  // siatka blueprint (tylko w części technicznej)
  const ga = 1 - cool;
  if (ga > 0) { ctx.save(); ctx.globalAlpha = ga; ctx.drawImage(A.grid, 0, 0); ctx.restore(); }
  // ciepłe światło przy krawędziach podczas samozapłonu (niskie krycie)
  const warm = Math.max(P(t, 36.16, 36.3) * (1 - P(t, 36.6, 37.6)), 0);
  if (warm > 0) { ctx.save(); ctx.globalCompositeOperation = 'lighter'; ctx.globalAlpha = 0.22 * warm; ctx.drawImage(A.edgeWarm, 0, 0); ctx.restore(); }
}
function buildGrid() {
  const c = mkCanvas(W, H), g = c.getContext('2d');
  for (let x = 0; x <= W; x += 40) { g.fillStyle = x % 200 === 0 ? 'rgba(100,169,222,0.055)' : 'rgba(100,169,222,0.025)'; g.fillRect(x, 0, 1, H); }
  for (let y = 0; y <= H; y += 40) { g.fillStyle = y % 200 === 0 ? 'rgba(100,169,222,0.055)' : 'rgba(100,169,222,0.025)'; g.fillRect(0, y, W, 1); }
  const v = g.createRadialGradient(W / 2, H * 0.42, 200, W / 2, H * 0.5, 1100); v.addColorStop(0, 'rgba(0,0,0,0)'); v.addColorStop(1, 'rgba(0,0,0,1)');
  g.globalCompositeOperation = 'destination-out'; g.fillStyle = v; g.fillRect(0, 0, W, H);
  return c;
}
function buildEdge() {
  const c = mkCanvas(W, H), g = c.getContext('2d');
  const v = g.createRadialGradient(W / 2, H / 2, 500, W / 2, H / 2, 1150); v.addColorStop(0, 'rgba(0,0,0,0)'); v.addColorStop(1, 'rgba(255,140,40,1)');
  g.fillStyle = v; g.fillRect(0, 0, W, H); return c;
}
function progress(ctx, t) {
  const col = mix(C.orange, C.cyan, eio(P(t, 67.4, 68.2)));
  ctx.fillStyle = 'rgba(255,255,255,0.08)'; ctx.fillRect(80, 148, 920, 3); ctx.fillStyle = col; ctx.fillRect(80, 148, 920 * clamp(t / DUR), 3);
}

// =====================================================================
//  GŁÓWNA OŚ CZASU
// =====================================================================
function scene(ctx, t, opt) {
  const hook = opt.hook || 'A';
  const th = theta(t, hook), cam = camAt(t);
  // ---- HOOK ----
  if (t < 4.3) { if (hook === 'A') hookA(ctx, t); else if (hook === 'B') hookB(ctx, t); else hookC(ctx, t); }
  // ---- MODEL ----
  let mA = 0, mK = 0;
  if (hook === 'B' && t < 4.3) { mA = 1 - P(t, 3.55, 4.15); mK = 1; }
  else { mA = P(t, 3.75, 3.95) * (1 - P(t, 52.7, 53.0)) + P(t, 57.2, 57.55) * (1 - P(t, 63.4, 63.8)); mK = t < 57 ? P(t, 3.8, 8.0) : 1; }
  const camUse = hook === 'B' && t < 4.3 ? { x: 540, y: 760, s: 0.55, sy: 800 } : cam;
  if (mA > 0) {
    const hl = {
      valveI: P(t, 12.48, 12.8) * (1 - P(t, 15.4, 15.8)),
      inj: P(t, 31.74, 32.1) * (1 - P(t, 36.2, 36.6)) + P(t, 16.0, 16.3) * (1 - P(t, 17.2, 17.5)),
      piston: P(t, 37.6, 37.9) * (1 - P(t, 39.4, 39.8)),
      crank: P(t, 39.72, 40.05) * (1 - P(t, 41.8, 42.2)),
      valveE: P(t, 44.52, 44.85) * (1 - P(t, 47.2, 47.5)),
      glow: P(t, 51.8, 52.1) * (1 - P(t, 52.7, 53.0)),
      portI: P(t, 12.9, 13.3) * (1 - P(t, 15.4, 15.8)), portE: P(t, 46.2, 46.5) * (1 - P(t, 47.2, 47.5)),
    };
    const g = gas(t, th, hook);
    engine(ctx, camUse, { t, th, k: mK, alpha: mA, hl, gas: g, glowHeat: 0 });
    // strzałki ciśnienia
    const pa = P(t, 37.68, 37.95) * (1 - P(t, 39.3, 39.6));
    if (pa > 0) {
      const yT = pistonTop(th);
      ctx.save(); ctx.globalAlpha = pa * mA;
      for (let i = 0; i < 5; i++) { const x = 420 + i * 60, bob = ((t * 2.2 + i * 0.2) % 1);
        const p0 = w2s(camUse, [x, yT - 120 + bob * 40]), p1 = w2s(camUse, [x, yT - 30 + bob * 40]);
        ctx.strokeStyle = HEAT; ctx.lineWidth = 4; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(...p0); ctx.lineTo(...p1); ctx.stroke();
        ctx.fillStyle = HEAT; ctx.beginPath(); ctx.moveTo(p1[0] - 11, p1[1] - 12); ctx.lineTo(p1[0] + 11, p1[1] - 12); ctx.lineTo(p1[0], p1[1] + 6); ctx.closePath(); ctx.fill(); }
      ctx.restore();
    }
    // strzałka obrotu wału
    const ra = P(t, 40.3, 40.5) * (1 - P(t, 41.8, 42.1));
    if (ra > 0) {
      const c = w2s(camUse, G.crank), r = 250 * camUse.s, a0 = -Math.PI * 0.95, sweep = eio(P(t, 40.44, 41.4)) * Math.PI * 1.35;
      ctx.save(); ctx.globalAlpha = ra; ctx.strokeStyle = HEAT; ctx.lineWidth = 5; ctx.lineCap = 'round';
      ctx.beginPath(); ctx.arc(c[0], c[1], r, a0, a0 + Math.max(0.01, sweep)); ctx.stroke();
      const ea = a0 + sweep, ex2 = c[0] + Math.cos(ea) * r, ey = c[1] + Math.sin(ea) * r, tg = ea + Math.PI / 2;
      ctx.fillStyle = HEAT; ctx.beginPath(); ctx.moveTo(ex2 + Math.cos(tg) * 16, ey + Math.sin(tg) * 16); ctx.lineTo(ex2 + Math.cos(ea) * 12 - Math.cos(tg) * 6, ey + Math.sin(ea) * 12 - Math.sin(tg) * 6);
      ctx.lineTo(ex2 - Math.cos(ea) * 12 - Math.cos(tg) * 6, ey - Math.sin(ea) * 12 - Math.sin(tg) * 6); ctx.closePath(); ctx.fill(); ctx.restore();
    }
    // „ani kropli paliwa”
    const nd = P(t, 16.14, 16.45) * (1 - P(t, 17.25, 17.55));
    if (nd > 0) {
      const p = w2s(camUse, [600, 600]);
      ctx.save(); ctx.globalAlpha = nd; ctx.fillStyle = hexA(FUEL, 0.9);
      ctx.beginPath(); ctx.moveTo(p[0], p[1] - 34); ctx.bezierCurveTo(p[0] + 26, p[1] - 4, p[0] + 26, p[1] + 26, p[0], p[1] + 26); ctx.bezierCurveTo(p[0] - 26, p[1] + 26, p[0] - 26, p[1] - 4, p[0], p[1] - 34); ctx.fill();
      ctx.strokeStyle = HEAT; ctx.lineWidth = 7; ctx.lineCap = 'round'; poly(ctx, [[p[0] - 46, p[1] - 46], [p[0] + 46, p[1] + 46]], eo(P(t, 16.48, 16.8)));
      ctx.restore();
      callout(ctx, t, camUse, [600, 600], '0 KROPLI PALIWA', P(t, 16.5, 17.0), { side: 1, dx: 90, dy: 130, color: FUEL, out: P(t, 17.25, 17.55) });
    }
    // ---- etykiety ----
    const L = (wp, s, a0, b0, o) => callout(ctx, t, camUse, wp, s, P(t, a0, a0 + 0.55), { ...o, out: P(t, b0, b0 + 0.3) });
    if (hook !== 'B' || t > 4.3) {
      L([G.vI - 30, 500], 'ZAWÓR SSĄCY', 6.9, 8.85, { side: -1, dx: 170, dy: -60, color: LINE });
      L([G.vE + 30, 500], 'ZAWÓR WYDECHOWY', 7.3, 8.85, { side: 1, dx: 150, dy: -60, color: LINE });
      L([380, pistonTop(th) + 80], 'TŁOK', 7.7, 8.85, { side: -1, dx: 150, color: LINE });
      L([G.crank[0] - 40, G.crank[1]], 'WAŁ KORBOWY', 8.1, 8.85, { side: -1, dx: 170, color: LINE });
      L([G.vI - 20, 505], 'ZAWÓR SSĄCY', 12.48, 15.5, { side: -1, dx: 150, dy: -90, color: AIR });
      L([470, 760], 'SAMO POWIETRZE', 14.3, 15.6, { side: -1, dx: 120, dy: 0, color: AIR });
      L([548, 470], 'WTRYSKIWACZ', 31.74, 36.0, { side: -1, dx: 230, dy: -40, color: FUEL });
      L([560, 600], 'SAMOZAPŁON', 35.9, 37.1, { side: -1, dx: 260, dy: 90, color: HEAT });
      L([450, pistonTop(th) - 70], 'CIŚNIENIE', 37.68, 39.3, { side: -1, dx: 180, color: HEAT });
      L([G.crank[0] - 40, G.crank[1] + 20], 'WAŁ KORBOWY', 39.72, 41.8, { side: -1, dx: 200, dy: -40, color: HEAT });
      L([G.vE + 20, 505], 'ZAWÓR WYDECHOWY', 44.52, 47.1, { side: 1, dx: 110, dy: -110, color: '#C4CBD4' });
      L([800, 410], 'SPALINY', 46.9, 47.3, { side: 1, dx: 60, dy: 60, color: '#C4CBD4' });
      L([GLOW_PTS.at(0.6, 0)[0], GLOW_PTS.at(0.6, 0)[1]], 'ŚWIECA ŻAROWA', 51.75, 52.65, { side: 1, dx: 110, dy: -80, color: HEAT });
    }
  }
  // tytuł intro
  mtext(ctx, 'SILNIK DIESLA', 540, 290, P(t, 5.9, 6.25), { f: F.X, size: 120, color: C.white }, P(t, 8.85, 9.15));
  text(ctx, 'PRZEKRÓJ CYLINDRA · 4 SUWY', 540, 345, { f: F.MONO, size: 22, color: C.grey, ls: 4, alpha: P(t, 6.3, 6.6) * (1 - P(t, 8.85, 9.1)) });
  // karty
  compCard(ctx, t, th); cycleCard(ctx, t, th); glowScene(ctx, t); summaryCards(ctx, t);
  if (t >= 59.3 && t < 63.8) mtext(ctx, 'TAK DZIAŁA DIESEL', 540, 250, P(t, 59.66, 59.98), { f: F.X, size: 84, color: C.white }, P(t, 63.4, 63.7));
  stepPill(ctx, t);
  commentScene(ctx, t);
  if (t >= 67.5) appScene(ctx, t);
}

function renderFrame(ctx, t, opt = {}) {
  ctx.save();
  background(ctx, t);
  if (opt.cover) { ctx.save(); ctx.translate(0, 120); scene(ctx, t, opt); ctx.restore();
    logoImg(ctx, 470, 1610, 110, { radius: 0.22 }); text(ctx, 'IleZaKm', 540, 1634, { f: F.X, size: 64, color: C.white, align: 'left' }); ctx.restore(); return; }
  scene(ctx, t, opt);
  if (opt.captions !== false) captions(ctx, t);
  if (!opt.noProgress) progress(ctx, t);
  ctx.restore();
}
const _load = loadAssets;
window.FILM = { W, H, DUR, renderFrame, loadAssets: async (b) => { await _load(b); A.grid = buildGrid(); A.edgeWarm = buildEdge(); } };
