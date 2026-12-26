#!/usr/bin/env python3
"""產生城鎮、城堡、村莊實景（scripts/settlement）用的貼圖，輸出到 art/hd/town/。全部原創、程式生成。

跟戰場同一個規格：每公尺 32 像素、一張 128×128 鋪 4 公尺、每種材質只用少數幾階顏色。
decor_*.png 是貼在牆上的小圖（窗、門、招牌、作物），透明底；每一格的位置寫在 town_kit.gd 的 DECOR，兩邊要一起改。
用法：python3 tools/sprite_baker/town_textures.py，之後開編輯器（或 --headless --import）匯入。
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[2] / "art" / "hd" / "town"
PX = 32
N = PX * 4
PAL = {
    "slate": ["2b3340", "3a4656", "4a5a6e", "5b6d82", "6f8196", "8e9dab"],
    "thatch": ["3e3222", "584830", "74603e", "8c754c", "a28a5c", "bca674"],
    "timber": ["261f1b", "3a2f28", "4e4036", "625246", "786658", "8e7c6c"],
    "mud": ["3e3026", "544234", "685242", "7a6250", "8c7460", "a48c74"],
    "plaster": ["8c8068", "a89c80", "bfb395", "d0c6aa", "ddd4bb", "e9e2cd"],
    "stone": ["4a4644", "68635e", "827d75", "989389", "aca79b", "c2bdb0"],
    "pave": ["48433d", "655f57", "7c766b", "908a7e", "a39d90", "b6b1a4"],
    "soil": ["33271e", "46362a", "5a4635", "6e5742", "846b52", "9c8266"],
    "hay": ["6e5628", "8c7034", "a88a44", "c2a456", "d8bf70", "ecd88e"],
    "plank": ["2e2622", "443832", "5a4b41", "705f52", "887666", "a3917e"],
    "tile": ["1f2226", "30343a", "434950", "565d64", "6b7278", "858b8e"],
    "brick": ["45433f", "65615b", "837e76", "9b968c", "b0aba0", "c6c0b4"],
    "redwall": ["4e241c", "743529", "8f4334", "a05040", "b06250", "c07c68"],
    "water": ["1c3438", "28484c", "36605f", "467674", "64948c", "a4c4b4"],
    "ice": ["56666e", "687a82", "7c8e95", "92a3a8", "aebcbe", "dfe8e8"],
    "metal": ["2c2f33", "44494e", "5a6067", "6d747b", "828a91", "9aa2a8"],
    "redbrick": ["2f1a16", "4e2a22", "66382c", "7c4636", "905644", "a56c56"],
    "felt": ["7a705e", "958a74", "aea28a", "c0b49b", "cfc4ac", "dfd6c1"],
    "adobe": ["7c6044", "997a56", "b08f68", "bf9e76", "ccae88", "dabf9c"],
    "sandstone": ["6c5640", "8c7254", "a48866", "b59a76", "c4ab88", "d5bf9e"],
    "gold": ["4c3414", "785426", "a07632", "bc9142", "d2ac5a", "ecd08a"],
    "slab": ["2c2a28", "42403d", "575450", "6b6863", "807c76", "989389"],
    "crag": ["46464a", "5e5e60", "75746f", "8a8880", "9e9a90", "b4aea2"],
    "cloth": ["8f8468", "aa9e80", "c2b798", "d4caac", "e2dac0", "efe9d6"],
}


def hexes(name):
    return np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in PAL[name]], np.uint8)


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


def save(name, pal, shade):
    OUT.mkdir(parents=True, exist_ok=True)
    rgb = hexes(pal)[np.clip(shade, 0, 5).astype(int)]
    Image.fromarray(np.dstack([rgb, np.full(shade.shape, 255, np.uint8)])).save(OUT / f"{name}.png")


def shingles(rng, rows, per, jitter=0):
    """往下疊的瓦片：每片自己的深淺，上緣是上一排的影子，下緣亮邊"""
    s = np.zeros((N, N)); ys = np.round(np.linspace(0, N, rows + 1)).astype(int)
    for k in range(rows):
        y0, y1 = ys[k], ys[k + 1]
        edge = np.linspace(0, N, per + 1)[:-1] + N / per / 2 * (k % 2) + rng.uniform(-jitter, jitter, per)
        xs = np.round(edge).astype(int)
        for q in range(per):
            x1 = xs[q + 1] if q + 1 < per else xs[0] + N
            c = np.arange(xs[q], x1) % N
            v = 2 + (rng.random() > .55) - (rng.random() > .72) + (rng.random() > .92)
            low = rng.integers(0, 2)
            s[y0:y1, c] = v; s[y0:y0 + 1 + (rng.random() > .5), c] = 0
            s[y1 - 1 - low, c] = v + 1; s[y0 + 1:y1, c[0]] = max(v - 2, 0)
    return s


def bricks(rng, rows, per, jitter):
    val = np.zeros((N, N)); gap = np.zeros((N, N), bool); top = gap.copy(); bot = gap.copy()
    ys = np.round(np.linspace(0, N, rows + 1)).astype(int)
    for r in range(rows):
        base = np.linspace(0, N, per + 1)[:-1] + (N / per / 2 if r % 2 else 0)
        xs = np.sort(np.round(base + rng.uniform(-jitter, jitter, per) * N / per).astype(int) % N)
        for k in range(per):
            x0, x1 = xs[k], xs[(k + 1) % per]
            c = np.arange(x0, x1 if x1 > x0 else x1 + N) % N
            y0, y1 = ys[r], ys[r + 1]
            val[y0:y1, c] = rng.random()
            gap[y0, c] = True; gap[y0:y1, c[0]] = True
            top[y0 + 1, c[1:]] = True; bot[y1 - 1, c[1:]] = True
    return val, gap, top & ~gap, bot & ~gap


rng = np.random.default_rng(41)
save("slate", "slate", shingles(rng, 14, 11, 2))
save("shake", "plank", shingles(rng, 7, 13, 3))

# 茅草：順著坡往下的草桿，每隔一段一層
s = 2 + (fbm(rng, N, 6) > .6) - (fbm(rng, N, 6) < .3) + 0.0
for _ in range(1500):
    x, y = rng.integers(0, N, 2); h = rng.integers(5, 15)
    s[np.arange(y, y + h) % N, x] = rng.choice([1, 1, 3, 4, 5], p=[.3, .15, .3, .2, .05])
for y in (0, 43, 86):
    for x in range(N):
        d = int(rng.integers(0, 4)); s[(y + d) % N, x] = 0; s[(y + d + 1) % N, x] = 1
save("thatch", "thatch", s)

# 灰泥：大片平，幾處斑駁、裂紋
f = fbm(rng, N, 5, 4); s = 3 + (f > .66) - (f < .30) - (f < .14) + 0.0
for _ in range(7):
    x, y = rng.integers(0, N, 2)
    for _ in range(rng.integers(8, 22)):
        s[y % N, x % N] = 1; y += 1; x += rng.integers(-1, 2)
save("plaster", "plaster", s)

# 毛石牆（民房一樓、矮牆）與大塊琢石（領主大廳、主堡、城牆）
for name, rows, per, jit in (("rubble", 13, 9, .3), ("ashlar", 8, 5, .14)):
    v, gap, top, bot = bricks(rng, rows, per, jit); f = fbm(rng, N, 7)
    s = 2 + (v > .55) + (v > .88) - (v < .14) + (f > .8) - (f < .18) + top * 1 - bot * 1
    save(name, "stone", np.where(gap, 1 if name == "ashlar" else 0, s))

# 木樑：借戰場木頭的紋路，換成灰褐色
a = np.asarray(Image.open(OUT.parent / "plains" / "wood.png").convert("L").resize((N, N), Image.NEAREST)).astype(float)
save("timber", "timber", np.digitize(a, np.percentile(a, [4, 20, 50, 80, 96])))

# 踩實的泥土：大塊深淺很接近，散一點小石子和踩痕
f = fbm(rng, N, 4, 4); s = 2 + (f > .56) - (f < .24) + 0.0
for _ in range(110):
    x, y = rng.integers(0, N, 2); w = rng.integers(2, 6)
    s[y, np.arange(x, x + w) % N] = 1
for _ in range(70):
    x, y = rng.integers(0, N, 2); w = rng.integers(1, 4); c = np.arange(x, x + w) % N
    s[y, c] = 5 if w > 1 else 4; s[(y + 1) % N, c] = 0 if w > 2 else 1
save("mud", "mud", s)

# 鋪石街道：圓角的石塊
yy, xx = np.mgrid[0:N, 0:N]; pts = []
for r in range(12):
    for c in range(11):
        pts.append((((c + .5 * (r % 2) + rng.uniform(-.16, .16)) * N / 11) % N, (r + .5 + rng.uniform(-.14, .14)) * N / 12))
pts = np.array(pts)
dx = np.abs(xx[..., None] - pts[:, 0]); dx = np.minimum(dx, N - dx)
dy = yy[..., None] - pts[:, 1]; dyw = np.where(np.abs(dy) > N / 2, dy - np.sign(dy) * N, dy)
dist = np.hypot(dx, dyw * 1.1); o = np.argsort(dist, axis=2)
d0 = np.take_along_axis(dist, o[..., :1], 2)[..., 0]; d1 = np.take_along_axis(dist, o[..., 1:2], 2)[..., 0]
who = o[..., 0]; tone = rng.random(len(pts))[who]; oy = np.take_along_axis(dyw, o[..., :1], 2)[..., 0]
s = 2 + (tone > .5) + (tone > .85) - (tone < .15) + (oy < -2.6) - (oy > 3.2)
save("pave", "pave", np.where(d1 - d0 < 1.5, 0 + (tone > .6), s))

# 犁過的田：一條一條的壟（沿 x）
f = fbm(rng, N, 7); ridge = np.sin(yy / N * 2 * np.pi * 5 + (f - .5) * 1.6)
s = 2 + (ridge > .25) + (ridge > .8) - (ridge < -.45) - (ridge < -.85) + 0.0
s[rng.random((N, N)) > .965] = 4
save("soil", "soil", s)

s = 2 + (fbm(rng, N, 6) > .55) - (fbm(rng, N, 6) < .3) + 0.0
for _ in range(1400):
    x, y = rng.integers(0, N, 2); w = rng.integers(3, 9); sl = rng.integers(-1, 2)
    for k in range(w):
        s[(y + (k * sl) // 3) % N, (x + k) % N] = rng.choice([1, 3, 4, 5], p=[.3, .3, .3, .1])
save("hay", "hay", s)

# 風化的木板（直向走，牆板、門板用）
s = np.zeros((N, N)); xs = np.round(np.linspace(0, N, 15)).astype(int)
for k in range(14):
    x0, x1 = xs[k], xs[k + 1]; s[:, x0:x1] = 2 + (rng.random() > .5) - (rng.random() > .8)
    g = noise(rng, N, 8)[:, x0:x1]; s[:, x0:x1] += (g > .7) * 1 - (g < .25) * 1
    s[:, x0] = 0; s[:, x0 + 1] += 1; y = rng.integers(0, N); s[y, x0:x1] = 0
save("plank", "plank", s)
f = fbm(rng, N, 4); s = 3 + (f > .6) - (f < .35) + 0.0
s[(xx % 4 == 0) & (yy % 2 == 0)] -= 1
save("cloth", "cloth", s)

# ---------------------------------------------------------------------------
# 貼在牆上的小圖
# ---------------------------------------------------------------------------
W0, W1, W2, W3 = (38, 28, 24), (66, 50, 40), (92, 72, 56), (122, 98, 76)
G0, G1, G2 = (24, 30, 40), (44, 58, 74), (86, 108, 124)
S0, S1, S2, S3 = (78, 74, 70), (120, 115, 106), (156, 151, 140), (192, 187, 174)
I0, I1 = (30, 30, 36), (74, 76, 86)


def sheet():
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0)); return im, ImageDraw.Draw(im)


def lattice(d, x0, y0, x1, y1):
    d.rectangle((x0, y0, x1, y1), fill=G1)
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if (x + y) % 6 == 0 or (x - y) % 6 == 0:
                d.point((x, y), fill=I0)
            elif (x * 3 + y * 5) % 23 < 3 or (y - y0) < 4 and (x - x0) < 5:
                d.point((x, y), fill=G2)


def leafs(d, x0, y0, x1, y1):       # 一扇木板窗／門板
    d.rectangle((x0, y0, x1, y1), fill=W2)
    for x in range(x0, x1 + 1, 4):
        d.line((x, y0, x, y1), fill=W1)
    d.line((x0, y0, x1, y0), fill=W3); d.rectangle((x0, y0, x1, y1), outline=W0)
    for y in (y0 + 4, y1 - 4):
        d.line((x0 + 1, y, x1 - 1, y), fill=I1)


im, d = sheet()
# 0: 木框格子窗 30×38
d.rectangle((0, 0, 29, 37), fill=W1, outline=W0); lattice(d, 3, 3, 26, 33); d.line((14, 3, 14, 33), fill=W1); d.line((15, 3, 15, 33), fill=W0)
d.line((3, 17, 26, 17), fill=W1); d.rectangle((0, 34, 29, 37), fill=W2, outline=W0)
# 1: 有百葉的窗 62×38
for a, b in ((32, 46), (79, 93)):
    leafs(d, a, 2, b, 36)
d.rectangle((47, 0, 78, 37), fill=W1, outline=W0); lattice(d, 50, 3, 75, 33); d.line((62, 3, 62, 33), fill=W1); d.rectangle((47, 34, 78, 37), fill=W2, outline=W0)
# 2: 小窗 22×24
d.rectangle((96, 0, 117, 23), fill=W1, outline=W0); d.rectangle((99, 3, 114, 20), fill=G0); d.line((106, 3, 106, 20), fill=W1); d.line((99, 11, 114, 11), fill=W1)


def pointed(d, x0, y0, x1, y1, fill):       # 尖拱形
    w = x1 - x0; cx = (x0 + x1) / 2; h = w * .95
    for y in range(y0, y1 + 1):
        t = min(1.0, (y - y0) / h); half = w / 2 * np.sqrt(max(0.0, 1 - (1 - t) ** 1.7))
        d.line((round(cx - half), y, round(cx + half), y), fill=fill)


# 3: 石框雙尖拱窗 40×58（大廳、主堡）
pointed(d, 0, 42, 39, 99, S0); pointed(d, 1, 43, 38, 98, S3); pointed(d, 4, 47, 35, 95, S1)
for a in (6, 21):
    pointed(d, a, 54, a + 12, 94, G0); pointed(d, a + 1, 56, a + 11, 94, G1)
    for y in range(58, 94):
        for x in range(a + 1, a + 12):
            if (x + y) % 5 == 0 or (x - y) % 5 == 0:
                d.point((x, y), fill=I0)
d.ellipse((17, 49, 22, 54), fill=G1, outline=S0); d.rectangle((0, 96, 39, 99), fill=S3, outline=S0)
# 4: 箭孔 14×40
d.rectangle((44, 42, 57, 81), fill=S2, outline=S0); d.rectangle((49, 46, 52, 77), fill=I0); d.rectangle((46, 58, 55, 60), fill=I0)
# 5: 石框小窗 26×34
d.rectangle((60, 42, 85, 75), fill=S3, outline=S0); d.rectangle((64, 46, 81, 71), fill=G0); lattice(d, 65, 47, 80, 70); d.line((72, 46, 72, 71), fill=S2)
# 6: 爬藤 40×60（牆面綠意）
r2 = np.random.default_rng(9)
for _ in range(170):
    y = int(r2.integers(42, 102)); half = 5 + (y - 42) * .24; x = 107 + r2.normal(0, half * .5)
    c = [(34, 58, 38), (52, 82, 46), (78, 108, 56), (104, 128, 66)][int(r2.integers(0, 4))]
    if 88 <= x < 125:
        d.rectangle((int(x), y, int(x) + 2, y + 1), fill=c)
im.save(OUT / "decor_window.png")

im, d = sheet()


def studs(d, xs, ys):
    for x in xs:
        for y in ys:
            d.point((x, y), fill=I1); d.point((x + 1, y), fill=I0)


# 0: 木門 40×68
d.rectangle((0, 0, 39, 67), fill=W1, outline=W0); d.rectangle((4, 4, 35, 67), fill=W2)
for x in range(4, 36, 5):
    d.line((x, 4, x, 67), fill=W0); d.line((x + 1, 4, x + 1, 67), fill=W3)
for y in (14, 50):
    d.rectangle((4, y, 30, y + 3), fill=I0); d.line((4, y, 30, y), fill=I1)
d.ellipse((29, 34, 33, 38), outline=I0, fill=I1); d.line((4, 4, 35, 4), fill=W0)
# 1: 尖拱雙開大門 78×96（大廳、主堡）
pointed(d, 44, 0, 121, 95, S0); pointed(d, 45, 1, 120, 95, S3); pointed(d, 49, 6, 116, 95, S1); pointed(d, 53, 11, 112, 95, W0); pointed(d, 54, 12, 111, 95, W2)
px = im.load()
for y in range(12, 96):
    for x in range(54, 112):
        if px[x, y][:3] == W2:
            if (x - 54) % 6 == 0: px[x, y] = W1 + (255,)
            elif (x - 54) % 6 == 1: px[x, y] = W3 + (255,)
            if x in (82, 83): px[x, y] = I0 + (255,)
            if y in (40, 41, 42, 74, 75, 76): px[x, y] = (I1 if y in (40, 74) else I0) + (255,)
studs(d, range(58, 110, 7), (41, 75)); d.ellipse((76, 56, 80, 61), outline=I1); d.ellipse((86, 56, 90, 61), outline=I1)
im.save(OUT / "decor_door.png")

im, d = sheet()
GO, GD = (206, 164, 76), (142, 104, 44)


def board(x, y):
    d.rectangle((x, y, x + 27, y + 27), fill=W2, outline=W0); d.rectangle((x + 2, y + 2, x + 25, y + 25), outline=W1)


# 招牌 28×28：0 劍（武器店）1 盾（防具店）2 酒杯（酒館）3 馬蹄鐵（馬商）4 麥穗（市集／雜貨）
board(0, 0); d.line((7, 20, 20, 7), fill=S3, width=2); d.line((6, 15, 12, 21), fill=GO, width=2); d.point((5, 22), fill=GD)
board(32, 0); d.polygon([(38, 6), (53, 6), (53, 14), (46, 22), (38, 14)], fill=(52, 84, 142), outline=GO); d.line((46, 7, 46, 20), fill=GO)
board(64, 0); d.rectangle((71, 8, 81, 21), fill=GO, outline=GD); d.rectangle((71, 6, 81, 9), fill=S3); d.arc((79, 10, 87, 18), -90, 90, fill=GO, width=2)
board(96, 0); d.arc((102, 6, 117, 23), 130, 50, fill=S3, width=3)
board(0, 32); d.line((13, 38, 13, 54), fill=GD)
for k in range(5):
    d.line((13, 40 + k * 3, 8, 37 + k * 3), fill=GO, width=2); d.line((13, 40 + k * 3, 18, 37 + k * 3), fill=GO, width=2)
# 5: 靶 32×32
for r, c in ((15, W1), (14, (214, 204, 178)), (11, (160, 58, 46)), (8, (214, 204, 178)), (5, (160, 58, 46)), (2, GO)):
    d.ellipse((48 - r, 48 - r, 47 + r, 47 + r), fill=c)
# 6: 鐘面 40×40
d.ellipse((66, 32, 105, 71), fill=S0); d.ellipse((68, 34, 103, 69), fill=(224, 216, 194), outline=GD)
for k in range(12):
    a = k * np.pi / 6; d.point((85.5 + np.sin(a) * 14, 51.5 - np.cos(a) * 14), fill=I0); d.point((85.5 + np.sin(a) * 13, 51.5 - np.cos(a) * 13), fill=I0)
d.line((85, 51, 85, 40), fill=I0, width=2); d.line((85, 51, 93, 56), fill=I0, width=2)
# 7: 盾徽 30×36（原創：藍底金色三道麥穗紋）
d.polygon([(0, 76), (29, 76), (29, 94), (15, 111), (0, 94)], fill=(44, 72, 128), outline=GO); d.line((3, 90, 14, 81, 26, 90), fill=GO, width=2); d.line((3, 97, 14, 88, 26, 97), fill=GO, width=2)
# 8: 掛著的蔬果攤貨 60×24：一格一格不同顏色
r3 = np.random.default_rng(4)
for k, (a, b) in enumerate((((150, 48, 40), (196, 84, 58)), ((188, 140, 54), (224, 184, 92)), ((74, 108, 52), (118, 150, 74)), ((164, 96, 48), (206, 140, 78)))):
    x0 = 34 + k * 16; d.rectangle((x0, 76, x0 + 15, 99), fill=W1)
    for y in range(78, 98, 4):
        for x in range(x0 + 1, x0 + 14, 4):
            d.rectangle((x, y, x + 3, y + 3), fill=a); d.rectangle((x + 1, y, x + 2, y + 1), fill=b)
    d.rectangle((x0, 76, x0 + 15, 99), outline=W0)
im.save(OUT / "decor_sign.png")

# 作物：三排，各 128 寬可左右接：0 菜（高 20）、1 麥（高 40）、2 高的豆架（高 48）
sh = np.zeros((N, N, 4), np.uint8); r4 = np.random.default_rng(12)
GR = [(36, 62, 38), (54, 88, 46), (82, 116, 56), (120, 146, 74)]
WH = [(86, 64, 32), (122, 94, 44), (156, 124, 60), (186, 156, 88)]


def put(x, y, c):
    if 0 <= y < N: sh[y, int(x) % N] = c + (255,)


for k in range(9):                                      # 菜：一團一團
    cx = k * N / 9 + 7
    for _ in range(90):
        a, r = r4.random() * np.pi, r4.random() ** .5
        x, y = cx + np.cos(a) * r * 6.5, 19 - np.sin(a) * r * 14 * r4.uniform(.7, 1)
        c = GR[min(3, int((19 - y) / 5 + r4.random() * 1.3))]
        put(x, int(y), c); put(x + 1, int(y), c)
for _ in range(330):                                    # 麥
    x, h, l = r4.random() * N, r4.integers(24, 39), r4.uniform(-.12, .12)
    for j in range(h):
        put(x + l * j, 63 - j, WH[0 if j < 6 else (1 if j < h - 9 else 2 + (j % 3 == 0))])
        if j > h - 9: put(x + l * j + 1, 63 - j, WH[2])
for k in range(8):                                      # 豆架
    cx = k * 16 + 8
    for j in range(46): put(cx, 119 - j, W2)
    for _ in range(85):
        y = r4.integers(0, 44); x = cx + r4.normal(0, 3.4)
        c = GR[int(r4.integers(0, 4))]; put(x, 119 - y, c); put(x + 1, 119 - y, c); put(x, 118 - y, c)
Image.fromarray(sh).save(OUT / "decor_crop.png")

# ---------------------------------------------------------------------------
# B 國（東方）：筒瓦、青磚、朱紅牆、水面、格子窗與大門。自己的亂數，不動上面的圖
# ---------------------------------------------------------------------------
rb = np.random.default_rng(77)
# 筒瓦：一條條順著坡往下（每條 8 像素），每 11 像素左右疊一片
s = np.zeros((N, N)); prof = [0, 2, 3, 4, 4, 3, 2, 1]
for c in range(N // 8):
    off = int(rb.integers(0, 3)); tone = rb.random(12)
    for y in range(N):
        r, m = (y + off) * 12 // N % 12, (y + off) % N * 12 % N // 12
        for x in range(8):
            v = prof[x] + (tone[r] > .8) - (tone[r] < .2)
            s[y, c * 8 + x] = 0 if x == 0 else (v - 2 if m == 0 else v)
save("tile", "tile", s)
v, gap, top, bot = bricks(rb, 18, 8, .06); f = fbm(rb, N, 6)
s = 2 + (v > .5) + (v > .86) - (v < .16) + (f > .78) - (f < .2) + top * (v > .6)
save("brick", "brick", np.where(gap, 1, s))
# 朱紅抹灰的城牆：幾處剝落露出磚
v, gap, top, bot = bricks(rb, 16, 7, .06); f = fbm(rb, N, 5, 4)
s = 2 + (f > .5) + (f > .74) - (f < .26) + 0.0
bare = f < .20
save("redwall", "redwall", np.where(bare, np.where(gap, 0, 1 + (v > .5)), s))
f = fbm(rb, N, 5); s = 1 + (f > .4) + (f > .62) + 0.0
for _ in range(60):
    x, y = rb.integers(0, N, 2); s[y, np.arange(x, x + rb.integers(3, 9)) % N] = rb.choice([3, 4, 5], p=[.6, .3, .1])
save("water", "water", s)

RD, R1, R2, PA = (74, 26, 22), (122, 42, 34), (152, 60, 46), (196, 182, 148)
im, d = sheet()
# 0: 朱紅格子窗 44×34
d.rectangle((0, 0, 43, 33), fill=R1, outline=RD); d.rectangle((3, 3, 40, 30), fill=PA)
for x in range(6, 40, 5): d.line((x, 3, x, 30), fill=RD)
for y in range(7, 30, 6): d.line((3, y, 40, y), fill=RD)
d.line((21, 0, 21, 33), fill=R1); d.line((22, 0, 22, 33), fill=RD); d.line((1, 1, 42, 1), fill=R2)
# 1: 直櫺木窗 36×30（農舍、營房）
d.rectangle((48, 0, 83, 29), fill=W1, outline=W0); d.rectangle((51, 3, 80, 26), fill=G0)
for x in range(53, 80, 4): d.rectangle((x, 3, x + 1, 26), fill=W2)
d.rectangle((48, 26, 83, 29), fill=W2, outline=W0)
# 2: 匾額 38×20
d.rectangle((88, 0, 125, 19), fill=GD, outline=RD); d.rectangle((91, 3, 122, 16), fill=(30, 40, 58))
for x in (95, 104, 113): d.line((x, 6, x + 5, 6), fill=GO); d.line((x + 1, 9, x + 4, 9), fill=GO); d.line((x, 12, x + 5, 12), fill=GO)
# 3: 朱紅雙開大門 64×76，金色門釘
d.rectangle((0, 38, 63, 113), fill=RD, outline=(40, 16, 14)); d.rectangle((4, 42, 30, 113), fill=R1); d.rectangle((33, 42, 59, 113), fill=R1)
for x0 in (4, 33):
    d.line((x0, 42, x0, 113), fill=R2)
    for x in range(x0 + 4, x0 + 25, 6):
        for y in (50, 60, 90, 100): d.rectangle((x, y, x + 1, y + 1), fill=GO)
d.ellipse((24, 72, 29, 78), outline=GO); d.ellipse((34, 72, 39, 78), outline=GO)
# 4: 農舍雙扇板門 40×66
d.rectangle((68, 38, 107, 103), fill=W1, outline=W0)
for x0 in (71, 88):
    d.rectangle((x0, 42, x0 + 16, 103), fill=W2)
    for x in range(x0, x0 + 17, 4): d.line((x, 42, x, 103), fill=W0)
    for y in (52, 90): d.line((x0, y, x0 + 16, y), fill=W3)
d.line((87, 42, 87, 103), fill=W0)
im.save(OUT / "decor_east.png")
print("ok")

# ---------------------------------------------------------------------------
# C 國（伊斯卡爾王國）：結冰的池面，裂紋是幾條折線
# ---------------------------------------------------------------------------
rc = np.random.default_rng(91)
f = fbm(rc, N, 4); s = 1 + (f > .36) + (f > .58) + (f > .8) + 0.0
for _ in range(9):
    x, y = rc.integers(0, N, 2).astype(float); a = rc.random() * 6.28
    for _k in range(int(rc.integers(3, 6))):
        a += rc.normal(0, .5)
        for _i in range(int(rc.integers(8, 22))):
            x += np.cos(a); y += np.sin(a); s[int(y) % N, int(x) % N] = 5
save("ice", "ice", s)

# ---------------------------------------------------------------------------
# E 國（艾森哈特王國）：立縫鐵皮屋頂（每 0.5 公尺一道縫、幾塊鏽斑）與紅磚
# ---------------------------------------------------------------------------
re_ = np.random.default_rng(113)
f = fbm(re_, N, 5, 4); s = np.zeros((N, N))
for c in range(N // 16):
    s[:, c * 16:c * 16 + 16] = 2 + (re_.random() > .6) - (re_.random() > .85)
s += (f > .62) * 1.0 - (f < .28)
for y in (0, 61):
    s[y] = 1; s[y + 1] += 1                       # 橫向接縫
s[:, ::16] = 0; s[:, 1::16] = 4; s[:, 2::16] = 1   # 立起來的縫：亮邊與影子
save("metal", "metal", s)
im = np.array(Image.open(OUT / "metal.png")); g = fbm(re_, N, 9, 4); streak = noise(re_, N, 32) * .5 + g * .5
rust = (g > .76) & (streak > .5)
for lv, col in ((0, (58, 38, 30)), (1, (86, 54, 38)), (2, (112, 72, 50)), (3, (130, 88, 62))):
    m = rust & (np.clip(s, 0, 3).astype(int) == lv); im[m, :3] = col
Image.fromarray(im).save(OUT / "metal.png")
v, gap, top, bot = bricks(re_, 20, 8, .05); f = fbm(re_, N, 5)
save("redbrick", "redbrick", np.where(gap, 0, 2 + (v > .5) + (v > .85) - (v < .2) + (f > .75) - (f < .22)))

# ---------------------------------------------------------------------------
# 蠻族四群：毛氈、土坯抹泥、沙岩磚、鎏金銅片、石板屋頂；圖騰、氈門、織帶、綠洲的木格窗與棕櫚葉（全部原創）
# ---------------------------------------------------------------------------
rt = np.random.default_rng(151)
# 毛氈：纖維一團一團，沒有明顯方向
f = fbm(rt, N, 7, 4); g = fbm(rt, N, 28, 2); s = 2 + (f > .42) + (f > .68) - (f < .2) + (g > .72) - (g < .24) + 0.0
save("felt", "felt", s)
# 土坯：抹平的泥，幾塊剝落露出泥磚，混在裡面的草桿
f = fbm(rt, N, 5, 4); s = 3 + (f > .64) - (f < .34) + 0.0
v, gap, top, bot = bricks(rt, 14, 6, .08); bare = fbm(rt, N, 6, 3) < .19
s = np.where(bare, np.where(gap, 0, 1 + (v > .5)), s)
for _ in range(110):
    x, y = rt.integers(0, N, 2); s[y, np.arange(x, x + rt.integers(2, 5)) % N] = rt.choice([2, 4, 5], p=[.5, .35, .15])
save("adobe", "adobe", s)
# 沙岩磚：大塊、縫很淺，風化的橫紋
v, gap, top, bot = bricks(rt, 9, 5, .12); f = fbm(rt, N, 6); band = noise(rt, N, 32)[:, :1]
s = 3 + (v > .72) - (v < .22) + (f > .8) - (f < .2) - (band < .18) + top * (v > .4)
save("sandstone", "sandstone", np.where(gap, 1, s))
# 鎏金銅片：一片片直的，每片一道亮邊
f = fbm(rt, N, 5); s = np.zeros((N, N))
for c in range(16):
    s[:, c * 8:c * 8 + 8] = 2 + (rt.random() > .45) - (rt.random() > .85)
s += (f > .6) * 1.0 - (f < .28); s[:, ::8] = 0; s[:, 1::8] += 1.6; s[::32] = 1
save("gold", "gold", s)
# 石板屋頂：大小不一的厚石片
save("slab", "slab", np.clip(shingles(rt, 10, 8, 4), 0, 5))

BONE, FR, FB, FO = (222, 208, 170), (128, 46, 36), (58, 96, 118), (190, 142, 66)
im, d = sheet()
tot = Image.open(OUT.parent / "tribe_totems.png").convert("RGBA")      # 下排 21×21 是據點旗用的圖騰
for i in range(18):
    c = tot.crop((i * 21, 13, i * 21 + 21, 34)).split()[3].point(lambda a: 255 if a > 110 else 0)
    im.paste((255, 255, 255, 255), (i % 6 * 21, i // 6 * 21), c)
# 氈門 30×54：木框、紅底、菱形與卷紋貼花
d.rectangle((0, 64, 29, 117), fill=W1, outline=W0); d.rectangle((3, 67, 26, 117), fill=FR); d.rectangle((5, 69, 24, 115), outline=FO)
for y in (79, 93, 107):
    d.polygon([(15, y - 6), (21, y), (15, y + 6), (9, y)], fill=BONE); d.polygon([(15, y - 3), (18, y), (15, y + 3), (12, y)], fill=FB)
# 織帶兩種，寬 64 可左右接
for x0, y0, h, bg, a, b in ((32, 64, 11, FB, BONE, FO), (32, 77, 10, FR, FO, BONE)):
    d.rectangle((x0, y0, x0 + 63, y0 + h - 1), fill=bg); d.line((x0, y0, x0 + 63, y0), fill=a); d.line((x0, y0 + h - 1, x0 + 63, y0 + h - 1), fill=a)
    for k in range(8):
        x = x0 + k * 8
        d.polygon([(x, y0 + h - 3), (x + 3, y0 + 2), (x + 4, y0 + 2), (x + 7, y0 + h - 3)], fill=a if k % 2 else b)
# 地毯 58×37
d.rectangle((32, 90, 89, 126), fill=FR, outline=BONE); d.rectangle((35, 93, 86, 123), outline=FO); d.rectangle((38, 96, 83, 120), fill=(92, 34, 32))
for k in range(3):
    x = 46 + k * 15; d.polygon([(x, 98), (x + 6, 108), (x, 118), (x - 6, 108)], fill=FO); d.polygon([(x, 102), (x + 3, 108), (x, 114), (x - 3, 108)], fill=FB)
# 撐開的獸皮 28×36
d.polygon([(99, 64), (106, 69), (118, 69), (125, 64), (121, 76), (122, 88), (125, 99), (116, 94), (108, 94), (99, 99), (102, 88), (103, 76)], fill=(136, 98, 66), outline=(82, 56, 38))
d.line((112, 71, 112, 91), fill=(108, 76, 50), width=3)
# 圓盾 25×25
d.ellipse((98, 102, 122, 126), fill=(84, 58, 40), outline=(40, 28, 22)); d.ellipse((101, 105, 119, 123), fill=FR, outline=FO); d.ellipse((107, 111, 113, 117), fill=FO, outline=GD)
im.save(OUT / "decor_tribe.png")

im, d = sheet()
SA, SB, SC = (116, 92, 66), (158, 132, 98), (206, 184, 146)
# 0: 突出牆面的木格窗 34×46
d.rectangle((0, 0, 33, 45), fill=W1, outline=W0); d.rectangle((3, 4, 30, 40), fill=G0)
for y in range(4, 41):
    for x in range(3, 31):
        if (x + y) % 4 == 0 or (x - y) % 4 == 0: d.point((x, y), fill=W3 if y < 22 else W2)
d.line((3, 22, 30, 22), fill=W1, width=2); d.line((16, 4, 16, 40), fill=W1); d.rectangle((0, 41, 33, 45), fill=W2, outline=W0); d.line((1, 1, 32, 1), fill=W3)
# 1: 小拱窗 18×28
pointed(d, 36, 0, 53, 27, SA); pointed(d, 37, 1, 52, 27, SC); pointed(d, 40, 5, 49, 27, (34, 26, 24))
# 2: 尖拱木門 44×70，釘成格子
pointed(d, 56, 0, 99, 69, SA); pointed(d, 57, 1, 98, 69, SC); pointed(d, 61, 6, 94, 69, W0); pointed(d, 62, 7, 93, 69, W2)
px = im.load()
for y in range(8, 70):
    for x in range(62, 94):
        if px[x, y][:3] == W2:
            if (x - 62) % 8 == 0 or y % 10 == 0: px[x, y] = W1 + (255,)
            elif (x - 62) % 8 == 4 and y % 10 == 5: px[x, y] = GO + (255,)
            if x in (77, 78): px[x, y] = W0 + (255,)
# 3: 壁龕（盲拱）25×44
pointed(d, 102, 0, 126, 43, SC); pointed(d, 104, 3, 124, 43, SB); pointed(d, 106, 6, 122, 43, SA)
# 4: 花磚帶 64×14，可左右接
TQ, TD = (52, 116, 118), (30, 66, 82)
d.rectangle((56, 72, 119, 85), fill=TD); d.line((56, 72, 119, 72), fill=SC); d.line((56, 85, 119, 85), fill=SC)
for k in range(8):
    x = 60 + k * 8; d.polygon([(x, 74), (x + 3, 78), (x, 83), (x - 3, 78)], fill=TQ if k % 2 else SC); d.point((x, 78), fill=GO)
# 5: 棕櫚葉 112×32：中間一條葉軸，兩邊細長的小葉往外
for x in range(2, 110):
    w = 15 * min(1.0, x / 14) * (1 - (max(0, x - 40) / 72) ** 1.8)
    d.point((x, 111), fill=(116, 104, 56)); d.point((x, 112), fill=(86, 82, 44))
    if x % 3 != 0:
        for j in range(int(w)):
            xx = min(111, x + int(j * .75)); c = [(48, 66, 34), (66, 88, 42), (88, 110, 52)][min(2, (j * 3) // max(1, int(w)) if x % 2 else 1)]
            d.point((xx, 110 - j), fill=c); d.point((xx, 113 + j), fill=c)
im.save(OUT / "decor_oasis.png")

# 山岩：蠻族據點的岩壁與岩峰，對比比 plains/rock 低，斜斜的岩層與裂縫（自己的亂數，不影響前面的圖）
rc = np.random.default_rng(152)
f = fbm(rc, N, 4, 4); g = fbm(rc, N, 5, 3); yy, xx = np.mgrid[0:N, 0:N]
layer = np.sin((yy * 5 + xx * 2 + g * 60) / N * 2 * np.pi)
s = 2.5 + (f > .56) - (f < .38) + (layer > .72) * .9 - (layer < -.80) * 1.2
save("crag", "crag", np.where(np.abs(g - .5) < .012, 0, s))

# ---------------------------------------------------------------------------
# 室內（大廳、旅店）牆上與架上的小圖：decor_room、decor_room2。自己的亂數，不影響前面的圖
# ---------------------------------------------------------------------------
rm = np.random.default_rng(1225)
im, d = sheet()
IN, PA, PB = (44, 40, 38), (206, 190, 152), (176, 156, 116)
RD, RDD, BL = (128, 44, 36), (88, 28, 26), (44, 62, 104)


def frame(x0, y0, x1, y1, c=W1, hi=W3):
    d.rectangle((x0, y0, x1, y1), fill=c, outline=W0); d.line((x0 + 1, y0 + 1, x1 - 1, y0 + 1), fill=hi)


# 0: 掛毯 28×46：深藍底、金色橡樹、紅邊
d.rectangle((0, 0, 27, 42), fill=RD, outline=RDD); d.rectangle((3, 3, 24, 39), fill=BL, outline=GD)
for y in range(1, 42, 3):
    d.point((1, y), fill=GO); d.point((26, y), fill=GO)
d.rectangle((13, 20, 14, 34), fill=GD); d.line((8, 35, 19, 35), fill=GD)
for cx, cy, r in ((13, 12, 5), (8, 16, 4), (19, 16, 4), (13, 18, 4)):
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(150, 118, 52))
for _ in range(26):
    x, y = int(rm.integers(5, 23)), int(rm.integers(8, 22))
    if im.getpixel((x, y))[:3] == (150, 118, 52): d.point((x, y), fill=GO if rm.random() < .6 else GD)
for x in range(0, 28, 3):
    d.line((x, 43, x, 45), fill=GD)
# 1～3: 先祖肖像 20×26（三個人：短鬍、長髮女子、白鬍老人）
for i, (hair, beard, coat) in enumerate((((58, 42, 32), 1, (56, 58, 66)), ((112, 72, 40), 0, (84, 40, 34)), ((156, 152, 144), 2, (44, 48, 56)))):
    x = 30 + i * 22
    frame(x, 0, x + 19, 25, GD, GO); d.rectangle((x + 3, 3, x + 16, 22), fill=(50, 44, 38))
    d.rectangle((x + 4, 17, x + 15, 22), fill=coat); d.rectangle((x + 6, 15, x + 13, 17), fill=coat)
    d.ellipse((x + 6, 5, x + 13, 15), fill=hair); d.rectangle((x + 7, 8, x + 12, 13), fill=(196, 152, 118)); d.point((x + 8, 10), fill=IN); d.point((x + 11, 10), fill=IN)
    if beard: d.rectangle((x + 7, 12, x + 12, 13 + beard * 2), fill=hair)
    else: d.line((x + 6, 9, x + 6, 18), fill=hair); d.line((x + 13, 9, x + 13, 18), fill=hair)
# 4: 牆上的地圖 32×26：海岸、河、山
frame(96, 0, 127, 25); d.rectangle((98, 2, 125, 23), fill=PA)
for x in range(98, 126):
    y = 17 + int(3 * np.sin((x - 98) * .35)); d.line((x, y, x, 23), fill=(134, 146, 140))
d.line((110, 3, 106, 10), fill=(96, 112, 112)); d.line((106, 10, 111, 17), fill=(96, 112, 112))
for x, y in ((101, 7), (104, 6), (116, 8), (119, 6), (122, 9)):
    d.line((x - 1, y + 1, x, y), fill=IN); d.line((x, y, x + 1, y + 1), fill=IN)
for x, y in ((103, 13), (114, 12), (121, 15)):
    d.rectangle((x, y, x + 1, y + 1), fill=RD)
# 5: 交叉長劍 28×28；6: 交叉戰斧 28×28
for a, b in (((32, 53), (52, 31)), ((55, 53), (35, 31))):
    d.line(a + b, fill=S1, width=2); d.line((a[0], a[1] - 1, b[0], b[1] - 1), fill=S3)
for x, s in ((34, 1), (53, -1)):
    d.line((x - 3 * s, 45, x + 4 * s, 52), fill=GO, width=2); d.line((x, 50, x - 2 * s, 54), fill=W1, width=2)
for a, b in (((62, 55), (82, 31)), ((87, 55), (67, 31))):
    d.line(a + b, fill=W2, width=2)
for x, s in ((64, -1), (85, 1)):
    d.polygon([(x - s * 1, 30), (x + s * 5, 29), (x + s * 7, 35), (x + s * 4, 41), (x + s * 1, 37)], fill=S2, outline=S0); d.line((x + s * 6, 30, x + s * 6, 38), fill=S3)
# 7: 鹿角 36×24（掛牆；吊燈也用）
BO, BOD = (190, 172, 138), (134, 116, 88)
for s in (-1, 1):
    c = 109
    for (a, b, e, f) in ((2, 48, 7, 45), (7, 45, 14, 38), (14, 38, 16, 29), (7, 45, 8, 37), (12, 40, 9, 32), (14, 37, 18, 34)):
        d.line((c + s * a, b, c + s * e, f), fill=BOD, width=2); d.line((c + s * a, b - 1, c + s * e, f - 1), fill=BO)
d.rectangle((106, 45, 112, 52), fill=W1, outline=W0)
# 8、9: 水墨掛軸 14×46（山水、竹）；10: 字軸（只有墨塊，不是字）
for i in range(3):
    x = i * 16
    d.rectangle((x, 50, x + 13, 95), fill=(120, 96, 62), outline=W0); d.rectangle((x + 2, 55, x + 11, 89), fill=PA); d.line((x - 0, 50, x + 13, 50), fill=W1); d.line((x, 95, x + 13, 95), fill=W1)
for y in range(64, 88):
    h = (y - 64) * .22; d.line((round(7 - h), y, round(7 + h * .8), y), fill=(120, 118, 106) if y % 3 else (92, 92, 86))
d.line((3, 84, 10, 84), fill=(150, 146, 128)); d.ellipse((9, 58, 10, 59), fill=RD)
for x in (21, 25):
    d.line((x, 57, x - 1, 88), fill=(76, 84, 66))
    for y in range(58, 84, 5): d.line((x, y, x + 3, y + 2), fill=(56, 64, 50)); d.line((x, y + 2, x - 2, y + 4), fill=(56, 64, 50))
for k in range(4):
    y = 58 + k * 8; d.rectangle((37, y, 41, y + 1), fill=IN); d.rectangle((38, y, 39, y + 5), fill=IN); d.line((36, y + 4, 42, y + 4), fill=IN)
d.rectangle((40, 86, 42, 88), fill=RD)
# 11: 屏風四扇 80×52，一整幅遠山與松
d.rectangle((48, 56, 127, 107), fill=(70, 34, 26), outline=W0)
for i in range(4):
    x = 49 + i * 20; d.rectangle((x + 1, 58, x + 17, 92), fill=(196, 176, 128)); d.rectangle((x + 1, 95, x + 17, 104), fill=(92, 44, 32), outline=GD)
for x in range(50, 127):
    if im.getpixel((x, 60))[:3] != (196, 176, 128): continue
    a = 76 + int(6 * np.sin(x * .13) + 3 * np.sin(x * .41)); b = 84 + int(4 * np.sin(x * .19 + 2))
    d.line((x, a, x, 92), fill=(140, 140, 112)); d.line((x, b, x, 92), fill=(86, 98, 76))
for x, y in ((55, 82), (76, 86), (112, 80), (118, 84)):
    d.line((x, y - 8, x, y + 6), fill=(60, 46, 34)); [d.line((x - 3, y - 7 + k * 3, x + 3, y - 7 + k * 3), fill=(44, 62, 44)) for k in range(3)]
d.ellipse((96, 61, 101, 66), fill=(222, 204, 160))
# 12: 雕花木帶（交錯的繩結）64×12；13: 鐵帶（鉚釘與菱形）64×12
d.rectangle((0, 100, 45, 111), fill=W1, outline=W0)
for x in range(0, 46):
    a = 105.5 + 3.4 * np.sin(x / 46 * 6 * np.pi)
    d.rectangle((x, round(a) - 1, x, round(a)), fill=W3); d.rectangle((x, round(211 - a) - 1, x, round(211 - a)), fill=W2)
d.rectangle((0, 114, 63, 125), fill=(46, 48, 54), outline=(28, 29, 34)); d.line((0, 115, 63, 115), fill=(96, 100, 108))
for x in range(4, 64, 8):
    d.polygon([(x, 117), (x + 3, 120), (x, 123), (x - 3, 120)], fill=(92, 96, 104)); d.point((x + 4, 117), fill=(150, 154, 160)); d.point((x + 4, 122), fill=(150, 154, 160))
# 14: 帳冊與紙 28×16（放在桌面上）
d.rectangle((70, 112, 83, 125), fill=PA, outline=PB); d.line((76, 112, 76, 125), fill=PB); d.rectangle((86, 114, 96, 124), fill=(84, 40, 34), outline=IN); d.rectangle((87, 115, 89, 123), fill=GD)
for y in range(114, 124, 2): d.line((71, y, 74, y), fill=IN); d.line((78, y, 81, y), fill=IN)
im.save(OUT / "decor_room.png")

im, d = sheet()
# 0～4: 五國大廳掛旗用的徽（白色，另外染色）21×21，取自 crests.png：城塔、山、三叉枝、交叉斧、鐵砧
cr = Image.open(OUT.parent / "crests.png").convert("RGBA")
for i, k in enumerate((2, 6, 15, 8, 10)):
    im.paste(cr.crop((k * 21, 13, k * 21 + 21, 34)), (i * 21, 0))


def shelf(x0, y0, w, h, rows):
    d.rectangle((x0, y0, x0 + w - 1, y0 + h - 1), fill=(48, 38, 32), outline=W0); d.rectangle((x0, y0, x0 + w - 1, y0 + 2), fill=W2)
    d.rectangle((x0, y0, x0 + 1, y0 + h - 1), fill=W2); d.rectangle((x0 + w - 2, y0, x0 + w - 1, y0 + h - 1), fill=W1)
    st = (h - 3) // rows
    for r in range(rows):
        y = y0 + 2 + (r + 1) * st; d.line((x0 + 1, y, x0 + w - 2, y), fill=W3); d.line((x0 + 1, y + 1, x0 + w - 2, y + 1), fill=W1)
        yield y - 1, st


# 5: 書架 40×44
for y, st in shelf(0, 24, 40, 44, 4):
    x = 3
    while x < 36:
        w = int(rm.integers(2, 4)); h = int(rm.integers(5, st - 2)); c = [(110, 50, 38), (62, 70, 84), (124, 98, 54), (70, 78, 52), (146, 126, 92)][int(rm.integers(0, 5))]
        if rm.random() > .12: d.rectangle((x, y - h, x + w - 1, y), fill=c); d.point((x, y - h + 2), fill=GO)
        x += w
# 6: 酒罈架 44×44
for y, st in shelf(42, 24, 44, 44, 3):
    for x in range(49, 84, 10):
        c = [(96, 58, 38), (70, 62, 52), (118, 82, 50)][int(rm.integers(0, 3))]
        d.ellipse((x - 4, y - 9, x + 3, y), fill=c, outline=W0); d.rectangle((x - 2, y - 11, x + 1, y - 9), fill=RD); d.point((x - 2, y - 6), fill=(180, 150, 110))
# 7: 杯盤架 40×30
for y, st in shelf(88, 24, 40, 30, 2):
    for k, x in enumerate(range(92, 124, 7)):
        if k % 2: d.ellipse((x - 3, y - 7, x + 3, y - 1), fill=(150, 148, 142), outline=S0)
        else: d.rectangle((x - 2, y - 5, x + 1, y), fill=GD, outline=W0); d.point((x + 2, y - 3), fill=GD)
# 8: 工具架 40×20：錘、鉗、鎬
d.rectangle((88, 56, 127, 59), fill=W2, outline=W0)
for x, k in ((93, 0), (101, 1), (109, 2), (117, 0), (124, 1)):
    if k == 0: d.line((x, 59, x, 74), fill=W3, width=2); d.rectangle((x - 3, 71, x + 4, 75), fill=S1, outline=I0)
    elif k == 1: d.line((x - 1, 59, x + 1, 70), fill=I1); d.line((x + 1, 59, x - 1, 70), fill=I1); d.arc((x - 3, 68, x + 3, 76), 0, 360, fill=S1)
    else: d.line((x, 59, x, 74), fill=W3, width=2); d.arc((x - 7, 70, x + 7, 80), 190, 350, fill=S2, width=2)
# 9～11: D 國圓盾 25×25：對半、十字、輪輻
for i in range(3):
    x = i * 27; c1, c2 = [((112, 38, 30), (188, 158, 104)), ((54, 66, 62), (190, 160, 104)), ((150, 104, 40), (76, 34, 28))][i]
    d.ellipse((x, 72, x + 24, 96), fill=c1, outline=I0)
    if i == 0: d.pieslice((x + 1, 73, x + 23, 95), 90, 270, fill=c2)
    elif i == 1: d.rectangle((x + 10, 74, x + 14, 94), fill=c2); d.rectangle((x + 2, 82, x + 22, 86), fill=c2)
    else: [d.pieslice((x + 1, 73, x + 23, 95), a, a + 45, fill=c2) for a in range(0, 360, 90)]
    d.arc((x, 72, x + 24, 96), 0, 360, fill=S0); d.ellipse((x + 9, 81, x + 15, 87), fill=S2, outline=I0); d.point((x + 11, 83), fill=S3)
# 12: 直幅窗光 24×50（窄長的石窗，E 國）
d.rectangle((84, 78, 107, 127), fill=S1, outline=S0); d.rectangle((87, 81, 104, 124), fill=I0); lattice(d, 88, 82, 103, 123); d.line((95, 82, 95, 123), fill=I1, width=2)
for y in (92, 103, 114): d.line((88, y, 103, y), fill=I1)
# 13: 雪地毛毯（織紋）60×28
d.rectangle((0, 100, 59, 127), fill=(104, 94, 82), outline=(66, 58, 50))
for x in range(3, 58, 6):
    for y in (104, 122): d.polygon([(x, y - 2), (x + 2, y), (x, y + 2), (x - 2, y)], fill=(176, 166, 146))
d.rectangle((3, 109, 56, 117), fill=(74, 50, 40)); [d.line((x, 116, x + 3, 110), fill=(190, 176, 148)) for x in range(5, 54, 5)]
# 14: 魚乾串 14×40；15: 圖釘在板上的告示 —— 旅店布告
for k in range(3):
    x = 112 + k * 5; d.line((x, 80, x, 86), fill=PB); d.ellipse((x - 1, 86, x + 2, 100), fill=(150, 132, 104), outline=(94, 80, 62)); d.line((x - 1, 102, x + 2, 102), fill=(94, 80, 62))
d.rectangle((110, 106, 127, 127), fill=W1, outline=W0)
for x, y, w, h in ((112, 108, 6, 8), (120, 109, 5, 6), (113, 118, 5, 7), (120, 117, 6, 8)):
    d.rectangle((x, y, x + w - 1, y + h - 1), fill=PA); d.line((x + 1, y + 2, x + w - 2, y + 2), fill=IN); d.line((x + 1, y + 4, x + w - 3, y + 4), fill=IN)
im.save(OUT / "decor_room2.png")
