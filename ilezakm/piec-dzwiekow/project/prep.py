"""Przygotowanie osi czasu: słowa lektora (pisownia ze scenariusza) → czasy filmu z 5 przerwami na dźwięki usterek.
Wyjście: timings.json / timings.js (+ cięcia lektora dla audio/build_vo.py)."""
import json, re
GAP = 1.0
a = json.load(open('asr_raw.json')); asr = [w for s in a for w in s['words']]
toks = open('script.txt').read().split()
words = []
for t in toks:
    if t == '–': words[-1]['w'] += ' –'; continue
    words.append({'w': t})
assert len(words) == len(asr)
for w, x in zip(words, asr): w['s'], w['e'] = round(x['s'], 3), round(x['e'], 3)
# przerwy po zdaniach otwierających usterki
after = ['hamowania.', 'zakrętach.', 'kołach.', 'silniku.', 'para.']
cuts = []
for i, w in enumerate(words):
    if w['w'] in after: cuts.append(round((w['e'] + words[i + 1]['s']) / 2, 3))
assert len(cuts) == 5, cuts
def film(t): return round(t + GAP * sum(1 for c in cuts if t > c), 3)
for w in words: w['vs'], w['ve'] = w['s'], w['e']; w['s'], w['e'] = film(w['s']), film(w['e'])
gaps = [[film(c - 1e-6), film(c - 1e-6) + GAP] for c in cuts]   # okna dźwięku usterki (czas filmu)
# grupy napisów: max 3 słowa / ~18 znaków, łamanie po interpunkcji, słaby wyraz przechodzi dalej
weak = {'i', 'w', 'z', 'o', 'a', 'na', 'po', 'do', 'się', 'nie', 'aż', 'lub', 'albo', 'oraz', 'dla', 'pod', 'ten', 'jego', 'moją'}
groups, cur = [], []
for i, w in enumerate(words):
    cur.append(i)
    txt = ' '.join(words[j]['w'] for j in cur)
    nxt = words[i + 1] if i + 1 < len(words) else None
    end = (re.search(r'[.,!?–]$', w['w']) or not nxt or len(cur) >= 3 or len(txt) + 1 + len(nxt["w"]) > 20
           or (nxt and nxt['s'] - w['e'] > 0.45))
    if end and len(cur) > 1 and re.sub(r'\W', '', w['w'].lower()) in weak and nxt and not re.search(r'[.,!?]$', w['w']):
        cur.pop(); groups.append(cur); cur = [i]; continue
    if end: groups.append(cur); cur = []
if cur: groups.append(cur)
dur = round(words[-1]['e'] + 0.4, 2)
T = {'words': words, 'groups': groups, 'cuts_vo': cuts, 'gap': GAP, 'gaps': gaps, 'duration': dur, 'voEnd': words[-1]['e']}
json.dump(T, open('timings.json', 'w'), ensure_ascii=False, indent=0)
open('timings.js', 'w').write('window.TIMINGS = ' + json.dumps(T, ensure_ascii=False) + ';\n')
print('duration', dur, 'gaps', gaps, 'groups', len(groups))
for g in groups[:60]: print(f"{words[g[0]]['s']:6.2f} " + ' '.join(words[j]['w'] for j in g))
