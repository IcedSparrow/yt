"""Key visual previews for "Love Is Reciprocal" (stage 4).

Renders illustrative stills and a 4 s animatic of hook C (philosophical).
Everything here is drawn: no photographs, no real people.

Usage:  python3 tools/render_previews.py            (from the repo root)
Output: previews/*.png, previews/hook_C_animatic.mp4
"""
import math
import os
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "previews")
FONTS = os.path.join(ROOT, "assets", "fonts")
os.makedirs(OUT, exist_ok=True)

W, H = 1080, 1920
SS = 2  # supersampling for the illustration
FPS = 25

OBSIDIAN = (11, 11, 13)
CHARCOAL = (28, 28, 32)
IVORY = (245, 241, 232)
GOLD = (198, 164, 106)


# ---------------------------------------------------------------- fonts
def font(name, size, weight):
    f = ImageFont.truetype(os.path.join(FONTS, name), size)
    f.set_variation_by_name(weight)
    return f


def serif(size, weight="SemiBold"):
    return font("CormorantGaramond-VF.ttf", size, weight)


def sans(size, weight="SemiBold"):
    return font("Inter-VF.ttf", size, weight)


# ---------------------------------------------------------------- illustration
def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def backdrop(w, h, glow=1.0):
    """Charcoal wall with a warm pool of light, darker floor."""
    img = Image.new("RGB", (w, h), OBSIDIAN)
    px = img.load()
    horizon = int(h * 0.66)
    cx, cy = w / 2, h * 0.52
    warm = (92, 76, 54)
    for y in range(h):
        for x in range(0, w):
            dx = (x - cx) / (w * 0.55)
            dy = (y - cy) / (h * 0.30)
            r = math.sqrt(dx * dx + dy * dy)
            g = max(0.0, 1 - r) ** 1.8 * glow
            base = CHARCOAL if y < horizon else lerp(CHARCOAL, OBSIDIAN, 0.55)
            px[x, y] = lerp(base, warm, g)
    # soft floor line
    d = ImageDraw.Draw(img)
    d.line([(0, horizon), (w, horizon)], fill=lerp(CHARCOAL, warm, 0.25), width=max(1, w // 900))
    return img, horizon


def chair(draw, x0, floor, u, facing=1, fill=(6, 6, 7)):
    """Side-profile dining chair. x0 = rear post at the floor; facing=+1 seat to the right."""
    s = facing

    def P(dx, dy):
        return (x0 + s * dx * u, floor - dy * u)

    post = 0.034
    # rear post, slightly raked back
    draw.polygon([P(0, 0), P(post, 0), P(post - 0.03, 1.0), P(-0.03, 1.0)], fill=fill)
    # top rail curve (a few segments)
    pts = []
    for i in range(9):
        t = i / 8
        pts.append(P(-0.03 + t * 0.07, 1.0 + 0.012 * math.sin(t * math.pi)))
    for i in range(8, -1, -1):
        t = i / 8
        pts.append(P(-0.03 + t * 0.07, 0.975 + 0.012 * math.sin(t * math.pi)))
    draw.polygon(pts, fill=fill)
    # back splat
    draw.polygon([P(0.008, 0.52), P(0.03, 0.52), P(0.012, 0.93), P(-0.012, 0.93)], fill=fill)
    # seat
    draw.polygon([P(-0.005, 0.47), P(0.46, 0.47), P(0.46, 0.43), P(-0.005, 0.43)], fill=fill)
    # front leg, slight taper
    draw.polygon([P(0.42, 0.43), P(0.452, 0.43), P(0.446, 0), P(0.424, 0)], fill=fill)
    # stretcher
    draw.polygon([P(0.02, 0.15), P(0.43, 0.15), P(0.43, 0.135), P(0.02, 0.135)], fill=fill)


def two_chairs(glow=1.0, gap=0.30):
    w, h = W * SS, H * SS
    img, horizon = backdrop(w // 4, h // 4, glow)  # draw gradient at low res
    img = img.resize((w, h), Image.BICUBIC).filter(ImageFilter.GaussianBlur(6))
    horizon = int(h * 0.66)
    u = w * 0.36
    # contact shadows
    sh = Image.new("L", (w, h), 0)
    sd = ImageDraw.Draw(sh)
    for cx in (w / 2 - gap * u - 0.22 * u, w / 2 + gap * u + 0.22 * u):
        sd.ellipse([cx - 0.34 * u, horizon - 0.035 * u, cx + 0.34 * u, horizon + 0.035 * u], fill=150)
    sh = sh.filter(ImageFilter.GaussianBlur(int(0.03 * u)))
    img = Image.composite(Image.new("RGB", (w, h), OBSIDIAN), img, sh)
    d = ImageDraw.Draw(img)
    # Two chairs facing each other: rear posts on the outside, seats toward the centre.
    chair(d, w / 2 - gap * u - 0.46 * u, horizon, u, facing=1)
    chair(d, w / 2 + gap * u + 0.46 * u, horizon, u, facing=-1)
    img = vignette(img, 0.55)
    return img.resize((W, H), Image.LANCZOS)


def vignette(img, strength):
    w, h = img.size
    m = Image.new("L", (w // 8, h // 8), 0)
    px = m.load()
    for y in range(h // 8):
        for x in range(w // 8):
            dx = (x / (w / 8) - 0.5) * 2
            dy = (y / (h / 8) - 0.5) * 2
            px[x, y] = int(255 * min(1, max(0, (math.sqrt(dx * dx * 1.2 + dy * dy * 0.8) - 0.55) / 0.9)) * strength)
    m = m.resize((w, h), Image.BICUBIC)
    return Image.composite(Image.new("RGB", (w, h), OBSIDIAN), img, m)


# ---------------------------------------------------------------- typography
def tracked_width(text, f, track):
    return sum(f.getlength(c) for c in text) + track * (len(text) - 1)


def draw_tracked(d, xy_center, text, f, fill, track=0.0, anchor_y="ms"):
    x = xy_center[0] - tracked_width(text, f, track) / 2
    for c in text:
        d.text((x, xy_center[1]), c, font=f, fill=fill, anchor="l" + anchor_y[1])
        x += f.getlength(c) + track


def text_layer(lines, alpha=1.0, shadow=True):
    """lines: list of (y, [(text, colour)], font, tracking). Returns an RGBA layer."""
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d, ds = ImageDraw.Draw(layer), ImageDraw.Draw(sh)
    for y, runs, f, track in lines:
        full = "".join(t for t, _ in runs)
        x = W / 2 - tracked_width(full, f, track) / 2
        for t, col in runs:
            for c in t:
                d.text((x, y), c, font=f, fill=col + (255,), anchor="ls")
                ds.text((x, y + 3), c, font=f, fill=(0, 0, 0, 170), anchor="ls")
                x += f.getlength(c) + track
    if shadow:
        sh = sh.filter(ImageFilter.GaussianBlur(10))
        layer = Image.alpha_composite(sh, layer)
    if alpha < 1:
        a = layer.getchannel("A").point(lambda v: int(v * alpha))
        layer.putalpha(a)
    return layer


def comp(base, *layers):
    out = base.convert("RGBA")
    for l in layers:
        out = Image.alpha_composite(out, l)
    return out.convert("RGB")


CAP_Y = int(H * 0.715)  # caption baseline: above the bottom 20% UI zone


def caption(lines, alpha=1.0):
    f = sans(54, "SemiBold")
    return text_layer([(CAP_Y + i * 70, runs, f, 0.5) for i, runs in enumerate(lines)], alpha)


def statement(lines, size=118, y0=None, alpha=1.0, track=6.0):
    f = serif(size, "SemiBold")
    lh = int(size * 1.05)
    y0 = y0 or int(H * 0.47 - (len(lines) - 1) * lh / 2)
    return text_layer([(y0 + i * lh, runs, f, track) for i, runs in enumerate(lines)], alpha)


def gold_rule(y, width=120, alpha=1.0):
    l = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(l).line([(W / 2 - width / 2, y), (W / 2 + width / 2, y)], fill=GOLD + (int(255 * alpha),), width=2)
    return l


def safe_zone_overlay():
    l = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(l)
    d.rectangle([0, int(H * 0.80), W, H], fill=(200, 40, 40, 70))
    d.rectangle([W - 150, int(H * 0.45), W, int(H * 0.80)], fill=(200, 40, 40, 70))
    f = sans(28, "Medium")
    d.text((24, int(H * 0.80) + 20), "PLATFORM UI: bottom 20%", font=f, fill=(255, 220, 220, 220))
    d.text((W - 140, int(H * 0.45) + 14), "UI", font=f, fill=(255, 220, 220, 220))
    return l


def label(text):
    l = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(l).text((32, 40), text, font=sans(26, "Medium"), fill=IVORY + (150,))
    return l


# ---------------------------------------------------------------- stills
def ease(t):
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)


HOOK_LINE = [[("What you give", IVORY)], [("is what you build.", IVORY)]]
TITLE = [[("LOVE IS", IVORY)], [("RECIPROCAL.", GOLD)]]
TITLE_Y = int(H * 0.27)  # sits above the chair backs
RULE_Y = TITLE_Y + 180


def stills(chairs, chairs_dim):
    frames = {
        "K1_hook_C_open": comp(chairs, statement(HOOK_LINE, size=92, y0=int(H * 0.27), track=1.0)),
        "K2_hook_C_title": comp(chairs_dim, statement(TITLE, size=128, y0=TITLE_Y), gold_rule(RULE_Y)),
        "K3_caption_style": comp(chairs, caption([[("It's found in the", IVORY)], [("little things.", GOLD)]])),
        "K4_reciprocity_title": comp(
            Image.new("RGB", (W, H), OBSIDIAN),
            statement([[("RECIPROCITY", GOLD)]], size=124, track=10.0),
            gold_rule(int(H * 0.47) + 70, 80),
            caption([[("That is what", IVORY)], [("reciprocity looks like.", IVORY)]]),
        ),
        "K5_end_card": comp(chairs_dim, statement([[("IT IS", IVORY)], [("RECIPROCAL.", GOLD)]], size=128, y0=TITLE_Y), gold_rule(RULE_Y)),
    }
    for k, im in frames.items():
        im.save(os.path.join(OUT, k + ".png"), optimize=True)
    comp(frames["K3_caption_style"], safe_zone_overlay()).save(os.path.join(OUT, "K3b_caption_safe_zones.png"))
    # contact sheet
    names = list(frames)
    tw, th = W // 4, H // 4
    sheet = Image.new("RGB", (tw * len(names) + 20 * (len(names) + 1), th + 90), OBSIDIAN)
    sd = ImageDraw.Draw(sheet)
    for i, n in enumerate(names):
        x = 20 + i * (tw + 20)
        sheet.paste(frames[n].resize((tw, th), Image.LANCZOS), (x, 20))
        sd.text((x, th + 36), n, font=sans(20, "Medium"), fill=IVORY)
    sheet.save(os.path.join(OUT, "contact_sheet.png"))
    return frames


# ---------------------------------------------------------------- hook C animatic (4.0 s)
def animatic(chairs_big):
    """Push-in 3 % over 4 s. Text events never overlap (one element moves at a time)."""
    path = os.path.join(OUT, "hook_C_animatic.mp4")
    cmd = ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}",
           "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-preset", "slow", "-crf", "16",
           "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
           "-movflags", "+faststart", path]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    bw, bh = chairs_big.size
    n = int(4.0 * FPS)
    line_cache, title_cache = {}, {}
    for i in range(n):
        t = i / FPS
        z = 1 + 0.03 * ease(t / 4.0)
        cw, ch = bw / z, bh / z
        x0, y0 = (bw - cw) / 2, (bh - ch) / 2 + (bh - ch) * 0.1
        frame = chairs_big.crop((int(x0), int(y0), int(x0 + cw), int(y0 + ch))).resize((W, H), Image.BILINEAR)
        dim = 0.45 * ease((t - 1.9) / 0.8)  # 1.9-2.7 s: picture dims under the title
        if dim > 0:
            frame = Image.blend(frame, Image.new("RGB", (W, H), OBSIDIAN), dim)
        a1 = ease((t - 0.15) / 0.45) * (1 - ease((t - 1.45) / 0.4))  # 0.15-0.6 in, 1.45-1.85 out
        a2 = ease((t - 2.55) / 0.5)  # 2.55-3.05 in, holds to 4.0
        layers = []
        if a1 > 0.005:
            k = round(a1, 2)
            if k not in line_cache:
                line_cache[k] = statement(HOOK_LINE, size=92, y0=int(H * 0.27), alpha=k, track=1.0)
            layers.append(line_cache[k])
        if a2 > 0.005:
            k = round(a2, 2)
            if k not in title_cache:
                title_cache[k] = (statement(TITLE, size=128, y0=TITLE_Y, alpha=k), gold_rule(RULE_Y, alpha=k))
            layers.extend(title_cache[k])
        p.stdin.write(comp(frame, *layers).tobytes())
    p.stdin.close()
    if p.wait() != 0:
        sys.exit("ffmpeg failed")


if __name__ == "__main__":
    chairs = two_chairs()
    chairs_dim = Image.blend(chairs, Image.new("RGB", (W, H), OBSIDIAN), 0.45)
    stills(chairs, chairs_dim)
    big = two_chairs().resize((int(W * 1.25), int(H * 1.25)), Image.LANCZOS)  # headroom for the push-in
    animatic(big)
    print("done:", sorted(os.listdir(OUT)))
