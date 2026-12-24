extends RefCounted
## B 東方帝國的據點：朱紅城牆、重簷城樓、方正街區、黑瓦院落。規格見 Leo 2026-12-23 的據點美術設定

const RED := Color(0.62, 0.23, 0.17)          # 城牆
const VERM := Color(0.66, 0.17, 0.11)         # 柱、門
const GREY := Color(0.47, 0.45, 0.43)         # 牆腳、城寨的磚石
const DGREY := Color(0.36, 0.35, 0.36)
const BLACK_T := Color(0.23, 0.23, 0.27)      # 黑瓦
const RED_T := Color(0.49, 0.18, 0.14)        # 暗紅瓦
const WHITE := Color(0.82, 0.78, 0.70)
const WOOD_D := Color(0.27, 0.17, 0.12)
const FLAG_C := Color(0.70, 0.18, 0.10)
const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")


static func city(k: SettlementKit) -> void:
	var x := 6.2
	var z := 5.6
	var poly := [Vector2(-x, z), Vector2(-x, -z), Vector2(x, -z), Vector2(x, z)]
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PAVE, Color(0.57, 0.52, 0.45))
	for i in 4:
		k.slope_wall(poly[i], poly[(i + 1) % 4], 1.6, 0.5, 0.42, K.BRICK, RED, GREY)
	for p in poly:
		_wall_tower(k, p, 1.25, 1.9, RED, BLACK_T)
	for p in [Vector2(-x, -0.3), Vector2(x, -0.3), Vector2(0, -z)]:
		_wall_tower(k, p, 1.35, 1.9, RED, BLACK_T)
	_gate(k.at(Vector3(0, 0, z)), 2.7, RED, BLACK_T)
	# 中軸：行署（最北、最高）、商業樓閣，中間是大街
	_hall(k.at(Vector3(0, 0, -3.2)), 3.0, 1.7, 2, BLACK_T)
	k.block(Vector2(-0.9, -3.2), 1.6)
	k.block(Vector2(0.9, -3.2), 1.6)
	_hall(k.at(Vector3(0, 0, -0.3)), 2.2, 1.4, 2, BLACK_T)
	k.block(Vector2(0, -0.3), 1.6)
	# 鐘鼓樓
	k.at(Vector3(4.1, 0, 1.6))
	k.box(Vector3(0, 0, 0), Vector3(1.2, 1.1, 1.2), K.BRICK, GREY, 0.88)
	_pavilion(k, Vector3(0, 1.1, 0), 0.85, 0.85, 0.6, BLACK_T, 2)
	k.block(Vector2(4.1, 1.6), 1.0)
	for i in 6:
		k.block(Vector2(0, 1.6 + i * 0.7), 0.75)
	# 街區：一排一排的黑瓦房，方向整齊
	k.at()
	for col: float in [-4.9, -3.4, -1.9, 1.9, 3.4, 4.9]:
		for row in 7:
			var p := Vector2(col, -4.3 + row * 1.4)
			if k._spots.any(func(s): return Vector2(s.x, s.y).distance_to(p) < s.z + 0.5):
				continue
			_house(k.at(Vector3(p.x, 0, p.y), PI * 0.5 if (row + int(col)) % 3 == 0 else 0.0), BLACK_T if (row * 3 + int(col * 2.0)) % 5 != 0 else RED_T)
	k.at()
	for s: float in [-0.75, 0.75]:
		for i in 3:
			k.box(Vector3(s, 0, 1.6 + i * 1.0), Vector3(0.05, 1.0, 0.05), K.WOOD, WOOD_D)
			k.box(Vector3(s + 0.12, 0.35, 1.6 + i * 1.0), Vector3(0.2, 0.6, 0.04), K.PLASTER, FLAG_C)
	k.flag(Vector3(-1.2, 1.7, z + 0.2), 0.9)
	k.flag(Vector3(1.7, 0.2, -2.0), 1.0)


static func castle(k: SettlementKit) -> void:
	# 梯形城寨：前院低、後院高一階，三重簷帥府在最後面
	var poly := [Vector2(-3.4, 3.7), Vector2(-3.9, -3.4), Vector2(3.9, -3.4), Vector2(3.4, 3.7)]
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PAVE, Color(0.52, 0.47, 0.40))
	for i in 4:
		k.slope_wall(poly[i], poly[(i + 1) % 4], 1.9, 0.5, 0.5, K.BRICK, DGREY, Color(0.30, 0.29, 0.30))
	for p in poly:
		_wall_tower(k, p, 1.35, 2.5, DGREY, RED_T)
	_gate(k.at(Vector3(0, 0, 3.7)), 2.3, DGREY, RED_T)
	# 後院平台與石階
	k.at()
	k.box(Vector3(0, 0, -1.6), Vector3(6.6, 0.75, 3.2), K.BRICK, GREY)
	for i in 4:
		k.box(Vector3(0, 0, 0.1 + i * 0.16), Vector3(1.0, 0.64 - i * 0.16, 0.18), K.PAVE, Color(0.62, 0.58, 0.52))
	_hall(k.at(Vector3(0, 0.72, -1.9)), 2.9, 1.6, 3, BLACK_T)
	# 望樓、軍械庫、棚子
	k.at(Vector3(-2.6, 0.72, -0.9))
	k.box(Vector3.ZERO, Vector3(0.8, 1.9, 0.8), K.BRICK, DGREY, 0.85)
	_pavilion(k, Vector3(0, 1.9, 0), 0.7, 0.7, 0.5, RED_T, 1)
	_house(k.at(Vector3(2.4, 0, 1.4), PI * 0.5), BLACK_T, 1.5)
	k.at(Vector3(-2.2, 0, 1.6), PI * 0.5)
	k.house(1.4, 0.8, 0.6, 0.0, K.WOOD, Color(0.50, 0.38, 0.25), 0, WOOD_D, K.THATCH, Color(0.62, 0.50, 0.30), 0.45)
	k.at()
	for s: float in [-0.75, 0.75]:
		k.box(Vector3(s, 0, 0.95), Vector3(0.05, 1.3, 0.05), K.WOOD, WOOD_D)
		k.box(Vector3(s + 0.14, 0.5, 0.95), Vector3(0.24, 0.75, 0.04), K.PLASTER, FLAG_C)
	k.flag(Vector3(1.9, 0.75, -0.8), 1.2)
	k.flag(Vector3(-1.0, 2.0, 3.9), 0.8)


static func village(k: SettlementKit) -> void:
	k.path([Vector2(0, 5.4), Vector2(-0.1, 3.4), Vector2(-2.4, 2.3), Vector2(-2.3, -0.6), Vector2(-2.0, -1.4)], 0.5)
	k.path([Vector2(-2.3, -0.5), Vector2(1.2, 0.3), Vector2(3.0, 0.3)], 0.45)
	# 河渠：從西北彎到東南，水車與小橋在上面
	var canal := [Vector2(-1.2, -5.4), Vector2(0.4, -3.2), Vector2(1.9, -1.4), Vector2(2.3, 1.0), Vector2(1.7, 3.2), Vector2(2.4, 5.4)]
	for i in canal.size() - 1:
		var a: Vector2 = canal[i]
		var b: Vector2 = canal[i + 1]
		var m := (a + b) * 0.5
		k.at(Vector3(m.x, 0, m.y), -(b - a).angle())
		k.box(Vector3(0, -0.3, 0), Vector3(a.distance_to(b) + 0.35, 0.36, 1.05), K.PLASTER, Color(0.46, 0.38, 0.26))
		k.box(Vector3(0, -0.3, 0), Vector3(a.distance_to(b) + 0.3, 0.39, 0.72), K.WATER, Color(0.20, 0.38, 0.41))
	k.at(Vector3(2.15, 0, 0.3))
	for i in 5:
		k.box(Vector3(-0.6 + i * 0.3, 0.12 + 0.14 * sin(PI * (i + 0.5) / 5.0), 0), Vector3(0.32, 0.08, 0.6), K.WOOD, Color(0.46, 0.33, 0.22))
	for s: float in [-0.3, 0.3]:
		k.box(Vector3(0, 0.45, s), Vector3(1.4, 0.05, 0.05), K.WOOD, WOOD_D)
	k.at(Vector3(1.0, 0, -2.45), 0.75)
	k.spinner(Vector3(0, 0.55, 0.1), PI * 0.5, 0.5, func(b: SettlementKit):
		for i in 8:
			var d := Vector2.from_angle(TAU * i / 8.0)
			var d2 := Vector2.from_angle(TAU * (i + 1) / 8.0)
			for z: float in [-0.14, 0.14]:
				b.face([Vector3(d.x * 0.62, d.y * 0.62, z), Vector3(d2.x * 0.62, d2.y * 0.62, z), Vector3(d2.x * 0.78, d2.y * 0.78, z), Vector3(d.x * 0.78, d.y * 0.78, z)], K.PLASTER, Color(0.38, 0.26, 0.16), Vector3(0, 0, -signf(z)))
				b.face([Vector3(-d.y * 0.04, d.x * 0.04, z), Vector3(d.y * 0.04, -d.x * 0.04, z), Vector3(d.x * 0.7 + d.y * 0.04, d.y * 0.7 - d.x * 0.04, z), Vector3(d.x * 0.7 - d.y * 0.04, d.y * 0.7 + d.x * 0.04, z)], K.PLASTER, Color(0.34, 0.23, 0.14), Vector3(0, 0, -signf(z)))
			b.face([Vector3(d.x * 0.6, d.y * 0.6, -0.16), Vector3(d.x * 0.88, d.y * 0.88, -0.16), Vector3(d.x * 0.88, d.y * 0.88, 0.16), Vector3(d.x * 0.6, d.y * 0.6, 0.16)], K.PLASTER, Color(0.45, 0.32, 0.20), Vector3(-d.y, d.x, 0)))
	# 稻田：渠道東邊幾塊
	for f in [[4.0, -3.0, 2.0, 1.4], [4.5, -1.2, 2.2, 1.5], [4.4, 0.7, 2.0, 1.6], [4.3, 2.7, 2.1, 1.6]]:
		k.at(Vector3(f[0], 0, f[1]), 0.06)
		k.box(Vector3(0, -0.3, 0), Vector3(f[2], 0.39, f[3]), K.THATCH, Color(0.50, 0.44, 0.25))
		k.box(Vector3(0, -0.3, 0), Vector3(f[2] - 0.24, 0.42, f[3] - 0.24), K.PADDY, Color(0.36, 0.47, 0.44))
	# 宗祠：紅柱暗紅瓦，圍牆小院，最大的一棟
	k.at(Vector3(-2.0, 0, -3.1))
	k.box(Vector3(0, -0.3, 0), Vector3(2.3, 0.45, 1.6), K.PAVE, Color(0.60, 0.56, 0.50))
	_pavilion(k, Vector3(0, 0.15, 0), 1.7, 1.0, 0.75, RED_T, 1)
	_yard(k, Vector2(0, 0.6), 3.0, 2.7)
	# 兩戶三合院、茶坊、高腳穀倉
	_court(k.at(Vector3(-3.7, 0, 0.6), 0.1), RED_T)
	_court(k.at(Vector3(-0.9, 0, 1.9), -0.08), BLACK_T)
	_house(k.at(Vector3(0.4, 0, -0.5), 0.2), BLACK_T, 1.1)
	for p in [Vector2(-3.9, 3.4), Vector2(-2.8, 3.9)]:
		k.at(Vector3(p.x, 0, p.y), 0.15)
		for sx: float in [-0.32, 0.32]:
			for sz: float in [-0.24, 0.24]:
				k.box(Vector3(sx, -0.2, sz), Vector3(0.09, 0.6, 0.09), K.WOOD, WOOD_D)
		k.box(Vector3(0, 0.4, 0), Vector3(0.85, 0.5, 0.65), K.WOOD, Color(0.55, 0.42, 0.26))
		k.gable(Vector3(0, 0.9, 0), 0.95, 0.75, 0.42, K.THATCH, Color(0.66, 0.53, 0.30), Color(0.50, 0.38, 0.24))
	# 牌樓：村口
	k.at(Vector3(0.0, 0, 4.7))
	for s: float in [-0.75, 0.75]:
		k.box(Vector3(s, -0.2, 0), Vector3(0.15, 1.5, 0.15), K.WOOD, VERM)
	k.box(Vector3(0, 0.95, 0), Vector3(1.6, 0.16, 0.12), K.WOOD, VERM)
	k.curved_roof(Vector3(0, 1.25, 0), 1.7, 0.25, 0.32, K.TILE, BLACK_T, 0.16, 0.14)
	k.at()
	# 竹叢
	for p in [Vector2(-4.7, -1.6), Vector2(-4.9, -2.3), Vector2(-0.1, -4.3), Vector2(-5.0, 2.2), Vector2(3.1, 4.4)]:
		for i in 6:
			var q: Vector2 = p + Vector2(k.rng.randf_range(-0.35, 0.35), k.rng.randf_range(-0.3, 0.3))
			var h := k.rng.randf_range(1.2, 1.9)
			k.box(Vector3(q.x, 0, q.y), Vector3(0.05, h, 0.05), K.PLASTER, Color(0.46, 0.52, 0.24))
			k.cylinder(Vector3(q.x, h * 0.45, q.y), 0.2, h * 0.65, K.LEAF, Color(0.36, 0.46, 0.18), 0.2, 5)
	k.flag(Vector3(1.05, 0, 4.7), 0.7)


# ---------------------------------------------------------------------------
## 樓閣：紅柱、白牆，tiers 層屋簷，越上面越小。pos 是地板中心
static func _pavilion(k: SettlementKit, pos: Vector3, w: float, d: float, h: float, tile: Color, tiers: int) -> void:
	var y := 0.0
	for t in tiers:
		var s := 1.0 - 0.2 * t
		var tall := h if t == 0 else h * 0.52
		k.box(pos + Vector3(0, y, 0), Vector3(w * s * 0.86, tall, d * s * 0.82), K.PLASTER, WHITE if t == 0 else VERM.darkened(0.15))
		var n := maxi(int(w * s / 0.42), 2)
		for i in n + 1:
			for sd: float in [-1.0, 1.0]:
				k.box(pos + Vector3((float(i) / n - 0.5) * w * s, y, sd * d * s * 0.5), Vector3(0.09, tall, 0.09), K.WOOD, VERM)
		k.box(pos + Vector3(0, y, d * s * 0.42), Vector3(w * s * 0.26, tall * 0.8, 0.06), K.WOOD, WOOD_D)
		y += tall
		var last := t == tiers - 1
		k.curved_roof(pos + Vector3(0, y, 0), w * s, d * s, h * 0.95 if last else h * 0.5, K.TILE, tile, 0.3 * maxf(s, 0.8), 0.2, last)
		y += h * 0.33 if not last else 0.0


## 大殿：石台基＋樓閣
static func _hall(k: SettlementKit, w: float, d: float, tiers: int, tile: Color) -> void:
	k.box(Vector3.ZERO, Vector3(w + 0.7, 0.35, d + 0.7), K.PAVE, Color(0.66, 0.62, 0.55))
	k.box(Vector3(0, 0, d * 0.5 + 0.5), Vector3(0.8, 0.2, 0.4), K.PAVE, Color(0.70, 0.66, 0.58))
	_pavilion(k, Vector3(0, 0.35, 0), w, d, 0.8, tile, tiers)


## 城牆上的方形城樓
static func _wall_tower(k: SettlementKit, p: Vector2, w: float, h: float, c: Color, tile: Color) -> void:
	k.box(Vector3(p.x, -0.6, p.y), Vector3(w * 1.65, h + 0.6, w * 1.65), K.BRICK, c, 0.62)
	_pavilion(k, Vector3(p.x, h, p.y), w * 0.8, w * 0.8, 0.5, tile, 1)


## 正門：厚墩台、拱門、上面兩層樓閣、兩面直幅
static func _gate(k: SettlementKit, w: float, c: Color, tile: Color) -> void:
	# 墩台四面往內斜，門洞是直的、往前凸出一點
	k.box(Vector3(0, -0.6, 0), Vector3(w * 1.42, 2.4, 2.3), K.BRICK, c, 0.68)
	k.box(Vector3(0, -0.6, 0), Vector3(w * 1.46, 0.85, 2.4), K.STONE, GREY, 0.9)
	k.box(Vector3(0, 0, 0.6), Vector3(1.15, 1.35, 0.92), K.BRICK, c.lightened(0.04))
	k.gate_hole(Vector3(0, 0, 1.07), 0.85, 1.1, VERM.darkened(0.25))
	for s: float in [-1.0, 1.0]:
		k.banner(Vector3(s * w * 0.36, 0.35, 1.06), 0.26, 0.8, FLAG_C.lightened(0.1))
	_pavilion(k, Vector3(0, 1.8, 0), w * 0.72, 0.95, 0.62, tile, 2)


## 民房：白牆黑木、筒瓦
static func _house(k: SettlementKit, tile: Color, s := 1.0) -> void:
	var w := k.rng.randf_range(1.0, 1.15) * s
	k.box(Vector3(0, -0.4, 0), Vector3(w, 0.95, 0.72), K.PLASTER, WHITE)
	k.box(Vector3(0, 0.46, 0), Vector3(w + 0.04, 0.09, 0.76), K.WOOD, WOOD_D)
	k.box(Vector3(0, 0, 0.36), Vector3(0.24, 0.4, 0.05), K.WOOD, WOOD_D)
	for x: float in [-0.3, 0.3]:
		k.box(Vector3(x * w, 0.18, 0.36), Vector3(0.16, 0.16, 0.05), K.PLASTER, K.DARK)
	k.gable(Vector3(0, 0.55, 0), w + 0.06, 0.78, 0.42, K.TILE, tile, WHITE, 0.16)
	k.box(Vector3(0, 0.98, 0), Vector3(w + 0.24, 0.09, 0.09), K.TILE, tile.darkened(0.3))


## 矮圍牆圍成的院子，南面留口
static func _yard(k: SettlementKit, mid: Vector2, w: float, d: float) -> void:
	for e in [[Vector3(mid.x - w * 0.5, 0, mid.y), Vector3(0.12, 0.42, d)], [Vector3(mid.x + w * 0.5, 0, mid.y), Vector3(0.12, 0.42, d)],
			[Vector3(mid.x - w * 0.32, 0, mid.y + d * 0.5), Vector3(w * 0.36, 0.42, 0.12)], [Vector3(mid.x + w * 0.32, 0, mid.y + d * 0.5), Vector3(w * 0.36, 0.42, 0.12)]]:
		k.box(e[0] - Vector3(0, 0.2, 0), e[1], K.PLASTER, WHITE)
		k.box(e[0] + Vector3(0, 0.22, 0), (e[1] as Vector3) * Vector3(1, 0, 1) + Vector3(0.08, 0.08, 0.08), K.TILE, BLACK_T)


## 三合院
static func _court(k: SettlementKit, tile: Color) -> void:
	var o := k._xf
	_house(k.at(o * Vector3(0, 0, -0.7), o.basis.get_euler().y), tile, 1.35)
	for s: float in [-1.0, 1.0]:
		_house(k.at(o * Vector3(s * 0.95, 0, 0.35), o.basis.get_euler().y + s * -PI * 0.5), tile, 0.9)
	k._xf = o
	_yard(k, Vector2(0, 0.3), 2.7, 2.0)
