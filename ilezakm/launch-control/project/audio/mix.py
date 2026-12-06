"""Miks: lektor (bez dodatkowej obróbki barwy) + SFX z duckingiem → wzmocnienie do -14 LUFS + limiter true-peak (4x oversampling)."""
import numpy as np, subprocess, sys, json, os
SR = 48000; DUR = 88.85; N = int(SR * DUR)
vo_path, sfx_path, outdir = sys.argv[1], sys.argv[2], sys.argv[3]
vo = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', vo_path, '-f', 'f32le', '-ac', '1', '-ar', str(SR),
                                   '-af', 'aresample=resampler=soxr', '-'], capture_output=True).stdout, np.float32).astype(float)
vo = np.pad(vo, (0, max(0, N - len(vo))))[:N]
sfx = np.load(sfx_path).astype(float)[:N] * 10 ** (6 / 20)  # SFX ~12–20 dB pod lektorem
# obwiednia lektora → ducking SFX o ~7 dB w trakcie mowy
w = int(0.05 * SR); rms = np.sqrt(np.convolve(vo ** 2, np.ones(w) / w, 'same'))
act = (rms > 10 ** (-42 / 20)).astype(float)
k = int(0.12 * SR); act = np.convolve(act, np.ones(k) / k, 'same')
duck = 1 - 0.55 * np.clip(act, 0, 1)
gain_vo = 10 ** (9 / 20)  # lektor jest na -23 LUFS; SFX zaprojektowane względem -14
full = np.stack([vo * gain_vo] * 2, 1) + sfx * duck[:, None]
vonly = np.stack([vo * gain_vo] * 2, 1)
def write(x, name):
    raw = os.path.join(outdir, name + '_raw.wav'); fin = os.path.join(outdir, name + '.wav')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f64le', '-ar', str(SR), '-ac', '2', '-i', '-', '-c:a', 'pcm_f32le', raw], input=x.astype(np.float64).tobytes())
    m = subprocess.run(['ffmpeg', '-i', raw, '-af', 'loudnorm=I=-14:TP=-1.5:LRA=11:print_format=json', '-f', 'null', '-'], capture_output=True, text=True).stderr
    j = json.loads(m[m.rindex('{'):m.rindex('}') + 1])
    g = -14.0 - float(j['input_i']) + 1.0  # +1 dB kompensuje redukcję limitera (zmierzone)
    af = f"volume={g:.2f}dB,aresample=192000,alimiter=limit=0.81:attack=2:release=80:level=disabled:asc=1,aresample=48000:resampler=soxr"
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', raw, '-af', af, '-ar', '48000', '-c:a', 'pcm_s24le', fin])
    os.remove(raw); print(name, 'measured', j['input_i'], j['input_tp'])
write(full, 'mix_full'); write(vonly, 'mix_voice_only')
