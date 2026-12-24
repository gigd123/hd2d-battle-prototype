"""北方蠻族 18 部落的圖騰（全部原創圖案）→ art/hd/tribe_totems.png。
排法跟 crests.py 相同：每欄一個，上排 13x13（小隊旗）、下排 21x21（大旗、據點旗）；白色 = 圖案，顏色在 tribe_flags.gd。
用法：python3 tools/sprite_baker/tribe_totems.py，然後 godot --headless --import --path .
"""
import math
import os
from PIL import Image, ImageDraw

S = 336                              # 畫的大小，之後縮成 13 與 21


def u(*v):                           # 以 0..12 的格子座標畫
    return [x * S / 12 for x in v]


def mirror(d, pts, f=255):           # 左右對稱各畫一次
    d.polygon(u(*pts), fill=f)
    d.polygon(u(*[12 - v if i % 2 == 0 else v for i, v in enumerate(pts)]), fill=f)


def line(d, pts, w, f=255):
    d.line(u(*pts), fill=f, width=int(S * w / 12), joint="curve")


def ring(d, r, w):
    d.ellipse(u(6 - r, 6 - r, 6 + r, 6 + r), fill=255)
    d.ellipse(u(6 - r + w, 6 - r + w, 6 + r - w, 6 + r - w), fill=0)


def rays(d, n, r0, r1, half, a0=-90):
    for k in range(n):
        a = math.radians(a0 + 360 * k / n)
        c, s = math.cos(a), math.sin(a)
        d.polygon(u(6 + c * r0 - s * half, 6 + s * r0 + c * half, 6 + c * r1, 6 + s * r1, 6 + c * r0 + s * half, 6 + s * r0 - c * half), fill=255)


def eagle(d):                        # 展翼鷹：翅膀往上張，頭側向，尾羽散開
    mirror(d, (5, 4.6, 3.4, 3.8, 1.7, 0, 0, 0.8, 0.2, 5.4, 1.4, 5.2, 1.6, 7.2, 3, 6.8, 3.6, 8.4, 5, 8))
    d.polygon(u(4.6, 9, 4.6, 3.2, 5, 0.9, 6.4, 0, 8.4, 2.0, 7.1, 2.4, 7.4, 3.4, 7.4, 9), fill=255)
    d.polygon(u(5, 8, 7, 8, 8.8, 12, 3.2, 12), fill=255)


def sun(d):                          # 日輪
    ring(d, 3.4, 1.2)
    d.ellipse(u(4.9, 4.9, 7.1, 7.1), fill=255)
    rays(d, 8, 3.9, 6.1, 1.0)


def horse(d):                        # 黑鬃駿馬
    d.polygon(u(3.2, 12, 4, 7.4, 3.6, 5.4, 6.4, 1.6, 6.6, 0, 7.9, 1.6, 11.4, 6.2, 10.6, 7.8, 9.2, 7.4, 7.6, 6.9, 8.4, 12), fill=255)
    for x, y in ((5.2, 0.8), (3.4, 2.7), (2, 5.1), (1.2, 7.7)):
        d.polygon(u(x, y, x + 1.7, y + 2.0, x - 0.9, y + 2.7), fill=255)
    d.ellipse(u(7.0, 2.9, 8.1, 4.0), fill=0)


def antelope(d):                     # 彎角羚羊
    for s in (-1, 1):
        q = lambda x: 6 + s * x
        line(d, (q(1), 6.6, q(3.2), 4.6, q(4.2), 2.4, q(2.8), 0.4), 1.4)
        d.polygon(u(q(1.6), 6.6, q(5.2), 5.8, q(2.4), 8.4), fill=255)
    d.polygon(u(3.9, 6, 8.1, 6, 7.5, 9.6, 6.9, 12, 5.1, 12, 4.5, 9.6), fill=255)


def bow(d):                          # 雙弦弓
    d.arc(u(-3.6, -0.4, 8.6, 12.4), -68, 68, fill=255, width=int(S * 1.7 / 12))
    line(d, (4.6, 0.6, 4.6, 11.4), 0.7)
    line(d, (2.4, 0.9, 2.4, 11.1), 0.7)
    line(d, (0, 6, 11, 6), 0.9)
    d.polygon(u(9.8, 4.2, 12, 6, 9.8, 7.8), fill=255)


def moon(d):                         # 新月（橫躺）＋一顆星點
    d.ellipse(u(0.6, 1, 11.4, 11.8), fill=255)
    d.ellipse(u(1.9, -1.4, 10.1, 7.6), fill=0)
    d.polygon(u(6, 1.6, 7.5, 3.6, 6, 5.6, 4.5, 3.6), fill=255)


def lion(d):                         # 獅首
    for k in range(12):
        a = math.radians(k * 30)
        x, y = 6 + 4.6 * math.cos(a), 5.8 + 4.6 * math.sin(a)
        d.ellipse(u(x - 1.4, y - 1.4, x + 1.4, y + 1.4), fill=255)
    d.ellipse(u(2, 1.8, 10, 9.8), fill=255)
    d.arc(u(2.7, 2.4, 9.3, 10.2), 0, 360, fill=0, width=int(S * 0.75 / 12))
    mirror(d, (3.9, 4.6, 5.3, 5.3, 4.1, 5.9), 0)
    d.polygon(u(4.9, 7, 7.1, 7, 6, 8.3), fill=0)


def star8(d):                        # 八芒星
    d.polygon(u(1.8, 1.8, 10.2, 1.8, 10.2, 10.2, 1.8, 10.2), fill=255)
    d.polygon(u(6, 0, 12, 6, 6, 12, 0, 6), fill=255)
    d.polygon(u(6, 3.1, 8.9, 6, 6, 8.9, 3.1, 6), fill=0)


def storm(d):                        # 沙暴：越往下越窄的旋風
    for y, a, b in ((0.9, 0.2, 11.4), (3.3, 1.8, 11.9), (5.7, 2.2, 9.6), (8.1, 4.2, 9.4), (10.6, 4.8, 7.0)):
        line(d, (a, y + 0.5, (a + b) / 2, y, b, y + 0.6), 1.35)


def sun_shield(d):                   # 日輪盾
    ring(d, 6, 1.2)
    rays(d, 8, 1.4, 4.6, 0.95)
    d.ellipse(u(4.4, 4.4, 7.6, 7.6), fill=255)
    d.ellipse(u(5.4, 5.4, 6.6, 6.6), fill=0)


def horned(d):                       # 鐵角獸：低頭、一對大彎角、鼻上一角
    for s in (-1, 1):
        q = lambda x: 6 + s * x
        d.polygon(u(q(1.6), 4.4, q(4.2), 4.6, q(6), 0.2, q(5.9), 4.6, q(4.4), 7.2, q(1.8), 7.2), fill=255)
    d.polygon(u(3.6, 4, 8.4, 4, 8, 8.4, 7.2, 11.8, 4.8, 11.8, 4, 8.4), fill=255)
    d.polygon(u(5.1, 4.2, 6, 1, 6.9, 4.2), fill=255)
    mirror(d, (4.4, 6.6, 5.4, 7.1, 4.6, 7.7), 0)


def wolf(d):                         # 狼首
    d.polygon(u(0.8, 0, 4.4, 2.8, 7.6, 2.8, 11.2, 0, 11, 6.4, 8.4, 9, 6.9, 12, 5.1, 12, 3.6, 9, 1, 6.4), fill=255)
    mirror(d, (2.6, 4.9, 5.0, 6.3, 3.3, 6.7), 0)
    d.polygon(u(5, 9.6, 7, 9.6, 6, 10.9), fill=0)


def blades(d):                       # 雙刃：兩把直刃刀並立
    for x in (3.4, 8.6):
        d.polygon(u(x - 1.2, 8, x - 1.2, 2, x, 0, x + 1.2, 2, x + 1.2, 8), fill=255)
        d.rectangle(u(x - 2.2, 8, x + 2.2, 9.1), fill=255)
        d.rectangle(u(x - 0.6, 9, x + 0.6, 12), fill=255)


def hoof(d):                         # 馬蹄鐵
    d.ellipse(u(0.6, 0, 11.4, 11.2), fill=255)
    d.ellipse(u(3.4, 2.8, 8.6, 9), fill=0)
    d.polygon(u(3.9, 7, 8.1, 7, 7.2, 12, 4.8, 12), fill=0)
    for x, y in ((2.0, 4.6), (10, 4.6), (4, 1.6), (8, 1.6)):
        d.ellipse(u(x - 0.5, y - 0.5, x + 0.5, y + 0.5), fill=0)


def goat(d):                         # 山羊：往後捲的大角、鬍子
    for s in (-1, 1):
        q = lambda x: 6 + s * x
        line(d, (q(1.2), 4.4, q(2.2), 1.2, q(4.6), 1.2, q(5.2), 4.2, q(3.8), 6), 1.5)
    d.polygon(u(4, 3.6, 8, 3.6, 7.6, 7.6, 6.9, 9.4, 6, 12, 5.1, 9.4, 4.4, 7.6), fill=255)
    mirror(d, (4.6, 5.3, 5.5, 5.8, 4.7, 6.3), 0)


def tide(d):                         # 鋸齒浪
    for y in (0.6, 4.6, 8.6):
        d.polygon(u(0, y + 3, 0, y + 1.4, 3.8, y, 3, y + 1.5, 7.8, y, 7, y + 1.5, 12, y, 11, y + 3), fill=255)


def falcon(d):                       # 俯衝的隼
    d.polygon(u(12, 11.6, 8.2, 9.8, 6.2, 7.4, 1.6, 8.4, 0, 7.2, 3.8, 5, 0.6, 1.2, 1.4, 0, 6, 3, 7, 0.2, 8.4, 0.6, 8.8, 5.2, 10.6, 7.8), fill=255)


def snakes(d):                       # 雙蛇：背對背昂首，尾巴交叉
    for s in (-1, 1):
        q = lambda x: 6 + s * x
        line(d, (q(-3.2), 11.2, q(0.4), 9.6, q(4.4), 8.4, q(4.6), 6.4, q(1.4), 5.2, q(1.5), 2.6, q(3), 1.4), 1.3)
        d.polygon(u(q(1.8), 0.4, q(4.2), 0, q(6), 1.8, q(4), 3.2, q(2.2), 2.6), fill=255)


TOTEM = [eagle, sun, horse, antelope, bow, moon, lion, star8, storm, sun_shield, horned, wolf, blades, hoof, goat, tide, falcon, snakes]

out = Image.new("LA", (21 * len(TOTEM), 34), (255, 0))
for i, fn in enumerate(TOTEM):
    big = Image.new("L", (S, S), 0)
    fn(ImageDraw.Draw(big))
    for n, y in ((13, 0), (21, 13)):
        m = big.resize((n, n), Image.BOX).point(lambda v: 255 if v >= 118 else 0)
        out.paste(Image.merge("LA", (Image.new("L", (n, n), 255), m)), (i * 21, y))
out.save(os.path.join(os.path.dirname(__file__), "../../art/hd/tribe_totems.png"))
