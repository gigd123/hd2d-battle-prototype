class_name RoomScene
extends TownScene
## 據點的室內：領主大廳、旅店。從城鎮、城堡的門口按互動鍵進來，走到門口按互動鍵出去，回到原來的位置。
## 鏡頭、人物、畫面文字、Esc 選單沿用 TownScene；沒有馬。格局在 RoomLayouts，零件在 RoomShell、RoomParts。
## 從大地圖走進來時（visit），裡面的人與能做的事由 WorldVisit 換成世界現在的狀態，離開就回大地圖。
## 進場：RoomScene.enter_room(tree, 格局 id, 從哪座據點來)。開發用：res://scenes/room.tscn，參數 --room=a_hall，其他同 TownScene。
##
## 剖面：鏡頭在牆外的那幾面牆收起來（_cutaway），鏡頭高過屋簷時屋頂收起來，所以在小房間裡也能維持平常的斜俯視角。

const ROOM := "res://scenes/room.tscn"
## 時段 → [環境光色, 環境光強度, 補光色, 補光強度, 窗光]
const LIGHT := {
	"day": [Color(0.74, 0.76, 0.86), 0.34, Color(1.0, 0.92, 0.80), 0.55, Color(1.30, 1.36, 1.42)],
	"dusk": [Color(0.80, 0.62, 0.56), 0.27, Color(1.0, 0.70, 0.46), 0.42, Color(1.60, 0.82, 0.40)],
	"night": [Color(0.46, 0.50, 0.74), 0.20, Color(0.62, 0.70, 1.0), 0.18, Color(0.10, 0.15, 0.30)],
}

static var room_id := "a_hall"
static var from_town := ""             # 從哪座據點進來的（空的 = 從選單直接進來）
static var visit: WorldVisit = null    # 從大地圖走進來的那一趟（null = 從實景或選單進來）
var _walls := {}                       # "n" → 這面牆的網格
var _roof: Array[MeshInstance3D] = []


static func enter_room(tree: SceneTree, id: String, town := "") -> void:
	visit = null
	room_id = id
	from_town = town
	GameConfig.parade = false
	await _cover(tree, RoomLayouts.title(id, town), ROOM)


static func visit_room(tree: SceneTree, id: String, v: WorldVisit) -> void:
	visit = v
	room_id = id
	from_town = ""
	GameConfig.parade = false
	await _cover(tree, WorldDefs.settlement(v.town)["name"], ROOM, v.map)


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--room="):
			room_id = a.get_slice("=", 1)
		elif a.begins_with("--room-from="):
			from_town = a.get_slice("=", 1)
	lay = RoomLayouts.room(room_id, from_town)
	if visit:
		visit.furnish(lay)
		HdField.time_of_day = visit.part_of_day()
	place_range = 2.6
	GameConfig.siege_mode = false
	GameConfig.hd_scene = true
	GameConfig.apply_light_quality()
	terrain = RoomFloor.new()
	terrain.setup_layout(lay)
	add_child(terrain)
	terrain.build()
	TownKit.material().set_shader_parameter("snow", 0.0)
	TownKit.material().set_shader_parameter("indoor", 1.0)
	var b := RoomBuilder.build(lay, terrain)
	add_child(b)
	for n in b.get_children():
		for m in n.find_children("*", "MeshInstance3D", false, false):
			if n.name == "roof":
				_roof.append(m)
			elif (n.name as String).begins_with("wall_"):
				_walls[(n.name as String).right(1)] = m
	terrain.occluder_materials.append(TownKit.material())
	_build_light()
	_build_actors()
	_build_people()
	_build_ui()
	if visit:
		visit.ui = WorldRoomUi.new(visit)
		add_child(visit.ui)
	apply_light()
	GameConfig.light_quality_changed.connect(apply_light)
	add_child(RoomDoor.make("離開", Vector3(0, 0, float(lay["d"]) * 0.5 - 0.4), 2.4, leave))
	for e: Array in lay.get("npcs", []):
		# [外觀, 稱呼, x, z, 面向, 說的話, 搭話時做什麼（不寫就只說那句話）]
		var f := TownFolk.new()
		f.terrain = terrain
		var path: Array[Vector3] = [at(Vector2(e[2], e[3]))]
		if f.setup(e[0], path, e[4], RandomNumberGenerator.new(), lay["nation"], int(e[2] * 3 + e[3] * 5) + 40):
			add_child(f)
		else:
			f.free()
		add_child(RoomDoor.make("與%s交談" % e[1], path[0], 2.2, e[6] if e.size() > 6 else toast.bind("%s：「%s」" % [e[1], e[5]], 5.0)))
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not " ".join(OS.get_cmdline_user_args()).contains("--town-shot="):
		toast("%s　走到門口按 %s 離開、Esc 選單" % [lay["name"], InputBindings.key_text("interact")], 5.0)


func _exit_tree() -> void:
	super()
	TownKit.material().set_shader_parameter("indoor", 0.0)


func leave() -> void:
	if visit:
		visit.leave()
	elif from_town == "":
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	else:
		TownScene.enter(get_tree(), from_town)


func _build_light() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.018, 0.016, 0.020)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	add_child(sun)


## 室內的光：很弱的環境光、一道從門口斜上方來的補光（讓北牆和人物看得清楚），主要靠壁爐、火塘、吊燈
func apply_light() -> void:
	var q := GameConfig.light_quality
	var lit := q != GameConfig.LightQuality.SIMPLE
	var film := q == GameConfig.LightQuality.CINEMA
	var post := GameConfig.postfx_enabled
	var t: Array = LIGHT[HdField.time_of_day]
	var gain: float = lay.get("bright", 1.0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.ambient_light_color = t[0]
	env.ambient_light_energy = t[1] * gain * (1.0 if lit else 1.8)
	env.tonemap_mode = Environment.TONE_MAPPER_ACES if film else (Environment.TONE_MAPPER_FILMIC if lit else Environment.TONE_MAPPER_LINEAR)
	env.tonemap_exposure = 1.25 if film else 1.1
	env.tonemap_white = 4.0 if film else 2.2
	env.adjustment_enabled = lit
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 1.0
	env.glow_enabled = post and lit
	env.glow_intensity = 0.7
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 1.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.ssao_enabled = post and film
	env.ssao_radius = 0.8
	env.ssao_intensity = 2.0
	sun.rotation_degrees = Vector3(-54.0, 28.0, 0.0)
	sun.light_color = t[2]
	sun.light_energy = t[3] * gain
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.0
	sun.shadow_blur = 1.2
	sun.directional_shadow_max_distance = 60.0
	TownKit.material().set_shader_parameter("window_glow", Vector3(t[4].r, t[4].g, t[4].b))
	cam_rig.apply_postfx(post)
	_vignette.visible = post and lit


func _build_actors() -> void:
	cam_rig = OrbitFollowCamera.new()
	cam_rig.name = "CameraRig"
	cam_rig.terrain = terrain
	cam_rig.distance = 11.5
	cam_rig.pitch_deg = 30.0
	cam_rig.max_distance = 20.0
	cam_rig.far_clear = 26.0
	add_child(cam_rig)
	_build_player()


func _process(delta: float) -> void:
	super(delta)
	_cutaway()


func _cutaway() -> void:
	var c := cam_rig.camera.global_position
	var w: float = lay["w"] * 0.5
	var d: float = lay["d"] * 0.5
	var out := {"n": c.z < -d, "s": c.z > d, "w": c.x < -w, "e": c.x > w}
	for s: String in _walls:
		var m: MeshInstance3D = _walls[s]
		if m.visible != out[s]:
			continue
		m.visible = not out[s]
		for f in m.get_parent().find_children("*", "GPUParticles3D", true, false):       # 牆上的火把一起收；燈光留著，不然一轉鏡頭房間就變暗
			(f as GPUParticles3D).visible = m.visible
	# 人字屋頂越靠中間越高
	var eave: float = lay["h"] + float(lay.get("rise", 0.0)) * clampf(1.0 - absf(c.x) / w, 0.0, 1.0)
	for m in _roof:
		m.visible = c.y < eave


func to_menu() -> void:
	if visit:
		visit.drop()
	super()


func _menu_rows(menu: TownMenu, _box: VBoxContainer) -> void:
	if visit:
		menu.add_button("離開，回到大地圖", leave)
	elif from_town != "":
		menu.add_button("離開，回到%s" % TownLayouts.card(from_town)["name"], leave)
