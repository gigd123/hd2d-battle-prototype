class_name WorldMapLand
extends RefCounted
## 烘焙地圖（五國世界地圖）的場景：地面、山、樹、長城、橋、地名。資料全部來自 WorldGrid，貼圖與零件跟 A、B 原型共用。
## 地圖比原型大十倍，所以地面與樹切成一塊一塊，看不到的不畫。

const CHUNK := 106                         # 地面一塊幾單位寬
const TREE_CHUNK := 106.0
const PLANT_TRIES := 0.1                   # 每平方單位試種幾棵
const TAKEN_CELL := 16.0
const CELL := WorldMapArt.CELL
const STEP := 6.0                          # 長城每段多長：順著地形起伏
const TOWER_EVERY := 3                     # 每幾段一座敵樓
const BRICK := Color(0.52, 0.45, 0.36)
const BRICK_D := Color(0.40, 0.36, 0.32)
const TILE := Color(0.25, 0.25, 0.28)
const STYLE_B := preload("res://scripts/world_map/settlements/style_b.gd")
const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")


static func build(root: Node3D) -> void:
	var g := WorldDefs.grid
	_ground(root, g)
	_plants(root, g)
	for w in g.info["walls"]:
		_long_wall(root, w)
	var k := SettlementKit.new(5)
	for b in g.info["bridges"]:
		_bridge(k, b)
	root.add_child(k.build())
	for p in g.info["places"]:
		_place(root, WorldGrid.vec(p["at"]), p["name"], 4.0)


static func _place(root: Node3D, at: Vector2, text: String, up: float) -> void:
	var l := WorldMapArt.label(text, 0.0, 30, Color(0.93, 0.88, 0.74))
	l.position = Vector3(at.x, up, at.y)
	root.add_child(l)


# ---------------------------------------------------------------------------
# 地面
# ---------------------------------------------------------------------------
static func _ground(root: Node3D, g: WorldGrid) -> void:
	var m := WorldMapArt.ground_material()
	var path := WorldGrid.DIR + g.id
	m.set_shader_parameter("splat", load(path + "_splat.png"))
	m.set_shader_parameter("splat2", load(path + "_splat2.png"))
	m.set_shader_parameter("border", load(path + "_border.png"))
	m.set_shader_parameter("extra", load(path + "_extra.png"))
	m.set_shader_parameter("t_snow", HdField.texture("field/snow"))
	m.set_shader_parameter("wide", true)
	m.set_shader_parameter("field_count", 0)
	for y in range(0, int(g.size.y), CHUNK):
		for x in range(0, int(g.size.x), CHUNK):
			var mi := MeshInstance3D.new()
			mi.mesh = _patch(g, x, y, mini(CHUNK, int(g.size.x) - x), mini(CHUNK, int(g.size.y) - y))
			mi.material_override = m
			root.add_child(mi)


## 一塊地面。法線由高度算，不由三角形算，塊與塊之間才沒有接縫
static func _patch(g: WorldGrid, x0: int, y0: int, w: int, h: int) -> ArrayMesh:
	var nx := int(w / CELL)
	var ny := int(h / CELL)
	var row := nx + 3                      # 四周多量一圈高度給法線用
	var hs := PackedFloat32Array()
	var org := Vector2(x0, y0) - g.size * 0.5
	for j in range(-1, ny + 2):
		for i in range(-1, nx + 2):
			hs.append(g.height(org + Vector2(i, j) * CELL))
	var vs := PackedVector3Array()
	var ns := PackedVector3Array()
	var ids := PackedInt32Array()
	for j in ny + 1:
		for i in nx + 1:
			var k := (j + 1) * row + i + 1
			vs.append(Vector3(org.x + i * CELL, hs[k], org.y + j * CELL))
			ns.append(Vector3(hs[k - 1] - hs[k + 1], CELL * 2.0, hs[k - row] - hs[k + row]).normalized())
			if i < nx and j < ny:
				var a := j * (nx + 1) + i
				ids.append_array([a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_NORMAL] = ns
	arr[Mesh.ARRAY_INDEX] = ids
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


# ---------------------------------------------------------------------------
# 樹與岩石（只有畫面；森林裡樹密，其他地方零星幾叢）
# ---------------------------------------------------------------------------
## 據點、門口、村莊不種樹的地方：格子 → [[中心, 半徑]…]。幾萬棵樹各跟一百多座據點比太慢，先分格
static func _taken() -> Dictionary:
	var out := {}
	for s in WorldDefs.settlements + WorldDefs.villages:
		for e in [[s["at"], float(SettlementModels.RADIUS[s["kind"]]) + 1.6], [WorldState.gate(s), 4.0]]:
			var a := Vector2i(((e[0] - Vector2(e[1], e[1])) / TAKEN_CELL).floor())
			var b := Vector2i(((e[0] + Vector2(e[1], e[1])) / TAKEN_CELL).floor())
			for y in range(a.y, b.y + 1):
				for x in range(a.x, b.x + 1):
					var c := Vector2i(x, y)
					if not out.has(c):
						out[c] = []
					out[c].append(e)
	return out


static func _plants(root: Node3D, g: WorldGrid) -> void:
	var kinds := WorldMapArt.tree_meshes()
	var wood := WorldMapArt._hd_solid("plains/wood")
	kinds.append(HdField._pine_mesh(33, true, WorldMapArt._leaf("field/needle_snow"), wood))
	var maker := HdField.new()
	kinds.append(maker._rock_mesh(Vector3(1.6, 1.1, 1.3)))
	maker.free()
	var stone := kinds.size() - 1
	var spots := {}                        # [塊, 種類] → 位置
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var half := g.size * 0.5
	var road := (load(WorldGrid.DIR + g.id + "_splat2.png") as Texture2D).get_image()
	var wet := (load(WorldGrid.DIR + g.id + "_splat.png") as Texture2D).get_image()
	var extra := (load(WorldGrid.DIR + g.id + "_extra.png") as Texture2D).get_image()
	var taken := _taken()
	for i in int(g.size.x * g.size.y * PLANT_TRIES):
		var p := Vector2(rng.randf_range(-half.x, half.x), rng.randf_range(-half.y, half.y))
		var roll := rng.randf()
		var kind := rng.randi() % 3
		var turn := rng.randf() * TAU
		var big := rng.randf_range(0.8, 1.2)
		var px := Vector2i(p + half)
		if g.on_bridge(p) or wet.get_pixelv(px).r * 16.0 < WorldDefs.RIVER_WATER + 1.6 or road.get_pixelv(px).r * 8.0 < 2.0:
			continue
		if taken.get(Vector2i((p / TAKEN_CELL).floor()), []).any(func(e): return p.distance_to(e[0]) < e[1]):
			continue
		var odd := extra.get_pixelv(px)          # R 多乾燥（> 0.5 沙漠）、G 冰湖、B 雪地的樹林
		if odd.g > 0.4:
			continue
		var t := g.type_at(p)
		var nation := g.nation_at(p)
		var clump := WorldMapArt._n(p.x * 0.35 + 300.0, p.y * 0.35)      # 樹一叢一叢長
		var keep := 0.05 + 0.55 * smoothstep(0.12, 0.4, clump)
		if nation == "":
			keep *= 0.25 * (1.0 - 2.0 * minf(odd.r, 0.4))      # 境外草原樹少，越乾越少
		if t == BattleTerrain.Type.SNOW or nation == "c":
			kind = 5
			if odd.b > 0.5:
				keep = 0.85
		elif t == BattleTerrain.Type.HILLS:
			kind = 3 + kind % 2
			keep = 0.4 if nation == "d" else 0.12      # D 國的丘陵也長滿樹
		elif t == BattleTerrain.Type.FOREST:
			keep = 0.85
			if big > 1.08:                 # 三成松樹
				kind = 3 + kind % 2
		if odd.r > 0.5:
			keep = 0.012
			kind %= 3                      # 沙漠沒有松樹
		if g.blocked(p):                   # 山上：山腳有樹，往上只有岩石
			keep = 0.22 if g.height(p) < 4.0 else 0.0
			if roll > 0.45:
				continue
		var xf := Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * big), Vector3(p.x, g.height(p), p.y))
		if roll < keep:
			xf = xf.scaled_local(Vector3.ONE * WorldMapArt.TREE)
		elif g.blocked(p) or (t == BattleTerrain.Type.HILLS and roll > 0.93):
			kind = stone
		else:
			continue
		var key := [Vector2i((p / TREE_CHUNK).floor()), kind]
		if not spots.has(key):
			spots[key] = []
		spots[key].append(xf)
	var rock := WorldMapArt._hd_solid("plains/rock")
	for key in spots:
		var mi := WorldMapArt._many(kinds[key[1]], spots[key])
		if key[1] == stone:
			mi.material_override = rock
		root.add_child(mi)


# ---------------------------------------------------------------------------
# 長城與橋
# ---------------------------------------------------------------------------
static func _long_wall(root: Node3D, w: Dictionary) -> void:
	var pts: Array = w["at"].map(WorldGrid.vec)
	var gates: Array = w["gates"].map(func(e): return WorldGrid.vec(e["at"]))
	var clear := func(p: Vector2) -> float: return gates.map(func(q): return p.distance_to(q)).min()
	var k := SettlementKit.new(3)
	var n := 0
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var cuts := maxi(roundi(a.distance_to(b) / STEP), 1)
		for c in cuts:
			var p := a.lerp(b, float(c) / cuts)
			var q := a.lerp(b, float(c + 1) / cuts)
			var mid := (p + q) * 0.5
			if clear.call(mid) > STEP * 0.5:
				# 頭尾重疊一點，轉角與高低差才沒有縫
				var over := (q - p).normalized() * 0.5
				k.at(Vector3(0, WorldDefs.grid.height(mid) - 0.3, 0))
				k.slope_wall(p - over, q + over, 2.6, 1.0, 0.45, K.BRICK, BRICK, BRICK_D)
			if n % TOWER_EVERY == 0 and clear.call(p) > 6.0:
				k.at(Vector3(0, WorldDefs.grid.height(p) - 0.3, 0))
				k.square_tower(p, 2.3, 3.7, K.BRICK, BRICK.lightened(0.05), TILE, 0.0, 0.84)
			n += 1
	for e in w["gates"]:
		_pass_gate(k, WorldGrid.vec(e["at"]), -deg_to_rad(float(e["turn"])))
		if e["show"]:
			_place(root, WorldGrid.vec(e["at"]), e["name"], 7.0)
	root.add_child(k.build())


## 關口：城門朝西（境外），兩邊用城牆接滿
static func _pass_gate(k: SettlementKit, gate: Vector2, turn: float) -> void:
	var y := WorldDefs.grid.height(gate) - 0.2
	STYLE_B._gate(k.at(Vector3(gate.x, y, gate.y), turn), 3.6, BRICK_D, TILE)
	k.at(Vector3(gate.x, y, gate.y), turn)
	for s: float in [-1.0, 1.0]:
		k.slope_wall(Vector2(s * 2.0, 0), Vector2(s * 5.0, 0), 2.7, 1.0, 0.45, K.BRICK, BRICK, BRICK_D)
		k.square_tower(Vector2(s * 4.6, 0), 2.6, 4.2, K.BRICK, BRICK.lightened(0.05), TILE, 0.0, 0.84)


## 橋面離水固定高度，兩端接岸。大河的橋寬、有石墩；支流的是小木橋
static func _bridge(k: SettlementKit, b: Dictionary) -> void:
	var at := WorldGrid.vec(b["at"])
	var length := float(b["len"])
	var big: bool = b["big"]
	var wide := 2.8 if big else 2.0
	var wood := Color(0.42, 0.33, 0.23)
	k.at(Vector3(at.x, 0, at.y), -deg_to_rad(float(b["turn"])))
	k.box(Vector3(0, 0.22, 0), Vector3(length, 0.24, wide), K.WOOD, wood.darkened(0.3))
	var n := int(length / 0.6)
	for i in n:
		var x := (i + 0.5) / n * length - length * 0.5
		k.box(Vector3(x, 0.46, 0), Vector3(0.5, 0.08, wide + 0.2), K.WOOD, wood.darkened(0.08 * (i % 3)))
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0, 1.0, s * wide * 0.5), Vector3(length, 0.12, 0.12), K.WOOD, wood.darkened(0.35))
		for i in int(length / 1.6) + 1:
			k.box(Vector3(i * 1.6 - length * 0.5 + 0.1, 0.5, s * wide * 0.5), Vector3(0.16, 0.7, 0.16), K.WOOD, wood.darkened(0.35))
	if big:
		for x in [-length * 0.22, length * 0.22]:
			k.box(Vector3(x, -1.6, 0), Vector3(0.9, 1.85, wide + 0.5), K.STONE, Color(0.50, 0.48, 0.45), 0.86)
