"""Oś czasu: słowa ze skryptu dopasowane do czasów z ASR (lektor bez cięć) + grupy napisów 2–4 słowa."""
import json, re, difflib
a = json.load(open('asr_raw.json')); asr = [w for s in a for w in s['words']]
toks = open('script.txt').read().split()
n = lambda s: re.sub(r'[^\wąćęłńóśźż]', '', s.lower())
sm = difflib.SequenceMatcher(None, [n(t) for t in toks], [n(w['w']) for w in asr], autojunk=False)
words = [None] * len(toks)
for op, i1, i2, j1, j2 in sm.get_opcodes():
    if op == 'equal':
        for k in range(i2 - i1): words[i1 + k] = {'w': toks[i1 + k], 's': asr[j1 + k]['s'], 'e': asr[j1 + k]['e']}
    else:  # rozkład czasu bloku proporcjonalnie do długości słów
        s0, e0 = asr[j1]['s'], asr[j2 - 1]['e']; L = sum(len(t) for t in toks[i1:i2]); acc = 0
        for k in range(i1, i2):
            ws = s0 + (e0 - s0) * acc / L; acc += len(toks[k]); words[k] = {'w': toks[k], 's': round(ws, 3), 'e': round(s0 + (e0 - s0) * acc / L, 3)}
weak = {'i', 'w', 'z', 'o', 'a', 'na', 'po', 'do', 'się', 'nie', 'od', 'lub', 'oraz', 'jest', 'to', 'ci', 'ty', 'jej', 'jego', 'przed', 'że', 'tego', 'moją'}
groups, cur = [], []
glue = lambda i: words[i]['w'] in ('Ile', 'Za') and i + 1 < len(words) and words[i + 1]['w'].startswith(('Za', 'Kilometr'))
for i, w in enumerate(words):
    if w['w'] == 'Ile' and cur: groups.append(cur); cur = []
    if n(w['w']) in ('i', 'oraz') and len(cur) >= 2 and not glue(i - 1): groups.append(cur); cur = []
    cur.append(i); txt = ' '.join(words[j]['w'] for j in cur); nxt = words[i + 1] if i + 1 < len(words) else None
    end = (re.search(r'[.,!?]$', w['w']) or not nxt or len(cur) >= 4 or len(txt) + 1 + len(nxt['w']) > 24 or nxt['s'] - w['e'] > 0.4)
    if glue(i): end = False
    if end and len(cur) > 1 and n(w['w']) in weak and nxt and not re.search(r'[.,!?]$', w['w']):
        cur.pop(); groups.append(cur); cur = [i]; continue
    if end: groups.append(cur); cur = []
if cur: groups.append(cur)
# pojedyncze słowo bez interpunkcji dołącz do następnej grupy, jeśli się mieści
dur = round(words[-1]['e'] + 0.4, 2)
T = {'words': words, 'groups': groups, 'duration': dur, 'voEnd': words[-1]['e']}
json.dump(T, open('timings.json', 'w'), ensure_ascii=False, indent=0)
open('timings.js', 'w').write('window.TIMINGS = ' + json.dumps(T, ensure_ascii=False) + ';\n')
print('duration', dur, 'groups', len(groups))
for g in groups: print(f"{words[g[0]]['s']:7.2f} " + ' '.join(words[j]['w'] for j in g))
