extends RefCounted
## D 斯卡德海姆王國的據點：石基原木牆、高木塔、赭黃長屋、暗紅封簷板。規格見 Leo 2026-12-23 的據點美術設定

const STONE_C := Color(0.47, 0.46, 0.43)      # 鐵灰
const WOOD_C := Color(0.42, 0.29, 0.18)
const WOOD_D := Color(0.29, 0.20, 0.13)
const OCHRE := Color(0.62, 0.45, 0.20)        # 赭黃茅草
const OCHRE_D := Color(0.50, 0.36, 0.18)
const SHINGLE := Color(0.36, 0.31, 0.26)      # 深灰木瓦
const RED := Color(0.47, 0.15, 0.10)
const BONE := Color(0.78, 0.71, 0.57)
const DIRT := Color(0.50, 0.40, 0.27)
const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")


static func city(k: SettlementKit) -> void:
	# 橫向拉長的橢圓，六座塔
	var poly: Array = []
	for i in 13:
		var a := PI * 0.5 + 0.2 + (TAU - 0.4) * i / 12.0
		poly.append(Vector2(cos(a) * 6.6, sin(a) * 4.9))
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PLASTER, DIRT)
	for i in 12:
		_log_wall(k, poly[i], poly[i + 1], 0.75, 1.55)
	for i in [2, 4, 6, 8, 10]:
		k.log_tower(poly[i], 1.05, 1.3, 2.2, STONE_C, WOOD_C, K.WOOD, SHINGLE)
	k.log_tower(Vector2(-3.4, -2.9), 0.7, 0.2, 3.0, STONE_C, WOOD_D, K.WOOD, SHINGLE)
	_gate(k.at(Vector3(0, 0, poly[0].y)), 1.3)
	# 議事長屋（最大，正中偏北）、戰士大廳、兵器工坊
	_great_hall(k.at(Vector3(0.6, 0, -2.2), -0.12), 4.0, 1.8)
	for x: float in [-0.8, 0.6, 2.0]:
		k.block(Vector2(x, -2.2), 1.45)
	k.at(Vector3(-3.4, 0, 0.2), 0.35)
	k.longhouse(2.9, 1.3, 0.6, 1.05, K.WOOD, WOOD_C, K.THATCH, OCHRE, RED)
	k.block(Vector2(-4.1, 0.5), 1.1)
	k.block(Vector2(-2.6, 0.0), 1.1)
	_smithy(k.at(Vector3(4.2, 0, 0.3), -0.25))
	k.block(Vector2(4.2, 0.3), 1.2)
	for z in 5:
		k.block(Vector2(0, 0.0 + z * 1.0), 0.5)
	k.at()
	k.scatter(20, Rect2(-6, -4.2, 12, 8.4), 0.66, func(p: Vector2): return Vector2(p.x / 5.6, p.y / 4.0).length() < 1.0,
		func(p: Vector2, i: int): _house(k.at(Vector3(p.x, 0, p.y), _turn(k)), i))
	k.at()
	k.flag(Vector3(-0.8, 1.4, 5.1), 0.8)
	k.flag(Vector3(-1.9, 0, -1.4), 1.1)


static func castle(k: SettlementKit) -> void:
	# 前後兩進的長方形木寨，後院墊高，四座高木塔
	var x := 3.1
	var z := 3.5
	var poly := [Vector2(-0.9, z), Vector2(-x, z), Vector2(-x, -z), Vector2(x, -z), Vector2(x, z), Vector2(0.9, z)]
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PLASTER, DIRT)
	for i in 5:
		_log_wall(k, poly[i], poly[i + 1], 0.55, 1.9)
	for i in [1, 2, 3, 4]:
		k.log_tower(poly[i], 1.1, 0.9, 3.1, STONE_C, WOOD_C, K.WOOD, SHINGLE)
	_gate(k.at(Vector3(0, 0, z)), 1.3)
	# 後院土台＋木柵＋石階
	k.at()
	k.box(Vector3(0, 0, -1.7), Vector3(5.8, 0.6, 3.2), K.STONE, STONE_C.darkened(0.1))
	for s: float in [-1.0, 1.0]:
		k.palisade(Vector2(s * 0.6, -0.15), Vector2(s * 2.8, -0.15), 0.6, 0.45, WOOD_D)
	for i in 4:
		k.box(Vector3(0, 0, 0.0 + i * 0.16), Vector3(0.95, 0.56 - i * 0.14, 0.18), K.WOOD, WOOD_C)
	# 領主長屋：十字形，暗紅與赭黃相間的屋頂
	_great_hall(k.at(Vector3(0, 0.58, -1.75)), 3.6, 1.6, true)
	# 兵器庫、馬棚
	k.at(Vector3(-2.0, 0, 1.6), PI * 0.5)
	k.longhouse(2.1, 0.95, 0.55, 0.65, K.WOOD, BONE.darkened(0.2), K.WOOD, SHINGLE, WOOD_D)
	k.at(Vector3(2.0, 0, 1.6), PI * 0.5)
	k.longhouse(1.8, 0.95, 0.5, 0.65, K.WOOD, WOOD_C, K.THATCH, OCHRE_D, WOOD_D)
	k.at()
	k.flag(Vector3(1.75, 0.6, -0.7), 1.2)
	k.flag(Vector3(-0.8, 1.7, z + 0.2), 0.8)


static func village(k: SettlementKit) -> void:
	# 東側一條河，碼頭與長船
	var river := [Vector2(2.4, -5.4), Vector2(3.3, -3.0), Vector2(3.0, -0.6), Vector2(3.5, 1.8), Vector2(2.8, 5.4)]
	for i in river.size() - 1:
		var a: Vector2 = river[i]
		var b: Vector2 = river[i + 1]
		var m := (a + b) * 0.5
		k.at(Vector3(m.x, 0, m.y), -(b - a).angle())
		k.box(Vector3(0, -0.3, 0), Vector3(a.distance_to(b) + 0.6, 0.34, 2.0), K.PLASTER, Color(0.47, 0.39, 0.26))
		k.box(Vector3(0, -0.3, 0), Vector3(a.distance_to(b) + 0.55, 0.37, 1.6), K.WATER, Color(0.18, 0.33, 0.38))
	for q in [[2.35, 0.2], [2.6, 2.3]]:
		k.at(Vector3(q[0], 0, q[1]))
		for i in 5:
			k.box(Vector3(-0.3 + i * 0.26, 0.12, 0), Vector3(0.22, 0.08, 0.5), K.WOOD, WOOD_C)
	_boat(k.at(Vector3(3.5, 0.08, -0.7), 1.45), true)
	_boat(k.at(Vector3(3.6, 0.08, 1.4), 1.75), false)
	k.at()
	k.path([Vector2(-0.4, 5.4), Vector2(-0.6, 2.4), Vector2(-0.8, -0.4), Vector2(0.8, -1.0)], 0.55, DIRT)
	k.path([Vector2(-0.6, 1.4), Vector2(2.2, 0.4)], 0.45, DIRT)
	k.path([Vector2(-0.7, 0.8), Vector2(-3.0, 0.6)], 0.45, DIRT)
	# 公共長屋
	k.at(Vector3(-1.0, 0, -2.6), 0.15)
	k.longhouse(4.0, 1.7, 0.6, 1.4, K.WOOD, WOOD_C, K.THATCH, OCHRE, RED)
	k.box(Vector3(0.3, 0, 1.0), Vector3(0.8, 0.75, 0.6), K.WOOD, WOOD_D)
	k.local(Vector3(0.3, 0.75, 0.9), PI * 0.5, func(): k.gable(Vector3.ZERO, 1.0, 0.85, 0.6, K.THATCH, OCHRE_D, RED))
	for x: float in [-2.2, -0.8, 0.5]:
		k.block(Vector2(x, -2.6), 1.45)
	_smithy(k.at(Vector3(1.2, 0, 3.0), 0.2))
	k.block(Vector2(1.2, 3.0), 1.2)
	# 畜牧棚與圍欄
	k.at(Vector3(-3.6, 0, 2.6), 0.2)
	for x: float in [-0.7, 0.7]:
		for z: float in [-0.35, 0.35]:
			k.box(Vector3(x, -0.2, z), Vector3(0.1, 0.8, 0.1), K.WOOD, WOOD_D)
	k.gable(Vector3(0, 0.6, 0), 1.7, 0.95, 0.5, K.THATCH, OCHRE_D, WOOD_C)
	k.block(Vector2(-3.4, 2.8), 1.3)
	k.at()
	for q in [[Vector2(-4.4, 3.4), Vector2(-2.4, 3.9)], [Vector2(-2.4, 3.9), Vector2(-2.2, 2.4)]]:
		k.fence(q[0], q[1], WOOD_C)
	for p in [Vector2(-0.6, 2.4), Vector2(-0.5, 3.6), Vector2(-0.5, 4.8), Vector2(-0.7, 1.0), Vector2(-0.8, 0.0), Vector2(0.9, 1.0), Vector2(-1.9, 0.7), Vector2(2.4, 0.3), Vector2(2.4, 2.4)]:
		k.block(p, 0.45)
	k.scatter(8, Rect2(-4.2, -1.4, 5.8, 5.2), 0.66, func(p: Vector2): return p.length() < 4.3,
		func(p: Vector2, i: int): _house(k.at(Vector3(p.x, 0, p.y), _turn(k)), i))
	k.at()
	# 木柵：圍住西半邊，南邊留村口
	var ring: Array = []
	for i in 9:
		var a := PI * 0.5 + 0.3 + (PI * 1.0) * i / 8.0
		ring.append(Vector2(cos(a) * 4.9, sin(a) * 4.7))
	for i in 8:
		k.palisade(ring[i], ring[i + 1], -0.2, 0.95, WOOD_C, 0.27)
	for p in [Vector2(-1.9, 4.0), Vector2(-1.4, 3.7)]:
		k.cylinder(Vector3(p.x, 0, p.y), 0.32, 0.55, K.THATCH, OCHRE, 0.25, 7)
	k.heap(Vector2(1.7, -4.3), 0.5, 0.4, K.ROCK, STONE_C, 5)
	k.flag(Vector3(0.3, 0, 4.7), 0.8)
	k.flag(Vector3(1.4, 0, -1.6), 0.8)


# ---------------------------------------------------------------------------
static func _turn(k: SettlementKit) -> float:
	return [0.0, PI * 0.5, 0.0][k.rng.randi() % 3] + k.rng.randf_range(-0.35, 0.35)


## 石基＋原木牆，內側有走道
static func _log_wall(k: SettlementKit, a: Vector2, b: Vector2, base: float, h: float) -> void:
	var d := b - a
	k.local(Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5), -d.angle(), func():
		k.box(Vector3(0, -1.2, 0), Vector3(d.length() + 0.1, base + 1.2, 0.55), K.STONE, STONE_C))
	k.palisade(a, b, base, h - base, WOOD_C)
	var m := (a + b) * 0.5
	var inward := -m.normalized() * 0.3
	k.local(Vector3(m.x + inward.x, h * 0.72, m.y + inward.y), -d.angle(), func():
		k.box(Vector3.ZERO, Vector3(d.length(), 0.08, 0.4), K.WOOD, OCHRE_D))


## 正門：兩座石基木塔夾著橫樑，上面一條有頂的走道
static func _gate(k: SettlementKit, h: float) -> void:
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(s * 0.95, -1.2, 0), Vector3(0.8, h + 1.3, 1.1), K.STONE, STONE_C, 0.94)
		k.banner(Vector3(s * 0.95, 0.35, 0.54), 0.28, 0.85, RED.lightened(0.05))
	k.box(Vector3(0, h * 0.85, 0), Vector3(1.3, 0.3, 0.9), K.WOOD, WOOD_D)
	k.gate_hole(Vector3(0, 0, 0.3), 1.05, 1.15, WOOD_D.darkened(0.25))
	k.box(Vector3(0, h, 0), Vector3(2.8, 0.1, 1.2), K.WOOD, WOOD_D)
	for x: float in [-1.3, -0.45, 0.45, 1.3]:
		for z: float in [-0.5, 0.5]:
			k.box(Vector3(x, h, z), Vector3(0.1, 0.8, 0.1), K.WOOD, WOOD_C)
	for z: float in [-0.52, 0.52]:
		k.box(Vector3(0, h + 0.1, z), Vector3(2.7, 0.3, 0.07), K.WOOD, WOOD_C)
	k.gable(Vector3(0, h + 0.8, 0), 2.8, 1.15, 0.55, K.WOOD, SHINGLE, WOOD_C, 0.15)


## 大長屋：下面一圈披簷、上面高屋頂，正面門廊。cross = 再加一道橫的屋頂
static func _great_hall(k: SettlementKit, w: float, d: float, cross := false) -> void:
	k.box(Vector3(0, -0.4, 0), Vector3(w + 0.5, 0.55, d + 0.5), K.STONE, STONE_C)
	k.hip(Vector3(0, 0.75, 0), w + 0.3, d + 0.3, 0.75, K.THATCH if not cross else K.WOOD, OCHRE_D if not cross else OCHRE, 0.2)
	k.longhouse(w * 0.94, d * 0.86, 1.25, d * 0.72, K.WOOD, WOOD_C, K.WOOD, SHINGLE if not cross else RED.lightened(0.08), RED)
	if cross:
		k.local(Vector3(0, 0, 0), PI * 0.5, func(): k.longhouse(d * 1.5, d * 0.72, 1.35, d * 0.8, K.WOOD, WOOD_C, K.WOOD, OCHRE, RED))
		k.box(Vector3(0, 2.2, 0), Vector3(0.75, 1.0, 0.75), K.WOOD, WOOD_D)
		k.hip(Vector3(0, 3.2, 0), 0.8, 0.8, 0.7, K.WOOD, RED, 0.14)
	k.box(Vector3(0, 0, d * 0.5 + 0.3), Vector3(0.9, 1.0, 0.7), K.WOOD, RED)
	k.local(Vector3(0, 1.0, d * 0.5 + 0.2), PI * 0.5, func(): k.gable(Vector3.ZERO, 1.1, 0.95, 0.7, K.WOOD, SHINGLE, RED))
	k.gate_hole(Vector3(0, 0, d * 0.5 + 0.66), 0.45, 0.8, K.DARK)


static func _smithy(k: SettlementKit) -> void:
	k.box(Vector3(-0.2, -0.4, 0), Vector3(1.2, 1.1, 1.0), K.STONE, STONE_C)
	k.gable(Vector3(0, 0.7, 0), 1.8, 1.1, 0.6, K.WOOD, SHINGLE, STONE_C, 0.16)
	for z: float in [-0.45, 0.45]:
		k.box(Vector3(0.8, 0, z), Vector3(0.1, 0.72, 0.1), K.WOOD, WOOD_D)
	k.box(Vector3(-0.45, 0.6, -0.2), Vector3(0.42, 1.25, 0.42), K.STONE, STONE_C.lightened(0.05), 0.8)
	k.gate_hole(Vector3(-0.1, 0, 0.5), 0.4, 0.5, Color(1.0, 0.48, 0.14))


## 民房：小長屋，茅草或木瓦
static func _house(k: SettlementKit, i: int) -> void:
	var w := k.rng.randf_range(1.2, 1.6)
	k.longhouse(w, 0.9, 0.48, 0.72, K.TIMBER if i % 4 == 1 else K.WOOD, BONE if i % 4 == 1 else [WOOD_C, WOOD_D][i % 2],
		K.THATCH if i % 3 != 2 else K.WOOD, [OCHRE, OCHRE_D, SHINGLE][i % 3], RED if i % 3 == 0 else WOOD_D)


## 長船：兩頭翹起；sail = 有帆
static func _boat(k: SettlementKit, sail: bool) -> void:
	k.prism(Vector3.ZERO, [Vector2(-0.85, 0), Vector2(-0.4, -0.2), Vector2(0.4, -0.2), Vector2(0.85, 0), Vector2(0.4, 0.2), Vector2(-0.4, 0.2)], 0.22, K.WOOD, WOOD_D, 1.1)
	k.prism(Vector3(0, 0.02, 0), [Vector2(-0.6, 0), Vector2(-0.35, -0.12), Vector2(0.35, -0.12), Vector2(0.6, 0), Vector2(0.35, 0.12), Vector2(-0.35, 0.12)], 0.21, K.WOOD, OCHRE_D, 1.1)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(s * 0.88, 0.1, 0), Vector3(0.1, 0.42, 0.07), K.WOOD, WOOD_D)
	if sail:
		k.box(Vector3(0, 0.1, 0), Vector3(0.06, 1.2, 0.06), K.WOOD, WOOD_D)
		k.box(Vector3(0.05, 0.6, 0), Vector3(0.04, 0.6, 0.8), K.THATCH, BONE)
