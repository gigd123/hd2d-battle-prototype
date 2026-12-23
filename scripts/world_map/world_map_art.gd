class_name WorldMapArt
extends RefCounted
## 大地圖的佔位美術，全部用程式產生：地面（一張像素貼圖＋起伏的網格）、樹、據點模型、軍隊旗子。
## 外觀跟 WorldDefs 的地形區域一致，所以看得出來腳下是哪種地形。

const PX := 3                              # 地面貼圖每單位幾格像素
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
	return h - 1.2 * (1.0 - smoothstep(WorldDefs.RIVER_WATER, WorldDefs.RIVER_WATER + 3.0, WorldDefs.river_dist(p)))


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
static func _ground_color(p: Vector2) -> Color:
	var n := _n(p.x * 3.0, p.y * 3.0)
	var fine := _n(p.x * 19.0 + 300.0, p.y * 19.0)
	var rd := WorldDefs.river_dist(p) + n * 1.2
	var c: Color
	if rd < WorldDefs.RIVER_WATER:
		c = Color(0.20, 0.38, 0.50) if rd < WorldDefs.RIVER_WATER - 0.9 else Color(0.32, 0.52, 0.58)
	elif rd < WorldDefs.RIVER_WATER + 1.4:
		c = Color(0.66, 0.58, 0.40)
	elif rd < WorldDefs.RIVER_VALLEY:
		c = Color(0.36, 0.50, 0.24)
	else:
		c = Color(0.46, 0.53, 0.25)
		for r in WorldDefs.REGIONS:
			var d: float = p.distance_to(r["at"]) + n * 2.5
			if d <= float(r["r"]):
				if r["type"] == BattleTerrain.Type.FOREST:
					c = Color(0.24, 0.36, 0.19)
				else:
					c = Color(0.55, 0.50, 0.32) if d > float(r["r"]) * 0.45 else Color(0.56, 0.53, 0.45)
				break
	# 分三階明暗，像素畫的筆觸
	return c * (1.0 + 0.09 * roundf(clampf(fine * 2.2 + n * 0.8, -1.0, 1.0)))


static func ground() -> MeshInstance3D:
	var w := int(WorldDefs.SIZE.x) * PX
	var h := int(WorldDefs.SIZE.y) * PX
	var buf := PackedByteArray()
	buf.resize(w * h * 3)
	var o := 0
	for y in h:
		for x in w:
			var c := _ground_color(Vector2((x + 0.5) / PX, (y + 0.5) / PX) - WorldDefs.SIZE * 0.5)
			buf[o] = int(clampf(c.r, 0.0, 1.0) * 255.0)
			buf[o + 1] = int(clampf(c.g, 0.0, 1.0) * 255.0)
			buf[o + 2] = int(clampf(c.b, 0.0, 1.0) * 255.0)
			o += 3
	var img := Image.create_from_data(w, h, false, Image.FORMAT_RGB8, buf)
	img.generate_mipmaps()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := int(WorldDefs.SIZE.x / CELL)
	var ny := int(WorldDefs.SIZE.y / CELL)
	for j in ny + 1:
		for i in nx + 1:
			st.set_uv(Vector2(float(i) / nx, float(j) / ny))
			st.add_vertex(at3(Vector2(i, j) * CELL - WorldDefs.SIZE * 0.5))
	for j in ny:
		for i in nx:
			var a := j * (nx + 1) + i
			for k in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
				st.add_index(k)
	st.generate_normals()
	var m := _mat(Color.WHITE)
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	return mi


## 樹：森林裡密、平原零星。據點旁邊留空
static func trees() -> MultiMeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var xf: Array[Transform3D] = []
	var half := WorldDefs.SIZE * 0.5
	for i in 5200:
		var p := Vector2(rng.randf_range(-half.x, half.x), rng.randf_range(-half.y, half.y))
		var t := WorldDefs.terrain_at(p)
		var keep := 0.85 if t == BattleTerrain.Type.FOREST else (0.0 if t == BattleTerrain.Type.RIVER else 0.05)
		var s := rng.randf_range(0.8, 1.35)
		if rng.randf() > keep:
			continue
		var clear := true
		for q in WorldDefs.SETTLEMENTS:
			clear = clear and p.distance_to(q["at"]) > 9.0
		if clear:
			xf.append(Transform3D(Basis.from_scale(Vector3(s, s, s)), at3(p)))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 1.0 - k * 0.22
		cone.height = 1.3
		cone.radial_segments = 6
		cone.rings = 0
		st.append_from(cone, 0, Transform3D(Basis(), Vector3(0, 1.0 + k * 0.7, 0)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = st.commit()
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
		mm.set_instance_color(i, Color(0.17, 0.30, 0.16).lerp(Color(0.33, 0.42, 0.18), rng.randf()))
	var m := _mat(Color.WHITE)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = m
	return mi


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
	var stone := Color(0.62, 0.59, 0.53)
	var team: Color = WorldDefs.NATION_COLOR[s["nation"]]
	var city: bool = s["kind"] == "city"
	var r := 4.4 if city else 2.7
	for k in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_box(n, Vector3(1.3, 3.0, 1.3), Vector3(k.x * r, 1.5, k.y * r), stone)
		_roof(n, 1.1, 1.1, Vector3(k.x * r, 3.0, k.y * r), team)
	for sgn in [-1.0, 1.0]:
		_box(n, Vector3(0.6, 1.8, r * 2.0), Vector3(sgn * r, 0.9, 0), stone.darkened(0.08))
	_box(n, Vector3(r * 2.0, 1.8, 0.6), Vector3(0, 0.9, -r), stone.darkened(0.08))
	for sgn in [-1.0, 1.0]:                      # 南面留城門
		_box(n, Vector3(r - 0.9, 1.8, 0.6), Vector3(sgn * (r * 0.5 + 0.45), 0.9, r), stone.darkened(0.04))
	_box(n, Vector3(1.8, 0.7, 0.8), Vector3(0, 2.0, r), stone)
	if city:
		for h in [Vector2(-2.3, -2.2), Vector2(0.2, -2.6), Vector2(2.5, -1.9), Vector2(-2.5, 0.6), Vector2(2.4, 1.0), Vector2(-1.9, 2.6), Vector2(2.0, 3.0)]:
			_box(n, Vector3(1.4, 1.1, 1.2), Vector3(h.x, 0.55, h.y), Color(0.80, 0.72, 0.56))
			_roof(n, 1.15, 0.8, Vector3(h.x, 1.1, h.y), Color(0.56, 0.30, 0.20))
		_box(n, Vector3(1.8, 3.6, 1.8), Vector3(0, 1.8, 0), stone.lightened(0.1))
		_roof(n, 1.5, 1.6, Vector3(0, 3.6, 0), team)
	else:
		_box(n, Vector3(2.4, 4.6, 2.4), Vector3(0, 2.3, -0.3), stone.lightened(0.1))
		_roof(n, 2.0, 1.6, Vector3(0, 4.6, -0.3), team)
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


## 一支軍隊：旗桿＋國旗色的旗面＋底座，標籤是名字與人數。玩家的底座是金色
static func party(p: Dictionary) -> Node3D:
	var n := Node3D.new()
	var me: bool = p["id"] == WorldDefs.PLAYER
	var team: Color = WorldDefs.NATION_COLOR[p["nation"]]
	var disc := CylinderMesh.new()
	disc.top_radius = 1.25
	disc.bottom_radius = 1.4
	disc.height = 0.3
	_add(n, disc, Vector3(0, 0.15, 0), Color(0.95, 0.78, 0.30) if me else team.darkened(0.35))
	var pole := CylinderMesh.new()
	pole.top_radius = 0.09
	pole.bottom_radius = 0.09
	pole.height = 4.2
	_add(n, pole, Vector3(0, 2.1, 0), Color(0.35, 0.25, 0.16))
	var flag := Node3D.new()
	flag.name = "Flag"
	flag.position = Vector3(0, 3.4, 0)
	_box(flag, Vector3(2.0, 1.3, 0.12), Vector3(1.05, 0, 0), team)
	_box(flag, Vector3(2.0, 0.22, 0.14), Vector3(1.05, 0.45, 0), Color(0.95, 0.90, 0.75))
	n.add_child(flag)
	n.add_child(label("", 5.2, 36, Color(1.0, 0.9, 0.55) if me else team.lightened(0.6)))
	return n
