#!/usr/bin/env python3
"""Generate the NEXORA GAMING brand assets:
  - assets/images/nexora_logo.png      (master 1024 mark: hexagon ring + neon N)
  - assets/images/nexora_wordmark.png  (icon + NEXORA GAMING wordmark for splash)
  - android/.../mipmap-*/ic_launcher.png and ic_launcher_round.png (all densities)

Run:  python scripts/generate_logo.py
No external assets required — uses Pillow + DejaVuSans-Bold system font.
"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math
import os

# ---- palette -------------------------------------------------------------
BLACK      = (5, 6, 10, 255)
DEEP       = (12, 14, 24, 255)
PURPLE     = (160, 32, 240, 255)   # neon purple
BLUE       = (0, 194, 255, 255)    # electric blue
CYAN       = (25, 245, 255, 255)   # cyan
WHITE      = (240, 248, 255, 255)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMG_DIR   = os.path.join(ROOT, "assets", "images")
FONT_PATH = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

os.makedirs(IMG_DIR, exist_ok=True)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(len(a)))


def radial_bg(size, inner=DEEP, outer=BLACK):
    """Dark radial-gradient background."""
    img = Image.new("RGBA", (size, size), outer + (0,) if len(outer) == 3 else outer)
    px = img.load()
    cx = cy = size / 2.0
    max_r = math.hypot(cx, cy)
    for y in range(size):
        for x in range(size):
            r = math.hypot(x - cx, y - cy) / max_r
            t = min(1.0, r * 1.15)
            c = lerp(inner, outer, t)
            px[x, y] = c
    return img


def hexagon_points(cx, cy, r, rot=math.pi / 6):
    return [(cx + r * math.cos(rot + i * math.pi / 3),
             cy + r * math.sin(rot + i * math.pi / 3)) for i in range(6)]


def gradient_line(layer, p0, p1, c0, c1, width):
    """Draw a thick line whose color interpolates c0->c1 along its length."""
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]
    n = max(2, int(math.hypot(dx, dy)))
    d = ImageDraw.Draw(layer)
    for i in range(n):
        t = i / (n - 1)
        x = p0[0] + dx * t
        y = p0[1] + dy * t
        c = lerp(c0, c1, t)
        d.ellipse([x - width / 2, y - width / 2, x + width / 2, y + width / 2], fill=c)


def draw_hex_ring(base, cx, cy, r, width, c0=PURPLE, c1=CYAN):
    pts = hexagon_points(cx, cy, r)
    glow = Image.new("RGBA", base.size, (0, 0, 0, 0))
    ring = Image.new("RGBA", base.size, (0, 0, 0, 0))
    for i in range(6):
        gradient_line(ring, pts[i], pts[(i + 1) % 6], c0, c1, width)
    glow = ring.filter(ImageFilter.GaussianBlur(width * 1.6))
    base.alpha_composite(glow)
    base.alpha_composite(ring)


def draw_letter_n(base, size, color_top=CYAN, color_bot=PURPLE):
    """Big stylised N with a vertical gradient fill + outer glow."""
    font = ImageFont.truetype(FONT_PATH, int(size * 0.62))
    txt = Image.new("RGBA", (int(size * 0.7), int(size * 0.8)), (0, 0, 0, 0))
    td = ImageDraw.Draw(txt)
    bbox = td.textbbox((0, 0), "N", font=font)
    w, h = bbox[2] - bbox[0], bbox[3] - bbox[1]
    td.text((int(size * 0.35 - w / 2 - bbox[0]), int(size * 0.4 - h / 2 - bbox[1])),
            "N", font=font, fill=WHITE)
    # apply vertical gradient to the white glyph
    grad = Image.new("RGBA", txt.size, (0, 0, 0, 0))
    gp = grad.load()
    for y in range(txt.size[1]):
        t = y / max(1, txt.size[1] - 1)
        c = lerp(color_top, color_bot, t)
        for x in range(txt.size[0]):
            a = txt.getpixel((x, y))[3]
            if a:
                gp[x, y] = (c[0], c[1], c[2], a)
    glow = grad.filter(ImageFilter.GaussianBlur(size * 0.04))
    base.alpha_composite(glow, (int(size * 0.15), int(size * 0.1)))
    base.alpha_composite(grad, (int(size * 0.15), int(size * 0.1)))


def make_master(size=1024):
    img = radial_bg(size)
    cx = cy = size / 2
    # subtle outer glow disc
    disc = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(disc).ellipse([size*0.12, size*0.12, size*0.88, size*0.88],
                                 fill=(160, 32, 240, 40))
    img.alpha_composite(disc.filter(ImageFilter.GaussianBlur(size*0.05)))
    # two hex rings
    draw_hex_ring(img, cx, cy, size * 0.40, size * 0.028, PURPLE, CYAN)
    draw_hex_ring(img, cx, cy, size * 0.34, size * 0.012, BLUE, PURPLE)
    # N mark
    draw_letter_n(img, size)
    # corner accents
    d = ImageDraw.Draw(img)
    for ang in (math.radians(a) for a in (30, 150, 210, 330)):
        x = cx + math.cos(ang) * size * 0.46
        y = cy + math.sin(ang) * size * 0.46
        d.ellipse([x-6, y-6, x+6, y+6], fill=CYAN)
    return img


def make_wordmark(master):
    """Wide banner: master icon + 'NEXORA' / 'GAMING' wordmark."""
    icon_s = 360
    icon = master.resize((icon_s, icon_s), Image.LANCZOS)
    w, h = 1280, 460
    banner = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    # transparent banner — sits on app's black bg
    banner.alpha_composite(icon, (40, (h - icon_s) // 2))
    font_big = ImageFont.truetype(FONT_PATH, 150)
    font_sub = ImageFont.truetype(FONT_PATH, 70)
    d = ImageDraw.Draw(banner)
    # NEXORA gradient text
    label = "NEXORA"
    lx = 40 + icon_s + 50
    ly = 70
    tmp = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    td = ImageDraw.Draw(tmp)
    td.text((lx, ly), label, font=font_big, fill=WHITE)
    grad = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gp = grad.load()
    bbox = td.textbbox((lx, ly), label, font=font_big)
    tw = bbox[2] - bbox[0]
    for x in range(w):
        t = (x - lx) / max(1, tw)
        t = max(0.0, min(1.0, t))
        c = lerp(CYAN, PURPLE, t)
        for y in range(h):
            a = tmp.getpixel((x, y))[3]
            if a:
                gp[x, y] = (c[0], c[1], c[2], a)
    banner.alpha_composite(grad)
    # GAMING subtext
    sub = "G A M I N G"
    sd = ImageDraw.Draw(banner)
    sb = sd.textbbox((lx, ly + 170), sub, font=font_sub)
    sd.text((lx + (tw - (sb[2]-sb[0])) // 2, ly + 180), sub, font=font_sub, fill=BLUE)
    return banner


def make_round(master, size):
    """Circular crop of the master for ic_launcher_round."""
    img = master.resize((size, size), Image.LANCZOS).copy()
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, size - 1, size - 1], fill=255)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(img, (0, 0), mask)
    # neon ring around the circle
    d = ImageDraw.Draw(out)
    d.ellipse([2, 2, size - 3, size - 3], outline=CYAN, width=max(1, size // 48))
    return out


def main():
    master = make_master(1024)
    master.save(os.path.join(IMG_DIR, "nexora_logo.png"))
    wm = make_wordmark(master)
    wm.save(os.path.join(IMG_DIR, "nexora_wordmark.png"))

    densities = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    res = os.path.join(ROOT, "android", "app", "src", "main", "res")
    for folder, px in densities.items():
        out_dir = os.path.join(res, folder)
        os.makedirs(out_dir, exist_ok=True)
        master.resize((px, px), Image.LANCZOS).save(os.path.join(out_dir, "ic_launcher.png"))
        make_round(master, px).save(os.path.join(out_dir, "ic_launcher_round.png"))

    print("Logo assets written to:", IMG_DIR)
    print("Launcher icons written under:", res)


if __name__ == "__main__":
    main()
