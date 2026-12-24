"""領主家徽的圖案（全部原創的幾何圖形）→ art/hd/crests.png。
每欄一個家徽；上排 13x13（小隊旗）、下排 21x21（指揮官大旗）。白色 = 圖案，旗面顏色由 battle_flags.gd 上。
用法：python3 tools/sprite_baker/crests.py，然後 godot --headless --import --path .
"""
import math
import os
from PIL import Image, ImageDraw

S = 336                              # 畫的大小，之後縮成 13 與 21


def star(d, cx, cy, r, r2, n, f=255, a0=-90):
    d.polygon([(cx + (r if k % 2 == 0 else r2) * math.cos(math.radians(a0 + k * 180 / n)),
                cy + (r if k % 2 == 0 else r2) * math.sin(math.radians(a0 + k * 180 / n))) for k in range(n * 2)], fill=f)


def u(*v):                           # 以 0..12 的格子座標畫
    return [x * S / 12 for x in v]


def tower(d):
    d.rectangle(u(2.5, 3.5, 9.5, 12), fill=255)
    for x in (1.5, 4.9, 8.3):
        d.rectangle(u(x, 0.3, x + 2.2, 4), fill=255)
    d.rectangle(u(1.5, 2.8, 10.5, 4.6), fill=255)
    d.rectangle(u(4.8, 7.4, 7.2, 12), fill=0)


def crescent(d):
    d.ellipse(u(0.6, 0.6, 11.4, 11.4), fill=255)
    d.ellipse(u(3.4, -1.2, 12.6, 8.0), fill=0)


def mountain(d):
    d.polygon(u(0, 11.5, 4.4, 2, 7, 7, 8.6, 4.6, 12, 11.5), fill=255)
    d.polygon(u(4.4, 4.6, 6, 8, 2.9, 8), fill=0)


def sun(d):
    star(d, S / 2, S / 2, S * 0.5, S * 0.27, 8)
    d.ellipse(u(4.6, 4.6, 7.4, 7.4), fill=0)


def leaf(d):
    d.polygon(u(6, 0, 10, 4, 9.4, 8, 6, 10, 2.6, 8, 2, 4), fill=255)
    d.rectangle(u(5.4, 9, 6.6, 12), fill=255)
    d.line(u(6, 3, 6, 9), fill=0, width=S // 13)


def antler(d):
    w = S // 7
    for s in (-1, 1):
        q = lambda x: 6 + s * x
        d.line(u(6, 11.8, 6, 9.2, q(4.9), 6.4, q(5.2), 0), fill=255, width=w, joint="curve")
        d.line(u(q(2.2), 8, q(2.2), 2.6), fill=255, width=w)


def anvil(d):
    d.polygon(u(0, 2.5, 12, 2.5, 12, 5, 8.4, 6.6, 8, 8.6, 10, 11.4, 2, 11.4, 4, 8.6, 3.6, 6.6), fill=255)


def key(d):
    d.ellipse(u(2.8, 0, 9.2, 6.2), fill=255)
    d.ellipse(u(4.7, 1.9, 7.3, 4.3), fill=0)
    d.rectangle(u(5.2, 5.6, 6.8, 12), fill=255)
    d.rectangle(u(6, 8.2, 9.4, 9.4), fill=255)
    d.rectangle(u(6, 10.6, 9.4, 12), fill=255)


def waves(d):
    for y in (2.2, 6.0, 9.8):
        d.line([v for x in range(0, 49) for v in u(x / 4, y + 1.1 * math.sin(x / 4 * 1.05))], fill=255, width=S // 7)


def cross_axes(d):
    for s in (-1, 1):
        q = lambda x: 6 + s * x
        d.line(u(q(-4.6), 11.6, q(4.0), 1.4), fill=255, width=S // 9)
        d.polygon(u(q(1.4), 1.6, q(5.6), 0, q(6), 5.4, q(4.2), 4.6), fill=255)


def star4(d):
    star(d, S / 2, S / 2, S * 0.5, S * 0.17, 4)


def gate(d):
    d.pieslice(u(0.6, 0.4, 11.4, 11.4), 180, 360, fill=255)
    d.rectangle(u(0.6, 5.8, 11.4, 12), fill=255)
    d.pieslice(u(3.4, 3.4, 8.6, 9), 180, 360, fill=0)
    d.rectangle(u(3.4, 6, 8.6, 12), fill=0)


def horseshoe(d):
    d.arc(u(1.4, 0.6, 10.6, 11.4), 125, 415, fill=255, width=S // 5)
    d.rectangle(u(1.6, 9.6, 5.0, 11.6), fill=255)
    d.rectangle(u(7.0, 9.6, 10.4, 11.6), fill=255)


def arrows(d):
    for x in (2.2, 6, 9.8):
        d.rectangle(u(x - 0.5, 2.5, x + 0.5, 11.8), fill=255)
        d.polygon(u(x, 0, x + 1.8, 3.6, x - 1.8, 3.6), fill=255)
        d.polygon(u(x, 8.0, x + 1.6, 10.2, x + 1.6, 12, x, 10.4, x - 1.6, 12, x - 1.6, 10.2), fill=255)


def pine(d):
    for k, w in enumerate((2.6, 4.0, 5.6)):
        d.polygon(u(6, 0.2 + 2.6 * k, 6 + w, 4.6 + 2.6 * k, 6 - w, 4.6 + 2.6 * k), fill=255)
    d.rectangle(u(5.1, 9.4, 6.9, 12), fill=255)


def horns(d):
    for s in (0, 1):
        q = lambda x: x if s == 0 else 12 - x
        pts = [(5.0, 8.2), (2.4, 6.8), (0.9, 4.0), (1.2, 0.4), (2.6, 3.0), (4.0, 4.8), (5.4, 5.2)]
        d.polygon([v for x, y in pts for v in u(q(x), y)], fill=255)
    d.polygon(u(3.8, 4.8, 8.2, 4.8, 7.4, 9.6, 6, 12, 4.6, 9.6), fill=255)


def snake(d):
    d.line([v for k in range(0, 41) for v in u(6 + 3.6 * math.sin(k / 40 * 5.6), 1.6 + 9.2 * k / 40)], fill=255, width=S // 6)
    d.ellipse(u(4.6, 0, 9.2, 3.4), fill=255)


# 順序：每個國家兩個（同國對打時兩邊的領主不同徽），見 battle_flags.gd
CRESTS = [star4, gate, tower, sun, crescent, waves, mountain, antler, cross_axes, leaf, anvil, key,
          horseshoe, arrows, pine, horns, snake]      # 蠻族四群，國家檔的 flag.crests 直接指定編號

out = Image.new("LA", (21 * len(CRESTS), 34), (255, 0))
for i, fn in enumerate(CRESTS):
    big = Image.new("L", (S, S), 0)
    fn(ImageDraw.Draw(big))
    for n, y in ((13, 0), (21, 13)):
        m = big.resize((n, n), Image.BOX).point(lambda v: 255 if v >= 118 else 0)
        out.paste(Image.merge("LA", (Image.new("L", (n, n), 255), m)), (i * 21, y))
path = os.path.join(os.path.dirname(__file__), "../../art/hd/crests.png")
out.save(path)
