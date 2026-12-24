extends RefCounted
## 黑林鐵騎諸部的據點：深棕近黑的原木與灰石、方形塔、鍛造棚、馬廄。
## 跟 D 國（赭黃長屋、橢圓木牆）拉開：不用黃木板與長屋，輪廓方正，屋頂是黑灰石板。
## city = 城鎮、castle = 部族寨、village = 營地

const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")
const P := preload("res://scripts/world_map/settlements/tribal_parts.gd")
const WOOD_C := Color(0.31, 0.21, 0.15)
const WOOD_D := Color(0.22, 0.15, 0.11)
const ROOF_W := Color(0.27, 0.20, 0.16)
const SLATE_C := Color(0.27, 0.28, 0.31)
const STONE_C := Color(0.45, 0.45, 0.46)
const RED := Color(0.42, 0.13, 0.11)
const DIRT := Color(0.40, 0.32, 0.23)
const PINE := Color(0.17, 0.25, 0.16)


static func city(k: K) -> void:
	# 切角長方形的木石城牆、八座方塔；正中是兩層的部族大廳，西邊馬廄、東邊冶鐵工坊
	var poly := [Vector2(-1.0, 5.0), Vector2(-4.6, 5.0), Vector2(-6.4, 3.0), Vector2(-6.4, -3.0), Vector2(-4.6, -5.0), Vector2(4.6, -5.0), Vector2(6.4, -3.0), Vector2(6.4, 3.0), Vector2(4.6, 5.0), Vector2(1.0, 5.0)]
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PLASTER, DIRT)
	for i in 9:
		_wall(k, poly[i], poly[i + 1], 1.45)
	for i in range(1, 9):
		k.log_tower(poly[i], 0.98, 0.95, 1.9, STONE_C, WOOD_C, K.SLATE, SLATE_C)
	k.log_tower(Vector2(0, -5.0), 0.98, 0.95, 1.9, STONE_C, WOOD_C, K.SLATE, SLATE_C)
	_gate(k, 5.0, 1.0, false)
	k.at(Vector3(0, 0, -2.2))
	_hall(k, 1.0)
	k.block(Vector2(0, -2.2), 2.3)
	k.path([Vector2(0, 5.4), Vector2(0, -0.6)], 0.9, DIRT.lightened(0.12))
	for z in 7:
		k.block(Vector2(0, -0.4 + z * 0.9), 0.55)
	# 馬廄與馬欄
	k.at(Vector3(-4.6, 0, -2.6))
	P.shed(k, 2.4, 0.8, 0.7, K.WOOD, ROOF_W, WOOD_C)
	k.at(Vector3(-4.6, 0, -1.2))
	P.pen(k, 1.25, 0.75, 4, P.horses(k))
	k.block(Vector2(-4.6, -1.9), 1.6)
	# 冶鐵工坊：石砌爐房、兩根煙囪、礦堆與鐵錠
	k.at(Vector3(4.3, 0, -1.9), -0.12)
	_forge(k, 1.35)
	k.block(Vector2(4.3, -1.9), 1.75)
	k.at(Vector3(3.3, 0, 1.3), 0.2)
	_forge(k, 0.9)
	k.block(Vector2(3.3, 1.3), 1.1)
	k.at()
	k.scatter(17, Rect2(-5.7, -4.3, 11.4, 8.6), 0.74,
		func(p: Vector2): return absf(p.x) < 5.5 and absf(p.y) < 4.1 and absf(p.x) + absf(p.y) < 8.6,
		func(p: Vector2, i: int): _house(k.at(Vector3(p.x, 0, p.y), [0.0, PI * 0.5][k.rng.randi() % 2] + k.rng.randf_range(-0.12, 0.12)), i))
	k.at()
	for p in [Vector2(-7.4, 1.6), Vector2(-7.7, -0.6), Vector2(-6.8, -4.4), Vector2(7.4, -1.6), Vector2(7.6, 1.8), Vector2(6.4, -4.8), Vector2(2.4, -6.3), Vector2(-3.0, -6.2)]:
		k.pine(p, k.rng.randf_range(1.6, 2.3), PINE)
	k.flag(Vector3(0, 2.8, -2.2), 1.0)
	k.flag(Vector3(-0.95, 2.3, 5.0), 0.7)


static func castle(k: K) -> void:
	# 方形堡寨：四角石砌高方塔，牆是木板夾石腳；雙層大廳靠北
	var poly := [Vector2(-0.95, 3.4), Vector2(-3.6, 3.4), Vector2(-3.6, -3.2), Vector2(3.6, -3.2), Vector2(3.6, 3.4), Vector2(0.95, 3.4)]
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PLASTER, DIRT)
	for i in 5:
		_wall(k, poly[i], poly[i + 1], 1.7)
	for i in range(1, 5):
		k.log_tower(poly[i], 1.25, 2.35, 2.65 if i in [1, 4] else 3.1, STONE_C, WOOD_C, K.SLATE, SLATE_C)
	_gate(k, 3.4, 1.12, true)
	k.at(Vector3(0.35, 0, -1.55))
	k.box(Vector3(0, -0.2, 0), Vector3(3.9, 0.62, 2.1), K.STONE, STONE_C)
	k.local(Vector3(0, 0.42, 0), 0.0, func(): _hall(k, 0.98))
	P.stairs(k, Vector3(0, 0.05, 1.75), Vector3(0, 0.42, 1.0), 0.8, STONE_C)
	# 前院：鍛造棚、馬廄
	k.at(Vector3(2.25, 0, 1.45), -0.1)
	_forge(k, 0.95)
	k.at(Vector3(-2.75, 0, 0.9), PI * 0.5)
	P.shed(k, 2.2, 0.75, 0.68, K.WOOD, ROOF_W, WOOD_C)
	k.at(Vector3(-1.75, 0, 1.1), 1.2)
	P.horse(k, P.HORSE[2])
	k.at(Vector3(-1.5, 0, 1.9), 0.4)
	P.horse(k, P.HORSE[0])
	k.at()
	for p in [Vector2(-4.7, 0.6), Vector2(-4.8, -1.6), Vector2(4.8, -0.6), Vector2(4.9, 1.4), Vector2(1.4, -4.4)]:
		k.pine(p, k.rng.randf_range(1.6, 2.1), PINE)
	k.flag(Vector3(0.35, 3.15, -1.55), 1.05)
	k.flag(Vector3(-1.05, 2.8, 3.4), 0.7)


static func village(k: K) -> void:
	# 圓形木柵、外面一圈淺壕；鍛造棚、馬廄、兩三間木屋
	var ring: Array = []
	for i in 14:
		var a := PI * 0.5 + 0.2 + (TAU - 0.4) * i / 13.0
		ring.append(Vector2(cos(a) * 4.0, sin(a) * 3.6))
	k.prism(Vector3(0, -0.2, 0), ring.map(func(v): return v * 1.13), 0.22, K.PLASTER, DIRT.darkened(0.35))
	k.prism(Vector3(0, -0.2, 0), ring, 0.24, K.PLASTER, DIRT.lerp(Color(0.27, 0.30, 0.16), 0.45))
	k.path([Vector2(0, 5.2), Vector2(0, 1.2), Vector2(0.6, -0.8)], 0.7, DIRT.lightened(0.1))
	k.path([Vector2(0, 1.0), Vector2(-1.8, 0.4)], 0.5, DIRT.lightened(0.1))
	P.palisades(k, ring, 0.95, 13, WOOD_C)
	# 寨門：小木門樓
	k.at(Vector3(0, 0, 3.55))
	for x: float in [-0.72, 0.72]:
		k.box(Vector3(x, -0.5, 0), Vector3(0.2, 1.9, 0.5), K.WOOD, WOOD_D)
	k.gable(Vector3(0, 1.4, 0), 1.7, 0.7, 0.4, K.SLATE, SLATE_C, WOOD_C)
	k.at(Vector3(1.8, 0, -1.7), -0.25)
	_forge(k, 1.1)
	k.at(Vector3(-1.4, 0, -2.2), 0.15)
	P.shed(k, 2.0, 0.8, 0.68, K.WOOD, ROOF_W, WOOD_C)
	k.at(Vector3(-2.3, 0, 0.4), 0.35)
	_house(k, 0, 1.35)
	k.at(Vector3(2.4, 0, 0.8), -0.3)
	_house(k, 1, 1.2)
	k.at(Vector3(-1.5, 0, 2.05))
	P.pen(k, 0.85, 0.6, 3, P.horses(k))
	k.at(Vector3(1.55, 0, 2.2), 0.2)
	_logs(k)
	k.at(Vector3(0.1, 0, -0.5))
	P.campfire(k, 0.85)
	k.at()
	for p in [Vector2(-4.7, -1.8), Vector2(-4.0, -3.0), Vector2(-2.4, -4.2), Vector2(0.4, -4.5), Vector2(2.7, -4.0), Vector2(4.4, -2.5), Vector2(5.0, -0.6), Vector2(-5.1, 0.4), Vector2(4.7, 2.4)]:
		k.pine(p, k.rng.randf_range(1.5, 2.3), PINE)
	k.flag(Vector3(0.95, 0, 4.2), 0.7)


# ---------------------------------------------------------------------------
## 木石城牆：石腳、橫木板牆身、扶柱、走道與木垛口
static func _wall(k: K, a: Vector2, b: Vector2, h: float) -> void:
	var len := a.distance_to(b)
	k.local(Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5), -(b - a).angle(), func():
		k.box(Vector3(0, -1.2, 0), Vector3(len, 1.7, 0.52), K.STONE, STONE_C)
		k.box(Vector3(0, 0.5, 0), Vector3(len, h - 0.5, 0.38), K.WOOD, WOOD_C)
		k.box(Vector3(0, h - 0.06, 0), Vector3(len, 0.1, 0.66), K.WOOD, WOOD_D)
		var n := maxi(int(len / 0.5), 1)
		for i in n:
			var x := (i + 0.5) / n * len - len * 0.5
			for s: float in [-1.0, 1.0]:
				k.box(Vector3(x, h, s * 0.28), Vector3(0.3, 0.26, 0.08), K.WOOD, WOOD_C.lightened(0.05))
				if i % 2 == 0:
					k.box(Vector3(x, 0.35, s * 0.21), Vector3(0.13, h - 0.4, 0.09), K.WOOD, WOOD_D))


## 門樓。stone = 兩側是石方塔、平頂；否則是木塔
static func _gate(k: K, z: float, s: float, stone: bool) -> void:
	for x: float in [-1.0, 1.0]:
		k.at(Vector3(0, 0, z))
		if stone:
			k.square_tower(Vector2(x * 1.0 * s, 0.1), 0.95, 2.2 * s, K.STONE, STONE_C, SLATE_C, 0.0, 0.95)
			k.banner(Vector3(x * s, 0.8, 0.62), 0.28, 1.0, RED)
		else:
			k.log_tower(Vector2(x * 1.0, 0.1), 0.92, 1.1, 2.1, STONE_C, WOOD_C, K.SLATE, SLATE_C)
			k.banner(Vector3(x, 1.15, 0.58), 0.28, 0.85, RED)
	k.box(Vector3(0, 0.9 * s, 0), Vector3(1.3 * s, 0.85 * s, 0.6), K.STONE if stone else K.WOOD, STONE_C if stone else WOOD_C)
	k.box(Vector3(0, -1.2, 0), Vector3(1.3 * s, 2.2, 0.5), K.STONE, STONE_C)
	k.gate_hole(Vector3(0, 0, 0.29), 0.8 * s, 1.1 * s, Color(0.12, 0.08, 0.06))
	if not stone:
		k.gable(Vector3(0, 1.75, 0), 1.1, 0.7, 0.4, K.SLATE, SLATE_C, WOOD_C)
	k.at()
	k.path([Vector2(0, z + 0.3), Vector2(0, z + 1.3)], 0.85, DIRT.lightened(0.12))


## 部族大廳：石腳木牆、兩層疊起來的黑石板頂，屋脊兩端是直的尖角
static func _hall(k: K, s: float) -> void:
	k.box(Vector3(0, -0.2, 0), Vector3(3.3, 0.5, 1.8) * s, K.STONE, STONE_C)
	k.box(Vector3(0, 0.25, 0) * s, Vector3(3.1, 0.75, 1.6) * s, K.WOOD, WOOD_C)
	k.curved_roof(Vector3(0, 1.0, 0) * s, 3.1 * s, 1.6 * s, 0.75 * s, K.SLATE, SLATE_C, 0.32 * s, 0.08, false)
	k.box(Vector3(0, 1.35, 0) * s, Vector3(2.1, 0.72, 0.95) * s, K.WOOD, WOOD_C.lightened(0.04))
	k.curved_roof(Vector3(0, 2.05, 0) * s, 2.1 * s, 0.95 * s, 0.85 * s, K.SLATE, SLATE_C.lightened(0.04), 0.3 * s, 0.10, false)
	k.box(Vector3(0, 2.86, 0) * s, Vector3(1.35, 0.12, 0.14) * s, K.WOOD, WOOD_D)
	for x: float in [-0.68, 0.68]:
		k.box(Vector3(x, 2.86, 0) * s, Vector3(0.11, 0.42, 0.11) * s, K.WOOD, WOOD_D, 0.3)
	for i in 6:
		k.box(Vector3((i - 2.5) * 0.56, 0, 0.92) * s, Vector3(0.12, 1.05, 0.12) * s, K.WOOD, WOOD_D)
	for i in 5:
		k.box(Vector3((i - 2) * 0.4, 1.68, 0.49) * s, Vector3(0.16, 0.2, 0.05) * s, K.PLASTER, K.DARK)
	k.box(Vector3(0, 0, 0.82) * s, Vector3(0.5, 0.75, 0.08) * s, K.WOOD, RED)
	# 門廊
	k.local(Vector3(0, 0.98, 1.1) * s, PI * 0.5, func(): k.gable(Vector3.ZERO, 0.8 * s, 1.0 * s, 0.45 * s, K.SLATE, SLATE_C.darkened(0.08), WOOD_D))


## 鍛造棚：石砌爐房開口露出爐火，旁邊高煙囪、鐵砧、礦堆
static func _forge(k: K, s: float) -> void:
	k.box(Vector3(0, -0.3, -0.12) * s, Vector3(1.5, 1.0, 0.8) * s, K.STONE, STONE_C.darkened(0.08))
	for x: float in [-0.68, 0.68]:
		k.box(Vector3(x, 0, 0.68) * s, Vector3(0.1, 0.7, 0.1) * s, K.WOOD, WOOD_D)
	k.gable(Vector3(0, 0.7, 0.2) * s, 1.5 * s, 1.3 * s, 0.55 * s, K.SLATE, SLATE_C, WOOD_C)
	k.box(Vector3(0, 0.08, 0.29) * s, Vector3(0.6, 0.42, 0.06) * s, K.PLASTER, Color(0.08, 0.05, 0.05))
	k.box(Vector3(0, 0.08, 0.32) * s, Vector3(0.44, 0.28, 0.06) * s, K.METAL, Color(1.0, 0.44, 0.08))
	k.box(Vector3(0, 0.08, 0.35) * s, Vector3(0.24, 0.14, 0.06) * s, K.METAL, Color(1.0, 0.86, 0.38))
	k.stack(Vector3(0.45, 0.5, -0.4) * s, 0.2 * s, 1.35 * s, STONE_C.darkened(0.2))
	k.box(Vector3(0.1, 0, 0.98) * s, Vector3(0.26, 0.2, 0.14) * s, K.METAL, Color(0.30, 0.31, 0.34))
	k.heap(Vector2(-0.95, 0.5) * s, 0.3 * s, 0.26 * s, K.ROCK, Color(0.24, 0.22, 0.23), 5)


## 木屋：石腳、直板牆；i 單數是黑石板頂、雙數是木瓦頂
static func _house(k: K, i: int, s := 1.0) -> void:
	var w := k.rng.randf_range(1.1, 1.4) * s
	k.box(Vector3(0, -0.4, 0), Vector3(w + 0.08, 0.62, 0.92 * s), K.STONE, STONE_C)
	var roof: Color = [ROOF_W, SLATE_C, WOOD_D][i % 3]
	k.house(w, 0.84 * s, 0.68 * s, 0.0, K.WOOD, WOOD_C.lightened(0.05 * (i % 2)), 0, WOOD_C, K.WOOD if i % 3 == 0 else K.SLATE, roof, 0.6 * s, i % 3 == 1)


static func _logs(k: K) -> void:
	for y in 3:
		for i in 4 - y:
			k.box(Vector3(0, y * 0.15, (i - (3 - y) * 0.5) * 0.17), Vector3(1.0, 0.15, 0.15), K.WOOD, WOOD_C.lightened(0.06 * ((i + y) % 2)))
