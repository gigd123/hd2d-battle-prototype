#!/usr/bin/env python3
"""產生美術樣張的場景貼圖（全部原創、程式生成），三種像素大小各一套。

貼圖存的是「色階編號」不是顏色：R = 色票列（草、土、石…，見 ROWS），G = 第幾階（0 暗～5 亮），A = 透明度。
真正的顏色在 art_sample.gd 的 PALETTES，換配色不用重畫貼圖。每張貼圖鋪 4 公尺、可無縫連接。
用法：python3 tools/art_sample/gen_textures.py
"""
from pathlib import Path
import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "art" / "sample"
ROWS = ["grass", "dirt", "stone", "wood", "roof", "leaf", "plaster", "flower", "rock"]
R = {n: i for i, n in enumerate(ROWS)}


def noise(rng, n, cells):
    """可無縫連接的平滑雜訊，值 0～1"""
    g = rng.random((cells, cells))
    t = np.arange(n) * cells / n
    i = t.astype(int); f = t - i; f = f * f * (3 - 2 * f)
    a, b = g[i][:, i], g[i][:, (i + 1) % cells]
    c, d = g[(i + 1) % cells][:, i], g[(i + 1) % cells][:, (i + 1) % cells]
    fx, fy = f[None, :], f[:, None]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def fbm(rng, n, cells, octs=3):
    v = sum(noise(rng, n, min(n, cells * 2 ** o)) * 0.5 ** o for o in range(octs))
    return (v - v.min()) / (v.max() - v.min())


def save(px, name, row, shade, alpha=None):
    shade = np.clip(shade, 0, 5).astype(np.uint8)
    row = np.broadcast_to(np.asarray(row, np.uint8), shade.shape)
    a = np.full(shade.shape, 255, np.uint8) if alpha is None else np.where(alpha, 255, 0).astype(np.uint8)
    d = OUT / f"tex_{px}"; d.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.dstack([row, shade, np.zeros_like(shade), a])).save(d / f"{name}.png")


def bricks(rng, n, px, rows, per_row, jitter):
    """錯縫石磚：回傳每塊的亂數值、是否灰縫、是否上緣、下緣"""
    val = np.zeros((n, n)); gap = np.zeros((n, n), bool); top = gap.copy(); bot = gap.copy()
    ys = np.round(np.linspace(0, n, rows + 1)).astype(int)
    for r in range(rows):
        base = np.linspace(0, n, per_row + 1)[:-1] + (n / per_row / 2 if r % 2 else 0)
        xs = np.sort(np.round(base + rng.uniform(-jitter, jitter, per_row) * n / per_row).astype(int) % n)
        for k in range(per_row):
            x0, x1 = xs[k], xs[(k + 1) % per_row]
            cols = np.arange(x0, x1 if x1 > x0 else x1 + n) % n
            y0, y1 = ys[r], ys[r + 1]
            val[y0:y1, cols] = rng.random()
            gap[y0, cols] = True; gap[y0:y1, cols[0]] = True
            top[y0 + 1, cols[1:]] = True; bot[y1 - 1, cols[1:]] = True
    return val, gap, top & ~gap, bot & ~gap


for px in (16, 24, 32):
    n = px * 4
    rng = np.random.default_rng(7)
    blades = max(3, px // 6)
    # 草地：底色兩三階大色塊，加短草撇
    g = 2 + (fbm(rng, n, 4) > 0.55) + 0.0
    for _ in range(int(n * n / (7 * blades))):
        x, y = rng.integers(0, n, 2); s = rng.choice([1, 3, 4], p=[.45, .35, .2]); h = rng.integers(2, blades + 1)
        for k in range(h):
            g[(y - k) % n, (x + (k == h - 1) * rng.choice([-1, 0, 1])) % n] = s if k else 1
    save(px, "grass", R["grass"], g)
    # 土路：碎石與車轍色塊
    f = fbm(rng, n, 5); d = 2 + (f > 0.6) - (f < 0.32) + 0.0
    for _ in range(int(n * n / 60)):
        x, y = rng.integers(0, n, 2); w = rng.integers(1, max(2, px // 10) + 1)
        d[y % n, np.arange(x, x + w) % n] = 4; d[(y + 1) % n, np.arange(x, x + w) % n] = 1
    save(px, "dirt", R["dirt"], d)
    # 石牆、鋪石
    for name, rows, per, jit in (("wall", 10, 5, .12), ("cobble", 9, 8, .22)):
        v, gap, top, bot = bricks(rng, n, px, rows, per, jit)
        f = fbm(rng, n, 8)
        s = 2 + (v > 0.62) + (f > .78) - (f < .2) + top * 1 - bot * 1
        s = np.where(gap, 0 if name == "wall" else 1, s)
        row = np.full((n, n), R["stone"], np.uint8)
        if name == "wall":      # 牆角長一點苔
            moss = fbm(rng, n, 6) > .80
            row = np.where(moss & ~gap, R["grass"], row); s = np.where(moss & ~gap, 1 + top, s)
        save(px, name, row, s)
    # 岩石
    f = fbm(rng, n, 6, 4); save(px, "rock", R["rock"], np.floor(f * 4.2) + 0.6)
    # 木板（橫向走）
    w = np.zeros((n, n)); ys = np.round(np.linspace(0, n, 17)).astype(int)
    for k in range(16):
        y0, y1 = ys[k], ys[k + 1]; w[y0:y1] = 2 + (rng.random() > .55)
        grain = noise(rng, n, 8)[y0:y1] ; w[y0:y1] += (grain > .72) * 1 - (grain < .22) * 1
        w[y0] = 0; w[y0 + 1] += 1
        x = rng.integers(0, n); w[y0:y1, x] = 0
    save(px, "wood", R["wood"], w)
    # 屋瓦（往下疊的木瓦片）
    rf = np.zeros((n, n)); ys = np.round(np.linspace(0, n, 13)).astype(int); per = 12
    for k in range(12):
        y0, y1 = ys[k], ys[k + 1]; off = n / per / 2 * (k % 2); h = y1 - y0
        for q in range(per):
            x0, x1 = int(round(q * n / per + off)), int(round((q + 1) * n / per + off)); cols = np.arange(x0, x1) % n
            s = 2 + (rng.random() > .6) - (rng.random() > .85)
            rf[y0:y1, cols] = s; rf[y0, cols] = s - 2; rf[y1 - 1, cols] = s + 1; rf[y0:y1, cols[0]] = 0
    save(px, "roof", R["roof"], rf)
    # 灰泥牆
    f = fbm(rng, n, 5, 4); save(px, "plaster", R["plaster"], 3 + (f > .7) - (f < .3) - (f < .15))
    # 樹葉團（1.2 公尺一張的貼片，圓形邊緣參差）
    m = int(px * 1.5); yy, xx = np.mgrid[0:m, 0:m]; sh = np.zeros((m, m)); al = np.zeros((m, m), bool)
    order = sorted(rng.random((int(26), 2)).tolist(), key=lambda p: -p[1])
    for i, (u, vv) in enumerate(order):
        a = u * 2 * np.pi; r = np.sqrt(vv) * .34 * m
        cx, cy = m / 2 + np.cos(a) * r, m / 2 + np.sin(a) * r * .9
        rad = m * rng.uniform(.10, .15)
        dd = np.hypot(xx - cx, (yy - cy) * 1.15) + rng.uniform(-.8, .8, (m, m))
        q = dd < rad; al |= q
        sh[q] = 2; sh[q & (yy - cy + (xx - cx) * .5 < -rad * .25)] = 3 + (i % 3 == 0); sh[q & (yy - cy > rad * .45)] = 1
    save(px, "leaf", R["leaf"], sh, al)
    # 草叢、花、蘆葦（貼片 0.75 公尺寬）
    for name, cnt, hh, fl in (("tuft", 11, .55, 0), ("flower", 7, .5, 1), ("reed", 9, 1.35, 0)):
        W, H = int(px * .75), int(px * (1.5 if name == "reed" else .75))
        sh = np.zeros((H, W)); al = np.zeros((H, W), bool); row = np.full((H, W), R["grass"], np.uint8)
        for b in range(cnt):
            x = W * (.2 + .6 * rng.random()); lean = rng.uniform(-.35, .35); h = int(px * hh * rng.uniform(.55, 1))
            for k in range(min(h, H - 1)):
                xi = int(np.clip(x + lean * k * k / max(1, h), 0, W - 1)); al[H - 1 - k, xi] = True; sh[H - 1 - k, xi] = 1 + 3 * k / h
            if fl or (name == "reed" and b % 2):
                y0 = H - 1 - min(h, H - 2); r = R["flower"] if fl else R["wood"]
                for dy, dx in ((0, 0), (0, 1), (-1, 0), (1, 0)) if fl else ((0, 0), (1, 0), (2, 0), (3, 0)):
                    yy2, xx2 = np.clip(y0 + dy, 0, H - 1), np.clip(xi + dx, 0, W - 1)
                    al[yy2, xx2] = True; row[yy2, xx2] = r; sh[yy2, xx2] = (b % 3) * 2 if fl else 2
        save(px, name, row, sh, al)
print("ok")
