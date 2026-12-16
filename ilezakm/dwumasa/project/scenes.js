// Sceny, nagłówki, napisy i oś czasu filmu „Stuka Ci dwumasa?”.
const O = C.orange, R_ = C.red, G = C.green, Wh = C.white, M_ = C.mute;
let T = {}, DUR = 0, HEAD = [], SC = [], PUNCH = [];

// ---------- warstwy ----------
let L1 = null, L2 = null;
function layer(ctx, idx, fn, alpha, blur) {
  if (alpha <= 0.002) return; const Sx = ctx.getTransform().a;
  if (alpha >= 0.999 && blur <= 0.05) { ctx.save(); fn(ctx); ctx.restore(); return; }
  let Lc = idx ? L2 : L1; if (!Lc || Lc.width !== Math.round(W * Sx)) { Lc = mkCanvas(Math.round(W * Sx), Math.round(H * Sx)); if (idx) L2 = Lc; else L1 = Lc; }
  const g = Lc.getContext('2d'); g.setTransform(1, 0, 0, 1, 0, 0); g.clearRect(0, 0, Lc.width, Lc.height); g.setTransform(Sx, 0, 0, Sx, 0, 0); g.save(); fn(g); g.restore();
  ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalAlpha = alpha; if (blur > 0.05) ctx.filter = `blur(${blur * Sx}px)`; ctx.drawImage(Lc, 0, 0); ctx.restore();
}

// ---------- nagłówek (kicker + 1–2 linie) ----------
const HX = 80, HMAXW = 900;
function headLines(ctx, h, k, out) {
  const ky = 190; mask(ctx, HX - 10, ky - 30, 640, 44, k, out, () => kicker(ctx, h.k, HX, ky));
  let size = 90; for (const ln of h.l) size = Math.min(size, 90 * HMAXW / richW(ctx, ln, F.H, 90));
  h.l.forEach((ln, i) => { const y = 292 + i * size * 1.1, kk = clamp((k - i * 0.12) / 0.88);
    mask(ctx, HX - 10, y - size * 0.95, 1000, size * 1.22, kk, out, () => rich(ctx, ln, HX, y, { f: F.H, size })); });
}
function header(ctx, t, opt) {
  const hs = (opt.hook && opt.hook !== 'A' && HOOKHEAD[opt.hook]) ? [HOOKHEAD[opt.hook], ...HEAD.slice(1)] : HEAD;
  let i = -1; for (let j = 0; j < hs.length; j++) if (t >= hs[j].t) i = j;
  if (i < 0 || !hs[i].k) return;
  const h = hs[i], k = i === 0 ? 1 : P(t, h.t + 0.05, h.t + 0.45), nx = hs[i + 1], out = nx ? P(t, nx.t - 0.2, nx.t) : 0;
  if (out > 0 && nx) { headLines(ctx, h, 1, out); return; }
  // cienka linia od kickera w prawo (do ramki trackera)
  ctx.save(); ctx.globalAlpha *= clamp(k * 1.5); const kx = HX + tw(ctx, h.k, F.M, 22, 5) + 24;
  const tr = trackerOn(t); ctx.strokeStyle = hexA(Wh, 0.14); ctx.lineWidth = 1; ctx.beginPath(); ctx.moveTo(kx, 183); ctx.lineTo(lerp(1000, 640, tr), 183); ctx.stroke(); ctx.restore();
  headLines(ctx, h, k, 0);
}
// tracker „NAJWIĘKSZY WRÓG: ???” (otwarta pętla jak w referencji)
function trackerOn(t) { return eo(P(t, T.nawyk - 0.3, T.nawyk + 0.2)) * (1 - eio(P(t, T.zredukuj + 0.6, T.zredukuj + 1.0))); }
function tracker(ctx, t) {
  const k = trackerOn(t); if (k <= 0) return; const x = 660, y = 164, w = 340, h = 38;
  ctx.save(); ctx.globalAlpha *= k; ctx.translate((1 - k) * 30, 0);
  kicker(ctx, 'WRÓG:', x, y + 26, { size: 20, color: M_, ls: 3 });
  const bx = x + 78; rr(ctx, bx, y, w - 78, h, 6); ctx.fillStyle = hexA(C.card, 0.9); ctx.fill(); ctx.lineWidth = 1.5;
  const rv = P(t, T.wrog - 0.1, T.wrog + 0.5); ctx.strokeStyle = rv > 0 ? hexA(R_, 0.4 + 0.6 * rv) : hexA(O, 0.55); ctx.stroke();
  if (rv <= 0) text(ctx, '? ? ?', bx + 18, y + 27, { f: F.M, size: 22, color: Wh, ls: 2 });
  else { const s = 'DUSZENIE SILNIKA', n = Math.round(s.length * rv); text(ctx, s.slice(0, n), bx + 18, y + 27, { f: F.M, size: 20, color: R_, ls: 1 }); }
  ctx.restore();
}

// ---------- napisy (Inter SemiBold, jedna pozycja) ----------
const CAP_Y = 1420, CAP_SIZE = 58;
const KEYW = new Set(['dwumasa?', 'cztery', 'pół', 'tysiąca', 'złotych', 'posłuchaj', 'stukot', 'uszkodzone', 'nawyk', 'skrócić', 'działa', 'sztywna', 'masa', 'dwóch', 'mas', 'sprężyn',
  'amortyzator', 'płynniej', 'chroniona', 'szarpnięć', 'zużywają', 'luz', 'wibracje', 'szarpanie', 'uwaga', 'poduszka', 'wtryskiwaczy', 'napinacz', 'sprzęgła', 'wskazówka', 'dowód',
  'największy', 'wróg', 'piątym', 'tysiąc', 'dwieście', 'wzniesienie', 'podłogi', 'drgać', 'pulsacje', 'codziennie', 'zużycie', 'ekonomicznie', 'zredukuj', 'bieg', 'mocy',
  'sztywne', 'taniej', 'lepiej', 'drgania', 'komfort', 'obciążenie', 'kosztowna', 'zapamiętaj', 'wieczna', 'technika', 'jazdy', 'komentarzu', 'darmową', 'ile', 'za', 'kilometr',
  'naprawy', 'tankowania', 'spalanie', 'koszt', 'budżet', 'przypomnienia', 'konta', 'zaobserwuj']);
const normW = s => s.toLowerCase().replace(/[.,!]/g, '');
function capColor(t) { for (const s of SC) if (t >= s.a && t < s.b) return s.acc || O; return O; }
function captions(ctx, t) {
  const ws = TIM.words, gs = TIM.groups; let gi = -1;
  for (let i = 0; i < gs.length; i++) { if (t >= ws[gs[i][0]].s - 0.05) gi = i; else break; } if (gi < 0) return;
  const g = gs[gi], st = ws[g[0]].s - 0.05, nx = gs[gi + 1] ? ws[gs[gi + 1][0]].s - 0.05 : 1e9, end = Math.min(nx, ws[g[g.length - 1]].e + 0.5); if (t > end) return;
  const kin = eo(P(t, st, st + 0.14)), kout = nx - end > 0.01 ? P(t, end - 0.15, end) : 0, acc = capColor(ws[g[0]].s);
  const words = g.map(i => ws[i].w), sp = CAP_SIZE * 0.27, wid = words.map(s => tw(ctx, s, F.CAP, CAP_SIZE)), tot = wid.reduce((a, b) => a + b, 0) + sp * (words.length - 1);
  let x = 540 - tot / 2; const y = CAP_Y + (1 - kin) * 10;
  ctx.save(); ctx.globalAlpha *= kin * (1 - kout); ctx.shadowColor = 'rgba(0,0,0,0.75)'; ctx.shadowBlur = 18; ctx.shadowOffsetY = 3;
  words.forEach((s, j) => { const key = KEYW.has(normW(s)) || (normW(s) === 'dwumasa' && g[0] < 3);
    text(ctx, s, x, y, { f: F.CAP, size: CAP_SIZE, color: key ? acc : Wh }); x += wid[j] + sp; });
  ctx.restore();
}

// =====================================================================
//  SCENY
// =====================================================================
function priceCard(ctx, t, y) {
  const k = eo(P(t, T.zanim - 0.1, T.zanim + 0.4)); if (k <= 0) return;
  ctx.save(); ctx.globalAlpha *= k; ctx.translate(0, (1 - k) * 50);
  card(ctx, 230, y, 620, 176, { r: 24 });
  kickerC(ctx, 'PRZYKŁADOWY KOSZT Z WYMIANĄ', 540, y + 50, { size: 20, color: M_, ls: 3 });
  const v = Math.round(4500 * eio(P(t, T.cztery, T.zlotych_e)) / 10) * 10, s = (v >= 1000 ? Math.floor(v / 1000) + ' ' + String(v % 1000).padStart(3, '0') : String(v)) + ' zł';
  text(ctx, s, 540, y + 136, { f: F.M, size: 84, color: R_, align: 'center' });
  ctx.restore();
}
// kicker wycentrowany (helper)
function kickerC(ctx, s, x, y, o = {}) { text(ctx, s, x, y, { f: F.M, size: o.size || 20, color: o.color || M_, ls: o.ls ?? 4, align: 'center', alpha: o.alpha ?? 1 }); }

function sHook(ctx, t, opt) {
  const v = opt.hook || 'A';
  if (v === 'A') {
    const s = lerp(0.97, 1.0, eio(P(t, 0, 5.2))); ctx.translate(540, 800); ctx.scale(s, s); ctx.translate(-540, -800);
    flywheel(ctx, 540, 805, 300, { spin: t * 0.05 + 0.4, cut: 0 });
    priceCard(ctx, t, 1125);
    const q = P(t, T.posluchaj - 0.35, T.posluchaj + 0.1); if (q > 0) pill(ctx, 'NA PEWNO DWUMASA?', 540, 458, { k: q, color: O, size: 26 });
  } else if (v === 'B') {
    const R = 330, cx = 540, cy = 880, frz = Math.min(t, T.posluchaj);
    flywheel(ctx, cx, cy, R, { spin: t * 0.04, cut: 0 });
    // fala dźwięku wokół koła: impulsy „stuk” co ~0,5 s, zatrzymuje się na „posłuchaj!”
    const dk = eo(P(t, 0.15, 1.3)), pts = [];
    for (let i = 0; i <= 360; i++) { const a = -Math.PI / 2 + i / 360 * TAU; let d = 0;
      for (let p = 0; p < 10; p++) { const tp = 0.3 + p * 0.48; if (tp > frz) break; const age = frz - tp; d += Math.exp(-age * 5) * Math.sin(a * 9 + p * 1.7 + age * 14) * 26 * (0.6 + hash(p) * 0.6); }
      d += Math.sin(a * 23 + frz * 3) * 3; pts.push([cx + Math.cos(a) * (R + 46 + d), cy + Math.sin(a) * (R + 46 + d)]); }
    ctx.save(); ctx.strokeStyle = O; ctx.lineWidth = 2.5; poly(ctx, pts, dk); ctx.restore();
    text(ctx, 'STUK?', 540, 400, { f: F.H, size: 190, color: O, align: 'center' });
    ctx.save(); ctx.strokeStyle = hexA(O, 0.25); ctx.lineWidth = 1.5; poly(ctx, arcPts(cx, cy, R + 88, -Math.PI / 2, TAU - Math.PI / 2, 180), dk); ctx.restore();
  } else {
    const nd = lerp(0, 1.2, eio(P(t, 0.2, 1.3))) + (t > 1.3 ? Math.sin(t * 2.1) * 0.025 : 0);
    gauge(ctx, 540, 900, 330, nd, { zones: [[0, 1.5, R_, P(t, 1.0, 1.6)]], needle: Wh, draw: eo(P(t, 0, 0.6)) + 1 });
    text(ctx, 'DUSZENIE', 540 - 330 * 0.62, 900 - 330 * 0.28, { f: F.M, size: 22, color: R_, align: 'center', ls: 3, alpha: P(t, 1.3, 1.7) });
    gearBox(ctx, 540, 1090, 5, { s: 0.75, alpha: eo(P(t, 0.0, 0.4)) });
  }
}
function sStrike(ctx, t) {
  const y = 850; kickerC(ctx, 'NIE KAŻDY STUKOT TO', 540, 690, { size: 24, color: M_ });
  const sk = eio(P(t, T.uszkodzone - 0.05, T.uszkodzone + 0.45));
  text(ctx, 'USZKODZONA', 540, y, { f: F.H, size: 120, color: mix(Wh, '#6E737C', sk), align: 'center' });
  text(ctx, 'DWUMASA', 540, y + 140, { f: F.H, size: 120, color: O, align: 'center' });
  if (sk > 0) { const w = tw(ctx, 'USZKODZONA', F.H, 120) + 40; ctx.save(); ctx.strokeStyle = R_; ctx.lineWidth = 7; ctx.lineCap = 'round';
    poly(ctx, [[540 - w / 2, y - 42], [540 + w / 2, y - 30]], sk); ctx.restore(); }
}
function sHabit(ctx, t) {
  flywheel(ctx, 540, 770, 255, { spin: t * 0.05, cut: 0 });
  const bk = eo(P(t, 8.9, 9.4)); if (bk <= 0) return;
  ctx.save(); ctx.globalAlpha *= bk; const x = 170, y = 1150, w = 740;
  kicker(ctx, 'ŻYWOTNOŚĆ DWUMASY', x, y - 22, { size: 20, color: M_, ls: 4 });
  rr(ctx, x, y, w, 22, 11); ctx.fillStyle = '#23262D'; ctx.fill();
  const s = eio(P(t, T.skrocic - 0.1, T.skrocic + 0.7)), f = lerp(1, 0.38, s);
  rr(ctx, x, y, w * f, 22, 11); ctx.fillStyle = mix(G, R_, s); ctx.fill();
  if (s > 0) { ctx.save(); ctx.globalAlpha *= 0.35 * s; ctx.setLineDash([6, 6]); ctx.strokeStyle = M_; ctx.lineWidth = 1.5; rr(ctx, x + w * f, y, w * (1 - f), 22, 11); ctx.stroke(); ctx.restore(); }
  ctx.restore();
}
function sDrive(ctx, t) {
  const s = lerp(0.86, 0.9, eio(P(t, 13.4, 16.3))), x = 540 - 45 * s, y = 820;
  drivetrain(ctx, x, y, s, eo(P(t, 13.35, 15.0)), eo(P(t, T.dziala - 0.3, T.dziala + 0.2)));
  const lk = P(t, 14.3, 14.8);
  kickerC(ctx, 'SILNIK', x - 280 * s, y + 240 * s + 30, { alpha: lk }); kickerC(ctx, 'SKRZYNIA', x + 270 * s, y + 240 * s + 30, { alpha: lk });
  const dx = x - 88 * s; callout2(ctx, dx, y - 205 * s, dx, 520, 'DWUMASA', 'MIĘDZY SILNIKIEM A SKRZYNIĄ', P(t, T.dziala - 0.45, T.dziala + 0.3), 'center');
}
// odnośnik pionowy z etykietą (align: left/right/center)
function callout2(ctx, x0, y0, lx, ly, label, sub, k, align = 'left') {
  if (k <= 0) return; ctx.save();
  ctx.beginPath(); ctx.arc(x0, y0, 7 * eo(clamp(k * 3)), 0, TAU); ctx.fillStyle = O; ctx.fill(); ctx.beginPath(); ctx.arc(x0, y0, 15 * eo(clamp(k * 3)), 0, TAU); ctx.lineWidth = 1.5; ctx.strokeStyle = hexA(O, 0.5); ctx.stroke();
  const up = ly < y0, ey = up ? ly + (sub ? 46 : 18) : ly - 52; ctx.strokeStyle = hexA(Wh, 0.5); ctx.lineWidth = 1.5;
  poly(ctx, [[x0, y0 + (up ? -16 : 16)], [x0, lerp(y0, ey, 0.5)], [lx, ey]], clamp((k - 0.1) / 0.5));
  const tk = clamp((k - 0.5) / 0.5), yy = up ? ly - (sub ? 10 : 0) : ly;
  mask(ctx, lx - 500, yy - 40, 1000, sub ? 90 : 56, tk, 0, () => { text(ctx, label, lx, yy, { f: F.H, size: 34, color: Wh, align });
    if (sub) text(ctx, sub, lx, yy + 34, { f: F.M, size: 21, color: M_, align, ls: 2 }); });
  ctx.restore();
}
function sFly(ctx, t) {
  const cx = 540, cy = 830, R = lerp(300, 270, eio(P(t, T.dwumasa2 - 0.2, T.dwumasa2 + 0.6)));
  const line = eio(P(t, 16.1, 17.4)), fill = eio(P(t, 17.2, 18.0));
  const d = eio(P(t, T.dwumasa2 - 0.2, T.dwumasa2 + 0.7)), cut = eio(P(t, T.sprezyn - 0.45, T.sprezyn + 0.15));
  const ph = P(t, T.tlumia - 0.1, T.tlumia + 0.4) * (1 - P(t, 25.0, 25.3)), phi = 0.11 * ph * Math.sin((t - T.tlumia) * TAU * 0.9);
  // jedno koło → masa wtórna maleje do środka (dwie masy)
  flywheel(ctx, cx, cy, R, { spin: 0.3, line, fill, single: d < 0.5, mass2: 1, cut: d >= 0.5 ? cut : 0, phi });
  if (d > 0 && d < 1) { // płynne przejście: pierścień podziału mas
    ctx.save(); ctx.globalAlpha *= Math.sin(d * Math.PI); ctx.strokeStyle = O; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(cx, cy, R * lerp(0.84, 0.6, d), 0, TAU); ctx.stroke(); ctx.restore(); }
  const one = P(t, T.sztywna - 0.45, T.sztywna - 0.05) * (1 - P(t, T.dwumasa2 - 0.5, T.dwumasa2 - 0.2));
  if (one > 0) pill(ctx, 'JEDNA SZTYWNA MASA', 540, 1210, { k: one, color: Wh, size: 26 });
  const mk = P(t, T.dwoch - 0.45, T.dwoch + 0.25);
  callout2(ctx, cx - R * 0.66, cy + R * 0.62, 120, 1205, 'MASA 1', 'STRONA SILNIKA', mk, 'left');
  callout2(ctx, cx + R * 0.36, cy + R * 0.3, 960, 1205, 'MASA 2', 'STRONA SKRZYNI', P(t, T.dwoch - 0.1, T.dwoch + 0.6), 'right');
  const sk = P(t, T.sprezyn - 0.35, T.sprezyn + 0.1); if (sk > 0) pill(ctx, 'SPRĘŻYNY ŁUKOWE', 540, 500, { k: sk, color: O, size: 26, icon: 'spring' });
}
function sSchem(ctx, t) {
  const bx = [135, 425, 715], bw = 230, by = 790, bh = 150, ts = [T.silnikiem - 0.4, T.amortyzator - 0.4, T.skrzynia1 - 0.4];
  // wał łączący
  const shk = eo(P(t, T.skrzynia1, T.skrzynia1 + 0.6)); ctx.save(); ctx.strokeStyle = hexA(Wh, 0.3); ctx.lineWidth = 2;
  poly(ctx, [[365, by + bh / 2], [425, by + bh / 2]], shk); poly(ctx, [[655, by + bh / 2], [715, by + bh / 2]], shk); ctx.restore();
  const names = ['SILNIK', 'DWUMASA', 'SKRZYNIA'], subs = ['DRGANIA', 'AMORTYZATOR', 'NAPĘD'];
  const gr = eo(P(t, T.chroniona - 0.3, T.chroniona + 0.2));
  names.forEach((n, i) => { const k = eo(P(t, ts[i], ts[i] + 0.4)); if (k <= 0) return; ctx.save(); ctx.globalAlpha *= k; ctx.translate(0, (1 - k) * 30);
    const bc = i === 1 ? hexA(O, 0.8) : i === 2 && gr > 0 ? hexA(G, 0.3 + 0.6 * gr) : C.line;
    card(ctx, bx[i], by, bw, bh, { r: 22, border: bc, bw: i === 1 ? 2 : 1.5 });
    text(ctx, n, bx[i] + bw / 2, by + 70, { f: F.H, size: 32, color: i === 1 ? O : Wh, align: 'center' });
    kickerC(ctx, subs[i], bx[i] + bw / 2, by + 112, { size: 20, ls: 3 });
    if (i === 2 && gr > 0) { ctx.save(); ctx.globalAlpha *= gr; ctx.beginPath(); ctx.arc(bx[i] + bw - 6, by + 6, 22, 0, TAU); ctx.fillStyle = G; ctx.fill(); glyph(ctx, 'check', bx[i] + bw - 6, by + 6, 26, C.bg, 5); ctx.restore(); }
    ctx.restore(); });
  // sygnał: poszarpany (silnik) → gładki (skrzynia)
  const wy = 650, jk = eio(P(t, T.dzieki - 0.2, T.dzieki + 0.9)), sk = eio(P(t, T.pracuje - 0.2, T.pracuje + 0.7));
  if (jk > 0) { kicker(ctx, 'DRGANIA', 135, wy - 70, { size: 21, color: R_, ls: 4, alpha: jk });
    wave(ctx, 135, wy, 405, 110, u => (Math.sin(u * 52) * 0.55 + Math.sin(u * 131 + 1) * 0.3 + (hash(Math.floor(u * 40)) - 0.5) * 0.5) * (0.5 + 0.5 * Math.sin(u * 9) ** 2), { color: R_, lw: 3, k: jk, n: 300 }); }
  if (sk > 0) { text(ctx, 'GŁADKO', 945, wy - 70, { f: F.M, size: 21, color: G, ls: 4, alpha: sk, align: 'right' });
    wave(ctx, 540, wy, 405, 110, u => Math.sin(u * 9) * 0.22 * (1 - u * 0.3), { color: G, lw: 3, k: sk }); }
  const mk = P(t, T.szarpniec - 0.45, T.szarpniec); if (mk > 0) pill(ctx, 'MNIEJ SZARPNIĘĆ', 540, 1100, { k: mk, color: G, size: 28 });
}
function sWear(ctx, t) {
  const w = eio(P(t, T.zuzywaja - 0.7, T.zuzywaja + 0.5));
  flywheel(ctx, 540, 820, 345, { spin: 0.3, cut: 1, wear: w, phi: 0.02 * w });
  const k = P(t, T.zuzywaja - 0.4, T.zuzywaja); if (k > 0) pill(ctx, 'ZUŻYCIE SPRĘŻYN I ELEMENTÓW', 540, 1240, { k, color: R_, size: 24 });
}
function sSympt(ctx, t) {
  const cs = [[110, 520, 'luz', 'LUZ', 'NADMIERNY', T.luz], [550, 520, 'knock', 'STUKOT', 'METALICZNY', T.metaliczny], [110, 800, 'vibe', 'WIBRACJE', '', T.wibracje], [550, 800, 'jerk', 'SZARPANIE', '', T.szarpanie]];
  const ph = eo(P(t, 39.8, 40.3)) * 0.6; ctx.save(); ctx.setLineDash([8, 10]); ctx.lineWidth = 1.5;
  for (const [x, y, , , , ts] of cs) { const k = 1 - P(t, ts - 0.45, ts - 0.1); if (k <= 0) continue; ctx.strokeStyle = hexA(C.white, 0.16 * ph * k); rr(ctx, x, y, 390, 250, 24); ctx.stroke(); }
  ctx.restore();
  for (const [x, y, ic, ti, sb, ts] of cs) { const k = eo(P(t, ts - 0.45, ts - 0.05)); if (k <= 0) continue;
    ctx.save(); ctx.globalAlpha *= clamp(k * 1.4); ctx.translate((1 - k) * 70, 0); ctx.translate(x + 200, y + 125); ctx.rotate((1 - k) * 0.05); ctx.translate(-(x + 200), -(y + 125));
    card(ctx, x, y, 390, 250, { r: 24 }); ctx.beginPath(); ctx.arc(x + 70, y + 74, 38, 0, TAU); ctx.fillStyle = hexA(O, 0.12); ctx.fill();
    glyph(ctx, ic, x + 70, y + 74, 46, O, 3.5); text(ctx, ti, x + 36, y + 182, { f: F.H, size: 46 }); if (sb) kicker(ctx, sb, x + 38, y + 220, { size: 21, color: M_, ls: 3 });
    ctx.restore(); }
  const k = P(t, T.podczas - 0.4, T.podczas); if (k > 0) pill(ctx, 'PRZY URUCHAMIANIU I GASZENIU', 540, 1130, { k, color: O, size: 24 });
}
function sUwaga(ctx, t) {
  const k = eo(P(t, 46.65, 47.05)); ctx.save(); ctx.globalAlpha *= k; ctx.translate(0, (1 - k) * 30);
  glyph(ctx, 'warn', 540, 600, 120, O, 4); text(ctx, 'ALE', 540, 800, { f: F.H, size: 100, align: 'center' }); text(ctx, 'UWAGA!', 540, 960, { f: F.H, size: 170, color: O, align: 'center' });
  ctx.restore();
}
function sCheck(ctx, t) {
  card(ctx, 110, 500, 840, 640, { r: 28 }); kicker(ctx, 'MOŻLIWE PRZYCZYNY', 160, 562, { size: 20, color: M_, ls: 4 });
  const rows = [['mount', 'PODUSZKA SILNIKA', 'ZUŻYTA', T.poduszka], ['injector', 'WTRYSKIWACZE', 'NIERÓWNA PRACA', T.wtrysk], ['tensioner', 'NAPINACZ PASKA', 'PASEK OSPRZĘTU', T.napinacz]];
  rows.forEach(([ic, ti, sb, ts], i) => { const y = 640 + i * 170, a = ts - 0.45, k = eo(P(t, a, a + 0.4)), on = 0.45 + 0.55 * k;
    if (i) { ctx.fillStyle = C.line; ctx.fillRect(160, y - 35, 740, 1.5); }
    ctx.save(); ctx.globalAlpha *= on; ctx.beginPath(); ctx.arc(210, y + 40, 46, 0, TAU); ctx.fillStyle = hexA(O, 0.1 * k + 0.04); ctx.fill(); ctx.lineWidth = 1.5; ctx.strokeStyle = hexA(O, 0.3 + 0.5 * k); ctx.stroke();
    glyph(ctx, ic, 210, 40 + y, 54, k > 0.3 ? O : M_, 3.5); text(ctx, ti, 290, y + 42, { f: F.H, size: 38 }); kicker(ctx, sb, 292, y + 80, { size: 21, color: M_, ls: 3 }); ctx.restore();
    ctx.beginPath(); ctx.arc(860, y + 40, 26, 0, TAU); ctx.lineWidth = 2; ctx.strokeStyle = k > 0 ? hexA(O, 0.4 + 0.6 * k) : C.line; ctx.stroke();
    if (k > 0) { ctx.save(); ctx.beginPath(); ctx.arc(860, y + 40, 26 * eo(k), 0, TAU); ctx.fillStyle = O; ctx.fill(); ctx.strokeStyle = C.bg; ctx.lineWidth = 5; ctx.lineCap = 'round';
      poly(ctx, [[848, y + 41], [857, y + 50], [874, y + 31]], clamp((k - 0.4) / 0.6)); ctx.restore(); } });
}
function sClutch(ctx, t) {
  const pr = eio(P(t, T.wcisn - 0.15, T.wcisn + 0.45)), ch = eio(P(t, T.zmienia - 0.35, T.zmienia + 0.25));
  clutchPedal(ctx, 250, 560, 1.0, pr); kickerC(ctx, 'SPRZĘGŁO', 330, 1000, { size: 18 });
  card(ctx, 470, 560, 480, 400, { r: 24 }); kicker(ctx, 'DŹWIĘK', 505, 610, { size: 21, color: M_, ls: 4 });
  text(ctx, ch < 0.5 ? 'STUK' : 'ZMIANA', 915, 610, { f: F.M, size: 21, color: ch < 0.5 ? R_ : O, ls: 4, align: 'right' });
  const ph = t * 0.9; wave(ctx, 505, 780, 410, 220, u => { const x = u * 4 + ph; const spikes = Math.exp(-((x % 1) * 9)) * Math.sin(x * 60) * 0.95;
    return lerp(spikes + Math.sin(u * 40) * 0.05, Math.sin(u * 22 + ph * 3) * 0.22, ch); }, { color: mix(R_, O, ch), lw: 2.5, n: 400 });
  const a = P(t, T.wskazowka - 0.45, T.wskazowka - 0.05), b = P(t, T.dowod - 0.45, T.dowod - 0.05);
  if (a > 0) { pill(ctx, 'WSKAZÓWKA', b > 0 ? lerp(540, 345, eio(b)) : 540, 1130, { k: a, color: O, size: 28 }); }
  if (b > 0) { text(ctx, '≠', 560, 1148, { f: F.H, size: 54, color: Wh, align: 'center', alpha: b }); pill(ctx, 'DOWÓD', 720, 1130, { k: b, color: R_, size: 28 }); }
}
function sEnemy(ctx, t) {
  const d = eio(P(t, 62.8, 63.4)); ctx.fillStyle = `rgba(0,0,0,${0.45 * d})`; ctx.fillRect(0, 0, W, H);
  const a = eo(P(t, T.najwiekszy - 0.45, T.najwiekszy - 0.05)), b = eo(P(t, T.wrog - 0.5, T.wrog - 0.1));
  mask(ctx, 0, 690, W, 140, a, 0, () => text(ctx, 'NAJWIĘKSZY', 540, 800, { f: F.H, size: 112, align: 'center' }));
  mask(ctx, 0, 830, W, 250, b, 0, () => text(ctx, 'WRÓG', 540, 1030, { f: F.H, size: 230, color: R_, align: 'center' }));
}
function lugGauge(ctx, t, down) {
  const cx = 540, cy = 790, r = 270;
  let nd, zones, g = 5;
  if (!down) { nd = lerp(0, 1.2, eio(P(t, T.tysiac - 0.3, T.tysiac + 0.4))); zones = [[0, 1.5, R_, P(t, T.obrotow - 0.3, T.obrotow + 0.3)]]; }
  else { const u = eio(P(t, T.zredukuj - 0.05, T.zredukuj + 0.55)); nd = lerp(1.2, 2.4, u); g = 5 - 2 * eio(P(t, T.zredukuj - 0.2, T.zredukuj + 0.35)); zones = [[0, 1.5, R_, 1 - u], [1.8, 3.2, G, u]]; }
  gauge(ctx, cx, cy, r, nd, { zones, needle: Wh, draw: down ? 1 : eo(P(t, 65.6, 66.3)) });
  const dz = down ? 1 - eio(P(t, T.zredukuj, T.zredukuj + 0.4)) : P(t, T.obrotow - 0.1, T.obrotow + 0.3);
  text(ctx, 'DUSZENIE', cx - r * 0.66, cy - r * 0.2, { f: F.M, size: 20, color: R_, align: 'center', ls: 3, alpha: dz });
  if (down) text(ctx, 'ZDROWE OBROTY', cx + r * 0.05, cy - r * 1.18, { f: F.M, size: 20, color: G, align: 'center', ls: 3, alpha: P(t, T.zredukuj + 0.3, T.zredukuj + 0.7) });
  const gk = down ? 1 : eo(P(t, T.piatym - 0.45, T.piatym - 0.05)); gearBox(ctx, cx, cy + 165, g, { s: 0.62, alpha: gk, color: down && g < 4.5 ? G : O });
}
function sLug(ctx, t) {
  lugGauge(ctx, t, false);
  // wzniesienie (lewa) i gaz (prawa)
  const hk = eio(P(t, T.wzniesienie - 0.45, T.wzniesienie + 0.2)), y0 = 1230;
  if (hk > 0) { kicker(ctx, 'WZNIESIENIE', 130, 1100, { size: 21, color: M_, ls: 3, alpha: hk }); ctx.save(); ctx.strokeStyle = Wh; ctx.lineWidth = 3; ctx.lineCap = 'round';
    const pts = []; for (let i = 0; i <= 60; i++) { const u = i / 60; pts.push([130 + u * 380, y0 - es(clamp((u - 0.2) / 0.7)) * 90]); } poly(ctx, pts, hk); ctx.restore(); }
  const gk = eo(P(t, T.wciskasz - 0.45, T.wciskasz - 0.05)), gv = eio(P(t, T.podlogi - 0.5, T.podlogi + 0.2));
  if (gk > 0) { ctx.save(); ctx.globalAlpha *= gk; kicker(ctx, 'GAZ', 590, 1100, { size: 21, color: M_, ls: 3 }); text(ctx, Math.round(gv * 100) + '%', 950, 1100, { f: F.M, size: 22, color: gv > 0.9 ? R_ : Wh, align: 'right' });
    rr(ctx, 590, 1190, 360, 26, 13); ctx.fillStyle = '#23262D'; ctx.fill(); if (gv > 0) { rr(ctx, 590, 1190, Math.max(26, 360 * gv), 26, 13); ctx.fillStyle = mix(O, R_, gv); ctx.fill(); } ctx.restore(); }
}
function sDown(ctx, t) { lugGauge(ctx, t, true); }
function sPulse(ctx, t) {
  const amp = lerp(0.18, 1, eio(P(t, T.silnik3, 76.6))), ph = t * 7.5;
  kicker(ctx, 'MOMENT OBROTOWY', 120, 520, { size: 21, color: M_, ls: 4, alpha: P(t, 72.7, 73.1) });
  ctx.save(); ctx.strokeStyle = hexA(Wh, 0.12); ctx.lineWidth = 1; ctx.beginPath(); ctx.moveTo(120, 680); ctx.lineTo(960, 680); ctx.stroke(); ctx.restore();
  wave(ctx, 120, 680, 840, 240, u => Math.sin(u * TAU * 5 - ph) * amp * (0.75 + 0.25 * Math.sin(u * 7)), { color: mix(O, R_, amp), lw: 3, k: eio(P(t, 72.8, 73.6)) });
  const fk = eo(P(t, T.dwumasa_p - 0.45, T.dwumasa_p - 0.05)); if (fk > 0) { ctx.save(); ctx.globalAlpha *= fk;
    flywheel(ctx, 540, 1050, 175, { spin: 0.3, cut: 1, phi: 0.16 * amp * Math.sin(ph) * fk }); ctx.restore(); }
}
function sDaily(ctx, t) {
  const days = ['PN', 'WT', 'ŚR', 'CZ', 'PT', 'SB', 'ND'];
  days.forEach((d, i) => { const x = 150 + i * 122, y = 620, k = eo(P(t, T.powtarzasz - 0.3 + i * 0.12, T.powtarzasz + i * 0.12));
    ctx.beginPath(); ctx.arc(x, y, 50, 0, TAU); ctx.fillStyle = k > 0 ? hexA(R_, 0.14 * k) : C.card; ctx.fill(); ctx.lineWidth = 2; ctx.strokeStyle = k > 0 ? hexA(R_, 0.3 + 0.7 * k) : C.line; ctx.stroke();
    text(ctx, d, x, y + 9, { f: F.M, size: 24, color: k > 0.5 ? R_ : M_, align: 'center' }); });
  const wk = eo(P(t, T.przysp - 0.45, T.przysp - 0.05)), wv = eio(P(t, T.przysp, T.przysp + 1.0));
  if (wk > 0) { ctx.save(); ctx.globalAlpha *= wk; kicker(ctx, 'ZUŻYCIE DWUMASY', 140, 800, { size: 20, color: M_, ls: 4 });
    rr(ctx, 140, 825, 800, 26, 13); ctx.fillStyle = '#23262D'; ctx.fill(); rr(ctx, 140, 825, Math.max(26, 800 * lerp(0.2, 0.86, wv)), 26, 13); ctx.fillStyle = mix(O, R_, wv); ctx.fill(); ctx.restore(); }
  const qk = eo(P(t, T.choc - 0.4, T.choc)), sk = eio(P(t, T.ekonom - 0.1, T.ekonom + 0.4));
  if (qk > 0) { const s = '„Przecież jeżdżę ekonomicznie”'; text(ctx, s, 540, 1060, { f: F.CAP, size: 44, color: mix(Wh, '#7C818A', sk), align: 'center', alpha: qk });
    if (sk > 0) { const w = tw(ctx, s, F.CAP, 44) + 30; ctx.save(); ctx.strokeStyle = R_; ctx.lineWidth = 5; ctx.lineCap = 'round'; poly(ctx, [[540 - w / 2, 1046], [540 + w / 2, 1040]], sk); ctx.restore(); } }
}
function sLow(ctx, t) {
  const rows = [[600, 'check', G, 'NISKIE OBROTY', '+ SPOKOJNY GAZ', 'OK', T.niskie - 0.1], [860, 'cross', R_, 'NISKIE OBROTY', '+ DUŻA MOC (GAZ DO PODŁOGI)', 'PRZECIĄŻENIE', T.dopoki - 0.1]];
  for (const [y, ic, col, ti, sb, st, ts] of rows) { const k = eo(P(t, ts - 0.4, ts)); if (k <= 0) continue;
    ctx.save(); ctx.globalAlpha *= k; ctx.translate(0, (1 - k) * 40); card(ctx, 110, y, 840, 220, { r: 26, border: hexA(col, 0.45) });
    ctx.beginPath(); ctx.arc(200, y + 110, 44, 0, TAU); ctx.fillStyle = hexA(col, 0.14); ctx.fill(); glyph(ctx, ic, 200, y + 110, 44, col, 5);
    text(ctx, ti, 280, y + 104, { f: F.H, size: 42 }); kicker(ctx, sb, 282, y + 146, { size: 22, color: col, ls: 2 });
    text(ctx, st, 910, y + 60, { f: F.M, size: 21, color: col, align: 'right', ls: 3 }); ctx.restore(); }
}
function sCompare(ctx, t) {
  const cols = [[100, 'DWUMASA', false], [540, 'SZTYWNE KOŁO', true]];
  for (const [x, ti, single] of cols) { const k = eo(P(t, single ? T.sztywne - 0.4 : 90.95, single ? T.sztywne : 91.4)); if (k <= 0) continue;
    ctx.save(); ctx.globalAlpha *= k; ctx.translate(0, (1 - k) * 40);
    card(ctx, x, 500, 400, 700, { r: 28, border: single ? C.line : hexA(O, 0.5) });
    flywheel(ctx, x + 200, 660, 112, { spin: 0.4, cut: single ? 0 : 1, single, shadow: false });
    text(ctx, ti, x + 200, 840, { f: F.H, size: 36, align: 'center' });
    ctx.restore(); }
  // tag TANIEJ
  const tk = P(t, T.taniej - 0.4, T.taniej); if (tk > 0) pill(ctx, 'TANIEJ', 740, 530, { k: tk, color: G, size: 22, solid: true });
  // plusy dwumasy (stałe) i minusy jednomasy (na słowach)
  const plus = ['MNIEJ DRGAŃ', 'KOMFORT', 'OCHRONA SKRZYNI'], minus = [['WIĘKSZE DRGANIA', T.wieksze], ['MNIEJSZY KOMFORT', T.mniejszy], ['OBCIĄŻENIE SKRZYNI', T.obciazenie]];
  const pk = eo(P(t, 91.2, 91.7));
  plus.forEach((s, i) => { const y = 920 + i * 76; ctx.save(); ctx.globalAlpha *= pk * 0.9; glyph(ctx, 'check', 148, y, 30, G, 5); kicker(ctx, s, 176, y + 8, { size: 22, color: Wh, ls: 1 }); ctx.restore(); });
  minus.forEach(([s, ts], i) => { const k = eo(P(t, ts - 0.45, ts - 0.05)); if (k <= 0) return; const y = 920 + i * 76; ctx.save(); ctx.globalAlpha *= k; ctx.translate((1 - k) * 30, 0);
    ctx.beginPath(); ctx.arc(590, y, 17, 0, TAU); ctx.fillStyle = hexA(R_, 0.18); ctx.fill(); glyph(ctx, 'minus', 590, y, 26, R_, 6); kicker(ctx, s, 618, y + 8, { size: 22, color: Wh, ls: 1 }); ctx.restore(); });
  const sk = P(t, T.pozorna - 0.4, T.pozorna); if (sk > 0) pill(ctx, 'POZORNA OSZCZĘDNOŚĆ', 540, 1270, { k: sk, color: R_, size: 26, solid: true });
}
function sRemember(ctx, t) {
  const a = eo(P(t, T.zapamietaj - 0.25, T.zapamietaj)), out = eio(P(t, T.dwumasa_z - 0.35, T.dwumasa_z + 0.1));
  mask(ctx, 0, 700, W, 170, a, out, () => text(ctx, 'ZAPAMIĘTAJ', 540, 840, { f: F.H, size: 132, color: O, align: 'center' }));
  const k = eo(P(t, T.dwumasa_z - 0.3, T.dwumasa_z + 0.2)); if (k <= 0) return;
  ctx.save(); ctx.globalAlpha *= k; ctx.translate(0, (1 - k) * 50);
  card(ctx, 110, 600, 840, 520, { r: 30, border: hexA(O, 0.35) });
  kicker(ctx, 'W JEDNYM ZDANIU', 170, 670, { size: 20, color: O, ls: 4 });
  text(ctx, 'DWUMASA NIE', 170, 770, { f: F.H, size: 62 }); text(ctx, 'JEST WIECZNA.', 170, 846, { f: F.H, size: 62 });
  const b = eo(P(t, T.ale2 - 0.35, T.ale2 + 0.1));
  ctx.globalAlpha *= b; ctx.fillStyle = C.line; ctx.fillRect(170, 900, 720 * b, 1.5);
  rich(ctx, [['Ale', Wh], ['technika jazdy', G]], 170, 980, { f: F.CAP, size: 46 }); text(ctx, 'wydłuża jej żywotność.', 170, 1040, { f: F.CAP, size: 46 });
  ctx.restore();
}
function sComment(ctx, t) {
  const k = eo(P(t, 110.75, 111.25)); ctx.save(); ctx.globalAlpha *= k; ctx.translate(0, (1 - k) * 40);
  kicker(ctx, 'KOMENTARZ', 140, 690, { size: 20, color: M_, ls: 4 });
  card(ctx, 110, 720, 840, 150, { r: 75, border: hexA(O, 0.5) });
  glyph(ctx, 'comment', 200, 795, 56, M_, 3.5);
  const s = 'Wymieniałem za … zł', n = Math.floor(s.length * P(t, T.napisz, T.napisz + 1.6)), typed = s.slice(0, n);
  text(ctx, n ? typed : 'Dodaj komentarz…', 260, 812, { f: F.CAP, size: 44, color: n ? Wh : '#5D626B' });
  if (n && Math.floor(t * 2.2) % 2 === 0 && n < s.length + 1) { const cx = 260 + tw(ctx, typed, F.CAP, 44) + 6; ctx.fillStyle = O; ctx.fillRect(cx, 772, 3, 52); }
  ctx.beginPath(); ctx.arc(875, 795, 40, 0, TAU); ctx.fillStyle = n >= s.length ? O : hexA(O, 0.25); ctx.fill(); glyph(ctx, 'send', 875, 795, 40, C.bg, 6);
  ctx.restore();
}
function sApp(ctx, t) {
  const pk = eo(P(t, 115.25, 115.75));
  if (pk <= 0) return;
  ctx.save(); ctx.globalAlpha *= pk; ctx.translate((1 - pk) * -60, 0);
  phone(ctx, 80, 480, 340, 700, { screen: (sx, sy, sw, sh) => {
    const g = ctx.createLinearGradient(0, sy, 0, sy + sh); g.addColorStop(0, '#0C1016'); g.addColorStop(1, '#07090C'); ctx.fillStyle = g; ctx.fillRect(sx, sy, sw, sh);
    logoImg(ctx, sx + sw / 2, sy + sh * 0.4, 190, { radius: 0.22 });
    const nk = P(t, T.ile - 0.3, T.ile + 0.1);
    text(ctx, 'IleZaKm', sx + sw / 2, sy + sh * 0.4 + 160, { f: F.H, size: 44, align: 'center', alpha: 0.4 + 0.6 * nk });
    text(ctx, 'ILE ZA KILOMETR', sx + sw / 2, sy + sh * 0.4 + 200, { f: F.M, size: 22, color: M_, align: 'center', ls: 3 });
    pill(ctx, 'DARMOWA', sx + sw / 2, sy + sh - 80, { k: 1, color: G, size: 20 }); } });
  text(ctx, 'Makieta poglądowa', 250, 1215, { f: F.M, size: 22, color: '#4C515B', align: 'center', ls: 1 });
  ctx.restore();
  const feats = [['wrench', 'NAPRAWY I TANKOWANIA', '', T.zapisuj], ['drop', 'RZECZYWISTE SPALANIE', '', T.monitoruj], ['road', 'KOSZT KAŻDEGO KM', '', T.sprawdzaj],
    ['wallet', 'BUDŻET MIESIĘCZNY', '', T.planuj], ['bell', 'PRZYPOMNIENIA', 'PRZEGLĄD · OC · OLEJ', T.ustawiaj]];
  feats.forEach(([ic, ti, sb, ts], i) => { const k = eo(P(t, ts - 0.45, ts - 0.05)); if (k <= 0) return; const x = 455, y = 480 + i * 124;
    ctx.save(); ctx.globalAlpha *= k; ctx.translate((1 - k) * 60, 0); card(ctx, x, y, 485, 106, { r: 22 });
    ctx.beginPath(); ctx.arc(x + 54, y + 53, 30, 0, TAU); ctx.fillStyle = hexA(O, 0.12); ctx.fill(); glyph(ctx, ic, x + 54, y + 53, 36, O, 4);
    const sz = Math.min(28, 28 * 350 / tw(ctx, ti, F.H, 28)); text(ctx, ti, x + 104, y + (sb ? 50 : 63), { f: F.H, size: sz }); if (sb) kicker(ctx, sb, x + 105, y + 82, { size: 22, color: M_, ls: 2 });
    ctx.restore(); });
  const bk = P(t, T.bez - 0.4, T.bez); if (bk > 0) pill(ctx, 'BEZ ZAKŁADANIA KONTA', 697, 1150, { k: bk, color: G, size: 24, solid: true });
}
function sCta(ctx, t) {
  const k = eo(P(t, 136.6, 137.1)); ctx.save(); ctx.globalAlpha *= k; ctx.translate(0, (1 - k) * 40);
  const push = lerp(1, 1.025, eio(P(t, 137, DUR))); ctx.translate(540, 900); ctx.scale(push, push); ctx.translate(-540, -900);
  logoImg(ctx, 540, 640, 210);
  text(ctx, 'Zaobserwuj', 540, 900, { f: F.H, size: 104, align: 'center' });
  text(ctx, '@IleZaKm', 540, 1020, { f: F.H, size: 104, color: O, align: 'center' });
  const u = eio(P(t, 137.5, 138.2)), w = tw(ctx, '@IleZaKm', F.H, 104); ctx.fillStyle = O; ctx.fillRect(540 - w / 2, 1048, w * u, 6);
  text(ctx, 'Motoryzacyjne ciekawostki', 540, 1140, { f: F.IM, size: 36, color: M_, align: 'center' });
  text(ctx, 'i praktyczne porady', 540, 1188, { f: F.IM, size: 36, color: M_, align: 'center' });
  ctx.restore();
}

// =====================================================================
//  OŚ CZASU
// =====================================================================
const HOOKHEAD = {};
function init() {
  const w = Wd;
  T = { zanim: w('Zanim'), cztery: w('cztery'), zlotych_e: w('złotych', 1, true), posluchaj: w('posłuchaj'), uszkodzone: w('uszkodzone'), nawyk: w('nawyk'), skrocic: w('skrócić'),
    dziala: w('działa'), sztywna: w('sztywna'), dwumasa2: w('Dwumasa', 3), dwoch: w('dwóch'), sprezyn: w('sprężyn'), tlumia: w('tłumią'), amortyzator: w('amortyzator'),
    silnikiem: w('silnikiem'), skrzynia1: w('skrzynią'), dzieki: w('Dzięki'), pracuje: w('pracuje'), chroniona: w('chroniona'), szarpniec: w('szarpnięć'), zuzywaja: w('zużywają'),
    luz: w('luz'), metaliczny: w('metaliczny'), wibracje: w('wibracje'), szarpanie: w('szarpanie'), podczas: w('podczas'), poduszka: w('poduszka'), wtrysk: w('wtryskiwaczy'), napinacz: w('napinacz'),
    wcisn: w('wciśnięciu'), zmienia: w('zmienia'), wskazowka: w('wskazówka'), dowod: w('dowód'), najwiekszy: w('największy'), wrog: w('wróg'), piatym: w('piątym'), tysiac: w('tysiąc'),
    obrotow: w('obrotów'), wzniesienie: w('wzniesienie'), wciskasz: w('wciskasz'), podlogi: w('podłogi'), silnik3: w('Silnik'), dwumasa_p: w('dwumasa', 4), powtarzasz: w('Powtarzasz'),
    przysp: w('Przyspieszasz'), choc: w('choć'), ekonom: w('ekonomicznie'), zredukuj: w('zredukuj'), niskie: w('Niskie'), dopoki: w('dopóki'), sztywne: w('sztywne'), taniej: w('Taniej'),
    wieksze: w('Większe'), mniejszy: w('mniejszy'), obciazenie: w('obciążenie'), pozorna: w('pozorna'), zapamietaj: w('Zapamiętaj'), dwumasa_z: w('Dwumasa', 5), ale2: w('ale', 2),
    napisz: w('Napisz'), pobierz: w('pobierz'), ile: w('Ile', 2), zapisuj: w('Zapisuj'), monitoruj: w('monitoruj'), sprawdzaj: w('sprawdzaj'), planuj: w('planuj'), ustawiaj: w('ustawiaj'),
    wszystko: w('Wszystko'), bez: w('bez'), zaobserwuj: w('Zaobserwuj') };
  DUR = TIM.duration;
  const H_ = (t, k, ...l) => ({ t, k, l });
  HEAD = [H_(0, 'DIAGNOZA', [['STUKA CI', Wh]], [['DWUMASA?', O]]), H_(5.42, 'STUKOT'), H_(8.5, 'NAWYK', [['JEDEN NAWYK', Wh]], [['SKRACA ŻYWOTNOŚĆ', R_]]),
    H_(13.4, 'BUDOWA', [['JAK DZIAŁA', Wh]], [['DWUMASA?', O]]), H_(16.1, 'KLASYCZNIE', [['KOŁO ZAMACHOWE', Wh]], [['JEDNA MASA', O]]),
    H_(T.dwumasa2 - 0.5, 'DWUMASA', [['DWIE MASY', Wh]], [['+ SPRĘŻYNY', O]]), H_(25.4, 'ANALOGIA', [['DZIAŁA JAK', Wh]], [['AMORTYZATOR', O]]),
    H_(29.3, 'EFEKT', [['NAPĘD PRACUJE', Wh]], [['PŁYNNIEJ', G]]), H_(36.5, 'Z CZASEM', [['SPRĘŻYNY', Wh]], [['SIĘ ZUŻYWAJĄ', R_]]),
    H_(39.85, 'OBJAWY', [['TYPOWE', Wh], ['OBJAWY', O]]), H_(46.7, 'UWAGA'), H_(47.75, 'INNE PRZYCZYNY', [['TO NIE ZAWSZE', Wh]], [['DWUMASA', O]]),
    H_(55.3, 'TEST', [['WCIŚNIJ', Wh], ['SPRZĘGŁO', O]]), H_(62.85, 'NAWYK'), H_(65.8, 'TEN NAWYK', [['5. BIEG', Wh], ['·', M_], ['1200 OBR.', O]], [['GAZ DO PODŁOGI', R_]]),
    H_(72.8, 'DUSZENIE SILNIKA', [['POTĘŻNE', Wh]], [['PULSACJE', R_]]), H_(78.0, 'CODZIENNIE?', [['SZYBSZE', Wh]], [['ZUŻYCIE', R_]]),
    H_(83.55, 'ROZWIĄZANIE', [['ZAMIAST DUSIĆ', Wh]], [['ZREDUKUJ BIEG', G]]), H_(86.2, 'ZASADA', [['NISKIE OBROTY', Wh]], [['≠ PROBLEM', G]]),
    H_(91.0, 'JEDNOMASA?', [['SZTYWNE KOŁO', Wh]], [['ZAMIAST DWUMASY?', O]]), H_(T.taniej - 0.5, 'JEDNOMASA?', [['TANIEJ', Wh], ['≠', R_], ['LEPIEJ', Wh]]),
    H_(104.0, 'ZAPAMIĘTAJ'), H_(110.8, 'TWOJA KOLEJ', [['ILE CIĘ TO', Wh]], [['KOSZTOWAŁO?', O]]), H_(115.25, 'IleZaKm', [['WYDATKI', Wh]], [['POD KONTROLĄ', O]]),
    H_(T.pobierz - 0.5, 'APLIKACJA MOBILNA', [['POBIERZ', Wh], ['ZA DARMO', G]]), H_(T.wszystko - 0.5, 'IleZaKm', [['WSZYSTKO', Wh]], [['W JEDNYM MIEJSCU', O]]), H_(136.6, '')];
  HEAD.forEach(h => { h.l = h.l || []; });
  HOOKHEAD.B = { t: 0, k: 'DIAGNOZA', l: [] }; HOOKHEAD.C = { t: 0, k: 'NAWYK', l: [[['TEN NAWYK', Wh]], [['NISZCZY DWUMASĘ', R_]]] };
  const S_ = (a, fn, acc = O) => ({ a, fn, acc });
  SC = [S_(0, sHook), S_(5.42, sStrike, R_), S_(8.5, sHabit, R_), S_(13.4, sDrive), S_(16.1, sFly), S_(25.35, sSchem, G), S_(36.45, sWear, R_), S_(39.8, sSympt),
    S_(46.65, sUwaga), S_(47.7, sCheck), S_(55.25, sClutch), S_(62.8, sEnemy, R_), S_(65.75, sLug, R_), S_(72.75, sPulse, R_), S_(77.95, sDaily, R_), S_(83.5, sDown, G),
    S_(86.15, sLow, G), S_(90.95, sCompare), S_(103.95, sRemember), S_(110.75, sComment), S_(115.2, sApp), S_(136.6, sCta)];
  SC.forEach((s, i) => { s.b = i + 1 < SC.length ? SC[i + 1].a : DUR + 1; });
  PUNCH = [[T.cztery - 0.15, T.posluchaj - 0.3], [T.najwiekszy - 0.15, 65.5], [T.zredukuj - 0.1, 86.0], [T.zapamietaj - 0.1, T.dwumasa_z - 0.2]];
}
function punch(t) { let z = 0; for (const [a, b] of PUNCH) z = Math.max(z, eio(P(t, a, a + 0.5)) * (1 - eio(P(t, b, b + 0.6)))); return 1 + 0.06 * z; }
const TR = 0.45;
function scene(ctx, t, opt) {
  const z = punch(t);
  const run = (fn) => (g) => { g.translate(540, 820); g.scale(z, z); g.translate(-540, -820); fn(g, t, opt); };
  for (let i = 0; i < SC.length; i++) { const s = SC[i]; if (t < s.a || t >= s.b + TR) continue;
    const kin = i === 0 ? 1 : eio(P(t, s.a, s.a + TR)), kout = t >= s.b ? eio(P(t, s.b, s.b + TR)) : 0;
    layer(ctx, i % 2, run(s.fn), kin * (1 - kout), (1 - kin) * 10 + kout * 10); }
}
function renderFrame(ctx, t, opt = {}) {
  ctx.save(); ctx.drawImage(BG, 0, 0, W, H);
  scene(ctx, t, opt); header(ctx, t, opt); tracker(ctx, t);
  if (opt.captions !== false) captions(ctx, t);
  ctx.restore();
}
window.FILM = { W, H, get DUR() { return DUR; }, renderFrame, prepare: async () => {}, loadAssets: async (b) => { await loadAssets(b); init(); } };
