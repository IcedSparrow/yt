"""Stuka Ci dwumasa? – tor audio (własna synteza, bez zewnętrznych licencji).
1) lektor bez zmian: tylko wzmocnienie do −14 LUFS i fade 10 ms na początku/końcu (głos nie jest cięty),
2) minimalistyczny podkład tech/ambient (~90 BPM, A-moll), cicho pod głosem, z duckingiem,
3) wersja 2: subtelne SFX – miękki swoosh na zmianie sceny, tick przy odsłonach, klik przy „tapnięciach”,
   delikatny metaliczny stuk przy słowie „stukot”, niski „hit” na „Zaobserwuj”.
Wyjścia: mix_final.wav (lektor+muzyka), mix_sfx.wav (lektor+muzyka+SFX), mix_nomusic_sfx.wav, mix_voice_only.wav
Użycie: python3 audio/build_audio.py <lektor.mp3> <outdir>"""
import numpy as np, subprocess, sys, json, os
HERE = os.path.dirname(os.path.abspath(__file__))
T = json.load(open(os.path.join(HERE, '..', 'timings.json')))
SR = 48000; DUR = T['duration']; N = int(round(SR * DUR))
vo_path, outdir = sys.argv[1], sys.argv[2]; os.makedirs(outdir, exist_ok=True)
rng = np.random.default_rng(7)
def W(text, nth=0, key='s'):
    hits = [w for w in T['words'] if w['w'].lower().strip('.,!?') == text.lower()]
    return hits[nth][key]

# ---------- 1. lektor ----------
vo = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', vo_path, '-f', 'f32le', '-ac', '1', '-ar', str(SR), '-af', 'aresample=resampler=soxr', '-'],
                                  capture_output=True).stdout, np.float32).astype(float)
f10 = int(0.010 * SR); vo[:f10] *= np.linspace(0, 1, f10); vo[-f10:] *= np.linspace(1, 0, f10)
vo = np.pad(vo, (0, max(0, N - len(vo))))[:N]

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
        l, r = np.cos((pan + 1) * np.pi / 4) * 1.414, np.sin((pan + 1) * np.pi / 4) * 1.414; sig = np.stack([sig * l, sig * r], 1)
        i = int(round(t0 * SR)); j = max(0, -i); i = max(0, i); sig = sig[j: j + max(0, N - i)]
        self.x[i:i + len(sig)] += sig * 10 ** (db / 20)
def swoosh(dur=0.5):
    n = int(dur * SR); t = np.linspace(0, 1, n); x = band(rng.normal(0, 1, n), 400, 4200)
    return fade(norm(x * np.sin(np.pi * t) ** 2), 0.01, 0.08)
def tick(f=2100, dur=0.025):
    n = int(dur * SR); t = np.arange(n) / SR
    return fade(norm(np.sin(2 * np.pi * f * t) * np.exp(-t * 300) + band(rng.normal(0, 1, n), 2500, 9000) * 0.15 * np.exp(-t * 800)), 0.0004, 0.004)
def click(): return norm(np.concatenate([tick(1400, 0.03), np.zeros(int(0.012 * SR)), tick(2600, 0.02) * 0.5]))
def knock(f0=420, dur=0.35):
    n = int(dur * SR); t = np.arange(n) / SR; x = np.zeros(n)
    for k, (m, d) in enumerate([(1, 22), (2.76, 30), (5.4, 45), (8.9, 60)]): x += np.sin(2 * np.pi * f0 * m * t + k) * np.exp(-t * d) / (k + 1)
    x += band(rng.normal(0, 1, n), 800, 6000) * np.exp(-t * 200) * 0.6
    return fade(norm(x), 0.0005, 0.05)
def low_hit(freq=46, dur=1.4):
    n = int(dur * SR); t = np.arange(n) / SR; fr = freq * (1 + 0.8 * np.exp(-t * 16))
    return fade(norm(np.sin(2 * np.pi * np.cumsum(fr) / SR) * np.exp(-t * 3.2)), 0.002, 0.25)

# ---------- 2. muzyka: minimal tech / ambient ----------
bpm = 90; beat = 60 / bpm; bar = 4 * beat; t = np.arange(N) / SR
def midi(m): return 440 * 2 ** ((m - 69) / 12)
def env_at(times, decay, length):
    e = np.zeros(N)
    for s in times:
        i = int(s * SR); n = min(int(length * SR), N - i)
        if n > 0: e[i:i + n] = np.maximum(e[i:i + n], np.exp(-np.arange(n) / SR * decay))
    return e
prog = [45, 41, 48, 43]; chord = {45: [57, 60, 64, 69], 41: [53, 57, 60, 65], 48: [55, 60, 64, 67], 43: [55, 59, 62, 67]}
pad = np.zeros(N)
for b0 in np.arange(0, DUR, bar):
    i0 = int(b0 * SR); i1 = min(N, int((b0 + bar) * SR)); tt = np.arange(i1 - i0) / SR; root = prog[int(b0 // bar) % 4]
    for m in chord[root]:
        f = midi(m); pad[i0:i1] += (np.sin(2 * np.pi * f * tt) + 0.4 * np.sin(2 * np.pi * f * 1.004 * tt + 1)) * np.minimum(1, tt / 0.9) * np.minimum(1, (bar - tt) / 0.9)
pad = band(pad, 90, 1800) * 0.16
bass_f = np.array([midi(prog[int(x // bar) % 4] - 24) for x in t[::SR // 100]]); bass_f = np.repeat(bass_f, SR // 100)[:N]
bass = np.sin(2 * np.pi * np.cumsum(bass_f) / SR) * env_at(np.arange(0, DUR, beat), 2.5, beat) * 0.5
pulse = band(rng.normal(0, 1, N), 6000, 14000) * env_at(np.arange(beat / 2, DUR, beat), 70, 0.05) * 0.18
kick = np.sin(2 * np.pi * np.cumsum(52 * (1 + 1.6 * np.exp(-((t % bar)) * 28))) / SR) * env_at(np.arange(0, DUR, bar / 2), 10, 0.4) * 0.5
sec = np.interp(t, [0, 5, 5.5, 62.8, 63.6, 66.0, 66.4, 136.6, 137.2, DUR - 1.0, DUR], [0.6, 0.6, 0.9, 0.9, 0.35, 0.35, 1.0, 1.0, 0.85, 0.85, 0])
music = (pad + bass + pulse + kick) * sec
music = np.stack([music + 0.1 * np.roll(pad, int(0.015 * SR)), music + 0.1 * np.roll(pad, int(0.023 * SR))], 1)

# ---------- 3. SFX (wersja 2) ----------
sfx = Bus(); cues = []
def C(kind, at, db, pan=0.0):
    sig = {'swoosh': swoosh, 'tick': tick, 'click': click, 'knock': knock, 'hit': low_hit}[kind]()
    sfx.add(sig, at, db, pan); cues.append([round(at, 2), kind])
for a in [5.42, 8.5, 13.4, 16.1, 25.35, 36.45, 39.8, 46.65, 47.7, 55.25, 62.8, 65.75, 72.75, 77.95, 83.5, 86.15, 90.95, 103.95, 110.75, 115.2, 136.6]:
    C('swoosh', a - 0.05, -10)
C('knock', W('stukot') + 0.05, -6); C('knock', W('stukot', 1) + 0.05, -6, 0.15)
C('tick', W('zanim') - 0.1, -8)
for w in ['luz', 'metaliczny', 'wibracje', 'szarpanie']: C('tick', W(w) - 0.35, -9)
for w in ['poduszka', 'wtryskiwaczy', 'napinacz']: C('click', W(w) - 0.1, -9)
C('click', W('wciśnięciu') - 0.1, -7); C('tick', W('wskazówka') - 0.3, -9); C('tick', W('dowód') - 0.3, -9)
C('tick', W('piątym') - 0.3, -9); C('tick', W('wzniesienie') - 0.3, -10); C('click', W('zredukuj') - 0.1, -7)
for w in ['większe', 'mniejszy', 'obciążenie']: C('tick', W(w) - 0.3, -9)
C('tick', W('zapamiętaj') - 0.3, -8); C('click', W('napisz') + 1.6, -9)
for w in ['zapisuj', 'monitoruj', 'sprawdzaj', 'planuj', 'ustawiaj']: C('tick', W(w) - 0.35, -10)
C('tick', W('bez') - 0.3, -8); C('hit', W('zaobserwuj') - 0.02, -6)

# ---------- 4. miks ----------
w = int(0.05 * SR); rms = np.sqrt(np.convolve(vo ** 2, np.ones(w) / w, 'same'))
act = np.clip(np.convolve((rms > 10 ** (-45 / 20)).astype(float), np.ones(int(0.2 * SR)) / int(0.2 * SR), 'same'), 0, 1)
vo_rms = np.sqrt(np.mean(vo[act > 0.5] ** 2))
music *= vo_rms * 10 ** (-15 / 20) / (np.sqrt(np.mean(music[int(10 * SR):int(60 * SR)] ** 2)) + 1e-12)   # cicho pod głosem
V = np.stack([vo, vo], 1)
MB = music * (1 - 0.45 * act)[:, None]
SB = sfx.x * vo_rms * 3.8 * (1 - 0.35 * act)[:, None]
def write(x, name):
    raw = os.path.join(outdir, name + '_raw.wav'); fin = os.path.join(outdir, name + '.wav')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f64le', '-ar', str(SR), '-ac', '2', '-i', '-', '-c:a', 'pcm_f32le', raw], input=x.astype(np.float64).tobytes())
    m = subprocess.run(['ffmpeg', '-i', raw, '-af', 'loudnorm=I=-14:TP=-1.5:LRA=11:print_format=json', '-f', 'null', '-'], capture_output=True, text=True).stderr
    j = json.loads(m[m.rindex('{'):m.rindex('}') + 1]); gg = -14.0 - float(j['input_i']) + 0.9
    af = f"volume={gg:.2f}dB,aresample=192000,alimiter=limit=0.84:attack=1:release=60:level=disabled:asc=1,aresample=48000:resampler=soxr"
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', raw, '-af', af, '-ar', '48000', '-c:a', 'pcm_s24le', fin]); os.remove(raw)
    print(name, 'in', j['input_i'], 'gain', round(gg, 2))
write(V + MB, 'mix_final'); write(V + MB + SB, 'mix_sfx'); write(V + SB, 'mix_nomusic_sfx'); write(V, 'mix_voice_only')
json.dump(cues, open(os.path.join(outdir, 'sfx_cues.json'), 'w'))
print('sfx cues', len(cues))
