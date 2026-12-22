extends Node3D
## HD-2D 美術樣張：一個獨立的小場景，用來挑「像素大小、配色、光影」。不影響遊戲本身。
## 在編輯器開 art_sample.tscn 按 F6。按鍵：1/2/3 像素大小、Z/X/C 配色、F/G/H 光影、V 換時段、B 小場景⇄500 對 500、
## 滑鼠左鍵拖曳轉鏡頭、滾輪遠近、方向鍵平移、Tab 收起說明。

const ART := "res://art/sample/"
const SIZES := [16, 24, 32]
const SIZE_NAMES := ["粗顆粒（人約 30 像素高）", "中顆粒（人約 45 像素高）", "細顆粒（人約 60 像素高）"]
const PAL_NAMES := ["明亮鮮豔", "沉穩寫實", "濃郁油畫"]
const LIGHT_NAMES := ["簡潔", "標準", "電影感"]
const TIME_NAMES := ["午後", "黃昏", "夜晚"]
const ROWS := ["grass", "dirt", "stone", "wood", "roof", "leaf", "plaster", "flower", "rock"]
## 每種配色的色票：六階由暗到亮
const PALETTES := [
	{"grass": ["2f5a35", "3f7a3c", "5a9a42", "74b34a", "98cc5a", "c2e27a"], "dirt": ["6b4a34", "8a6242", "a97c52", "c09365", "d8b080", "efd2a4"],
	"stone": ["4d5568", "6b7488", "8b94a6", "a8b0be", "c6ccd4", "e4e8ea"], "wood": ["4a2c20", "6e4228", "925c34", "b07644", "cc955c", "e4b880"],
	"roof": ["5c2626", "843430", "a8463a", "c45c46", "dc7c5a", "f0a47c"], "leaf": ["1f4a38", "2e6a40", "468a44", "68a84a", "92c456", "bfdf74"],
	"plaster": ["8a7a6a", "b09c84", "cfbc9e", "e6d6b8", "f4e8d0", "fff6e4"], "flower": ["e8506a", "f07a8c", "f4c440", "ffe27a", "f4f0ff", "ffffff"],
	"rock": ["454a58", "5e6472", "7a808c", "989ca4", "b8bbbf", "d8dad8"],
	"blue": Color(0.24, 0.46, 0.98), "red": Color(0.95, 0.25, 0.22), "sat": 1.12, "tint": Color(1, 1, 1), "deep": "1f5f86", "mid": "3a92b4"},
	{"grass": ["343a28", "474c30", "5d613a", "737547", "8c8b58", "a8a470"], "dirt": ["40342a", "574638", "6f5b48", "87715a", "a08a70", "bca88c"],
	"stone": ["3c3e42", "55575a", "6e7072", "87888a", "a2a2a0", "c0beb8"], "wood": ["2e241e", "453529", "5d4837", "755d48", "90765d", "ae9478"],
	"roof": ["332c2a", "4a3e39", "61514a", "78665c", "917e71", "ad9a8a"], "leaf": ["262e22", "363f2a", "485234", "5d6640", "767c4e", "949664"],
	"plaster": ["5e564c", "7a7062", "978b7a", "b0a492", "c6bba8", "dad1c0"], "flower": ["8a4a48", "a4685c", "b09a54", "c6b478", "ccc8bc", "e0dcd0"],
	"rock": ["35363a", "4a4b4e", "616264", "7a7a7a", "949390", "b0aea8"],
	"blue": Color(0.25, 0.36, 0.58), "red": Color(0.60, 0.20, 0.17), "sat": 0.72, "tint": Color(0.98, 0.95, 0.90), "deep": "2b3f45", "mid": "4a6263"},
	{"grass": ["1f3a38", "2c5240", "457046", "6a8c48", "9aa850", "d0c468"], "dirt": ["3a2c30", "57413c", "77594a", "987659", "b8966c", "d8bc8e"],
	"stone": ["34364e", "4c5068", "6a6e82", "8e8c94", "b4aca4", "dcd0ba"], "wood": ["341c22", "542e28", "7a4630", "a0643c", "c48850", "e2b274"],
	"roof": ["3a1c30", "5e2a38", "883e3e", "b05a44", "d08052", "ecae6e"], "leaf": ["16323a", "22503f", "3c6c42", "668a44", "a0a848", "dcc85e"],
	"plaster": ["6a5658", "927a70", "b89c84", "d8be9a", "ecdab4", "fbf0d0"], "flower": ["c03a54", "e0645c", "eca03c", "fcd068", "f0dcd0", "fff6e4"],
	"rock": ["2e3048", "464a60", "646878", "888890", "b0a8a0", "d6cab4"],
	"blue": Color(0.18, 0.40, 0.84), "red": Color(0.84, 0.20, 0.18), "sat": 1.04, "tint": Color(1.0, 0.97, 0.92), "deep": "173f52", "mid": "2f7078"},
]
const TIMES := [
	{"elev": 48.0, "yaw": -38.0, "sun": Color(1.0, 0.95, 0.84), "e": 2.0, "amb": Color(0.68, 0.78, 1.0), "ae": 0.50, "fog": Color(0.74, 0.83, 0.92), "fd": 0.0016, "exp": 1.0},
	{"elev": 24.0, "yaw": -128.0, "sun": Color(1.0, 0.74, 0.46), "e": 2.6, "amb": Color(0.56, 0.60, 0.86), "ae": 0.72, "fog": Color(0.90, 0.68, 0.52), "fd": 0.0025, "exp": 1.0},
	{"elev": 42.0, "yaw": -145.0, "sun": Color(0.58, 0.70, 1.0), "e": 0.85, "amb": Color(0.34, 0.42, 0.70), "ae": 0.55, "fog": Color(0.12, 0.18, 0.34), "fd": 0.008, "exp": 1.05},
]

var size_i := 1
var pal_i := 2
var light_i := 1
var time_i := 1
var army := false
var cam_yaw := 14.0
var cam_pitch := 24.0
var cam_dist := 30.0
var target := Vector3(-1.6, 0.9, -0.8)
var clock := 0.0
var frozen := false

var _cam: Camera3D
var _env: Environment
var _sun: DirectionalLight3D
var _fill: DirectionalLight3D
var _mats := {}                 # 貼圖名 → [ShaderMaterial, ...]
var _time_mats: Array[ShaderMaterial] = []
var _px_mats: Array[ShaderMaterial] = []
var _unit_mats := {}
var _meta: Dictionary
var _units_root: Node3D
var _night_nodes: Array[Node3D] = []
var _win_mat: ShaderMaterial
var _motes: MultiMeshInstance3D
var _village: Node3D
var _flame_mat: ShaderMaterial
var _ground_mat: ShaderMaterial
var _label: Label
var _rng := RandomNumberGenerator.new()
var _builders := {}


func _ready() -> void:
	_meta = JSON.parse_string(FileAccess.get_file_as_string(ART + "units.json"))
	_rng.seed = 11
	_setup_env()
	_village = Node3D.new()
	add_child(_village)
	_units_root = Node3D.new()
	add_child(_units_root)
	_build_world()
	_setup_ui()
	var shots := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.get_slice("=", 1)
	apply_all()
	if shots != "":
		_run_shots(shots)


func _process(dt: float) -> void:
	if not frozen:
		clock += dt
		var mv := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
		target += Vector3(mv.x, 0, mv.y).rotated(Vector3.UP, deg_to_rad(cam_yaw)) * dt * cam_dist * 0.5
	for m in _time_mats:
		m.set_shader_parameter("anim_time", clock)
	_place_camera()
	if _label and _label.visible and Engine.get_process_frames() % 20 == 0:
		_label.text = "像素 1/2/3：%s\n配色 Z/X/C：%s\n光影 F/G/H：%s\n時段 V：%s\n人數 B：%s\n拖曳轉鏡頭、滾輪遠近、方向鍵平移、Tab 收起\n%d FPS（GPU %.1f 毫秒）" % [SIZE_NAMES[size_i], PAL_NAMES[pal_i], LIGHT_NAMES[light_i], TIME_NAMES[time_i],
			"500 對 500" if army else "小場景", Engine.get_frames_per_second(), RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())]


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion and ev.button_mask & MOUSE_BUTTON_MASK_LEFT:
		cam_yaw -= ev.relative.x * 0.3
		cam_pitch = clampf(cam_pitch + ev.relative.y * 0.2, 12.0, 60.0)
	elif ev is InputEventMouseButton and ev.pressed:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_dist = maxf(8.0, cam_dist * 0.92)
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_dist = minf(70.0, cam_dist * 1.08)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.keycode:
			KEY_1, KEY_2, KEY_3: size_i = ev.keycode - KEY_1
			KEY_Z: pal_i = 0
			KEY_X: pal_i = 1
			KEY_C: pal_i = 2
			KEY_F: light_i = 0
			KEY_G: light_i = 1
			KEY_H: light_i = 2
			KEY_V: time_i = (time_i + 1) % 3
			KEY_B:
				army = not army
				cam_dist = 44.0 if army else 30.0
			KEY_TAB:
				_label.visible = not _label.visible
				return
			_: return
		apply_all()


func _setup_ui() -> void:
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var cl := CanvasLayer.new()
	add_child(cl)
	_label = Label.new()
	_label.position = Vector2(20, 16)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	_label.add_theme_font_size_override("font_size", 18)
	cl.add_child(_label)


# ---------------------------------------------------------------------------
# 套用選項
# ---------------------------------------------------------------------------
func apply_all() -> void:
	var px: int = SIZES[size_i]
	var pal: Dictionary = PALETTES[pal_i]
	for n in _mats:
		var tex := _colorize(n, px, pal)
		for e in _mats[n]:
			e[0].set_shader_parameter(e[1], tex)
	for m in _px_mats:
		m.set_shader_parameter("texels_per_m", float(px))
		m.set_shader_parameter("pixel_shadow", light_i > 0)
		m.set_shader_parameter("deep", Color(pal["deep"]))
		m.set_shader_parameter("mid", Color(pal["mid"]))
	_ground_mat.set_shader_parameter("plain", false)
	_spawn_units(px, pal)
	_apply_light()
	_village.get_node("Props").visible = true


func _load_png(path: String) -> Image:
	var img := Image.new()
	img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	return img


func _colorize(n: String, px: int, pal: Dictionary) -> ImageTexture:
	var img := _load_png(ART + "tex_%d/%s.png" % [px, n])
	img.convert(Image.FORMAT_RGBA8)
	var d := img.get_data()
	var lut: Array = []
	for r in ROWS:
		for h in pal[r]:
			lut.append(Color(h))
	for i in range(0, d.size(), 4):
		var c: Color = lut[d[i] * 6 + d[i + 1]]
		d[i] = c.r8
		d[i + 1] = c.g8
		d[i + 2] = c.b8
	img = Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _setup_env() -> void:
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	var we := WorldEnvironment.new()
	we.environment = _env
	add_child(we)
	_sun = DirectionalLight3D.new()
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	_sun.directional_shadow_max_distance = 90.0
	_sun.shadow_bias = 0.04
	_sun.shadow_normal_bias = 1.0
	_sun.shadow_blur = 0.6
	_sun.light_angular_distance = 0.0
	add_child(_sun)
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	_cam = Camera3D.new()
	_cam.fov = 30.0
	_cam.far = 220.0
	_cam.attributes = CameraAttributesPractical.new()
	add_child(_cam)
	_cam.current = true
	RenderingServer.camera_attributes_set_dof_blur_quality(RenderingServer.DOF_BLUR_QUALITY_HIGH, true)
	RenderingServer.camera_attributes_set_dof_blur_bokeh_shape(RenderingServer.DOF_BOKEH_HEXAGON)


func _apply_light() -> void:
	var t: Dictionary = TIMES[time_i]
	var night := time_i == 2
	var full := light_i > 0
	var film := light_i == 2
	_sun.rotation_degrees = Vector3(-t["elev"], t["yaw"], 0)
	_sun.light_color = t["sun"] if full else t["sun"].lerp(Color.WHITE, 0.55)
	_sun.light_energy = t["e"] * (1.0 if full else 0.62) * (1.12 if film else 1.0)
	_sun.shadow_enabled = true
	_env.ambient_light_color = t["amb"] if full else t["amb"].lerp(Color(0.85, 0.85, 0.85), 0.6)
	_env.ambient_light_energy = t["ae"] * (1.0 if full else 1.25) * (0.86 if film else 1.0)
	_env.background_color = t["fog"]
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES if film else (Environment.TONE_MAPPER_FILMIC if full else Environment.TONE_MAPPER_LINEAR)
	_env.tonemap_exposure = t["exp"] * (1.12 if film else (1.1 if full else 1.0))
	_env.tonemap_white = 4.0 if film else 2.2
	_env.fog_enabled = true
	_env.fog_light_color = t["fog"]
	_env.fog_light_energy = 0.8
	_env.fog_density = t["fd"] * (1.0 if full else 0.5)
	_env.glow_enabled = full
	_env.glow_intensity = 0.9 if film else 0.45
	_env.glow_bloom = 0.10 if film else 0.02
	_env.glow_hdr_threshold = 0.95
	_env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT if false else Environment.GLOW_BLEND_MODE_SCREEN
	_env.ssao_enabled = film
	_env.ssao_radius = 0.8
	_env.ssao_intensity = 2.2
	_env.volumetric_fog_enabled = film
	_env.volumetric_fog_density = 0.0024 if not night else 0.005
	_env.volumetric_fog_albedo = t["fog"].lerp(Color.WHITE, 0.5)
	_env.volumetric_fog_anisotropy = 0.55
	_env.volumetric_fog_length = 80.0
	_env.volumetric_fog_ambient_inject = 0.3
	_env.adjustment_enabled = full
	_env.adjustment_contrast = 1.12
	_env.adjustment_saturation = 0.88 if night else 1.08
	for n in _night_nodes:
		n.visible = night or (time_i == 1 and full)
		if n is OmniLight3D:
			n.light_energy = (3.4 if night else 1.2) * float(n.get_meta("k", 1.0))
	_win_mat.set_shader_parameter("emission", 2.6 if night else (1.5 if time_i == 1 and full else 0.0))
	_flame_mat.set_shader_parameter("power", 2.6 if night else 1.5)
	_motes.visible = film
	for l in _unit_mats:
		_unit_mats[l].set_shader_parameter("lit", full)


func _place_camera() -> void:
	var b := Basis.from_euler(Vector3(-deg_to_rad(cam_pitch), deg_to_rad(cam_yaw), 0))
	_cam.global_transform = Transform3D(b, target + b.z * cam_dist)
	var a := _cam.attributes as CameraAttributesPractical
	var k: float = [0.0, 0.05, 0.11][light_i]
	a.dof_blur_far_enabled = k > 0.0
	a.dof_blur_near_enabled = k > 0.0
	a.dof_blur_amount = k
	var half := (6.5 if light_i == 1 else 4.5) * cam_dist / 30.0
	a.dof_blur_far_distance = cam_dist + half
	a.dof_blur_far_transition = cam_dist * 0.8
	a.dof_blur_near_distance = maxf(1.0, cam_dist - half)
	a.dof_blur_near_transition = cam_dist * 0.35


# ---------------------------------------------------------------------------
# 人物
# ---------------------------------------------------------------------------
func _act(look: String, name: String) -> Array:
	for a in _meta[look]["acts"]:
		if a[0] == name:
			return a
	push_error("沒有動作 %s/%s" % [look, name])
	return [name, 0, 1]


## [兵種, 陣營 0 藍 1 紅, x, z, 面向角度（0 = 朝鏡頭 +Z、90 = 朝 +X）, 動作, 幀率, 相位]
func _scene_units() -> Array:
	var u: Array = []
	# 橋頭：藍軍盾牆擋住過橋的紅軍
	for k in 5:
		var z := -2.4 + k * 1.05
		u.append(["sword", 0, -0.2 + 0.25 * absf(k - 2), z, -90, "attack_a" if k in [1, 3] else "block", 8 if k in [1, 3] else 2, 0.3 * k])
	for k in 6:
		u.append(["spear", 0, 1.25 + 0.2 * (k % 2), -2.9 + k * 1.05, -90, "thrust" if k % 2 == 0 else "idle", 8, 0.17 * k])
	for k in 5:
		u.append(["archer", 0, 4.6 + 0.3 * (k % 2), -4.2 + k * 1.3, -90, "bow_shoot", 6, 0.23 * k])
	u.append(["banner", 0, 3.3, -2.6, -20, "idle", 4, 0.0])
	u.append(["captain", 0, 3.1, 1.7, -65, "ride_attack_a_idle", 6, 0.62])
	# 紅軍：橋上與對岸
	for k in 3:
		u.append(["sword", 1, -1.75, -1.15 + k * 1.1, 90, "attack_a" if k != 1 else "hurt", 8, 0.4 + 0.3 * k])
	for k in 6:
		u.append(["spear" if k < 4 else "sword", 1, -3.2 - 1.25 * (k / 2), -0.65 + 1.3 * (k % 2), 90, "thrust" if k < 2 else "walk", 8, 0.21 * k])
	for k in 4:
		u.append(["sword", 1, -10.8 - 1.1 * (k % 2), -1.6 + 1.05 * k, 90, "walk", 8, 0.3 * k])
	u.append(["banner", 1, -7.6, -0.4, 25, "idle", 4, 0.3])
	for k in 4:
		u.append(["archer", 1, -10.2, 3.0 + 1.25 * k, 90, "bow_shoot", 6, 0.2 + 0.27 * k])
	u.append(["captain", 1, -12.9, 0.6, 90, "ride_idle_trot", 8, 0.0])
	# 右前方：藍軍騎士沿河岸衝鋒，紅軍槍兵轉身迎擊
	for k in 3:
		u.append(["knight", 0, 4.4 + 2.3 * k, 5.4 + 0.9 * (k % 2) - 0.3 * k, -90, "ride_couch_gallop", 9, 0.33 * k])
	for k in 4:
		u.append(["spear", 1, -1.4 - 0.25 * (k % 2), 3.7 + 1.0 * k, 90, "block" if k % 2 == 0 else "thrust", 6, 0.3 * k])
	u.append(["sword", 1, 0.9, 3.9, 60, "death", 1, 0])
	u.append(["sword", 0, -0.9, 2.7, 200, "death", 1, 0])
	u.append(["archer", 1, 1.6, 7.3, 120, "death", 1, 0])
	return u


func _army_units() -> Array:
	var u: Array = []
	for team in 2:
		var s := 1.0 if team == 0 else -1.0
		var x0 := 1.5 if team == 0 else -12.0
		var face := -90 if team == 0 else 90
		var n := 0
		for c in 20:
			for r in 25:
				var look := "sword"
				var act := "idle"
				if c in [3, 4, 5, 6, 7]:
					look = "spear"
				elif c in [8, 9, 10, 11, 12]:
					look = "archer"
				elif c > 14:
					look = "knight"
				if r % 9 == 4 and c == 2:
					look = "banner"
				if look == "knight" and c % 2 == 0:
					look = "captain" if r == 12 and c == 16 else "spear"
				if look in ["knight", "captain"]:
					act = "ride_idle_idle"
				elif c == 0:
					act = "block"
				u.append([look, team, x0 + s * c * (1.15 if c < 14 else 1.5), -8.0 + r * 1.12 + _rng.randf_range(-0.12, 0.12), face, act, 4, _rng.randf()])
				n += 1
	return u


func _spawn_units(px: int, pal: Dictionary) -> void:
	for c in _units_root.get_children():
		_units_root.remove_child(c)
		c.queue_free()
	for m in _unit_mats.values():
		_time_mats.erase(m)
	_unit_mats.clear()
	_rng.seed = 5
	var all := _army_units() if army else _scene_units()
	var by := {}
	for u in all:
		if not by.has(u[0]):
			by[u[0]] = []
		by[u[0]].append(u)
	var blob := MultiMesh.new()
	blob.transform_format = MultiMesh.TRANSFORM_3D
	blob.mesh = _blob_mesh()
	blob.instance_count = all.size()
	var bi := 0
	for look in by:
		var mt: Dictionary = _meta[look]
		var mat := ShaderMaterial.new()
		mat.shader = load("res://tools/art_sample/shaders/unit.gdshader")
		mat.set_shader_parameter("atlas", ImageTexture.create_from_image(_load_png(ART + "units_%d/%s.png" % [px, look])))
		mat.set_shader_parameter("normals", ImageTexture.create_from_image(_load_png(ART + "units_%d/%s_n.png" % [px, look])))
		mat.set_shader_parameter("grid", Vector2(8, mt["rows"]))
		mat.set_shader_parameter("quad", Vector2(mt["w"], mt["h"]))
		mat.set_shader_parameter("below", mt["below"])
		mat.set_shader_parameter("saturation", pal["sat"])
		mat.set_shader_parameter("tint", pal["tint"])
		_unit_mats[look] = mat
		_time_mats.append(mat)
		var q := QuadMesh.new()
		q.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = q
		mm.instance_count = by[look].size()
		for i in by[look].size():
			var u: Array = by[look][i]
			var p := Vector3(u[2], ground(u[2], u[3]), u[3])
			mm.set_instance_transform(i, Transform3D(Basis(), p))
			var c: Color = pal["blue"] if u[1] == 0 else pal["red"]
			c.a = fposmod(u[4] / 360.0, 1.0)
			mm.set_instance_color(i, c)
			var a := _act(look, u[5])
			mm.set_instance_custom_data(i, Color(a[1], a[2], u[6], u[7]))
			var big: bool = look in ["knight", "captain"]
			var bs := Vector3(2.2, 1, 1.2) if big else Vector3(0.95, 1, 0.75)
			blob.set_instance_transform(bi, Transform3D(Basis.from_scale(bs), p + Vector3(0, 0.05, 0)))
			bi += 1
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.custom_aabb = AABB(Vector3(-80, -10, -80), Vector3(160, 40, 160))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if light_i > 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_units_root.add_child(mi)
	var bmi := MultiMeshInstance3D.new()
	bmi.multimesh = blob
	bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_units_root.add_child(bmi)


func _blob_mesh() -> Mesh:
	var pm := PlaneMesh.new()
	pm.size = Vector2.ONE
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0.05, 0.05, 0.12, 0.62 if light_i == 0 else 0.42))
	g.gradient.set_color(1, Color(0.05, 0.05, 0.12, 0.0))
	var m := StandardMaterial3D.new()
	m.albedo_texture = g
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.material = m
	return pm


# ---------------------------------------------------------------------------
# 場景
# ---------------------------------------------------------------------------
static func river_x(z: float) -> float:
	return -6.0 + 1.6 * sin(z * 0.16)


static func road_z(x: float) -> float:
	return 1.4 * sin((x + 6.0) * 0.13)


static func land(x: float, z: float) -> float:
	var d := absf(x - river_x(z))
	var h := 0.30 * sin(x * 0.23 + 1.0) * cos(z * 0.19) + 0.12 * sin(x * 0.7) * sin(z * 0.6)
	h *= smoothstep(1.5, 6.0, absf(z - road_z(x))) * smoothstep(3.0, 8.0, d)
	h += 3.4 * smoothstep(-13.0, -27.0, z)
	return lerpf(-1.55, h, smoothstep(2.2, 3.7, d))


static func deck(x: float) -> float:
	return 0.12 + 0.85 * pow(maxf(0.0, cos(clampf((x + 6.0) / 4.6, -1.0, 1.0) * PI * 0.5)), 0.8)


static func ground(x: float, z: float) -> float:
	if absf(x + 6.0) < 4.6 and absf(z) < 1.9:
		return maxf(deck(x), land(x, z))
	return land(x, z)


func _mat(tex: String, shader := "world") -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://tools/art_sample/shaders/%s.gdshader" % shader)
	_bind(tex, m, "tex")
	if shader == "world":
		_px_mats.append(m)
	else:
		_time_mats.append(m)
	return m


func _bind(tex: String, m: ShaderMaterial, param: String) -> void:
	if not _mats.has(tex):
		_mats[tex] = []
	_mats[tex].append([m, param])


## 同一種貼圖的零件合成一個網格
func _st(tex: String) -> SurfaceTool:
	if not _builders.has(tex):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_builders[tex] = st
	return _builders[tex]


func quad(tex: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, uv0 := Vector2.ZERO, col := Color.WHITE, swap_uv := false) -> void:
	# a 左上、b 右上、c 右下、d 左下；UV 以公尺計
	var st := _st(tex)
	var n := (c - a).cross(b - a).normalized()
	n = -n if n.dot((b - a).cross(d - a)) > 0 else n
	var w := a.distance_to(b)
	var w2 := d.distance_to(c)
	var h := a.distance_to(d)
	var uvs := [uv0 + Vector2((w2 - w) * 0.5, 0), uv0 + Vector2((w2 + w) * 0.5, 0), uv0 + Vector2(w2, h), uv0 + Vector2(0, h)]
	var ps := [a, b, c, d]
	for i in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.set_uv(Vector2(uvs[i].y, uvs[i].x) if swap_uv else uvs[i])
		st.set_color(col)
		st.add_vertex(ps[i])


func block(tex: String, xf: Transform3D, s: Vector3, col := Color.WHITE, top_tex := "") -> void:
	var h := s * 0.5
	var p := func(x: float, y: float, z: float) -> Vector3: return xf * Vector3(x * h.x, y * h.y, z * h.z)
	var o := Vector2(fposmod(xf.origin.x * 1.37 + xf.origin.z, 4.0), -xf.origin.y - h.y)
	quad(tex, p.call(-1, 1, 1), p.call(1, 1, 1), p.call(1, -1, 1), p.call(-1, -1, 1), o, col)
	quad(tex, p.call(1, 1, -1), p.call(-1, 1, -1), p.call(-1, -1, -1), p.call(1, -1, -1), o, col)
	quad(tex, p.call(1, 1, 1), p.call(1, 1, -1), p.call(1, -1, -1), p.call(1, -1, 1), o, col)
	quad(tex, p.call(-1, 1, -1), p.call(-1, 1, 1), p.call(-1, -1, 1), p.call(-1, -1, -1), o, col)
	quad(top_tex if top_tex != "" else tex, p.call(-1, 1, -1), p.call(1, 1, -1), p.call(1, 1, 1), p.call(-1, 1, 1), o, col)


func _at(x: float, y: float, z: float, yaw := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(yaw)), Vector3(x, y, z))


func _build_world() -> void:
	var props := Node3D.new()
	props.name = "Props"
	_village.add_child(props)
	_build_ground()
	_build_bridge()
	_house(9.2, -9.6, 6.4, 4.6, 2.9, 12.0)
	_house(17.6, -8.6, 5.2, 4.4, 2.6, -24.0)
	_house(2.2, -13.2, 5.0, 4.2, 2.6, 4.0)
	_house(-16.6, -9.2, 5.6, 4.6, 2.7, 24.0)
	_castle()
	_props()
	for tex in _builders:
		var st: SurfaceTool = _builders[tex]
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		var m := _mat("plaster" if tex == "window" else tex)
		if tex == "window":
			_win_mat = m
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		props.add_child(mi)
	_foliage(props)
	_fires(props)


func _build_ground() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x0 := -60.0
	var z0 := -75.0
	var s := 0.5
	var nx := 240
	var nz := 220
	for j in nz + 1:
		for i in nx + 1:
			var x := x0 + i * s
			var z := z0 + j * s
			st.set_normal(Vector3(land(x - 0.2, z) - land(x + 0.2, z), 0.4, land(x, z - 0.2) - land(x, z + 0.2)).normalized())
			st.add_vertex(Vector3(x, land(x, z), z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			for k in [a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1]:
				st.add_index(k)
	_ground_mat = ShaderMaterial.new()
	_ground_mat.shader = load("res://tools/art_sample/shaders/ground.gdshader")
	for t in ["grass", "dirt", "cobble", "rock"]:
		_bind(t, _ground_mat, "t_" + t)
	_px_mats.append(_ground_mat)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _ground_mat
	_village.add_child(mi)
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(12, 110)
	water.mesh = pm
	water.position = Vector3(-6, -0.62, -20)
	var wm := ShaderMaterial.new()
	wm.shader = load("res://tools/art_sample/shaders/water.gdshader")
	water.material_override = wm
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_px_mats.append(wm)
	_time_mats.append(wm)
	_village.add_child(water)


func _build_bridge() -> void:
	var seg := 24
	var hw := 1.9
	for k in seg:
		var xa := -10.6 + 9.2 * k / seg
		var xb := -10.6 + 9.2 * (k + 1) / seg
		var ya := deck(xa)
		var yb := deck(xb)
		var arch := func(x: float) -> float: return -1.7 + 2.0 * sqrt(maxf(0.0, 1.0 - pow((x + 6.0) / 2.7, 2.0)))
		var ba: float = arch.call(xa)
		var bb: float = arch.call(xb)
		quad("cobble", Vector3(xa, ya, -hw), Vector3(xb, yb, -hw), Vector3(xb, yb, hw), Vector3(xa, ya, hw), Vector2(xa, 0))
		for s in [1.0, -1.0]:
			var z: float = s * (hw + 0.2)
			var zi: float = s * (hw - 0.12)
			var rail := 0.62
			quad("wall", Vector3(xa, ya + rail, z), Vector3(xb, yb + rail, z), Vector3(xb, bb, z), Vector3(xa, ba, z), Vector2(xa, -ya))
			quad("wall", Vector3(xa, ya + rail, zi), Vector3(xb, yb + rail, zi), Vector3(xb, yb, zi), Vector3(xa, ya, zi), Vector2(xa, 1.0))
			quad("cobble", Vector3(xa, ya + rail, minf(z, zi)), Vector3(xb, yb + rail, minf(z, zi)), Vector3(xb, yb + rail, maxf(z, zi)), Vector3(xa, ya + rail, maxf(z, zi)), Vector2(xa, 0), Color(1.15, 1.15, 1.15))
		quad("wall", Vector3(xa, ba, -hw), Vector3(xb, bb, -hw), Vector3(xb, bb, hw), Vector3(xa, ba, hw))
	for x in [-10.7, -1.3]:
		for z in [-2.05, 2.05]:
			block("wall", _at(x, 0.35, z), Vector3(0.7, 1.7, 0.7), Color.WHITE, "cobble")
			block("cobble", _at(x, 1.28, z), Vector3(0.9, 0.18, 0.9))


func _house(x: float, z: float, w: float, d: float, h: float, yaw: float) -> void:
	var g := land(x, z)
	var o := _at(x, g, z, yaw)
	var t := func(px: float, py: float, pz: float) -> Transform3D: return o * Transform3D(Basis(), Vector3(px, py, pz))
	block("wall", t.call(0, 0.35, 0), Vector3(w + 0.25, 1.3, d + 0.25))
	block("plaster", t.call(0, h * 0.5 + 0.5, 0), Vector3(w, h, d))
	var top := h + 0.5
	# 木構架
	var beam := Color(0.62, 0.56, 0.56)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			block("wood", t.call(sx * w * 0.5, top * 0.5 + 0.4, sz * d * 0.5), Vector3(0.26, h, 0.26), beam)
	for sz in [-1.0, 1.0]:
		for y in [1.05, 2.15, top - 0.05]:
			block("wood", t.call(0, y, sz * (d * 0.5 + 0.02)), Vector3(w + 0.1, 0.2, 0.12), beam)
		var n := int(w / 1.3)
		for k in range(1, n):
			block("wood", t.call(-w * 0.5 + w * k / n, top * 0.5 + 0.45, sz * (d * 0.5 + 0.02)), Vector3(0.18, h - 0.2, 0.1), beam)
	for sx in [-1.0, 1.0]:
		for y in [1.05, 2.15, top - 0.05]:
			block("wood", t.call(sx * (w * 0.5 + 0.02), y, 0), Vector3(0.12, 0.2, d + 0.1), beam)
		block("wood", t.call(sx * (w * 0.5 + 0.02), top * 0.5 + 0.45, 0), Vector3(0.1, h - 0.2, 0.18), beam)
	# 門窗
	block("wood", t.call(-w * 0.5 + w * 0.5 / int(w / 1.3), 1.15, d * 0.5 + 0.06), Vector3(0.95, 2.0, 0.12), Color(0.8, 0.62, 0.5))
	for k in range(1, int(w / 1.3)):
		var wx := -w * 0.5 + w * (k + 0.5) / int(w / 1.3)
		block("window", t.call(wx, 1.62, d * 0.5 + 0.04), Vector3(0.62, 0.72, 0.08), Color(1.0, 0.72, 0.36))
		block("wood", t.call(wx, 1.62, d * 0.5 + 0.09), Vector3(0.07, 0.74, 0.05), beam)
		block("wood", t.call(wx, 1.62, d * 0.5 + 0.09), Vector3(0.64, 0.07, 0.05), beam)
	# 山形屋頂
	var rh := d * 0.62
	var ov := 0.55
	var rw := w * 0.5 + 0.5
	var rd := d * 0.5 + ov
	var ey := top - ov * rh / (d * 0.5) * 0.8
	var P := func(px: float, py: float, pz: float) -> Vector3: return o * Vector3(px, py, pz)
	for th in [0.0, 0.18]:
		quad("roof", P.call(-rw, top + rh + th, 0), P.call(rw, top + rh + th, 0), P.call(rw, ey + th, rd), P.call(-rw, ey + th, rd))
		quad("roof", P.call(rw, top + rh + th, 0), P.call(-rw, top + rh + th, 0), P.call(-rw, ey + th, -rd), P.call(rw, ey + th, -rd))
	for sx in [-1.0, 1.0]:
		var gx: float = sx * w * 0.5
		quad("plaster", P.call(gx, top + rh, 0.01), P.call(gx, top + rh, -0.01), P.call(gx, top, -d * 0.5), P.call(gx, top, d * 0.5))
		for sz in [-1.0, 1.0]:
			var a: Vector3 = P.call(sx * rw, top + rh + 0.2, 0)
			var b: Vector3 = P.call(sx * rw, ey + 0.05, sz * rd)
			var mid := (a + b) * 0.5
			var dir := (b - a).normalized()
			var side := (o.basis * Vector3(1, 0, 0)).normalized()
			block("wood", Transform3D(Basis(side, side.cross(dir).normalized(), dir), mid), Vector3(0.12, 0.26, a.distance_to(b)), beam)
	block("roof", t.call(0, top + rh + 0.2, 0), Vector3(rw * 2.0, 0.16, 0.34), Color(0.85, 0.8, 0.8))
	block("wall", t.call(w * 0.28, top + rh * 0.75, -d * 0.18), Vector3(0.75, 2.2, 0.75), Color.WHITE, "cobble")


func _round(tex: String, c: Vector3, r0: float, r1: float, h: float, segs := 18, upright := false) -> void:
	for k in segs:
		var a := TAU * k / segs
		var b := TAU * (k + 1) / segs
		var l := r1 * TAU / segs
		quad(tex, c + Vector3(sin(a) * r0, h, cos(a) * r0), c + Vector3(sin(b) * r0, h, cos(b) * r0), c + Vector3(sin(b) * r1, 0, cos(b) * r1), c + Vector3(sin(a) * r1, 0, cos(a) * r1), Vector2(l * k, -h), Color.WHITE, upright)


func _castle() -> void:
	# 後方山坡上的石塔與城牆
	for tw in [[-3.5, -27.0, 2.6, 10.5], [13.5, -28.5, 3.0, 12.5], [27.0, -25.0, 2.6, 9.5]]:
		var c := Vector3(tw[0], land(tw[0], tw[1]) - 0.5, tw[1])
		_round("wall", c, tw[2], tw[2] * 1.12, tw[3])
		_round("wall", c + Vector3(0, tw[3], 0), tw[2] * 1.18, tw[2] * 1.02, 0.7)
		_round("wall", c + Vector3(0, tw[3] + 0.7, 0), tw[2] * 1.18, tw[2] * 1.18, 0.5)
		for k in 10:
			var a := TAU * k / 10.0
			block("wall", Transform3D(Basis(Vector3.UP, a), c + Vector3(sin(a), 0, cos(a)) * tw[2] * 1.1 + Vector3(0, tw[3] + 1.5, 0)), Vector3(0.95, 0.8, 0.4), Color.WHITE, "cobble")
		_round("roof", c + Vector3(0, tw[3] + 1.0, 0), 0.02, tw[2] * 1.02, tw[2] * 1.9)
		for k in 3:
			block("window", _at(c.x - 0.5 + 0.9 * sin(k * 2.1), c.y + 3.2 + k * 2.4, c.z + tw[2] * 1.06 - 0.08 * k), Vector3(0.32, 0.95, 0.3), Color(1.0, 0.72, 0.36))
	for seg in [[-3.5, -27.0, 13.5, -28.5], [13.5, -28.5, 27.0, -25.0], [-3.5, -27.0, -30.0, -30.0]]:
		var a := Vector3(seg[0], 0, seg[1])
		var b := Vector3(seg[2], 0, seg[3])
		var yaw := rad_to_deg(-atan2(b.z - a.z, b.x - a.x))
		var L := a.distance_to(b)
		var m := (a + b) * 0.5
		var y := land(m.x, m.z)
		block("wall", _at(m.x, y + 2.8, m.z, yaw), Vector3(L, 6.6, 1.6), Color.WHITE, "cobble")
		for k in int(L / 1.5):
			var p := a.lerp(b, (k + 0.5) / int(L / 1.5))
			block("wall", _at(p.x, y + 6.5, p.z, yaw) * Transform3D(Basis(), Vector3(0, 0, 0.6)), Vector3(0.85, 0.85, 0.4), Color.WHITE, "cobble")


func _props() -> void:
	var gy := func(x: float, z: float, y: float, yaw := 0.0) -> Transform3D: return _at(x, land(x, z) + y, z, yaw)
	# 圍籬
	for run in [[5.5, -5.6, 14.5, -5.0], [-19.0, -4.2, -11.6, -4.6], [7.0, 9.6, 17.0, 8.6]]:
		var a := Vector2(run[0], run[1])
		var b := Vector2(run[2], run[3])
		var n := int(a.distance_to(b) / 1.4)
		var yaw := rad_to_deg(-atan2(b.y - a.y, b.x - a.x))
		for k in n + 1:
			var p := a.lerp(b, float(k) / n)
			block("wood", gy.call(p.x, p.y, 0.45, yaw + _rng.randf_range(-9, 9)), Vector3(0.14, 1.15, 0.14))
			if k < n and k != 3:
				var q := a.lerp(b, (k + 0.5) / n)
				for y in [0.42, 0.82]:
					block("wood", gy.call(q.x, q.y, y, yaw) * Transform3D(Basis(Vector3.BACK, _rng.randf_range(-0.05, 0.05)), Vector3.ZERO), Vector3(1.5, 0.11, 0.07))
	# 木箱、木桶、乾草堆、推車
	for c in [[6.3, -7.2, .7], [7.0, -7.0, .6], [6.6, -7.1, .5, .72], [13.2, -6.4, .7]]:
		block("wood", gy.call(c[0], c[1], c[2] * 0.5 + (c[3] if c.size() > 3 else 0.0), c[0] * 40.0), Vector3.ONE * c[2])
	for c in [[14.0, -6.2], [14.6, -6.6], [-13.2, -6.6], [5.7, -6.7]]:
		var o := Vector3(c[0], land(c[0], c[1]), c[1])
		_round("wood", o, 0.36, 0.29, 0.45, 10)
		_round("wood", o + Vector3(0, 0.45, 0), 0.29, 0.36, 0.42, 10)
		block("wood", Transform3D(Basis(), o + Vector3(0, 0.80, 0)), Vector3(0.44, 0.08, 0.44), Color(0.7, 0.7, 0.7))
	for c in [[11.6, -5.9, 0.95], [-13.9, -5.4, 0.85]]:
		var o := Vector3(c[0], land(c[0], c[1]), c[1])
		_round("dirt", o, c[2] * 0.75, c[2], 0.8, 12)
		_round("dirt", o + Vector3(0, 0.8, 0), 0.05, c[2] * 0.75, 0.7, 12)
	var cart: Transform3D = gy.call(10.6, 3.6, 0.75, -28.0)
	block("wood", cart, Vector3(2.4, 0.14, 1.3))
	for s in [-1.0, 1.0]:
		block("wood", cart * Transform3D(Basis(), Vector3(0, 0.3, 0.62 * s)), Vector3(2.4, 0.5, 0.08))
		block("wood", cart * Transform3D(Basis(), Vector3(-1.9, -0.05, 0.4 * s)), Vector3(1.6, 0.09, 0.09))
		for k in 6:
			block("wood", cart * Transform3D(Basis(Vector3.BACK, k * PI / 6.0), Vector3(0.3, -0.18, 0.8 * s)), Vector3(1.1, 0.12, 0.08), Color(0.75, 0.75, 0.75))
	for k in 4:
		block("wood", cart * Transform3D(Basis(Vector3.UP, k), Vector3(-0.6 + k * 0.45, 0.32, 0.1 * (k % 2))), Vector3(0.5, 0.45, 0.5), Color(1.1, 1.05, 0.9))
	# 河岸與草地上的石頭
	for k in 46:
		var z := _rng.randf_range(-22, 16)
		var side := 1.0 if _rng.randf() > 0.5 else -1.0
		var x := river_x(z) + side * _rng.randf_range(2.3, 3.9)
		if absf(z) < 2.8:
			continue
		var s := _rng.randf_range(0.25, 0.95)
		var b := Basis.from_euler(Vector3(_rng.randf(), _rng.randf() * TAU, _rng.randf()))
		block("rock", Transform3D(b, Vector3(x, land(x, z) + s * 0.12, z)), Vector3(s, s * 0.75, s * 0.9))
	# 火把架
	for p in [[-1.0, 2.75], [-1.0, -2.75], [-11.1, -2.7], [6.2, -4.6], [15.6, -5.6]]:
		block("wood", gy.call(p[0], p[1], 0.9), Vector3(0.12, 1.9, 0.12), Color(0.7, 0.65, 0.65))
		block("rock", gy.call(p[0], p[1], 1.85), Vector3(0.3, 0.16, 0.3), Color(0.5, 0.5, 0.55))


func _cards(parent: Node3D, tex: String, xfs: Array, cols: Array, centers: Array, size: Vector2, billboard: bool, shadow: bool) -> void:
	var q := QuadMesh.new()
	q.size = size
	if not billboard:
		q.center_offset = Vector3(0, size.y * 0.5, 0)
	var m := _mat(tex, "leaf")
	m.set_shader_parameter("billboard", billboard)
	m.set_shader_parameter("sway", 0.05 if billboard else 0.12)
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i])
		mm.set_instance_color(i, cols[i])
		var c: Vector3 = centers[i] if centers.size() > i else Vector3.ZERO
		mm.set_instance_custom_data(i, Color(c.x, c.y, c.z, 0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _foliage(props: Node3D) -> void:
	var trees := [[-14.5, -3.4, 1.0], [-18.6, 1.5, 1.15], [-15.5, 7.5, 1.05], [5.3, -9.6, 1.1], [13.6, -11.8, 1.2], [20.5, -3.0, 1.1], [17.0, 6.2, 1.0], [-11.4, -11.5, 1.1], [-22.0, -5.5, 1.2], [23.0, -11.0, 1.2], [-2.0, -17.5, 1.0], [-20.0, 13.0, 1.1], [24.0, 3.0, 1.2]]
	for k in 34:
		var x := _rng.randf_range(-42, 44)
		var z := _rng.randf_range(-24, -15)
		if absf(x - river_x(z)) > 4.5 and absf(x - 3.0) > 6.0:
			trees.append([x, z, _rng.randf_range(0.9, 1.3)])
	for k in 26:
		trees.append([_rng.randf_range(-50, 50), _rng.randf_range(-60, -36), _rng.randf_range(1.2, 1.7)])
	var lx: Array = []
	var lc: Array = []
	var lo: Array = []
	var trunk := SurfaceTool.new()
	_builders.clear()
	for t in trees:
		var g := land(t[0], t[1])
		var s: float = t[2]
		var base := Vector3(t[0], g - 0.2, t[1])
		var warm := _rng.randf()
		var tone := Color(1.0, 1.0, 1.0).lerp(Color(1.30, 1.02, 0.70), warm if warm > 0.55 else warm * 0.3)
		_round("wood", base, 0.20 * s, 0.36 * s, 2.6 * s, 9, true)
		for c in 7:
			var a := TAU * c / 5.0 + warm * 6.0
			var cc := base + Vector3(sin(a) * 1.05, 2.75 + 0.45 * (c % 2), cos(a) * 1.05) * s if c < 5 else base + Vector3(0.25 * (c - 5), 3.75 + 0.85 * (c - 5), 0) * s
			var crown := base + Vector3(0, 3.2, 0) * s
			for q in 17:
				var v := Vector3(_rng.randfn(), _rng.randfn(), _rng.randfn()).normalized() * _rng.randf_range(0.55, 1.0) * 1.05 * s
				v.y *= 0.9
				var k := s * _rng.randf_range(0.65, 0.95)
				lx.append(Transform3D(Basis.from_scale(Vector3.ONE * k), cc + v))
				lc.append(tone * (0.82 + 0.10 * v.y / s + _rng.randf() * 0.14))
				lo.append(crown.lerp(cc, 0.45))
	_cards(props, "leaf", lx, lc, lo, Vector2(1.5, 1.5), true, true)
	for tex in _builders:
		var mi := MeshInstance3D.new()
		mi.mesh = _builders[tex].commit()
		mi.material_override = _mat(tex)
		props.add_child(mi)
	# 草叢、花、蘆葦
	for kind in [["tuft", 3600, Vector2(0.75, 0.75)], ["flower", 420, Vector2(0.75, 0.75)], ["reed", 150, Vector2(0.75, 1.5)]]:
		var xs: Array = []
		var cs: Array = []
		var n := 0
		while n < kind[1]:
			n += 1
			var x := _rng.randf_range(-26, 28)
			var z := _rng.randf_range(-22, 17)
			if kind[0] == "reed":
				x = river_x(z) + (3.1 if _rng.randf() > 0.5 else -3.1) + _rng.randf_range(-0.35, 0.5)
				if absf(z) < 3.0:
					continue
			else:
				# 成群長，不要平均撒
				if absf(x - river_x(z)) < 3.9 or absf(z - road_z(x)) < 2.4 + _rng.randf() * 1.2 or sin(x * 0.8 + 2.0 * sin(z * 0.5)) + _rng.randf() * 1.6 < 0.75:
					continue
			xs.append(Transform3D(Basis.from_scale(Vector3.ONE * _rng.randf_range(0.75, 1.15)), Vector3(x, land(x, z) - 0.03, z)))
			cs.append(Color.WHITE * _rng.randf_range(0.88, 1.12))
		_cards(props, kind[0], xs, cs, [], kind[2], false, false)


func _glow_mm(parent: Node3D, kind: int, pts: Array, size: float, col: Color, power: float) -> MultiMeshInstance3D:
	var q := QuadMesh.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://tools/art_sample/shaders/glow.gdshader")
	m.set_shader_parameter("kind", kind)
	m.set_shader_parameter("color", col)
	m.set_shader_parameter("power", power)
	_time_mats.append(m)
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	mm.instance_count = pts.size()
	for i in pts.size():
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * size), pts[i]))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _fires(props: Node3D) -> void:
	var fl: Array = []
	for p in [[-1.0, 2.75], [-1.0, -2.75], [-11.1, -2.7], [6.2, -4.6], [15.6, -5.6]]:
		var pos := Vector3(p[0], land(p[0], p[1]) + 2.2, p[1])
		fl.append(pos)
		var l := OmniLight3D.new()
		l.position = pos + Vector3(0, 0.3, 0.3)
		l.light_color = Color(1.0, 0.56, 0.24)
		l.omni_range = 9.0
		l.omni_attenuation = 1.3
		l.shadow_enabled = false
		props.add_child(l)
		_night_nodes.append(l)
	var flames := _glow_mm(props, 0, fl, 0.7, Color(1.0, 0.42, 0.12), 2.6)
	_flame_mat = (flames.multimesh.mesh as QuadMesh).material
	_night_nodes.append(flames)
	var pts: Array = []
	for k in 170:
		pts.append(Vector3(_rng.randf_range(-16, 16), _rng.randf_range(0.3, 6.0), _rng.randf_range(-9, 11)))
	_motes = _glow_mm(props, 1, pts, 0.045, Color(1.0, 0.82, 0.5), 1.2)


# ---------------------------------------------------------------------------
# 截圖：--shots=<json 檔>，內容 [{"out": 路徑, "size":0-2, "pal":0-2, "light":0-2, "time":0-2, "army":bool, "yaw":, "pitch":, "dist":, "x":, "z":}]
# ---------------------------------------------------------------------------
func _run_shots(path: String) -> void:
	frozen = true
	_label.visible = false
	var list: Array = JSON.parse_string(FileAccess.get_file_as_string(path))
	for s in list:
		size_i = int(s.get("size", 1))
		pal_i = int(s.get("pal", 2))
		light_i = int(s.get("light", 1))
		time_i = int(s.get("time", 1))
		army = s.get("army", false)
		cam_yaw = s.get("yaw", 14.0)
		cam_pitch = s.get("pitch", 24.0)
		cam_dist = s.get("dist", 30.0)
		target = Vector3(s.get("x", -1.6), 0.9, s.get("z", -0.8))
		clock = s.get("t", 1.3)
		apply_all()
		for k in (14 if light_i == 2 else 5):
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(s["out"])
		print("[art_sample] ", s["out"])
	get_tree().quit()
