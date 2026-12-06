"""Syntezowany sound design (własny, bez licencji zewnętrznych). Wyjście: sfx.wav 48 kHz stereo."""
import numpy as np, json, sys, wave
SR = 48000; DUR = 88.85; N = int(SR * DUR)
rng = np.random.default_rng(7)
out = np.zeros((N, 2))

def add(sig, t0, gain_db=0.0, pan=0.0):
    i = int(t0 * SR); g = 10 ** (gain_db / 20)
    sig = sig[: max(0, N - i)]
    l, r = np.cos((pan + 1) * np.pi / 4), np.sin((pan + 1) * np.pi / 4)
    out[i:i + len(sig), 0] += sig * g * l * 1.414; out[i:i + len(sig), 1] += sig * g * r * 1.414

def lp(x, fc):  # 1-biegunowy dolnoprzepustowy (fc może być tablicą)
    fc = np.broadcast_to(np.asarray(fc, float), x.shape); a = np.exp(-2 * np.pi * fc / SR); y = np.empty_like(x); s = 0.0
    for i in range(len(x)): s = (1 - a[i]) * x[i] + a[i] * s; y[i] = s
    return y
def env(n, a=0.005, r=0.2, shape=3.0):
    t = np.arange(n) / SR; e = np.minimum(1, t / max(a, 1e-4)) * np.exp(-np.maximum(0, t - a) / r * shape / 3)
    return e
def fade(x, fi=0.01, fo=0.05):
    n = len(x); e = np.ones(n); a = int(fi * SR); b = int(fo * SR)
    if a: e[:a] = np.linspace(0, 1, a)
    if b: e[-b:] *= np.linspace(1, 0, b)
    return x * e

def engine(dur, rpm_fn, limiter=False):
    n = int(dur * SR); t = np.arange(n) / SR; rpm = rpm_fn(t)
    f0 = rpm / 60 * 2  # 4 cylindry: 2 zapłony na obrót
    ph = 2 * np.pi * np.cumsum(f0) / SR
    sig = sum((1 / k ** 1.1) * np.sin(k * ph + rng.uniform(0, 6)) for k in range(1, 9))
    sig += 0.5 * np.sin(0.5 * ph)  # pół-rząd = charakter
    sig += lp(rng.normal(0, 1, n), 900) * 0.6 * (rpm / 6000)
    if limiter:  # odbijanie od ogranicznika (launch control)
        sig *= 0.75 + 0.25 * np.sign(np.sin(2 * np.pi * 9 * t + 0.4 * np.sin(2 * np.pi * 1.3 * t)))
    sig = lp(sig, 2400)
    return sig / (np.max(np.abs(sig)) + 1e-9)
def whoosh(dur=0.6, f0=300, f1=3000, rev=False):
    n = int(dur * SR); t = np.linspace(0, 1, n); fc = f0 * (f1 / f0) ** (t if not rev else 1 - t)
    x = lp(rng.normal(0, 1, n), fc) - lp(rng.normal(0, 1, n), fc * 0.25) * 0.3
    e = np.sin(np.pi * t) ** 2; return fade(x * e / (np.max(np.abs(x * e)) + 1e-9))
def click(freq=2600, dur=0.03):
    n = int(dur * SR); t = np.arange(n) / SR
    return fade(np.sin(2 * np.pi * freq * t) * np.exp(-t * 180) + rng.normal(0, 0.15, n) * np.exp(-t * 400), 0.0005, 0.005)
def hit(freq=52, dur=0.9):
    n = int(dur * SR); t = np.arange(n) / SR; f = freq * (1 + 1.4 * np.exp(-t * 18))
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 4.5) + lp(rng.normal(0, 1, n), 400) * np.exp(-t * 30) * 0.6
    return fade(x / np.max(np.abs(x)), 0.001, 0.1)
def ding(f=1318.5, dur=0.9):
    n = int(dur * SR); t = np.arange(n) / SR
    x = (np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 1.5 * t) + 0.2 * np.sin(2 * np.pi * f * 2.01 * t)) * np.exp(-t * 5)
    return fade(x / np.max(np.abs(x)), 0.002, 0.1)
def riser(dur=0.6):
    n = int(dur * SR); t = np.linspace(0, 1, n)
    x = lp(rng.normal(0, 1, n), 400 + 5000 * t ** 2) * t ** 2 + 0.3 * np.sin(2 * np.pi * np.cumsum(200 + 800 * t ** 2) / SR) * t
    return fade(x / np.max(np.abs(x)), 0.01, 0.02)
def tone_rise(dur=2.4):
    n = int(dur * SR); t = np.linspace(0, 1, n); f = 70 + 50 * t
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) + 0.4 * np.sin(2 * np.pi * np.cumsum(f * 2.0) / SR)
    return fade(x * t * (1 - t ** 8), 0.05, 0.3)

# --- HOOK: obroty trzymane przez launch control, potem start ---
hold = engine(2.25, lambda t: 4000 + 60 * np.sin(t * 40), limiter=True)
add(fade(hold, 0.004, 0.08), 0.0, -17)
launch = engine(2.9, lambda t: np.interp(t, [0, 0.33, 2.2, 2.9], [3100, 3100, 6300, 6500]))
launch = fade(launch * np.interp(np.arange(len(launch)) / SR, [0, 0.05, 1.6, 2.9], [0.6, 1, 0.8, 0]), 0.005, 0.3)
add(launch, 2.12, -16)
# rachunek
for i in range(18): add(click(1800 + rng.uniform(-200, 200), 0.02), 4.98 + i * 0.035, -30)
add(hit(70, 0.5), 5.68, -20)
add(whoosh(0.5, 2000, 300), 7.25, -30)
for i in range(10): add(click(3200, 0.02), 9.98 + i * 0.1, -31, pan=-0.6 + i * 0.13)
add(whoosh(0.9, 200, 2500), 11.5, -28)
# launch control w środkowej części
rev2 = engine(2.7, lambda t: np.interp(t, [0, 0.5, 2.7], [1000, 4000, 4000]), limiter=False)
add(fade(rev2, 0.05, 0.2), 18.7, -32)
add(whoosh(0.55, 300, 5000), 21.8, -24)
add(fade(engine(1.6, lambda t: np.interp(t, [0, 0.2, 1.6], [3200, 3300, 6000])), 0.004, 0.5), 21.9, -27)
add(hit(48, 1.0), 23.22, -18)
for t0 in (25.66, 27.16, 29.66): add(click(900, 0.06), t0, -26)
add(whoosh(0.6, 2500, 300), 31.7, -30)
add(hit(60, 0.6), 34.04, -24)
add(click(700, 0.08), 35.46, -26)
add(riser(0.55), 36.33, -26); add(hit(55, 0.7), 36.88, -22)
add(whoosh(0.5, 400, 3000), 37.95, -30)
k = 0
while 40.14 + k / 2.6 < 42.3: add(click(2400, 0.02), 40.14 + k / 2.6, -32); k += 1
for i in range(8): add(click(3800, 0.015), 43.3 + i * 0.2, -34)
add(ding(1568, 0.8), 44.9, -30)
add(whoosh(0.7, 300, 2600), 45.6, -30)
add(click(1500, 0.04), 47.04, -28); add(click(1700, 0.04), 47.70, -28)
add(ding(1318.5, 0.8), 49.5, -29)
add(whoosh(0.5, 300, 2600), 50.2, -31)
add(tone_rise(2.4), 57.1, -30)
add(hit(62, 0.5), 61.18, -28); add(hit(46, 1.1), 64.32, -18)
add(whoosh(1.1, 200, 4000), 66.0, -26)
add(whoosh(0.7, 400, 5000), 69.8, -28); add(ding(2093, 0.6) * 0.5, 70.6, -34)
for t0 in (73.40, 74.56, 75.84, 77.14, 78.58): add(click(2000, 0.03), t0, -29)
for t0 in (79.76, 80.54, 81.28): add(click(3000, 0.02), t0, -32)
add(whoosh(0.6, 400, 3000), 82.1, -30); add(click(1600, 0.05), 83.1, -25)

np.save(sys.argv[1] if len(sys.argv) > 1 else 'sfx.npy', out.astype(np.float32))
print('peak dBFS', 20 * np.log10(np.max(np.abs(out)) + 1e-12))
