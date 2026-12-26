extends RefCounted
## E 艾森哈特王國的據點：黑石斜面厚牆、低矮平頂方塔、稜堡、銀色金屬板屋頂、熔爐煙囪。規格見 Leo 2026-12-23 的據點美術設定

const BLACK_S := Color(0.29, 0.32, 0.38)      # 黑石（偏冷，陽光下才不會變褐）
const BLACK_D := Color(0.22, 0.24, 0.30)
const SILVER := Color(0.45, 0.51, 0.60)
const ROOF := Color(0.27, 0.30, 0.36)
const GROUND := Color(0.42, 0.39, 0.36)
const BRICK_C := Color(0.46, 0.28, 0.21)
const RUST := Color(0.42, 0.29, 0.20)
const FIRE := Color(1.0, 0.46, 0.12)
const BANNER := Color(0.20, 0.21, 0.24)
const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")


static func city(k: SettlementKit) -> void:
	# 切角的方形，雙層牆：外圍一道矮牆與四座外堡
	var outer := _octagon(6.4, 5.7, 1.7)
	k.prism(Vector3(0, 0.03, 0), outer, 0.02, K.PAVE, GROUND)
	for i in 8:
		if i != 7:
			_slope_wall(k, outer[i], outer[(i + 1) % 8], 0.75, 0.6)
	var x := 5.2
	var z := 4.5
	var inner := _octagon(x, z, 1.2)
	for i in 8:
		if i != 7:
			_slope_wall(k, inner[i], inner[(i + 1) % 8], 1.55, 0.7)
	for s in [Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1)]:
		_block_tower(k, s * Vector2(x - 0.5, z - 0.5), 1.6, 2.2)
		_block_tower(k, s * Vector2(5.65, 4.95), 1.2, 1.15)
	# 主城門：兩座方墩，前面再一道外門
	_gate(k.at(Vector3(0, 0, z)), 3.0, 1.9)
	_slope_wall(k.at(), Vector2(-4.7, 5.7), Vector2(-0.9, 5.7), 0.75, 0.6)
	_slope_wall(k, Vector2(0.9, 5.7), Vector2(4.7, 5.7), 0.75, 0.6)
	_slope_wall(k, Vector2(-4.0, z), Vector2(-1.4, z), 1.55, 0.7)
	_slope_wall(k, Vector2(1.4, z), Vector2(4.0, z), 1.55, 0.7)
	for s: float in [-1.0, 1.0]:
		_block_tower(k, Vector2(s * 1.0, 5.7), 0.75, 1.1)
	# 軍政議事廳、中央鑄造廠、軍械倉庫
	_big_shed(k.at(Vector3(-2.2, 0, -2.4)), 2.8, 1.6, 1.4)
	k.block(Vector2(-2.9, -2.4), 1.4)
	k.block(Vector2(-1.5, -2.4), 1.4)
	_foundry(k.at(Vector3(1.6, 0, -2.0)))
	k.block(Vector2(1.6, -2.0), 1.7)
	_big_shed(k.at(Vector3(3.7, 0, 0.4), PI * 0.5), 2.2, 1.3, 0.9)
	k.block(Vector2(3.7, -0.3), 1.0)
	k.block(Vector2(3.7, 1.0), 1.0)
	k.at()
	k.heap(Vector2(1.4, 0.3), 0.6, 0.45, K.ROCK, Color(0.20, 0.20, 0.23), 6)
	k.block(Vector2(1.4, 0.3), 0.9)
	_crane(k.at(Vector3(-0.7, 0, 0.2), 0.7))
	k.block(Vector2(-0.7, 0.2), 0.7)
	for i in 4:
		k.block(Vector2(0, 0.9 + i * 1.0), 0.5)
	# 營房式的街區：方向一致
	k.at()
	k.scatter(20, Rect2(-4.4, -3.6, 8.8, 7.2), 0.58, func(p: Vector2): return absf(p.x) + absf(p.y) < 6.8 and absf(p.x) < 4.3 and absf(p.y) < 3.5,
		func(p: Vector2, i: int): _house(k.at(Vector3(p.x, 0, p.y), PI * 0.5 if i % 3 == 0 else 0.0), i))
	k.at()
	k.flag(Vector3(-1.1, 2.0, z), 0.8)
	k.flag(Vector3(-0.5, 0.2, -1.5), 1.1)


static func castle(k: SettlementKit) -> void:
	# 五角星形：五座稜堡，中間矮厚的指揮堡，外低內高
	var n := 5
	var tips: Array = []
	for i in n:
		tips.append(PI * 0.5 + PI / n + TAU * i / n)
	var ring: Array = []
	for a: float in tips:
		ring.append(Vector2.from_angle(a) * 3.0)
	k.prism(Vector3(0, 0.04, 0), ring.map(func(q): return q * 1.05), 0.02, K.PAVE, GROUND)
	for i in n:
		if i != n - 1:
			_slope_wall(k, ring[i], ring[(i + 1) % n], 1.2, 0.95)
		k.bastion(ring[i], tips[i], 1.55, 1.3, K.STONE, BLACK_S, Color(0.40, 0.39, 0.39))
	var south: float = ring[0].y
	var half: float = absf(ring[0].x)
	_slope_wall(k, Vector2(-half, south), Vector2(-0.8, south), 1.2, 0.95)
	_slope_wall(k, Vector2(0.8, south), Vector2(half, south), 1.2, 0.95)
	_gate(k.at(Vector3(0, 0, south)), 1.9, 1.5)
	k.box(Vector3(0, 0, 1.3), Vector3(0.8, 0.09, 1.4), K.WOOD, RUST)
	# 內層：六角矮牆＋小方塔
	k.at(Vector3(0, 0, -0.35))
	var inner := _octagon(1.95, 1.75, 0.6)
	for i in 8:
		if i != 7:
			_slope_wall(k, inner[i], inner[(i + 1) % 8], 1.65, 0.45)
	for s: float in [-1.0, 1.0]:
		_block_tower(k, Vector2(s * 1.65, 1.5), 0.85, 2.1)
		_block_tower(k, Vector2(s * 1.7, -1.45), 0.8, 2.0)
	# 指揮堡：低矮厚重，平頂，加一圈金屬包邊
	k.box(Vector3(0, -0.5, -0.2), Vector3(2.3, 3.1, 2.1), K.STONE, BLACK_S, 0.9)
	k.box(Vector3(0, 2.35, -0.2), Vector3(2.2, 0.2, 2.0), K.SHEET, SILVER)
	k.box(Vector3(0, 2.55, -0.2), Vector3(1.9, 0.05, 1.7), K.PAVE, GROUND)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_block_tower(k, Vector2(sx * 0.98, -0.2 + sz * 0.88), 0.62, 2.8)
	k.box(Vector3(0.0, 2.55, -0.45), Vector3(0.9, 0.55, 0.8), K.STONE, BLACK_D)
	k.hip(Vector3(0.0, 3.1, -0.45), 0.95, 0.85, 0.35, K.SHEET, SILVER, 0.1)
	k.gate_hole(Vector3(0, 0.1, 0.88), 0.5, 0.8, BLACK_D.darkened(0.4))
	k.at()
	k.flag(Vector3(0.0, 3.3, -0.8), 1.2)
	k.flag(Vector3(-0.75, 1.8, south), 0.8)


static func village(k: SettlementKit) -> void:
	k.path([Vector2(-0.3, 5.4), Vector2(-0.3, 2.0), Vector2(0.2, -0.6), Vector2(-1.4, -1.6)], 0.6, GROUND)
	k.path([Vector2(-0.3, 1.8), Vector2(-3.2, 1.2)], 0.5, GROUND)
	# 岩山與礦坑口（東北角）
	for q in [[3.2, -3.9, 1.5, 2.1], [4.3, -2.6, 1.2, 1.5], [2.0, -4.5, 1.1, 1.4], [4.5, -4.0, 1.0, 1.7], [3.9, -1.4, 0.7, 0.8]]:
		k.heap(Vector2(q[0], q[1]), q[2], q[3], K.ROCK, Color(0.37, 0.36, 0.36), 5)
	k.block(Vector2(3.5, -3.2), 2.2)
	k.at(Vector3(2.6, 0, -2.45), -0.35)
	k.box(Vector3(0, -0.2, -0.3), Vector3(1.3, 1.35, 0.9), K.ROCK, Color(0.33, 0.32, 0.33))
	k.box(Vector3(0, 0, 0.17), Vector3(0.75, 0.85, 0.05), K.PLASTER, K.DARK)
	for x: float in [-0.45, 0.45]:
		k.box(Vector3(x, -0.1, 0.26), Vector3(0.14, 1.1, 0.16), K.WOOD, RUST)
	k.box(Vector3(0, 0.95, 0.26), Vector3(1.25, 0.16, 0.2), K.WOOD, RUST)
	# 礦車軌道：礦坑到熔爐
	k.at()
	var rail := [Vector2(2.7, -2.1), Vector2(2.7, -0.9), Vector2(1.8, 0.0), Vector2(0.4, -0.3)]
	for i in rail.size() - 1:
		_rail(k, rail[i], rail[i + 1])
	_cart(k.at(Vector3(2.7, 0, -1.3), PI * 0.5))
	_cart(k.at(Vector3(1.3, 0, -0.12), 0.2))
	# 熔爐工坊、倉庫、礦石堆、起重架
	_foundry(k.at(Vector3(-0.9, 0, -2.6)))
	k.block(Vector2(-0.9, -2.6), 1.9)
	_big_shed(k.at(Vector3(3.6, 0, 1.6), PI * 0.5), 2.0, 1.3, 0.8)
	k.block(Vector2(3.6, 1.1), 1.0)
	k.block(Vector2(3.6, 2.1), 1.0)
	k.at()
	k.heap(Vector2(1.9, 1.3), 0.6, 0.5, K.ROCK, Color(0.20, 0.20, 0.23), 6)
	k.heap(Vector2(1.1, 2.0), 0.45, 0.35, K.ROCK, Color(0.45, 0.31, 0.24), 5)
	k.block(Vector2(1.7, 1.5), 1.0)
	_crane(k.at(Vector3(2.0, 0, 3.6), -0.5))
	k.block(Vector2(2.0, 3.6), 0.8)
	for p in [Vector2(-0.3, 4.6), Vector2(-0.3, 3.6), Vector2(-0.3, 2.6), Vector2(-0.2, 1.6), Vector2(0.0, 0.5), Vector2(0.3, -0.5), Vector2(-1.5, 1.6), Vector2(1.6, -0.1), Vector2(2.7, -1.0)]:
		k.block(p, 0.45)
	# 礦工宿舍：一排排同方向
	k.at()
	k.scatter(11, Rect2(-4.4, -2.8, 6.0, 7.2), 0.68, func(p: Vector2): return p.length() < 4.7,
		func(p: Vector2, i: int): _house(k.at(Vector3(p.x, 0, p.y), 0.0 if i % 3 != 1 else PI * 0.5), i, 1.12))
	k.at()
	# 局部低石牆、瞭望塔
	k.wall(Vector2(-4.6, 4.3), Vector2(-1.2, 4.9), 0.42, 0.28, K.STONE, BLACK_S)
	k.wall(Vector2(-4.9, 0.6), Vector2(-4.6, 4.3), 0.42, 0.28, K.STONE, BLACK_S)
	_block_tower(k, Vector2(-4.7, -0.2), 0.95, 1.9)
	k.flag(Vector3(0.6, 0, 4.7), 0.8)
	k.flag(Vector3(1.6, 0, -1.7), 0.7)


# ---------------------------------------------------------------------------
## 切角方形，第 7 段是正南（留給正門）
static func _octagon(x: float, z: float, c: float) -> Array:
	return [Vector2(-x + c, z), Vector2(-x, z - c), Vector2(-x, -z + c), Vector2(-x + c, -z), Vector2(x - c, -z), Vector2(x, -z + c), Vector2(x, z - c), Vector2(x - c, z)]


static func _slope_wall(k: SettlementKit, a: Vector2, b: Vector2, h: float, thick: float) -> void:
	k.slope_wall(a, b, h, thick, thick * 0.2, K.STONE, BLACK_S)


## 平頂方塔：下寬上窄、頂上垛口、一圈銀色金屬包邊
static func _block_tower(k: SettlementKit, p: Vector2, w: float, h: float) -> void:
	k.square_tower(p, w, h, K.STONE, BLACK_S, ROOF, 0.0, 0.88)
	k.box(Vector3(p.x, h - 0.14, p.y), Vector3(w * 0.94, 0.12, w * 0.94), K.METAL, SILVER)


## 金屬包覆的門樓：兩座方墩夾窄門
static func _gate(k: SettlementKit, w: float, h: float) -> void:
	k.box(Vector3(0, -1.0, 0), Vector3(w * 0.6, h + 0.9, 1.2), K.STONE, BLACK_D)
	k.box(Vector3(0, h - 0.1, 0), Vector3(w * 0.6, 0.16, 1.3), K.SHEET, SILVER)
	for s: float in [-1.0, 1.0]:
		_block_tower(k, Vector2(s * w * 0.36, 0.1), w * 0.36, h + 0.3)
		k.banner(Vector3(s * w * 0.36, h * 0.35, 0.1 + w * 0.175), 0.24, 0.8, BANNER)
	k.gate_hole(Vector3(0, 0, 0.6), 0.62, 1.05, Color(0.30, 0.32, 0.35))
	for x: float in [-0.2, 0.0, 0.2]:
		k.box(Vector3(x, 0, 0.67), Vector3(0.05, 0.85, 0.03), K.METAL, SILVER.darkened(0.2))


## 大廠房：黑石牆、銀色金屬板屋頂、屋脊上一道氣窗
static func _big_shed(k: SettlementKit, w: float, d: float, h: float) -> void:
	k.box(Vector3(0, -0.4, 0), Vector3(w, h + 0.4, d), K.STONE, BLACK_S)
	k.gable(Vector3(0, h, 0), w + 0.1, d, d * 0.36, K.SHEET, SILVER, BLACK_S, 0.14)
	k.box(Vector3(0, h + d * 0.26, 0), Vector3(w * 0.7, d * 0.2, d * 0.28), K.STONE, BLACK_D)
	k.gable(Vector3(0, h + d * 0.46, 0), w * 0.74, d * 0.3, d * 0.12, K.SHEET, SILVER, BLACK_D, 0.08)
	var n := maxi(int(w / 0.55), 2)
	for i in n + 1:
		k.box(Vector3((float(i) / n - 0.5) * w, -0.3, d * 0.5 + 0.04), Vector3(0.12, h + 0.2, 0.14), K.STONE, BLACK_D)
	k.gate_hole(Vector3(0, 0, d * 0.5 + 0.03), 0.42, 0.7, K.DARK)


## 鑄造廠：兩根紅磚煙囪、開口的爐火、銀色斜頂
static func _foundry(k: SettlementKit) -> void:
	k.box(Vector3(0, -0.4, 0), Vector3(2.1, 1.5, 1.5), K.STONE, BLACK_S)
	k.gable(Vector3(0, 1.1, 0), 2.2, 1.5, 0.6, K.SHEET, SILVER, BLACK_S, 0.14)
	k.box(Vector3(-0.2, -0.2, 0.95), Vector3(1.3, 0.9, 0.6), K.STONE, BLACK_D)
	k.hip(Vector3(-0.2, 0.7, 0.95), 1.3, 0.6, 0.25, K.SHEET, SILVER.darkened(0.15), 0.1)
	k.gate_hole(Vector3(-0.2, 0.02, 1.26), 0.55, 0.62, FIRE)
	k.stack(Vector3(0.65, 0, -0.5), 0.36, 3.6, BRICK_C)
	k.stack(Vector3(1.25, 0, 0.2), 0.28, 2.7, BRICK_C)


## 石造宿舍：低矮長方、黑石板頂、銀色屋脊
static func _house(k: SettlementKit, i: int, s := 1.0) -> void:
	var w := k.rng.randf_range(1.05, 1.3) * s
	var d := 0.8 * s
	k.box(Vector3(0, -0.4, 0), Vector3(w, 1.05, d), K.STONE, BLACK_S if i % 2 == 0 else BLACK_D)
	k.gable(Vector3(0, 0.65, 0), w + 0.06, d, 0.42, K.SHEET if i % 4 == 0 else K.SLATE, SILVER.darkened(0.1) if i % 4 == 0 else ROOF, BLACK_S, 0.1)
	k.box(Vector3(0, 1.08, 0), Vector3(w + 0.2, 0.1, 0.12), K.METAL, SILVER)
	k.box(Vector3(w * 0.15, 0, d * 0.5), Vector3(0.22, 0.42, 0.05), K.METAL, Color(0.36, 0.33, 0.31))
	k.box(Vector3(-w * 0.25, 0.25, d * 0.5), Vector3(0.18, 0.15, 0.05), K.PLASTER, K.DARK)
	k.box(Vector3(w * 0.32, 0.6, -d * 0.2), Vector3(0.18, 0.8, 0.18), K.BRICK, BRICK_C)


static func _crane(k: SettlementKit) -> void:
	k.box(Vector3(0, -0.2, 0), Vector3(0.6, 0.35, 0.6), K.WOOD, RUST)
	k.box(Vector3(0, 0.1, 0), Vector3(0.12, 1.5, 0.12), K.WOOD, RUST)
	var keep := k._xf
	k._xf = keep * Transform3D(Basis(Vector3.BACK, 0.65), Vector3(0, 0.6, 0))
	k.box(Vector3(0.65, 0, 0), Vector3(1.5, 0.1, 0.1), K.WOOD, RUST)
	k._xf = keep
	k.box(Vector3(1.08, 0.55, 0), Vector3(0.03, 0.85, 0.03), K.PLASTER, K.DARK)
	k.box(Vector3(1.08, 0.35, 0), Vector3(0.24, 0.2, 0.24), K.ROCK, BLACK_S)


static func _rail(k: SettlementKit, a: Vector2, b: Vector2) -> void:
	k.local(Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5), -(b - a).angle(), func():
		var len := a.distance_to(b)
		k.box(Vector3(0, -0.3, 0), Vector3(len + 0.2, 0.34, 0.5), K.ROCK, GROUND)
		for i in int(len / 0.22):
			k.box(Vector3(-len * 0.5 + (i + 0.5) * 0.22, 0.03, 0), Vector3(0.08, 0.04, 0.42), K.WOOD, RUST)
		for s: float in [-0.13, 0.13]:
			k.box(Vector3(0, 0.05, s), Vector3(len + 0.1, 0.06, 0.05), K.METAL, SILVER))


static func _cart(k: SettlementKit) -> void:
	k.box(Vector3(0, 0.12, 0), Vector3(0.42, 0.28, 0.32), K.METAL, Color(0.38, 0.33, 0.30), 1.2)
	k.heap(Vector2.ZERO, 0.16, 0.48, K.ROCK, Color(0.22, 0.22, 0.25), 1)
