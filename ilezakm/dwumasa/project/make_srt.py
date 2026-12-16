"""Plik SRT z grup napisów (te same co na ekranie)."""
import json, sys
T = json.load(open('timings.json')); ws, gs = T['words'], T['groups']
def tc(x): h = int(x // 3600); m = int(x % 3600 // 60); s = x % 60; return f"{h:02d}:{m:02d}:{int(s):02d},{int(round((s - int(s)) * 1000)):03d}".replace(',1000', ',999')
out = []
for i, g in enumerate(gs):
    a = ws[g[0]]['s']; b = ws[g[-1]]['e']
    nxt = ws[gs[i + 1][0]]['s'] if i + 1 < len(gs) else b + 0.5
    b = min(nxt - 0.02, b + 0.35)
    out.append(f"{i + 1}\n{tc(a)} --> {tc(b)}\n{' '.join(ws[j]['w'].replace(' –', '') for j in g)}\n")
open(sys.argv[1], 'w', encoding='utf-8').write('\n'.join(out)); print(len(out), 'cues')
