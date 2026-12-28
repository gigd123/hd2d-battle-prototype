class_name TownScene
extends Node3D
## 可以走進去的城鎮、城堡、村莊（走動與外觀；領主大廳與旅店進得去，見 RoomScene；從大地圖走進來時店門口能買賣、徵兵，見 WorldVisit）。
## 地形、鏡頭、玩家、馬、光影都跟戰場同一套，沒有 BattleManager。格局在 TownLayouts，建築零件在 TownPartsA。
## 進場：TownScene.enter(tree, 格局 id)。之後大地圖的進城按鈕也呼叫這個。
## 開發用：直接開 res://scenes/settlement.tscn，參數 --town=a_castle、--time=dusk，截圖參數跟戰場相同；
##   --town-shot=x,y,z 把玩家放在這個位置（世界座標），不顯示操作說明

const SCENE := "res://scenes/settlement.tscn"
const PLACE_RANGE := 6.0
const TIME_NAMES := {"day": "白天", "dusk": "黃昏", "night": "夜晚"}

static var layout_id := "a_town"
static var back := {}                # 進室內以前的位置：{"id", "at", "horse", "heading"}，出來時站回原地

static var visit: WorldVisit = null    # 從大地圖走進來的那一趟（null = 從選單進來），室內也用這一個

var place_range := PLACE_RANGE

var lay: Dictionary
var terrain: TownTerrain
var cam_rig: OrbitFollowCamera
var player: PlayerController
var horse: Horse
var sun: DirectionalLight3D
var env: Environment
var _place: Label
var _prompt: Label
var _toast: Label
var _toast_t := 0.0
var _menu: Control = null
var _vignette: CanvasLayer
var _time0 := HdField.time_of_day     # 離開時還原，不影響戰場的時段


## 進某一座據點（或室內格局，見 RoomLayouts）
static func enter(tree: SceneTree, id: String) -> void:
	if RoomLayouts.ROOMS.has(id):
		RoomScene.enter_room(tree, id)
		return
	visit = null
	layout_id = id
	GameConfig.parade = false
	await _cover(tree, TownLayouts.layout(id)["name"], SCENE)


static func visit_town(tree: SceneTree, id: String, v: WorldVisit, keep: Node = null) -> void:
	visit = v
	layout_id = id
	GameConfig.parade = false
	await _cover(tree, WorldDefs.settlement(v.town)["name"], SCENE, keep)


## 場景要現場蓋，先蓋一張「讀取中」再換場景。keep = 只從場景樹拿下來、不刪掉的舊場景（大地圖，見 WorldVisit）
static func _cover(tree: SceneTree, title: String, scene: String, keep: Node = null) -> void:
	var cover := CanvasLayer.new()
	cover.layer = 100
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.08, 0.1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.add_child(bg)
	var l := Label.new()
	l.text = "前往%s…" % title
	l.add_theme_font_size_override("font_size", 30)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.add_child(l)
	tree.root.add_child(cover)
	for i in 2:
		await tree.process_frame
	tree.paused = false
	if keep:
		keep.get_parent().remove_child(keep)
	tree.change_scene_to_file(scene)
	for i in 3:
		await tree.process_frame
	cover.queue_free()


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			layout_id = a.get_slice("=", 1)
		elif a.begins_with("--tribe="):
			TownBuilder.tribe = a.get_slice("=", 1)
	lay = TownLayouts.layout(layout_id)
	var stalls := []
	if visit:
		stalls = visit.stalls(lay)
		lay = visit.street(lay)
		HdField.time_of_day = visit.part_of_day()
	HdField.over = lay.get("look", {})
	GameConfig.siege_mode = false
	GameConfig.hd_scene = true             # 這裡只有新美術
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	GameConfig.apply_light_quality()
	terrain = TownTerrain.new()
	terrain.setup_layout(lay)
	add_child(terrain)
	terrain.build()
	terrain.set_hd_look(true)
	TownKit.material().set_shader_parameter("snow", 1.0 if lay.get("snow", false) else 0.0)
	add_child(TownBuilder.build(lay, terrain))
	terrain.occluder_materials.append(TownKit.material())
	_build_light()
	_build_actors()
	_build_people()
	_build_doors()
	for e: Array in stalls:
		var d := RoomDoor.make(e[0], at(e[1]), WorldVisit.STALL_REACH, e[2])
		d.mounted_ok = e[3]
		add_child(d)
	_build_npcs()
	_build_ui()
	_build_visit()
	apply_light()
	GameConfig.light_quality_changed.connect(apply_light)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not " ".join(OS.get_cmdline_user_args()).contains("--town-shot="):
		toast("%s　WASD 走動、滑鼠轉鏡頭、滾輪遠近、靠近馬按 %s 上馬、Esc 選單" % [lay["name"], InputBindings.key_text("interact")], 7.0)


func _exit_tree() -> void:
	HdField.time_of_day = _time0
	HdField.over = {}
	TownKit.material().set_shader_parameter("occl_target", Vector3(0, -1000, 0))


func at(p: Vector2, up := 0.0) -> Vector3:
	var w := TownLayouts.at(lay, p)
	w.y = terrain.get_height(w.x, w.z) + up
	return w


# ---------------------------------------------------------------------------
func _build_light() -> void:
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = preload("res://shaders/sky_clouds.gdshader")
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	add_child(sun)


func apply_light() -> void:
	HdField.apply_light(env, sun, terrain.terrain_type, GameConfig.light_quality, GameConfig.postfx_enabled)
	if lay.get("snow", false):
		env.fog_density *= 0.55                # 雪地戰場的霧在街上太重
	# 太陽從玩家進門時的左後方來，主街兩側的門面才受光
	sun.rotation_degrees.y = float(lay["sun"])
	cam_rig.apply_postfx(GameConfig.postfx_enabled)
	_vignette.visible = GameConfig.postfx_enabled and GameConfig.light_quality != GameConfig.LightQuality.SIMPLE


func _build_actors() -> void:
	cam_rig = OrbitFollowCamera.new()
	cam_rig.name = "CameraRig"
	cam_rig.terrain = terrain
	cam_rig.max_distance = 32.0
	cam_rig.far_clear = 45.0
	add_child(cam_rig)
	var face := (lay["face"] as Vector2).normalized()
	horse = Horse.new()
	horse.name = "Horse"
	horse.terrain = terrain
	add_child(horse)
	horse.collision_mask |= TownKit.HORSE_LAYER
	horse.teleport(at(lay["horse"], 0.1), atan2(face.x, face.y))
	_build_player()


func _build_player() -> void:
	var face := (lay["face"] as Vector2).normalized()
	player = PlayerController.new()
	player.name = "Player"
	player.terrain = terrain
	player.horse = horse
	player.cam_rig = cam_rig
	player.peaceful = true
	player.spawn_point = at(lay["spawn"], 0.1)
	add_child(player)
	player.global_position = player.spawn_point
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--town-shot="):
			var v := a.get_slice("=", 1).split_floats(",")
			player.global_position = Vector3(v[0], maxf(terrain.get_height(v[0], v[2]), v[1]) + 0.1, v[2])
	player.facing = Vector3(face.x, 0, face.y)
	if GameConfig.setup.player_hero:
		player.set_hero(true)               # 以孤鴻出戰時，城鎮裡走的也是孤鴻（不戴盔）
	if horse:
		horse.set_owner_player(player)
	cam_rig.target = player
	cam_rig.yaw = atan2(-face.x, -face.y)
	cam_rig.set("_focus", player.global_position)


## 進得去的門：領主大廳，城鎮另外有旅店（RoomLayouts.doors）
func _build_doors() -> void:
	for d: Dictionary in RoomLayouts.doors(lay):
		add_child(RoomDoor.make("進入%s" % d["text"], at(d["at"]), 3.2, _go_in.bind(d["room"])))
	if back.get("id", "") == lay["id"]:
		player.global_position = back["at"]
		horse.teleport(back["horse"], back["heading"])
		player.facing = back["face"]
		cam_rig.yaw = atan2(-player.facing.x, -player.facing.z)
		cam_rig.set("_focus", player.global_position)
	back = {}


func _go_in(room: String) -> void:
	back = {"id": lay["id"], "at": player.global_position, "face": -cam_rig.flat_forward(), "horse": horse.global_position, "heading": horse.heading}
	if visit:
		visit.go_in(get_tree(), room)
		return
	RoomScene.enter_room(get_tree(), room, lay["id"])


func _build_people() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(lay["id"])
	var folk := rng.seed % 60               # 第幾個居民，每座據點從不同的數字開始
	for e: Array in lay["people"]:
		var path: Array[Vector3] = []
		for p: Vector2 in e[1]:
			path.append(at(p))
		var f := TownFolk.new()
		f.terrain = terrain
		f.player = player
		folk += int(e[0] == "folk")
		if f.setup(e[0], path, e[2] if e.size() > 2 else Vector2.ZERO, rng, lay["nation"], folk):
			add_child(f)
		else:
			f.free()                       # 舊美術沒有圖：不放進場景的要自己釋放
	for h: Array in lay["horses"]:
		var bs := GameConfig.baked_set(h[3] if h.size() > 3 else "horse")
		if bs == null:
			continue
		var t := TownHorse.new()
		t.setup(bs, at(Vector2(h[0], h[1])), deg_to_rad(h[2]), rng.randf() * 5.0)
		add_child(t)


## 可以搭話的人（室內的領主、管事、老闆；從大地圖走進村莊時的村長）
func _build_npcs() -> void:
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


## 拴在馬廄、門口的馬（只有畫面＋碰撞）
class TownHorse extends StaticBody3D:
	var _vis: LayeredActorVisual
	var _set: BakedSpriteSet
	var _t := 0.0

	func setup(bs: BakedSpriteSet, p: Vector3, heading: float, t: float) -> void:
		_set = bs
		_t = t
		position = p
		rotation.y = heading
		_vis = LayeredActorVisual.new()
		_vis.setup_main_baked(bs, ["horse", "front"] if bs.has_layer("front") else ["horse"], Color(0.42, 0.34, 0.26), 2.4)
		add_child(_vis)
		var s := BoxShape3D.new()
		s.size = Vector3(0.8, 1.7, 2.2)
		var cs := CollisionShape3D.new()
		cs.shape = s
		cs.position.y = 0.85
		add_child(cs)

	func _process(delta: float) -> void:
		_t += delta
		_vis.update_visual(global_position, Vector3(sin(rotation.y), 0, cos(rotation.y)), get_viewport().get_camera_3d(), _set.row_at_time("idle", _t))


# ---------------------------------------------------------------------------
# 畫面文字與 Esc 選單
# ---------------------------------------------------------------------------
func _label(parent: Node, y_anchor: float, y: float, size: int, c: Color) -> Label:
	var l := Label.new()
	l.anchor_left = 0.5
	l.anchor_right = 0.5
	l.anchor_top = y_anchor
	l.anchor_bottom = y_anchor
	l.offset_left = -500
	l.offset_right = 500
	l.offset_top = y
	l.offset_bottom = y + size * 1.6
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	parent.add_child(l)
	return l


func _build_ui() -> void:
	_vignette = CanvasLayer.new()
	_vignette.layer = -1
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/vignette.gdshader")
	m.set_shader_parameter("strength", 0.42 * HdField.mood)
	r.material = m
	_vignette.add_child(r)
	add_child(_vignette)
	var ui := CanvasLayer.new()
	ui.name = "UI"
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)
	_toast = _label(ui, 0.0, 28, 20, Color(1, 1, 1))
	_place = _label(ui, 1.0, -120, 26, Color(1.0, 0.88, 0.60))
	_prompt = _label(ui, 1.0, -76, 20, Color(1.0, 0.95, 0.75))


func toast(t: String, sec := 3.0) -> void:
	_toast.text = t
	_toast_t = sec


## 玩家附近的地點（沒有回傳空字典）
func place_near() -> Dictionary:
	var best := {}
	var bd := place_range
	for p: Array in lay["places"]:
		var d := at(Vector2(p[1], p[2])) - player.global_position
		if absf(d.y) > 3.5 and p[0] != "城牆走道":
			continue
		d.y = 0.0
		if d.length() < bd:
			bd = d.length()
			best = {"name": p[0], "note": p[3]}
	return best


func _process(delta: float) -> void:
	_toast_t -= delta
	_toast.visible = _toast_t > 0.0
	var pl := place_near()
	_place.text = "" if pl.is_empty() else (pl["name"] + ("" if pl["note"] == "" else "（%s）" % pl["note"]))
	_prompt.text = Interaction.prompt(player)
	var vp: Vector3 = horse.visual_position() if player.mounted else player.visual_position()
	terrain.set_occlusion_target(vp + Vector3(0, 1.9 if player.mounted else 1.0, 0))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu"):
		_open_menu()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _open_menu() -> void:
	if _menu != null:
		return
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_menu = TownMenu.new()
	(_menu as TownMenu).town = self
	get_node("UI").add_child(_menu)


func close_menu() -> void:
	if _menu != null:
		_menu.queue_free()
		_menu = null
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## 從大地圖走進來：換上自己的裝備，視窗用大地圖的
func _build_visit() -> void:
	if visit:
		visit.dress(player)
		visit.ui = WorldRoomUi.new(visit)
		add_child(visit.ui)


func to_menu() -> void:
	if visit:
		visit.drop()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


## Esc 選單中間那幾列：換一座據點、換部落旗。室內改成「離開」
func _menu_rows(menu: TownMenu, box: VBoxContainer) -> void:
	if visit:
		menu.add_button(visit.way_out(), visit.to_map)
		return
	TownScene.pick_rows(box, 20, func(id: String): TownScene.enter(get_tree(), id), lay["id"])
	if lay.has("culture"):
		var now := TownBuilder.tribe_of(lay)
		menu.add_button("部落旗幟：%s" % TribeFlags.TRIBES[now]["name"], func():
			var ids := TribeFlags.TRIBES.keys().filter(func(t: String) -> bool: return TribeFlags.TRIBES[t]["culture"] == lay["culture"])
			TownBuilder.tribe = ids[(ids.find(now) + 1) % ids.size()]
			TownScene.enter(get_tree(), lay["id"]))


static var _pick := ""               # 選單現在看哪一國

## 選一座據點：上面一排選國家，下面城鎮、城堡、村莊各一區，太多就換行。here = 現在這座，不能按
static func pick_rows(parent: Control, font: int, cb: Callable, here := "") -> void:
	var by := {}                      # 國家名稱 → 種類 → [編號, 名稱, 說明]
	for id: String in TownLayouts.FILES:
		var c := TownLayouts.card(id)
		if not by.has(c["group"]):
			by[c["group"]] = {}
		if not by[c["group"]].has(c["kind"]):
			by[c["group"]][c["kind"]] = []
		by[c["group"]][c["kind"]].append([id, c["name"], c["note"]])
		if id == here:
			_pick = c["group"]
	for id: String in RoomLayouts.ROOMS:                # 室內：每國的大廳與旅店
		var g: String = TownStyle.S[RoomLayouts.ROOMS[id]["nation"]]["name"]
		if by.has(g):
			if not by[g].has("室內"):
				by[g]["室內"] = []
			by[g]["室內"].append([id, (RoomLayouts.ROOMS[id]["name"] as String).get_slice("・", 1), ""])
	if not by.has(_pick):
		_pick = by.keys()[0]
	var tabs := HFlowContainer.new()
	var body := VBoxContainer.new()
	for box: Control in [tabs, body]:
		box.custom_minimum_size.x = font * 44.0
		parent.add_child(box)
	var fill := func() -> void:
		for n in body.get_children():
			n.queue_free()
		for kind: String in by[_pick]:
			var row := HBoxContainer.new()
			body.add_child(row)
			var t := Label.new()
			t.text = kind
			t.add_theme_font_size_override("font_size", font)
			t.custom_minimum_size.x = font * 3.0
			row.add_child(t)
			var flow := HFlowContainer.new()
			flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(flow)
			for e: Array in by[_pick][kind]:
				var b := _pick_button(flow, e[1], font)
				b.tooltip_text = e[2]
				b.disabled = e[0] == here
				b.pressed.connect(cb.bind(e[0]))
	var g := ButtonGroup.new()
	for nm: String in by:
		var b := _pick_button(tabs, nm, font)
		b.toggle_mode = true
		b.button_group = g
		b.button_pressed = nm == _pick
		b.pressed.connect(func() -> void:
			_pick = nm
			fill.call())
	fill.call()


static func _pick_button(parent: Control, text: String, font: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(font * 4.2, font * 1.9)
	b.add_theme_font_size_override("font_size", font)
	parent.add_child(b)
	return b


class TownMenu extends Control:
	var town: TownScene
	var _box: VBoxContainer

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var bg := ColorRect.new()
		bg.color = Color(0, 0, 0, 0.5)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
		var c := CenterContainer.new()
		c.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(c)
		_box = VBoxContainer.new()
		_box.add_theme_constant_override("separation", 10)
		c.add_child(_box)
		_fill()

	func _fill() -> void:
		for n in _box.get_children():
			n.queue_free()
		var t := Label.new()
		t.text = town.lay["name"]
		t.add_theme_font_size_override("font_size", 30)
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_box.add_child(t)
		add_button("繼續", town.close_menu)
		town._menu_rows(self, _box)
		add_button("時段：%s" % TownScene.TIME_NAMES[HdField.time_of_day], func():
			var ks := TownScene.TIME_NAMES.keys()
			HdField.time_of_day = ks[(ks.find(HdField.time_of_day) + 1) % ks.size()]
			town.apply_light()
			_fill())
		add_button("光影畫質：%s" % GameConfig.LIGHT_NAMES[GameConfig.light_quality], func():
			GameConfig.cycle_light_quality()
			_fill())
		add_button("回初始選單", town.to_menu)

	func add_button(text: String, cb: Callable) -> void:
		var b := Button.new()
		b.text = text
		b.custom_minimum_size = Vector2(340, 46)
		b.add_theme_font_size_override("font_size", 20)
		b.pressed.connect(cb)
		_box.add_child(b)

	func _input(event: InputEvent) -> void:
		if event.is_action_pressed("menu"):
			get_viewport().set_input_as_handled()
			town.close_menu()
