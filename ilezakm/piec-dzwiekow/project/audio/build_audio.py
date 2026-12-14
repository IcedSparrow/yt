"""5 dźwięków – kompletny tor audio (własna synteza, bez zewnętrznych licencji).
1) lektor: wstawia 1,0 s ciszy w miejscach cięć (timings.json → cuts_vo), fade 10 ms na każdym cięciu,
2) dźwięki usterek (audio/faults/*.wav) w lukach + krótkie wtrącenia w hooku i scenie z radiem,
3) subtelny sound design (whoosh / klik / niskie uderzenie) na kluczowych animacjach,
4) nowoczesny, techniczny podkład muzyczny ~112 BPM z duckingiem pod lektorem i pod dźwiękami usterek,
5) miks → −14 LUFS, limiter true-peak (oversampling 4×).
Wyjścia (outdir): mix_full.wav (wszystko), mix_nomusic.wav (lektor+usterki+SFX), mix_voice_only.wav,
vo_gapped.wav, faults_bus.wav.
Użycie: python3 audio/build_audio.py <lektor.mp3> <outdir>"""
import numpy as np, subprocess, sys, json, os
HERE = os.path.dirname(os.path.abspath(__file__))
T = json.load(open(os.path.join(HERE, '..', 'timings.json')))
SR = 48000; DUR = T['duration']; N = int(round(SR * DUR))
vo_path, outdir = sys.argv[1], sys.argv[2]; os.makedirs(outdir, exist_ok=True)
rng = np.random.default_rng(5)

def W(text, nth=0, key='s'):
    hits = [w for w in T['words'] if w['w'].lower().strip('.,!?–— ').startswith(text.lower())]
    return hits[nth][key]

# ---------- 1. lektor z lukami ----------
vo = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', vo_path, '-f', 'f32le', '-ac', '1', '-ar', str(SR),
                                   '-af', 'aresample=resampler=soxr', '-'], capture_output=True).stdout, np.float32).astype(float)
f10 = int(0.010 * SR); parts = []; prev = 0
for c in T['cuts_vo'] + [None]:
    seg = vo[prev:(int(round(c * SR)) if c is not None else len(vo))].copy()
    seg[:f10] *= np.linspace(0, 1, f10); seg[-f10:] *= np.linspace(1, 0, f10)
    parts.append(seg)
    if c is not None: parts.append(np.zeros(int(round(T['gap'] * SR)))); prev = int(round(c * SR))
vo = np.concatenate(parts); vo = np.pad(vo, (0, max(0, N - len(vo))))[:N]

# ---------- narzędzia ----------
def band(x, lo, hi):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR); X[(f < lo) | (f > hi)] = 0; return np.fft.irfft(X, len(x))
def fade(x, fi=0.005, fo=0.05):
    n = len(x); e = np.ones(n); a = min(n, int(fi * SR)); b = min(n, int(fo * SR))
    if a: e[:a] = np.linspace(0, 1, a)
    if b: e[-b:] *= np.linspace(1, 0, b)
    return x * e
def norm(x): return x / (np.max(np.abs(x)) + 1e-9)
class Bus:
    def __init__(self): self.x = np.zeros((N, 2))
    def add(self, sig, t0, db=0.0, pan=0.0):
        if sig.ndim == 1: l, r = np.cos((pan + 1) * np.pi / 4) * 1.414, np.sin((pan + 1) * np.pi / 4) * 1.414; sig = np.stack([sig * l, sig * r], 1)
        i = int(round(t0 * SR)); j = max(0, -i); i = max(0, i); sig = sig[j: j + max(0, N - i)]
        self.x[i:i + len(sig)] += sig * 10 ** (db / 20)

def whoosh(dur=0.45, lo=300, hi=5000, rev=False):
    n = int(dur * SR); t = np.linspace(0, 1, n); x = band(rng.normal(0, 1, n), lo, hi)
    e = (t ** 1.6 if not rev else (1 - t) ** 1.6) * np.sin(np.pi * t) ** 0.6
    # pseudo-sweep: miks pasma niskiego i wysokiego zależnie od czasu
    lowp = band(rng.normal(0, 1, n), lo, lo * 3); x = x * (t if not rev else 1 - t) + lowp * (1 - t if not rev else t)
    return fade(norm(x * e), 0.004, 0.04)
def click(f=2600, dur=0.03):
    n = int(dur * SR); t = np.arange(n) / SR
    return fade(norm(np.sin(2 * np.pi * f * t) * np.exp(-t * 320) + band(rng.normal(0, 1, n), 2000, 9000) * 0.3 * np.exp(-t * 700)), 0.0004, 0.004)
def low_hit(freq=44, dur=1.3):
    n = int(dur * SR); t = np.arange(n) / SR; fr = freq * (1 + 0.9 * np.exp(-t * 16))
    x = np.sin(2 * np.pi * np.cumsum(fr) / SR) * np.exp(-t * 3.4) + 0.2 * band(rng.normal(0, 1, n), 60, 500) * np.exp(-t * 18)
    return fade(norm(x), 0.002, 0.2)
def tick_soft(f=1800): return click(f, 0.02) * 0.7
def ding(f=1318, dur=0.7):
    n = int(dur * SR); t = np.arange(n) / SR
    return fade(norm((np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * 2 * f * t) * np.exp(-t * 5)) * np.exp(-t * 7)), 0.002, 0.1)
def riser(dur=1.0):
    n = int(dur * SR); t = np.linspace(0, 1, n); x = band(rng.normal(0, 1, n), 1500, 9000) * t ** 2.5
    ph = 2 * np.pi * np.cumsum(220 * 2 ** (t * 1.5)) / SR
    return fade(norm(x + 0.25 * np.sin(ph) * t ** 2), 0.05, 0.02)

# ---------- 2. dźwięki usterek ----------
FW = np.load(os.path.join(HERE, 'faults', 'faults.npy'), allow_pickle=True)  # kolejność 01..05
F = {f'0{i + 1}': norm(np.asarray(v, float)) for i, v in enumerate(FW)}
LVL = {'01': -5.4, '02': 0.8, '03': 2.4, '04': -4.6, '05': -1.0}  # wyrównanie odczuwalnej głośności (pomiar LUFS w faults.py)
FAULT_T = {k: g[0] - 0.08 for k, g in zip(['01', '02', '03', '04', '05'], T['gaps'])}
faults = Bus()
for k, t0 in FAULT_T.items(): faults.add(fade(F[k], 0.02, 0.25), t0, LVL[k])
# hook: krótkie wtrącenia pięciu dźwięków pod pięcioma hotspotami (cicho, pod lektorem)
for i, k in enumerate(['01', '02', '03', '04', '05']):
    s = F[k][int(0.25 * SR): int(0.25 * SR) + int(0.34 * SR)]
    faults.add(fade(s, 0.01, 0.12), 1.15 + i * 0.42, LVL[k] - 9, pan=[-.5, .5, -.3, .3, 0][i])
# radio: dźwięk usterki nie znika pod głośniejszą muzyką
R0 = W('pamiętaj'); R1 = W('samochodu', 1) + 0.6
rad = np.tile(F['02'], 3)[: int((R1 - R0) * SR)]
faults.add(fade(rad, 0.3, 0.4), R0, LVL['02'] - 6)

# ---------- 3. sound design ----------
sfx = Bus()
for t, s, db in [  # (czas, sygnał, dB) – jeden akcent na animację
    (0.00, low_hit(40, 1.6), -4),
    (W('zapisz') - 0.02, click(2200), -10), (W('zapisz') + 0.18, tick_soft(3100), -14),
    (W('piąty') - 0.25, whoosh(0.35), -14), (W('tysięcy') - 0.05, low_hit(46, 1.1), -8),
    (W('pierwszy') - 0.3, whoosh(0.42), -12), (W('pierwszy') + 0.05, click(1900), -14),
    (W('może') - 0.25, whoosh(0.35, 400, 6000), -15), (W('klocki') - 0.02, click(2500), -15),
    (W('zignorujesz') - 0.28, whoosh(0.4), -14), (W('tarcze') - 0.02, low_hit(52, 0.9), -11),
    (W('drugi') - 0.3, whoosh(0.42), -12), (W('drugi') + 0.05, click(1900), -14),
    (W('zakrętach') - 0.05, tick_soft(2200), -16),
    (W('to', 1) - 0.25, whoosh(0.4, 250, 4000), -14), (W('łożyska') - 0.02, click(2400), -15),
    (W('trzeci') - 0.3, whoosh(0.42), -12), (W('trzeci') + 0.05, click(1900), -14),
    (W('prawdopodobnie') - 0.25, whoosh(0.4, 250, 4000), -14), (W('przegub') - 0.02, click(2400), -15),
    (W('holowaniem') - 0.05, low_hit(48, 1.0), -10),
    (W('czwarty') - 0.3, whoosh(0.42), -12), (W('czwarty') + 0.05, click(1900), -14),
    (W('zimnym') - 0.02, tick_soft(2600), -16),
    (W('winowajcą') - 0.25, whoosh(0.4, 250, 4000), -14), (W('pasek') - 0.02, click(2400), -15),
    (W('napinacz') - 0.02, click(2100), -15),
    (W('piąty', 1) - 0.3, whoosh(0.42), -12), (W('piąty', 1) + 0.05, click(1900), -14),
    (W('syk') - 0.02, tick_soft(2600), -17), (W('słodki') - 0.02, tick_soft(2600), -17), (W('para') - 0.02, tick_soft(2600), -17),
    (W('wyciek') - 0.25, whoosh(0.4, 250, 4000), -14),
    (W('jeśli') + 0.1, riser(1.1), -20),
    (W('bezpiecznie') - 0.03, click(1700), -12), (W('wyłącz') - 0.03, click(1700), -12), (W('nie', 2) - 0.03, click(1500), -11),
    (W('przegrzanie') - 0.28, whoosh(0.4), -13), (W('kosztownym') - 0.05, low_hit(42, 1.3), -8),
    (W('pamiętaj') - 0.3, whoosh(0.45), -13),
    (W('nie', 3) - 0.05, low_hit(50, 0.8), -12),
    (W('a') - 0.35, whoosh(0.5, 200, 5000), -12),
    (W('pobierz') - 0.03, ding(1318), -17),
    (W('zapisuj') - 0.03, click(2000), -16), (W('monitoruj') - 0.03, click(2000), -16), (W('kontroluj') - 0.03, click(2000), -16),
    (W('planuj') - 0.03, click(2000), -16), (W('ustawiaj') - 0.03, click(2000), -16), (W('przeglądzie') - 0.03, tick_soft(2600), -18),
    (W('oc') - 0.03, tick_soft(2600), -18), (W('oleju') - 0.03, tick_soft(2600), -18),
    (W('zaobserwuj') - 0.35, whoosh(0.5, 200, 5000), -12), (W('zaobserwuj') + 0.05, ding(1568, 0.9), -16),
]:
    sfx.add(s, t, db)
# klik pokrętła radia (rosnąca głośność)
for i in range(7): sfx.add(click(3400, 0.015), R0 + 0.55 + i * 0.16, -20 + i * 0.8)

# ---------- 4. muzyka (techniczny puls, A-moll, 112 BPM) ----------
bpm = 112; beat = 60 / bpm; t = np.arange(N) / SR
def env_at(times, decay, length):
    e = np.zeros(N)
    for s in times:
        i = int(s * SR); n = min(int(length * SR), N - i)
        if n > 0: e[i:i + n] = np.maximum(e[i:i + n], np.exp(-np.arange(n) / SR * decay))
    return e
M0 = 0.0; END = DUR
beats = np.arange(M0, END, beat); eighths = np.arange(M0, END, beat / 2); sixteen = np.arange(M0, END, beat / 4)
prog = [45, 41, 48, 43]  # A, F, C, G (MIDI, bas)
def midi(m): return 440 * 2 ** ((m - 69) / 12)
bar = 4 * beat; bass_f = np.array([midi(prog[int(x // bar) % 4] - 12) for x in t])
ph = 2 * np.pi * np.cumsum(bass_f) / SR
bass = (np.sin(ph) + 0.25 * np.sin(2 * ph)) * env_at(eighths, 7, 0.4)
kick_e = env_at(beats, 9, 0.5); kick = np.sin(2 * np.pi * np.cumsum(48 * (1 + 2.5 * np.exp(-((t - (t // beat) * beat)) * 30))) / SR) * kick_e
hat = band(rng.normal(0, 1, N), 7000, 15000) * env_at(sixteen[1::2], 60, 0.06) * 0.35
chord = {45: [57, 60, 64, 69], 41: [53, 57, 60, 65], 48: [55, 60, 64, 67], 43: [55, 59, 62, 67]}
pad = np.zeros(N)
for b0 in np.arange(M0, END, bar):
    i0 = int(b0 * SR); i1 = min(N, int((b0 + bar) * SR)); tt = np.arange(i1 - i0) / SR
    root = prog[int(b0 // bar) % 4]
    for m in chord[root]:
        f = midi(m); pad[i0:i1] += (np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * f * 1.003 * tt)) * np.minimum(1, tt / 0.4) * np.minimum(1, (bar - tt) / 0.3)
pad = band(pad, 80, 2500) * 0.12
arp = np.zeros(N)
for k, s in enumerate(sixteen):
    root = prog[int(s // bar) % 4]; m = chord[root][[0, 2, 1, 3, 2, 1][k % 6]] + 12
    i = int(s * SR); n = min(int(0.12 * SR), N - i); tt = np.arange(n) / SR
    arp[i:i + n] += np.sign(np.sin(2 * np.pi * midi(m) * tt)) * np.exp(-tt * 28)
arp = band(arp, 300, 4000) * 0.06
# aranż: intro lżejsze, sekcje usterek pełne, aplikacja jaśniej, koniec wycisza
sec = np.interp(t, [0, 10.4, 10.6, 69.8, 70.4, 85.6, 86, DUR - 1.2, DUR], [0.75, 0.75, 1, 1, 0.9, 0.9, 0.8, 0.8, 0])
music = (0.55 * kick + 0.45 * bass + hat + pad + arp) * sec
music = np.stack([music + 0.15 * np.roll(arp, int(0.012 * SR)), music + 0.15 * np.roll(arp, int(0.019 * SR))], 1)
# radio: muzyka „z radia” rośnie (pasmo 300–3500 Hz), dźwięk usterki zostaje
rmask = np.interp(t, [R0 - 0.2, R0 + 0.4, R1 - 0.6, R1], [0, 1, 1, 0])
radio = band((0.6 * kick + 0.5 * bass + pad * 2 + arp * 3) * np.interp(t, [R0 + 0.5, R0 + 1.7], [0.3, 1.0]), 300, 3500) * rmask
music[:, 0] = music[:, 0] * (1 - 0.6 * rmask) + radio; music[:, 1] = music[:, 1] * (1 - 0.6 * rmask) + radio

# ---------- 5. miks ----------
w = int(0.05 * SR); rms = np.sqrt(np.convolve(vo ** 2, np.ones(w) / w, 'same'))
act = np.clip(np.convolve((rms > 10 ** (-42 / 20)).astype(float), np.ones(int(0.15 * SR)) / int(0.15 * SR), 'same'), 0, 1)
fr = np.sqrt(np.mean(faults.x ** 2, 1)); fact = np.clip(np.convolve((fr > 1e-3).astype(float), np.ones(int(0.1 * SR)) / int(0.1 * SR), 'same'), 0, 1)
vo_rms = np.sqrt(np.mean(vo[act > 0.5] ** 2))
music *= vo_rms * 10 ** (-14 / 20) / (np.sqrt(np.mean(music[int(12 * SR):int(60 * SR)] ** 2)) + 1e-12)
V = np.stack([vo, vo], 1) * 10 ** (9 / 20); g = 10 ** (9 / 20)
FB = faults.x * vo_rms * g * (1 - 0.6 * act)[:, None] * 2.4      # usterki: pełne w luce, -8 dB pod głosem
SB = sfx.x * vo_rms * g * 6 * (1 - 0.45 * act)[:, None]
MB = music * g * (1 - 0.5 * act)[:, None] * (1 - 0.7 * fact * (1 - rmask))[:, None]  # muzyka schodzi pod usterki
def write(x, name):
    raw = os.path.join(outdir, name + '_raw.wav'); fin = os.path.join(outdir, name + '.wav')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f64le', '-ar', str(SR), '-ac', '2', '-i', '-', '-c:a', 'pcm_f32le', raw], input=x.astype(np.float64).tobytes())
    m = subprocess.run(['ffmpeg', '-i', raw, '-af', 'loudnorm=I=-14:TP=-1.5:LRA=11:print_format=json', '-f', 'null', '-'], capture_output=True, text=True).stderr
    j = json.loads(m[m.rindex('{'):m.rindex('}') + 1]); gg = -14.0 - float(j['input_i']) + 1.0
    af = f"volume={gg:.2f}dB,aresample=192000,alimiter=limit=0.81:attack=2:release=80:level=disabled:asc=1,aresample=48000:resampler=soxr"
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', raw, '-af', af, '-ar', '48000', '-c:a', 'pcm_s24le', fin]); os.remove(raw)
    print(name, 'in', j['input_i'], j['input_tp'])
write(V + FB + SB + MB, 'mix_full'); write(V + FB + SB, 'mix_nomusic'); write(V, 'mix_voice_only')
subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f64le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'pcm_s24le', os.path.join(outdir, 'vo_gapped.wav')], input=vo.tobytes())
json.dump({'faults': FAULT_T, 'radio': [R0, R1]}, open(os.path.join(outdir, 'audio_cues.json'), 'w'))
