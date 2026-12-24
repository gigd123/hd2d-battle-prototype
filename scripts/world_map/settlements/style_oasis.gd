extends RefCounted
## 赤日綠洲諸邦的據點：沙岩牆、圓塔、圓頂、平頂泥磚屋、布棚、椰棗樹與水池。
## city = 城鎮、castle = 部族寨、village = 營地

const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")
const P := preload("res://scripts/world_map/settlements/tribal_parts.gd")
const SAND := Color(0.80, 0.65, 0.45)
const SAND_D := Color(0.69, 0.54, 0.36)
const MUD := Color(0.77, 0.63, 0.45)
const LIME := Color(0.86, 0.79, 0.64)
const BRONZE := Color(0.72, 0.47, 0.17)
const GROUND := Color(0.66, 0.53, 0.35)
const CLOTH := [Color(0.62, 0.20, 0.14), Color(0.85, 0.78, 0.62), Color(0.76, 0.52, 0.18), Color(0.55, 0.26, 0.16)]


static func city(k: K) -> void:
	# 七邊形沙岩城牆；進門直通中央市集與水井，圓頂會堂在北邊
	var poly := [Vector2(-1.1, 5.1), Vector2(-4.9, 4.1), Vector2(-6.4, 0.2), Vector2(-4.4, -4.1), Vector2(0.0, -5.2), Vector2(4.4, -4.1), Vector2(6.4, 0.2), Vector2(4.9, 4.1), Vector2(1.1, 5.1)]
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PLASTER, GROUND)
	k.walls(poly, 1.35, 0.42, K.STONE, SAND, 8)
	for i in range(1, 8):
		_tower(k, poly[i], 0.58, 2.05)
	_gate(k, 5.1, 1.0)
	# 會堂：方座、八角鼓、大圓頂，前面拱廊
	k.at(Vector3(0, 0, -2.7))
	_hall(k, 1.0)
	k.block(Vector2(0, -2.7), 2.1)
	# 市集：水井與一圈攤棚
	k.at(Vector3(0, 0, 0.75))
	k.cylinder(Vector3(0, 0, 0), 1.75, 0.09, K.PAVE, Color(0.72, 0.61, 0.44), 1.0, 14)
	P.well(k, CLOTH[0])
	for i in 9:
		var a := PI * 0.5 + 0.42 + (TAU - 0.84) * i / 8.0
		k.at(Vector3(cos(a) * 1.6, 0, 0.75 + sin(a) * 1.5), -a + PI * 0.5)
		P.awning(k, 0.8, 0.52, 0.6, CLOTH[i % 4])
		k.box(Vector3(0, 0, 0), Vector3(0.6, 0.22, 0.28), K.WOOD, P.LOG.lightened(0.15))
	k.block(Vector2(0, 0.75), 2.15)
	for z in [3.1, 3.9, 4.7]:
		k.block(Vector2(0, z), 0.55)
	k.at()
	k.scatter(22, Rect2(-5.7, -4.3, 11.4, 8.4), 0.68,
		func(p: Vector2): return Geometry2D.is_point_in_polygon(p, PackedVector2Array(poly)) and Geometry2D.is_point_in_polygon(p * 1.16, PackedVector2Array(poly)),
		func(p: Vector2, i: int): _house(k.at(Vector3(p.x, 0, p.y), [0.0, PI * 0.5, -PI * 0.5][k.rng.randi() % 3] + k.rng.randf_range(-0.12, 0.12)), i))
	k.at()
	for p in [Vector2(-1.9, -0.9), Vector2(2.1, 2.6), Vector2(-2.2, 2.5), Vector2(3.0, -2.2), Vector2(-7.4, 2.2), Vector2(-6.9, 3.4), Vector2(7.3, 2.4), Vector2(3.0, 6.0), Vector2(6.4, -3.4)]:
		P.palm(k, p, k.rng.randf_range(1.35, 1.8))
	# 城外的商隊
	for c in [[-2.6, 6.0, 0.4], [-3.4, 6.3, 0.3], [-4.2, 6.1, 0.1]]:
		k.at(Vector3(c[0], 0, c[1]), c[2])
		P.horse(k, Color(0.70, 0.52, 0.32), 0.16)
	k.at()
	k.flag(Vector3(-0.95, 2.4, 5.0), 0.7)
	k.flag(Vector3(1.75, 1.5, -2.3), 0.9)


static func castle(k: K) -> void:
	# 岩台上的六角寨：四座金頂圓塔，中央大圓頂主堡
	var poly := [Vector2(-0.95, 3.5), Vector2(-3.7, 2.5), Vector2(-3.6, -2.1), Vector2(0, -3.5), Vector2(3.6, -2.1), Vector2(3.7, 2.5), Vector2(0.95, 3.5)]
	k.prism(Vector3(0, 0.05, 0), poly, 0.02, K.PLASTER, GROUND)
	k.walls(poly, 1.6, 0.46, K.STONE, SAND, 6, SAND_D)
	for i in [1, 2, 4, 5]:
		_tower(k, poly[i], 0.66, 2.5 if i in [1, 5] else 2.9, true)
	_tower(k, poly[3], 0.6, 2.4)
	_gate(k, 3.55, 1.12)
	# 牆腳的岩塊
	for i in 6:
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[i + 1]
		for t in 5:
			var p := a.lerp(b, (t + 0.5) / 5.0) * k.rng.randf_range(1.09, 1.16)
			k.at(Vector3(p.x, -1.2, p.y), k.rng.randf() * TAU)
			k.box(Vector3.ZERO, Vector3(k.rng.randf_range(0.6, 1.0), 1.2 + k.rng.randf_range(0.12, 0.42), k.rng.randf_range(0.5, 0.8)), K.PLASTER, SAND_D.darkened(k.rng.randf_range(0.05, 0.22)), 0.72)
	# 主堡
	k.at(Vector3(0, 0, -1.15))
	k.box(Vector3(0, 0, 0), Vector3(3.0, 1.7, 2.3), K.STONE, SAND)
	_parapet(k, 3.0, 2.3, 1.7)
	k.box(Vector3(0, 1.7, 0), Vector3(1.95, 0.9, 1.85), K.STONE, LIME)
	k.cylinder(Vector3(0, 2.6, 0), 0.92, 0.5, K.STONE, LIME, 1.0, 12)
	for i in 8:
		var d := Vector2.from_angle(TAU * (i + 0.5) / 8.0) * 0.9
		k.box(Vector3(d.x, 2.7, d.y), Vector3(0.14, 0.26, 0.14), K.PLASTER, K.DARK)
	P.dome(k, Vector3(0, 3.1, 0), 0.98, K.METAL, BRONZE, 1.0, true, 14)
	for x: float in [-1.36, 1.36]:              # 前面兩座細塔
		k.cylinder(Vector3(x, 0, 1.0), 0.24, 2.7, K.STONE, LIME, 0.94, 8)
		k.cylinder(Vector3(x, 2.7, 1.0), 0.3, 0.12, K.STONE, SAND, 1.0, 8)
		P.dome(k, Vector3(x, 2.82, 1.0), 0.25, K.METAL, BRONZE, 1.1, true, 8)
	k.box(Vector3(0, 0, 1.2), Vector3(1.15, 1.35, 0.3), K.STONE, LIME)
	k.gate_hole(Vector3(0, 0, 1.36), 0.62, 0.95, K.DARK, true)
	for x: float in [-0.95, 0.95]:
		k.box(Vector3(x, 0.75, 1.15), Vector3(0.18, 0.4, 0.05), K.PLASTER, K.DARK)
	# 東側馬廄、西側棚與井
	k.at(Vector3(2.75, 0, 0.75), -PI * 0.5)
	P.shed(k, 1.9, 0.7, 0.62, K.WOOD, Color(0.46, 0.27, 0.16))
	k.at(Vector3(-2.7, 0, 0.9), PI * 0.5)
	P.awning(k, 1.5, 0.75, 0.75, CLOTH[0])
	k.at(Vector3(-1.4, 0, 1.6))
	P.well(k, CLOTH[2])
	k.at(Vector3(1.4, 0, 1.5), 0.4)
	P.horse(k, P.HORSE[1])
	k.at(Vector3(0, 0, 4.6))
	k.box(Vector3(0, -0.5, 0), Vector3(0.95, 0.56, 1.5), K.PAVE, SAND_D)
	k.at()
	for p in [Vector2(-4.7, 1.0), Vector2(4.7, 0.4), Vector2(2.6, 4.5)]:
		P.palm(k, p, 1.5)
	k.flag(Vector3(0.75, 2.6, -0.6), 1.05)
	k.flag(Vector3(-1.0, 2.6, 3.5), 0.7)


static func village(k: K) -> void:
	# 綠洲水池居中，方帳、布棚圍著它，兩三間泥磚屋
	k.prism(Vector3(0, -0.2, 0), K.circle(1.0, 14).map(func(v): return Vector2(v.x * 4.6, v.y * 4.1)), 0.215, K.PLASTER, GROUND)
	var pool := K.circle(1.0, 11).map(func(v): return Vector2(v.x * 1.45, v.y * 0.95) * k.rng.randf_range(0.88, 1.1))
	k.prism(Vector3(0.1, -0.2, -0.3), pool.map(func(v): return v * 1.2), 0.24, K.LEAF, Color(0.36, 0.42, 0.20))
	k.prism(Vector3(0.1, -0.2, -0.3), pool, 0.26, K.WATER, Color(0.13, 0.38, 0.42))
	k.path([Vector2(0.4, 0.9), Vector2(0.8, 5.2)], 0.6, SAND_D)
	var tents := [[-1.5, -2.7, 0.2, 1.15, 0], [0.5, -3.0, -0.1, 1.3, 1], [3.1, -0.9, -1.2, 1.05, 3], [-1.0, 2.6, 2.6, 1.05, 1], [2.3, 2.5, -2.5, 1.0, 2]]
	for t in tents:
		k.at(Vector3(t[0], 0, t[1]), t[2] if t[1] < 1.0 else t[2] + PI)
		P.square_tent(k, t[3], t[3] * 0.86, 1.05, CLOTH[t[4]] if t[4] != 1 else LIME, CLOTH[0] if t[4] == 1 else LIME)
	k.at(Vector3(-3.2, 0, -0.9), 0.5)
	P.adobe(k, 1.3, 1.0, 0.9, MUD, 0.5)
	k.at(Vector3(-2.75, 0, 0.35), 0.5)
	P.awning(k, 1.0, 0.7, 0.72, CLOTH[0])
	k.at(Vector3(2.5, 0, -2.6), -0.4)
	P.adobe(k, 1.2, 1.0, 0.85, MUD)
	P.dome(k, Vector3(0, 0.85, 0), 0.42, K.PLASTER, LIME, 0.9)
	k.at(Vector3(3.5, 0, 1.0), -0.3)
	P.awning(k, 1.2, 0.8, 0.75, CLOTH[1])
	P.barrels(k, 5)
	k.at(Vector3(-3.0, 0, 2.1))
	P.pen(k, 0.95, 0.75, 3, func(_i): P.horse(k, Color(0.70, 0.52, 0.32), 0.16))
	k.at(Vector3(-1.75, 0, 0.75))
	P.well(k)
	k.at()
	for p in [Vector2(-1.4, -1.2), Vector2(1.7, -1.2), Vector2(1.8, 0.4), Vector2(-0.3, -1.6), Vector2(-4.2, -2.2), Vector2(4.4, -1.8), Vector2(4.2, 2.4), Vector2(-4.2, 0.8)]:
		P.palm(k, p, k.rng.randf_range(1.3, 1.75))
	k.flag(Vector3(1.4, 0, 4.2), 0.7)


# ---------------------------------------------------------------------------
## 圓塔：外擴的塔頂加垛口，gold = 上面再蓋金色圓頂
static func _tower(k: K, p: Vector2, r: float, h: float, gold := false) -> void:
	k.round_tower(p, r, h, SAND, SAND, 0.0)
	if gold:
		k.cylinder(Vector3(p.x, h + 0.2, p.y), r * 0.82, 0.42, K.STONE, LIME, 1.0, 10)
		P.dome(k, Vector3(p.x, h + 0.62, p.y), r * 0.86, K.METAL, BRONZE, 1.0, true, 10)


static func _parapet(k: K, w: float, d: float, y: float) -> void:
	for s: float in [-1.0, 1.0]:
		for i in 7:
			k.box(Vector3((i / 6.0 - 0.5) * (w - 0.14), y, s * (d * 0.5 - 0.07)), Vector3(0.2, 0.2, 0.14), K.STONE, SAND.lightened(0.06))
			k.box(Vector3(s * (w * 0.5 - 0.07), y, (i / 6.0 - 0.5) * (d - 0.14)), Vector3(0.14, 0.2, 0.2), K.STONE, SAND.lightened(0.06))


## 城門：高拱門框夾兩座方墩，掛直幅
static func _gate(k: K, z: float, s: float) -> void:
	k.at(Vector3(0, 0, z))
	k.box(Vector3(0, -1.2, 0), Vector3(1.4 * s, 1.2 + 1.95 * s, 0.85), K.STONE, SAND)
	k.box(Vector3(0, 0, 0.42), Vector3(1.0 * s, 1.6 * s, 0.1), K.STONE, LIME)
	k.gate_hole(Vector3(0, 0, 0.48), 0.7 * s, 1.15 * s, Color(0.17, 0.11, 0.08), true)
	for x: float in [-1.0, 1.0]:
		k.at(Vector3(0, 0, z))
		k.square_tower(Vector2(x * s, 0.08), 0.8, 2.3 * s, K.STONE, SAND, SAND, 0.0, 0.94)
		k.banner(Vector3(x * s, 0.75, 0.51), 0.26, 1.0, CLOTH[0])
	k.at()


## 圓頂會堂
static func _hall(k: K, s: float) -> void:
	k.box(Vector3(0, 0, 0), Vector3(3.1, 1.25, 2.0) * s, K.STONE, LIME)
	_parapet(k, 3.1 * s, 2.0 * s, 1.25 * s)
	k.box(Vector3(0, 1.25, 0) * s, Vector3(1.6, 0.45, 1.6) * s, K.STONE, LIME)
	P.dome(k, Vector3(0, 1.7, 0) * s, 0.84 * s, K.PLASTER, Color(0.88, 0.82, 0.68), 1.0, true, 14)
	for x: float in [-1.15, 1.15]:
		P.dome(k, Vector3(x, 1.25, 0) * s, 0.36 * s, K.PLASTER, Color(0.88, 0.82, 0.68), 1.0, true, 9)
	for i in 5:
		k.gate_hole(Vector3((i - 2) * 0.58, 0, 1.0) * s, 0.36 * s, 0.78 * s, K.DARK, true)
	k.at(k._xf * (Vector3(1.75, 0, 0.7) * s))
	k.cylinder(Vector3.ZERO, 0.2 * s, 2.9 * s, K.STONE, LIME, 0.85, 8)
	k.cylinder(Vector3(0, 2.6, 0) * s, 0.29 * s, 0.12, K.STONE, SAND, 1.0, 8)
	P.dome(k, Vector3(0, 2.9, 0) * s, 0.2 * s, K.METAL, BRONZE, 1.2, true, 8)


static func _house(k: K, i: int) -> void:
	var c: Color = [MUD, LIME, MUD.lightened(0.1), SAND][i % 4]
	var w := k.rng.randf_range(0.95, 1.2)
	P.adobe(k, w, 0.9, k.rng.randf_range(0.7, 1.0), c, 0.5 if i % 3 == 0 else 0.0)
	if i % 6 == 1:
		P.dome(k, Vector3(0, 0.8, 0), 0.4, K.PLASTER, LIME, 0.9, false, 10)
	elif i % 3 == 2:                             # 門前或屋頂的布棚
		var keep: Transform3D = k._xf
		k.at(keep * Vector3(0, 0, 0.62), keep.basis.get_euler().y)
		P.awning(k, 0.75, 0.42, 0.56, CLOTH[i % 4])
