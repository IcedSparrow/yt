"""Pięć poglądowych dźwięków usterek – synteza (bez sampli, bez licencji zewnętrznych).
To przykłady poglądowe, nie wzorce diagnostyczne.
Wyjście: faults/0N_*.wav (48 kHz mono) + waves.js (próbki 4 kHz do rysowania fali na ekranie)."""
import numpy as np, wave, json, os, sys
SR = 48000
rng = np.random.default_rng(5)
out_dir = sys.argv[1] if len(sys.argv) > 1 else 'faults'
os.makedirs(out_dir, exist_ok=True)

def t_(d): return np.arange(int(d * SR)) / SR
def band(x, lo, hi):  # filtr pasmowy w dziedzinie FFT
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    m = np.clip((f - lo) / (lo * 0.25 + 1), 0, 1) * np.clip((hi - f) / (hi * 0.25 + 1), 0, 1)
    return np.fft.irfft(X * m, len(x))
def noise(d): return rng.normal(0, 1, int(d * SR))
def norm(x, p=0.9): return x / (np.max(np.abs(x)) + 1e-9) * p
def fade(x, a=0.01, b=0.08):
    e = np.ones(len(x)); na, nb = int(a * SR), int(b * SR)
    e[:na] = np.linspace(0, 1, na); e[-nb:] *= np.linspace(1, 0, nb); return x * e
def tone(f, d, ph0=0.0):  # f: tablica lub stała
    f = np.broadcast_to(np.asarray(f, float), (int(d * SR),)); return np.sin(2 * np.pi * np.cumsum(f) / SR + ph0)
def road(d, speed=1.0):  # szum opon / drogi
    return band(noise(d), 60, 900) * 0.5 * speed + band(noise(d), 900, 3000) * 0.08 * speed

# 01 – metaliczny pisk przy hamowaniu: wskaźnik zużycia trze o tarczę, koło zwalnia
def brake(d=1.6):
    t = t_(d); wheel = np.interp(t, [0, d], [7.5, 3.0])                 # obr./s koła maleje
    ph = 2 * np.pi * np.cumsum(wheel) / SR
    contact = 0.55 + 0.45 * np.sin(ph) ** 2                              # docisk zmienia się z obrotem
    f = 3650 + 120 * np.sin(2 * np.pi * 5.3 * t) + 60 * rng.normal(0, 1, len(t)).cumsum() / SR * 30
    sq = tone(f, d) + 0.35 * tone(2 * f, d, 1.0) + 0.12 * tone(3.02 * f, d, 2.0)
    scrape = band(noise(d), 2500, 9000) * 0.25
    x = (sq * 0.8 + scrape) * contact * np.interp(t, [0, 0.06, d - 0.3, d], [0, 1, 0.8, 0])
    x += road(d, 0.5) * np.interp(t, [0, d], [1, 0.3])
    return fade(norm(x))

# 02 – buczenie łożyska: narasta z prędkością, „falowanie” z obrotem koła
def bearing(d=2.2):
    t = t_(d); v = np.interp(t, [0, d], [40, 120])                        # km/h
    wheel = v / 3.6 / 1.95                                                # obr./s (obwód ~1,95 m)
    f0 = wheel * 9.3                                                       # przejście kulek (BPFO ~ 9,3 × obr.)
    hum = tone(f0 * 2.0, d) + 0.6 * tone(f0 * 4.0, d, 1) + 0.3 * tone(f0 * 6.0, d, 2)
    growl = band(noise(d), 80, 420) * 1.6
    wob = 0.65 + 0.35 * np.sin(2 * np.pi * np.cumsum(wheel) / SR)          # „wau-wau” z obrotem koła
    x = (hum * 0.7 + growl) * wob * np.interp(t, [0, d], [0.35, 1.0]) + road(d, 0.9) * 0.6
    return fade(norm(x), 0.05, 0.12)

# 03 – cykanie przegubu: klik przy każdym przeskoku kulki, przyspiesza przy ruszaniu
def cv(d=1.8):
    t = t_(d); rate = np.interp(t, [0, d], [3.2, 7.5])                    # klików/s
    clicks = np.zeros(len(t)); k = 0.0; i = 0
    nxt = 0.08
    while nxt < d - 0.05:
        n0 = int(nxt * SR); L = int(0.05 * SR); tt = np.arange(L) / SR
        c = (np.sin(2 * np.pi * 2900 * tt) * 0.8 + np.sin(2 * np.pi * 4700 * tt) * 0.4) * np.exp(-tt * 140)
        c += band(rng.normal(0, 1, L), 1500, 7000) * np.exp(-tt * 300) * 0.6 + np.sin(2 * np.pi * 180 * tt) * np.exp(-tt * 60) * 0.5
        clicks[n0:n0 + L] += c[: len(clicks) - n0] * rng.uniform(0.8, 1.0)
        nxt += 1 / np.interp(nxt, [0, d], [3.2, 7.5])
    idle = band(noise(d), 30, 200) * 0.25 + tone(28, d) * 0.15
    return fade(norm(clicks + idle))

# 04 – pisk paska osprzętu (stick-slip), zimny silnik na wolnych obrotach
def belt(d=1.6):
    t = t_(d)
    f = 2350 + 260 * np.sin(2 * np.pi * 2.1 * t) + 90 * np.sin(2 * np.pi * 13 * t)
    saw = sum((1 / k) * tone(k * f, d, k) for k in range(1, 6))
    slip = 0.55 + 0.45 * np.clip(np.sin(2 * np.pi * 6.5 * t) + rng.normal(0, 0.15, len(t)), -1, 1)
    eng = band(noise(d), 25, 220) * 0.5 + tone(13.3, d) * 0.2 + tone(26.6, d) * 0.15
    x = saw * 0.55 * slip * np.interp(t, [0, 0.05, d - 0.25, d], [0, 1, 1, 0]) + eng
    return fade(norm(x))

# 05 – syk: para / płyn uciekający pod ciśnieniem
def hiss(d=1.7):
    t = t_(d)
    h = band(noise(d), 2200, 11000) + 0.4 * band(noise(d), 600, 2200)
    env = np.interp(t, [0, 0.03, 0.3, d - 0.4, d], [0, 1, 0.8, 0.7, 0]) * (0.85 + 0.15 * np.sin(2 * np.pi * 1.7 * t))
    return fade(norm(h * env), 0.005, 0.2)

F = [('01_pisk_hamulcow', brake()), ('02_buczenie_lozyska', bearing()), ('03_cykanie_przegubu', cv()),
     ('04_pisk_paska', belt()), ('05_syk_ukladu_chlodzenia', hiss())]
waves = {}
for name, x in F:
    with wave.open(os.path.join(out_dir, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
    ds = x.reshape(-1, 12).mean(1) if len(x) % 12 == 0 else x[: len(x) // 12 * 12].reshape(-1, 12).mean(1)
    pk = np.abs(x[: len(x) // 12 * 12]).reshape(-1, 12).max(1) * np.sign(ds + 1e-9)
    waves[name[:2]] = [round(float(v), 3) for v in pk]
np.save(os.path.join(out_dir, 'faults.npy'), np.array([x for _, x in F], dtype=object), allow_pickle=True)
open(sys.argv[2] if len(sys.argv) > 2 else 'waves.js', 'w').write('window.WAVES = ' + json.dumps({'sr': 4000, **waves}) + ';\n')
print('ok', [(n, round(len(x) / SR, 2)) for n, x in F])
