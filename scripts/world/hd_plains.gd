class_name HdPlains
extends Node3D
## 新美術的平原場景（Leo 2026-12-22 選定：細像素、濃郁油畫配色、電影感光影）。
## 只換畫面：地形高度、岩石與樹的位置、碰撞全部沿用 BattleTerrain，所以戰鬥完全不受影響。
## 舊畫面的節點只是藏起來，show_look(false) 隨時切回去。

const TEX := "res://art/hd/plains/"
const TREE_CHUNK := 48.0             # 樹每幾公尺一塊，看不到的整塊不畫
const TREE_LOD := 75.0               # 這個距離以外的樹改用葉片較少的版本
const GRASS_AREA := 70.0

var terrain: BattleTerrain
var _old: Array[Node3D] = []         # 舊畫面的節點（岩石、樹）
var _ground: MeshInstance3D
var _ground_old: Material
var _ground_mat: ShaderMaterial
var _new: Array[Node3D] = []         # 掛在別的節點底下的新畫面（岩石）
var _grass: Array[ShaderMaterial] = []
var _motes: MultiMeshInstance3D
var _motes_mat: ShaderMaterial
var _rng := RandomNumberGenerator.new()


func setup(t: BattleTerrain) -> void:
	terrain = t
	name = "HdPlains"
	_rng.seed = 11                   # 自己的亂數，不動戰場的亂數
	_ground = t.ground_node
	_ground_old = _ground.material_override
	_ground_mat = _material("hd_ground", {"t_grass": "grass", "t_dirt": "dirt", "t_rock": "rock"})
	_build_rocks()
	_build_trees()
	_build_grass()
	_build_motes()


func show_look(on: bool) -> void:
	visible = on
	_ground.material_override = _ground_mat if on else _ground_old
	for n in _old:
		n.visible = not on
	for n in _new:
		n.visible = on


func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or not visible:
		return
	# 鋪草範圍的中心放在鏡頭前方
	var f := -cam.global_basis.z
	f.y = 0.0
	var c := cam.global_position + f.normalized() * GRASS_AREA * 0.36
	for m in _grass:
		m.set_shader_parameter("center", Vector2(c.x, c.z))
	_motes.visible = GameConfig.light_quality == GameConfig.LightQuality.CINEMA and GameConfig.postfx_enabled
	_motes_mat.set_shader_parameter("center", Vector3(c.x, terrain.get_height(c.x, c.z), c.z))


# ---------------------------------------------------------------------------
static func _texture(n: String) -> Texture2D:
	var img: Image = (load(TEX + n + ".png") as Texture2D).get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _material(shader: String, textures: Dictionary, occluder := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % shader)
	for k in textures:
		m.set_shader_parameter(k, _texture(textures[k]))
	if occluder:
		terrain.occluder_materials.append(m)
	return m


## 岩石：跟舊的方塊同樣的位置、大小與轉向，外形改成有稜角的石頭
func _build_rocks() -> void:
	var mat := _material("hd_solid", {"tex": "rock"}, true)
	for old: MeshInstance3D in terrain.rock_nodes:
		var s := (old.mesh as BoxMesh).size
		var mi := MeshInstance3D.new()
		mi.mesh = _rock_mesh(s)
		mi.material_override = mat
		old.get_parent().add_child(mi)
		_old.append(old)
		_new.append(mi)


func _rock_mesh(s: Vector3) -> Mesh:
	# 球面上取點、往方塊靠攏、再用雜訊推凹凸；每個面自己的法線，稜角才分明
	var noise := FastNoiseLite.new()
	noise.seed = _rng.randi()
	noise.frequency = 0.55
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 9
	var rings := 6
	var p := func(i: int, k: int) -> Vector3:
		var a := TAU * (k % seg) / seg
		var b := PI * i / rings
		var d := Vector3(sin(b) * sin(a), cos(b), sin(b) * cos(a))
		var m := maxf(absf(d.x), maxf(absf(d.y), absf(d.z)))
		d = d.lerp(d / m, 0.45)
		return d * s * 0.5 * (1.06 + 0.32 * noise.get_noise_3dv(d * 2.0 + Vector3(k % seg, i, 0) * 0.3))
	for i in rings:
		for k in seg:
			var q: Array[Vector3] = [p.call(i, k), p.call(i, k + 1), p.call(i + 1, k + 1), p.call(i + 1, k)]
			for tri in [[0, 1, 2], [0, 2, 3]]:
				var n := (q[tri[2]] - q[tri[0]]).cross(q[tri[1]] - q[tri[0]])
				if n.length_squared() < 1e-8:
					continue
				n = n.normalized()
				n = n if n.dot(q[tri[0]]) > 0.0 else -n
				for v: int in tri:
					var w := q[v]
					st.set_normal(n)
					st.set_color(Color.WHITE * (0.80 + 0.25 * clampf(w.y / s.y + 0.5, 0.0, 1.0)))
					# 貼圖從比較正對的那一面投影
					st.set_uv(Vector2(w.x, w.z) if absf(n.y) > 0.7 else (Vector2(w.z, -w.y) if absf(n.x) > absf(n.z) else Vector2(w.x, -w.y)))
					st.add_vertex(w)
	return st.commit()


## 樹：位置與大小沿用舊的佈景樹。三種樹形、近景與遠景各一個網格，分塊擺放
func _build_trees() -> void:
	_old.append(terrain.trees_node)
	var leaf := _material("hd_leaf", {"tex": "leaf"}, true)
	var wood := _material("hd_solid", {"tex": "wood"}, true)
	var near: Array[Mesh] = []
	var far: Array[Mesh] = []
	for k in 3:
		var sd := _rng.randi()
		near.append(_tree_mesh(sd, 11, 1.0, leaf, wood))
		far.append(_tree_mesh(sd, 4, 1.45, leaf, wood))
	var chunks := {}
	var mm_old := terrain.trees_node.multimesh
	for i in mm_old.instance_count:
		var xf := mm_old.get_instance_transform(i)
		var key := [floori(xf.origin.x / TREE_CHUNK), floori(xf.origin.z / TREE_CHUNK), _rng.randi() % 3]
		if not chunks.has(key):
			chunks[key] = []
		chunks[key].append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * xf.basis.get_scale().x), xf.origin))
	for key: Array in chunks:
		var list: Array = chunks[key]
		var mid := Vector3.ZERO
		for xf: Transform3D in list:
			mid += xf.origin / list.size()
		for lod in 2:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (near if lod == 0 else far)[key[2]]
			mm.instance_count = list.size()
			var box := AABB(Vector3.ZERO, Vector3.ZERO)
			for i in list.size():
				var xf: Transform3D = list[i]
				xf.origin -= mid
				mm.set_instance_transform(i, xf)
				box = box.expand(xf.origin)
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.position = mid
			mi.custom_aabb = box.grow(8.0)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if lod == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if lod == 0:
				mi.visibility_range_end = TREE_LOD
			else:
				mi.visibility_range_begin = TREE_LOD
			add_child(mi)


## 一棵樹：樹幹＋七團樹冠，每團 per 張葉子貼片；size = 貼片放大倍率（葉片少的遠景版放大補滿）
static func _tree_mesh(sd: int, per: int, size: float, leaf: Material, wood: Material) -> Mesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 8
	for k in seg:
		var q: Array = []
		for e in [[k, 1.0], [k + 1, 1.0], [k + 1, 0.0], [k, 0.0]]:
			var a: float = TAU * e[0] / seg
			var r := lerpf(0.36, 0.20, e[1])
			q.append([Vector3(sin(a) * r, 2.7 * e[1], cos(a) * r), Vector3(sin(a), 0.0, cos(a)), Vector2(-2.7 * e[1], 0.28 * e[0])])
		for v: int in [0, 1, 2, 0, 2, 3]:
			st.set_normal(q[v][1])
			st.set_uv(q[v][2])
			st.set_color(Color.WHITE)
			st.add_vertex(q[v][0])
	st.set_material(wood)
	var mesh := st.commit()
	st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crown := Vector3(0, 3.2, 0)
	var warm := rng.randf()
	var tone := Color.WHITE.lerp(Color(1.30, 1.02, 0.70), warm if warm > 0.55 else warm * 0.3)
	for c in 7:
		var a := TAU * c / 5.0 + warm * 6.0
		var cc := Vector3(sin(a) * 1.05, 2.75 + 0.45 * (c % 2), cos(a) * 1.05) if c < 5 else Vector3(0.25 * (c - 5), 3.75 + 0.85 * (c - 5), 0)
		for i in per:
			var v := Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized() * rng.randf_range(0.55, 1.0)
			v.y *= 0.9
			var h := 0.75 * rng.randf_range(0.70, 1.0) * size
			var col := tone * (0.82 + 0.10 * v.y + rng.randf() * 0.14)
			var o := cc + v * 1.05
			st.set_normal((o - crown.lerp(cc, 0.45) + Vector3(0, 0.25, 0)).normalized())
			st.set_color(Color(col.r, col.g, col.b))
			for u: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
				st.set_uv(u)
				st.set_uv2(Vector2(u.x * 2.0 - 1.0, 1.0 - u.y * 2.0) * h)
				st.add_vertex(o)
	st.set_material(leaf)
	return st.commit(mesh)


func _scatter(n: int, area: float, mesh: Mesh, y0: float, y1: float, s0: float, s1: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * _rng.randf_range(s0, s1)),
			Vector3(_rng.randf() * area, _rng.randf_range(y0, y1), _rng.randf() * area)))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 150, 800))
	add_child(mi)
	return mi


func _build_grass() -> void:
	var hm := ImageTexture.create_from_image(Image.create_from_data(terrain.samples, terrain.samples, false, Image.FORMAT_RF, terrain.heights.to_byte_array()))
	for kind in [["tuft", 9000], ["flower", 1000]]:
		var m := _material("hd_grass", {"tex": kind[0]})
		m.set_shader_parameter("heights", hm)
		m.set_shader_parameter("half_m", terrain.half_extent())
		m.set_shader_parameter("cell_m", terrain.cell)
		m.set_shader_parameter("area", GRASS_AREA)
		_grass.append(m)
		var q := QuadMesh.new()
		q.size = Vector2(0.75, 0.75)
		q.center_offset = Vector3(0, 0.375, 0)
		q.material = m
		_scatter(kind[1], GRASS_AREA, q, 0.0, 0.0, 0.75, 1.15)


func _build_motes() -> void:
	_motes_mat = ShaderMaterial.new()
	_motes_mat.shader = load("res://shaders/hd_motes.gdshader")
	var q := QuadMesh.new()
	q.material = _motes_mat
	_motes = _scatter(170, 34.0, q, 0.3, 6.0, 1.0, 1.0)


# ---------------------------------------------------------------------------
# 光影（傍晚前的斜陽：介於樣張的午後與黃昏之間，草地顏色自然、影子又夠長）
# ---------------------------------------------------------------------------
const FOG := Color(0.84, 0.77, 0.72)
const SUN := Color(1.0, 0.86, 0.66)
const AMBIENT := Color(0.63, 0.70, 0.95)


## 依光影畫質設定燈光、色調、霧與後製；postfx = 後製特效開關
static func apply_light(env: Environment, sun: DirectionalLight3D, quality: int, postfx: bool) -> void:
	var lit := quality != GameConfig.LightQuality.SIMPLE
	var film := quality == GameConfig.LightQuality.CINEMA
	var sky := env.sky.sky_material as ShaderMaterial
	sky.set_shader_parameter("sky_top", Color(0.34, 0.47, 0.72))
	sky.set_shader_parameter("sky_horizon", Color(0.92, 0.82, 0.70))
	sky.set_shader_parameter("ground_color", Color(0.62, 0.50, 0.42))
	sky.set_shader_parameter("cloud_color", Color(1.0, 0.95, 0.85))
	sky.set_shader_parameter("cloud_shade", Color(0.74, 0.68, 0.74))
	# 開場時鏡頭朝 +X，太陽在左後方低處：受光面朝鏡頭，影子往右前方拉長
	sun.rotation_degrees = Vector3(-34.0, 128.0, 0.0)
	sun.light_color = SUN if lit else SUN.lerp(Color.WHITE, 0.55)
	sun.light_energy = 2.05 * (1.0 if lit else 0.62) * (1.12 if film else 1.0)
	sun.light_angular_distance = 0.0
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.0
	sun.shadow_blur = 0.6
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 90.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.ambient_light_color = AMBIENT if lit else AMBIENT.lerp(Color(0.85, 0.85, 0.85), 0.6)
	env.ambient_light_energy = 0.60 * (1.0 if lit else 1.25) * (0.86 if film else 1.0)
	env.tonemap_mode = Environment.TONE_MAPPER_ACES if film else (Environment.TONE_MAPPER_FILMIC if lit else Environment.TONE_MAPPER_LINEAR)
	env.tonemap_exposure = 1.12 if film else (1.1 if lit else 1.0)
	env.tonemap_white = 4.0 if film else 2.2
	env.adjustment_enabled = lit
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.08
	env.fog_enabled = postfx
	env.fog_light_color = FOG
	env.fog_light_energy = 0.8
	env.fog_density = 0.0020 * (1.0 if lit else 0.5)
	env.fog_sky_affect = 0.15
	env.glow_enabled = postfx and lit
	env.glow_intensity = 0.9 if film else 0.45
	env.glow_bloom = 0.10 if film else 0.02
	env.glow_hdr_threshold = 0.95
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.ssao_enabled = postfx and film
	env.ssao_radius = 0.8
	env.ssao_intensity = 2.2
	env.volumetric_fog_enabled = postfx and film
	env.volumetric_fog_density = 0.0024
	env.volumetric_fog_albedo = FOG.lerp(Color.WHITE, 0.5)
	env.volumetric_fog_anisotropy = 0.55
	env.volumetric_fog_length = 80.0
	env.volumetric_fog_ambient_inject = 0.3
	env.volumetric_fog_sky_affect = 0.2


## 景深強度（0 = 不模糊）；距離由鏡頭自己算
static func dof_amount(quality: int) -> float:
	return [0.0, 0.05, 0.09][quality]
