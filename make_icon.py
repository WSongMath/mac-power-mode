#!/usr/bin/env python3
"""Generate the icon for Mac 电源模式.app (needs Pillow)."""
import math
import os
import shutil
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFilter

S = 2048  # draw large, downsample for smooth edges
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "icon.icns")
TMP = "/tmp/mac-power-mode-icon.iconset"


def lerp(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def rounded_mask(size, box, radius):
    m = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(m)
    d.rounded_rectangle(box, radius=radius, fill=255)
    return m


def main():
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))

    # --- rounded-square background with vertical gradient + shadow ---
    pad = int(S * 0.095)
    box = (pad, pad, S - pad, S - pad)
    radius = int(S * 0.185)

    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle((box[0], box[1] + int(S * 0.018), box[2], box[3] + int(S * 0.018)),
                         radius=radius, fill=(0, 0, 0, 120))
    shadow = shadow.filter(ImageFilter.GaussianBlur(int(S * 0.025)))
    img.alpha_composite(shadow)

    mask = rounded_mask(S, box, radius)
    grad = Image.new("RGB", (S, S))
    gd = ImageDraw.Draw(grad)
    top, bottom = (37, 99, 235), (15, 23, 42)  # blue -> deep navy
    for y in range(S):
        t = min(1.0, max(0.0, (y - box[1]) / max(1, box[3] - box[1])))
        gd.line([(0, y), (S, y)], fill=lerp(top, bottom, t))
    bg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    bg.paste(grad, (0, 0), mask)

    # subtle top highlight
    hi = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    hd = ImageDraw.Draw(hi)
    hd.rounded_rectangle((box[0], box[1], box[2], box[1] + int(S * 0.20)),
                         radius=radius, fill=(255, 255, 255, 28))
    hi.putalpha(Image.composite(hi.getchannel("A"), Image.new("L", (S, S), 0), mask))
    # simple soft top sheen (avoid overcomplicating)
    bg.alpha_composite(hi)
    img.alpha_composite(bg)

    d = ImageDraw.Draw(img)
    white = (248, 250, 252, 255)
    light = (226, 232, 240, 255)
    screen_fill = (10, 18, 36, 255)
    moon = (253, 224, 71, 255)
    green = (52, 211, 153, 255)

    # --- laptop screen ---
    sx0, sy0, sx1, sy1 = int(S * 0.255), int(S * 0.285), int(S * 0.745), int(S * 0.640)
    d.rounded_rectangle((sx0, sy0, sx1, sy1), radius=int(S * 0.045), fill=white)
    ix0, iy0, ix1, iy1 = sx0 + int(S * 0.026), sy0 + int(S * 0.026), sx1 - int(S * 0.026), sy1 - int(S * 0.026)
    d.rounded_rectangle((ix0, iy0, ix1, iy1), radius=int(S * 0.026), fill=screen_fill)

    # --- moon on the screen (crescent) ---
    cx, cy, r = int(S * 0.405), int(S * 0.455), int(S * 0.085)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=moon)
    # cut a crescent using an offset ellipse in screen colour
    ox, oy, orr = cx + int(r * 0.55), cy - int(r * 0.30), int(r * 0.92)
    d.ellipse((ox - orr, oy - orr, ox + orr, oy + orr), fill=screen_fill)

    # little stars
    for (px, py, r2) in [(0.505, 0.385, 0.010), (0.455, 0.335, 0.007), (0.560, 0.440, 0.006)]:
        x, y = int(S * px), int(S * py)
        d.ellipse((x - int(S * r2), y - int(S * r2), x + int(S * r2), y + int(S * r2)), fill=white)

    # --- wifi symbol on the screen ---
    wcx, wcy = int(S * 0.625), int(S * 0.565)
    d.ellipse((wcx - int(S * 0.016), wcy - int(S * 0.016),
               wcx + int(S * 0.016), wcy + int(S * 0.016)), fill=green)
    for rr in (0.045, 0.085, 0.125):
        rad = int(S * rr)
        d.arc((wcx - rad, wcy - rad, wcx + rad, wcy + rad),
              start=225, end=315, fill=white, width=int(S * 0.017))

    # --- laptop base ---
    bx0, by0, bx1, by1 = int(S * 0.175), int(S * 0.665), int(S * 0.825), int(S * 0.735)
    d.rounded_rectangle((bx0, by0, bx1, by1), radius=int(S * 0.028), fill=light)
    # darker lip / notch at the front centre
    d.rounded_rectangle((int(S * 0.445), by0, int(S * 0.555), by0 + int(S * 0.018)),
                        radius=int(S * 0.009), fill=(100, 116, 139, 255))

    # --- downsample with LANCZOS ---
    img = img.resize((1024, 1024), Image.LANCZOS)

    if os.path.isdir(TMP):
        shutil.rmtree(TMP)
    os.makedirs(TMP)
    specs = [
        ("icon_16x16.png", 16), ("icon_16x16@2x.png", 32),
        ("icon_32x32.png", 32), ("icon_32x32@2x.png", 64),
        ("icon_128x128.png", 128), ("icon_128x128@2x.png", 256),
        ("icon_256x256.png", 256), ("icon_256x256@2x.png", 512),
        ("icon_512x512.png", 512), ("icon_512x512@2x.png", 1024),
    ]
    for name, size in specs:
        img.resize((size, size), Image.LANCZOS).save(os.path.join(TMP, name))

    subprocess.run(["iconutil", "-c", "icns", TMP, "-o", OUT], check=True)
    print("wrote", OUT)


if __name__ == "__main__":
    sys.exit(main())
