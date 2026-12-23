class_name WorldMapArt
extends RefCounted
## 大地圖的場景：地面、道路、田地、樹、岩石、橋，用戰場同一批貼圖與樹形。據點模型還是佔位的方塊。軍隊見 WorldMapParty。
## 外觀跟 WorldDefs 的地形區域一致，所以看得出來腳下是哪種地形。

const CELL := 2.0                          # 地面網格每格幾單位
const HILL_H := 5.0

static var _noise: FastNoiseLite


static func _n(x: float, y: float) -> float:
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 7
		_noise.frequency = 0.09
	return _noise.get_noise_2d(x, y)


## 地面高度（只影響畫面，不影響移動）：丘陵隆起、河床凹下
static func height(p: Vector2) -> float:
	var h := 0.0
	for r in WorldDefs.REGIONS:
		if r["type"] != BattleTerrain.Type.HILLS:
			continue
		var k := 1.0 - p.distance_to(r["at"]) / float(r["r"])
		if k > 0.0:
			h = maxf(h, smoothstep(0.0, 0.7, k) * HILL_H * (0.75 + 0.6 * _n(p.x * 1.6, p.y * 1.6)))
	return h - 1.2 * (1.0 - smoothstep(WorldDefs.RIVER_WATER, WorldDefs.RIVER_WATER + 3.0, river_dist(p)))


static func at3(p: Vector2, up := 0.0) -> Vector3:
	return Vector3(p.x, height(p) + up, p.y)


static func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	return m


# ---------------------------------------------------------------------------
# 地面
# ---------------------------------------------------------------------------
## 道路（只有畫面，不影響速度）：城與堡之間，中間那條在 BRIDGE 過河
const ROADS := [
	[Vector2(-88, 17), Vector2(-74, -6), Vector2(-60, -26), Vector2(-50, -37)],
	[Vector2(-84, 16), Vector2(-62, 8), Vector2(-32, 3), Vector2(-12, 7), Vector2(1, 6), Vector2(20, 5), Vector2(48, -1), Vector2(72, -3), Vector2(90, -7)],
	[Vector2(88, -7), Vector2(78, 10), Vector2(64, 26), Vector2(54, 40)],
]
const BRIDGE := Vector2(1, 6)
## 田地：[中心, 半長, 半寬, 轉幾度]
const FIELDS := [
	[Vector2(-100, 26), 5.0, 3.2, 8], [Vector2(-89, 28), 4.4, 3.4, 8], [Vector2(-99, 34), 4.6, 3.0, 8], [Vector2(-76, 24), 4.0, 3.0, -12], [Vector2(-104, 6), 3.4, 4.2, 4],
	[Vector2(78, -22), 4.4, 3.0, -8], [Vector2(80, -30), 4.8, 3.2, -8], [Vector2(104, -4), 4.6, 3.4, 6], [Vector2(102, 5), 4.4, 3.0, 6], [Vector2(92, 6), 3.6, 3.2, 6],
]
const TREE := 0.72                         # 樹比戰場的小多少
const MOOD := Color(0.80, 0.70, 0.53)      # 草木往橄欖褐（跟戰場的復古光影同一個色調）


static var _river := PackedVector2Array()


## 畫面上的河：同樣的路線，轉角修圓（規則仍用 WorldDefs.river_dist，差不到兩單位）
static func river_dist(p: Vector2) -> float:
	if _river.is_empty():
		var r := WorldDefs.RIVER
		for k in r.size() - 1:
			for i in 6:
				_river.append(r[k].cubic_interpolate(r[k + 1], r[maxi(k - 1, 0)], r[mini(k + 2, r.size() - 1)], i / 6.0))
		_river.append(r[-1])
	var best := INF
	for k in _river.size() - 1:
		if best < absf(p.y - _river[k].y) - 6.0:
			continue                           # 這一段的南北距離就已經比較遠
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, _river[k], _river[k + 1])))
	return best


static func road_dist(p: Vector2) -> float:
	var best := INF
	for r in ROADS:
		for k in r.size() - 1:
			best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, r[k], r[k + 1])))
	return best


static func _in_field(p: Vector2, grow := 0.0) -> bool:
	for f in FIELDS:
		var d := (p - f[0] as Vector2).rotated(-deg_to_rad(f[3]))
		if absf(d.x) < f[1] + grow and absf(d.y) < f[2] + grow:
			return true
	return false


## 地面著色器查的圖，每單位 1 格：R 離河多遠（÷16）、G 森林與 B 丘陵（0.5 = 邊界，往裡面變大）、A 離路多遠（÷8）
static func splat() -> ImageTexture:
	var w := int(WorldDefs.SIZE.x)
	var h := int(WorldDefs.SIZE.y)
	var buf := PackedByteArray()
	buf.resize(w * h * 4)
	var o := 0
	for y in h:
		for x in w:
			var p := Vector2(x + 0.5, y + 0.5) - WorldDefs.SIZE * 0.5
			var inside := {BattleTerrain.Type.FOREST: -8.0, BattleTerrain.Type.HILLS: -8.0}
			for r in WorldDefs.REGIONS:
				inside[r["type"]] = maxf(inside[r["type"]], float(r["r"]) - p.distance_to(r["at"]))
			buf[o] = int(clampf(river_dist(p) / 16.0, 0.0, 1.0) * 255.0)
			buf[o + 1] = int(clampf(inside[BattleTerrain.Type.FOREST] / 16.0 + 0.5, 0.0, 1.0) * 255.0)
			buf[o + 2] = int(clampf(inside[BattleTerrain.Type.HILLS] / 16.0 + 0.5, 0.0, 1.0) * 255.0)
			buf[o + 3] = int(clampf(road_dist(p) / 8.0, 0.0, 1.0) * 255.0)
			o += 4
	return ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, buf))


static func ground() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := int(WorldDefs.SIZE.x / CELL)
	var ny := int(WorldDefs.SIZE.y / CELL)
	for j in ny + 1:
		for i in nx + 1:
			st.add_vertex(at3(Vector2(i, j) * CELL - WorldDefs.SIZE * 0.5))
	for j in ny:
		for i in nx:
			var a := j * (nx + 1) + i
			for k in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
				st.add_index(k)
	st.generate_normals()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/world_ground.gdshader")
	for t in [["t_grass", "plains/grass"], ["t_dirt", "plains/dirt"], ["t_rock", "plains/rock"], ["t_forest", "field/litter"], ["t_sand", "field/sand"]]:
		m.set_shader_parameter(t[0], HdField.texture(t[1]))
	m.set_shader_parameter("splat", splat())
	m.set_shader_parameter("size", WorldDefs.SIZE)
	m.set_shader_parameter("tint", MOOD)
	m.set_shader_parameter("dirt_tint", Color(0.74, 0.79, 0.80))
	m.set_shader_parameter("river_water", WorldDefs.RIVER_WATER)
	m.set_shader_parameter("river_valley", WorldDefs.RIVER_VALLEY)
	var boxes := PackedVector4Array()
	var turns := PackedFloat32Array()
	for f in FIELDS:
		boxes.append(Vector4(f[0].x, f[0].y, f[1], f[2]))
		turns.append(deg_to_rad(f[3]))
	m.set_shader_parameter("fields", boxes)
	m.set_shader_parameter("field_turn", turns)
	m.set_shader_parameter("field_count", FIELDS.size())
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	return mi


## 樹（跟戰場同一套樹形）、丘陵上的岩石、過河的橋
static func scenery() -> Node3D:
	var root := Node3D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var wood := _hd_solid("plains/wood")
	var kinds: Array[Mesh] = []
	for k in 3:
		kinds.append(HdField._tree_mesh(20 + k, 6, 1.25, _leaf("plains/leaf"), wood, 1.0 + 0.12 * k))
	for k in 2:
		kinds.append(HdField._pine_mesh(30 + k, true, _leaf("field/needle"), wood))
	var spots: Array[Array] = [[], [], [], [], []]
	var stones: Array[Transform3D] = []
	var half := WorldDefs.SIZE * 0.5
	for i in 5200:
		var p := Vector2(rng.randf_range(-half.x, half.x), rng.randf_range(-half.y, half.y))
		var t := WorldDefs.terrain_at(p)
		var keep: float = {BattleTerrain.Type.FOREST: 0.80, BattleTerrain.Type.HILLS: 0.09, BattleTerrain.Type.RIVER: 0.03}.get(t, 0.045)
		var roll := rng.randf()
		var kind := rng.randi() % 3
		if t == BattleTerrain.Type.HILLS or (t == BattleTerrain.Type.FOREST and rng.randf() < 0.3):
			kind = 3 + rng.randi() % 2
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.2)), at3(p))
		if river_dist(p) < WorldDefs.RIVER_WATER + 1.6 or road_dist(p) < 2.0 or _in_field(p, 0.8):
			continue
		if WorldDefs.SETTLEMENTS.any(func(q): return p.distance_to(q["at"]) < 9.0):
			continue
		if roll < keep:
			spots[kind].append(xf.scaled_local(Vector3.ONE * TREE))
		elif t == BattleTerrain.Type.HILLS and roll > 0.90:
			stones.append(xf)
	for k in kinds.size():
		root.add_child(_many(kinds[k], spots[k]))
	var maker := HdField.new()
	var rock := maker._rock_mesh(Vector3(1.6, 1.1, 1.3))
	maker.free()
	var rocks := _many(rock, stones)
	rocks.material_override = _hd_solid("plains/rock")
	root.add_child(rocks)
	root.add_child(_bridge())
	return root


static func _many(mesh: Mesh, xf: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	return mi


static func _hd_solid(tex: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/hd_solid.gdshader")
	m.set_shader_parameter("tex", HdField.texture(tex))
	return m


## 樹葉貼圖縮成 1/3：大地圖看得遠，原尺寸的像素比螢幕像素還小，會閃
static func _leaf(tex: String) -> ShaderMaterial:
	var img: Image = (load(HdField.TEX + tex + ".png") as Texture2D).get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(16, 16, Image.INTERPOLATE_NEAREST)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/hd_leaf.gdshader")
	m.set_shader_parameter("tex", ImageTexture.create_from_image(img))
	m.set_shader_parameter("tint", MOOD)
	return m


static func _bridge() -> Node3D:
	var wood := _mat(Color(0.25, 0.19, 0.13))
	var n := Node3D.new()
	n.position = Vector3(BRIDGE.x, 0.25, BRIDGE.y)
	n.rotation.y = 0.04
	for b in [[Vector3(8.4, 0.3, 2.0), Vector3.ZERO], [Vector3(8.4, 0.14, 0.16), Vector3(0, 0.75, 1.1)], [Vector3(8.4, 0.14, 0.16), Vector3(0, 0.75, -1.1)],
			[Vector3(0.4, 1.8, 2.2), Vector3(-1.6, -0.9, 0)], [Vector3(0.4, 1.8, 2.2), Vector3(1.6, -0.9, 0)]]:
		var box := BoxMesh.new()
		box.size = b[0]
		var mi := MeshInstance3D.new()
		mi.mesh = box
		mi.position = b[1]
		mi.material_override = wood
		n.add_child(mi)
	for k in 13:                                 # 橋板與欄杆柱
		var x := -3.9 + k * 0.65
		_box(n, Vector3(0.5, 0.1, 2.3), Vector3(x, 0.18, 0), Color(0.42, 0.33, 0.23).darkened(0.18 * (k % 3) * 0.5))
		if k % 3 == 0:
			for z in [-1.1, 1.1]:
				_box(n, Vector3(0.16, 0.8, 0.16), Vector3(x, 0.4, z), Color(0.25, 0.19, 0.13))
	return n


# ---------------------------------------------------------------------------
# 據點與旗子
# ---------------------------------------------------------------------------
static func _box(parent: Node3D, size: Vector3, at: Vector3, c: Color) -> void:
	var b := BoxMesh.new()
	b.size = size
	_add(parent, b, at, c)


static func _add(parent: Node3D, mesh: Mesh, at: Vector3, c: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = at
	mi.material_override = _mat(c)
	parent.add_child(mi)


static func _roof(parent: Node3D, w: float, h: float, at: Vector3, c: Color) -> void:
	var m := CylinderMesh.new()
	m.top_radius = 0.0
	m.bottom_radius = w
	m.height = h
	m.radial_segments = 4
	m.rings = 0
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position = at + Vector3(0, h * 0.5, 0)
	mi.rotation.y = PI * 0.25
	mi.material_override = _mat(c)
	parent.add_child(mi)


## 城：一圈城牆、四座塔、裡面有房子。堡：較小，中間一座高主樓。屋頂是國家顏色
static func settlement(s: Dictionary) -> Node3D:
	var n := Node3D.new()
	var stone := Color(0.47, 0.44, 0.39)
	var team: Color = WorldDefs.NATION_COLOR[s["nation"]]
	var roof := team.darkened(0.35)
	var city: bool = s["kind"] == "city"
	var r := 4.4 if city else 2.7
	for k in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_box(n, Vector3(1.3, 3.0, 1.3), Vector3(k.x * r, 1.5, k.y * r), stone)
		_roof(n, 1.1, 1.1, Vector3(k.x * r, 3.0, k.y * r), roof)
	for sgn in [-1.0, 1.0]:
		_box(n, Vector3(0.6, 1.8, r * 2.0), Vector3(sgn * r, 0.9, 0), stone.darkened(0.08))
	_box(n, Vector3(r * 2.0, 1.8, 0.6), Vector3(0, 0.9, -r), stone.darkened(0.08))
	for sgn in [-1.0, 1.0]:                      # 南面留城門
		_box(n, Vector3(r - 0.9, 1.8, 0.6), Vector3(sgn * (r * 0.5 + 0.45), 0.9, r), stone.darkened(0.04))
	_box(n, Vector3(1.8, 0.7, 0.8), Vector3(0, 2.0, r), stone)
	if city:
		for h in [Vector2(-2.3, -2.2), Vector2(0.2, -2.6), Vector2(2.5, -1.9), Vector2(-2.5, 0.6), Vector2(2.4, 1.0), Vector2(-1.9, 2.6), Vector2(2.0, 3.0)]:
			_box(n, Vector3(1.4, 1.1, 1.2), Vector3(h.x, 0.55, h.y), Color(0.58, 0.51, 0.39))
			_roof(n, 1.15, 0.8, Vector3(h.x, 1.1, h.y), Color(0.42, 0.24, 0.17))
		_box(n, Vector3(1.8, 3.6, 1.8), Vector3(0, 1.8, 0), stone.lightened(0.1))
		_roof(n, 1.5, 1.6, Vector3(0, 3.6, 0), roof)
	else:
		_box(n, Vector3(2.4, 4.6, 2.4), Vector3(0, 2.3, -0.3), stone.lightened(0.1))
		_roof(n, 2.0, 1.6, Vector3(0, 4.6, -0.3), roof)
	n.add_child(label(s["name"], 7.6, 44, team.lightened(0.55)))
	return n


static func label(text: String, y: float, size: int, c: Color) -> Label3D:
	var l := Label3D.new()
	l.name = "Label"
	l.text = text
	l.position = Vector3(0, y, 0)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.fixed_size = true
	l.pixel_size = 0.0006
	l.font_size = size
	l.outline_size = 14
	l.modulate = c
	l.no_depth_test = true
	return l
