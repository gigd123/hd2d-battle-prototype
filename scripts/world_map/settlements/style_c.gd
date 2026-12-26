extends RefCounted
## C 伊斯卡爾王國的據點：灰岩石厚牆、矮胖方塔、咖啡色木頭、陡屋頂積雪、煙囪。
## Leo 2026-12-23：建築不用藍色，改灰色岩石＋咖啡色木頭＋積雪

const ROCK_C := Color(0.44, 0.47, 0.51)
const ROCK_D := Color(0.35, 0.37, 0.41)
const ROOF := Color(0.37, 0.33, 0.31)         # 深灰石板
const BROWN := Color(0.44, 0.30, 0.20)
const BROWN_D := Color(0.31, 0.21, 0.14)
const PLASTER_C := Color(0.72, 0.67, 0.58)
const GROUND := Color(0.46, 0.42, 0.38)
const BANNER := Color(0.40, 0.42, 0.44)
const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")


static func city(k: SettlementKit) -> void:
	k.snow = 0.3
	var poly: Array = []
	for i in 11:
		var a := PI * 0.5 + 0.22 + (TAU - 0.44) * i / 10.0
		poly.append(Vector2(cos(a) * 6.2, sin(a) * 5.3))
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PAVE, GROUND)
	k.walls(poly, 1.35, 0.62, K.STONE, ROCK_C, 10)
	# 牆外的扶壁：厚重感
	for i in 10:
		var m: Vector2 = (poly[i] + poly[i + 1]) * 0.5
		k.local(Vector3(m.x, 0, m.y), -(poly[i + 1] - poly[i]).angle(), func(): k.box(Vector3(0, -1.2, 0), Vector3(0.34, 2.2, 1.05), K.STONE, ROCK_D, 0.8))
	for i in [2, 4, 6, 8]:
		_fat_tower(k, poly[i], 1.6, 2.0)
	_gate(k.at(Vector3(0, 0, poly[0].y)), 2.2)
	# 議事大廳（最大）、糧倉、火爐工坊
	k.at(Vector3(-1.7, 0, -2.4), 0.12)
	_hall(k, 3.2, 1.7, 1.5)
	k.block(Vector2(-2.4, -2.4), 1.7)
	k.block(Vector2(-0.8, -2.4), 1.7)
	_granary(k.at(Vector3(3.0, 0, -1.9), PI * 0.5 - 0.2), 1.2)
	k.block(Vector2(3.0, -1.9), 1.4)
	_forge(k.at(Vector3(3.2, 0, 1.3), -0.3))
	k.block(Vector2(3.2, 1.3), 1.25)
	# 廣場的柴堆
	_logs(k.at(Vector3(1.0, 0, 0.2), 0.3))
	k.block(Vector2(0.6, 0.2), 0.8)
	for z in 5:
		k.block(Vector2(0, 0.6 + z * 1.0), 0.45)
	k.at()
	k.scatter(24, Rect2(-5.4, -4.4, 10.8, 8.8), 0.62, func(p: Vector2): return Vector2(p.x / 5.0, p.y / 4.1).length() < 1.0,
		func(p: Vector2, i: int): _house(k.at(Vector3(p.x, 0, p.y), _turn(k)), i))
	k.at()
	k.flag(Vector3(-0.9, 2.5, 5.2), 0.8)
	k.flag(Vector3(0.3, 0.2, -2.0), 1.1)


static func castle(k: SettlementKit) -> void:
	k.snow = 0.3
	# 緊湊對稱的方形，四座矮胖方塔
	var x := 3.2
	var poly := [Vector2(-x, x), Vector2(-x, -x), Vector2(x, -x), Vector2(x, x)]
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PAVE, GROUND)
	k.walls(poly, 1.65, 0.7, K.STONE, ROCK_C)
	for p in poly:
		_fat_tower(k, p, 1.8, 2.3)
	for s in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1)]:
		k.box(Vector3(s.x * (x + 0.3), -1.2, s.y * (x + 0.3)), Vector3(0.55, 2.6, 0.55), K.STONE, ROCK_D, 0.75)
	_gate(k.at(Vector3(0, 0, x + 0.1)), 2.3)
	# 主堡：又寬又矮的平頂方塔，旁邊接著有屋頂的大廳
	k.at(Vector3(-0.7, 0, -1.3))
	k.square_tower(Vector2.ZERO, 2.3, 3.5, K.STONE, ROCK_C, ROOF, 0.0, 0.93)
	k.square_tower(Vector2(1.15, 0.9), 0.8, 2.6, K.STONE, ROCK_D, ROOF, 0.7)
	k.at(Vector3(1.6, 0, -0.9), PI * 0.5)
	_hall(k, 2.3, 1.2, 1.1)
	_forge(k.at(Vector3(1.75, 0, 1.5), -0.1))
	k.at(Vector3(-1.9, 0, 1.4), PI * 0.5)
	_granary(k, 0.9)
	k.at()
	k.flag(Vector3(-0.7, 3.7, -1.3), 1.2)
	k.flag(Vector3(-0.6, 2.6, x + 0.1), 0.8)


static func village(k: SettlementKit) -> void:
	k.snow = 0.2
	k.path([Vector2(0, 5.4), Vector2(0.1, 2.6), Vector2(-0.2, 0.4), Vector2(1.4, -1.4)], 0.6, GROUND)
	k.path([Vector2(-0.2, 0.4), Vector2(-2.6, -0.4)], 0.5, GROUND)
	k.path([Vector2(0.1, 2.2), Vector2(2.8, 1.6)], 0.5, GROUND)
	# 公共長屋：最大的一棟，兩根煙囪
	k.snow = 0.5
	k.at(Vector3(0.6, 0, -2.9), 0.08)
	k.box(Vector3(0, -0.4, 0), Vector3(3.4, 0.8, 1.6), K.STONE, ROCK_D)
	k.box(Vector3(0, 0.4, 0), Vector3(3.3, 0.55, 1.5), K.WOOD, BROWN)
	k.gable(Vector3(0, 0.95, 0), 3.4, 1.6, 1.35, K.SLATE, ROOF, BROWN, 0.2)
	k.box(Vector3(0.1, 0, 0.95), Vector3(0.9, 0.85, 0.6), K.WOOD, BROWN_D)
	k.local(Vector3(0.1, 0.85, 0.85), PI * 0.5, func(): k.gable(Vector3.ZERO, 1.0, 0.9, 0.7, K.SLATE, ROOF, BROWN_D))
	for x: float in [-1.1, 1.2]:
		k.box(Vector3(x, 0.8, -0.35), Vector3(0.32, 1.75, 0.32), K.STONE, ROCK_D)
	k.block(Vector2(-0.3, -2.9), 1.5)
	k.block(Vector2(1.6, -2.9), 1.5)
	# 高腳穀倉、獵人小屋（旁邊曬皮架）
	_granary(k.at(Vector3(-3.5, 0, 1.6), 0.25), 0.95)
	k.block(Vector2(-3.5, 1.6), 1.2)
	# 公共火爐：廣場中央
	k.at(Vector3(-0.9, 0, 1.2))
	k.cylinder(Vector3(0, -0.1, 0), 0.45, 0.35, K.STONE, ROCK_D, 0.95, 8)
	k.cylinder(Vector3(0, 0.25, 0), 0.26, 0.16, K.LEAF, Color(1.0, 0.52, 0.16), 0.3, 6)
	k.block(Vector2(-0.9, 1.2), 0.75)
	for p in [Vector2(0, 0.4), Vector2(0.1, 2.0), Vector2(0.1, 3.4), Vector2(0, 4.6), Vector2(1.4, 1.9), Vector2(0.6, -0.6), Vector2(-1.4, 0.0)]:
		k.block(p, 0.4)
	k.at()
	k.scatter(7, Rect2(-4.2, -2.0, 8.4, 6.0), 0.95, func(p: Vector2): return Vector2(p.x / 4.2, p.y / 4.2).length() < 1.0,
		func(p: Vector2, i: int): _house(k.at(Vector3(p.x, 0, p.y), _turn(k)), i, 1.15))
	_logs(k.at(Vector3(2.9, 0, 3.4), -0.3))
	k.at()
	# 畜欄、矮柵、雪堆、松樹
	for q in [[Vector2(-4.6, -2.0), Vector2(-3.0, -2.6)], [Vector2(-3.0, -2.6), Vector2(-2.6, -1.4)], [Vector2(-4.6, -2.0), Vector2(-4.2, -0.8)], [Vector2(-4.2, -0.8), Vector2(-2.6, -1.4)],
			[Vector2(-2.6, 4.5), Vector2(-0.8, 4.9)], [Vector2(0.8, 4.9), Vector2(2.3, 4.6)]]:
		k.fence(q[0], q[1], BROWN)
	k.snow = 1.0
	for p in [Vector2(-1.9, 3.7), Vector2(4.4, 0.4), Vector2(-4.7, 0.3), Vector2(1.9, 4.2), Vector2(3.9, -2.4)]:
		k.heap(p, 0.6, 0.3, K.ROCK, Color(0.80, 0.82, 0.85), 4)
	k.snow = 0.55
	for q in [[-4.6, -3.0, 1.9], [-3.4, -3.8, 2.2], [-2.2, -4.5, 1.7], [3.3, -3.9, 2.1], [4.4, -3.0, 1.7], [4.9, 1.9, 1.8], [-4.9, 3.1, 1.6]]:
		k.pine(Vector2(q[0], q[1]), q[2])
	k.flag(Vector3(1.0, 0, 4.9), 0.7)


# ---------------------------------------------------------------------------
static func _turn(k: SettlementKit) -> float:
	return [0.0, PI * 0.5, -PI * 0.5, 0.0][k.rng.randi() % 4] + k.rng.randf_range(-0.25, 0.25)


## 矮胖方塔：牆腳往外撐，積雪四坡頂
static func _fat_tower(k: SettlementKit, p: Vector2, w: float, h: float) -> void:
	k.box(Vector3(p.x, -1.2, p.y), Vector3(w * 1.2, 2.1, w * 1.2), K.STONE, ROCK_D, 0.86)
	k.square_tower(p, w, h, K.STONE, ROCK_C, ROOF, 0.0, 0.95)
	k.box(Vector3(p.x, h + 0.2, p.y), Vector3(w * 0.8, 0.42, w * 0.8), K.WOOD, BROWN)
	k.snow = 0.5
	k.hip(Vector3(p.x, h + 0.6, p.y), w * 0.95, w * 0.95, w * 0.62, K.SLATE, ROOF, 0.16)
	k.snow = 0.3


## 防雪門樓：厚墩＋木造上層＋陡屋頂
static func _gate(k: SettlementKit, w: float) -> void:
	k.box(Vector3(0, -1.2, 0), Vector3(w * 1.08, 2.9, 1.5), K.STONE, ROCK_C, 0.94)
	k.box(Vector3(0, 1.65, 0), Vector3(w * 0.92, 0.6, 1.25), K.WOOD, BROWN)
	k.snow = 0.5
	k.gable(Vector3(0, 2.25, 0), w * 0.98, 1.3, 0.9, K.SLATE, ROOF, BROWN, 0.2)
	k.snow = 0.3
	k.gate_hole(Vector3(0, 0, 0.74), 0.95, 1.1, BROWN_D)
	for x: float in [-0.36, 0.36]:
		k.banner(Vector3(x * w, 0.6, 0.74), 0.26, 0.85, BANNER)


## 石砌大廳：陡屋頂、大煙囪
static func _hall(k: SettlementKit, w: float, d: float, h: float) -> void:
	k.box(Vector3(0, -0.4, 0), Vector3(w, h + 0.4, d), K.STONE, ROCK_C)
	k.snow = 0.5
	k.gable(Vector3(0, h, 0), w + 0.1, d, d * 0.95, K.SLATE, ROOF, ROCK_C, 0.16)
	k.snow = 0.3
	k.box(Vector3(w * 0.32, h, -d * 0.2), Vector3(0.36, d * 0.95 + 0.4, 0.36), K.STONE, ROCK_D)
	k.gate_hole(Vector3(0, 0, d * 0.5), 0.5, 0.85, BROWN_D)
	for x: float in [-0.34, -0.2, 0.2, 0.34]:
		k.box(Vector3(x * w, h * 0.45, d * 0.5), Vector3(0.12, 0.36, 0.05), K.PLASTER, K.DARK)


## 高腳糧倉：石墩抬高、木板牆
static func _granary(k: SettlementKit, s: float) -> void:
	for x: float in [-0.7, 0.0, 0.7]:
		for z: float in [-0.4, 0.4]:
			k.box(Vector3(x * s, -0.3, z * s), Vector3(0.18, 0.75, 0.18), K.STONE, ROCK_D)
	k.box(Vector3(0, 0.45, 0), Vector3(1.8, 0.75, 1.1) * s, K.WOOD, BROWN)
	k.snow = 0.5
	k.gable(Vector3(0, 0.45 + 0.75 * s, 0), 1.9 * s, 1.15 * s, 0.9 * s, K.SLATE, ROOF, BROWN, 0.2)
	k.snow = 0.3


## 火爐工坊：粗煙囪、開口的爐火
static func _forge(k: SettlementKit) -> void:
	k.box(Vector3(0, -0.4, 0), Vector3(1.4, 1.2, 1.0), K.STONE, ROCK_D)
	k.snow = 0.4
	k.gable(Vector3(0, 0.8, 0), 1.5, 1.05, 0.7, K.SLATE, ROOF, ROCK_D)
	k.snow = 0.3
	k.box(Vector3(-0.55, 0, -0.1), Vector3(0.6, 2.2, 0.6), K.STONE, ROCK_C, 0.75)
	k.gate_hole(Vector3(0.25, 0, 0.5), 0.42, 0.55, Color(1.0, 0.48, 0.14))


static func _logs(k: SettlementKit) -> void:
	for row in 3:
		for i in 3 - row:
			k.box(Vector3(0, row * 0.17, (i - (2 - row) * 0.5) * 0.2), Vector3(0.95, 0.17, 0.17), K.WOOD, BROWN.lightened(0.12 * (i % 2)))


## 民房：石基座＋木板或木骨架上層、陡屋頂、每戶都有煙囪
static func _house(k: SettlementKit, i: int, s := 1.0) -> void:
	var w := k.rng.randf_range(1.0, 1.25) * s
	var d := 0.85 * s
	k.snow = 0.55
	k.house(w, d, 0.42, 0.5, K.STONE, ROCK_D, [K.WOOD, K.TIMBER, K.WOOD][i % 3], [BROWN, PLASTER_C, BROWN_D][i % 3], K.SLATE, ROOF if i % 4 != 3 else BROWN_D, 0.88 * s)
	k.box(Vector3(w * 0.28, 0.9, -d * 0.2), Vector3(0.22, 0.88 * s + 0.25, 0.22), K.STONE, ROCK_C)
	k.snow = 0.3
