#!/usr/bin/env python3
"""產生新美術各場地的貼圖（全部原創、程式生成），輸出到 art/hd/field/。

平原的草、土、石、木、葉在 art/hd/plains/（由 tools/art_sample 的樣張轉出），各場地共用。
每公尺 32 像素；地面貼圖一張鋪 4 公尺、可無縫連接。每種材質只用少數幾階顏色，才有像素畫的樣子。
用法：python3 tools/sprite_baker/hd_field_textures.py，之後開編輯器（或 --headless --import）匯入。
"""
from pathlib import Path
import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "art" / "hd" / "field"
PX = 32
N = PX * 4
PAL = {
    "snow": ["8f9fc4", "a9b8d8", "c3cfe6", "d6dfee", "e4eaf4", "f2f5fa"],
    "litter": ["2a2c24", "3a3a28", "4e4a2e", "665630", "84683a", "a88a4c"],
    "moss": ["1f3a30", "2c5038", "3f6a3c", "5a8442", "86a24c", "b4be5e"],
    "sand": ["6a5648", "8a7058", "a88c6a", "c0a47c", "d6bd94", "ead6b0"],
    "bed": ["2c3a40", "3c4c4e", "50605c", "68756a", "848c7a", "a4a68e"],
    "pine": ["14302f", "1c4238", "28563f", "3a6e46", "5a8a4c", "8aac5a"],
    "reed": ["3a4a34", "566a3c", "7a8a48", "a2a458", "c8bc70", "7a4a30"],
    "fern": ["1c3e34", "2a5a3c", "3c7844", "5a9648", "8ab452", "b8d068"],
    "dry": ["5a4a44", "7a6450", "9c8460", "bca478", "d6c69c", "f2f5fa"],
}


def noise(rng, n, cells):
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


def save(name, pal, shade, alpha=None):
    lut = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in PAL[pal]], np.uint8)
    rgb = lut[np.clip(shade, 0, 5).astype(int)]
    a = np.full(shade.shape, 255, np.uint8) if alpha is None else np.where(alpha, 255, 0).astype(np.uint8)
    OUT.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.dstack([rgb, a])).save(OUT / f"{name}.png")


def speckle(rng, img, count, widths, hi, lo):
    """小石子、落葉：一條亮的，下面一條暗的"""
    for _ in range(count):
        x, y = rng.integers(0, N, 2); w = rng.integers(*widths)
        cols = np.arange(x, x + w) % N
        img[y, cols] = rng.choice(hi)
        img[(y + 1) % N, cols] = lo


rng = np.random.default_rng(23)

# 雪：大片平滑的明暗，加上風吹出來的短橫紋與亮點
f = fbm(rng, N, 3, 2)
s = 3 + (f > 0.55) - (f < 0.22) + 0.0
for _ in range(70):
    x, y = rng.integers(0, N, 2); w = rng.integers(4, 12)
    s[y, np.arange(x, x + w) % N] = 2; s[(y - 1) % N, np.arange(x + 1, x + w - 1) % N] = 5
for _ in range(60):
    s[tuple(rng.integers(0, N, 2))] = 5
save("snow", "snow", s)

# 林地：腐葉土，上面有落葉與青苔（青苔另外一張，著色器依位置混）
f = fbm(rng, N, 5); s = 1 + (f > 0.45) + (f > 0.78) + 0.0
speckle(rng, s, 420, (1, 4), [3, 3, 4, 4, 5], 0)
save("litter", "litter", s)
f = fbm(rng, N, 5); s = 2 + (f > 0.6) - (f < 0.35) + 0.0
speckle(rng, s, 520, (1, 3), [3, 4, 4], 1)
save("moss", "moss", s)

# 河灘沙石、河床
f = fbm(rng, N, 4); s = 3 + (f > 0.62) - (f < 0.3) + 0.0
speckle(rng, s, 260, (2, 5), [4, 5, 5], 1)
save("sand", "sand", s)
f = fbm(rng, N, 6); s = 2 + (f > 0.6) - (f < 0.35) + 0.0
speckle(rng, s, 300, (2, 6), [3, 4, 4], 0)
save("bed", "bed", s)

# 針葉枝（1.5 公尺見方的貼片）：幾層往下垂的枝條；snow 版上緣積雪
M = 48
for name, snowy in (("needle", False), ("needle_snow", True)):
    r2 = np.random.default_rng(5)
    sh = np.zeros((M, M)); al = np.zeros((M, M), bool); cap = np.zeros((M, M), bool)
    for t, (y0, half) in enumerate(((8, 11), (17, 16), (26, 21), (35, 17))):
        for x in range(-half, half + 1):
            droop = int(abs(x) * 0.42 + r2.integers(0, 2)); depth = int(9 - abs(x) * 0.22 + r2.integers(-2, 3))
            xi = M // 2 + x
            for k in range(max(2, depth)):
                y = y0 + droop + k
                if 0 <= y < M:
                    al[y, xi] = True; cap[y, xi] = snowy and k < 2 + (r2.random() > 0.6)
                    sh[y, xi] = 3 - (k > 2) - (k > 5) + (k == 0) + ((x * 3 + k) % 5 == 0)
    save(name, "pine", sh, al)
    if snowy:
        im = np.array(Image.open(OUT / f"{name}.png"))
        im[cap, :3] = [228, 234, 244]
        im[cap & (np.indices((M, M)).sum(0) % 5 == 0), :3] = [195, 207, 230]
        Image.fromarray(im).save(OUT / f"{name}.png")


def blades(name, pal, W, H, cnt, hh, top, seed, lean=0.35, tip=None):
    r3 = np.random.default_rng(seed)
    sh = np.zeros((H, W)); al = np.zeros((H, W), bool)
    for b in range(cnt):
        x = W * (0.2 + 0.6 * r3.random()); ln = r3.uniform(-lean, lean); h = int(PX * hh * r3.uniform(0.55, 1))
        for k in range(min(h, H - 1)):
            xi = int(np.clip(x + ln * k * k / max(1, h), 0, W - 1)); al[H - 1 - k, xi] = True; sh[H - 1 - k, xi] = top * k / h
        if tip is not None and b % 2:
            for dy in range(5):
                yy = min(H - 1, max(0, H - 1 - h) + dy)
                for dx in (0, 1):
                    al[yy, min(W - 1, xi + dx)] = True; sh[yy, min(W - 1, xi + dx)] = tip
    save(name, pal, sh, al)


blades("reed", "reed", 24, 48, 10, 1.35, 4, 3, 0.22, 5)
blades("dry", "dry", 24, 24, 8, 0.55, 4, 4)
# 蕨：從中間往兩邊彎的羽狀葉
W = H = 24
sh = np.zeros((H, W)); al = np.zeros((H, W), bool)
for ln in (-1.0, -0.62, -0.25, 0.2, 0.6, 1.0):
    for k in np.linspace(0, 1, 26):
        x = W / 2 + ln * 11 * k; y = H - 1 - 17 * np.sin(k * 2.3) * (1 - 0.35 * abs(ln))
        for d in range(-2, 3):
            if abs(d) <= 2.4 * (1 - k) + 0.5 and int(k * 25) % 2 == abs(d) % 2 or d == 0:
                xi, yi = int(np.clip(x, 0, W - 1)), int(np.clip(y + d, 0, H - 1))
                al[yi, xi] = True; sh[yi, xi] = 1 + 3 * k - (d > 0)
save("fern", "fern", sh, al)
print("ok")

# ---------------------------------------------------------------------------
# 攻城戰（art/hd/siege/）：石牆、鋪石、屋瓦由樣張的色階貼圖上色，城旗另外畫
# ---------------------------------------------------------------------------
SRC = Path(__file__).resolve().parents[2] / "art" / "sample" / "tex_32"
SIEGE = OUT.parent / "siege"
SIEGE.mkdir(parents=True, exist_ok=True)
# 樣張的材質編號 → 顏色（草 0 = 牆上的青苔、石 2、屋瓦 4）
LUT = {0: ["383f4a", "4c5658", "646e68", "7f8878", "9c9f88", "bcb79c"],
       2: ["3a3c50", "545868", "747684", "959296", "b6aea6", "d8ccb8"],
       4: ["33202e", "4e2a36", "6e383c", "8e4c46", "ac6a52", "c88c66"]}
for name in ("wall", "cobble", "roof"):
    src = np.array(Image.open(SRC / f"{name}.png").convert("RGBA"))
    out = np.zeros_like(src); out[..., 3] = 255
    for row, cols in LUT.items():
        lut = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in cols], np.uint8)
        m = src[..., 0] == row
        out[m, :3] = lut[np.clip(src[..., 1][m], 0, 5)]
    Image.fromarray(out).save(SIEGE / f"{name}.png")
# 城旗 1.5 × 2.75 公尺：灰階（著色器乘上守方顏色），透明度 191 的像素是金色圖案，不染色。下緣燕尾
W, H = 48, 88
yy, xx = np.mgrid[0:H, 0:W]
sh = np.full((H, W), 200.0) - 26 * ((xx // 6) % 3 == 1) + 24 * ((xx // 6) % 4 == 3)
al = yy < H - 1 - np.maximum(0, 16 - np.abs(xx - W // 2))
gold = np.zeros((H, W), bool)
for k in range(3):       # 三道人字紋
    d = yy - (24 + k * 14) - np.abs(xx - W / 2 + 0.5) * 0.6
    gold |= (d >= 0) & (d < 5) & (np.abs(xx - W / 2 + 0.5) < 15)
edge = (xx < 2) | (xx >= W - 2) | (yy < 3) | (yy > H - 4 - np.maximum(0, 16 - np.abs(xx - W // 2)))
rgb = np.repeat(sh[..., None], 3, 2).astype(np.uint8)
rgb[gold | edge] = [226, 178, 92]
rgb[gold & ((xx + yy) % 7 == 0)] = [255, 216, 130]
a = np.where(al, np.where(gold | edge, 191, 255), 0).astype(np.uint8)
Image.fromarray(np.dstack([rgb, a])).save(SIEGE / "banner.png")
print("siege ok")
