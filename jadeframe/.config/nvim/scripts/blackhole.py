#!/usr/bin/env python3
"""Render the dashboard black hole as Braille dot art.

Each Braille character is a 2x4 grid of dots, so a COLS x ROWS block of text
holds a (2*COLS) x (4*ROWS) image: far more detail than plain ASCII. The scene
is drawn procedurally (no source image), dithered to 1 bit and packed into
U+2800.. characters. Math symbols are sprinkled over the empty sky.

  python3 scripts/blackhole.py                 # writes lua/art/blackhole.lua
  python3 scripts/blackhole.py --cols 70 -o -  # print a smaller one
"""
import argparse
import math
import os
import random

from PIL import Image

BLANK = "⠀"  # empty Braille cell: keeps rows a solid rectangle
SYMBOLS = "∫∑π∞∂∇φλ√θΔ∮εℏΩ"
EQUATION = "r = 2GM/c²      e^(iπ) + 1 = 0"


def render(w, h, seed=3):
    """Grayscale scene, w x h dots. Units: shadow radius = 1."""
    rnd = random.Random(seed)
    s = h * 0.19                        # shadow radius in dots
    cx, cy = w * 0.5, h * 0.5
    tilt = math.radians(-7)             # disk tilt (like the reference JPEG)
    ct, st = math.cos(tilt), math.sin(tilt)
    k = 0.13                            # disk flattening (viewing angle)
    r_in, r_out = 1.45, 6.2             # disk inner / outer radius
    img = Image.new("L", (w, h), 0)
    px = img.load()
    for y in range(h):
        for x in range(w):
            u, v = (x + 0.5 - cx) / s, (y + 0.5 - cy) / s
            r = math.hypot(u, v)
            th = math.atan2(v, u)
            # disk-plane coordinates
            du, dv = u * ct + v * st, -u * st + v * ct
            rho = math.hypot(du, dv / k)
            phi = math.atan2(dv / k, du)

            val = 0.0
            # photon ring: thin, bright, right at the shadow's edge
            val += 0.95 * math.exp(-((r - 1.03) / 0.035) ** 2)
            # lensed back of the disk: hugs the shadow, thick over the top and
            # under the bottom, thin at the sides where it joins the disk
            sv = abs(math.sin(th))
            if r > 1.0:
                hw = 0.06 + 0.42 * sv ** 2.2
                val += 1.15 * math.exp(-(r - 1.03) / hw) * (0.20 + 0.80 * sv ** 1.6) * (1.0 + 0.2 * math.cos(th))
            # accretion disk
            if r_in < rho < r_out:
                t = (rho - r_in) / (r_out - r_in)
                d = 1.3 * (1 - t) ** 1.25
                d *= 0.72 + 0.28 * math.sin(11 * math.log(rho) + 3 * phi)  # streaks
                d *= 1.0 - 0.30 * (du / rho)                                # doppler: left side brighter
                d *= min(1.0, (rho - r_in) / 0.25)                          # soft inner edge
                behind = dv < 0 and r < 1.0                                 # far side hidden by the hole
                if not behind:
                    val = max(val, d)
            # faint spiral wisps further out (fade in, no hard edge)
            rw = math.hypot(du, dv / 0.40)
            ramp = min(1.0, max(0.0, (rw - 2.4) / 1.4))
            if ramp > 0:
                pw = math.atan2(dv / 0.40, du)
                arm = max(0.0, math.cos(2 * (pw - 1.7 * math.log(rw))))
                val += ramp * arm ** 12 * 0.26 * math.exp(-(rw - 3.0) / 3.2)
            # the shadow itself: only the near side of the disk crosses it
            if r < 1.0 and not (dv >= 0 and r_in < rho < r_out):
                val = 0.0
            # stars
            if val < 0.03 and r > 1.4 and rnd.random() < 0.0035:
                val = 0.85
            px[x, y] = int(max(0.0, min(1.0, val)) * 255)
    return img


def to_braille(img):
    bw = img.convert("1", dither=Image.Dither.FLOYDSTEINBERG)
    b = bw.load()
    w, h = img.size
    bits = [(0, 0, 0x01), (0, 1, 0x02), (0, 2, 0x04), (1, 0, 0x08),
            (1, 1, 0x10), (1, 2, 0x20), (0, 3, 0x40), (1, 3, 0x80)]
    rows = []
    for ry in range(h // 4):
        row = []
        for rx in range(w // 2):
            code = 0
            for ox, oy, bit in bits:
                if b[rx * 2 + ox, ry * 4 + oy]:
                    code |= bit
            row.append(chr(0x2800 + code))
        rows.append(row)
    return rows


def sprinkle(rows, seed=11):
    """Put math symbols on empty sky, away from the hole and from each other."""
    rnd = random.Random(seed)
    H, W = len(rows), len(rows[0])
    taken = []

    def empty(y, x):
        for yy in range(max(0, y - 1), min(H, y + 2)):
            for xx in range(max(0, x - 2), min(W, x + 3)):
                if rows[yy][xx] != BLANK:
                    return False
        return True

    for sym in SYMBOLS:
        for _ in range(400):
            y, x = rnd.randrange(H), rnd.randrange(1, W - 1)
            # keep out of the central band where the black hole is
            if abs(x - W / 2) < W * 0.20 and abs(y - H / 2) < H * 0.36:
                continue
            if any(abs(y - ty) < 3 and abs(x - tx) < 9 for ty, tx in taken):
                continue
            if empty(y, x):
                rows[y][x] = sym
                taken.append((y, x))
                break
    return rows


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    ap = argparse.ArgumentParser()
    ap.add_argument("--cols", type=int, default=100)
    ap.add_argument("--rows", type=int, default=0, help="default: cols * 0.26")
    ap.add_argument("--no-symbols", action="store_true")
    ap.add_argument("--no-equation", action="store_true")
    ap.add_argument("-o", "--out", default=os.path.join(here, "..", "lua", "art", "blackhole.lua"),
                    help="Lua module to write, or - for plain text on stdout")
    a = ap.parse_args()
    rows_n = a.rows or round(a.cols * 0.26)
    rows = to_braille(render(a.cols * 2, rows_n * 4))
    if not a.no_symbols:
        rows = sprinkle(rows)
    lines = ["".join(r) for r in rows]
    if not a.no_equation:
        pad = (a.cols - len(EQUATION)) // 2
        lines.append(BLANK * a.cols)
        lines.append(BLANK * pad + EQUATION + BLANK * (a.cols - pad - len(EQUATION)))
    text = "\n".join(lines)
    if a.out == "-":
        print(text)
        return
    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    with open(a.out, "w", encoding="utf-8") as f:
        f.write("-- Generated by scripts/blackhole.py: edit the script and rerun it.\n")
        f.write("return [==[\n" + text + "\n]==]\n")
    print(f"wrote {a.out} ({a.cols}x{len(lines)})")


if __name__ == "__main__":
    main()
