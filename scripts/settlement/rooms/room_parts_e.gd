class_name RoomPartsE
extends RefCounted
## E 國室內專屬的零件；名稱寫進 OWN 就優先於 RoomParts 的同名零件。寫法同 RoomParts（可以直接用 RoomParts.light、flame、pal…）。
## 也可以整面換掉外殼：寫 roof(k, r) 或 wall(k, r, side)，名稱放進 SHELL；r 是整份格局，只想在某幾間換就在裡面判斷、其他轉回 RoomShell。
##
## E 國的樣子（Leo 2026-12-25）：深灰石牆、粗木樑柱用鍛鐵箍包角（不是鉚釘鋼樑）、少量木雕、全國同一款鐵砧家徽。
## 外殼兩種 style：stone_hall 大廳（方石、腰線、石座木壁柱）、stone_inn 旅店（毛石、木柱）。壁柱對齊格局的 col_z（屋架的位置），窗戶要避開。

const L := TownKit.L
const OWN := ["throne", "chair", "armor", "statue", "banner", "fireplace", "column", "rug", "weaponwall", "toolwall", "kinwall", "heirloom", "scales", "xbowrack", "ore", "goods"]
const SHELL := ["wall", "roof"]
const STRAP := Color(0.46, 0.47, 0.52)       # 鍛鐵箍
const BLADE := Color(0.95, 0.97, 1.02)
const HALL_STONE := Color(0.38, 0.41, 0.50)
const INN_STONE := Color(0.45, 0.47, 0.54)
const CLOTH_DIM := Color(0.42, 0.44, 0.52)     # 椅墊、盔甲襯布壓成炭灰


static func _wood(o: Dictionary) -> Color:
	return RoomShell.PAL[o.get("nat", "e")]["wood"]


# ---------------------------------------------------------------------------
# 外殼
# ---------------------------------------------------------------------------
static func wall(k: TownKit, r: Dictionary, side: String) -> void:
	var st: String = r["style"]
	if not st in ["stone_hall", "stone_inn"]:
		RoomShell.wall(k, r, side)
		return
	var hall := st == "stone_hall"
	var hl: float = (r["w"] if side in ["n", "s"] else r["d"]) * 0.5
	var h: float = r["h"]
	var wood: Color = RoomShell.PAL["e"]["wood"]
	var stone := HALL_STONE if hall else INN_STONE
	RoomShell._face(k, L.ASHLAR if hall else L.RUBBLE, hl, 0, h, stone)
	k.box(L.ASHLAR, Vector3(-hl, 0, 0), Vector3(hl, 0.5, 0.14), stone * 0.82, -1, "-y-z")
	if hall:                                        # 木雕腰線，鐵飾帶
		var y: float = r.get("band", h * 0.46)
		k.box(L.WOOD, Vector3(-hl, y - 0.24, 0), Vector3(hl, y + 0.24, 0.1), wood * 1.05, 0, "-z")
		var n := maxi(roundi(hl), 1)
		for i in n:
			k.decor("iron_band", Vector3((i + 0.5 - n * 0.5) * hl * 2.0 / n, y, 0.08), Vector3.RIGHT, hl / n, STRAP * 1.5)
	else:
		k.box(L.WOOD, Vector3(-hl, h - 0.34, 0), Vector3(hl, h - 0.06, 0.16), wood * 0.9, 0, "-z")
	for x: float in _posts_at(r, side):
		_wall_post(k, x, h, wood, hall)
	RoomShell.wall(k, r, side)                      # 沒有這種 style：只補碰撞、門、窗


## 壁柱位置：東、西牆在每道屋架底下；北、南牆平均分
static func _posts_at(r: Dictionary, side: String) -> Array:
	if side in ["n", "s"]:
		var hl: float = r["w"] * 0.5
		var out := [-hl, hl]
		for x: float in r.get("posts_" + side, []):
			out.append(x)
		return out
	return r["col_z"].map(func(z: float) -> float: return z if side == "e" else -z)


static func _wall_post(k: TownKit, x: float, h: float, wood: Color, hall: bool) -> void:
	var q := 0.24 if hall else 0.17
	k.box(L.ASHLAR, Vector3(x - q - 0.14, 0, 0), Vector3(x + q + 0.14, 0.62, q * 2.0 + 0.1), HALL_STONE * 0.9, -1, "-y-z")
	k.box(L.WOOD, Vector3(x - q, 0.62, 0), Vector3(x + q, h, q * 2.0), wood, 1, "-y-z")
	for y: float in ([0.72, h * 0.36, h * 0.68] if hall else [0.72, h * 0.62]):
		k.box(L.METAL, Vector3(x - q - 0.03, y, 0), Vector3(x + q + 0.03, y + 0.13, q * 2.0 + 0.04), STRAP, -1, "-z")


## 屋架：每道 col_z 一根大木樑，兩端弧形斜撐，接頭用鐵箍；中間兩根縱樑
static func roof(k: TownKit, r: Dictionary) -> void:
	if not r["style"] in ["stone_hall", "stone_inn"]:
		RoomShell.roof(k, r)
		return
	var hall: bool = r["style"] == "stone_hall"
	var w: float = r["w"] * 0.5
	var d: float = r["d"] * 0.5
	var h: float = r["h"]
	var wood: Color = RoomShell.PAL["e"]["wood"]
	var t := 0.46 if hall else 0.34
	var y := h - 0.42
	var cx: float = r.get("col_x", 0.0)
	for z: float in r["col_z"]:
		k.beam(Vector3(-w, y, z), Vector3(w, y, z), t, t, wood * 0.95)
		var ends := [[-w, 1.0], [w, -1.0]]
		if cx > 0.0:
			ends.append_array([[-cx, -1.0], [-cx, 1.0], [cx, -1.0], [cx, 1.0]])
		for e: Array in ends:
			_arch_brace(k, Vector3(e[0], y, z), e[1], 2.4 if hall else 1.3, t * 0.62, wood * 0.88)
		for x: float in [-w * 0.98, -w * 0.45, 0.0, w * 0.45, w * 0.98]:
			_strap(k, Vector3(x, y, z), t)
	for x: float in [-w * 0.45, w * 0.45]:
		k.beam(Vector3(x, h - 0.12, -d), Vector3(x, h - 0.12, d), t * 0.66, t * 0.5, wood * 0.84)
	k.quad(L.PLANK, [Vector3(-w, h, -d), Vector3(w, h, -d), Vector3(w, h, d), Vector3(-w, h, d)], Vector3.DOWN, [Vector2(-w, -d), Vector2(w, -d), Vector2(w, d), Vector2(-w, d)], wood * 0.5)


## 弧形斜撐：從柱子（往下 s）彎到樑（往 dir 方向 s）
static func _arch_brace(k: TownKit, p: Vector3, dir: float, s: float, t: float, tint: Color) -> void:
	var prev := p + Vector3(dir * 0.1, -s, 0)
	for i in range(1, 6):
		var a := PI * 0.5 * i / 5.0
		var q := p + Vector3(dir * (0.1 + s * (1.0 - cos(a))), -s * (1.0 - sin(a)), 0)
		k.beam(prev, q, t, t, tint)
		prev = q


static func _strap(k: TownKit, p: Vector3, t: float) -> void:
	var q := t * 0.5 + 0.03
	k.box(L.METAL, p + Vector3(-0.11, -q, -q), p + Vector3(0.11, q, q), STRAP)


## 獨立柱：八角石柱，三道鍛鐵箍；wood = 木柱
static func column(k: TownKit, o: Dictionary) -> void:
	var h: float = o["h"]
	var wood := _wood(o)
	k.box(L.ASHLAR, Vector3(-0.58, 0, -0.58), Vector3(0.58, 0.55, 0.58), HALL_STONE * 0.86, -1, "-y")
	if o.get("wood", false):
		k.box(L.WOOD, Vector3(-0.2, 0.5, -0.2), Vector3(0.2, h, 0.2), wood, 1)
		for y: float in [0.62, h * 0.5, h - 0.9]:
			k.box(L.METAL, Vector3(-0.23, y, -0.23), Vector3(0.23, y + 0.13, 0.23), STRAP)
	else:
		k.push_at(Vector3.ZERO, 22.5)
		k.cyl(L.ASHLAR, Vector3(0, 0.55, 0), 0.52, 0.44, 0.22, 8, HALL_STONE * 1.05)
		k.cyl(L.ASHLAR, Vector3(0, 0.6, 0), 0.42, 0.42, h - 1.3, 8, HALL_STONE, false)
		for y: float in [1.0, h * 0.42, h - 1.2]:
			k.cyl(L.METAL, Vector3(0, y, 0), 0.46, 0.46, 0.13, 8, STRAP)
		k.cyl(L.ASHLAR, Vector3(0, h - 0.95, 0), 0.44, 0.66, 0.35, 8, HALL_STONE * 1.05)
		k.pop()
		k.box(L.ASHLAR, Vector3(-0.6, h - 0.62, -0.6), Vector3(0.6, h - 0.42, 0.6), HALL_STONE * 1.05)
	k.col_box(Vector3(-0.5, 0, -0.5), Vector3(0.5, h, 0.5))


# ---------------------------------------------------------------------------
# 座位、火、地上的布
# ---------------------------------------------------------------------------
## 主座與家族座：同一款鐵骨高背椅，家族座只小一點點（big = false），表示同一個家族
static func throne(k: TownKit, o: Dictionary) -> void:
	var s := 1.0 if o.get("big", true) else 0.90
	k.push(Transform3D(Basis().scaled(Vector3.ONE * s), Vector3.ZERO))
	_dim(k, "throne", {"nat": "e"})
	k.pop()
	k._cols.pop_back()                              # 碰撞不能跟著縮放，重加一個
	k.col_box(Vector3(-0.7, 0, -0.55) * s, Vector3(0.7, 1.6, 0.4) * s)


static func chair(k: TownKit, o: Dictionary) -> void:
	_dim(k, "chair", o)


static func armor(k: TownKit, o: Dictionary) -> void:
	_dim(k, "armor", o)


## 掛旗：國家色深灰底、暗紅窄邊、鐵灰家徽
static func banner(k: TownKit, o: Dictionary) -> void:
	k.tints[L.CLOTH] = Color(0.30, 0.40, 0.50)
	RoomParts.banner(k, o.merged({"c": Color(0.14, 0.135, 0.15)}))
	k.tints.erase(L.CLOTH)


## 先祖石像：石頭跟牆同一種深灰
static func statue(k: TownKit, o: Dictionary) -> void:
	k.stone = Color(0.56, 0.60, 0.70)
	RoomParts.statue(k, o)
	k.stone = Color.WHITE


## 沿用共用零件，只把布料壓暗
static func _dim(k: TownKit, id: String, o: Dictionary) -> void:
	k.tints[L.CLOTH] = CLOTH_DIM
	Callable(RoomParts, id).call(k, o)
	k.tints.erase(L.CLOTH)


## 石砌大壁爐：方石爐口、鐵箍包角的木爐額、往上收的石煙罩。選項同 RoomParts.fireplace；crest = 煙罩上掛家徽
static func fireplace(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 2.6) * 0.5
	var h: float = o.get("h", 1.7)
	var top: float = o.get("top", 6.0)
	var c := HALL_STONE * 0.94
	var wood := _wood(o)
	for s: float in [-1.0, 1.0]:
		k.box(L.ASHLAR, Vector3(minf(s * w, s * (w + 0.5)), 0, 0), Vector3(maxf(s * w, s * (w + 0.5)), h, 1.0), c, -1, "-y-z")
		k.box(L.ASHLAR, Vector3(minf(s * w, s * (w + 0.62)), h - 0.4, 0), Vector3(maxf(s * w, s * (w + 0.62)), h, 1.14), c * 1.1, -1, "-z")
	k.quad(L.SLAB, [Vector3(-w, 0, 0.05), Vector3(w, 0, 0.05), Vector3(w, h, 0.05), Vector3(-w, h, 0.05)], Vector3.BACK, [Vector2(0, 0), Vector2(w * 2, 0), Vector2(w * 2, -h), Vector2(0, -h)], Color(0.30, 0.26, 0.24))
	k.box(L.WOOD, Vector3(-w - 0.7, h, 0), Vector3(w + 0.7, h + 0.4, 1.2), wood, 0, "-z")
	for x: float in [-w - 0.6, 0.0, w + 0.6]:
		k.box(L.METAL, Vector3(x - 0.12, h - 0.02, 0), Vector3(x + 0.12, h + 0.42, 1.23), STRAP, -1, "-z")
	k.frustum(L.ASHLAR, Vector2(-w - 0.45, 0), Vector2(w + 0.45, 1.0), h + 0.4, Vector2(-w * 0.5, 0), Vector2(w * 0.5, 0.55), minf(top, h + 2.6), c, false, "-z")
	if top > h + 2.6:
		k.box(L.ASHLAR, Vector3(-w * 0.5, h + 2.6, 0), Vector3(w * 0.5, top, 0.55), c * 0.96, -1, "-y-z")
	k.box(L.SLAB, Vector3(-w - 0.6, 0, 0.9), Vector3(w + 0.6, 0.08, 1.7), Color(0.62, 0.61, 0.62), -1, "-y")
	if o.get("crest", false):
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.18), Vector3(0, h + 1.5, 0.86)))
		k.decor("crest_e", Vector3.ZERO, Vector3.RIGHT, 1.7, Color(0.30, 0.32, 0.38))
		k.pop()
	RoomParts._logs(k, Vector3(0, 0, 0.5), w * 0.7)
	RoomParts._fire(k, Vector3(0, 0.2, 0.5), 0.9)
	RoomParts.light(k, Vector3(0, 1.1, 1.6), Color(1.0, 0.58, 0.26), o.get("e", 5.0), o.get("range", 11.0), true)
	k.col_box(Vector3(-w - 0.6, 0, 0), Vector3(w + 0.6, top, 1.1))


## 地毯：炭灰底、鐵灰邊，素的
static func rug(k: TownKit, o: Dictionary) -> void:
	var w: float = o["w"] * 0.5
	var d: float = o["d"] * 0.5
	for e: Array in [[0.0, Color(0.030, 0.032, 0.042), 0.018], [0.12, Color(0.13, 0.14, 0.17), 0.024], [0.24, o.get("c", Color(0.040, 0.042, 0.055)), 0.030]]:
		var a: float = w - e[0]
		var b: float = d - e[0]
		k.quad(L.CLOTH, [Vector3(-a, e[2], -b), Vector3(a, e[2], -b), Vector3(a, e[2], b), Vector3(-a, e[2], b)], Vector3.UP, [Vector2(-a, -b), Vector2(a, -b), Vector2(a, b), Vector2(-a, b)], e[1])


# ---------------------------------------------------------------------------
# 靠牆
# ---------------------------------------------------------------------------
## 一根直立的長柄：木桿從 y0 到 y1
static func _haft(k: TownKit, x: float, y0: float, y1: float, z := 0.16) -> void:
	k.box(L.WOOD, Vector3(x - 0.035, y0, z - 0.03), Vector3(x + 0.035, y1, z + 0.03), Color(1.0, 0.80, 0.62), 1)


static func _sword(k: TownKit, x: float, top: float, z := 0.16) -> void:
	k.box(L.WOOD, Vector3(x - 0.035, top - 0.22, z - 0.03), Vector3(x + 0.035, top, z + 0.03), TownKit.DARK, 1)
	k.box(L.METAL, Vector3(x - 0.16, top - 0.28, z - 0.035), Vector3(x + 0.16, top - 0.21, z + 0.035), STRAP)
	k.frustum(L.METAL, Vector2(x - 0.02, z - 0.012), Vector2(x + 0.02, z + 0.012), top - 1.25, Vector2(x - 0.055, z - 0.015), Vector2(x + 0.055, z + 0.015), top - 0.28, BLADE, false)


## 牆上的兵器：兩道木橫條掛著 n 把劍與斧輪流，底下幾支長矛斜靠
static func weaponwall(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 6)
	var y: float = o.get("y", 2.7)
	var hw := n * 0.24 + 0.15
	var wood := _wood(o)
	for yy: float in [y - 0.34, y - 0.95]:
		k.box(L.WOOD, Vector3(-hw, yy, 0), Vector3(hw, yy + 0.12, 0.1), wood * 0.95, 0, "-z")
	for i in n:
		var x := (i + 0.5 - n * 0.5) * 0.48
		if i % 3 == 2:
			_haft(k, x, y - 1.3, y)
			k.frustum(L.METAL, Vector2(x + 0.02, 0.13), Vector2(x + 0.1, 0.19), y - 0.38, Vector2(x + 0.02, 0.13), Vector2(x + 0.3, 0.19), y - 0.06, BLADE, false)
		else:
			_sword(k, x, y)
	if o.get("spears", true):
		for i in 3:
			var x := hw + 0.25 + i * 0.22
			k.beam(Vector3(x, 0, 0.5), Vector3(x, 2.5, 0.1), 0.05, 0.05, Color(1.0, 0.80, 0.62))
			k.beam(Vector3(x, 2.5, 0.1), Vector3(x, 2.85, 0.05), 0.09, 0.03, BLADE, L.METAL)


## 礦工的工具牆：木板上掛十字鎬、鐵鎚、鏟子、繩圈
static func toolwall(k: TownKit, o: Dictionary) -> void:
	var y: float = o.get("y", 2.5)
	var wood := _wood(o)
	k.box(L.WOOD, Vector3(-1.45, y - 0.1, 0), Vector3(1.45, y + 0.06, 0.09), wood, 0, "-z")
	k.box(L.WOOD, Vector3(-1.45, 1.05, 0), Vector3(1.45, 1.19, 0.09), wood, 0, "-z")
	for x: float in [-1.15, 0.15]:                  # 十字鎬
		_haft(k, x, y - 1.1, y + 0.05)
		for s: float in [-1.0, 1.0]:
			k.beam(Vector3(x, y - 0.02, 0.17), Vector3(x + s * 0.25, y - 0.05, 0.17), 0.06, 0.08, STRAP * 1.4, L.METAL)
			k.beam(Vector3(x + s * 0.25, y - 0.05, 0.17), Vector3(x + s * 0.42, y - 0.16, 0.17), 0.05, 0.05, STRAP * 1.4, L.METAL)
	_haft(k, -0.5, y - 0.95, y)                      # 大鎚
	k.box(L.METAL, Vector3(-0.68, y - 0.12, 0.08), Vector3(-0.32, y + 0.08, 0.26), STRAP * 1.5)
	for x: float in [0.72, 1.02]:                    # 鏟子，頭朝下
		_haft(k, x, 0.55, 1.75)
		k.box(L.METAL, Vector3(x - 0.12, 0.2, 0.14), Vector3(x + 0.12, 0.58, 0.18), STRAP * 1.5)
	for i in 10:                                    # 繩圈
		var a := TAU * i / 10.0
		var b := TAU * (i + 1) / 10.0
		k.beam(Vector3(1.24 + sin(a) * 0.17, y - 0.28 + cos(a) * 0.26, 0.14), Vector3(1.24 + sin(b) * 0.17, y - 0.28 + cos(b) * 0.26, 0.14), 0.08, 0.07, Color(0.72, 0.58, 0.38), L.CLOTH)


## 家族名牌牆：一面大家徽，底下一排排小鐵牌，每位祖先一塊
static func kinwall(k: TownKit, o: Dictionary) -> void:
	var y: float = o.get("y", 3.0)
	var n: int = o.get("n", 7)
	var hw := n * 0.24 + 0.2
	k.box(L.WOOD, Vector3(-hw, y - 1.75, 0), Vector3(hw, y - 0.1, 0.08), _wood(o) * 0.8, 0, "-z")
	k.box(L.METAL, Vector3(-hw - 0.05, y - 0.12, 0), Vector3(hw + 0.05, y, 0.12), STRAP, -1, "-z")
	k.decor("crest_e", Vector3(0, y + 0.72, 0.08), Vector3.RIGHT, 2.0, Color(0.36, 0.38, 0.44))
	for j in 3:
		for i in n:
			var x := (i + 0.5 - n * 0.5) * 0.48
			var yy := y - 0.42 - j * 0.52
			k.box(L.METAL, Vector3(x - 0.17, yy - 0.2, 0.08), Vector3(x + 0.17, yy + 0.2, 0.12), Color(0.70, 0.71, 0.76) * (1.0 - 0.12 * j), -1, "-z")
			k.box(L.ROCK, Vector3(x - 0.1, yy + 0.02, 0.12), Vector3(x + 0.1, yy + 0.05, 0.125), Color(0.2, 0.2, 0.22), -1, "-z")
			k.box(L.ROCK, Vector3(x - 0.07, yy - 0.08, 0.12), Vector3(x + 0.07, yy - 0.05, 0.125), Color(0.2, 0.2, 0.22), -1, "-z")


## 弩架：木架上三把弩、底下箭筒
static func xbowrack(k: TownKit, o: Dictionary) -> void:
	var wood := _wood(o)
	for x: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(x - 0.07, 0, 0.05), Vector3(x + 0.07, 2.1, 0.19), wood, 1, "-y")
	for i in 3:
		var y := 0.85 + i * 0.5
		k.box(L.WOOD, Vector3(-1.0, y - 0.05, 0.08), Vector3(1.0, y + 0.02, 0.2), wood * 0.9, 0)
		k.beam(Vector3(-0.55, y + 0.1, 0.24), Vector3(0.5, y + 0.1, 0.24), 0.08, 0.1, Color(1.0, 0.78, 0.58))
		for s: float in [-1.0, 1.0]:
			k.beam(Vector3(0.44, y + 0.1, 0.24), Vector3(0.28, y + 0.1 + s * 0.2, 0.24), 0.05, 0.05, STRAP * 1.4, L.METAL)
	for x: float in [-0.6, 0.0, 0.6]:
		k.cyl(L.WOOD, Vector3(x, 0, 0.3), 0.14, 0.16, 0.5, 7, wood)
		for i in 4:
			k.beam(Vector3(x - 0.08 + i * 0.05, 0.4, 0.3), Vector3(x - 0.1 + i * 0.06, 0.72, 0.28), 0.025, 0.025, Color(1.1, 0.9, 0.7))
	k.col_box(Vector3(-1.1, 0, 0), Vector3(1.1, 2.0, 0.45))


# ---------------------------------------------------------------------------
# 地上
# ---------------------------------------------------------------------------
## 祖傳鐵砧：開國時的老鐵砧，放在低石台上，四角鐵柱拉著鍊子
static func heirloom(k: TownKit, o: Dictionary) -> void:
	k.box(L.ASHLAR, Vector3(-1.0, 0, -1.0), Vector3(1.0, 0.22, 1.0), HALL_STONE * 0.9, -1, "-y")
	k.box(L.ASHLAR, Vector3(-0.72, 0.22, -0.72), Vector3(0.72, 0.42, 0.72), HALL_STONE * 1.05, -1, "-y")
	k.push(Transform3D(Basis().scaled(Vector3.ONE * 1.35), Vector3(0, 0.42, 0)))
	var c := Color(0.62, 0.62, 0.68)
	k.frustum(L.METAL, Vector2(-0.34, -0.24), Vector2(0.34, 0.24), 0.0, Vector2(-0.18, -0.12), Vector2(0.18, 0.12), 0.26, c, false)
	k.box(L.METAL, Vector3(-0.44, 0.26, -0.17), Vector3(0.36, 0.52, 0.17), c * 1.15)
	k.frustum(L.METAL, Vector2(0.36, -0.1), Vector2(0.4, 0.1), 0.34, Vector2(0.36, -0.12), Vector2(0.8, 0.12), 0.52, c * 1.15, false)
	k.beam(Vector3(-0.3, 0.56, 0.08), Vector3(0.28, 0.56, -0.08), 0.05, 0.05, Color(1.0, 0.8, 0.6))
	k.box(L.METAL, Vector3(-0.4, 0.52, 0.0), Vector3(-0.2, 0.68, 0.18), c)
	k.pop()
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var p := Vector3(sin(a), 0, cos(a)) * 1.27
		var b := TAU * (i + 1.5) / 4.0
		var q := Vector3(sin(b), 0, cos(b)) * 1.27
		k.cyl(L.METAL, p + Vector3(0, 0.2, 0), 0.05, 0.04, 0.75, 6, STRAP)
		var m := (p + q) * 0.5 + Vector3(0, 0.66, 0)
		k.beam(p + Vector3(0, 0.88, 0), m, 0.035, 0.035, STRAP, L.METAL)
		k.beam(m, q + Vector3(0, 0.88, 0), 0.035, 0.035, STRAP, L.METAL)
	k.col_box(Vector3(-1.0, 0, -1.0), Vector3(1.0, 1.2, 1.0))


## 桌上的天平與幾疊錢幣（放在桌面高 y）
static func scales(k: TownKit, o: Dictionary) -> void:
	var y: float = o.get("y", 0.78)
	var c := Color(0.92, 0.74, 0.42)
	k.cyl(L.METAL, Vector3(0, y, 0), 0.13, 0.08, 0.05, 8, c)
	k.cyl(L.METAL, Vector3(0, y, 0), 0.022, 0.018, 0.52, 6, c)
	k.beam(Vector3(-0.28, y + 0.47, 0), Vector3(0.28, y + 0.51, 0), 0.03, 0.03, c, L.METAL)
	for s: float in [-1.0, 1.0]:
		var top := Vector3(s * 0.28, y + 0.49 + s * 0.02, 0)
		for z: float in [-0.1, 0.1]:
			k.beam(top, top + Vector3(0, -0.28, z), 0.012, 0.012, c, L.METAL)
		k.cyl(L.METAL, top + Vector3(0, -0.31, 0), 0.05, 0.13, 0.04, 9, c)
	for i in 5:
		k.cyl(L.GOLD, Vector3(-0.42 + (i % 3) * 0.1, y, 0.2 + (i / 3) * 0.1), 0.04, 0.04, 0.02 + 0.03 * (i % 3), 6, Color.WHITE)


## 木箱裝的礦石與鐵錠：剛從礦上送來的樣品
static func ore(k: TownKit, o: Dictionary) -> void:
	var wood := _wood(o)
	k.box(L.PLANK, Vector3(-0.5, 0, -0.35), Vector3(0.5, 0.42, 0.35), wood, -1, "-y")
	for i in 8:
		k.blob(L.CRAG, Vector3(k.rng.randf_range(-0.36, 0.36), 0.44, k.rng.randf_range(-0.22, 0.22)), Vector3(0.15, 0.13, 0.14), Color(0.62, 0.56, 0.54) if i % 3 else Color(0.80, 0.50, 0.36), 6, 4)
	for i in 6:
		k.box(L.METAL, Vector3(0.62 + (i % 2) * 0.2, (i / 2) * 0.1, -0.3), Vector3(0.78 + (i % 2) * 0.2, (i / 2) * 0.1 + 0.09, 0.25), Color(0.8, 0.8, 0.86))
	k.col_box(Vector3(-0.5, 0, -0.35), Vector3(1.0, 0.5, 0.35))


## 商隊的貨：布卷、木箱、綁繩的包裹
static func goods(k: TownKit, o: Dictionary) -> void:
	k.box(L.PLANK, Vector3(-0.8, 0, -0.4), Vector3(0.1, 0.55, 0.4), _wood(o) * 1.1, -1, "-y")
	const DYE := [Color(0.40, 0.17, 0.12), Color(0.21, 0.30, 0.40), Color(0.48, 0.34, 0.15), Color(0.27, 0.33, 0.19)]
	for i in 4:
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.05, 0.68 + 0.2 * (i / 3), -0.25 + 0.25 * (i % 3))))
		k.cyl(L.CLOTH, Vector3.ZERO, 0.11, 0.11, 0.85, 7, DYE[i])
		k.pop()
	k.blob(L.CLOTH, Vector3(0.55, 0.3, 0), Vector3(0.4, 0.34, 0.36), Color(0.62, 0.52, 0.38), 8, 5)
	k.box(L.CLOTH, Vector3(0.52, 0.02, -0.38), Vector3(0.58, 0.65, 0.38), Color(0.36, 0.28, 0.2))
	k.col_box(Vector3(-0.8, 0, -0.4), Vector3(0.95, 0.7, 0.4))
