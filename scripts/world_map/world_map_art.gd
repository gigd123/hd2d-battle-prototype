class_name WorldMapArt
extends RefCounted
## 大地圖的場景：地面、道路、田地、樹、岩石、橋，用戰場同一批貼圖與樹形。據點模型見 SettlementModels，軍隊見 WorldMapParty。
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
	if WorldDefs.grid:
		return WorldDefs.grid.height(p)
	var h := 0.0
	for r in WorldDefs.REGIONS:
		if r["type"] != BattleTerrain.Type.HILLS:
			continue
		var k := 1.0 - p.distance_to(r["at"]) / float(r["r"])
		if k > 0.0:
			h = maxf(h, smoothstep(0.0, 0.7, k) * HILL_H * (0.75 + 0.6 * _n(p.x * 1.6, p.y * 1.6)))
	# 據點底下整平；城堡再墊高一點，邊坡會露出岩石
	for s in _sites():
		var d := p.distance_to(s[0]) - float(s[1])
		if d < 4.0:
			h = lerpf(s[2], h, smoothstep(0.0, 4.0, d))
	return h - 1.2 * (1.0 - smoothstep(WorldDefs.RIVER_WATER, WorldDefs.RIVER_WATER + 3.0, river_dist(p)))


## 要整平的地方：[中心, 半徑, 高度]
static var _flat: Array = []


static func _sites() -> Array:
	if _flat.is_empty() and not _measuring:
		_measuring = true
		var out: Array = []
		for s in WorldDefs.settlements:
			var up := 1.3 if s["kind"] == "castle" else 0.0
			out.append([s["at"], SettlementModels.RADIUS[s["kind"]] + 0.8, height(s["at"]) + up])
		for v in VILLAGES:
			out.append([v["at"], SettlementModels.RADIUS["village"], height(v["at"])])
		_flat = out
		_measuring = false
	return _flat


static var _measuring := false


## 軍隊站的高度：橋上站在橋面，其他地方就是地面
static func stand(p: Vector2) -> float:
	return WorldGrid.DECK_Y if WorldDefs.grid and WorldDefs.grid.on_bridge(p) else height(p)


static func at3(p: Vector2, up := 0.0) -> Vector3:
	return Vector3(p.x, stand(p) + up, p.y)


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
	[Vector2(-88, 22), Vector2(-77, 11), Vector2(-74, -6), Vector2(-60, -26), Vector2(-58, -34), Vector2(-50, -36)],
	[Vector2(-88, 22), Vector2(-77, 17), Vector2(-62, 10), Vector2(-32, 3), Vector2(-12, 7), Vector2(1, 6), Vector2(20, 5), Vector2(48, -1), Vector2(72, -3), Vector2(90, -4)],
	[Vector2(90, -4), Vector2(80, 12), Vector2(66, 32), Vector2(60, 44), Vector2(52, 44)],
]
const BRIDGE := Vector2(1, 6)
## 田地：[中心, 半長, 半寬, 轉幾度]
const FIELDS := [
	[Vector2(-100, 26), 5.0, 3.2, 8], [Vector2(-89, 28), 4.4, 3.4, 8], [Vector2(-99, 34), 4.6, 3.0, 8], [Vector2(-76, 24), 4.0, 3.0, -12], [Vector2(-104, 6), 3.4, 4.2, 4],
	[Vector2(78, -22), 4.4, 3.0, -8], [Vector2(80, -30), 4.8, 3.2, -8], [Vector2(104, -4), 4.6, 3.4, 6], [Vector2(102, 5), 4.4, 3.0, 6], [Vector2(92, 6), 3.6, 3.2, 6],
]
## 村莊（只有畫面）。名字與位置都是暫定，等 Leo 的世界地圖
const VILLAGES := [
	{"name": "磨坊村", "nation": "a", "at": Vector2(-65, 27)}, {"name": "白石村", "nation": "a", "at": Vector2(-90, -22)},
	{"name": "柳渠村", "nation": "b", "at": Vector2(67, 13)}, {"name": "稻香村", "nation": "b", "at": Vector2(98, 24)},
]
const PITCH := 52.0                        # 鏡頭俯角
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
	var w := int(WorldDefs.size.x)
	var h := int(WorldDefs.size.y)
	var buf := PackedByteArray()
	buf.resize(w * h * 4)
	var o := 0
	for y in h:
		for x in w:
			var p := Vector2(x + 0.5, y + 0.5) - WorldDefs.size * 0.5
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
	var nx := int(WorldDefs.size.x / CELL)
	var ny := int(WorldDefs.size.y / CELL)
	for j in ny + 1:
		for i in nx + 1:
			st.add_vertex(at3(Vector2(i, j) * CELL - WorldDefs.size * 0.5))
	for j in ny:
		for i in nx:
			var a := j * (nx + 1) + i
			for k in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
				st.add_index(k)
	st.generate_normals()
	var m := ground_material()
	m.set_shader_parameter("splat", splat())
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	return mi


## 地面材質，還沒給 splat（哪裡是河、林、丘、路）
static func ground_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/world_ground.gdshader")
	for t in [["t_grass", "plains/grass"], ["t_dirt", "plains/dirt"], ["t_rock", "plains/rock"], ["t_forest", "field/litter"], ["t_sand", "field/sand"]]:
		m.set_shader_parameter(t[0], HdField.texture(t[1]))
	m.set_shader_parameter("size", WorldDefs.size)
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
	return m


## 三種闊葉樹、兩種松樹
static func tree_meshes() -> Array[Mesh]:
	var wood := _hd_solid("plains/wood")
	var kinds: Array[Mesh] = []
	for k in 3:
		kinds.append(HdField._tree_mesh(20 + k, 6, 1.25, _leaf("plains/leaf"), wood, 1.0 + 0.12 * k))
	for k in 2:
		kinds.append(HdField._pine_mesh(30 + k, true, _leaf("field/needle"), wood))
	return kinds


## 樹（跟戰場同一套樹形）、丘陵上的岩石、過河的橋
static func scenery() -> Node3D:
	var root := Node3D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var kinds := tree_meshes()
	var spots: Array[Array] = [[], [], [], [], []]
	var stones: Array[Transform3D] = []
	var half := WorldDefs.size * 0.5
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
		if _sites().any(func(q): return p.distance_to(q[0]) < float(q[1]) + 0.8 or p.distance_to(q[0] + Vector2(0, q[1])) < 4.5):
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


static func _box(parent: Node3D, size: Vector3, at: Vector3, c: Color) -> void:
	var b := BoxMesh.new()
	b.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = b
	mi.position = at
	mi.material_override = _mat(c)
	parent.add_child(mi)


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
# 據點與標籤
# ---------------------------------------------------------------------------
## made = 做過的模型（自己清掉）：同一國同一種只蓋一次，其餘複製
static func settlement(s: Dictionary, made := {}) -> Node3D:
	var key: String = s["nation"] + s["kind"]
	if not made.has(key):
		made[key] = SettlementModels.make(s["nation"], s["kind"], s["nation"])
	var n: Node3D = made[key].duplicate()
	n.position = at3(s["at"])
	n.add_child(label(s["name"], SettlementModels.LABEL_Y[s["kind"]] / float(SettlementModels.SCALE[s["kind"]]), 30 if s["kind"] == "village" else 44, name_color(s["nation"])))
	return n


static func name_color(nation: String) -> Color:
	return (WorldDefs.NATION_COLOR[nation] as Color).lightened(0.55)


## 村莊目前只有畫面，不能進去
static func village(v: Dictionary) -> Node3D:
	var n := SettlementModels.make(v["nation"], "village", v["nation"])
	n.position = at3(v["at"])
	n.add_child(label(v["name"], SettlementModels.LABEL_Y["village"], 30, (WorldDefs.NATION_COLOR[v["nation"]] as Color).lightened(0.7)))
	return n


## 光影：跟戰場一樣的傍晚斜陽與復古色調（暗部深、亮部米黃、對比高、顏色收斂）
static func light(root: Node3D) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.05, 0.05)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.63, 0.70, 0.95)
	env.ambient_light_energy = 0.95
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 4.0
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 0.76
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
	g.colors = PackedColorArray([Color(0.015, 0.02, 0.03), Color(0.235, 0.225, 0.225), Color(0.61, 0.58, 0.51), Color(1.0, 0.95, 0.84)])
	var tex := GradientTexture1D.new()
	tex.gradient = g
	env.adjustment_color_correction = tex
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, -42, 0)
	sun.light_color = Color(1.0, 0.86, 0.66)
	sun.light_energy = 1.9
	sun.shadow_enabled = true
	sun.shadow_normal_bias = 1.0
	sun.directional_shadow_max_distance = 220.0
	root.add_child(sun)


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
