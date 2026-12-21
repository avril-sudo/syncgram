"""Syncgram app icon generator.

Draws a 1024x1024 icon from geometry (no external art): periwinkle gradient
sampled from the Syncthekey Qt logo, a white paper plane, and a sync ring
echoing the same orbit. Renders at 4x and downsamples for clean edges.
"""

import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter

ROOT = r"C:\Users\Professional\Desktop\123"
SYNC_DIR = os.path.join(ROOT, "syncgram")
NG_ASSETS = os.path.join(
    ROOT, "Nicegram-iOS-master", "Telegram", "Telegram-iOS", "AppIcons.xcassets"
)

SS = 4
SIZE = 1024
S = SIZE * SS


def P(x, y):
    return (x * SS, y * SS)


def gradient():
    # logo.png sampled: top-left ~ (108,132,248), bottom-right ~ (86,115,239)
    c0 = (112, 137, 250)
    c1 = (86, 115, 239)
    img = Image.new("RGB", (S, S))
    px = img.load()
    for y in range(S):
        fy = y / (S - 1)
        for x in range(0, S, SS):
            t = 0.5 * (x / (S - 1)) + 0.5 * fy
            r = int(c0[0] + (c1[0] - c0[0]) * t)
            g = int(c0[1] + (c1[1] - c0[1]) * t)
            b = int(c0[2] + (c1[2] - c0[2]) * t)
            for k in range(SS):
                if x + k < S:
                    px[x + k, y] = (r, g, b)
    # soft radial lift near the top-left, like the logo's bevel
    glow = Image.new("L", (S, S), 0)
    gd = ImageDraw.Draw(glow)
    for i in range(12):
        rr = int(S * (0.62 - i * 0.045))
        cx, cy = P(330, 230)
        gd.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=int(8 + i * 5))
    glow = glow.filter(ImageFilter.GaussianBlur(S * 0.03))
    white = Image.new("RGB", (S, S), (255, 255, 255))
    img = Image.composite(white, img, glow.point(lambda v: int(v * 0.55)))
    return img.convert("RGBA")


def arc_polygon(cx, cy, r, thickness, start_deg, end_deg, steps=160):
    """Polygon for an annular arc from start to end (degrees, CCW, y flipped)."""
    outer, inner = [], []
    for i in range(steps + 1):
        a = math.radians(start_deg + (end_deg - start_deg) * i / steps)
        outer.append((cx + (r + thickness / 2) * math.cos(a), cy - (r + thickness / 2) * math.sin(a)))
        inner.append((cx + (r - thickness / 2) * math.cos(a), cy - (r - thickness / 2) * math.sin(a)))
    return outer + inner[::-1]


def arrow_head(cx, cy, r, tip_deg, size, direction=1):
    """Clean arrowhead sitting on the ring, pointing along travel.

    tip_deg is where the tip sits on radius r; direction -1 = clockwise
    (angle decreasing), +1 = counter-clockwise. The base sits `size` behind
    the tip along the ring, so the arc must end at base_deg().
    """
    sweep = math.degrees(size / r) * (-direction)
    base_deg = tip_deg - sweep
    tip_a = math.radians(tip_deg)
    base_a = math.radians(base_deg)
    tip = (cx + r * math.cos(tip_a), cy - r * math.sin(tip_a))
    bc = (cx + r * math.cos(base_a), cy - r * math.sin(base_a))
    half = size * 0.60
    rx, ry = math.cos(base_a), -math.sin(base_a)
    p1 = (bc[0] + rx * half, bc[1] + ry * half)
    p2 = (bc[0] - rx * half, bc[1] - ry * half)
    return [tip, p1, p2], base_deg


def render_icon(scale_art=1.0):
    img = gradient()
    cx, cy = 512, 512

    # --- sync ring behind the plane -------------------------------------
    ring = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    rd = ImageDraw.Draw(ring)
    R = 334 * scale_art
    TH = 46 * scale_art
    head = 72 * scale_art
    top_head, top_base = arrow_head(cx, cy, R, 60, head, direction=-1)
    bottom_head, bottom_base = arrow_head(cx, cy, R, 240, head, direction=-1)
    # two clockwise arcs; they finish just under the arrowhead bases
    top = arc_polygon(cx, cy, R, TH, 178, top_base + 1.0)
    bottom = arc_polygon(cx, cy, R, TH, 358, bottom_base + 1.0)
    rd.polygon([P(x, y) for x, y in top], fill=(255, 255, 255, 235))
    rd.polygon([P(x, y) for x, y in bottom], fill=(255, 255, 255, 235))
    rd.polygon([P(x, y) for x, y in top_head], fill=(255, 255, 255, 255))
    rd.polygon([P(x, y) for x, y in bottom_head], fill=(255, 255, 255, 255))

    # --- plane -----------------------------------------------------------
    k = scale_art
    N = (512 + (806 - 512) * k, 512 + (322 - 512) * k)
    L = (512 + (222 - 512) * k, 512 + (512 - 512) * k)
    M = (512 + (452 - 512) * k, 512 + (588 - 512) * k)
    V = (512 + (470 - 512) * k, 512 + (648 - 512) * k)
    B = (512 + (604 - 512) * k, 512 + (778 - 512) * k)
    wing = [N, L, M]
    fin = [N, V, B]

    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    off = 16 * SS
    for poly in (wing, fin):
        sd.polygon([(x * SS, y * SS + off) for x, y in poly], fill=(22, 28, 96, 90))
    shadow = shadow.filter(ImageFilter.GaussianBlur(18 * SS))
    img = Image.alpha_composite(img, shadow)

    plane = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    pd = ImageDraw.Draw(plane)
    pd.polygon([P(x, y) for x, y in wing], fill=(255, 255, 255, 255))
    pd.polygon([P(x, y) for x, y in fin], fill=(232, 238, 255, 255))
    img = Image.alpha_composite(img, ring)
    img = Image.alpha_composite(img, plane)

    return img.resize((SIZE, SIZE), Image.LANCZOS).convert("RGB")


def save_icon(path, source, size=None, mode=None):
    im = source
    if size and im.size != (size, size):
        im = im.resize((size, size), Image.LANCZOS)
    if mode == "RGBA":
        im = im.convert("RGBA")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.save(path, "PNG")


def main():
    icon = render_icon()
    save_icon(os.path.join(SYNC_DIR, "assets", "syncgram-icon-1024.png"), icon)
    print("preview icon ->", os.path.join(SYNC_DIR, "assets", "syncgram-icon-1024.png"))
    if "--install-assets" in sys.argv:
        # primary + watch
        save_icon(os.path.join(NG_ASSETS, "PrimaryIcon.appiconset", "PrimaryIcon.png"), icon)
        wdir = os.path.join(ROOT, "Nicegram-iOS-master", "Telegram", "WatchApp", "tgwatch Watch App", "Assets.xcassets", "AppIcon.appiconset")
        if os.path.isdir(wdir):
            save_icon(os.path.join(wdir, "AppIcon.png"), icon)
        # alternate icons: every 120/180 pair, opaque RGBA
        inapp = os.path.join(NG_ASSETS, "InAppIcons")
        for d in sorted(os.listdir(inapp)):
            p = os.path.join(inapp, d)
            if not os.path.isdir(p):
                continue
            for sub in os.listdir(p):
                sp = os.path.join(p, sub)
                if not os.path.isdir(sp):
                    continue
                for f in os.listdir(sp):
                    if not f.endswith(".png"):
                        continue
                    fp = os.path.join(sp, f)
                    w, h = Image.open(fp).size
                    save_icon(fp, icon, size=w, mode="RGBA")
        print("installed into", NG_ASSETS)


if __name__ == "__main__":
    main()
