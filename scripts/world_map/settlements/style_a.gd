extends RefCounted
## A 瓦爾德馬克王國的據點：象牙白石牆、深藍尖頂、圓塔、教堂。規格見 Leo 2026-12-23 的據點美術設定

const STONE_C := Color(0.80, 0.77, 0.69)
const STONE_D := Color(0.69, 0.66, 0.59)
const BLUE := Color(0.24, 0.34, 0.50)
const BLUE_G := Color(0.38, 0.43, 0.50)       # 灰藍石板
const BROWN := Color(0.45, 0.29, 0.21)
const PLASTER_C := Color(0.84, 0.80, 0.70)
const BANNER := Color(0.16, 0.27, 0.56)
const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")


static func city(k: SettlementKit) -> void:
	# 橢圓城牆：8 座塔，正南是雙塔城門
	var poly: Array = []
	for i in 9:
		var a := PI * 0.5 + 0.2 + (TAU - 0.4) * i / 8.0
		poly.append(Vector2(cos(a) * 6.6, sin(a) * 5.4))
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PAVE, Color(0.60, 0.54, 0.44))
	k.walls(poly, 1.45, 0.42, K.STONE, STONE_C, 8)
	for i in range(1, 8):
		if i % 2 == 1:
			k.round_tower(poly[i], 0.58, 2.3, STONE_C, BLUE, 1.5)
		else:
			k.square_tower(poly[i], 1.1, 2.2, K.STONE, STONE_C, BLUE, 1.0 if i != 4 else 0.0)
	_gatehouse(k, poly[0].y)
	_cathedral(k.at(Vector3(-1.5, 0, -1.7)))
	k.block(Vector2(-1.5, -1.7), 2.3)
	# 公爵宮與鐘樓
	k.at(Vector3(2.7, 0, -2.3))
	k.house(2.4, 1.2, 1.5, 0.0, K.STONE, STONE_C, 0, STONE_C, K.SLATE, BLUE, 0.9)
	for x: float in [-1.2, 1.2]:
		k.round_tower(Vector2(x, 0.5), 0.27, 1.9, STONE_C, BLUE, 0.9)
	k.at(Vector3(2.1, 0, -0.3))
	k.square_tower(Vector2.ZERO, 0.8, 3.3, K.STONE, STONE_C, BLUE, 0.0)
	k.box(Vector3(0, 2.5, 0.4), Vector3(0.42, 0.42, 0.06), K.METAL, Color(0.90, 0.84, 0.66))
	k.spire(Vector3(0, 3.5, 0), 0.52, 1.7, K.SLATE, BLUE, 4)
	k.block(Vector2(2.7, -2.3), 1.5)
	k.block(Vector2(2.1, -0.3), 0.8)
	# 主街到廣場留空
	for z in 5:
		k.block(Vector2(0, 0.9 + z * 1.0), 0.45)
	k.at()
	k.scatter(34, Rect2(-6, -4.8, 12, 9.6), 0.58,
		func(p: Vector2): return Vector2(p.x / 5.75, p.y / 4.55).length() < 1.0,
		func(p: Vector2, i: int): _house(k.at(Vector3(p.x, 0, p.y), _turn(k)), [BLUE, BROWN, BLUE_G, BLUE][i % 4], i % 3 != 2))
	k.at()
	k.flag(Vector3(-0.85, 3.1, 5.4), 0.7)
	k.flag(Vector3(2.7, 2.4, -2.3), 0.9)


static func castle(k: SettlementKit) -> void:
	# 不規則六邊形，正門在南，主堡最高
	var poly := [Vector2(-0.9, 3.7), Vector2(-3.9, 2.4), Vector2(-3.7, -1.9), Vector2(0.4, -3.6), Vector2(3.9, -1.6), Vector2(3.6, 2.7), Vector2(0.9, 3.7)]
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PAVE, Color(0.55, 0.50, 0.40))
	k.walls(poly, 1.7, 0.45, K.STONE, STONE_C, 6)
	k.round_tower(poly[1], 0.72, 2.7, STONE_C, BLUE, 1.9)
	k.round_tower(poly[2], 0.62, 3.0, STONE_C, BLUE, 1.7)
	k.round_tower(poly[4], 0.62, 3.1, STONE_C, BLUE, 1.7)
	k.round_tower(poly[5], 0.72, 2.4, STONE_C, BLUE, 1.9)
	k.square_tower(poly[3], 1.2, 3.0, K.STONE, STONE_C, BLUE, 1.1)
	# 主堡：高方塔，四角小塔
	k.at(Vector3(-0.3, 0, -1.3))
	k.square_tower(Vector2.ZERO, 1.9, 4.6, K.STONE, STONE_C, BLUE, 0.0, 0.92)
	for x: float in [-0.9, 0.9]:
		k.round_tower(Vector2(x, 0.88), 0.24, 4.9, STONE_D, BLUE, 0.0)
	# 領主廳、禮拜堂、馬廄
	k.at(Vector3(2.2, 0, -0.3), PI * 0.5)
	k.house(2.3, 1.2, 1.2, 0.0, K.STONE, STONE_C, 0, STONE_C, K.SLATE, BLUE, 0.9, true)
	_chapel(k.at(Vector3(1.4, 0, 1.6)), 0.8)
	k.at(Vector3(-2.4, 0, 0.7), PI * 0.5)
	k.house(2.0, 0.9, 0.8, 0.0, K.STONE, STONE_D, 0, STONE_D, K.SLATE, BLUE_G, 0.6)
	# 門樓：方形藍頂，兩面直幅，吊橋
	k.at(Vector3(0, 0, 3.8))
	k.box(Vector3(0, -1.2, 0), Vector3(1.9, 3.3, 1.2), K.STONE, STONE_C)
	k.hip(Vector3(0, 2.1, 0), 1.9, 1.2, 1.0, K.SLATE, BLUE, 0.18)
	k.gate_hole(Vector3(0, 0, 0.61), 0.7, 1.0, K.DARK, true)
	for x: float in [-0.66, 0.66]:
		k.banner(Vector3(x, 0.8, 0.63), 0.26, 0.95, BANNER)
	k.box(Vector3(0, 0.0, 1.35), Vector3(0.85, 0.1, 1.5), K.WOOD, Color(0.42, 0.30, 0.19))
	k.at()
	k.flag(Vector3(-0.3, 4.85, -1.3), 1.1)
	k.flag(Vector3(0, 3.0, 3.8), 0.7)


static func village(k: SettlementKit) -> void:
	# 村路：村口往北到風車，岔到教堂與莊園
	k.path([Vector2(0, 5.4), Vector2(0, 1.6), Vector2(-0.2, -1.2), Vector2(1.2, -2.8)], 0.55)
	k.path([Vector2(-0.2, -1.2), Vector2(-2.4, -1.3)], 0.45)
	k.path([Vector2(0, 1.0), Vector2(2.9, 0.7)], 0.45)
	_chapel(k.at(Vector3(-2.8, 0, -2.4), 0.25), 1.15)
	k.block(Vector2(-2.8, -2.4), 1.6)
	_windmill(k.at(Vector3(1.4, 0, -3.6)))
	k.block(Vector2(1.4, -3.6), 1.2)
	# 領主莊園：白石小樓，兩角圓塔
	k.at(Vector3(3.2, 0, -0.4), -0.2)
	k.house(1.7, 1.2, 1.3, 0.0, K.STONE, STONE_C, 0, STONE_C, K.SLATE, BLUE, 0.9, true)
	for x: float in [-0.85, 0.85]:
		k.round_tower(Vector2(x, 0.6), 0.24, 1.4, STONE_C, BLUE, 0.85)
	k.block(Vector2(3.2, -0.4), 1.5)
	# 葡萄架
	k.at(Vector3(-4.3, 0, 0.6), 0.1)
	for i in 5:
		k.box(Vector3(0, 0, i * 0.42 - 0.8), Vector3(2.0, 0.34, 0.16), K.LEAF, Color(0.34, 0.42, 0.18))
	k.block(Vector2(-4.3, 0.6), 1.3)
	# 麥田
	k.at(Vector3(3.6, 0, 2.6), -0.15)
	k.box(Vector3(0, -0.3, 0), Vector3(2.6, 0.48, 1.7), K.THATCH, Color(0.74, 0.58, 0.27))
	k.block(Vector2(3.6, 2.6), 1.5)
	for p in [Vector2(-0.2, -2.0), Vector2(-0.2, -0.6), Vector2(0, 0.8), Vector2(0, 2.2), Vector2(0, 3.6), Vector2(1.4, 0.9), Vector2(-1.4, -1.3)]:
		k.block(p, 0.4)                       # 路上不蓋房子
	k.at()
	k.scatter(10, Rect2(-4.4, -2.6, 8.6, 7.0), 0.72, func(p: Vector2): return p.length() < 4.7,
		func(p: Vector2, i: int): _house(k.at(Vector3(p.x, 0, p.y), _turn(k)), [BLUE, BROWN, BLUE_G][i % 3], i % 4 != 3))
	k.at()
	k.fence(Vector2(-3.2, 4.4), Vector2(-0.9, 4.8))
	k.fence(Vector2(0.9, 4.8), Vector2(2.4, 4.4))
	for p in [Vector2(-4.8, -1.4), Vector2(4.9, -1.8), Vector2(-1.0, -3.9), Vector2(-4.0, 3.2)]:
		k.bush(p, 0.45, 1.2, Color(0.30, 0.38, 0.17))
	k.flag(Vector3(0.9, 0, 5.0), 0.7)


# ---------------------------------------------------------------------------
static func _turn(k: SettlementKit) -> float:
	return [0.0, PI * 0.5, -PI * 0.5, 0.0][k.rng.randi() % 4] + k.rng.randf_range(-0.2, 0.2)


## 石砌一樓、木骨架上層；steep 的那些是全白牆
static func _house(k: SettlementKit, roof: Color, timber: bool) -> void:
	var w := k.rng.randf_range(0.9, 1.15)
	k.house(w, 0.8, 0.5, 0.6, K.STONE, STONE_D, K.TIMBER if timber else K.PLASTER, PLASTER_C, K.SLATE, roof, 0.62, k.rng.randf() < 0.4)


static func _gatehouse(k: SettlementKit, z: float) -> void:
	k.at(Vector3(0, 0, z))
	k.box(Vector3(0, -1.2, 0), Vector3(1.8, 2.9, 0.9), K.STONE, STONE_C)
	k.gable(Vector3(0, 1.7, 0), 1.5, 0.9, 0.5, K.SLATE, BLUE, STONE_C)
	k.gate_hole(Vector3(0, 0, 0.46), 0.75, 1.1, K.DARK, true)
	for x: float in [-1.1, 1.1]:
		k.round_tower(Vector2(x, 0.15), 0.52, 2.4, STONE_C, BLUE, 1.6)
		k.banner(Vector3(x, 0.8, 0.69), 0.24, 0.9, BANNER)
	k.at()


## 大教堂：長中殿＋橫廳、西面雙尖塔、中央細尖塔，兩側飛扶壁
static func _cathedral(k: SettlementKit) -> void:
	k.house(3.4, 1.3, 1.9, 0.0, K.STONE, STONE_C, 0, STONE_C, K.SLATE, BLUE, 1.0)
	k.box(Vector3(0.45, 0, 0), Vector3(1.0, 1.9, 2.3), K.STONE, STONE_C)
	var o := k._xf
	k.at(o * Vector3(0.45, 1.9, 0), PI * 0.5)
	k.gable(Vector3.ZERO, 2.3, 1.0, 0.95, K.SLATE, BLUE, STONE_C)
	k._xf = o
	k.box(Vector3(0.45, 1.5, 1.16), Vector3(0.42, 0.42, 0.05), K.METAL, Color(0.35, 0.45, 0.70))
	k.spire(Vector3(0.45, 2.7, 0), 0.28, 2.6, K.SLATE, BLUE, 6)
	for z: float in [-0.5, 0.5]:
		k.square_tower(Vector2(-1.8, z * 1.15), 0.72, 3.3, K.STONE, STONE_C, BLUE, 0.0)
		k.spire(Vector3(-1.8, 3.5, z * 1.15), 0.45, 2.4, K.SLATE, BLUE, 8)
	for x: float in [-1.0, -0.4, 1.35]:
		for z: float in [-0.78, 0.78]:
			k.box(Vector3(x, 0, z), Vector3(0.14, 1.55, 0.3), K.STONE, STONE_D)
	k.gate_hole(Vector3(0.45, 0, 1.16), 0.4, 0.8, Color(0.24, 0.15, 0.10), true)


static func _chapel(k: SettlementKit, s: float) -> void:
	k.house(1.5 * s, 0.85 * s, 0.85 * s, 0.0, K.STONE, STONE_C, 0, STONE_C, K.SLATE, BLUE, 0.75 * s)
	k.square_tower(Vector2(0.95, 0) * s, 0.55 * s, 1.5 * s, K.STONE, STONE_C, BLUE, 0.0)
	k.spire(Vector3(0.95 * s, 1.5 * s + 0.25, 0), 0.40 * s, 1.35 * s, K.SLATE, BLUE, 4)


static func _windmill(k: SettlementKit) -> void:
	k.cylinder(Vector3(0, -0.3, 0), 0.75, 0.8, K.STONE, STONE_D, 0.95)
	k.cylinder(Vector3(0, 0.5, 0), 0.68, 1.5, K.WOOD, Color(0.50, 0.38, 0.26), 0.72)
	k.spire(Vector3(0, 2.0, 0), 0.62, 0.6, K.WOOD, Color(0.38, 0.27, 0.18), 10)
	k.spinner(Vector3(0, 1.95, 0.72), 0.0, 0.7, func(b: SettlementKit):
		for i in 4:
			var d := Vector2.from_angle(TAU * i / 4.0)
			var e := Vector2(-d.y, d.x)
			# 葉片：一根骨架＋一片帆布
			var arm := func(a0: float, a1: float, w0: float, w1: float, z: float, kind: int, c: Color):
				b.face([Vector3(d.x * a0 + e.x * w0, d.y * a0 + e.y * w0, z), Vector3(d.x * a1 + e.x * w0, d.y * a1 + e.y * w0, z),
					Vector3(d.x * a1 + e.x * w1, d.y * a1 + e.y * w1, z), Vector3(d.x * a0 + e.x * w1, d.y * a0 + e.y * w1, z)], kind, c, Vector3(0, 0, -1))
			arm.call(0.0, 1.55, -0.04, 0.04, 0.02, K.PLASTER, Color(0.32, 0.22, 0.14))
			arm.call(0.35, 1.5, 0.04, 0.38, 0.0, K.PLASTER, Color(0.86, 0.80, 0.68)))
