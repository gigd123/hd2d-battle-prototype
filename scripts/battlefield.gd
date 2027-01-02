class_name Battlefield
extends Node3D
## 戰場主場景：組裝地形、光影、相機。
## 所有原型功能都在同一個戰場內疊加測試（研究報告建議），而不是做獨立展示。

var terrain: BattleTerrain
var cam_rig: OrbitFollowCamera
var world_env: WorldEnvironment
var sun: DirectionalLight3D
var horse: Horse
var player: PlayerController
var hud: BattleHUD
var debug_draw: DebugDraw
var battle: BattleManager
var parade: TroopParade = null          # 兵種閱兵場才有
var wtest: WeaponTest = null            # 測試武器的場景才有
var siege_map: SiegeMap = null          # 攻城戰時才有
var siege_lay: SiegeLayout = null       # 這座城的攻城配置（攻城戰時才有）

## 每方士兵人數（總人數 = 2 倍）
@export var soldiers_per_team := 50

## 壓力測試模式：不建立玩家輸入，相機自動繞場
var stress_mode := false
## 這場的戰鬥設定（GameConfig.setup）；攻城戰、壓力測試、展示腳本沿用舊的固定佈陣，為 null
var setup: BattleSetup = null
## 觀戰：設定裡沒有玩家（玩家節點存在但隱藏、不參戰）
var spectator := false
var menus: BattleMenus


func _ready() -> void:
	GameConfig.street = GameConfig.street_next
	GameConfig.street_next = null
	if GameConfig.street == null and GameConfig.siege_mode and "--streets" in OS.get_cmdline_user_args():
		GameConfig.street = GameConfig.fresh_street()
	var raid := {}                      # 沒有城牆的據點（村莊戰）、城鎮的街道戰：規則照野戰，地形、佈陣、電腦指揮換成據點的
	if GameConfig.raid_mode():
		var l := TownLayouts.layout(GameConfig.siege_id)
		raid = TownBattleTerrain.street_layout(l) if GameConfig.street_mode() else TownBattleTerrain.battle_layout(l)
		setup = GameConfig.raid_setup()
		GameConfig.terrain_type = setup.terrain_type
		spectator = setup.player_side < 0
	elif not (stress_mode or GameConfig.siege_mode or GameConfig.legacy_layout):
		if GameConfig.weapon_test != "":
			wtest = WeaponTest.new()
			add_child(wtest)
			if GameConfig.weapon_test == "yard":
				parade = wtest
			setup = wtest.make_setup()
		elif GameConfig.parade:
			parade = TroopParade.new()
			setup = parade.make_setup()
			add_child(parade)
		else:
			setup = GameConfig.setup
		GameConfig.battle_seed = setup.seed_value
		GameConfig.terrain_type = setup.terrain_type
		spectator = setup.player_side < 0
	seed(GameConfig.battle_seed)
	# 電腦跟不上時最多一幀補 3 個物理步（預設 8）：寧可遊戲時間稍微變慢，也不要越補越卡的連鎖延遲
	Engine.max_physics_steps_per_frame = 3
	var walls := GameConfig.siege_walls()
	if walls:
		siege_lay = GameConfig.siege_layout()
	var town := {}                      # 攻打的是可走動的據點：地形與城內建築用它的格局
	if siege_lay and siege_lay.has_town():
		town = siege_lay.town_layout()
		terrain = SiegeTownTerrain.new()
	elif not raid.is_empty():
		town = raid
		terrain = TownBattleTerrain.new()
	else:
		terrain = BattleTerrain.new()
	HdField.over = town.get("look", {})          # 據點自己的草木、光、天空（荒漠）；沒寫的照一般戰場
	terrain.name = "Terrain"
	terrain.seed_value = GameConfig.battle_seed
	terrain.terrain_type = GameConfig.terrain_type
	if not raid.is_empty():
		(terrain as TownBattleTerrain).setup_layout(raid)
	elif setup:
		terrain.size_m = setup.resolved_map_size()
		terrain.clear_field = parade != null
		terrain.tree_share = setup.tree_share
		if parade == null and wtest == null:
			terrain.field = FieldLayout.create(setup.terrain_type, setup)
	if GameConfig.siege_mode and GameConfig.siege_side < 0:
		GameConfig.siege_side = 0
		_show_side_picker()
	if walls:
		terrain.terrain_type = BattleTerrain.Type.PLAINS
		if terrain is SiegeTownTerrain:
			(terrain as SiegeTownTerrain).setup_siege(siege_lay, town)
		else:
			terrain.siege_layout = true
			terrain.siege_at = Vector2(siege_lay.mid_x(), siege_lay.gate_z)
		terrain.moat_x = siege_lay.moat.get("x", Vector2.ZERO)
	add_child(terrain)
	terrain.build()
	if parade:
		parade.build_labels(terrain)
	_update_hd_scene()
	# 比玩家、馬先接上：它們重建畫面時要已經知道這個場景用不用新美術
	GameConfig.art_mode_changed.connect(_on_art_changed)
	GameConfig.light_quality_changed.connect(apply_postfx)
	if not town.is_empty():
		TownKit.material().set_shader_parameter("snow", 1.0 if town.get("snow", false) else 0.0)
		add_child(TownBuilder.build(town, terrain as TownTerrain))
		terrain.occluder_materials.append(TownKit.material())
	if terrain is TownTerrain:
		(terrain as TownTerrain).bake_decks()
	if terrain is TownBattleTerrain:
		# 草、樹、建築都照原本的高度放好了，才把屋頂疊上去（只影響箭矢與士兵查高度）
		(terrain as TownBattleTerrain).build_nav()
		(terrain as TownBattleTerrain).raise_roofs()
	if walls:
		siege_map = SiegeMap.new()
		siege_map.name = "Siege"
		add_child(siege_map)
		siege_map.build(terrain, siege_lay)
		siege_map.set_hd_look(GameConfig.hd_scene)

	cam_rig = OrbitFollowCamera.new()
	cam_rig.name = "CameraRig"
	cam_rig.terrain = terrain
	add_child(cam_rig)

	if siege_map and GameConfig.siege_side == 1:
		_spawn_player_and_horse(Vector3(siege_lay.def_horse.x, 0, siege_lay.def_horse.y))
	elif siege_map:
		_spawn_player_and_horse(Vector3(siege_lay.att_player.x, 0, siege_lay.att_player.y))
	else:
		_spawn_player_and_horse(Vector3(-30, 0, 0))
	if siege_map:
		_place_player_for_siege()

	battle = BattleManager.new()
	battle.name = "BattleManager"
	battle.auto_charge_both = stress_mode
	add_child(battle)
	if setup and not spectator:
		player.configure(setup.player_side, setup.player_weapons)
		player.respawn_enabled = setup.player_respawn
		if setup.player_hero:
			player.set_hero(true)
	if walls and GameConfig.world_battle != null:      # 從大地圖來攻城：武器照平常帶的，倒下不重生
		player.configure(0, GameConfig.setup.player_weapons)
		player.respawn_enabled = false
		if GameConfig.setup.player_hero:
			player.set_hero(true)
	if GameConfig.world_battle != null and not spectator:
		WorldGear.dress(player, GameConfig.world_battle.world)
	battle.setup(terrain, null if (stress_mode or spectator) else player)
	battle.siege = siege_map
	if terrain is TownBattleTerrain:
		battle.town = BattleTownAI.new(battle, raid, (terrain as TownBattleTerrain).nav)
		if GameConfig.street_mode():
			battle.town.att = GameConfig.street.attacker
			battle.town.hold = true
			battle.town.carry = GameConfig.street
	battle.set_renderer(make_renderer())
	battle.duel = GameConfig.world_battle is WorldDuel
	_spawn_soldiers()
	var mates := BattleCompanions.start(battle, GameConfig.world_battle) if GameConfig.world_battle != null else null
	if mates:
		add_child(mates)
	if setup and not spectator:
		_place_player_for_setup()
	battle.battle_finished.connect(_on_battle_finished)
	battle.wall_lost.connect(_on_wall_lost)
	if GameConfig.street_mode() and not spectator:
		GameConfig.street.apply_player(player)
	battle.wave_arrived.connect(_on_wave)
	battle.siege_event.connect(func(t: String): if hud: hud.toast(t, 3.0))
	if not stress_mode and not spectator:
		horse.battle = battle
		player.battle = battle
		player.hit_landed.connect(_on_hit_landed)
		player.arrow_hit_confirmed.connect(func(p: Vector3, d: float, k: bool): hud.on_arrow_hit(p, d, k, player.last_arrow_crit))
		player.weapon_changed.connect(func(_n: String): hud.toast(HeroDefs.summary(player.hero_bow) if player.hero else WeaponDefs.summary(player.wdef), 3.0))
		player.died.connect(_on_player_died)
		player.slam_result.connect(func(t: String): hud.toast(t, 1.0))
		player.grew.connect(func(t: String): hud.toast(t, 2.5))
		# 人物成長：這一場的起點（騎士、英雄各一份；戰鬥中切換也各記各的）
		# 街道戰接著第一段記，不重新開始
		if not GameConfig.street_mode() or GameConfig.street.start_n[0] == 0:
			for k in ["knight", "hero"]:
				GameConfig.char_stats[k].begin_battle()

	if not stress_mode:
		var fx := CombatFX.new()
		fx.name = "CombatFX"
		add_child(fx)
		fx.setup(player, cam_rig, battle)
		var sfx := SkillFX.new()   # 戰吼、猛擊、重整號令的特效（只看不影響戰鬥）
		sfx.name = "SkillFX"
		sfx.setup(battle, null if spectator else player, cam_rig)
		sfx.voices = fx.voices
		add_child(sfx)
		var steps := BattleSteps.new()
		steps.name = "Steps"
		steps.battle = battle
		steps.player = null if spectator else player
		steps.voices = fx.voices
		add_child(steps)
		var crowd := BattleCrowd.new()
		crowd.name = "Crowd"
		crowd.battle = battle
		add_child(crowd)

	debug_draw = DebugDraw.new()
	debug_draw.name = "DebugDraw"
	debug_draw.player = player
	debug_draw.battle = battle
	add_child(debug_draw)

	hud = BattleHUD.new()
	hud.name = "HUD"
	hud.player = null if spectator else player
	hud.battle = battle
	hud.visible = not stress_mode
	add_child(hud)
	if mates:
		mates.hud = hud
	# 潰散、集結、指揮官倒下等士氣事件：合併、分級後顯示在事件欄與橫幅（BattleNews）
	hud.attach_news(0 if (spectator or player == null) else player.team, spectator or player == null)

	menus = BattleMenus.new()
	menus.name = "Menus"
	menus.battle = battle
	menus.player = null if (stress_mode or spectator) else player
	menus.setup = GameConfig.setup if GameConfig.world_battle != null else setup
	add_child(menus)

	apply_postfx()
	if spectator:
		cam_rig.toggle_spectate(battle_center())
		hud.toast("觀戰模式：雙方 AI 對打（滑鼠／滾輪調整鏡頭，Esc 暫停）", 5.0)
	elif wtest:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		hud.toast("Q 換武器，T 換攻擊距離，U 換單手、雙手、長柄，F 上下馬（下馬時鏡頭要往下看）\nEsc → 測試功能：換場景、離開", 8.0)
	elif parade:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		hud.toast("兵種閱兵場：一國一排，騎近看裝備說明（Esc → 測試功能可離開）", 6.0)
	elif stress_mode:
		cam_rig.auto_orbit = true
		cam_rig.distance = 38.0
		cam_rig.pitch_deg = 40.0
	else:
		if _picker == null:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if siege_map:
			var siege_name: String = town.get("name", "攻城戰")
			if GameConfig.siege_side == 0:
				hud.toast(Lang.t("{0}：你是攻方（{1} 人）。扛雲梯上牆、推攻城槌撞開城門" if GameConfig.world_battle != null else "{0}：你是攻方（{1} 人）。扛雲梯上牆、推攻城槌撞開城門（Esc → 測試功能可換守方）", [siege_name, battle.alive_count[0]]), 5.0)
			else:
				hud.toast(Lang.t("{0}：你是守方（{1} 人）。守住城牆與城門 10 分鐘" if GameConfig.world_battle != null else "{0}：你是守方（{1} 人）。守住城牆與城門 10 分鐘（Esc → 測試功能可換攻方）", [siege_name, battle.alive_count[0]]), 5.0)
		elif not raid.is_empty():
			var side := battle.town.role(setup.player_side)
			hud.toast(Lang.t("{0}{1}：你是{2}（{3} 人）。{4}" if GameConfig.world_battle != null else "{0}{1}：你是{2}（{3} 人）。{4}（Esc → 測試功能可換邊）", [raid["name"], "街道戰" if GameConfig.street_mode() else "", ["攻方", "守方"][side], battle.alive_count[setup.player_side], ["部隊等你下令，路不通會自己繞過房子", "部隊守在各個路口等你下令"][side]]), 6.0)
		else:
			hud.toast(Lang.t("場地：{0}　{1}（{2} m）　Esc 暫停／回選單", [terrain.type_name(), terrain.hint(setup.player_side if setup else -1), terrain.size_m]), 6.0)


func _spawn_player_and_horse(at: Vector3) -> void:
	# 馬先加入場景樹：同一物理步中馬先移動，騎手再對齊到馬
	horse = Horse.new()
	horse.name = "Horse"
	horse.terrain = terrain
	add_child(horse)
	var hp := at + Vector3(2.5, 0, 0)
	horse.teleport(Vector3(hp.x, terrain.get_height(hp.x, hp.z) + 0.1, hp.z), PI * 0.5)

	player = PlayerController.new()
	player.name = "Player"
	player.terrain = terrain
	player.horse = horse
	player.cam_rig = cam_rig
	player.spawn_point = Vector3(at.x, terrain.get_height(at.x, at.z) + 0.1, at.z)
	add_child(player)
	player.global_position = player.spawn_point
	horse.set_owner_player(player)
	player.facing = Vector3(1, 0, 0)
	cam_rig.target = player
	cam_rig.yaw = -PI * 0.5      # 從玩家背後看向戰場（+X 方向）
	if stress_mode or spectator:
		# 壓力測試／觀戰只有士兵：玩家與馬隱藏且不更新
		for n: Node3D in [player, horse]:
			n.visible = false
			n.process_mode = Node.PROCESS_MODE_DISABLED


func _unhandled_input(event: InputEvent) -> void:
	if menus and menus.is_open():
		return                         # 選單開著時 Esc 由 BattleMenus 處理（遊戲暫停中，這裡收不到）
	if event.is_action_pressed("menu"):
		if stress_mode:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		elif _picker == null:
			menus.toggle_pause()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("spectate") and not spectator:
		var on := cam_rig.toggle_spectate(battle_center())
		hud.toast("觀戰鏡頭（滾輪調整距離，V 返回）" if on else "回到玩家相機")
	elif _command_input(event):
		pass


# ---------------------------------------------------------------------------
# 測試功能（Esc 選單 →「測試功能」點選，沒有快捷鍵）。id 見 TestMenu.ITEMS
# 回傳 true = 場景會重新載入（選單要關掉）
# ---------------------------------------------------------------------------
func run_test(id: String) -> bool:
	if id.begins_with("siege:"):            # 攻打指定的城
		GameConfig.parade = false
		GameConfig.siege_mode = true
		GameConfig.siege_id = id.get_slice(":", 1)
		GameConfig.siege_side = -1
		_reload_scene()
		return true
	if id.begins_with("streets:"):          # 不打城牆，直接打那座城鎮的街道戰
		GameConfig.parade = false
		GameConfig.siege_mode = true
		GameConfig.siege_id = id.get_slice(":", 1)
		GameConfig.siege_side = maxi(GameConfig.siege_side, 0)
		GameConfig.street_next = GameConfig.fresh_street()
		_reload_scene()
		return true
	match id:
		"siege_engines":
			GameConfig.next_engine_kit()
			_reload_scene()
			return true
		"directions":
			GameConfig.cycle_direction_mode()
		"debug_draw":
			GameConfig.debug_draw = not GameConfig.debug_draw
		"sim_backend":
			GameConfig.sim_backend = GameConfig.SimBackend.GD if GameConfig.native_sim_enabled() else GameConfig.SimBackend.CPP
			_reload_scene()
			return true
		"soldier_backend":
			GameConfig.soldier_backend = 1 - GameConfig.soldier_backend
			GameConfig.art_mode_changed.emit()          # 新美術只支援 MultiMesh，玩家與馬的圖要跟著換
			restart_battle()
			hud.toast(Lang.t("士兵畫面後端：{0}", [GameConfig.backend_name()]))
		"postfx":
			GameConfig.postfx_enabled = not GameConfig.postfx_enabled
			apply_postfx()
		"billboard":
			GameConfig.full_billboard = not GameConfig.full_billboard
		"art":
			GameConfig.toggle_art_mode()
			restart_battle()
		"light":
			GameConfig.cycle_light_quality()
		"unit_layers":
			GameConfig.toggle_unit_layers()
			restart_battle()
		"archery_speed":
			CharacterStats.archery_arrow_speed = not CharacterStats.archery_arrow_speed
			hud.toast(Lang.t("弓術也加箭的飛行速度：{0}", ["開" if CharacterStats.archery_arrow_speed else "關"]))
		"reactions":
			GameConfig.reactions_enabled = not GameConfig.reactions_enabled
			_reload_scene()
			return true
		"horse_hp":
			GameConfig.horse_hp_enabled = not GameConfig.horse_hp_enabled
			_reload_scene()
			return true
		"hero":
			if player and not spectator:
				player.set_hero(not player.hero)
		"parade":
			if GameConfig.parade:
				GameConfig.parade = false
				_reload_scene()
			else:
				TroopParade.enter(get_tree())
			return true
		"weapon_yard", "weapon_fight", "weapon_off":
			GameConfig.siege_mode = false
			GameConfig.parade = false
			GameConfig.weapon_test = {"weapon_yard": "yard", "weapon_fight": "fight"}.get(id, "")
			_reload_scene()
			return true
		"next_terrain":
			GameConfig.parade = false
			GameConfig.siege_mode = false
			GameConfig.next_terrain()
			_reload_scene()
			return true
		"new_ground":                       # 場地不變，換一個版型與種子
			GameConfig.parade = false
			GameConfig.siege_mode = false
			GameConfig.setup.layout = FieldLayout.AUTO
			GameConfig.setup.ground = FieldLayout.AUTO
			GameConfig.setup.seed_value = randi() % 100000
			_reload_scene()
			return true
		"random_terrain":
			GameConfig.parade = false
			GameConfig.siege_mode = false
			GameConfig.random_terrain()
			_reload_scene()
			return true
		"siege":
			GameConfig.parade = false
			GameConfig.siege_mode = not GameConfig.siege_mode
			GameConfig.siege_side = -1
			_reload_scene()
			return true
		"siege_side":
			if GameConfig.siege_mode:
				GameConfig.siege_side = 1 if GameConfig.siege_side == 0 else 0
				GameConfig.keep_fresh_street()
				_reload_scene()
				return true
		"restart":
			menus._restart()
			return true
	return false


## 重新載入前先解除暫停：重載後這個節點會立刻離開場景樹，之後 get_tree() 會是 null
func _reload_scene() -> void:
	var tree := get_tree()
	if tree == null:
		return
	tree.paused = false
	tree.reload_current_scene()


static func make_renderer() -> SoldierRenderer:
	if GameConfig.soldier_backend == GameConfig.SoldierBackend.MULTIMESH:
		return MultiMeshSoldierRenderer.new()
	return SpriteSoldierRenderer.new()


func restart_battle() -> void:
	seed(GameConfig.battle_seed)
	battle.rng.seed = GameConfig.battle_seed
	battle.set_renderer(make_renderer())
	_spawn_soldiers()
	if player:
		player.hp = player.max_hp
		player.down_t = 0.0
		if horse and horse.dead:
			horse.revive()
		if siege_map:
			_place_player_for_siege()


func _spawn_soldiers() -> void:
	if siege_map:
		# 玩家永遠是陣營 0：當攻方時陣營 0 = 攻方（400 人），當守方時陣營 0 = 守方（200 人）
		battle.spawn_siege(0 if GameConfig.siege_side == 0 else 1, 400, 200, GameConfig.siege_armies)
	elif parade:
		battle.spawn_parade(parade)
	elif setup:
		battle.spawn_from_setup(setup)
	else:
		battle.spawn_armies(soldiers_per_team)


## 依設定放玩家：己方大軍後方中央、面向敵軍；騎馬開局直接在馬上
func _place_player_for_setup() -> void:
	var side := setup.player_side
	var p := parade.start_position() if parade else (battle.town.player_start(side) if battle.town else Vector3(battle.rear_x[side], 0, 0))
	p.y = terrain.get_height(p.x, p.z) + 0.1
	var west := side == 0 if battle.town == null else battle.town.role(side) == 0      # 從西往東打
	var fwd := Vector3(1, 0, 0) if west else Vector3(-1, 0, 0)
	player.spawn_point = p
	player.global_position = p
	player.velocity = Vector3.ZERO
	player.facing = fwd
	var hp := p + Vector3(0, 0, 2.5)
	horse.teleport(Vector3(hp.x, terrain.get_height(hp.x, hp.z) + 0.1, hp.z), atan2(fwd.x, fwd.z))
	cam_rig.yaw = -PI * 0.5 if west else PI * 0.5
	if setup.player_mounted:
		player.mount_instant()


## 攻城戰的玩家位置：攻方在大軍後方；守方站在第二道雲梯旁的牆頂，馬留在城內
func _place_player_for_siege() -> void:
	# 雲梯是 62° 的斜板，放寬玩家可走的坡度
	player.floor_max_angle = deg_to_rad(64.0)
	if GameConfig.siege_side == 1:
		var p := Vector3(siege_lay.def_player.x, siege_map.wall_top() + 0.1, siege_lay.def_player.y)
		player.spawn_point = p
		player.global_position = p
		player.facing = Vector3(-1, 0, 0)
		cam_rig.yaw = PI * 0.5           # 從城內看向城外（-X 方向）
	else:
		player.facing = Vector3(1, 0, 0)
		cam_rig.yaw = -PI * 0.5
	player.velocity = Vector3.ZERO


var _picker: CanvasLayer = null


## 攻城戰選邊畫面：暫停遊戲，選完重新載入
func _show_side_picker() -> void:
	_picker = CanvasLayer.new()
	_picker.layer = 20
	_picker.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_picker)
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.55)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_picker.add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.custom_minimum_size = Vector2(520, 0)
	box.position = Vector2(-260, -130)
	box.add_theme_constant_override("separation", 16)
	_picker.add_child(box)
	var title := Label.new()
	var open := GameConfig.raid_mode()
	title.text = "村莊戰：選擇陣營" if open else "攻城戰：選擇陣營"
	title.add_theme_font_size_override("font_size", 34)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	for side in [0, 1]:
		var b := Button.new()
		b.text = "攻城方（400 人：雲梯 ×3、攻城槌）" if side == 0 else "守城方（200 人：城牆、城門，撐 10 分鐘）"
		if open:
			b.text = [Lang.t("攻方（{0} 人）", [GameConfig.RAID_MEN[0]]), Lang.t("守方（{0} 人）", [GameConfig.RAID_MEN[1]])][side]
		b.add_theme_font_size_override("font_size", 22)
		b.custom_minimum_size = Vector2(520, 56)
		b.pressed.connect(func():
			GameConfig.siege_side = side
			get_tree().paused = false
			get_tree().reload_current_scene())
		box.add_child(b)
	var hint := Label.new()
	hint.text = "遊戲中按 Esc →「測試功能」可換邊或回到野戰"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true


# ---------------------------------------------------------------------------
# 部隊指揮（命令只寫入戰場管理器的佇列，下一個物理步才生效）
# ---------------------------------------------------------------------------
const SEL_KEYS := {
	"select_all": BattleManager.MASK_ALL, "select_inf": BattleManager.MASK_INF,
	"select_arc": BattleManager.MASK_ARC, "select_cav": BattleManager.MASK_CAV,
}
const FORM_KEYS := {
	"form_line": BattleManager.Form.LINE, "form_tight": BattleManager.Form.TIGHT,
	"form_loose": BattleManager.Form.LOOSE, "form_wedge": BattleManager.Form.WEDGE,
	"form_shieldwall": BattleManager.Form.SHIELDWALL,
}
## 自訂編隊 1～6（5～0 鍵）：按鍵先保留，功能之後做
const GROUP_KEYS := ["group_1", "group_2", "group_3", "group_4", "group_5", "group_6"]
const ADVANCE_STEP := 15.0
## 目前選取的兵種（BattleManager.MASK_*）
var sel_mask: int = BattleManager.MASK_ALL
var _marker: MeshInstance3D
var _marker_t := 0.0


func can_command() -> bool:
	return not stress_mode and not spectator and parade == null and player != null and not player.dead and battle != null


## 處理指揮按鍵；有處理就回傳 true
func _command_input(event: InputEvent) -> bool:
	if not event.is_pressed() or event.is_echo():
		return false
	for a in SEL_KEYS:
		if event.is_action_pressed(a):
			if not can_command():
				return true
			var m: int = SEL_KEYS[a]
			# Ctrl＋數字加選（Shift 已經是上下馬）
			if Input.is_key_pressed(KEY_CTRL) and m != BattleManager.MASK_ALL and sel_mask != BattleManager.MASK_ALL:
				sel_mask |= m
			else:
				sel_mask = m
			hud.toast(Lang.t("選取：{0}", [sel_name()]))
			return true
	for a in FORM_KEYS:
		if event.is_action_pressed(a):
			if can_command():
				battle.issue_formation(player.team, FORM_KEYS[a], sel_mask)
				var note := ""
				if FORM_KEYS[a] == BattleManager.Form.SHIELDWALL and battle.no_shield_count(player.team, sel_mask) > 0:
					note = "（沒有盾的步兵不能排盾牆，維持原本陣型）"
				hud.toast(Lang.t("{0}：{1}陣型{2}", [sel_name(), BattleManager.FORM_NAMES[FORM_KEYS[a]], note]))
			return true
	for g in GROUP_KEYS:
		if event.is_action_pressed(g):
			if can_command():
				hud.toast("自訂編隊尚未開放（按鍵先保留）")
			return true
	if event.is_action_pressed("skill_1"):
		if can_command() and battle.skills != null:
			var why := battle.skills.use_active(player.team)
			if why != "":
				hud.toast(why)
		return true
	if event.is_action_pressed("skill_3"):
		if can_command():
			hud.toast("技能 3 尚未設定", 1.0)
		return true
	if event.is_action_pressed("skill_2"):
		if can_command() and battle.skills != null:
			var msg := battle.skills.player_strike(player)
			if msg != "":
				hud.toast(msg, 1.0)
		return true
	if event.is_action_pressed("toggle_keep"):
		if can_command():
			var on := not battle.keep_on(player.team, sel_mask)
			battle.issue_keep(player.team, on, sel_mask)
			hud.toast(Lang.t("{0}：{1}", [sel_name(), "保持陣型（只打身邊的敵人）" if on else "自由接戰"]))
		return true
	if event.is_action_pressed("order_stand"):
		if can_command():
			var on := not battle.stand_on(player.team, sel_mask)
			battle.issue_stand(player.team, on, player.facing, sel_mask)
			hud.toast(Lang.t("{0}：{1}", [sel_name(), "堅守陣地！（不衝出去追擊，只打衝到身邊的敵人）" if on else "解除堅守（改回一般守位）"]))
		return true
	if event.is_action_pressed("order_mount"):
		if can_command():
			var mc := battle.mount_counts(player.team, sel_mask)
			if battle.on_foot_battle():
				hud.toast(Lang.t("攻城、守城時騎兵一律下馬步戰"))
			elif mc.x > 0:
				battle.issue_mount(player.team, false, sel_mask)
				hud.toast(Lang.t("{0}：下馬！（{1} 人，馬牽到後方）", [sel_name(), mc.x]))
			elif mc.y > 0:
				battle.issue_mount(player.team, true, sel_mask)
				hud.toast(Lang.t("{0}：上馬！（{1} 人）", [sel_name(), mc.y]))
			else:
				hud.toast(Lang.t("{0}：沒有可以下馬或上馬的騎兵", [sel_name()]))
		return true
	var t := player.team if player else 0
	if event.is_action_pressed("order_charge"):
		_order(BattleManager.Order.CHARGE, "衝鋒！")
	elif event.is_action_pressed("order_hold"):
		_order(BattleManager.Order.HOLD, "在此集結！", player.global_position if player else Vector3.ZERO)
	elif event.is_action_pressed("order_follow"):
		_order(BattleManager.Order.FOLLOW, "跟隨我！")
	elif event.is_action_pressed("order_move"):
		if can_command():
			var at := aim_point()
			_order(BattleManager.Order.MOVE, "移動到那裡！", at, _flat(at - player.global_position))
			_show_marker(at, Color(0.4, 0.8, 1.0))
	elif event.is_action_pressed("order_advance") or event.is_action_pressed("order_retreat"):
		if can_command():
			var back := event.is_action_pressed("order_retreat")
			battle.issue_advance(t, -ADVANCE_STEP if back else ADVANCE_STEP, Vector3.ZERO, sel_mask)
			hud.toast(Lang.t("{0}：{1} {2} 公尺", [sel_name(), "後退" if back else "前進", int(ADVANCE_STEP)]))
	elif event.is_action_pressed("order_attack"):
		if can_command():
			var at := aim_point()
			var s := battle.nearest_enemy_squad(t, at, 25.0)
			if s < 0:
				hud.toast("準心附近沒有敵軍")
			else:
				battle.issue_order(t, BattleManager.Order.ATTACK, at, Vector3.ZERO, sel_mask, s)
				hud.toast(Lang.t("{0}：攻擊那隊敵軍！", [sel_name()]))
				_show_marker(battle.squad_center[s], Color(1.0, 0.35, 0.25))
	else:
		return false
	return true


func _order(order: int, text: String, at := Vector3.ZERO, fwd := Vector3.ZERO) -> void:
	if not can_command():
		return
	if fwd.length() < 0.1:
		fwd = player.facing
	battle.issue_order(player.team, order, at, fwd, sel_mask)
	hud.toast(Lang.t("{0}：{1}", [sel_name(), text]))
	if order == BattleManager.Order.HOLD:
		_show_marker(at, Color(0.5, 1.0, 0.5))


func sel_name() -> String:
	if sel_mask == BattleManager.MASK_ALL:
		return "全軍"
	var parts: Array[String] = []
	if sel_mask & BattleManager.MASK_INF:
		parts.append("步兵")
	if sel_mask & BattleManager.MASK_ARC:
		parts.append("弓兵")
	if sel_mask & BattleManager.MASK_CAV:
		parts.append("騎兵")
	return Lang.list(parts, "＋")


static func _flat(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length() > 0.1 else Vector3.ZERO


## 畫面中央（準心）指到的地面點：沿相機視線往前步進，碰到地形高度就停；最遠 160 公尺
func aim_point() -> Vector3:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return player.global_position
	var vp := get_viewport().get_visible_rect().size
	var from := cam.project_ray_origin(vp * 0.5)
	var dir := cam.project_ray_normal(vp * 0.5)
	var p := from
	var step := 1.0
	var d := 0.0
	while d < 160.0:
		var q := p + dir * step
		if q.y <= terrain.get_height(q.x, q.z):
			p = q
			break
		p = q
		d += step
	p = terrain.clamp_to_map(p, 6.0)
	p.y = terrain.get_height(p.x, p.z)
	return p


## 目標點標記：一個貼地的圓環，幾秒後淡出
func _show_marker(at: Vector3, col: Color) -> void:
	if _marker == null:
		_marker = MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 1.6
		tm.outer_radius = 2.0
		tm.rings = 32
		_marker.mesh = tm
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.no_depth_test = true
		_marker.material_override = mat
		add_child(_marker)
	(_marker.material_override as StandardMaterial3D).albedo_color = col
	_marker.global_position = Vector3(at.x, terrain.get_height(at.x, at.z) + 0.15, at.z)
	_marker.visible = true
	_marker_t = 3.0


func _on_hit_landed(hits: int, dmg: float) -> void:
	hud.toast(Lang.t("命中 {0} 人　傷害 {1}", [hits, int(dmg)]), 0.8)


## 兩段式的城鎮：城牆失守，把剩下的人記下來，跳出換場畫面（電腦對打的批次測試直接接下去）
func _on_wall_lost(retreated: bool) -> void:
	var watch := GameConfig.setup.siege and GameConfig.setup.player_side < 0
	var c := StreetCarry.capture(battle, null if watch else player, retreated)
	c.spectator = watch
	if "--print-results" in OS.get_cmdline_user_args():
		print("[wall-result] " + JSON.stringify(c.wall.to_dict()))
		_enter_streets.call_deferred(c)
		return
	get_tree().create_timer(2.5).timeout.connect(func():
		if is_instance_valid(menus):
			menus.show_wall_lost(c, _enter_streets.bind(c)))


func _enter_streets(c: StreetCarry) -> void:
	GameConfig.street_next = c
	_reload_scene()


func _on_wave(t: int, n: int, left: int) -> void:
	if hud == null:
		return
	var mine := battle.player != null and battle.player.team == t
	hud.toast(Lang.t("我方援軍 {0} 人進場" if mine else "敵方援軍 {0} 人進場", [n]) + (Lang.t("，場外還有 {0} 人", [left]) if left > 0 else ""), 3.0)


func _on_battle_finished(winner: int) -> void:
	var grow_msg := _end_growth(winner)
	if GameConfig.world_battle != null:
		# 大地圖：分出勝負的這一刻就把傷亡寫回名冊並存檔（之後戰場上還會繼續打，不算）
		GameConfig.world_battle.finish(BattleResult.capture(battle))
	if hud:
		hud.toast(Lang.t("{0}！{1}", [battle.winner_text(winner), grow_msg]), 3.0)
	# 批次測試用：--print-results 在分出勝負時把結算文字印到主控台後結束
	if "--print-results" in OS.get_cmdline_user_args():
		print(menus.results_text())
		print("[battle-result] " + JSON.stringify(BattleResult.capture(battle).to_dict()))
		if GameConfig.death_stats:
			print("[death-stats] " + battle.death_stats_json())
		if siege_map:
			print("[rocks] 丟了、砸倒、砸到 = %s　剩 %d" % [siege_map.rocks.stats, siege_map.rocks.left])
			for c in siege_map.catapults:
				print("[catapult] 發射、砸城門、砸倒、砸到、誤傷 = %s　人手剩 %d" % [c.stats, c.crew_left()])
		get_tree().quit()
		return
	# 野戰、大地圖的攻城：稍等一下讓最後一擊演完，再跳結算畫面（測試用的攻城戰、壓力測試照舊只顯示提示）
	if (setup or GameConfig.world_battle != null) and menus:
		get_tree().create_timer(2.0).timeout.connect(func():
			if is_instance_valid(menus):
				menus.show_results()
				_maybe_results_shot())


## 人物成長：勝負經驗（有出手才算）、升級提示、寫存檔
func _end_growth(winner: int) -> String:
	if not GameConfig.growth_enabled or stress_mode:
		return ""
	var with_player := player != null and not spectator
	# 戰後全軍經驗池：每一方全軍擊殺經驗的 1 成，由那一方參戰的角色（玩家操作中的那一位、電腦主將）平分
	var pool := PackedFloat64Array([0.0, 0.0])
	if battle != null:
		for t in 2:
			var n := 0
			if with_player and player.team == t:
				n += 1
			if battle.lord_growth != null and battle.lord_growth.lord[t] >= 0:
				n += 1
			if n > 0:
				pool[t] = battle.kill_xp_side[t] * CharacterStats.XP_POOL_SHARE / float(n)
	if battle != null and battle.lord_growth != null:
		battle.lord_growth.finish(winner, pool)
	if not with_player:
		GameConfig.save_progress()
		return ""
	var msg := ""
	var active := "hero" if player.hero else "knight"
	for k in ["knight", "hero"]:
		var st: CharacterStats = GameConfig.char_stats[k]
		var up := st.gain_pool(pool[player.team]) if k == active else 0
		up += st.end_battle(winner == player.team)
		if up > 0 and k == ("hero" if player.hero else "knight"):
			msg = Lang.t("　升級！等級 {0}　技能點 +{1}", [st.level, up * CharacterStats.POINTS_PER_LEVEL])
	GameConfig.save_progress()
	return msg


## 開發用：--results-shot=路徑.png 在結算畫面出現後截圖並結束
func _maybe_results_shot() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--results-shot="):
			for k in 10:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(a.get_slice("=", 1))
			get_tree().quit()


## 玩家陣亡且不重生：改成觀戰鏡頭，看到分出勝負
func _on_player_died() -> void:
	if player.respawn_enabled:
		return
	if GameConfig.world_battle != null:
		# 等倒地動作演完再問；選單暫停時計時器也跟著停
		get_tree().create_timer(1.5, false).timeout.connect(func():
			if battle.winner == -1 and is_instance_valid(menus) and not menus.is_open():
				menus.show_downed())
	if cam_rig.spectating:
		return
	cam_rig.toggle_spectate(battle_center())
	hud.toast("你重傷倒下了" if GameConfig.world_battle != null else "你陣亡了，改為觀戰（Esc 暫停）", 4.0)


## 這個戰場要不要用新美術：美術選「新」。開場與切換美術時呼叫
func _update_hd_scene() -> void:
	GameConfig.hd_scene = GameConfig.art_mode == GameConfig.ArtMode.HD
	terrain.set_hd_look(GameConfig.hd_scene)
	if siege_map:
		siege_map.set_hd_look(GameConfig.hd_scene)
	# 新舊兩套光影的設定項目不同，整組重建才不會互相殘留
	if world_env:
		world_env.free()
		sun.free()
	_build_environment()
	_apply_terrain_environment()
	RenderingServer.directional_shadow_atlas_set_size(8192 if GameConfig.hd_scene else int(ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/size")), true)
	GameConfig.apply_light_quality()


func _on_art_changed() -> void:
	_update_hd_scene()
	apply_postfx()


func apply_postfx() -> void:
	var on := GameConfig.postfx_enabled
	var env := world_env.environment
	if GameConfig.hd_scene:
		HdField.apply_light(env, sun, terrain.terrain_type, GameConfig.light_quality, on)
		cam_rig.apply_postfx(on)
		_update_vignette(on)
		return
	_update_vignette(false)
	env.glow_enabled = on
	env.ssao_enabled = on
	env.fog_enabled = on
	cam_rig.apply_postfx(on)


## 畫面四角壓暗（新美術的復古感，HdField.mood）；在 HUD 底下，不會蓋到文字
var _vignette: CanvasLayer


func _update_vignette(on: bool) -> void:
	on = on and HdField.mood > 0.0 and GameConfig.light_quality != GameConfig.LightQuality.SIMPLE
	if _vignette == null and on:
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
	if _vignette != null:
		_vignette.visible = on


func _build_environment() -> void:
	# 自訂天空（漸層＋太陽＋飄動的像素風雲），鏡頭往上看時才不會一片空
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = preload("res://shaders/sky_clouds.gdshader")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.25
	env.glow_bloom = 0.02
	env.ssao_enabled = true
	env.fog_enabled = true
	env.fog_light_color = Color(0.78, 0.80, 0.86)
	env.fog_density = 0.002
	env.fog_sky_affect = 0.3
	world_env = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)

	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color(1.0, 0.94, 0.84)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	sun.rotation_degrees = Vector3(-50, -35, 0)
	add_child(sun)


## 依場地套用天空、霧與陽光
func _apply_terrain_environment() -> void:
	if GameConfig.hd_scene:
		HdField.apply_light(world_env.environment, sun, terrain.terrain_type, GameConfig.light_quality, GameConfig.postfx_enabled)
		return
	var e := terrain.environment_settings()
	var env := world_env.environment
	var sky_mat := env.sky.sky_material as ShaderMaterial
	sky_mat.set_shader_parameter("sky_top", e["sky_top"])
	sky_mat.set_shader_parameter("sky_horizon", e["horizon"])
	sky_mat.set_shader_parameter("ground_color", (e["horizon"] as Color).darkened(0.2))
	sky_mat.set_shader_parameter("cloud_cover", 0.6 if terrain.terrain_type == BattleTerrain.Type.SNOW else 0.45)
	env.fog_light_color = e["fog"]
	env.fog_density = e["fog_density"]
	env.ambient_light_energy = e["ambient"]
	sun.light_color = e["sun"]
	sun.light_energy = e["sun_energy"]
	# 太陽壓低一點，起伏的明暗比較明顯
	sun.rotation_degrees = Vector3(-38, -35, 0)


## 存活士兵的平均位置（觀戰鏡頭的繞場中心）；沒有士兵時用地圖中央
func battle_center() -> Vector3:
	var sum := Vector3.ZERO
	var n := 0
	for i in battle.count:
		if battle.state[i] != BattleManager.State.DEAD:
			sum += battle.pos[i]
			n += 1
	if n == 0:
		return Vector3(0, terrain.get_height(0, 0), 0)
	return sum / n


var _center_timer := 0.0


func _process(delta: float) -> void:
	if _marker and _marker.visible:
		_marker_t -= delta
		_marker.visible = _marker_t > 0.0
		var c := (_marker.material_override as StandardMaterial3D).albedo_color
		c.a = clampf(_marker_t, 0.0, 1.0) * 0.85
		(_marker.material_override as StandardMaterial3D).albedo_color = c
	if hud and can_command():
		hud.command_text = Lang.t("指揮（{0}）\n{1}", [sel_name(), battle.command_status(player.team, sel_mask)])
	elif hud:
		hud.command_text = parade.info_at(player.global_position) if parade else ""
	if hud and wtest:
		hud.command_text = wtest.info()
	# 遮擋淡化：玩家（或騎乘中的馬上騎士）被樹、岩石擋住時，擋住的部分變成點陣半透明
	if terrain and player and not stress_mode and not spectator:
		var vp: Vector3 = horse.visual_position() if player.mounted else player.visual_position()
		terrain.set_occlusion_target(vp + Vector3(0, 1.9 if player.mounted else 1.0, 0))
	# 觀戰中每半秒更新一次繞場中心，相機會平滑地跟著戰線移動
	if cam_rig and cam_rig.spectating and not stress_mode:
		_center_timer -= delta
		if _center_timer <= 0.0:
			_center_timer = 0.5
			cam_rig.auto_orbit_center = battle_center()
