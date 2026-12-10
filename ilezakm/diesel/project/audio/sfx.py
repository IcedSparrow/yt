"""Diesel – syntezowany sound design (własny, bez licencji zewnętrznych).
Zasada z briefu: subtelnie, jeden dźwięk na animację. Wyjście: sfx.npy i music.npy (48 kHz stereo, float32)."""
import numpy as np, sys
SR = 48000; DUR = 87.55; N = int(SR * DUR)
rng = np.random.default_rng(11)

def lp(x, fc):  # 1-biegunowy dolnoprzepustowy (fc stała lub tablica) – tylko krótkie sygnały
    fc = np.broadcast_to(np.asarray(fc, float), x.shape); a = np.exp(-2 * np.pi * fc / SR); y = np.empty_like(x); s = 0.0
    for i in range(len(x)): s = (1 - a[i]) * x[i] + a[i] * s; y[i] = s
    return y
def fade(x, fi=0.01, fo=0.05):
    n = len(x); e = np.ones(n); a = min(n, int(fi * SR)); b = min(n, int(fo * SR))
    if a: e[:a] = np.linspace(0, 1, a)
    if b: e[-b:] *= np.linspace(1, 0, b)
    return x * e
def norm(x): return x / (np.max(np.abs(x)) + 1e-9)

class Bus:
    def __init__(self): self.x = np.zeros((N, 2))
    def add(self, sig, t0, db=0.0, pan=0.0):
        i = int(t0 * SR); g = 10 ** (db / 20); sig = sig[: max(0, N - i)]
        l, r = np.cos((pan + 1) * np.pi / 4), np.sin((pan + 1) * np.pi / 4)
        self.x[i:i + len(sig), 0] += sig * g * l * 1.414; self.x[i:i + len(sig), 1] += sig * g * r * 1.414

# ---------- barwy ----------
def swoosh(dur=0.5, f0=400, f1=2600):  # miękki przelot powietrza
    n = int(dur * SR); t = np.linspace(0, 1, n); fc = f0 * (f1 / f0) ** np.sin(np.pi * t * 0.5)
    x = lp(rng.normal(0, 1, n), fc) - 0.5 * lp(rng.normal(0, 1, n), fc * 0.3)
    return fade(norm(x * np.sin(np.pi * t) ** 2), 0.005, 0.05)
def tick(f=3200, dur=0.025):  # lekki tik
    n = int(dur * SR); t = np.arange(n) / SR
    return fade(np.sin(2 * np.pi * f * t) * np.exp(-t * 260) + rng.normal(0, 0.08, n) * np.exp(-t * 600), 0.0005, 0.004)
def key(dur=0.03):  # klawisz telefonu
    n = int(dur * SR); t = np.arange(n) / SR
    return fade(norm(lp(rng.normal(0, 1, n), 3500) * np.exp(-t * 300) + 0.4 * np.sin(2 * np.pi * 1900 * t) * np.exp(-t * 220)), 0.0005, 0.004)
def tap():  # kliknięcie w ekran
    n = int(0.06 * SR); t = np.arange(n) / SR
    return fade(norm(np.sin(2 * np.pi * 1200 * t) * np.exp(-t * 90) + 0.5 * np.sin(2 * np.pi * 2400 * t) * np.exp(-t * 160)), 0.0005, 0.01)
def thud(freq=48, dur=1.1, body=0.7):  # stłumione uderzenie (samozapłon)
    n = int(dur * SR); t = np.arange(n) / SR; f = freq * (1 + 1.2 * np.exp(-t * 22))
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 5.0) + body * lp(rng.normal(0, 1, n), 260) * np.exp(-t * 16) * 4
    return fade(norm(x), 0.002, 0.15)
def low_hit(freq=42, dur=1.4):
    n = int(dur * SR); t = np.arange(n) / SR; f = freq * (1 + 0.8 * np.exp(-t * 14))
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 3.2) + 0.25 * np.sin(2 * np.pi * np.cumsum(2 * f) / SR) * np.exp(-t * 6)
    return fade(norm(x), 0.002, 0.2)
def ding(f=1568, dur=0.8):
    n = int(dur * SR); t = np.arange(n) / SR
    x = (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 2.0 * t) * np.exp(-t * 4)) * np.exp(-t * 6)
    return fade(norm(x), 0.002, 0.1)
def hiss(dur, fc=1800, shape='swell'):  # syk powietrza / mgiełki
    n = int(dur * SR); t = np.linspace(0, 1, n)
    x = lp(rng.normal(0, 1, n), fc) - lp(rng.normal(0, 1, n), fc * 0.2)
    e = np.sin(np.pi * t) ** 1.5 if shape == 'swell' else np.exp(-t * 4)
    return fade(norm(x * e), 0.02, 0.1)
def rise(dur=3.4, f0=90, f1=260):  # sprężanie – narastający ton
    n = int(dur * SR); t = np.linspace(0, 1, n); f = f0 * (f1 / f0) ** (t ** 1.6)
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = np.sin(ph) + 0.3 * np.sin(2 * ph) + 0.12 * np.sin(3 * ph)
    return fade(x * t ** 1.3 * (1 - t ** 12), 0.1, 0.12)
def spark(dur=1.6):  # trzaski iskry świecy zapłonowej (hook)
    n = int(dur * SR); x = np.zeros(n)
    for k in range(int(dur * 9)):
        if k % 3 == 2: continue
        i = int(k / 9 * SR); m = int(0.012 * SR); s = rng.normal(0, 1, m) * np.exp(-np.arange(m) / SR * 500)
        x[i:i + m] += s[: n - i]
    return fade(x, 0.001, 0.05)
def diesel_idle(dur, cps=6.7):  # stłumiony rytm pracy diesla (praca ciągła)
    n = int(dur * SR); x = np.zeros(n); per = 1 / cps; k = 0
    while k * per < dur:
        i = int(k * per * SR); s = thud(60 + rng.uniform(-3, 3), 0.16, 1.0) * 0.8; x[i:i + len(s)] += s[: n - i]; k += 1
    return fade(x / (np.max(np.abs(x)) + 1e-9), 0.15, 0.4)

S = Bus()
# HOOK A: iskra → przekreślenie
S.add(spark(1.6), 0.0, -28, 0.1)
S.add(swoosh(0.45, 600, 3200), 1.45, -30)
# rysowanie modelu, tytuł, etykiety
S.add(swoosh(1.2, 250, 1800), 4.45, -32)
S.add(swoosh(0.5, 500, 2600), 5.85, -32)
for t0, p in ((6.9, -0.4), (7.3, 0.4), (7.7, -0.4), (8.1, -0.4)): S.add(tick(), t0, -32, p)
# pigułki kroków
for t0 in (9.05, 17.63, 29.07, 42.13): S.add(swoosh(0.4, 700, 3000), t0, -33); S.add(tick(2600), t0 + 0.25, -31)
# SSANIE
S.add(tick(), 12.48, -31, -0.4)
S.add(hiss(3.9, 1400), 11.6, -37, -0.3)
S.add(swoosh(0.5, 400, 2000), 15.75, -34)           # kamera do wtryskiwacza
S.add(tick(3600), 16.48, -31, 0.3)                  # przekreślenie kropli
S.add(swoosh(0.5, 2000, 400), 17.3, -34)
# SPRĘŻANIE
S.add(rise(3.5), 21.4, -33)
S.add(swoosh(0.45, 500, 2400), 22.85, -34)          # karta
S.add(low_hit(70, 0.6), 25.0, -36)                  # „dwudziestokrotnie”
S.add(rise(0.55, 300, 900), 27.0, -33)              # licznik temperatury
S.add(low_hit(64, 0.6), 27.62, -37)                 # „pięćset”
# PRACA
S.add(swoosh(0.6, 400, 2200), 29.3, -34)
S.add(tick(), 31.74, -31, -0.3)
S.add(hiss(1.4, 3200, 'decay'), 32.88, -35)         # mgiełka
S.add(thud(46, 1.3), 36.16, -27)                    # SAMOZAPŁON – stłumione uderzenie
S.add(tick(2400), 37.68, -32, -0.3)
S.add(swoosh(0.5, 300, 1600), 39.5, -34)
S.add(swoosh(0.9, 300, 1400), 40.44, -33)           # obrót wału
# WYDECH
S.add(tick(), 44.52, -31, 0.4)
S.add(hiss(1.3, 900), 46.2, -35, 0.4)
S.add(swoosh(0.45, 500, 2400), 47.45, -34)          # karta pętli
S.add(tick(2800), 49.85, -31)
S.add(diesel_idle(1.9), 49.85, -34)                 # praca ciągła
S.add(swoosh(0.5, 400, 2000), 51.3, -34)
# ŚWIECE ŻAROWE
S.add(swoosh(0.5, 500, 2600), 52.85, -32)
S.add(tick(3600), 53.5, -32, 0.5)
S.add(rise(0.9, 120, 220), 55.94, -34)              # rozgrzewanie
S.add(swoosh(0.5, 2000, 500), 57.05, -34)
S.add(diesel_idle(2.0), 57.4, -35)
# PODSUMOWANIE
for t0 in (59.62, 60.82, 62.14): S.add(tick(2600), t0, -30)
S.add(swoosh(0.5, 2200, 400), 63.4, -33)
# KOMENTARZ: pisanie, kasowanie, wysłanie
for i in range(6): S.add(key(), 64.42 + i * 0.43 / 6, -31)
for i in range(6): S.add(key(), 65.0 + i * 0.12 / 6, -34)
for i in range(7): S.add(key(), 65.12 + i * 0.30 / 7, -31)
S.add(tap(), 66.7, -27)
# APLIKACJA
S.add(swoosh(0.8, 300, 3000), 67.5, -31); S.add(ding(2093, 0.7), 68.1, -36)
S.add(swoosh(0.6, 400, 2400), 70.6, -32)
for t0 in (72.7, 74.08, 76.22, 77.28): S.add(tap(), t0, -30)
for t0 in (78.15, 79.2, 80.1): S.add(ding(1760, 0.5), t0, -37)
S.add(swoosh(0.5, 2000, 500), 81.1, -33)
S.add(low_hit(42, 1.6), 81.46, -28)                 # „Zaobserwuj” – niskie uderzenie
S.add(tap(), 81.95, -27)

# ---------- MUZYKA: oryginalny, cichy podkład (synteza addytywna) ----------
t = np.arange(N) / SR
BPM = 96; bar = 60 / BPM * 4
prog = [(38, 45, 50, 53), (34, 41, 46, 50), (41, 48, 53, 57), (36, 43, 48, 55)]  # Dm – Bb – F – C (MIDI)
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
pad = np.zeros(N)
nb = int(DUR / bar) + 2
for b in range(nb):
    ch = prog[(b // 2) % 4]; a0 = b * bar; i0 = int(a0 * SR); i1 = min(N, int((a0 + bar + 0.6) * SR))
    if i0 >= N: break
    tt = t[i0:i1] - a0
    env = np.minimum(1, tt / 0.9) * np.where(tt > bar, np.exp(-(tt - bar) / 0.25), 1)
    seg = np.zeros(i1 - i0)
    for m in ch:
        f = hz(m + 12)
        for h, amp in ((1, 1), (2, 0.28), (3, 0.1)):
            seg += amp * np.sin(2 * np.pi * f * h * tt + h * 0.7 + m) * (1 + 0.003 * np.sin(2 * np.pi * 0.3 * tt))
    pad[i0:i1] += seg * env
pad = pad / np.max(np.abs(pad))
# puls: miękkie ósemki basu (filtrowanie = mało harmonicznych)
pulse = np.zeros(N); step = 60 / BPM / 2
for k in range(int(DUR / step)):
    a0 = k * step; i0 = int(a0 * SR); m = prog[(int(a0 / bar) // 2) % 4][0]; n = int(0.22 * SR)
    tt = np.arange(min(n, N - i0)) / SR; f = hz(m)
    pulse[i0:i0 + len(tt)] += (np.sin(2 * np.pi * f * tt) + 0.2 * np.sin(4 * np.pi * f * tt)) * np.exp(-tt * 14) * (1 if k % 2 == 0 else 0.6)
pulse /= np.max(np.abs(pulse))
# dynamika: cisza w hooku, wejście z modelem, przygaszenie przy samozapłonie, jaśniej w części o aplikacji
lvl = np.interp(t, [0, 3.9, 4.6, 35.9, 36.2, 37.4, 63.5, 67.4, 68.2, 86.2, DUR], [0, 0, 1, 1, 0.35, 1, 1, 0.9, 1.15, 1.15, 0])
pls = np.interp(t, [0, 9.0, 10.0, 35.9, 36.2, 37.4, 67.4, 68.2, 86.2, DUR], [0, 0, 1, 1, 0, 1, 1, 1.2, 1.2, 0])
mus = pad * lvl * 0.7 + pulse * pls * 0.45
music = np.stack([mus * 0.95, mus * 1.0], 1)
music[:, 1] = np.roll(music[:, 1], int(0.012 * SR))  # lekka szerokość stereo

out = sys.argv[1] if len(sys.argv) > 1 else 'sfx.npy'
np.save(out, S.x.astype(np.float32)); np.save(out.replace('sfx', 'music'), music.astype(np.float32))
print('sfx peak dBFS', 20 * np.log10(np.max(np.abs(S.x)) + 1e-12))
