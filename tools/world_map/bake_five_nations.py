#!/usr/bin/env python3
"""把 Leo 的世界地圖草圖（sketch.png）烘焙成大地圖資料。重跑：python3 tools/world_map/bake_five_nations.py
需要 numpy、pillow、scipy、scikit-image。改格局（山、入口、橋、據點、道路）改這個檔，再重跑一次。

河、湖、海岸、國界直接取自草圖的顏色；山、長城、入口、橋照草圖的位置用下面的座標描，座標一律是草圖的像素。
輸出到 art/world/：
  five_nations.json        據點、橋、長城、道路、地名（單位 = 大地圖座標）
  five_nations_data.png    每單位一格。R = 地形 | 擋路 8 | 國家×16 | 橋 128；G、B = 高度（16 位元，見 H_MIN、H_MAX）
  five_nations_splat.png   地面著色器用：R 離水多遠、G 森林、B 丘陵
  five_nations_splat2.png  地面著色器用：R 離路多遠、G 山、B 雪
  five_nations_border.png  國界的顏色（黑 = 沒有），每單位兩格
  five_nations_overview.png 全圖（按 M）
"""
import json
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
from skimage.graph import route_through_array

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "../../art/world/five_nations")
W, H = 848, 500                 # 大地圖幾單位
PX = 2                          # 草圖幾像素 = 1 單位
X0, Y0 = 204, -10               # 草圖上的哪一點是地圖左上角
H_MIN, H_MAX = -2.0, 18.0
NAV = 2                         # 尋路格子幾單位（跟 WorldGrid.CELL 相同）
PLAINS, HILLS, FOREST, RIVER, SNOW = range(5)
BLOCK, BRIDGE = 8, 128
NATIONS = " abcde"
COLORS = {"a": (64, 110, 217), "b": (204, 61, 51), "c": (214, 232, 242), "d": (201, 153, 66), "e": (84, 82, 97)}
WATER_EDGE = 2.6                # 著色器裡水邊的值（WorldDefs.RIVER_WATER）

# --- 國土外框（C 國與境外在草圖上是白色，只能描線）---
C_LAND = [(868, 236), (905, 212), (950, 160), (985, 118), (1035, 86), (1130, 64), (1230, 47), (1330, 45), (1430, 53), (1490, 74),
          (1545, 116), (1580, 165), (1597, 240), (1547, 335), (1500, 350), (1460, 342), (1425, 295), (1345, 258), (1200, 255), (1130, 262),
          (1130, 290), (1015, 303), (930, 245)]
WEST = [(180, -30), (1060, -30), (1060, 100), (900, 240), (835, 330), (770, 600), (680, 700), (650, 876), (610, 892), (560, 884), (500, 912),
        (430, 893), (370, 918), (300, 884), (240, 902), (180, 880)]
NORTH = [(955, -30), (1470, -30), (1492, 20), (1545, 90), (1560, 125), (1330, 80), (1040, 100), (990, 122), (968, 80), (985, 35)]

# --- 山：一串 (x, y)，半徑。人過不去 ---
RANGES = [
    # C 國北、西、東北的邊界
    ([(850, 262), (900, 218), (950, 165), (985, 122), (1032, 85), (1100, 58), (1180, 42), (1290, 34), (1400, 38), (1470, 56), (1530, 100), (1562, 135), (1586, 180), (1594, 222), (1588, 248)], 15),
    # B 國西北角到長城北端
    ([(814, 300), (832, 280), (868, 240), (905, 220)], 14),
    # C、B 邊界的西段；到西側入口為止
    ([(905, 222), (938, 244), (962, 268), (970, 288)], 14),
    # 西南入口以東：C、B 與 C、A 邊界；到 C 國首都東南邊為止，再往東是平地（Leo 2026-12-24：C 國東南寬廣，接 A、D、E；同日入口再縮三分之一）
    ([(1042, 294), (1080, 288), (1115, 276), (1160, 256), (1200, 256), (1240, 264), (1290, 282), (1335, 274), (1358, 278), (1380, 292)], 13),
    # E 國的環形山：西口在 (1450, 400)、東北口在 (1574, 356)
    ([(1454, 340), (1490, 346), (1520, 348), (1548, 337)], 9),
    ([(1454, 340), (1450, 360), (1450, 381)], 9),
    ([(1450, 421), (1464, 440), (1492, 458), (1530, 468), (1562, 458), (1590, 438), (1604, 412), (1601, 388)], 9),
    # 兩段長城之間、短長城以南
    ([(690, 544), (672, 562), (654, 590), (656, 620), (640, 643)], 13),
    ([(562, 716), (560, 742), (576, 770), (586, 806), (604, 834), (640, 850), (662, 884)], 13),
    # 大河西岸
    ([(1092, 634), (1064, 656), (1032, 676), (1006, 700)], 9),
    ([(985, 789), (992, 800)], 8),
    # 國內的山
    ([(1262, 408), (1296, 398), (1290, 436), (1306, 446)], 16),
    ([(1362, 632), (1382, 672), (1420, 662), (1400, 700), (1434, 706)], 16),
    ([(1160, 166), (1204, 148), (1246, 168)], 16),
    ([(1430, 160), (1482, 148)], 16),
    ([(1740, 566), (1716, 604), (1754, 612), (1742, 640)], 17),
    ([(1672, 604), (1690, 628)], 9),
]
# --- 長城：折線；gates = 關口（名稱、位置、要不要標名字）。北段兩個關口各由一座城鎮、城堡把守 ---
WALLS = [
    {"name": "長城北段", "at": [(814, 306), (800, 330), (775, 352), (737, 374), (722, 415), (712, 452), (716, 490), (704, 520), (692, 538)], "gates": [("北關城口", (713, 448), False), ("北關堡口", (756, 363), False)]},
    {"name": "長城南段", "at": [(632, 650), (612, 674), (587, 696), (568, 710)], "gates": [("南關", (600, 685), True)]},
]
# --- 大河的橋：中心、方向（度，0 = 東西向）---
BRIDGES = [("北橋", (1108, 432), 0), ("湖口橋", (1121, 604), 0), ("南橋", (992, 757), 0)]
SITES = [
    ("a_capital", "騎士王國首都", "city", "a", (1366, 566), True),
    ("b_capital", "東方王朝首都", "city", "b", (893, 554), True),
    ("c_capital", "北方雪國首都", "city", "c", (1326, 224), True),
    ("d_capital", "部落王國首都", "city", "d", (1766, 430), True),
    ("e_capital", "鋼鐵王國首都", "city", "e", (1520, 424), True),
    ("e_town", "東北谷口城鎮", "city", "e", (1557, 374), False),
    ("b_wall_town", "北關城", "city", "b", (738, 429), False),
    ("b_wall_castle", "北關堡", "castle", "b", (806, 345), False),
    ("e_castle", "西谷口城堡", "castle", "e", (1477, 394), False),
]
FIRST_SITES = len(SITES)        # 小山丘的隨機只看上面這 9 座：以後加據點，其他地方的地形不會跟著變
# 第一版其餘的城鎮、城堡（Leo 2026-12-24 說先排看看）。名字、位置都是暫定
SITES += [
    ("a_town", "金穗城", "city", "a", (1120, 762), False),              # 南部平原，看著南橋
    ("a_castle_bridge", "石渡堡", "castle", "a", (1158, 428), False),   # 北橋東岸
    ("a_castle_north", "望雪堡", "castle", "a", (1388, 340), False),    # C 國東南入口外
    ("a_castle_east", "榛丘堡", "castle", "a", (1580, 545), False),     # A、D 邊界
    ("b_castle_lake", "臨湖堡", "castle", "b", (1066, 604), False),     # 湖口橋西岸
    ("b_wall_south", "南關堡", "castle", "b", (640, 690), False),       # 長城南段的關口後面
    ("c_castle_west", "霜門堡", "castle", "c", (1012, 246), False),     # C 國西南入口
    ("c_castle_east", "寒原堡", "castle", "c", (1450, 262), False),     # C 國東南入口
    ("d_castle_north", "松岡堡", "castle", "d", (1692, 356), False),    # 接 C、E 的河谷
    ("d_castle_west", "赤木堡", "castle", "d", (1668, 505), False),     # A、D 邊界
    ("d_castle_south", "南岬堡", "castle", "d", (1731, 682), False),    # 南部山海之間的窄路
]
# 照據點文案多加的 4 座城鎮（2026-12-25，Leo 還沒決定要不要）。不要就刪掉這一段重跑
SITES += [
    ("a_town_river", "河灣鎮", "city", "a", (1166, 606), False),        # 湖口橋東岸
    ("b_town_forge", "鍛山城", "city", "b", (752, 556), False),         # 兩段長城之間的山腳
    ("c_town_deer", "鹿原鎮", "city", "c", (1108, 196), False),         # 雪原中部
    ("d_town_bay", "長灣港", "city", "d", (1784, 556), False),          # 東岸，首都與南岬堡之間
]
FLAT = {"city": 9.0, "castle": 6.2}
REACH = 9.5                     # WorldDefs.TOWN_REACH：門口在據點正南
PLACES = [("C 國西南入口", (1006, 292)), ("C 國東南入口", (1428, 312)), ("E 國西谷口", (1450, 401)), ("E 國東北谷口", (1577, 357)), ("大湖", (1065, 520))]
# --- 森林：中心、半徑。草圖沒畫，位置是隨意加的；山腳、河谷、雪地、據點旁邊不會變成森林 ---
FORESTS = [
    ((850, 400), 40), ((880, 372), 30), ((1010, 370), 32), ((720, 790), 44), ((760, 825), 34), ((860, 700), 34), ((640, 760), 22),
    ((1190, 345), 36), ((1225, 315), 26), ((1225, 700), 46), ((1270, 735), 36), ((1160, 850), 34), ((1560, 560), 44), ((1520, 590), 30), ((1520, 740), 40), ((1420, 390), 18),
    ((1700, 350), 28), ((1690, 500), 34), ((1715, 525), 24), ((1580, 440), 8),
    ((430, 240), 40), ((380, 265), 28), ((330, 640), 44), ((560, 470), 28), ((620, 130), 34), ((480, 780), 30),
]
DRAW_ROADS = False              # Leo 2026-12-24：先拿掉道路。改成 True 重跑就會畫回來，支流上的小橋也一起
# --- 道路：起點、終點，中途點 ---
ROADS = [
    ("b_capital", "a_capital", [(1121, 604)]), ("b_capital", "c_capital", [(1006, 292)]), ("a_capital", "e_castle", []), ("e_castle", "e_capital", []),
    ("e_capital", "e_town", []), ("e_town", "c_capital", [(1577, 357), (1560, 300)]), ("a_capital", "c_capital", [(1375, 420), (1400, 340), (1405, 290)]), ("e_town", "d_capital", [(1577, 357)]), ("a_capital", "d_capital", [(1628, 482)]),
    ("b_capital", "b_wall_town", []), ("b_wall_town", "北關城口", []), ("b_wall_town", "b_wall_castle", []), ("b_wall_castle", "北關堡口", []), ("b_capital", "南關", [(765, 655)]), ("b_capital", "a_capital", [(1108, 432)]), ("b_capital", "a_capital", [(992, 757)]),
]

yy, xx = np.mgrid[0:H * PX, 0:W * PX]
SX, SY = xx + X0, yy + Y0       # 每一格對應的草圖座標


def unit(p):
    """草圖像素 → 大地圖座標（中心為原點）"""
    return [round((p[0] - X0) / PX - W / 2, 2), round((p[1] - Y0) / PX - H / 2, 2)]


def cell(p):
    return p[0] - X0, p[1] - Y0


def poly(pts):
    im = Image.new("L", (W * PX, H * PX))
    ImageDraw.Draw(im).polygon([cell(p) for p in pts], fill=1)
    return np.array(im, bool)


def line_dist(pts):
    im = Image.new("L", (W * PX, H * PX), 1)
    ImageDraw.Draw(im).line([cell(p) for p in pts], fill=0)
    return ndi.distance_transform_edt(np.array(im))


def noise(scale, seed):
    """平滑雜訊，約 -1～1；scale = 一塊幾格"""
    r = np.random.default_rng(seed).standard_normal((int(H * PX / scale) + 4, int(W * PX / scale) + 4))
    z = ndi.zoom(r, scale, order=3)[:H * PX, :W * PX]
    return z / z.std() * 0.5


def signed(m):
    """離邊界多遠（單位），裡面是負的"""
    return (ndi.distance_transform_edt(~m) - ndi.distance_transform_edt(m)) / PX


def down(a):
    return a.reshape(H, PX, W, PX).mean((1, 3))


# ---------------------------------------------------------------------------
# 草圖的顏色 → 國土、水
# ---------------------------------------------------------------------------
sk = np.array(Image.open(os.path.join(HERE, "sketch.png")).convert("RGB")).astype(int)
full = np.full((H * PX, W * PX, 3), 255)
rows = SY[:, 0]
ok = (rows >= 0) & (rows < sk.shape[0])
full[ok] = sk[rows[ok]][:, X0:X0 + W * PX]


def near(c, tol=40):
    return np.abs(full - np.array(c)).sum(2) < tol


land_of = np.zeros((H * PX, W * PX), int)
land_of[poly(C_LAND)] = 3
for k, c in ((2, (237, 28, 36)), (1, (63, 72, 204)), (4, (195, 195, 195)), (5, (127, 127, 127))):
    m = ndi.binary_opening(near(c), iterations=1)
    land_of[ndi.binary_fill_holes(ndi.binary_closing(m, iterations=5)) & ((land_of == 0) | m)] = k
cyan = near((153, 217, 234), 60)
cyan &= ~((SX > 1562) & (SX < 1592) & (SY > 340) & (SY < 372))      # E 國東北口的三角形是谷口記號，不是水
cyan = ndi.binary_closing(cyan, iterations=3)
lab, n = ndi.label(cyan)
size = ndi.sum(cyan, lab, range(1, n + 1))
cyan = np.isin(lab, [i + 1 for i in range(n) if size[i] > 120])
home = ndi.binary_fill_holes(ndi.binary_closing(land_of > 0, iterations=12)) | (land_of > 0)
near_i = ndi.distance_transform_edt(land_of == 0, return_indices=True)[1]
nation = np.where(home, land_of[near_i[0], near_i[1]], 0)
land = home | poly(WEST) | poly(NORTH)
land = ndi.gaussian_filter(land.astype(float), 3) > 0.5
# 大片的水（大河、湖）過不去；細的支流可以涉水
big = ndi.binary_opening(cyan, structure=ndi.iterate_structure(ndi.generate_binary_structure(2, 1), 5))
big = ndi.binary_dilation(big, iterations=2) & cyan
lab, n = ndi.label(big)
big = np.isin(lab, [i + 1 for i, k in enumerate(ndi.sum(big, lab, range(1, n + 1))) if k > 1000])
small = cyan & ~big
water_d = ndi.gaussian_filter(np.minimum(signed(big), signed(~land)), 1.6)
water_d = np.minimum(water_d, ndi.gaussian_filter(signed(small), 1.0) - 0.7)      # 支流很細，畫寬一點才不會斷
sea = ~land & ~cyan
print("land", land.mean().round(3), "big", big.sum(), "small", small.sum())

# ---------------------------------------------------------------------------
# 山
# ---------------------------------------------------------------------------
wob = noise(14, 3) * 2.2 + noise(6, 4) * 1.2
mount_d = np.full(land.shape, 1e3)                                  # 離山腳多遠（單位），裡面是負的
for pts, r in RANGES:
    mount_d = np.minimum(mount_d, (line_dist(pts) - r + wob) / PX)
beyond = poly(NORTH) & (nation != 3)
mount_d = np.minimum(mount_d, signed(beyond & land) + wob / PX)
rock = (mount_d < 0) & land

# ---------------------------------------------------------------------------
# 擋路：海、大水、山、長城；橋與關口打通
# ---------------------------------------------------------------------------
block = sea | big | rock
walls, gates = [], {}
for w in WALLS:
    block |= line_dist(w["at"]) < 3.5
for w in WALLS:
    openings = []
    for gate_name, g, show in w["gates"]:
        a, b = min(zip(w["at"], w["at"][1:]), key=lambda s: np.hypot((s[0][0] + s[1][0]) / 2 - g[0], (s[0][1] + s[1][1]) / 2 - g[1]))
        t = np.array(b, float) - a
        t /= np.hypot(*t)
        g = np.array(a) + t * np.dot(np.array(g) - a, t)
        along = (SX - g[0]) * t[0] + (SY - g[1]) * t[1]
        across = -(SX - g[0]) * t[1] + (SY - g[1]) * t[0]
        block &= ~((np.abs(along) < 6.5) & (np.abs(across) < 14))
        gates[gate_name] = tuple(g)
        openings.append({"at": unit(g), "name": gate_name, "show": show, "turn": round(float(np.degrees(np.arctan2(t[1], t[0]))), 1)})
    walls.append({"name": w["name"], "at": [unit(p) for p in w["at"]], "gates": openings})
bridges = []
deck = np.zeros(land.shape, bool)


def add_bridge(name, at, turn, wet):
    """沿 turn 方向量水面多寬，兩端各多伸 1.5 單位"""
    c, s = np.cos(np.radians(turn)), np.sin(np.radians(turn))
    line = [int(k) for k in range(-40, 41) if wet[int(at[1] - Y0 + s * k), int(at[0] - X0 + c * k)]]
    run = [k for k in line if all(j in line for j in range(min(k, 0), max(k, 0) + 1))] or [0]
    mid = (run[0] + run[-1]) / 2
    at = (at[0] + c * mid, at[1] + s * mid)
    length = (run[-1] - run[0]) / PX + 3.0
    along = (SX - at[0]) * c + (SY - at[1]) * s
    across = -(SX - at[0]) * s + (SY - at[1]) * c
    m = (np.abs(along) < length * PX / 2 + 2) & (np.abs(across) < 6)
    bridges.append({"name": name, "at": unit(at), "turn": round(float(turn), 1), "len": round(length, 1), "big": name != ""})
    return m


for name, at, turn in BRIDGES:
    m = add_bridge(name, at, turn, big)
    deck |= m
    block &= ~m

# ---------------------------------------------------------------------------
# 尋路格子：四格都走得通才算通。走不到的小口袋也擋掉，所以通的地方全部連在一起
# ---------------------------------------------------------------------------
bl = block.reshape(H, PX, W, PX).any((1, 3))
nav = bl.reshape(H // NAV, NAV, W // NAV, NAV).any((1, 3))
lab, n = ndi.label(~nav)
sites = {s[0]: s for s in SITES}


def nav_of(p):
    u = unit(p)
    return int((u[1] + H / 2) // NAV), int((u[0] + W / 2) // NAV)


def gate_of(s):
    return s[4][0], s[4][1] + REACH * PX


main = lab[nav_of(gate_of(sites["a_capital"]))]
for s in SITES:
    assert lab[nav_of(gate_of(s))] == main, "走不到 " + s[1]
for g in gates:
    assert lab[nav_of(gates[g])] == main, "走不到 " + g
nav |= lab != main
bl = np.repeat(np.repeat(nav, NAV, 0), NAV, 1)

# ---------------------------------------------------------------------------
# 小山丘與小樹林：隨機撒在平地上（種子固定），道路會順著繞，不會一直線（Leo 2026-12-24）
# ---------------------------------------------------------------------------
rng = np.random.default_rng(12)
keep_off = [s[4] for s in SITES[:FIRST_SITES]] + list(gates.values()) + [b[1] for b in BRIDGES]
spots = []                                                          # 草圖座標 x、y，半徑，丘頂幾單位高（0 = 樹林）
for _ in range(6000):
    x, y = rng.uniform(X0, X0 + W * PX - 1), rng.uniform(max(Y0, 0), Y0 + H * PX - 1)
    r = rng.uniform(15, 34)
    i, j = int(y - Y0), int(x - X0)
    if len(spots) >= 130 or block[i, j] or water_d[i, j] < 7 or mount_d[i, j] < 9:
        continue
    if any(np.hypot(x - q[0], y - q[1]) < r + 32 for q in keep_off) or any(np.hypot(x - q[0], y - q[1]) < (r + q[2]) * 1.15 + 14 for q in spots):
        continue
    spots.append((x, y, r, min(rng.uniform(2.2, 4.6), r / PX * 0.32) if len(spots) % 5 < 3 else 0.0))
# D 國森林多、起伏大（Leo 2026-12-24）：境內再撒一輪，排得更密、丘更高更大
rough = nation == 4
d_spots = []
for _ in range(6000):
    x, y = rng.uniform(1540, 1820), rng.uniform(230, 730)
    r = rng.uniform(17, 38)
    i, j = int(y - Y0), int(x - X0)
    if len(d_spots) >= 40 or not rough[i, j] or block[i, j] or water_d[i, j] < 7 or mount_d[i, j] < 6:
        continue
    if any(np.hypot(x - q[0], y - q[1]) < r + 26 for q in keep_off) or any(np.hypot(x - q[0], y - q[1]) < (r + q[2]) * 0.85 for q in spots + d_spots):
        continue
    d_spots.append((x, y, r, min(rng.uniform(3.6, 6.0), r / PX * 0.36) if len(d_spots) % 2 else 0.0))
spots += d_spots
spots = [q for q in spots if all(np.hypot(q[0] - s[4][0], q[1] - s[4][1]) >= q[2] * 0.6 + 26 for s in SITES[FIRST_SITES:])]
knolls = [q for q in spots if q[3] > 0]
bumpy = noise(18, 31) * 5
knoll_d = np.min([np.hypot(SX - x, SY - y) - r for x, y, r, _ in knolls], 0) + bumpy       # 草圖像素，裡面是負的
print("knolls", len(knolls), "woods", len(spots) - len(knolls))

# ---------------------------------------------------------------------------
# 地形種類（跟 BattleTerrain.Type 同一個順序）
# ---------------------------------------------------------------------------
kind = np.full(land.shape, PLAINS)
wood_d = np.min([np.hypot(SX - x, SY - y) - r for (x, y), r in FORESTS + [((q[0], q[1]), q[2]) for q in spots if q[3] == 0]], 0) + noise(16, 21) * 9      # 草圖像素，裡面是負的
wood_d = np.maximum(wood_d, 14 * PX - np.min([np.hypot(SX - s[4][0], SY - s[4][1]) for s in SITES], 0))
kind[wood_d < 0] = FOREST
kind[(mount_d < 7.0) | (knoll_d < 0)] = HILLS
kind[nation == 3] = SNOW
kind[beyond] = SNOW
inland = signed(cyan)
kind[inland < 5.0] = RIVER
kind = kind[::PX, ::PX]

# ---------------------------------------------------------------------------
# 道路：尋路後修圓；過支流的地方自動架橋
# ---------------------------------------------------------------------------
cost = np.where(nav, -1.0, 1.0)
kn = kind[::NAV, ::NAV]
cost = np.where(cost > 0, 1.0 + 1.5 * np.clip(0.5 + noise(44, 33)[::PX * NAV, ::PX * NAV], 0, 1.6), cost)      # 起伏不平：路不會拉成直線
cost = np.where((cost > 0) & (kn == RIVER), 1.8, cost)
cost = np.where((cost > 0) & (water_d[::PX * NAV, ::PX * NAV] < 0.8), 9.0, cost)          # 過水的地方貴：路會垂直過河，橋才短
cost = np.where((cost > 0) & (kn == FOREST), 4.0, cost)
cost = np.where((cost > 0) & (kn == HILLS), 3.2, cost)
wide = ndi.distance_transform_edt(~nav)
cost = np.where((cost > 0) & (wide < 3), cost + 0.8, cost)
for s in SITES:                                                      # 路繞過據點，不從城裡穿過去
    r0, c0 = nav_of(s[4])
    rr, cc = np.ogrid[:nav.shape[0], :nav.shape[1]]
    ring = (np.hypot(rr - r0, cc - c0) * NAV < FLAT[s[2]] - 0.5) & (rr < r0 + REACH / NAV - 1)
    cost = np.where((cost > 0) & ring, 30.0, cost)
roads = []
road_px = Image.new("L", (W * PX, H * PX), 1)
bl_px = np.repeat(np.repeat(bl, PX, 0), PX, 1)


def ends(k):
    return gate_of(sites[k]) if k in sites else gates[k]


for a, b, via in ROADS if DRAW_ROADS else []:
    stops = [ends(a)] + via + [ends(b)]
    path = []
    for p, q in zip(stops, stops[1:]):
        idx, _ = route_through_array(cost, nav_of(p), nav_of(q), fully_connected=True, geometric=True)
        path += idx if not path else idx[1:]
    for r, c in path:                                                # 走過的路比較便宜，後面的路會併進來
        cost[r, c] = min(cost[r, c], 0.55)
    pts = np.array([((c + 0.5) * NAV * PX, (r + 0.5) * NAV * PX) for r, c in path], float)
    pts = np.column_stack([ndi.gaussian_filter1d(pts[:, i], 3.0, mode="nearest") for i in (0, 1)])
    ImageDraw.Draw(road_px).line([tuple(p) for p in pts], fill=0)
    roads.append(pts)
    wet = [i for i, p in enumerate(pts) if water_d[int(p[1]), int(p[0])] < 0.2 and not deck[int(p[1]), int(p[0])]]
    for i in wet:
        at = pts[i]
        if all(np.hypot(*(np.array(unit((at[0] + X0, at[1] + Y0))) - e["at"])) > 10 for e in bridges):
            t = pts[min(i + 2, len(pts) - 1)] - pts[max(i - 2, 0)]
            deck |= add_bridge("", (at[0] + X0, at[1] + Y0), np.degrees(np.arctan2(t[1], t[0])), water_d < 0)
road_d = ndi.distance_transform_edt(np.array(road_px)) / PX if DRAW_ROADS else np.full(land.shape, 99.0)

# ---------------------------------------------------------------------------
# 高度
# ---------------------------------------------------------------------------
ridge = 1.0 - np.abs(noise(16, 8))
inner = np.clip(-mount_d, 0, 7.5)
h = inner ** 0.95 * 1.75 * np.clip(0.45 + 0.75 * ridge + 0.25 * noise(7, 9), 0.35, 1.5)
h += np.clip(1 - np.clip(mount_d, 0, None) / 8.0, 0, 1) ** 2 * (0.9 + 0.7 * noise(12, 10)).clip(0) * land
h += 0.35 * noise(50, 12) * np.clip(mount_d / 8.0, 0, 1)             # 平地微微起伏
h += 1.1 * noise(34, 14) * ndi.gaussian_filter(rough.astype(float), 10) * np.clip(mount_d / 8.0, 0, 1)
for x, y, r, top in knolls:
    k = np.clip(1 - np.hypot(SX - x, SY - y) / (r * 1.15) + bumpy / 60, 0, 1)
    h += top * k * k * (3 - 2 * k)
h *= np.clip(water_d / 4.0, 0, 1)
h -= 1.2 * (1 - np.clip((water_d + 0.2) / 2.0, 0, 1))
for s in SITES:
    d = np.hypot(SX - s[4][0], SY - s[4][1]) / PX
    up = 1.2 if s[2] == "castle" else 0.1
    k = np.clip((d - FLAT[s[2]]) / 4.0, 0, 1)
    h = up * (1 - k) + h * k
h = np.clip(down(h), H_MIN, H_MAX)
h16 = ((h - H_MIN) / (H_MAX - H_MIN) * 65535).astype(int)

# ---------------------------------------------------------------------------
# 輸出
# ---------------------------------------------------------------------------
deck_u = deck[::PX, ::PX]
nat_u = nation[::PX, ::PX]
r = kind | (bl * BLOCK) | (nat_u << 4) | (deck_u * BRIDGE)


def png(name, *ch):
    a = np.stack([np.clip(np.round(c), 0, 255).astype(np.uint8) for c in ch], 2)
    Image.fromarray(a).save(OUT + name + ".png")
    return a


png("_data", r, h16 >> 8, h16 & 255)
wd = down(water_d)
png("_splat", np.clip((WATER_EDGE + wd) / 16, 0, 1) * 255, np.clip(0.5 - down(wood_d) / PX / 16, 0, 1) * 255 * (nat_u != 3), np.clip(np.maximum(7.0 - down(mount_d), -down(knoll_d) / PX) / 16 + 0.5, 0, 1) * 255 * (nat_u != 3))
snow = ndi.gaussian_filter(((nation == 3) | beyond).astype(float), 5)
png("_splat2", np.clip(down(road_d) / 8, 0, 1) * 255, np.clip(0.5 - down(mount_d) / 16, 0, 1) * 255, down(snow) * 255)
edge = np.zeros((H * PX, W * PX, 3))                                # 國界比較細，用草圖的解析度；山上不畫
for k in range(1, 6):
    m = nation == k
    band = m & (ndi.distance_transform_edt(m) <= 2.2) & ndi.binary_dilation((nation != k) & (nation > 0), iterations=3) & (water_d > 0.5) & ~rock
    edge[band] = COLORS[NATIONS[k]]
png("_border", *np.moveaxis(edge, 2, 0))

# 全圖：淡彩底色＋山的陰影
base = np.empty((H, W, 3))
base[:] = (196, 178, 138)
for k in range(1, 6):
    base[nat_u == k] = np.array(COLORS[NATIONS[k]]) * 0.45 + np.array((226, 210, 172)) * 0.55
base[kind == FOREST] *= (0.74, 0.84, 0.70)
base[beyond[::PX, ::PX]] = (214, 216, 214)
gy, gx = np.gradient(h)
base *= np.clip(1.0 - (gx + gy) * 0.22, 0.45, 1.35)[..., None]
rk = down(rock.astype(float))[..., None]
base = base * (1 - rk * 0.45) + np.array((92, 80, 70)) * rk * 0.45 * np.clip(1.0 - (gx + gy) * 0.3, 0.3, 1.8)[..., None]
base[down(road_d) < 0.7] = (122, 92, 60)
base[wd < 0] = (96, 146, 166)
base[(wd < 0) & (wd > -1)] = (62, 104, 124)
im = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8))
d = ImageDraw.Draw(im)
for w in walls:
    d.line([(x + W / 2, y + H / 2) for x, y in w["at"]], fill=(120, 62, 36), width=3)
for b in bridges:
    if b["big"]:
        x, y = b["at"][0] + W / 2, b["at"][1] + H / 2
        d.line([(x - b["len"] / 2, y), (x + b["len"] / 2, y)], fill=(70, 46, 28), width=3)
im.save(OUT + "_overview.png")

json.dump({
    "size": [W, H],
    "settlements": [{"id": s[0], "name": s[1], "kind": s[2], "nation": s[3], "at": unit(s[4]), "capital": s[5]} for s in SITES],
    "walls": walls, "bridges": bridges,
    "roads": [[unit((p[0] + X0, p[1] + Y0)) for p in r[::2]] for r in roads],
    "places": [{"name": n, "at": unit(p)} for n, p in PLACES],
}, open(OUT + ".json", "w"), ensure_ascii=False, indent="\t")
print("bridges", len(bridges), "open", (~nav).mean().round(3))
