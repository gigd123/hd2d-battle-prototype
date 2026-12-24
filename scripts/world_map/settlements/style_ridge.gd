extends RefCounted
## 裂海山嶺諸部的據點：建在岩台上、一層一層往北升高，石屋、石階、木棧橋、方瞭望塔。
## 屋頂一律灰褐（不用概念圖的藍，免得像 A 國）。
## city = 依山城鎮、castle = 懸崖堡寨、village = 岩壁營地

const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")
const P := preload("res://scripts/world_map/settlements/tribal_parts.gd")
const ROCK_C := Color(0.43, 0.42, 0.40)
const STONE_C := Color(0.46, 0.45, 0.42)
const STONE_D := Color(0.37, 0.36, 0.34)
const ROOF := Color(0.42, 0.35, 0.28)
const ROOF_G := Color(0.38, 0.37, 0.35)
const ROOF_D := Color(0.33, 0.26, 0.22)
const TIMBER := Color(0.38, 0.28, 0.19)
const PLUM := Color(0.36, 0.20, 0.28)
const EARTH := Color(0.47, 0.42, 0.32)
const MOSS := Color(0.38, 0.38, 0.23)
const HIDE := Color(0.60, 0.51, 0.38)


static func city(k: K) -> void:
	# 三層岩台：前面是城牆與下城，中層民房，上層議事石廳與瞭望塔，背後岩峰
	var low := [Vector2(-6.0, 1.2), Vector2(-5.2, 4.0), Vector2(-2.2, 5.2), Vector2(2.4, 5.2), Vector2(5.4, 3.8), Vector2(6.2, 0.6), Vector2(5.2, -3.4), Vector2(-5.4, -3.4)]
	var mid := [Vector2(-5.7, 0.7), Vector2(-3.0, 1.5), Vector2(0.2, 1.1), Vector2(3.0, 1.4), Vector2(5.6, 0.4), Vector2(5.0, -4.2), Vector2(-5.2, -4.2)]
	var top := [Vector2(-5.0, -1.7), Vector2(-2.0, -1.2), Vector2(1.6, -1.5), Vector2(4.4, -1.9), Vector2(4.2, -4.9), Vector2(-4.6, -5.0)]
	P.crag(k, low, 0.45, ROCK_C, K.PLASTER, EARTH, 0.55)
	P.crag(k, mid, 1.45, ROCK_C, K.PLASTER, EARTH.lerp(MOSS, 0.4), 0.3, 0.2)
	P.crag(k, top, 2.5, ROCK_C, K.PLASTER, EARTH.lerp(MOSS, 0.6), 0.3, 1.2)
	for q in [[-4.7, -4.6, 1.9, 5.4], [-2.6, -5.2, 1.6, 4.3], [-5.7, -2.5, 1.4, 3.5], [0.2, -5.6, 1.5, 3.4], [3.7, -5.0, 1.7, 3.9], [5.3, -3.4, 1.3, 2.7]]:
		P.peak(k, Vector2(q[0], q[1]), q[2], q[3], ROCK_C)
	# 城牆沿下城外緣
	var line := [Vector2(-5.7, 1.4), Vector2(-4.9, 3.7), Vector2(-2.0, 4.85), Vector2(-0.7, 4.95), Vector2(0.7, 4.95), Vector2(2.2, 4.85), Vector2(5.0, 3.5), Vector2(5.8, 0.9)]
	k.at(Vector3(0, 0.45, 0))
	for i in 7:
		if i != 3:
			k.wall(line[i], line[i + 1], 1.25, 0.4, K.STONE, STONE_C)
	for i in [0, 1, 2, 5, 6, 7]:
		k.square_tower(line[i], 0.95, 2.05, K.STONE, STONE_C, ROOF, 0.0, 0.93)
	_gate(k, Vector3(0, 0.45, 4.95), 1.0)
	k.at(Vector3(0, 0.02, 5.9))
	k.path([Vector2(0, -0.6), Vector2(0, 0.9)], 0.8, STONE_D)
	P.stairs(k, Vector3(0, 0, 0.2), Vector3(0, 0.45, -0.75), 0.85, STONE_C)
	k.at()
	P.stairs(k, Vector3(-0.6, 0.45, 2.5), Vector3(-0.6, 1.45, 1.0), 0.75, STONE_C)
	P.stairs(k, Vector3(1.5, 1.45, -0.2), Vector3(1.5, 2.5, -1.75), 0.75, STONE_C)
	# 上層：石廳、方瞭望塔
	k.at(Vector3(0.1, 2.5, -3.1))
	_big_hall(k)
	k.at(Vector3(-2.6, 2.5, -2.7))
	k.square_tower(Vector2.ZERO, 0.95, 2.6, K.STONE, STONE_C, ROOF_D, 1.0, 0.92)
	for h in [[2.9, -2.9, 0.15, 0], [-3.9, -2.4, -0.2, 1]]:
		_house(k.at(Vector3(h[0], 2.5, h[1]), h[2]), h[3])
	# 中層、下層民房；每層一排梯田菜圃
	var n := 2
	for h in [[-4.6, -0.5, 0.2], [-3.1, 0.3, -0.1], [-1.7, -0.4, 0.05], [0.4, -0.3, -0.05], [3.0, 0.2, 0.1], [4.4, -0.7, -0.25]]:
		_house(k.at(Vector3(h[0], 1.45, h[1]), h[2]), n)
		n += 1
	for h in [[-4.2, 2.6, 0.5], [-2.6, 2.7, 0.0], [-2.3, 3.9, 0.35], [1.0, 2.6, 0.05], [2.6, 2.5, -0.1], [2.1, 3.8, -0.2], [4.3, 2.2, -0.5]]:
		_house(k.at(Vector3(h[0], 0.45, h[1]), h[2]), n)
		n += 1
	# 木棧橋接東側兩層
	k.at(Vector3(4.9, 0, 0.9))
	for z in 7:
		k.box(Vector3(0, 0.62 + z * 0.14, 0.9 - z * 0.24), Vector3(0.62, 0.07, 0.22), K.WOOD, TIMBER.darkened(0.1 * (z % 2)))
	k.at()
	for p in [Vector2(-3.3, -1.0), Vector2(3.9, -1.2)]:
		k.local(Vector3(p.x, 1.45, p.y), 0.0, func(): k.bush(Vector2.ZERO, 0.22, 0.6, MOSS))
	k.flag(Vector3(0.95, 4.3, -3.1), 0.95)
	k.flag(Vector3(-1.0, 2.6, 4.95), 0.7)


static func castle(k: K) -> void:
	# 兩層：外牆圍著前院，主堡在北邊高岩台上，背靠岩峰；一條石階上去
	var base := [Vector2(-3.9, 0.4), Vector2(-3.4, 2.9), Vector2(-1.2, 3.9), Vector2(1.4, 3.9), Vector2(3.5, 2.9), Vector2(4.0, 0.2), Vector2(3.2, -2.8), Vector2(-3.2, -2.8)]
	P.crag(k, base, 0.5, ROCK_C, K.PLASTER, EARTH, 0.6)
	var up := [Vector2(-3.0, -0.1), Vector2(-0.4, 0.3), Vector2(2.6, 0.0), Vector2(3.1, -2.9), Vector2(-3.0, -3.1)]
	P.crag(k, up, 2.1, ROCK_C, K.PAVE, STONE_D, 0.25, 0.2)
	P.peak(k, Vector2(-2.0, -3.0), 1.65, 5.6, ROCK_C)
	P.peak(k, Vector2(-3.4, -1.8), 1.3, 3.7, ROCK_C)
	P.peak(k, Vector2(0.6, -3.7), 1.5, 4.0, ROCK_C)
	P.peak(k, Vector2(3.0, -3.0), 1.3, 3.1, ROCK_C)
	var line := [Vector2(-3.5, 0.5), Vector2(-3.05, 2.65), Vector2(-0.75, 3.55), Vector2(0.75, 3.55), Vector2(3.1, 2.65), Vector2(3.6, 0.3)]
	k.at(Vector3(0, 0.5, 0))
	for i in 5:
		if i != 2:
			k.wall(line[i], line[i + 1], 1.35, 0.42, K.STONE, STONE_C)
	k.square_tower(line[0], 1.05, 2.5, K.STONE, STONE_C, ROOF, 0.0, 0.93)
	k.square_tower(line[1], 1.0, 2.0, K.STONE, STONE_C, ROOF, 0.0, 0.93)
	k.round_tower(line[4], 0.62, 2.0, STONE_C, ROOF, 0.0)
	k.square_tower(line[5], 1.05, 2.5, K.STONE, STONE_C, ROOF, 0.0, 0.93)
	_gate(k, Vector3(0, 0.5, 3.55), 1.08)
	# 高台外緣的護牆
	k.at(Vector3(0, 2.1, 0))
	k.wall(Vector2(-2.75, -0.25), Vector2(-0.55, 0.08), 0.42, 0.24, K.STONE, STONE_C)
	k.wall(Vector2(0.6, 0.08), Vector2(2.4, -0.18), 0.42, 0.24, K.STONE, STONE_C)
	# 主堡：高石樓、人字頂、四角小望樓，兩側挑出的木閣
	k.at(Vector3(0.35, 2.1, -1.65))
	k.box(Vector3(0, -0.3, 0), Vector3(1.75, 2.9, 1.35), K.STONE, STONE_C, 0.95)
	k.gable(Vector3(0, 2.6, 0), 1.7, 1.3, 0.85, K.SLATE, ROOF_D, STONE_C, 0.1)
	for x: float in [-0.85, 0.85]:
		k.cylinder(Vector3(x, 1.85, 0.62), 0.2, 0.95, K.STONE, STONE_D, 1.0, 8)
		k.spire(Vector3(x, 2.8, 0.62), 0.27, 0.45, K.SLATE, ROOF_D, 8)
		k.box(Vector3(x * 1.18, 0.95, 0.1), Vector3(0.5, 0.62, 0.8), K.WOOD, TIMBER)
		k.hip(Vector3(x * 1.18, 1.57, 0.1), 0.5, 0.8, 0.32, K.SLATE, ROOF, 0.08)
	k.gate_hole(Vector3(0, 0, 0.67), 0.42, 0.75, K.DARK, true)
	for x: float in [-0.35, 0.0, 0.35]:
		k.box(Vector3(x, 1.75, 0.65), Vector3(0.12, 0.3, 0.05), K.PLASTER, K.DARK)
	k.banner(Vector3(0, 0.95, 0.67), 0.34, 0.75, PLUM)
	k.at(Vector3(2.35, 2.1, -1.3))
	k.round_tower(Vector2.ZERO, 0.5, 1.7, STONE_C, ROOF_D, 1.25)
	k.at()
	P.stairs(k, Vector3(0, 0.5, 2.1), Vector3(0, 2.1, 0.0), 0.8, STONE_C)
	k.at(Vector3(2.35, 0.5, 1.15), -PI * 0.42)
	P.shed(k, 1.6, 0.7, 0.66, K.WOOD, ROOF, TIMBER)
	_house(k.at(Vector3(-2.1, 0.5, 1.2), 0.35), 1)
	# 門前石橋
	k.at(Vector3(0, 0, 4.7))
	k.box(Vector3(0, 0.36, 0), Vector3(0.95, 0.16, 1.9), K.PAVE, STONE_D)
	for x: float in [-0.44, 0.44]:
		k.box(Vector3(x, 0.52, 0), Vector3(0.1, 0.2, 1.9), K.STONE, STONE_C)
	for z: float in [-0.1, 0.8]:
		k.box(Vector3(0, -1.2, z), Vector3(0.8, 1.6, 0.34), K.STONE, STONE_D)
	k.at()
	k.flag(Vector3(0.35, 5.3, -1.65), 1.0)
	k.flag(Vector3(-1.05, 2.75, 3.55), 0.7)


static func village(k: K) -> void:
	# 靠著岩壁搭的皮帳與石屋；高處一座木瞭望台，前面簡易木柵
	var low := [Vector2(-4.4, 0.2), Vector2(-3.9, 2.4), Vector2(-1.0, 3.2), Vector2(2.4, 3.1), Vector2(4.2, 1.8), Vector2(4.4, -0.6), Vector2(3.6, -3.0), Vector2(-3.8, -3.0)]
	P.crag(k, low, 0.3, ROCK_C, K.PLASTER, EARTH, 0.4, -0.6)
	var mid := [Vector2(-4.1, -0.5), Vector2(-1.6, 0.1), Vector2(1.2, -0.7), Vector2(4.0, -0.9), Vector2(3.5, -3.6), Vector2(-3.7, -3.6)]
	P.crag(k, mid, 1.1, ROCK_C, K.PLASTER, EARTH.lerp(MOSS, 0.45), 0.25, 0.1)
	var top := [Vector2(-4.0, -1.8), Vector2(-1.5, -1.5), Vector2(-0.9, -3.8), Vector2(-3.7, -4.1)]
	P.crag(k, top, 2.2, ROCK_C, K.PLASTER, EARTH.lerp(MOSS, 0.6), 0.25, 0.9)
	P.peak(k, Vector2(0.4, -3.8), 1.4, 3.1, ROCK_C)
	P.peak(k, Vector2(2.5, -3.7), 1.4, 2.4, ROCK_C)
	k.at(Vector3(-2.5, 2.2, -2.7))
	P.lookout(k, 0.85, 1.35, 0.0, TIMBER)
	k.at()
	P.stairs(k, Vector3(-0.7, 0.3, 1.2), Vector3(-0.7, 1.1, -0.1), 0.6, STONE_C)
	P.stairs(k, Vector3(-0.35, 1.1, -1.9), Vector3(-1.55, 2.2, -2.3), 0.5, STONE_C)
	_house(k.at(Vector3(0.9, 1.1, -1.7), 0.1), 0)
	_house(k.at(Vector3(2.8, 1.1, -1.8), -0.2), 1)
	k.at(Vector3(-2.7, 1.1, -0.9), 0.3)
	P.ridge_tent(k, 0.95, 1.05, 0.8, HIDE)
	var tents := [[-3.0, 1.1, 0.5, HIDE], [-2.2, 2.2, 0.15, HIDE.darkened(0.15)], [1.0, 0.7, -0.2, HIDE.lightened(0.08)], [2.3, 0.3, -0.35, HIDE.darkened(0.1)], [2.9, 1.6, -0.5, HIDE]]
	for t in tents:
		k.at(Vector3(t[0], 0.3, t[1]), t[2])
		P.ridge_tent(k, 1.05, 1.15, 0.85, t[3])
	k.at(Vector3(0.2, 0.3, 1.9))
	P.campfire(k, 0.85)
	k.at(Vector3(1.6, 0.3, 2.3), 0.2)
	P.awning(k, 0.9, 0.6, 0.65, PLUM.lerp(HIDE, 0.35))
	P.barrels(k, 5)
	k.at(Vector3(0, 0.3, 0))
	k.palisade(Vector2(-4.1, 0.6), Vector2(-3.6, 2.2), -0.6, 1.15, TIMBER)
	k.palisade(Vector2(-3.6, 2.2), Vector2(-1.0, 2.95), -0.6, 1.15, TIMBER)
	k.palisade(Vector2(0.3, 2.95), Vector2(2.3, 2.85), -0.6, 1.15, TIMBER)
	k.palisade(Vector2(2.3, 2.85), Vector2(3.95, 1.7), -0.6, 1.15, TIMBER)
	k.at()
	P.stairs(k, Vector3(-0.35, 0.0, 4.0), Vector3(-0.35, 0.3, 3.0), 0.8, STONE_C)
	k.path([Vector2(-0.35, 3.9), Vector2(-0.2, 5.0)], 0.65, EARTH)
	k.flag(Vector3(0.45, 0.2, 3.4), 0.7)
	k.flag(Vector3(-2.95, 3.55, -3.1), 0.55)


# ---------------------------------------------------------------------------
static func _gate(k: K, at3: Vector3, s: float) -> void:
	k.at(at3)
	k.box(Vector3(0, -1.0, 0), Vector3(1.3 * s, 1.0 + 1.6 * s, 0.75), K.STONE, STONE_C)
	k.gate_hole(Vector3(0, 0, 0.38), 0.68 * s, 1.0 * s, K.DARK, true)
	for x: float in [-1.0, 1.0]:
		k.square_tower(Vector2(x * s, 0.05), 0.85, 2.15 * s, K.STONE, STONE_C, ROOF, 0.0, 0.94)
		k.banner(Vector3(x * s, 0.7, 0.5), 0.26, 0.95, PLUM)


## 石屋：一樓石牆；i 單數加一層木板挑樓
static func _house(k: K, i: int) -> void:
	var w := k.rng.randf_range(1.05, 1.3)
	k.house(w, 0.85, 0.75 if i % 2 == 0 else 0.5, 0.0 if i % 2 == 0 else 0.5, K.STONE, STONE_C.lightened(0.04 * (i % 3)), K.TIMBER if i % 4 == 1 else K.WOOD, Color(0.62, 0.56, 0.45) if i % 4 == 1 else TIMBER,
		K.SLATE, [ROOF, ROOF_G, ROOF_D][i % 3], 0.6, i % 2 == 0)


## 議事石廳：階梯形山牆、兩翼
static func _big_hall(k: K) -> void:
	k.house(2.5, 1.35, 1.35, 0.0, K.STONE, STONE_C, 0, STONE_C, K.SLATE, ROOF_G, 0.95)
	for s: float in [-1.0, 1.0]:
		for i in 3:
			k.box(Vector3(s * 1.3, 1.1, 0), Vector3(0.18, 0.55 + i * 0.36, 1.35 - i * 0.42), K.STONE, STONE_D)
		k.box(Vector3(s * 0.75, 0.55, 0.68), Vector3(0.18, 0.42, 0.05), K.PLASTER, K.DARK)
	k.local(Vector3(0, 0, 0.75), PI * 0.5, func(): k.house(0.6, 0.8, 0.95, 0.0, K.STONE, STONE_C, 0, STONE_C, K.SLATE, ROOF, 0.5))
	k.gate_hole(Vector3(0, 0, 1.06), 0.36, 0.7, K.DARK, true)
