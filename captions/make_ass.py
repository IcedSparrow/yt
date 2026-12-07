import json, re, sys

words = json.load(open(sys.argv[1]))
OUT = sys.argv[2]

# *word* = gold serif italic accent, ~word~ = rose serif italic accent (emotional ending)
PHRASES = """let me tell you | something you | *already* know | the world ain't | all *sunshine* and | *rainbows* |
it's a very | *mean* and | *nasty* place | and i don't care | how *tough* you are | it will *beat* you |
to your *knees* | and keep you there | *permanently* | if you let it | you me | or *nobody* | is gonna hit |
as hard as *life* | but it ain't | *about* how hard | you hit | it's about how | hard you can | *get* *hit* |
and keep | moving *forward* | how much | you can *take* | and keep | moving *forward* | that's how |
*winning* is done | now if you know | what you're *worth* | now go out | and *get* what | you're *worth* |
but you gotta | be *willing* | to take the *hits* | and not pointing | *fingers* | saying you ain't |
where you wanna be | because of him | or her | or *anybody* | *cowards* do that | and that | ain't *you!* |
you're *better* | than that! | i'm always gonna | ~love~ you | no matter what | no matter | what ~happens~ |
you're my ~son~ | and you're my ~blood~"""

GOLD = "&H8ADBF7&"   # BGR of #F7DB8A
ROSE = "&HB8AAEE&"   # BGR of #EEAAB8
WHITE = "&HFFFFFF&"
SANS, SERIF = "Montserrat ExtraBold", "Playfair Display Medium"
SANS_SZ, SERIF_SZ = 90, 112

def norm(s): return re.sub(r"[^a-z']", "", s.lower().replace("’", "'"))

phrases = [p.split() for p in PHRASES.replace("\n", " ").split("|")]
flat = [t for p in phrases for t in p]
assert len(flat) == len(words), (len(flat), len(words))
for t, w in zip(flat, words):
    assert norm(t.strip("*~")) == norm(w[2]), (t, w)

def ts(t):
    t = max(t, 0); h = int(t // 3600); m = int(t % 3600 // 60); s = t % 60
    return f"{h}:{m:02d}:{s:05.2f}"

events, i = [], 0
groups = []
for p in phrases:
    groups.append((p, words[i:i + len(p)])); i += len(p)

for gi, (toks, ws) in enumerate(groups):
    start = ws[0][0] - 0.06
    nxt = groups[gi + 1][1][0][0] - 0.06 if gi + 1 < len(groups) else 1e9
    end = min(nxt, ws[-1][1] + 0.9)
    parts = []
    for tok, w in zip(toks, ws):
        rel = int((w[0] - start) * 1000)
        if tok.startswith("*") or tok.startswith("~"):
            col = GOLD if tok[0] == "*" else ROSE
            txt = tok.strip("*~")
            style = f"\\fn{SERIF}\\fs{SERIF_SZ}\\i1\\c{col}"
        else:
            txt = tok
            style = f"\\fn{SANS}\\fs{SANS_SZ}\\i0\\c{WHITE}"
        # each word: invisible, then fades + settles in exactly when spoken
        parts.append(f"{{{style}\\alpha&HFF&\\t({rel},{rel + 140},\\alpha&H00&)}}{txt}")
    body = " ".join(parts)
    fade_out = 160 if end - ws[-1][1] > 0.2 else 60
    head = f"\\an5\\pos(540,1270)\\fad(0,{fade_out})\\fscx94\\fscy94\\t(0,220,0.6,\\fscx100\\fscy100)"
    # soft drop shadow layer + crisp text layer
    shadow = body.replace("\\c&H", "\\3c&H000000&\\c&H").replace(WHITE, "&H000000&").replace(GOLD, "&H000000&").replace(ROSE, "&H000000&")
    shadow = shadow.replace("\\alpha&H00&", "\\alpha&H70&")
    events.append(f"Dialogue: 0,{ts(start)},{ts(end)},Cap,,0,0,0,,{{{head}\\blur10\\bord4}}{shadow}")
    events.append(f"Dialogue: 1,{ts(start)},{ts(end)},Cap,,0,0,0,,{{{head}\\blur0.6}}{body}")

# subtle top title + handle
title = ("Dialogue: 2,0:00:00.00,0:00:59.00,Title,,0,0,0,,"
         "{\\an8\\pos(540,150)\\fad(600,600)\\fsp3}THE SPEECH EVERY SON\\NNEEDS TO HEAR")
handle = ("Dialogue: 2,0:00:00.00,0:00:59.00,Handle,,0,0,0,,"
          "{\\an2\\pos(540,1800)\\fad(600,600)\\fsp4\\alpha&H60&}@DAILYROCKYMOTIVATION")

header = f"""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 2
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Cap,{SANS},{SANS_SZ},&H00FFFFFF,&H00FFFFFF,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,0,0,5,40,40,0,1
Style: Title,Montserrat,40,&H00FFFFFF,&H00FFFFFF,&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,0,2,8,40,40,0,1
Style: Handle,Montserrat,26,&H00FFFFFF,&H00FFFFFF,&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,0,1,2,40,40,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
open(OUT, "w").write(header + "\n".join([title, handle] + events) + "\n")
print(len(groups), "phrases")
