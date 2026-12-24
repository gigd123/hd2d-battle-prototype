extends RefCounted
## 蒼原遊牧諸部的據點：白氈圓帳、大集會帳、木寨牆、馬欄與篷車。沒有石造建築。
## city = 草原集會地、castle = 部族寨、village = 營地

const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")
const P := preload("res://scripts/world_map/settlements/tribal_parts.gd")
const FELT := Color(0.83, 0.78, 0.67)
const FELT_D := Color(0.72, 0.65, 0.53)
const SKY := Color(0.27, 0.45, 0.56)          # 天青織帶
const RED := Color(0.55, 0.20, 0.14)
const OCHRE := Color(0.76, 0.58, 0.27)
const DIRT := Color(0.50, 0.41, 0.28)


static func city(k: K) -> void:
	# 踩出來的空地：中央大帳，外面兩圈氈帳都朝著它，再外面是牲畜與車隊
	k.prism(Vector3(0, -0.2, 0.2), _oval(4.0, 3.3, 14), 0.24, K.PLASTER, DIRT)
	k.path([Vector2(0, 2.4), Vector2(0.1, 6.4)], 0.9, DIRT)
	k.path([Vector2(-3.2, 0.6), Vector2(-6.2, 1.6)], 0.6, DIRT)
	k.path([Vector2(3.2, 0.6), Vector2(6.2, 1.2)], 0.6, DIRT)
	k.at(Vector3(0, 0, -0.9))
	P.great_tent(k, 1.75, FELT, SKY, RED)
	for x: float in [-1.0, 1.0]:                # 左右相連的側帳
		k.at(Vector3(x * 2.35, 0, -1.3), -x * 0.35)
		P.yurt(k, 0.88, FELT, SKY, RED)
	k.at(Vector3(0, 0, 2.2))
	P.campfire(k, 1.2)
	for x: float in [-1.0, 1.0]:                # 兵器架與長凳
		k.at(Vector3(x * 1.25, 0, 1.75), x * 0.5)
		_rack(k)
	var n := 0
	for ring in [[13, 4.35, 3.55, 0.62], [15, 5.75, 4.75, 0.54]]:
		for i in int(ring[0]):
			var a: float = PI * 0.5 + 0.36 + (TAU - 0.72) * (i + (0.5 if ring[0] == 15 else 0.0)) / (int(ring[0]) - (0 if ring[0] == 15 else 1))
			if ring[0] == 15 and i in [2, 3, 11, 12]:
				continue                          # 外圈留給馬欄、羊欄
			var p := Vector2(cos(a) * float(ring[1]), sin(a) * float(ring[2])) + Vector2(k.rng.randf_range(-0.12, 0.12), k.rng.randf_range(-0.12, 0.12))
			k.at(Vector3(p.x, 0, p.y), atan2(-p.x, -p.y) if p.y < 1.5 else k.rng.randf_range(-0.5, 0.5))
			n += 1
			P.yurt(k, float(ring[3]) * k.rng.randf_range(0.92, 1.08), [FELT, FELT, FELT_D, OCHRE.lerp(FELT, 0.35)][n % 4], [SKY, RED, SKY][n % 3])
	k.at(Vector3(-5.35, 0, 1.5))
	P.pen(k, 1.35, 1.0, 5, P.horses(k))
	k.at(Vector3(5.4, 0, 1.4))
	P.pen(k, 1.25, 0.95, 6, func(_i): P.sheep(k))
	for w in [[-3.4, 5.5, 0.3], [-4.9, 4.4, 0.9], [3.6, 5.4, -0.3], [5.0, 4.2, -0.9], [-6.6, -2.4, 1.7], [6.5, -2.6, 1.4], [1.8, 5.9, 0.1]]:
		k.at(Vector3(w[0], 0, w[1]), w[2])
		P.wagon(k)
	k.at(Vector3(0.05, 0, 5.6))
	_arch(k, 1.5, 1.5)
	k.at()
	for s: float in [-1.0, 1.0]:
		k.fence(Vector2(s * 0.9, 5.6), Vector2(s * 2.6, 5.3))
	k.flag(Vector3(0, 2.1, -0.9), 1.0)
	k.flag(Vector3(-0.95, 0, 5.7), 0.75)
	k.flag(Vector3(2.35, 1.0, -1.3), 0.6)


static func castle(k: K) -> void:
	# 環形寨牆、四座瞭望台；大首領的帳在北邊土台上
	var poly: Array = []
	for i in 12:
		var a := PI * 0.5 + 0.24 + (TAU - 0.48) * i / 11.0
		poly.append(Vector2(cos(a) * 4.0, sin(a) * 3.8))
	k.prism(Vector3(0, -0.4, 0), poly, 0.44, K.PLASTER, DIRT.lerp(Color(0.38, 0.38, 0.20), 0.35))
	k.path([Vector2(0, 0.6), Vector2(0, 5.0)], 0.8, DIRT)
	P.palisades(k, poly, 1.15, 11)
	k.at(Vector3(0, 0, 3.72))
	_arch(k, 1.75, 1.75)
	for s: float in [-1.0, 1.0]:
		k.at(Vector3(s * 1.5, 0, 3.15))
		P.lookout(k, 0.62, 1.9, 0.5)
		k.at(Vector3(s * 3.05, 0, -1.7))
		P.lookout(k, 0.62, 1.9, 0.5)
	k.at()
	P.crag(k, _oval(2.35, 1.6, 10).map(func(v): return v + Vector2(0, -1.45)), 0.62, Color(0.46, 0.42, 0.32), K.PLASTER, Color(0.45, 0.43, 0.24), 0.3, -0.4)
	P.stairs(k, Vector3(0, 0.03, 0.75), Vector3(0, 0.62, 0.05), 0.8, Color(0.52, 0.40, 0.26))
	k.at(Vector3(0, 0.62, -1.75))
	P.great_tent(k, 1.3, FELT, SKY, RED)
	for s: float in [-1.0, 1.0]:
		k.at(Vector3(s * 1.72, 0.62, -1.5), -s * 0.3)
		P.yurt(k, 0.55, FELT, SKY, RED)
	for y in [[-2.75, 0.55, 1.0], [2.75, 0.55, -1.0], [-2.1, 2.05, 0.8], [2.1, 2.05, -0.8]]:
		k.at(Vector3(y[0], 0, y[1]), y[2])
		P.yurt(k, 0.62, FELT if absf(y[0]) > 2.5 else FELT_D, SKY if y[0] < 0.0 else RED)
	k.at(Vector3(0, 0.03, 1.55))
	P.campfire(k, 0.9)
	for s: float in [-1.0, 1.0]:
		k.at(Vector3(s * 0.85, 0.02, 1.35), s * 0.4)
		_rack(k)
		k.at(Vector3(s * 1.6, 0.03, 0.95), s * 0.8)
		P.horse(k, P.HORSE[int(s) + 1])
	k.at(Vector3(-3.4, 0, 4.1), 0.5)
	P.wagon(k)
	k.at()
	k.flag(Vector3(0, 2.35, -1.75), 1.1)
	k.flag(Vector3(-1.72, 1.4, -1.5), 0.6)
	k.flag(Vector3(1.0, 0, 3.9), 0.7)


static func village(k: K) -> void:
	k.prism(Vector3(0, -0.2, 0), _oval(2.3, 1.8, 12), 0.23, K.PLASTER, DIRT)
	k.path([Vector2(0.3, 1.2), Vector2(1.0, 5.2)], 0.6, DIRT)
	k.at(Vector3(0.2, 0, 0.3))
	P.campfire(k, 1.1)
	var spots := [[-1.4, -2.6, FELT, SKY], [0.9, -2.9, OCHRE.lerp(FELT, 0.3), RED], [2.9, -1.9, FELT, SKY], [2.75, 0.4, FELT, RED],
		[-3.2, -1.1, OCHRE.lerp(FELT, 0.3), RED], [-1.75, 1.4, FELT_D, SKY], [-0.6, 3.2, FELT, RED], [2.4, 2.6, SKY.lerp(FELT, 0.35), RED]]
	for s in spots:
		k.at(Vector3(s[0], 0, s[1]), atan2(0.2 - s[0], 0.3 - s[1]) if s[1] < 1.0 else k.rng.randf_range(-0.4, 0.4))
		P.yurt(k, k.rng.randf_range(0.66, 0.78), s[2], s[3])
	k.at(Vector3(-3.7, 0, 1.9))
	P.pen(k, 1.15, 0.9, 4, P.horses(k))
	k.at(Vector3(4.2, 0, 1.6))
	P.pen(k, 0.9, 0.9, 5, func(_i): P.sheep(k))
	k.at(Vector3(4.2, 0, -0.6), -0.4)
	P.awning(k, 1.0, 0.7, 0.75, FELT_D)
	for w in [[-3.6, -2.9, 0.4], [-2.6, 3.9, -0.3], [4.3, -2.6, 1.2]]:
		k.at(Vector3(w[0], 0, w[1]), w[2])
		P.wagon(k)
	k.at(Vector3(-0.2, 0, -1.3))
	_rack(k)
	k.at()
	k.flag(Vector3(1.6, 0, 4.4), 0.7)


# ---------------------------------------------------------------------------
static func _oval(rx: float, rz: float, n: int) -> Array:
	return K.circle(1.0, n).map(func(v): return Vector2(v.x * rx, v.y * rz))


## 兵器架：兩腳一橫，靠著幾支長矛
static func _rack(k: K) -> void:
	for x: float in [-0.3, 0.3]:
		k.box(Vector3(x, 0, 0), Vector3(0.05, 0.36, 0.05), K.WOOD, P.LOG)
	k.box(Vector3(0, 0.32, 0), Vector3(0.72, 0.05, 0.05), K.WOOD, P.LOG)
	for i in 4:
		k.box(Vector3(i * 0.16 - 0.24, 0, 0.05), Vector3(0.035, 0.7, 0.035), K.WOOD, P.LOG.lightened(0.2))
		k.box(Vector3(i * 0.16 - 0.24, 0.7, 0.05), Vector3(0.05, 0.12, 0.03), K.METAL, Color(0.6, 0.6, 0.58), 0.2)


## 寨門：兩根高柱、橫樑、掛布
static func _arch(k: K, w: float, h: float) -> void:
	for x: float in [-0.5, 0.5]:
		k.cylinder(Vector3(x * w, -0.6, 0), 0.11, h + 0.75, K.WOOD, P.LOG, 0.9, 6)
	k.box(Vector3(0, h - 0.12, 0), Vector3(w + 0.5, 0.14, 0.14), K.WOOD, P.LOG)
	for i in 5:
		k.box(Vector3((i - 2) * w * 0.18, h - 0.42, 0), Vector3(w * 0.15, 0.32, 0.04), K.PLASTER, SKY if i % 2 == 0 else RED)
