#!/usr/bin/env python3
"""paintwall: turn any wallpaper into an oil painting or an anime background.

    python paintwall.py wall.jpg                     # oil, writes wall-oil.png
    python paintwall.py wall.jpg --style anime       # anime, writes wall-anime.png
    python paintwall.py wall.jpg -o out.png --brush 1.5 --relief 0.6

Needs numpy and OpenCV (Arch: python-numpy python-opencv). Runs offline on the CPU.

How it works
  1. A structure tensor finds which way the edges flow at every pixel.
  2. An anisotropic Kuwahara filter averages along that flow and never across an
     edge, which gives flat dabs with crisp borders (Kyprianidis et al., 2009).
  3. oil:   bristle noise is dragged along the same flow and lit from the top left.
     anime: light is pulled into soft steps, colour is lifted, thin lines and a
            little glow are added.
"""
import argparse, pathlib, sys, time
import cv2
import numpy as np


def flow(img, sigma):
    """Edge tangent angle and anisotropy (0 flat, 1 strongly directed)."""
    gx = cv2.Sobel(img, cv2.CV_32F, 1, 0, ksize=3)
    gy = cv2.Sobel(img, cv2.CV_32F, 0, 1, ksize=3)
    e, g, f = (gx * gx).sum(2), (gy * gy).sum(2), (gx * gy).sum(2)
    # A wide blur fills calm areas such as sky with the direction of what surrounds them.
    fine = [cv2.GaussianBlur(c, (0, 0), sigma) for c in (e, g, f)]
    wide = [cv2.GaussianBlur(c, (0, 0), sigma * 7) for c in (e, g, f)]
    e, g, f = [a + .06 * b + 1e-9 for a, b in zip(fine, wide)]
    d = np.sqrt((e - g) ** 2 + 4 * f * f)
    l1, l2 = (e + g + d) / 2, (e + g - d) / 2
    phi = .5 * np.arctan2(2 * f, e - g) + np.pi / 2
    return phi.astype(np.float32), ((l1 - l2) / (l1 + l2 + 1e-9)).astype(np.float32)


def kuwahara(img, phi, aniso, radius, q=8.0, rings=4, strip=480):
    """Anisotropic Kuwahara, eight sectors, worked in strips to keep memory low."""
    h, w = img.shape[:2]
    samples = [(0.0, 0.0)]
    for r in range(1, rings + 1):
        n = 8 * r if r < 3 else 16
        samples += [(r / rings * np.cos(t), r / rings * np.sin(t)) for t in (np.arange(n) + .5 * (r % 2)) * 2 * np.pi / n]
    centres = np.arange(8) * np.pi / 4
    out = np.empty_like(img)
    a = (radius * np.clip(1 + aniso, .5, 2)).astype(np.float32)
    b = (radius * np.clip(1 / (1 + aniso), .5, 2)).astype(np.float32)
    ca, sa = np.cos(phi), np.sin(phi)
    for y0 in range(0, h, strip):
        y1 = min(h, y0 + strip)
        s = slice(y0, y1)
        yy, xx = np.mgrid[y0:y1, 0:w].astype(np.float32)
        m = np.zeros((8, y1 - y0, w, 3), np.float32)
        v = np.zeros((8, y1 - y0, w), np.float32)
        tot = np.zeros(8, np.float32)
        for u, t in samples:
            du, dv = np.float32(u) * a[s], np.float32(t) * b[s]
            c = cv2.remap(img, xx + du * ca[s] - dv * sa[s], yy + du * sa[s] + dv * ca[s],
                          cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT_101)
            c2 = (c * c).sum(2)
            rr = u * u + t * t
            if rr == 0:
                ws = np.full(8, .125)
            else:
                d = np.abs((np.arctan2(t, u) - centres + np.pi) % (2 * np.pi) - np.pi)
                ws = np.clip(1 - d / (np.pi / 3), 0, 1) * np.exp(-1.6 * rr)
            for k in np.flatnonzero(ws > .02):
                wk = float(ws[k])
                m[k] += wk * c
                v[k] += wk * c2
                tot[k] += wk
        num, den = np.zeros_like(m[0]), np.zeros_like(v[0])
        for k in range(8):
            mk = m[k] / tot[k]
            var = np.maximum(v[k] / tot[k] - (mk * mk).sum(2), 0)
            wk = 1 / (1 + (255 * np.sqrt(var) * .5) ** q + 1e-12)
            wk = np.maximum(wk, 1e-18)
            num += mk * wk[..., None]
            den += wk
        out[s] = num / den[..., None]
    return out


def bristles(shape, phi, length, width, seed=3):
    """Noise dragged along the flow: the streaks a brush leaves."""
    h, w = shape
    rng = np.random.default_rng(seed)
    n = rng.random((int(h / width) + 2, int(w / width) + 2), np.float32)
    n = cv2.resize(n, (w, h), interpolation=cv2.INTER_CUBIC)
    vx, vy = np.cos(phi), np.sin(phi)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    acc, step = n.copy(), max(1.0, length / 14)
    for sign in (1, -1):
        px, py = xx.copy(), yy.copy()
        ox, oy = vx * sign, vy * sign
        for _ in range(14):
            px += ox * step
            py += oy * step
            nx = cv2.remap(vx, px, py, cv2.INTER_NEAREST, borderMode=cv2.BORDER_REFLECT_101)
            ny = cv2.remap(vy, px, py, cv2.INTER_NEAREST, borderMode=cv2.BORDER_REFLECT_101)
            flip = np.where(nx * ox + ny * oy < 0, -1, 1).astype(np.float32)
            ox, oy = nx * flip, ny * flip
            acc += cv2.remap(n, px, py, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT_101)
    acc -= cv2.GaussianBlur(acc, (0, 0), width * 7)
    return acc / (acc.std() + 1e-6)


def saturate(img, k):
    g = (img @ np.array([.114, .587, .299], np.float32))[..., None]
    return np.clip(g + (img - g) * k, 0, 1)


def oil(img, s, brush, relief):
    phi, an = flow(img, 3.2 * s * brush)
    p = kuwahara(img, phi, an, 9 * s * brush)              # broad dabs
    phi2, an2 = flow(p, 2.4 * s)
    p = kuwahara(.8 * p + .2 * img, phi2, an2, 4.5 * s)    # smaller brush on top
    st = bristles(img.shape[:2], phi, 42 * s * brush, 2.3 * s)
    big = bristles(img.shape[:2], phi, 90 * s * brush, 9 * s, seed=8)
    hgt = .75 * st + .55 * big
    lit = cv2.Sobel(hgt, cv2.CV_32F, 1, 0, ksize=3) + cv2.Sobel(hgt, cv2.CV_32F, 0, 1, ksize=3)
    lit = np.clip(lit / (lit.std() + 1e-6), -2.6, 2.6)
    lum = p.mean(2)
    body = .45 + .55 * lum                                 # thick paint in the lights
    p = p * (1 + .050 * relief * (big * (1.25 - lum))[..., None])   # pigment varies per stroke, less in the whites
    p = p + (.030 * relief * lit * body)[..., None]
    return saturate(np.clip(p, 0, 1), 1.10)


def anime(img, s, brush, relief):
    phi, an = flow(img, 2.6 * s)
    p = kuwahara(img, phi, an, 6.5 * s * brush)
    phi, an = flow(p, 2.6 * s)
    p = kuwahara(p, phi, an, 4 * s * brush)
    lab = cv2.cvtColor(p.astype(np.float32), cv2.COLOR_BGR2LAB)
    L, step = lab[..., 0], 100 / 11
    near = np.round(L / step) * step                        # soft cel steps
    lab[..., 0] = .35 * L + .65 * (near + step / 2 * np.tanh((L - near) * .55))
    p = saturate(np.clip(cv2.cvtColor(lab, cv2.COLOR_LAB2BGR), 0, 1), 1.24)
    g = cv2.cvtColor(p.astype(np.float32), cv2.COLOR_BGR2GRAY)
    d = cv2.GaussianBlur(g, (0, 0), .9 * s) - .985 * cv2.GaussianBlur(g, (0, 0), 1.7 * s)
    line = np.clip(1 + np.tanh((d + .004) * 60), 0, 1)
    p *= (1 - .38 * relief * (1 - line))[..., None]
    glow = cv2.GaussianBlur(np.clip(p - .72, 0, 1), (0, 0), 22 * s)
    return np.clip(1 - (1 - p) * (1 - .9 * glow), 0, 1)


def main():
    a = argparse.ArgumentParser(description="Repaint a wallpaper as oil or anime.")
    a.add_argument("image", type=pathlib.Path)
    a.add_argument("-o", "--out", type=pathlib.Path)
    a.add_argument("--style", choices=("oil", "anime"), default="oil")
    a.add_argument("--brush", type=float, default=1.0, help="brush size, 0.5 fine to 2 bold")
    a.add_argument("--relief", type=float, default=1.0, help="bristle or line strength, 0 to 2")
    a.add_argument("--width", type=int, help="resize to this width first")
    o = a.parse_args()
    raw = cv2.imdecode(np.fromfile(o.image, np.uint8), cv2.IMREAD_COLOR) if o.image.is_file() else None
    if raw is None:
        sys.exit(f"paintwall: cannot read {o.image}")
    if o.width:
        raw = cv2.resize(raw, (o.width, round(raw.shape[0] * o.width / raw.shape[1])), interpolation=cv2.INTER_AREA)
    t = time.time()
    img = raw.astype(np.float32) / 255
    s = raw.shape[1] / 2560                                 # same look at any resolution
    res = (oil if o.style == "oil" else anime)(img, s, o.brush, o.relief)
    out = o.out or o.image.with_name(f"{o.image.stem}-{o.style}.png")
    ext = out.suffix if out.suffix.lower() in (".jpg", ".jpeg", ".webp") else ".png"
    ok, buf = cv2.imencode(ext, (res * 255 + .5).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 90] if ext in (".jpg", ".jpeg") else [])
    buf.tofile(out)
    print(f"{out}  {raw.shape[1]}x{raw.shape[0]}  {time.time() - t:.0f} s")


if __name__ == "__main__":
    main()
