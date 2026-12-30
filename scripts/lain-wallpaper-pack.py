#!/usr/bin/env python3
"""Generate a coordinated Serial Experiments Lain / Wired wallpaper pack.

Every wallpaper shares the same Lain Wired palette, monospace typography,
CRT scanlines and glitch language so automatic rotation keeps one environment.
"""
import math
import os
import random
from PIL import Image, ImageDraw, ImageFont, ImageFilter

OUT = os.path.expanduser("~/Pictures/Wallpapers/lain-pack")
os.makedirs(OUT, exist_ok=True)

BG = (3, 7, 5)
INK = (142, 240, 168)      # phosphor green
DIM = (56, 118, 76)
PINK = (210, 115, 138)    # NAVI accent
BEIGE = (193, 180, 146)
SIZES = [(1920, 1080), (1600, 900)]

THEMES = [
    ("HELLO NAVI", "NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED.", "rings"),
    ("WHO IS THE USER?", "PRESENT DAY, PRESENT TIME", "triangle"),
    ("THE WIRED", "LAYER:07 // CONNECTED", "waves"),
    ("NAVI OS", "USER ID: DEVILMAN  //  ONLINE", "terminal"),
    ("CONNECTED", "EVERYONE IS CONNECTED", "circuit"),
    ("WHO AM I?", "MEMORY CHECK // REAL PARENTS", "split"),
    ("PRESENT DAY", "PRESENT TIME", "sphere"),
    ("LAYER:00", "SIGNAL OF LONELINESS", "scope"),
    ("NO MATTER WHERE", "EVERYONE'S CONNECTED", "matrix"),
    ("HELLO, NAVI", "I GOT AN E-MAIL", "rings"),
    ("THE WIRED IS EVERYWHERE", "DO I HAVE MAIL?", "waves"),
    ("GOOD NIGHT, NAVI", "I'LL ALWAYS BE HERE", "triangle"),
]


def _fallback_font(bold=False):
    home = os.path.expanduser("~")
    cands = []
    if bold:
        cands.append(os.path.join(home, ".local/share/fonts/lain/Silkscreen-Bold.ttf"))
    cands += [os.path.join(home, ".local/share/fonts/lain/DepartureMono-Regular.otf"),
              "/usr/share/fonts/TTF/DejaVuSansMono-Bold.ttf" if bold else "/usr/share/fonts/TTF/DejaVuSansMono.ttf",
              "/usr/share/fonts/dejavu/DejaVuSansMono-Bold.ttf" if bold else "/usr/share/fonts/dejavu/DejaVuSansMono.ttf"]
    for p in cands:
        if os.path.exists(p):
            return p
    try:
        import subprocess
        out = subprocess.run(["fc-match", "-f", "%{file}", "monospace:style=Bold" if bold else "monospace:style=Regular"],
                             capture_output=True, text=True, timeout=10).stdout.strip()
        if out and os.path.exists(out):
            return out
    except Exception:
        pass
    return ""


def font(size, bold=False):
    path = _fallback_font(bold)
    if path:
        return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def base(w, h, seed):
    rnd = random.Random(seed)
    img = Image.new("RGB", (w, h), BG)
    d = ImageDraw.Draw(img, "RGBA")
    step = 32
    for x in range(0, w, step):
        c = (*DIM, 30) if x % (step * 5) else (*INK, 42)
        d.line([(x, 0), (x, h)], fill=c, width=1)
    for y in range(0, h, step):
        c = (*DIM, 30) if y % (step * 5) else (*INK, 42)
        d.line([(0, y), (w, y)], fill=c, width=1)
    for _ in range(48):
        gx, gy = rnd.randint(0, max(1, w - 260)), rnd.randint(0, h - 6)
        col = PINK if rnd.random() < 0.28 else INK
        d.rectangle([gx, gy, gx + rnd.randint(20, 260), gy + rnd.randint(1, 4)],
                    fill=(*col, rnd.randint(18, 68)))
    return img, d, rnd


def draw_motif(kind, d, w, h, rnd):
    cx, cy = w // 2, int(h * 0.43)
    r = int(min(w, h) * 0.22)
    if kind == "rings":
        for rr in range(r, 12, -18):
            d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=(*INK, 70), width=1)
        for k in range(12):
            a = k * math.pi / 6
            d.line([(cx, cy), (cx + int(math.cos(a) * r), cy + int(math.sin(a) * r))], fill=(*INK, 36))
        d.ellipse([cx - r // 3, cy - r // 3, cx + r // 3, cy + r // 3], outline=(*PINK, 110), width=2)
    elif kind == "triangle":
        for s in (1.0, 0.78, 0.56, 0.34):
            rr = int(r * s)
            d.polygon([(cx, cy - rr), (cx - int(rr * 0.87), cy + int(rr * 0.5)),
                       (cx + int(rr * 0.87), cy + int(rr * 0.5))], outline=(*INK, 95))
        d.ellipse([cx - r // 5, cy - r // 5, cx + r // 5, cy + r // 5], outline=(*PINK, 140), width=2)
    elif kind == "waves":
        for i in range(-6, 7):
            pts = []
            for x in range(0, w, 12):
                y = cy + i * 26 + int(math.sin(x / 90.0 + i * 0.5) * (24 + abs(i) * 3))
                pts.append((x, y))
            d.line(pts, fill=(*(PINK if i == 0 else INK), 95 if i == 0 else 45), width=2 if i == 0 else 1)
    elif kind == "terminal":
        bx, by, bw, bh = cx - r, cy - int(r * 0.75), r * 2, int(r * 1.5)
        d.rectangle([bx, by, bx + bw, by + bh], outline=(*INK, 120), width=2, fill=(*DIM, 18))
        d.rectangle([bx, by, bx + bw, by + 26], fill=(*PINK, 65))
        for i in range(1, 9):
            y = by + 26 + i * ((bh - 26) // 10)
            d.line([(bx + 14, y), (bx + 14 + rnd.randint(40, bw - 60), y)], fill=(*INK, 90), width=2)
    elif kind == "circuit":
        for k in range(18):
            x, y = rnd.randint(40, w - 40), rnd.randint(40, h - 40)
            pts = [(x, y)]
            for _ in range(4):
                if rnd.random() < 0.5:
                    x += rnd.randint(-160, 160)
                else:
                    y += rnd.randint(-100, 100)
                pts.append((x, y))
            d.line(pts, fill=(*INK, 60), width=1)
            d.ellipse([x - 3, y - 3, x + 3, y + 3], fill=(*PINK, 130))
    elif kind == "split":
        for sgn, col in ((-1, INK), (1, PINK)):
            ox = cx + sgn * 18
            for rr in range(r, 12, -22):
                d.arc([ox - rr, cy - rr, ox + rr, cy + rr],
                      0 if sgn < 0 else 180, 180 if sgn < 0 else 360, fill=(*col, 95), width=2)
        d.line([(cx, cy - r - 40), (cx, cy + r + 40)], fill=(*PINK, 90))
    elif kind == "sphere":
        for rr in range(r, 10, -20):
            d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=(*INK, 60), width=1)
        for k in range(-4, 5):
            rx = int(r * math.sqrt(max(0.01, 1 - (k / 5.0) ** 2)))
            d.ellipse([cx - rx, cy - r, cx + rx, cy + r], outline=(*DIM, 85), width=1)
        d.line([(cx - r, cy), (cx + r, cy)], fill=(*PINK, 100), width=2)
    elif kind == "scope":
        pts = []
        for x in range(0, w, 4):
            amp = 70 * math.exp(-abs(x - cx) / 420.0)
            y = cy + int(math.sin(x / 18.0) * amp + math.sin(x / 5.0) * 10)
            pts.append((x, y))
        d.line(pts, fill=(*INK, 140), width=2)
        d.line([(0, cy), (w, cy)], fill=(*DIM, 60))
        d.line([(cx, 0), (cx, h)], fill=(*DIM, 60))
    elif kind == "matrix":
        for x in range(40, w, 44):
            y = rnd.randint(0, h // 3)
            for _ in range(rnd.randint(8, 22)):
                ch = rnd.choice("01ｱｲｳｴｵﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎ")
                d.text((x, y), ch, font=font(14), fill=(*INK, rnd.randint(40, 150)))
                y += 20
        d.ellipse([cx - r // 2, cy - r // 2, cx + r // 2, cy + r // 2], outline=(*PINK, 120), width=2)


def finish(img, d, w, h, idx, title, subtitle):
    f_big = font(max(34, w // 38), bold=True)
    f_sub = font(max(16, w // 95))
    f_sm = font(max(12, w // 130))

    d.text((int(w * 0.06), int(h * 0.08)),
           f"LAYER:07  //  WIRED  //  CONNECTED    [{idx:02d}/12]", font=f_sm, fill=(*DIM, 225))
    d.text((int(w * 0.06), int(h * 0.08) + 24),
           "USER ID: DEVILMAN   NAVI: ONLINE", font=f_sm, fill=(*DIM, 200))

    tb = d.textbbox((0, 0), title, font=f_big)
    d.text(((w - (tb[2] - tb[0])) // 2, int(h * 0.70)), title, font=f_big, fill=(*INK, 235))
    sb = d.textbbox((0, 0), subtitle, font=f_sub)
    d.text(((w - (sb[2] - sb[0])) // 2, int(h * 0.70) + int(w // 32)), subtitle, font=f_sub, fill=(*BEIGE, 210))
    d.text((int(w * 0.06), int(h * 0.92)), "> _", font=f_sub, fill=(*INK, 220))
    d.text((int(w * 0.86), int(h * 0.92)), "SERIAL EXPERIMENTS LAIN", font=f_sm, fill=(*DIM, 200))

    for y in range(0, h, 3):
        d.line([(0, y), (w, y)], fill=(0, 0, 0, 55), width=1)
    img = Image.blend(img, img.filter(ImageFilter.GaussianBlur(16)), 0.10)
    return img


for idx, (title, subtitle, kind) in enumerate(THEMES, 1):
    for w, h in SIZES:
        img, d, rnd = base(w, h, idx * 707 + w)
        draw_motif(kind, d, w, h, rnd)
        img = finish(img, d, w, h, idx, title, subtitle)
        img.save(os.path.join(OUT, f"lain-{idx:02d}-{w}x{h}.png"), optimize=True)
    print(f"generated lain-{idx:02d}: {title}")
