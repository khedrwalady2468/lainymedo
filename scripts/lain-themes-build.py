#!/usr/bin/env python3
"""Build all 13 Serial Experiments Lain LAYER theme suites.

Old/pixelated anime feel: real stills pixelated + CRT scanlines + antique
cyan/blue/green palette + Pixelify Sans / Departure Mono / Silkscreen fonts. Simple and muted.
"""
import json
import math
import os
import random
import glob
import re
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance, ImageOps

HOME = os.path.expanduser("~")
ROOT = f"{HOME}/.local/share/lain-themes"
SERP_THEMES = f"{HOME}/.local/share/serpantinum/src/assets/themes"
STILLS = f"{HOME}/.local/share/lain-themes/anime-stills"
REFS = f"{HOME}/.local/share/lain-themes/ref"
SIZES = [(1920, 1080), (1600, 900)]

VT323 = f"{HOME}/.local/share/fonts/lain/VT323-Regular.ttf"  # legacy fallback
SHARE = f"{HOME}/.local/share/fonts/lain/ShareTechMono-Regular.ttf"
PIXEL = f"{HOME}/.local/share/fonts/lain/PixelifySans-Bold.ttf"
DEPARTURE = f"{HOME}/.local/share/fonts/lain/DepartureMono-Regular.otf"
SILK = f"{HOME}/.local/share/fonts/lain/Silkscreen-Bold.ttf"
DOGICA = f"{HOME}/.local/share/fonts/Dogica/dogicapixel.ttf"

def _resolve_fallback_font():
    env = os.environ.get("LAIN_FALLBACK_FONT")
    if env and os.path.exists(env):
        return env
    for cand in ("/usr/share/fonts/TTF/DejaVuSansMono.ttf",
                 "/usr/share/fonts/dejavu/DejaVuSansMono.ttf",
                 "/usr/share/fonts/liberation/LiberationMono-Regular.ttf"):
        if os.path.exists(cand):
            return cand
    try:
        import subprocess
        out = subprocess.run(["fc-match", "-f", "%{file}", "monospace:style=Regular"],
                             capture_output=True, text=True, timeout=10).stdout.strip()
        if out and os.path.exists(out):
            return out
    except Exception:
        pass
    return ""

DEJAVU = _resolve_fallback_font()
SDDM_TEMPLATE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "lain-sddm-template.qml")


def P(crust, base, mantle, s0, s1, s2, o0, o1, o2, text, sub0, sub1,
      blue, sapphire, green, peach, yellow, red, mauve, pink, maroon, teal):
    return dict(zip(
        "crust base mantle surface0 surface1 surface2 overlay0 overlay1 overlay2 "
        "text subtext0 subtext1 blue sapphire green peach yellow red mauve pink maroon teal".split(),
        [crust, base, mantle, s0, s1, s2, o0, o1, o2, text, sub0, sub1,
         blue, sapphire, green, peach, yellow, red, mauve, pink, maroon, teal]))


# Antique/muted palettes. EVERY layer keeps Lain cyan/blue present.
# Cyan anchor: #7fc8d6 / #8fd7e6 / #6aaebc (old CRT cyan)
CY = "#8bc8d6"   # antique cyan
CY2 = "#6eaebf"  # deeper cyan
SK = "#9abed0"   # sky blue
BG = "#c9b48a"   # antique beige
PK = "#c88a96"   # muted pink

LAYERS = [
    (1, "WEIRD", ["I GOT AN E-MAIL", "GOD IS IN THE WIRED"], "rings", "terminal",
     P("#060a0b", "#0d1416", "#090f11", "#162124", "#1f2f33", "#2a3f44", "#628d94", "#729aa0", "#a8ced4", "#d8ecee", "#a7c4c8", "#c3dadc", "#8bc8d6", "#9abed0", "#8fbfa8", "#c9b48a", "#d8c89e", "#cf7d7d", "#9fb6c8", "#c88a96", "#7a4a52", "#6eaebf"),
     ["01. lain's Theme.mp3", "lain-wired-loop.wav"]),

    (2, "GIRLS", ["WHO IS THE USER?", "WELCOME TO CYBERIA"], "triangle", "circuit",
     P("#0a070a", "#151015", "#100b10", "#251c26", "#352834", "#463644", "#9b7d99", "#a58ba3", "#d2bfd0", "#efe6ee", "#c9b8c8", "#dccdd9", "#9abed0", "#8bc8d6", "#96b8a8", "#c88a96", "#d7c4a0", "#d1788b", "#c4a0be", "#c88a96", "#7a4458", "#8bc8d6"),
     ["04. Mist of a Different Dimension.mp3", "lain-wired-loop.wav"]),

    (3, "PSYCHE", ["I'M NOT LAIN", "PSYCHE"], "split", "scope",
     P("#07080c", "#10131a", "#0b0e14", "#1b2130", "#273044", "#35415a", "#7589ab", "#8a9cb8", "#b9c8de", "#e6ecf2", "#b8c6d6", "#d0dbe8", "#9abed0", "#a6bed8", "#8fbfae", "#c9b48a", "#d2c498", "#cf818d", "#a8b0d0", "#c89aaa", "#7a4658", "#8bc8d6"),
     ["12. lain's Theme (Reprise).mp3", "lain-wired-loop.wav"]),

    (4, "RELIGION", ["GOD IS IN THE WIRED", "RELIGION"], "rings", "sphere",
     P("#0a0807", "#15110f", "#100c0a", "#261e1a", "#362b25", "#483a32", "#9b826e", "#a89482", "#d4c4ae", "#f0e8dc", "#cfc0aa", "#e2d6c4", "#8bc8d6", "#9abed0", "#98b89e", "#c9b48a", "#dccca2", "#ca8177", "#b8a8a0", "#c88a96", "#7a4a46", "#9fc0b8"),
     ["01. lain's Theme.mp3", "lain-wired-loop.wav"]),

    (5, "DISTORTION", ["THIS ISN'T REAL", "DISTORTION"], "waves", "split",
     P("#08090a", "#101416", "#0c1012", "#1a2326", "#263336", "#344548", "#6d8e92", "#84a4a8", "#b4d0d2", "#e2eeee", "#aec6c8", "#c8dcdc", "#8bc8d6", "#a4ccd4", "#8cbca8", "#c8a89a", "#d0c49c", "#d58089", "#a8bcc4", "#c88a96", "#7a4852", "#6eaebf"),
     ["04. Mist of a Different Dimension.mp3", "lain-wired-loop.wav"]),

    (6, "KIDS", ["I'LL ALWAYS BE HERE", "KIDS"], "terminal", "rings",
     P("#090a08", "#141512", "#0f100d", "#23251e", "#33362c", "#45493c", "#888d78", "#9ea28e", "#ccd0bc", "#eeefe4", "#c4c8b4", "#d8dcc8", "#9abed0", "#8bc8d6", "#9ebe9a", "#c9b48a", "#d8cc9a", "#ce8d7a", "#b8bea8", "#c8a4a0", "#7a544c", "#96bcae"),
     ["12. lain's Theme (Reprise).mp3", "lain-wired-loop.wav"]),

    (7, "SOCIETY", ["NO MATTER WHERE YOU GO, EVERYONE'S CONNECTED.", "HELLO NAVI"],
     "rings", "waves",
     P("#050908", "#0c1412", "#080f0d", "#152420", "#1f342e", "#2a463e", "#629182", "#78a498", "#a8d2c6", "#def0ea", "#a8ccc0", "#c4e0d8", "#8bc8d6", "#9abed0", "#8ec0a4", "#c9b48a", "#d4c89e", "#ce8387", "#98b8b8", "#c88a96", "#7a4c56", "#6eaebf"),
     ["01. lain's Theme.mp3", "lain-wired-loop.wav"]),

    (8, "RUMORS", ["RUMORS SPREAD IN THE WIRED", "DO I HAVE MAIL?"], "matrix", "scope",
     P("#090907", "#141410", "#0f0f0c", "#242420", "#34342c", "#46463c", "#8c8c74", "#a2a28c", "#d0d0b8", "#f0f0e2", "#c8c8ae", "#dcdcc8", "#8bc8d6", "#9abed0", "#a8be96", "#c9b48a", "#dcd4a0", "#cb8d73", "#b8b89c", "#c8a89a", "#7a5a4a", "#9cbca8"),
     ["04. Mist of a Different Dimension.mp3", "lain-wired-loop.wav"]),

    (9, "PROTOCOL", ["PROTOCOL", "PRESENT DAY, PRESENT TIME"], "circuit", "sphere",
     P("#05080b", "#0c131a", "#080e14", "#15202c", "#203040", "#2c4258", "#6b88ae", "#7e9ab8", "#b0c8e0", "#e2ecf4", "#a8c0d8", "#c6daea", "#8cc4e0", "#9abed0", "#8ebca8", "#c9b48a", "#d0c8a4", "#c8828f", "#9aaed0", "#be96aa", "#704e62", "#8bc8d6"),
     ["01. lain's Theme.mp3", "lain-wired-loop.wav"]),

    (10, "LOVE", ["I LOVE YOU, LAIN", "LOVE"], "triangle", "rings",
     P("#0a0809", "#151113", "#100c0e", "#261d22", "#362a32", "#483844", "#9a7f8d", "#a8909c", "#d4c0ca", "#f2eaee", "#ccb8c2", "#e0d0d8", "#9abed0", "#8bc8d6", "#98b8a8", "#c88a96", "#d8c8a6", "#cc7e8c", "#c4a8b8", "#c88a96", "#7a4a5a", "#9cc0be"),
     ["12. lain's Theme (Reprise).mp3", "lain-wired-loop.wav"]),

    (11, "INFORNOGRAPHY", ["THE WIRED IS EVERYWHERE", "INFORNOGRAPHY"], "sphere", "matrix",
     P("#06070b", "#0e1118", "#0a0d13", "#181d2c", "#242c40", "#323d58", "#7385aa", "#8a9ab8", "#bac8e2", "#e8ecf4", "#b4c0d8", "#ccd6ea", "#8ec0dc", "#9abed0", "#90bca8", "#c9b48a", "#d2c8a2", "#c38190", "#a2a8cc", "#c098ac", "#6e4e64", "#8bc8d6"),
     ["04. Mist of a Different Dimension.mp3", "lain-wired-loop.wav"]),

    (12, "LANDSCAPE", ["EVERYTHING IS CONNECTED", "LANDSCAPE"], "waves", "terminal",
     P("#060909", "#0e1414", "#0a1010", "#182424", "#243434", "#324646", "#6a8f8f", "#86a8a8", "#b4d0ce", "#e4f0f0", "#acc8c6", "#c8dedd", "#8bc8d6", "#9abed0", "#98bea0", "#c9b48a", "#d4caa0", "#c8887f", "#a4bebe", "#c8a2a4", "#745454", "#6eaebf"),
     ["01. lain's Theme.mp3", "12. lain's Theme (Reprise).mp3"]),

    (13, "EGO", ["I AM LAIN", "EGO"], "split", "rings",
     P("#050606", "#0d0f10", "#090a0b", "#191d1e", "#272c2e", "#383e40", "#7c8588", "#949c9e", "#c4ccce", "#eef2f2", "#bcc4c6", "#d4dcde", "#8bc8d6", "#9abed0", "#9cb8a8", "#c9b48a", "#d2caa8", "#be8286", "#a8b4b8", "#c49aa4", "#704c54", "#6eaebf"),
     ["12. lain's Theme (Reprise).mp3", "lain-wired-loop.wav"]),
]

# Per-layer CRT film profile (consumed by LainCrt via splash json / ThemeBackend).
FX = {1: {'scan': 0.56, 'tint': 0.03, 'vignette': 0.42}, 2: {'scan': 0.5, 'tint': 0.035, 'vignette': 0.4}, 3: {'scan': 0.58, 'tint': 0.04, 'vignette': 0.46}, 4: {'scan': 0.54, 'tint': 0.032, 'vignette': 0.44}, 5: {'scan': 0.68, 'tint': 0.055, 'vignette': 0.52}, 6: {'scan': 0.46, 'tint': 0.028, 'vignette': 0.38}, 7: {'scan': 0.58, 'tint': 0.036, 'vignette': 0.44}, 8: {'scan': 0.6, 'tint': 0.04, 'vignette': 0.46}, 9: {'scan': 0.62, 'tint': 0.048, 'vignette': 0.48}, 10: {'scan': 0.5, 'tint': 0.034, 'vignette': 0.4}, 11: {'scan': 0.64, 'tint': 0.05, 'vignette': 0.5}, 12: {'scan': 0.54, 'tint': 0.038, 'vignette': 0.44}, 13: {'scan': 0.6, 'tint': 0.042, 'vignette': 0.48}}

MATUGEN_MAP = {
    "surface_container_lowest": "base", "surface_container_low": "mantle",
    "surface": "crust", "surface_container": "surface0",
    "surface_container_high": "surface1", "surface_container_highest": "surface2",
    "surface_variant": "surface1", "on_surface": "text",
    "on_surface_variant": "subtext0", "outline": "subtext1",
    "inverse_surface": "overlay0", "primary": "blue",
    "primary_container": "sapphire", "secondary": "green",
    "secondary_container": "yellow", "tertiary": "pink",
    "tertiary_container": "pink", "error": "red", "error_container": "maroon",
    "primary_fixed": "sapphire", "secondary_fixed": "yellow",
    "tertiary_fixed": "pink", "inverse_primary": "pink",
    "on_primary": "crust", "on_primary_container": "crust",
    "on_secondary": "crust", "on_secondary_container": "crust",
    "on_tertiary": "crust", "on_tertiary_container": "crust",
    "on_error": "crust", "on_error_container": "text",
}


def hx(c):
    return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))


def fnt(size, kind="display"):
    path = {"display": PIXEL, "mono": DEPARTURE, "pixel": SILK, "dogica": DOGICA}.get(kind, DEPARTURE)
    if not os.path.exists(path):
        path = DEJAVU
    if path and os.path.exists(path):
        return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def pixelate(img, factor=4):
    # downscale then upscale nearest for chunky but clear pixels
    w, h = img.size
    sw, sh = max(1, w // factor), max(1, h // factor)
    small = img.resize((sw, sh), Image.LANCZOS)
    return small.resize((w, h), Image.NEAREST)


def tint_image(img, color, strength=0.45):
    gray = ImageOps.grayscale(img).convert("RGB")
    toned = ImageOps.colorize(gray.convert("L"), black="#050808", white=color)
    return Image.blend(gray, toned, strength)


def pick_still(num):
    # prefer official anime stills for this layer
    own = sorted(glob.glob(os.path.join(STILLS, f"layer-{num:02d}-*.jpg")))
    if own:
        return own[0]
    # fallback: any still
    any_still = sorted(glob.glob(os.path.join(STILLS, "*.jpg")))
    if any_still:
        return any_still[(num - 1) % len(any_still)]
    refs = sorted(glob.glob(os.path.join(REFS, "*")))
    return refs[(num - 1) % len(refs)] if refs else None


def make_art(path, w, h, num, motif, pal):
    """Clean, brighter key art (no typography) for splash / picker cards."""
    ink = hx(pal["blue"])
    dim = hx(pal["overlay0"])
    pink = hx(pal["pink"])
    bg = hx(pal["crust"])
    base = hx(pal["base"])
    rnd = random.Random(num * 911 + w + 17)

    img = Image.new("RGB", (w, h), bg)
    still_path = pick_still(num)
    if still_path and os.path.exists(still_path):
        try:
            src = Image.open(still_path).convert("RGB")
            sw, sh = src.size
            scale = max(w / sw, h / sh)
            nw, nh = int(sw * scale), int(sh * scale)
            src = src.resize((nw, nh), Image.LANCZOS)
            ox, oy = (nw - w) // 2, (nh - h) // 2
            src = src.crop((ox, oy, ox + w, oy + h))
            src = pixelate(src, factor=3)
            src = tint_image(src, pal["blue"], strength=0.30)
            src = ImageEnhance.Contrast(src).enhance(1.12)
            src = ImageEnhance.Color(src).enhance(0.90)
            src = ImageEnhance.Brightness(src).enhance(1.06)
            src = ImageEnhance.Sharpness(src).enhance(1.5)
            img = Image.blend(Image.new("RGB", (w, h), base), src, 0.93)
        except Exception:
            img = Image.new("RGB", (w, h), bg)

    d = ImageDraw.Draw(img, "RGBA")

    # light old grid
    step = 32
    for x in range(0, w, step):
        d.line([(x, 0), (x, h)], fill=(*dim, 14 if x % (step * 4) else 22))
    for y in range(0, h, step):
        d.line([(0, y), (w, y)], fill=(*dim, 14 if y % (step * 4) else 22))

    # sparse glitch bars
    for _ in range(20):
        gx, gy = rnd.randint(0, max(1, w - 260)), rnd.randint(0, h - 6)
        col = ink if rnd.random() < 0.6 else pink
        d.rectangle([gx, gy, gx + rnd.randint(30, 320), gy + rnd.randint(1, 3)],
                    fill=(*col, rnd.randint(8, 34)))

    draw_motif(motif, d, w, h, rnd, {"ink": ink, "dim": dim, "pink": pink})

    # light CRT scanlines + gentle vignette (keeps art bright for overlays)
    for y in range(0, h, 3):
        d.line([(0, y), (w, y)], fill=(0, 0, 0, 26))
    vig = Image.new("L", (w, h), 0)
    vd = ImageDraw.Draw(vig)
    for y in range(0, h):
        edge = abs(y - h / 2) / (h / 2)
        a = int(max(0, (edge - 0.72)) * 170)
        if a:
            vd.line([(0, y), (w, y)], fill=min(80, a))
    img.paste(Image.new("RGB", (w, h), (0, 0, 0)), (0, 0), vig)

    noise = Image.effect_noise((w // 2, h // 2), 9).resize((w, h), Image.NEAREST).convert("RGB")
    img = Image.blend(img, noise, 0.012)
    img.save(path, optimize=True)


def make_wallpaper(path, w, h, num, title, quote, motif, pal):
    ink = hx(pal["blue"])      # cyan/blue is primary now
    ink2 = hx(pal["green"])
    dim = hx(pal["overlay0"])
    pink = hx(pal["pink"])
    beige = hx(pal["yellow"])
    bg = hx(pal["crust"])
    base = hx(pal["base"])
    rnd = random.Random(num * 707 + w + len(title) + len(quote))

    img = Image.new("RGB", (w, h), bg)
    still_path = pick_still(num)
    if still_path and os.path.exists(still_path):
        try:
            src = Image.open(still_path).convert("RGB")
            # crop to cover
            sw, sh = src.size
            scale = max(w / sw, h / sh)
            nw, nh = int(sw * scale), int(sh * scale)
            src = src.resize((nw, nh), Image.LANCZOS)
            ox, oy = (nw - w) // 2, (nh - h) // 2
            src = src.crop((ox, oy, ox + w, oy + h))
            # high-quality pixelated look (clear details, visible pixels)
            src = pixelate(src, factor=3)
            src = tint_image(src, pal["blue"], strength=0.42)
            src = ImageEnhance.Contrast(src).enhance(1.18)
            src = ImageEnhance.Color(src).enhance(0.70)
            src = ImageEnhance.Brightness(src).enhance(0.72)
            src = ImageEnhance.Sharpness(src).enhance(1.6)
            # blend with dark base so text is readable, keep detail
            bgimg = Image.new("RGB", (w, h), base)
            img = Image.blend(bgimg, src, 0.82)
        except Exception:
            img = Image.new("RGB", (w, h), bg)

    d = ImageDraw.Draw(img, "RGBA")

    # subtle old grid
    step = 32
    for x in range(0, w, step):
        d.line([(x, 0), (x, h)], fill=(*dim, 18 if x % (step * 4) else 30))
    for y in range(0, h, step):
        d.line([(0, y), (w, y)], fill=(*dim, 18 if y % (step * 4) else 30))

    # faint glitch bars
    for _ in range(28):
        gx, gy = rnd.randint(0, max(1, w - 260)), rnd.randint(0, h - 6)
        col = ink if rnd.random() < 0.6 else pink
        d.rectangle([gx, gy, gx + rnd.randint(30, 320), gy + rnd.randint(1, 3)],
                    fill=(*col, rnd.randint(10, 45)))

    draw_motif(motif, d, w, h, rnd, {"ink": ink, "dim": dim, "pink": pink})

    # simple pixel typography
    f_big = fnt(max(30, w // 18), "display")      # VT323
    f_mid = fnt(max(16, w // 52), "display")
    f_sm = fnt(max(13, w // 92), "mono")           # ShareTechMono
    f_px = fnt(max(10, w // 140), "mono")

    # top label
    d.text((int(w * 0.05), int(h * 0.07)),
           f"LAYER:{num:02d} // {title}", font=f_sm, fill=(*ink, 235))
    d.text((int(w * 0.05), int(h * 0.07) + int(w // 70)),
           "PRESENT DAY  PRESENT TIME  //  NAVI ONLINE", font=f_px, fill=(*dim, 210))

    # quote centered
    tb = d.textbbox((0, 0), quote, font=f_big)
    tx = (w - (tb[2] - tb[0])) // 2
    ty = int(h * 0.72)
    # shadow for readability
    d.text((tx + 2, ty + 2), quote, font=f_big, fill=(0, 0, 0, 160))
    d.text((tx, ty), quote, font=f_big, fill=(*ink, 245))

    sub = "CLOSE THE WORLD, OPEN THE NEXT"
    sb = d.textbbox((0, 0), sub, font=f_mid)
    d.text(((w - (sb[2] - sb[0])) // 2, ty + int(w // 18)), sub, font=f_mid, fill=(*beige, 210))

    # bottom corners
    d.text((int(w * 0.05), int(h * 0.90)), "> _", font=f_mid, fill=(*ink2, 220))
    d.text((int(w * 0.74), int(h * 0.90)), f"SEL LAYER:{num:02d}", font=f_sm, fill=(*pink, 190))

    # CRT scanlines (old monitor, light so pixels stay clear)
    for y in range(0, h, 3):
        d.line([(0, y), (w, y)], fill=(0, 0, 0, 38))
    # slight vignette
    vig = Image.new("L", (w, h), 0)
    vd = ImageDraw.Draw(vig)
    for y in range(0, h):
        edge = abs(y - h / 2) / (h / 2)
        a = int(max(0, (edge - 0.65)) * 180)
        if a:
            vd.line([(0, y), (w, y)], fill=min(110, a))
    img.paste(Image.new("RGB", (w, h), (0, 0, 0)), (0, 0), vig)

    # very light noise (keeps pixels crisp)
    noise = Image.effect_noise((w // 2, h // 2), 10).resize((w, h), Image.NEAREST).convert("RGB")
    img = Image.blend(img, noise, 0.015)
    # subtle pixel snap (keeps quality)
    # (skip heavy downscale; keep detail)
    img.save(path, optimize=True)


def draw_motif(kind, d, w, h, rnd, c):
    INK, DIM, PINK = c["ink"], c["dim"], c["pink"]
    cx, cy = w // 2, int(h * 0.42)
    r = int(min(w, h) * 0.20)
    if kind == "rings":
        for rr in range(r, 12, -18):
            d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=(*INK, 55))
        for k in range(12):
            a = k * math.pi / 6
            d.line([(cx, cy), (cx + int(math.cos(a) * r), cy + int(math.sin(a) * r))], fill=(*INK, 30))
        d.ellipse([cx - r // 3, cy - r // 3, cx + r // 3, cy + r // 3], outline=(*PINK, 90), width=2)
    elif kind == "triangle":
        for s in (1.0, 0.78, 0.56, 0.34):
            rr = int(r * s)
            d.polygon([(cx, cy - rr), (cx - int(rr * 0.87), cy + int(rr * 0.5)),
                       (cx + int(rr * 0.87), cy + int(rr * 0.5))], outline=(*INK, 75))
        d.ellipse([cx - r // 5, cy - r // 5, cx + r // 5, cy + r // 5], outline=(*PINK, 110), width=2)
    elif kind == "waves":
        for i in range(-5, 6):
            pts = [(x, cy + i * 26 + int(math.sin(x / 90.0 + i * 0.5) * (22 + abs(i) * 3)))
                   for x in range(0, w, 12)]
            d.line(pts, fill=(*(INK if i != 0 else PINK), 70 if i == 0 else 35), width=2 if i == 0 else 1)
    elif kind == "terminal":
        bx, by, bw, bh = cx - r, cy - int(r * 0.75), r * 2, int(r * 1.5)
        d.rectangle([bx, by, bx + bw, by + bh], outline=(*INK, 90), width=2, fill=(*DIM, 18))
        d.rectangle([bx, by, bx + bw, by + 24], fill=(*PINK, 45))
        for i in range(1, 8):
            y = by + 24 + i * ((bh - 24) // 9)
            d.line([(bx + 14, y), (bx + 14 + rnd.randint(40, bw - 60), y)], fill=(*INK, 70), width=2)
    elif kind == "circuit":
        for _ in range(16):
            x, y = rnd.randint(40, w - 40), rnd.randint(40, h - 40)
            pts = [(x, y)]
            for _ in range(4):
                if rnd.random() < 0.5: x += rnd.randint(-160, 160)
                else: y += rnd.randint(-100, 100)
                pts.append((x, y))
            d.line(pts, fill=(*INK, 45))
            d.ellipse([x - 3, y - 3, x + 3, y + 3], fill=(*PINK, 100))
    elif kind == "split":
        for sgn, col in ((-1, INK), (1, PINK)):
            ox = cx + sgn * 18
            for rr in range(r, 12, -22):
                d.arc([ox - rr, cy - rr, ox + rr, cy + rr],
                      0 if sgn < 0 else 180, 180 if sgn < 0 else 360, fill=(*col, 75), width=2)
        d.line([(cx, cy - r - 30), (cx, cy + r + 30)], fill=(*PINK, 70))
    elif kind == "sphere":
        for rr in range(r, 10, -20):
            d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=(*INK, 45))
        for k in range(-4, 5):
            rx = int(r * math.sqrt(max(0.01, 1 - (k / 5.0) ** 2)))
            d.ellipse([cx - rx, cy - r, cx + rx, cy + r], outline=(*DIM, 65))
        d.line([(cx - r, cy), (cx + r, cy)], fill=(*PINK, 80), width=2)
    elif kind == "scope":
        pts = [(x, cy + int(math.sin(x / 18.0) * 60 * math.exp(-abs(x - cx) / 420.0)
                             + math.sin(x / 5.0) * 8)) for x in range(0, w, 4)]
        d.line(pts, fill=(*INK, 110), width=2)
        d.line([(0, cy), (w, cy)], fill=(*DIM, 45))
        d.line([(cx, 0), (cx, h)], fill=(*DIM, 45))
    elif kind == "matrix":
        for x in range(40, w, 48):
            y = rnd.randint(0, h // 3)
            for _ in range(rnd.randint(6, 18)):
                d.text((x, y), rnd.choice("01ﾗｲﾝﾜｲﾔｰﾄﾞ"), font=fnt(14, "mono"),
                       fill=(*INK, rnd.randint(30, 110)))
                y += 20
        d.ellipse([cx - r // 2, cy - r // 2, cx + r // 2, cy + r // 2], outline=(*PINK, 90), width=2)


def main():
    os.makedirs(ROOT, exist_ok=True)
    os.makedirs(SERP_THEMES, exist_ok=True)
    if not os.path.exists(SDDM_TEMPLATE):
        raise SystemExit(f"missing SDDM template: {SDDM_TEMPLATE}")
    sddm_template = open(SDDM_TEMPLATE).read()
    index = []

    for num, title, quotes, m1, m2, pal, music in LAYERS:
        tid = f"layer-{num:02d}"
        tdir = os.path.join(ROOT, tid)
        wdir = os.path.join(tdir, "wallpapers")
        os.makedirs(wdir, exist_ok=True)
        preset = f"Lain L{num:02d} {title}"
        synthetic = {"colors": {k: {"default": {"hex": pal[v], "color": pal[v]},
                                    "dark": {"hex": pal[v], "color": pal[v]},
                                    "light": {"hex": pal[v], "color": pal[v]}}
                                for k, v in MATUGEN_MAP.items()}}
        data = {
            "id": tid, "num": num, "title": title,
            "label": f"Layer:{num:02d} {title}", "preset": preset,
            "quotes": quotes, "lockQuote": quotes[0],
            "lockSub": f"LAYER:{num:02d}  //  {title}  //  PRESENT DAY, PRESENT TIME",
            "palette": pal, "serpColors": pal, "synthetic": synthetic,
            "niri": {"background": pal["crust"], "focus_from": pal["blue"],
                     "focus_to": pal["green"], "focus_inactive": pal["surface1"],
                     "urgent": pal["pink"], "overview": pal["mantle"],
                     "tab_active": pal["blue"], "tab_inactive": pal["surface1"]},
            "sddm": {"ink": pal["blue"], "accent": pal["pink"], "scan": pal["green"],
                     "fontDisplay": "fonts/PixelifySans-Bold.ttf", "fontMono": "fonts/DepartureMono-Regular.otf"},
            "music": music, "wallpapers": [f"{tid}-01", f"{tid}-02"],
            "fx": FX[num],
        }
        with open(os.path.join(tdir, "theme.json"), "w") as f:
            json.dump(data, f, indent=2, ensure_ascii=False)
        with open(os.path.join(SERP_THEMES, preset + ".json"), "w") as f:
            json.dump({"name": preset, "isColorFocused": True, "colors": pal}, f, indent=2)

        # SDDM: self-contained Copland OS / NAVI theme generated from template
        # (background.png + scanlines.png + fonts/ are installed next to Main.qml).
        sddm = (sddm_template
                .replace("@BG@", pal["crust"])
                .replace("@INK@", data["sddm"]["ink"])
                .replace("@ACCENT@", data["sddm"]["accent"])
                .replace("@SCAN@", data["sddm"]["scan"])
                .replace("@GREEN@", pal["green"])
                .replace("@YELLOW@", pal["yellow"])
                .replace("@NUM@", f"{num:02d}")
                .replace("@TITLE_JSON@", json.dumps(title, ensure_ascii=False))
                .replace("@LAYER_JSON@", json.dumps(data["label"], ensure_ascii=False))
                .replace("@QUOTE_JSON@", json.dumps(quotes[0], ensure_ascii=False))
                .replace("@QUOTE2_JSON@", json.dumps(quotes[1], ensure_ascii=False))
                .replace("@LAYER@", data["label"]))
        with open(os.path.join(tdir, "sddm-Main.qml"), "w") as f:
            f.write(sddm)

        for i, (motif, quote) in enumerate(zip((m1, m2), quotes), 1):
            for w, h in SIZES:
                make_wallpaper(os.path.join(wdir, f"{tid}-{i:02d}-{w}x{h}.png"),
                               w, h, num, title, quote, motif, pal)
                if i == 1:
                    # clean typography-free key art for the splash screen and picker cards
                    make_art(os.path.join(wdir, f"art-{w}x{h}.png"), w, h, num, motif, pal)
        index.append({
            "id": tid, "num": num, "title": title, "label": data["label"],
            "quote": quotes[0], "quote2": quotes[1],
            "preview": f"{tid}/wallpapers/art-1600x900.png",
            "accent": pal["blue"], "pink": pal["pink"], "crust": pal["crust"],
            "green": pal["green"], "yellow": pal["yellow"], "blue": pal["blue"],
            "red": pal["red"], "text": pal["text"], "subtext0": pal["subtext0"],
            "base": pal["base"], "surface0": pal["surface0"], "surface1": pal["surface1"],
            "overlay0": pal["overlay0"], "overlay1": pal["overlay1"],
        })
        print(f"built {tid}: {title}")

    with open(os.path.join(ROOT, "layers.json"), "w") as f:
        json.dump(index, f, indent=2, ensure_ascii=False)
    print(f"index: {len(index)} layers")


if __name__ == "__main__":
    main()
