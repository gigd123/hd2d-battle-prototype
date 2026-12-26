class_name TownPartsN
extends RefCounted
## 蒼原遊牧諸部的零件：白氈圓帳、大集會帳、木柵、篷車、拴馬索。沒有石造建築，也不用 D 國的茅草長屋。
## 設計依據：草原游牧聚落共通的圓形氈帳（活動木格牆、傘狀椽、頂圈、馬毛繩）與 Leo 2026-12-23 的據點概念圖；花紋、圖騰是原創。
## 寫法同 TownPartsA：函式 (k, o)、地面 y = 0、正面朝 +Z。

const L := TownKit.L
const OWN := ["yurt", "great", "wall", "tower", "hitch", "standard", "skins", "stairs", "forge_tent", "feltwork"]
const FELT := Color(0.88, 0.86, 0.82)
const LOG := TownPartsT.LOG
const ROPE := Color(0.62, 0.52, 0.40)
## 氈色：白、灰白、褐、赭黃、青
const FELTS := {"white": FELT, "grey": Color(0.76, 0.74, 0.72), "brown": Color(0.60, 0.48, 0.36), "ochre": Color(0.80, 0.56, 0.24), "blue": Color(0.20, 0.38, 0.52)}


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	k.smoky = true
	if id in OWN:
		Callable(TownPartsN, id).call(k, o)
	else:
		TownPartsT.build(id, k, o)


## 圍著圓的一圈織帶（decor 小圖一段段貼）；y 中心高
static func _band(k: TownKit, id: String, r: float, y: float, scale := 1.0) -> void:
	var w: float = TownKit.DECOR[id][1].size.x / 32.0 * scale
	var n := maxi(roundi(TAU * r / w), 6)
	var fit := scale * TAU * r / (w * n) * 1.03
	for i in n:
		k.push_at(Vector3.ZERO, 360.0 * (i + 0.5) / n)
		k.decor(id, Vector3(0, y, r + 0.03), Vector3.RIGHT, fit)
		k.pop()


## 圓頂氈帳：r 半徑、felt 氈色、band 織帶、open 門簾掀開、smoke 頂圈冒煙
static func yurt(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 2.9)
	var c: Color = (FELTS[o.get("felt", "white")] as Color) * k.rng.randf_range(0.92, 1.02)
	var h: float = o.get("h", 1.95)
	const SEG := 20
	k.cyl(L.FELT, Vector3(0, -0.3, 0), r * 1.02, r, h + 0.3, SEG, c * 0.95, false)
	k.cyl(L.FELT, Vector3(0, -0.3, 0), r * 1.05, r * 1.03, 0.62, SEG, c * 0.70, false)
	# 屋頂：先陡後緩兩段，蓋出牆外一點
	var y1 := h + r * 0.36
	var y2 := h + r * 0.56
	k.cyl(L.FELT, Vector3(0, h - 0.10, 0), r * 1.09, r * 0.62, y1 - h + 0.10, SEG, c, false)
	k.cyl(L.FELT, Vector3(0, y1, 0), r * 0.62, r * 0.24, y2 - y1, SEG, c * 1.04, false)
	k.cyl(L.WOOD, Vector3(0, y2 - 0.05, 0), r * 0.25, r * 0.23, 0.22, 12, LOG, false)
	k.cyl(L.WOOD, Vector3(0, y2 + 0.02, 0), r * 0.21, r * 0.21, 0.03, 12, Color(0.16, 0.12, 0.10))
	for i in 3:
		k.push_at(Vector3(0, y2 + 0.18, 0), i * 60.0)
		k.beam(Vector3(-r * 0.24, 0, 0), Vector3(r * 0.24, 0, 0), 0.06, 0.06, LOG)
		k.pop()
	# 掀到一邊的頂蓋
	k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(24)), Vector3(0, y2 + 0.10, -r * 0.24)))
	k.box(L.FELT, Vector3(-r * 0.27, 0, -r * 0.30), Vector3(r * 0.27, 0.05, r * 0.16), c * 0.84)
	k.pop()
	if o.get("smoke", k.rng.randf() < 0.45):
		k.smoke(Vector3(0, y2 + 0.3, 0))
	# 織帶與馬毛繩
	_band(k, o.get("band", "band"), r * 1.005, h - 0.34, 0.95)
	for y: float in [0.62, 1.18]:
		k.cyl(L.WOOD, Vector3(0, y, 0), r * 1.016, r * 1.016, 0.055, SEG, ROPE, false)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var d := Vector3(sin(a), 0, cos(a))
		k.beam(d * r * 1.10 + Vector3(0, h - 0.06, 0), d * r * 0.64 + Vector3(0, y1 + 0.05, 0), 0.05, 0.05, ROPE)
		k.beam(d * r * 1.10 + Vector3(0, h - 0.06, 0), d * r * 1.05 + Vector3(0, 0.25, 0), 0.04, 0.04, ROPE)
	# 門：木框加花氈門簾
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 0.58 - 0.09, 0, r - 0.25), Vector3(s * 0.58 + 0.09, 1.86, r + 0.16), LOG, 1)
	k.box(L.WOOD, Vector3(-0.72, 1.78, r - 0.25), Vector3(0.72, 1.98, r + 0.18), LOG, 0)
	k.box(L.WOOD, Vector3(-0.62, 0.0, r - 0.1), Vector3(0.62, 0.14, r + 0.14), LOG * 0.9, 0)
	k.box(L.FELT, Vector3(-0.5, 0.1, r - 0.1), Vector3(0.5, 1.8, r + 0.02), Color(0.14, 0.10, 0.09))
	if o.get("open", k.rng.randf() < 0.4):
		k.push_at(Vector3(-0.52, 0.98, r + 0.12), -62.0)
		for d: float in [-1.0, 1.0]:
			k.decor("felt_door", Vector3(0.45, 0, 0), Vector3(d, 0, 0), 1.0)
		k.pop()
	else:
		k.decor("felt_door", Vector3(0, 0.97, r + 0.08), Vector3.RIGHT, 1.04)
	k.col_cyl(Vector3.ZERO, r * 1.04, h + 0.8)
	# 牆腳的東西：柴、桶、箱（隨機一兩樣）
	for s: float in [-1.0, 1.0]:
		var roll := k.rng.randf()
		k.push_at(Vector3(s * (r * 0.72), 0, r * 0.86 + 0.35), s * 38.0)
		if roll < 0.28:
			TownPartsT.sacks(k, {"n": 3})
		elif roll < 0.5:
			TownPartsA.barrel(k, {"s": 0.8})
		elif roll < 0.62:
			TownPartsA.woodpile(k, {"rows": 2})
		k.pop()


## 大集會帳：r 半徑。高牆、出簷垂邊、兩層帳頂、頂上採光小圓頂與金頂；門口兩根高柱撐起門廊；四周拉繩
static func great(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 7.0)
	var h: float = o.get("h", 3.3)
	var base: Color = k.tribe.get("base", Color(0.2, 0.42, 0.6))
	var edge: Color = k.tribe.get("edge", Color(0.5, 0.2, 0.15))
	const SEG := 28
	k.cyl(L.PLANK, Vector3(0, -0.6, 0), r + 0.7, r + 0.6, 0.85, SEG, LOG * 0.9)
	var y0 := 0.25
	k.cyl(L.FELT, Vector3(0, y0, 0), r, r, h, SEG, FELT * 0.94, false)
	_band(k, "band2", r + 0.005, y0 + 0.32, 1.3)
	_band(k, "band", r + 0.005, y0 + h - 0.55, 1.5)
	var ya := y0 + h
	var yb := ya + r * 0.30
	var yc := ya + r * 0.46
	k.cyl(L.FELT, Vector3(0, ya - 0.22, 0), r * 1.13, r * 0.60, yb - ya + 0.22, SEG, FELT, false)
	k.cyl(L.FELT, Vector3(0, yb, 0), r * 0.60, r * 0.30, yc - yb, SEG, FELT * 1.04, false)
	# 帳頂的貼花：從頂圈往下垂的尖角飾布
	for i in SEG / 2:
		var a0 := TAU * (i * 2.0) / SEG
		var a1 := TAU * (i * 2.0 + 2.0) / SEG
		var am := (a0 + a1) * 0.5
		var f := func(a: float, rr: float, y: float) -> Vector3: return Vector3(sin(a) * rr, y, cos(a) * rr)
		var mid: Vector3 = f.call(am, r * 0.61, yb + 0.05)
		var n := Vector3(sin(am) * 0.55, 1.0, cos(am) * 0.55)
		var tip: Vector3 = f.call(am, r * (0.95 if i % 2 == 0 else 0.80), lerpf(ya - 0.22, yb, (1.13 - (0.95 if i % 2 == 0 else 0.80)) / 0.53) + 0.07)
		k.tri(L.CLOTH, f.call(a0, r * 0.605, yb + 0.06), f.call(a1, r * 0.605, yb + 0.06), tip, n, Vector2(0, 0), Vector2(1.4, 0), Vector2(0.7, 2.0), base)
		k.quad(L.CLOTH, [f.call(a0, r * 0.61, yb + 0.04), f.call(a1, r * 0.61, yb + 0.04), f.call(a1, r * 0.31, yc + 0.04), f.call(a0, r * 0.31, yc + 0.04)], n, [Vector2(0, 0), Vector2(1.4, 0), Vector2(0.7, 2), Vector2(0, 2)], base if i % 2 == 0 else FELT * 1.02)
		mid.y += 0.0
	# 垂邊：一圈長方布片
	for i in SEG:
		k.push_at(Vector3.ZERO, 360.0 * (i + 0.5) / SEG)
		var x := r * 1.13 * sin(PI / SEG)
		var z := r * 1.13 * cos(PI / SEG)
		for d: float in [-1.0, 1.0]:
			var c := edge if i % 2 == 0 else base
			k.quad(L.CLOTH, [Vector3(-x, ya - 0.2, z), Vector3(x, ya - 0.2, z), Vector3(x, ya - 0.62, z + 0.04), Vector3(-x, ya - 0.62, z + 0.04)], Vector3(0, 0, d), [Vector2(0, 0), Vector2(x * 2, 0), Vector2(x * 2, 0.42), Vector2(0, 0.42)], c)
			k.tri(L.CLOTH, Vector3(-x, ya - 0.62, z + 0.04), Vector3(x, ya - 0.62, z + 0.04), Vector3(0, ya - 0.95, z + 0.05), Vector3(0, 0, d), Vector2(0, 0), Vector2(x * 2, 0), Vector2(x, 0.33), c)
		k.pop()
	# 頂上的採光小圓頂
	k.cyl(L.WOOD, Vector3(0, yc - 0.1, 0), r * 0.31, r * 0.30, 0.75, 16, LOG * 0.8, false)
	for i in 12:
		k.push_at(Vector3(0, yc, 0), i * 30.0)
		k.box(L.WOOD, Vector3(-0.07, 0, r * 0.29), Vector3(0.07, 0.65, r * 0.325), LOG, 1)
		k.pop()
	k.cyl(L.FELT, Vector3(0, yc + 0.55, 0), r * 0.40, r * 0.20, r * 0.13, 16, base, false)
	k.cyl(L.FELT, Vector3(0, yc + 0.55 + r * 0.13, 0), r * 0.20, 0.0, r * 0.13, 16, FELT)
	var top := yc + 0.5 + r * 0.26
	k.cyl(L.GOLD, Vector3(0, top, 0), 0.16, 0.07, 0.8, 8)
	k.blob(L.GOLD, Vector3(0, top + 0.95, 0), Vector3(0.30, 0.34, 0.30), Color.WHITE, 9, 6)
	k.cyl(L.GOLD, Vector3(0, top + 1.2, 0), 0.08, 0.0, 0.7, 6)
	k.smoke(Vector3(r * 0.2, yc + 0.6, 0))
	# 門與門廊
	k.box(L.CLOTH, Vector3(-1.35, y0, r - 0.5), Vector3(1.35, y0 + 2.75, r + 0.06), Color(0.15, 0.10, 0.09))
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 1.45 - 0.14, 0, r - 0.4), Vector3(s * 1.45 + 0.14, y0 + 2.95, r + 0.22), LOG, 1)
		# 往兩側撩起的門簾
		k.quad(L.CLOTH, [Vector3(s * 0.25, y0 + 2.75, r + 0.12), Vector3(s * 1.35, y0 + 2.75, r + 0.12), Vector3(s * 1.35, y0 + 0.1, r + 0.18), Vector3(s * 1.02, y0 + 1.1, r + 0.18)], Vector3.BACK, [Vector2(0, 0), Vector2(1.1, 0), Vector2(1.1, 2.6), Vector2(0.8, 1.6)], edge)
		var px := s * 2.3
		k.box(L.WOOD, Vector3(px - 0.12, -0.3, r + 3.0), Vector3(px + 0.12, h + 0.35, r + 3.24), LOG, 1)
		k.col_cyl(Vector3(px, 0, r + 3.12), 0.16, h)
		k.blob(L.GOLD, Vector3(px, h + 0.45, r + 3.12), Vector3(0.14, 0.18, 0.14), Color.WHITE, 6, 4)
		k.beam(Vector3(px, h + 0.2, r + 3.12), Vector3(s * 3.3, -0.05, r + 4.6), 0.035, 0.035, ROPE)
	k.box(L.WOOD, Vector3(-1.7, y0 + 2.8, r - 0.4), Vector3(1.7, y0 + 3.05, r + 0.26), LOG, 0)
	k.slab(L.CLOTH, Vector3(-2.6, h + 0.2, r + 3.3), Vector3(2.6, h + 0.2, r + 3.3), Vector3(2.2, h + 0.65, r * 0.98), Vector3(-2.2, h + 0.65, r * 0.98), 0.05, base, L.CLOTH)
	for i in 7:
		var x := (i - 3) * 0.72
		for d: float in [-1.0, 1.0]:
			k.tri(L.CLOTH, Vector3(x - 0.36, h + 0.18, r + 3.3), Vector3(x + 0.36, h + 0.18, r + 3.3), Vector3(x, h - 0.35, r + 3.32), Vector3(0, 0, d), Vector2(0, 0), Vector2(0.7, 0), Vector2(0.35, 0.5), edge if i % 2 == 0 else Color(0.80, 0.62, 0.32))
	k.decor("rug", Vector3(0, 0.0, r + 1.9), Vector3.RIGHT, 2.4, Color.WHITE, Vector3.FORWARD)
	for i in 14:
		var a := TAU * (i + 0.5) / 14.0
		if cos(a) > 0.88:
			continue
		var d := Vector3(sin(a), 0, cos(a))
		k.beam(d * r * 1.12 + Vector3(0, ya - 0.2, 0), d * (r * 1.12 + 2.1) + Vector3(0, -0.05, 0), 0.035, 0.035, ROPE)
		k.beam(d * (r * 1.12 + 2.1) + Vector3(0, -0.2, 0), d * (r * 1.12 + 2.25) + Vector3(0, 0.35, 0), 0.08, 0.08, LOG)
	k.col_cyl(Vector3.ZERO, r + 0.1, h + 1.0)


## 寨牆＝高原木柵；瞭望台當塔用
static func wall(k: TownKit, o: Dictionary) -> void:
	TownPartsT.stockade(k, o)


static func tower(k: TownKit, o: Dictionary) -> void:
	o["roof"] = "felt"
	TownPartsT.lookout(k, o)


static func stairs(k: TownKit, o: Dictionary) -> void:
	k.remap = {L.PAVE: L.PLANK, L.ASHLAR: L.WOOD, L.BRICK: L.PLANK}
	TownPartsB.stairs(k, o)
	k.remap = {}


## 拴馬索：兩根高桿拉一條繩，掛著韁繩
static func hitch(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 7.0)
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * w * 0.5, -0.2, 0), Vector3(s * w * 0.5, 2.7, 0), 0.13, 0.13, LOG)
		k.beam(Vector3(s * w * 0.5, 2.4, 0), Vector3(s * (w * 0.5 + 1.2), -0.05, 0), 0.03, 0.03, ROPE)
		k.col_cyl(Vector3(s * w * 0.5, 0, 0), 0.15, 2.5)
	const N := 8
	for i in N:
		var a := float(i) / N
		var b := float(i + 1) / N
		k.beam(Vector3((a - 0.5) * w, 2.5 - 0.45 * sin(PI * a), 0), Vector3((b - 0.5) * w, 2.5 - 0.45 * sin(PI * b), 0), 0.05, 0.05, ROPE)
		if i % 2 == 1:
			k.beam(Vector3((a - 0.5) * w, 2.5 - 0.45 * sin(PI * a), 0), Vector3((a - 0.5) * w, 1.2, 0.1), 0.03, 0.03, ROPE)


## 馬鬃長纛：高桿、木盤、一圈黑鬃
static func standard(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 5.2)
	k.cyl(L.RUBBLE, Vector3(0, -0.2, 0), 0.55, 0.36, 0.5, 8)
	k.cyl(L.WOOD, Vector3.ZERO, 0.08, 0.06, h, 6, LOG)
	k.cyl(L.WOOD, Vector3(0, h - 0.35, 0), 0.34, 0.34, 0.10, 10, LOG * 0.8)
	k.cyl(L.GOLD, Vector3(0, h - 0.25, 0), 0.14, 0.0, 0.75, 6)
	var c: Color = [Color(0.16, 0.13, 0.12), Color(0.84, 0.80, 0.72)][int(o.get("white", 0))]
	for i in 11:
		var a := TAU * i / 11.0
		var d := Vector3(sin(a), 0, cos(a))
		k.beam(d * 0.31 + Vector3(0, h - 0.33, 0), d * 0.40 + Vector3(0.05, h - 1.55 - k.rng.randf() * 0.25, 0), 0.17, 0.07, c * k.rng.randf_range(0.8, 1.15), L.HAY)
	k.col_cyl(Vector3.ZERO, 0.4, 2.0)


## 掛著的皮囊與乳酪架
static func skins(k: TownKit, _o: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 1.0, 0, 0.5), Vector3(s * 1.0, 2.0, 0), 0.08, 0.08, LOG)
		k.beam(Vector3(s * 1.0, 0, -0.5), Vector3(s * 1.0, 2.0, 0), 0.08, 0.08, LOG)
	k.beam(Vector3(-1.2, 1.92, 0), Vector3(1.2, 1.92, 0), 0.08, 0.08, LOG)
	for i in 3:
		var x := -0.62 + i * 0.62
		k.beam(Vector3(x, 1.9, 0), Vector3(x, 1.55, 0), 0.03, 0.03, ROPE)
		k.blob(L.FELT, Vector3(x, 1.10, 0), Vector3(0.22, 0.46, 0.18), Color(0.52, 0.36, 0.24) * k.rng.randf_range(0.85, 1.15), 8, 6)
	k.col_box(Vector3(-1.0, 0, -0.4), Vector3(1.0, 1.9, 0.4))


## 鐵匠的敞棚：氈頂、爐子、鐵砧、煙
static func forge_tent(k: TownKit, o: Dictionary) -> void:
	TownPartsT.awning(k, {"w": o.get("w", 5.4), "d": 4.0, "h": 3.1, "c": FELTS["brown"], "layer": L.FELT})
	k.push_at(Vector3(-0.8, 0, -0.8))
	TownPartsA.forge(k, {})
	k.pop()
	var f := TownFx.fire(0.45, true)
	f.position = k.xf * Vector3(-0.8, 0.95, -0.7)
	k.extra.append(f)


## 擀氈：一捲捲的氈子和攤在架上的花氈
static func feltwork(k: TownKit, _o: Dictionary) -> void:
	for i in 5:
		var row := 0 if i < 3 else 1
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3((i % 3) * 0.55 - 0.55 + row * 0.28, 0.26 + row * 0.45, -0.9)))
		k.cyl(L.FELT, Vector3.ZERO, 0.26, 0.26, 1.8, 9, (FELTS.values()[i] as Color))
		k.pop()
	k.col_box(Vector3(-0.9, 0, -0.9), Vector3(0.9, 1.0, 0.9))
