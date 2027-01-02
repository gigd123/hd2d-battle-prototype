class_name HdField
extends Node3D
## 新美術的野戰場景（Leo 2026-12-22 選定：細像素、濃郁油畫配色、電影感光影）。五種場地共用這一套，差別都在 LOOKS。
## 只換畫面：地形高度、岩石與樹的位置、碰撞全部沿用 BattleTerrain，所以戰鬥完全不受影響。
## 舊畫面的節點只是藏起來，show_look(false) 隨時切回去。

const TEX := "res://art/hd/"
const TREE_CHUNK := 48.0             # 樹每幾公尺一塊，看不到的整塊不畫
const TREE_LOD := 75.0               # 這個距離以外的樹改用葉片較少的版本
const GRASS_AREA := 70.0

## 各場地的外觀，順序同 BattleTerrain.Type。沒寫的項目用平原（第一筆）的。
## grass／dirt／alt：地面主貼圖、裸土貼圖、第二種地面（alt_mode 1 = 林地依樹叢分布、2 = 雪地的草地露頭）
## tint：地面主貼圖的色調；steep：坡度（1 − 法線 y）超過多少露土、露岩
## trees：樹形與比重（round 闊葉、tall 高瘦闊葉、pine 針葉、snow_pine 積雪針葉）；leaf：葉子色調
## plants：[貼圖, 數量, 寬, 高, 只長在離水面多高以內（0 = 不限）, 色調（可省）]
## sun：[俯角, 水平角]；energy、ambient、exposure 是亮度；fog_d 霧濃度；shaft 是電影感的空氣光束濃度
const LOOKS := [
	{"grass": "plains/grass", "dirt": "plains/dirt", "alt": "plains/dirt", "alt_mode": 0, "tint": Color(1, 1, 1), "steep": Vector2(0.10, 0.22),
		"road": true, "cap": 0.0, "trees": {"round": 3}, "leaf": Color(1, 1, 1),
		"plants": [["plains/tuft", 9000, 0.75, 0.75, 0.0], ["plains/flower", 1000, 0.75, 0.75, 0.0]], "motes": "dust",
		# 上午的白天（Leo 2026-12-23：原本的斜陽像黃昏）：太陽較高、光接近白色，影子短一些但還看得出方向
		"sun": Vector2(-52, 128), "sun_c": Color(1.0, 0.96, 0.88), "energy": 1.95, "amb_c": Color(0.68, 0.76, 0.95), "ambient": 0.62, "exposure": 1.0,
		"fog": Color(0.78, 0.82, 0.86), "fog_d": 0.0018, "shaft": 0.0014,
		"sky": [Color(0.27, 0.46, 0.76), Color(0.78, 0.85, 0.90), Color(0.55, 0.52, 0.46), Color(1.0, 0.99, 0.96), Color(0.72, 0.76, 0.83)], "cloud": 0.45},
	# 丘陵：偏黃的高地草、比較多露岩，闊葉樹夾雜針葉樹
	{"tint": Color(1.05, 0.98, 0.84), "steep": Vector2(0.085, 0.17), "trees": {"round": 2, "pine": 2}, "leaf": Color(1.0, 0.96, 0.86),
		"plants": [["plains/tuft", 7000, 0.75, 0.75, 0.0], ["field/dry", 2200, 0.75, 0.75, 0.0], ["plains/flower", 700, 0.75, 0.75, 0.0]],
		"sky": [Color(0.32, 0.48, 0.76), Color(0.90, 0.82, 0.72), Color(0.58, 0.50, 0.42), Color(1.0, 0.95, 0.86), Color(0.70, 0.68, 0.76)]},
	# 森林：青苔與腐葉土，樹高葉密，霧裡有光束
	{"grass": "field/moss", "tint": Color(0.88, 0.86, 0.80), "alt": "field/litter", "alt_mode": 1, "trees": {"round": 1, "tall": 3}, "leaf": Color(0.76, 0.84, 0.80),
		"plants": [["field/fern", 4200, 0.85, 0.85, 0.0], ["plains/tuft", 3600, 0.75, 0.75, 0.0]],
		"sun": Vector2(-42, 128), "sun_c": Color(1.0, 0.88, 0.64), "energy": 1.95, "amb_c": Color(0.58, 0.72, 0.84), "ambient": 0.56,
		"fog": Color(0.62, 0.70, 0.60), "fog_d": 0.0034, "shaft": 0.0055,
		"sky": [Color(0.36, 0.50, 0.62), Color(0.80, 0.80, 0.64), Color(0.40, 0.44, 0.34), Color(1.0, 0.97, 0.86), Color(0.66, 0.70, 0.68)]},
	# 河谷：沙石河灘、蘆葦，水面見 hd_water
	{"alt": "field/sand", "road": false, "trees": {"round": 3, "tall": 1},
		"plants": [["plains/tuft", 7500, 0.75, 0.75, 0.0], ["plains/flower", 1300, 0.75, 0.75, 0.0], ["field/reed", 5000, 0.75, 1.5, 0.75]],
		"fog": Color(0.82, 0.78, 0.76), "fog_d": 0.0022, "shaft": 0.0022},
	# 雪地：低斜的冷陽光，影子偏藍；雪很亮，所以整體壓暗一點
	{"grass": "field/snow", "alt": "field/bed", "alt_mode": 2, "steep": Vector2(0.17, 0.21), "cap": 1.0, "trees": {"snow_pine": 1},
		"plants": [["field/dry", 1500, 0.75, 0.75, 0.0]], "motes": "snow",
		"sun": Vector2(-30, 128), "sun_c": Color(1.0, 0.90, 0.78), "energy": 1.45, "amb_c": Color(0.60, 0.72, 1.0), "ambient": 0.62, "exposure": 0.86,
		"fog": Color(0.80, 0.85, 0.93), "fog_d": 0.0036, "shaft": 0.0020,
		"sky": [Color(0.46, 0.57, 0.76), Color(0.88, 0.86, 0.86), Color(0.74, 0.78, 0.86), Color(0.98, 0.97, 0.96), Color(0.72, 0.77, 0.87)], "cloud": 0.6},
]

var terrain: BattleTerrain
var _old: Array[Node3D] = []         # 舊畫面的節點（岩石、樹）
var _ground: MeshInstance3D
var _ground_old: Material
var _ground_mat: ShaderMaterial
var _new: Array[Node3D] = []         # 掛在別的節點底下的新畫面（岩石）
var _grass: Array[ShaderMaterial] = []
var _look: Dictionary
var _heights: ImageTexture
var _water_old: Material
var _water_mat: ShaderMaterial
var _motes: MultiMeshInstance3D
var _motes_mat: ShaderMaterial
var _rng := RandomNumberGenerator.new()


## 攻城戰（平原地形）另外的設定：太陽在城外，城牆正面才受光
const SIEGE_LOOK := {"energy": 1.62, "ambient": 0.84, "amb_c": Color(0.74, 0.76, 0.92), "sun": Vector2(-38, -58), "fog_d": 0.0016, "shaft": 0.0012, "sun_c": Color(1.0, 0.88, 0.70)}


## 據點實景可以換掉其中幾項（格局檔的 look，TownScene 進出場時設定）；時段（黃昏、夜晚）仍然蓋過它
static var over := {}


static func look(type: int) -> Dictionary:
	var lk := over.merged((LOOKS[type] as Dictionary).merged(LOOKS[0]))
	if GameConfig.siege_walls():
		lk = SIEGE_LOOK.merged(lk)
	var tm: Dictionary = (TIMES[time_of_day] as Dictionary).duplicate()
	if GameConfig.siege_walls():
		tm.erase("sun")                  # 攻城戰的太陽要留在城外，城牆正面才受光
	return tm.merged(lk)


## 時段（只改光影，2026-12-23）：retro_exp = 復古光影在這個時段補多少亮度（本來就暗，再壓會看不見人）、sat = 飽和度。
## 蓋過場地自己的太陽、環境光、霧、天空。day = 照場地原本的。目前只有開發用 --time=dusk／night 會切
static var time_of_day := "day"
const TIMES := {
	"day": {},
	"dusk": {"sun": Vector2(-24, 128), "sun_c": Color(1.0, 0.80, 0.56), "energy": 2.2, "amb_c": Color(0.66, 0.68, 0.92), "ambient": 0.72, "retro_exp": 1.22, "sat": 0.92,
		"fog": Color(0.86, 0.66, 0.54), "fog_d": 0.0024, "shaft": 0.0030,
		"sky": [Color(0.30, 0.34, 0.58), Color(0.96, 0.66, 0.44), Color(0.50, 0.38, 0.34), Color(1.0, 0.80, 0.62), Color(0.60, 0.46, 0.56)]},
	# 月光：冷藍、影子還在；環境光留得夠多，人才看得清楚
	"night": {"sun": Vector2(-44, 128), "sun_c": Color(0.74, 0.83, 1.0), "energy": 1.25, "amb_c": Color(0.56, 0.64, 0.86), "ambient": 0.66, "retro_exp": 1.45, "sat": 0.62,
		"fog": Color(0.12, 0.16, 0.30), "fog_d": 0.0030, "shaft": 0.0010, "cold": true,
		"sky": [Color(0.03, 0.05, 0.14), Color(0.12, 0.17, 0.32), Color(0.06, 0.07, 0.12), Color(0.26, 0.32, 0.50), Color(0.10, 0.13, 0.24)]},
}


func setup(t: BattleTerrain) -> void:
	terrain = t
	_look = look(t.terrain_type)
	name = "HdField"
	_rng.seed = 11                   # 自己的亂數，不動戰場的亂數
	_ground = t.ground_node
	_ground_old = _ground.material_override
	_heights = ImageTexture.create_from_image(Image.create_from_data(t.samples, t.samples, false, Image.FORMAT_RF, t.heights.to_byte_array()))
	_build_ground()
	_build_water()
	_build_rocks()
	_build_trees()
	_build_grass()
	_build_motes()


func show_look(on: bool) -> void:
	visible = on
	_ground.material_override = _ground_mat if on else _ground_old
	if terrain.water_node:
		terrain.water_node.material_override = _water_mat if on else _water_old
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
	# 光點只有電影感才有；下雪除了簡潔都有
	var need := GameConfig.LightQuality.STANDARD if _look["motes"] == "snow" else GameConfig.LightQuality.CINEMA
	_motes.visible = GameConfig.light_quality >= need and GameConfig.postfx_enabled
	_motes_mat.set_shader_parameter("center", Vector3(c.x, terrain.get_height(c.x, c.z), c.z))


# ---------------------------------------------------------------------------
static func texture(n: String) -> Texture2D:
	var img: Image = (load(TEX + n + ".png") as Texture2D).get_image()
	img.convert(Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _material(shader: String, textures: Dictionary, occluder := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % shader)
	for k in textures:
		m.set_shader_parameter(k, texture(textures[k]))
	if occluder:
		terrain.occluder_materials.append(m)
	return m


func _build_ground() -> void:
	_ground_mat = _material("hd_ground", {"t_grass": _look["grass"], "t_dirt": _look["dirt"], "t_rock": "plains/rock", "t_alt": _look["alt"]})
	_ground_mat.set_shader_parameter("tint", _look["tint"] if _look["alt_mode"] == 2 else mood_tint(_look["tint"]))
	_ground_mat.set_shader_parameter("dirt_tint", Color.WHITE.lerp(MOOD_DIRT, mood))
	_ground_mat.set_shader_parameter("steep", _look["steep"])
	_ground_mat.set_shader_parameter("road_on", _look["road"])
	_ground_mat.set_shader_parameter("road_at", terrain.road_line())
	_ground_mat.set_shader_parameter("alt_mode", _look["alt_mode"])
	if terrain.siege_layout:
		# 城內鋪石、城門前與牆腳踩成泥地（範圍見 siege_ground.gdshaderinc）
		_ground_mat.set_shader_parameter("t_alt", texture("siege/cobble"))
		_ground_mat.set_shader_parameter("siege", true)
		_ground_mat.set_shader_parameter("siege_at", terrain.siege_at)
	if terrain.water_node:
		_ground_mat.set_shader_parameter("t_bed", texture("field/bed"))
		_ground_mat.set_shader_parameter("water_level", terrain.water_level)
	if _look["alt_mode"] == 1:
		# 樹叢分布圖（2 公尺一格）：樹底下是腐葉土，林間空地長青苔
		var n := terrain.size_m >> 1
		var img := Image.create(n, n, false, Image.FORMAT_R8)
		for z in n:
			for x in n:
				var v := terrain.grove_at(x * 2.0 + 1.0 - terrain.half_extent(), z * 2.0 + 1.0 - terrain.half_extent())
				img.set_pixel(x, z, Color(clampf(v * 0.5 + 0.5, 0.0, 1.0), 0, 0))
		_ground_mat.set_shader_parameter("grove", ImageTexture.create_from_image(img))
		_ground_mat.set_shader_parameter("size_m", float(terrain.size_m))


func _build_water() -> void:
	if terrain.water_node == null:
		return
	_water_old = terrain.water_node.material_override
	_water_mat = ShaderMaterial.new()
	_water_mat.shader = load("res://shaders/hd_water.gdshader")
	_set_heights(_water_mat)


func _set_heights(m: ShaderMaterial) -> void:
	m.set_shader_parameter("heights", _heights)
	m.set_shader_parameter("half_m", terrain.half_extent())
	m.set_shader_parameter("cell_m", terrain.cell)
	m.set_shader_parameter("water_level", maxf(terrain.water_level, -1000.0))


## 岩石：跟舊的方塊同樣的位置、大小與轉向，外形改成有稜角的石頭
func _build_rocks() -> void:
	var mat := _material("hd_solid", {"tex": "plains/rock", "t_cap": "field/snow"}, true)
	mat.set_shader_parameter("cap", _look["cap"])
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


## 樹：位置與大小沿用舊的樹。每種場地幾種樹形，近景與遠景各一個網格，分塊擺放
func _build_trees() -> void:
	_old.append(terrain.trees_node)
	var wood := _material("hd_solid", {"tex": "plains/wood"}, true)
	var leaves := {}
	var near: Array[Mesh] = []
	var far: Array[Mesh] = []
	for kind: String in _look["trees"]:
		var tex: String = {"pine": "field/needle", "snow_pine": "field/needle_snow"}.get(kind, "plains/leaf")
		if not leaves.has(tex):
			leaves[tex] = _material("hd_leaf", {"tex": tex}, true)
			leaves[tex].set_shader_parameter("tint", mood_tint(_look["leaf"]))
			# 樹冠比舊圖濃密，玩家附近的淡化範圍放大一點才看得清楚自己
			leaves[tex].set_shader_parameter("occl_radius", 2.0)
			leaves[tex].set_shader_parameter("occl_strength", 0.86)
		# 只有一種樹形的場地也至少做三棵不同的
		for k in maxi(_look["trees"][kind], 3 if (_look["trees"] as Dictionary).size() == 1 else 1):
			var sd := _rng.randi()
			if kind.ends_with("pine"):
				near.append(_pine_mesh(sd, false, leaves[tex], wood))
				far.append(_pine_mesh(sd, true, leaves[tex], wood))
			else:
				near.append(_tree_mesh(sd, 11, 1.0, leaves[tex], wood, 1.25 if kind == "tall" else 1.0))
				far.append(_tree_mesh(sd, 4, 1.45, leaves[tex], wood, 1.25 if kind == "tall" else 1.0))
	var chunks := {}
	var mm_old := terrain.trees_node.multimesh
	for i in mm_old.instance_count:
		var xf := mm_old.get_instance_transform(i)
		var key := [floori(xf.origin.x / TREE_CHUNK), floori(xf.origin.z / TREE_CHUNK), _rng.randi() % near.size()]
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


static func _trunk(h: float, r0: float, r1: float, wood: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 8
	for k in seg:
		var q: Array = []
		for e in [[k, 1.0], [k + 1, 1.0], [k + 1, 0.0], [k, 0.0]]:
			var a: float = TAU * e[0] / seg
			var r := lerpf(r0, r1, e[1])
			q.append([Vector3(sin(a) * r, h * e[1], cos(a) * r), Vector3(sin(a), 0.0, cos(a)), Vector2(-h * e[1], 0.28 * e[0])])
		for v: int in [0, 1, 2, 0, 2, 3]:
			st.set_normal(q[v][1])
			st.set_uv(q[v][2])
			st.set_color(Color.WHITE)
			st.add_vertex(q[v][0])
	st.set_material(wood)
	return st.commit()


## 一張面向鏡頭的葉子貼片（見 hd_leaf）：o = 中心、half = 半邊長
static func _card(st: SurfaceTool, o: Vector3, n: Vector3, col: Color, half: Vector2) -> void:
	st.set_normal(n)
	st.set_color(col)
	for u: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
		st.set_uv(u)
		st.set_uv2(Vector2(u.x * 2.0 - 1.0, 1.0 - u.y * 2.0) * half)
		st.add_vertex(o)


## 針葉樹：由下往上一圈一圈縮小的枝葉
static func _pine_mesh(sd: int, simple: bool, leaf: Material, wood: Material) -> Mesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var tall := rng.randf_range(4.8, 6.0)
	var mesh := _trunk(tall * 0.8, 0.26, 0.08, wood)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tiers := 4 if simple else 7
	for t in tiers:
		var k := float(t) / (tiers - 1)
		var r := lerpf(1.10, 0.0, k)
		var cnt := 1 if t == tiers - 1 else (3 if simple else 6 - (t >> 1))
		for i in cnt:
			var a := TAU * i / cnt + t * 1.1 + rng.randf() * 0.4
			var d := Vector3(sin(a), 0.0, cos(a))
			var half := lerpf(0.95, 0.50, k) * rng.randf_range(0.9, 1.08) * (1.25 if simple else 1.0)
			_card(st, d * r + Vector3(0, lerpf(1.35, tall - 0.3, k) + rng.randf_range(-0.1, 0.1), 0), (d + Vector3(0, 0.45, 0)).normalized(),
				Color.WHITE * rng.randf_range(0.84, 1.04), Vector2(half, half))
	st.set_material(leaf)
	return st.commit(mesh)


## 一棵闊葉樹：樹幹＋七團樹冠，每團 per 張葉子貼片；size = 貼片放大倍率（葉片少的遠景版放大補滿）；tall = 高度倍率
static func _tree_mesh(sd: int, per: int, size: float, leaf: Material, wood: Material, tall := 1.0) -> Mesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var up := Vector3(0, (tall - 1.0) * 4.0, 0)
	var mesh := _trunk(2.7 + up.y, 0.36, 0.20, wood)
	var st := SurfaceTool.new()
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
			_card(st, o + up, (o - crown.lerp(cc, 0.45) + Vector3(0, 0.25, 0)).normalized(), Color(col.r, col.g, col.b), Vector2(h, h))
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
	for kind: Array in _look["plants"]:
		var m := _material("hd_grass", {"tex": kind[0]})
		_set_heights(m)
		if terrain.moat_x.y > terrain.moat_x.x:
			m.set_shader_parameter("water_level", terrain.water_level - 0.3)     # 護城河邊到城前的草照長
		m.set_shader_parameter("road_on", _look["road"])
		m.set_shader_parameter("road_at", terrain.road_line())
		m.set_shader_parameter("shore_m", kind[4])
		m.set_shader_parameter("siege", terrain.siege_layout)
		m.set_shader_parameter("siege_at", terrain.siege_at)
		if kind.size() > 5:
			m.set_shader_parameter("tint", mood_tint(kind[5]))
		elif kind[0] == "plains/tuft":
			m.set_shader_parameter("tint", mood_tint(_look["tint"] if _look["alt_mode"] == 0 else Color(0.80, 0.90, 0.82)))
		m.set_shader_parameter("area", GRASS_AREA)
		_grass.append(m)
		var q := QuadMesh.new()
		q.size = Vector2(kind[2], kind[3])
		q.center_offset = Vector3(0, kind[3] * 0.5, 0)
		q.material = m
		_scatter(kind[1], GRASS_AREA, q, 0.0, 0.0, 0.75, 1.15)


func _build_motes() -> void:
	_motes_mat = ShaderMaterial.new()
	_motes_mat.shader = load("res://shaders/hd_motes.gdshader")
	var q := QuadMesh.new()
	q.material = _motes_mat
	var snow: bool = _look["motes"] == "snow"
	_motes_mat.set_shader_parameter("snow", snow)
	_motes = _scatter(900 if snow else 170, 34.0, q, 0.3, 12.0 if snow else 6.0, 1.0, 1.0)


# ---------------------------------------------------------------------------
# 光影（各場地的數字在 LOOKS）
# ---------------------------------------------------------------------------
## 場景的復古感（0 = 原本的濃郁油畫；2026-12-23 Leo 的參考圖）：草木往橄欖褐、陰影加深、對比拉高、暗部偏冷亮部偏米黃、畫面四角壓暗。
## 不是單純褪色：褪色會灰濛濛，復古感來自深的陰影。人物做舊在 aged.gdshaderinc 的 hd_aged
static var mood := 1.0
const MOOD_TINT := Color(0.80, 0.67, 0.56)      # 草、葉乘上這個顏色
const MOOD_DIRT := Color(0.74, 0.79, 0.80)      # 土路：少一點橘
static var _grade: GradientTexture1D


static func mood_tint(c: Color) -> Color:
	return c * Color.WHITE.lerp(MOOD_TINT, mood)


## cold：雪地用冷的亮部，不然雪會變成沙漠
static func _grade_texture(cold: bool) -> GradientTexture1D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
	var to := [Color(0.015, 0.02, 0.03), Color(0.215, 0.215, 0.22), Color(0.605, 0.59, 0.55), Color(1.0, 0.98, 0.92)]
	if cold:
		to[2] = Color(0.555, 0.585, 0.615)
		to[3] = Color(0.93, 0.97, 1.0)
	var cols := PackedColorArray()
	for i in 4:
		var v: float = g.offsets[i]
		cols.append(Color(v, v, v).lerp(to[i], mood))
	g.colors = cols
	_grade = GradientTexture1D.new()
	_grade.gradient = g
	return _grade


## 依場地與光影畫質設定燈光、色調、霧與後製；postfx = 後製特效開關
static func apply_light(env: Environment, sun: DirectionalLight3D, type: int, quality: int, postfx: bool) -> void:
	var lk := look(type)
	var sun_c: Color = lk["sun_c"]
	var amb: Color = lk["amb_c"]
	var fog: Color = lk["fog"]
	var lit := quality != GameConfig.LightQuality.SIMPLE
	var film := quality == GameConfig.LightQuality.CINEMA
	var sky := env.sky.sky_material as ShaderMaterial
	var names := ["sky_top", "sky_horizon", "ground_color", "cloud_color", "cloud_shade"]
	for i in names.size():
		sky.set_shader_parameter(names[i], lk["sky"][i])
	sky.set_shader_parameter("cloud_cover", lk["cloud"])
	# 開場時鏡頭朝 +X，太陽在左後方低處：受光面朝鏡頭，影子往右前方拉長
	sun.rotation_degrees = Vector3(lk["sun"].x, lk["sun"].y, 0.0)
	sun.light_color = sun_c if lit else sun_c.lerp(Color.WHITE, 0.55)
	sun.light_energy = lk["energy"] * (1.0 if lit else 0.62) * (1.12 if film else 1.0)
	sun.light_angular_distance = 0.0
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.0
	sun.shadow_blur = 0.6
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 90.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.ambient_light_color = amb if lit else amb.lerp(Color(0.85, 0.85, 0.85), 0.6)
	env.ambient_light_energy = lk["ambient"] * (1.0 if lit else 1.25) * (0.86 if film else 1.0) * lerpf(1.0, 0.95, mood)
	env.tonemap_mode = Environment.TONE_MAPPER_ACES if film else (Environment.TONE_MAPPER_FILMIC if lit else Environment.TONE_MAPPER_LINEAR)
	env.tonemap_exposure = (1.12 if film else (1.1 if lit else 1.0)) * lk["exposure"] * lerpf(1.0, 1.06 * lk.get("retro_exp", 1.0), mood)
	env.tonemap_white = 4.0 if film else 2.2
	env.adjustment_enabled = lit
	env.adjustment_contrast = lerpf(1.12, 1.24 if not lk.has("cold") else 1.12, mood)
	env.adjustment_saturation = lerpf(1.08, 0.84, mood) * lk.get("sat", 1.0)
	env.adjustment_color_correction = _grade_texture(lk["alt_mode"] == 2 or lk.has("cold")) if mood > 0.0 and lit else null
	env.fog_enabled = postfx
	env.fog_light_color = fog
	env.fog_light_energy = 0.8
	env.fog_density = lk["fog_d"] * (1.0 if lit else 0.5)
	env.fog_sky_affect = 0.15
	env.glow_enabled = postfx and lit
	env.glow_intensity = (0.9 if film else 0.45) * lerpf(1.0, 0.8, mood)
	env.glow_bloom = 0.10 if film else 0.02
	env.glow_hdr_threshold = 0.95
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.ssao_enabled = postfx and film
	env.ssao_radius = 0.8
	env.ssao_intensity = 2.2
	env.volumetric_fog_enabled = postfx and film
	env.volumetric_fog_density = lk["shaft"]
	env.volumetric_fog_albedo = fog.lerp(Color.WHITE, 0.5)
	env.volumetric_fog_anisotropy = 0.55
	env.volumetric_fog_length = 80.0
	env.volumetric_fog_ambient_inject = 0.3
	env.volumetric_fog_sky_affect = 0.2


## 景深強度（0 = 不模糊）；距離由鏡頭自己算
static func dof_amount(quality: int) -> float:
	return [0.0, 0.05, 0.09][quality]
