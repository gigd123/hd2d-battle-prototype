extends Node3D
## 大地圖畫面（最小原型第 2 步）：顯示世界、滑鼠點擊移動、鏡頭、時間。規則都在 WorldState 與 WorldBattle，這裡只下命令與畫圖。
## 時間只在玩家移動中或按「等待」時流動，停下就暫停。
##
## 開發用啟動參數（直接開 res://scenes/world_map.tscn 時）：
##   --world-map=five_nations  開五國世界地圖　　--world-look=x,y,遠近  只移鏡頭（搭配 --world-shot，拍一張就結束；加 --world-overview 拍全圖，再加 --world-lords 拍領主位置，--world-sight=距離 換可見範圍、0 = 全部看得到；--world-hours=幾小時 先讓世界走一段）
##   --world-shot=檔案.png   走一小段後截圖並結束　　--world-new   不讀存檔、也不寫存檔

const BATTLE_SCENE := "res://scenes/battlefield.tscn"
const MENU_SCENE := "res://scenes/main_menu.tscn"
const HOURS_PER_SEC := 1.0                 # 一倍速時，現實 1 秒 = 遊戲幾小時
const SPEEDS := [1, 2, 4]
const PITCH := WorldMapArt.PITCH
const PICK_PX := 42.0                      # 滑鼠離軍隊、據點多近（畫面像素）算點到
const SEE := 1.6                           # 離鏡頭中心幾倍鏡頭距離以內的軍隊才畫
const DROP := 1.5                          # 再遠幾倍就放掉那支軍隊的節點
const SOON := 20.0                         # 快走進可見範圍的軍隊，圖先在背景讀
const PAN_SPEED := 55.0
const FAR := 130.0                          # 鏡頭最遠
const FAR_WIDE := 240.0                    # 五國地圖

var world: WorldState
var ui: WorldMapUi
var waiting := false
var speed_i := 0
var _acc := 0.0
var _cam: Camera3D
var _focus := Vector2.ZERO
var _follow := true
var _dist := 62.0
var _nodes := {}                           # 軍隊 id → 節點
var _prev := {}                            # 軍隊 id → 上一步的位置（兩步之間平滑顯示）
var _dest: MeshInstance3D
var _can_save := true
var _clock := 0.0
var _preload: BattlePreload                # 靠近敵軍時先讀那場戰鬥的圖
var _seen := {}                            # 現在看得到的軍隊 id（沒有開可見範圍時不用）
## 可見範圍（只有五國地圖）：-1 = 照規則（WorldState.sight），INF = 全部看得到，其他 = 試走時換著比較的距離。換場景也留著
static var sight_test := -1.0:
	set(r):
		sight_test = r
		WorldState.save_far = r != INF         # 全部看得到時遠處也要走得順，所以不省算
const TAGS_WITHIN := 95.0                  # 鏡頭比這個遠就不寫村莊名字，才不會擠在一起
var _village_tags: Array[Node] = []
var _towns := {}                          # 據點、村莊 id → 節點
var _held := {}                            # 據點 id → 畫面上現在是哪國的旗、有沒有寫「被圍攻」
var _warm := false                         # 領主的巡邏點都算好了


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--world-map="):
			WorldDefs.use(a.get_slice("=", 1))
		if a.begins_with("--world-sight="):
			sight_test = float(a.get_slice("=", 1)) if float(a.get_slice("=", 1)) > 0.0 else INF
	_can_save = not "--world-new" in args and DisplayServer.get_name() != "headless"
	GameConfig.hd_scene = GameConfig.art_mode == GameConfig.ArtMode.HD
	RenderingServer.directional_shadow_atlas_set_size(8192, true)      # 影子邊緣清楚，跟戰場一樣
	_preload = BattlePreload.new()
	_build_scene()
	ui = WorldMapUi.new()
	ui.view = self
	add_child(ui)
	var b: WorldBattle = GameConfig.world_battle
	GameConfig.end_world_battle()
	if b != null and b.done:
		_can_save = b.can_save
		_set_world(b.world)
		ui.show_report(b.report)
	else:
		var saved := WorldState.load_json(WorldState.save_path()) if _can_save else null
		_set_world(saved if saved else _fresh_world())
		ui.toast("讀取上次的進度" if saved else "地圖換成新版，舊進度不能用，重新開局" if _can_save and FileAccess.file_exists(WorldState.save_path()) else ("點地面移動，會自己繞路；M 看全圖，Esc 可以換出發的首都" if WorldDefs.grid else "點地面移動，點據點進城，點敵軍追上去開戰"), 4.0)
	for a in args:
		if a.begins_with("--world-shot="):
			_shot(a.get_slice("=", 1), args)


func _fresh_world() -> WorldState:
	var w := WorldState.new_game()
	if WorldEco.on() and _can_save:            # 聲望在存檔裡，本來就從 0 開始；等級、技能、熟練度是另一份檔，一起歸零（Leo 2026-12-27）
		GameConfig.char_stats["knight"].reset_growth()
		GameConfig.save_progress()
	WorldTribes.start(w, randi() if _can_save else 0)      # 截圖、檢查時固定，結果才會相同
	return w


func _set_world(w: WorldState) -> void:
	world = w
	world.asking = true
	waiting = false
	_acc = 0.0
	for n in _nodes.values():
		n.queue_free()
	_nodes.clear()
	_prev.clear()
	_seen.clear()
	_preload.reset()
	gear_changed()
	for p in world.parties:
		_prev[p["id"]] = p["pos"]
	_party_node(world.player())
	_show_owners()
	_follow = true
	_focus = world.player()["pos"]
	ui.show_town(world.player()["inside"])


## 軍隊的節點：第一次進到畫面附近才做，五國地圖有二十幾支，一次全載入會等很久
func _party_node(p: Dictionary) -> WorldMapParty:
	_preload.finish()
	var n := WorldMapParty.new()
	n.setup(p)
	add_child(n)
	_nodes[p["id"]] = n
	return n


## 據點換了主人就換旗、換名字的顏色；被圍攻的寫在名字上面
func _show_owners() -> void:
	for s in WorldDefs.settlements + WorldDefs.villages:
		var who := WorldSiege.nation(world, s)
		var g := WorldSiege.at(world, s["id"])
		var now := [who, not g.is_empty(), g.get("storm", false), WorldTribes.flag_of(world.owners.get(s.get("town", s["id"]), {}).get("by", ""), who)]
		var was: Array = _held.get(s["id"], [s["nation"], false, false, s["nation"]])
		if now == was:
			continue
		_held[s["id"]] = now
		var n: Node3D = _towns[s["id"]]
		var tag := n.get_node("Label") as Label3D
		if who != was[0] or now[3] != was[3]:
			SettlementKit.set_owner_flag(n, now[3])
			tag.modulate = WorldMapArt.name_color(who)
		tag.text = ("正在攻城\n" if now[2] else "被圍攻\n" if now[1] else "") + s["name"]


## 離開地圖的軍隊（退回境外的部落）：節點也拿掉
func _drop_gone() -> void:
	for id in _nodes.keys():
		if world.party(id).is_empty():
			_nodes[id].queue_free()
			_nodes.erase(id)


## 玩家看得到多遠
func sight() -> float:
	if WorldDefs.grid == null:
		return INF
	return sight_test if sight_test > 0.0 else WorldState.sight(world.player())


## 這支軍隊玩家看不看得到。城裡的軍隊看據點在不在範圍內；自己永遠看得到
func sees(p: Dictionary) -> bool:
	var r := sight()
	var d := (world.player()["pos"] as Vector2).distance_to(p["pos"])
	return r == INF or p["id"] == WorldDefs.PLAYER or d <= r or (_seen.has(p["id"]) and d <= r * WorldDefs.SIGHT_KEEP)


func _look_around() -> void:
	var was := _seen
	var now := {}
	for p in world.parties:
		if sees(p):
			now[p["id"]] = true
	_seen = now
	# 追的人離開視線：停下來。撤往據點、躲進城裡的由 WorldState 處理
	var go: Dictionary = world.player()["go"]
	if go["kind"] == "party" and was.has(go["id"]) and not now.has(go["id"]):
		world.stop(WorldDefs.PLAYER)
		ui.toast("看不到目標了，停止追擊")


func _build_scene() -> void:
	if WorldDefs.grid:
		WorldMapLand.build(self)
	else:
		add_child(WorldMapArt.ground())
		add_child(WorldMapArt.scenery())
		for s in WorldMapArt.VILLAGES:
			add_child(WorldMapArt.village(s))
	var made := {}                         # 同一國同一種據點用同一個模型，一百多座才不會開場卡很久
	for s in WorldDefs.settlements + WorldDefs.villages:
		var n := WorldMapArt.settlement(s, made)
		add_child(n)
		_towns[s["id"]] = n
		if s["kind"] == "village":
			_village_tags.append(n.get_node("Label"))
	for m: Node in made.values():
		m.free()
	if WorldQuests.on():
		var marks := WorldQuestMarks.new()
		marks.view = self
		add_child(marks)
	WorldMapArt.light(self)
	_cam = Camera3D.new()
	_cam.fov = 38.0
	_cam.far = 700.0 if WorldDefs.grid else 500.0
	add_child(_cam)
	_cam.make_current()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.9
	ring.outer_radius = 1.25
	_dest = MeshInstance3D.new()
	_dest.mesh = ring
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.86, 0.35)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_dest.material_override = m
	_dest.visible = false
	add_child(_dest)


# ---------------------------------------------------------------------------
# 時間
# ---------------------------------------------------------------------------
func moving() -> bool:
	return world.player()["go"]["kind"] != ""


func running() -> bool:
	return (moving() or waiting) and not ui.menu_open()


func _process(delta: float) -> void:
	_clock += delta
	if not _warm:
		_warm = not WorldLords.warm(world)
	if running():
		# 畫面卡住時最多補 0.25 秒，不會一下子跳很遠
		_acc += minf(delta, 0.25) * HOURS_PER_SEC * SPEEDS[speed_i]
		while _acc >= WorldState.TICK and running():
			_acc -= WorldState.TICK
			for p in world.parties:
				_prev[p["id"]] = p["pos"]
			world.tick()
			_read_events()
		_show_owners()
		_drop_gone()
	if not world.bonds["held"].is_empty() and not ui.menu_open():      # 戰報看完，處置剛抓到的領主
		WorldBondsUi.held(ui)
	_look_around()
	_preload.poll()
	_draw_parties()
	_preload.update(world, delta, ui.foe, ui.others)
	_move_camera(delta)
	ui.refresh()


func _read_events() -> void:
	var evs := world.events
	world.events = []
	for e in evs:
		if e["kind"] == "news":
			ui.add_news(world.date_text().get_slice("　", 0) + "　" + e["text"])
			continue
		if e["kind"] == "raid":
			if e["text"] != "":
				ui.add_news(world.date_text().get_slice("　", 0) + "　" + e["text"])
			if e["toast"] != "":
				ui.toast(e["toast"], 6.0)
			continue
		if e["kind"] == "pact":
			ui.add_news(world.date_text().get_slice("　", 0) + "　" + e["text"])
			if world.player()["nation"] in e["nations"]:
				ui.toast(e["text"], 6.0)
			continue
		if e["kind"] == "call":
			ui.add_news(world.date_text().get_slice("　", 0) + "　" + e["text"])
			if e["nation"] == world.player()["nation"]:      # 自己的國王：順便告訴你要打哪裡
				ui.toast("%s\n目標：%s" % [e["text"], WorldDefs.settlement(e["target"])["name"]], 6.0)
			continue
		if e["kind"] == "eco":
			ui.add_news(world.date_text().get_slice("　", 0) + "　" + e["text"])
			ui.toast(e["text"], 5.0)
			continue
		if e["kind"] == "gone":
			if _nodes.has(e["id"]):
				_nodes[e["id"]].queue_free()
				_nodes.erase(e["id"])
			continue
		if e["kind"] == "expelled":
			waiting = false
			ui.show_town(e["to"])
			ui.toast("%s被攻下，你突圍時走散一成的人，退到%s" % [WorldDefs.settlement(e["id"])["name"], WorldDefs.settlement(e["to"])["name"]], 6.0)
			continue
		if e["party"] != WorldDefs.PLAYER:
			if e["kind"] == "meet" and not ui.menu_open():
				# 被領主追上：停下來，跳出遭遇視窗
				world.stop(WorldDefs.PLAYER)
				waiting = false
				_follow = true
				ui.show_encounter(e["party"], true)
			continue
		match e["kind"]:
			"arrive":
				var s := WorldDefs.settlement(e["id"])
				if world.player()["inside"] != "":
					ui.show_town(e["id"])
					save()
				elif WorldSiege.nation(world, s) == world.player()["nation"] and s["kind"] != "village":
					ui.toast("%s被圍，進不去；打跑圍城的敵軍就能解圍" % s["name"], 4.0)
				elif s["kind"] == "village" and WorldEco.on() and WorldSiege.nation(world, s) == world.player()["nation"]:
					WorldEcoUi.show(ui, s["id"])
				elif s["kind"] == "village":
					ui.toast("抵達%s，別國的村莊不會賣東西給你" % s["name"] if WorldEco.on() else "抵達%s（進村之後才做）" % s["name"])
				elif WorldDefs.grid and not WorldDiplomacy.hostile(world, WorldSiege.nation(world, s), world.player()["nation"]):
					ui.toast(WorldSiege.why_not(world, s) + "。開戰要由國王決定", 4.0)
				elif WorldDefs.grid:
					ui.show_siege(e["id"])
				else:
					ui.toast("%s 是敵方據點，進不去（攻城只在五國地圖）" % s["name"])
			"besieged":
				waiting = false
				ui.toast(Lang.t("敵軍包圍了{0}，約 {1} 小時後攻城。你可以留下來守城，或先出城", [WorldDefs.settlement(e["id"])["name"], ceili(WorldSiege.prep_left(world, WorldDefs.settlement(e["id"])))]), 6.0)
			"defend":
				waiting = false
				ui.show_defend(e["id"])
			"siege":
				waiting = false
				ui.show_siege(e["id"])
			"meet":
				var q := world.party(e["id"])
				if q["nation"] == world.player()["nation"] and WorldBonds.is_lord(q["id"]):
					WorldBondsUi.talk(ui, q["id"])
				elif q["nation"] == world.player()["nation"]:
					ui.toast("與 %s 會合" % q["name"])
				elif WorldBonds.is_lord(q["id"]) and not WorldDiplomacy.foes(world, world.player(), q):
					WorldBondsUi.talk(ui, q["id"])     # 停戰、和平的國家：先說話，要打也可以
				else:
					ui.show_encounter(e["id"])
			"busy":
				var sides := WorldFight.choices(world, e["id"])
				if sides.is_empty():
					ui.toast("%s 正在攻城，走到城門口可以加入" % world.party(e["id"])["name"])
				elif sides.size() == 1:                # 自己國家在打：直接幫友軍
					ui.show_encounter(sides[0]["enemy"], false, sides[0]["friend"])
				else:
					ui.show_join(sides)
			"stop":
				if e["id"] != "":
					ui.toast("目標進了據點，停止追擊")


# ---------------------------------------------------------------------------
# 命令（滑鼠與按鈕）
# ---------------------------------------------------------------------------
func toggle_wait() -> void:
	if moving():
		world.stop(WorldDefs.PLAYER)
		waiting = false
	else:
		waiting = not waiting


## 開戰：先存檔（戰鬥途中離開就回到這裡），再進戰場
func fight(enemy: String, friend := "", caught := false) -> void:
	save()
	_enter(WorldBattle.create(world, enemy, friend, caught))


## 攻城：進那座據點的實景打
func storm(town: String) -> void:
	save()
	_enter(WorldBattle.create_siege(world, town))


func defend(town: String) -> void:
	save()
	_enter(WorldBattle.create_defense(world, town))


func auto_defend(town: String) -> void:
	_auto(WorldBattle.create_defense(world, town))


## 敵軍要攻城了，不守，先突圍。城裡剩下的守軍照公式算
func break_out(town: String) -> void:
	var to := WorldSiege.break_out(world)
	_set_world(world)
	ui.toast(Lang.t("你從{0}突圍，走散一成的人，退到{1}", [WorldDefs.settlement(town)["name"], to["name"]]), 5.0)


func auto_storm(town: String) -> void:
	_auto(WorldBattle.create_siege(world, town))


func _enter(b: WorldBattle) -> void:
	_preload.fight(b.us + b.them)
	b.can_save = _can_save
	GameConfig.begin_world_battle(b)
	get_tree().change_scene_to_file(BATTLE_SCENE)


## 不打，離開。caught = 是對方追上來的
func withdraw(enemy: String, caught: bool) -> void:
	var lost := WorldBattle.withdraw(world, enemy, caught)
	if caught:
		ui.toast("對方追得上你，撤離時走散 %d 人" % lost if lost > 0 else "你跑得比較快，全身而退", 4.0)


func auto_fight(enemy: String, friend := "", caught := false) -> void:
	_auto(WorldBattle.create(world, enemy, friend, caught))


func _auto(b: WorldBattle) -> void:
	b.can_save = _can_save
	b.auto_resolve()
	_set_world(world)
	ui.show_report(b.report)


## 玩家的部隊變了（徵兵、遣散）：預讀的圖、地圖上的人跟著換
func roster_changed(before: Array) -> void:
	_preload.roster_changed(WorldDefs.PLAYER)
	var me := world.player()
	if WorldMapParty.men(me) != before:
		_nodes[WorldDefs.PLAYER].queue_free()
		_party_node(me)


## 玩家換了裝備：開戰要用的圖跟著換
func gear_changed() -> void:
	if world.eco.has("gear"):
		_preload.set_gear(WorldGear.weapons(world), world.eco["gear"]["horse"].get_slice(":", 1), WorldGear.outfit(world))


## 領主換了國家：地圖上的旗子與顏色重做
func refresh_party(id: String) -> void:
	if _nodes.has(id):
		_nodes[id].queue_free()
		_nodes.erase(id)


func leave_town() -> void:
	waiting = false
	world.player()["inside"] = ""
	ui.show_town("")


func new_game() -> void:
	_set_world(_fresh_world())
	ui.toast("重新開局")


func save() -> bool:
	return _can_save and world.save_json(WorldState.save_path())


func load_save() -> bool:
	var w := WorldState.load_json(WorldState.save_path()) if _can_save else null
	if w:
		_set_world(w)
	return w != null


## 測試用：直接搬到某座據點門口，好試走不同的路
func start_from(town: String) -> void:
	var p := world.player()
	world.stop(WorldDefs.PLAYER)
	p["inside"] = ""
	p["pos"] = WorldState.gate(WorldDefs.settlement(town))
	_set_world(world)


## 測試用：部落馬上出現在長城外，玩家搬到要被打的那座據點門口看
func test_raid() -> void:
	var town := WorldTribes.test_now(world)
	if town == "":
		ui.toast("現在已經有部落入侵，等這一次結束")
		return
	start_from(town)
	_read_events()


## 測試用：隨便少掉一些人，好試補兵與傷兵恢復（倒下的 7 成陣亡、3 成受傷）
func test_losses() -> void:
	for r in world.player()["troops"]:
		var down := int(r["n"]) / 2
		r["n"] -= down
		r["w"] += roundi(down * 0.3)


## 試隊伍技能用：升 5 級，人物技能點也照給
func test_level() -> void:
	var st: CharacterStats = GameConfig.char_stats["knight"]
	st.level += 5
	st.points += 5 * CharacterStats.POINTS_PER_LEVEL
	GameConfig.save_progress()


func to_menu() -> void:
	save()
	_preload.clear()
	get_tree().change_scene_to_file(MENU_SCENE)


func _exit_tree() -> void:
	_preload.finish()                      # 背景工作還在動圖的快取，等它做完才換場景


## 直接關視窗也存檔
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and world:
		save()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu"):
		ui.toggle_menu()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_M:
		ui.toggle_overview()
		return
	if ui.menu_open():
		return
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP: _dist = maxf(_dist - 6.0, 30.0)
			MOUSE_BUTTON_WHEEL_DOWN: _dist = minf(_dist + 6.0, FAR_WIDE if WorldDefs.grid else FAR)
			MOUSE_BUTTON_LEFT: _click(event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_SPACE: toggle_wait()
			KEY_1, KEY_2, KEY_3: speed_i = event.physical_keycode - KEY_1
			KEY_F: _follow = true
			KEY_U: ui.show_troops()
			KEY_K: ui.show_skills()
			KEY_J: ui.show_quests()
			KEY_I: ui.show_gear()
			KEY_P: ui.show_mates()
			KEY_N: ui.show_diplomacy()


func _click(at: Vector2) -> void:
	var hit := pick(at)
	if hit.is_empty():
		var p := ground_at(at)
		if p == Vector2.INF:
			return
		if not world.go_point(WorldDefs.PLAYER, p):
			ui.toast("那裡走不到（山、海、大河、長城）")
			return
	elif hit["kind"] == "town":
		if world.player()["inside"] == hit["id"]:
			return
		if world.player()["siege"] == hit["id"]:      # 正在圍的城：打開圍城視窗，不要走掉
			ui.show_siege(hit["id"])
			return
		world.go_town(WorldDefs.PLAYER, hit["id"])
	elif hit["id"] == WorldDefs.PLAYER:
		return
	else:
		world.go_party(WorldDefs.PLAYER, hit["id"])
	waiting = false
	_follow = true
	ui.show_town("")


## 滑鼠底下的軍隊或據點：{"kind": "party"｜"town", "id"}，沒有就是空的。軍隊優先
func pick(at: Vector2) -> Dictionary:
	var best := {}
	var best_d := PICK_PX
	for p in world.parties:
		if p["inside"] != "" or not _nodes.has(p["id"]) or not _nodes[p["id"]].visible:
			continue
		var d := _screen_dist(at, (_nodes[p["id"]] as Node3D).position + Vector3(0, 1.8, 0))
		# 自己擋在別人前面時，點到的是別人
		if p["id"] == WorldDefs.PLAYER:
			d += PICK_PX * 0.5
		if d < best_d:
			best_d = d
			best = {"kind": "party", "id": p["id"]}
	if not best.is_empty():
		return best
	best_d = 1.0
	for s in WorldDefs.settlements + WorldDefs.villages:
		# 整座據點都點得到：半徑用畫面上實際看到的大小（跟視窗大小、鏡頭遠近無關）
		var mid := WorldMapArt.at3(s["at"], 2.0)
		if _cam.is_position_behind(mid):
			continue
		var r := _screen_dist(_cam.unproject_position(mid), mid + Vector3(SettlementModels.RADIUS[s["kind"]], 0, 0))
		var d := _screen_dist(at, mid) / maxf(PICK_PX, r)
		if d < best_d:                         # 村莊跟據點靠得近：取比較靠近的那一個
			best_d = d
			best = {"kind": "town", "id": s["id"]}
	return best


func _screen_dist(at: Vector2, w: Vector3) -> float:
	return INF if _cam.is_position_behind(w) else at.distance_to(_cam.unproject_position(w))


## 滑鼠指到的地面位置；沿視線往下走到碰到地面為止。指到地圖外回傳 Vector2.INF
func ground_at(at: Vector2) -> Vector2:
	var o := _cam.project_ray_origin(at)
	var d := _cam.project_ray_normal(at)
	if d.y > -0.05:
		return Vector2.INF
	var t := (o.y - (WorldGrid.H_MAX if WorldDefs.grid else WorldMapArt.HILL_H * 1.5)) / -d.y
	for i in 200:
		var q := o + d * t
		if q.y <= WorldMapArt.height(Vector2(q.x, q.z)):
			break
		t += 0.25
	var g := o + d * t
	var p := Vector2(g.x, g.z)
	return p if Rect2(-WorldDefs.size * 0.5, WorldDefs.size).has_point(p) else Vector2.INF


# ---------------------------------------------------------------------------
# 顯示
# ---------------------------------------------------------------------------
static func _men_of(p: Dictionary) -> Array:
	return WorldMapParty.men(p).filter(func(id): return id != "").map(UnitDefs.index_of)


func _draw_parties() -> void:
	var k := clampf(_acc / WorldState.TICK, 0.0, 1.0)
	var made := false
	var me: Vector2 = world.player()["pos"]
	for p in world.parties:
		var close: bool = p["inside"] == "" and (WorldDefs.grid == null or _focus.distance_to(p["pos"]) < _dist * SEE)
		var near: bool = close and _seen.has(p["id"])
		if close and not near and not _nodes.has(p["id"]) and me.distance_to(p["pos"]) < sight() + SOON * WorldDefs.stretch:
			_preload.picture_ready(_men_of(p))     # 快看得到了：先讀圖，走進範圍馬上就能出現
		if near and not _nodes.has(p["id"]):
			if not _preload.picture_ready(_men_of(p)) or _preload.planning() or made:
				continue                       # 圖還在背景讀；讀好了也一幀最多做一支
			made = true
			_party_node(p)
		if not _nodes.has(p["id"]):
			continue
		var n: WorldMapParty = _nodes[p["id"]]
		n.visible = near
		if not near:
			if p["id"] != WorldDefs.PLAYER and _focus.distance_to(p["pos"]) > maxf(_dist * SEE, FAR) * DROP:
				_nodes.erase(p["id"])          # 離得很遠了：連同圖一起放掉，再遇到時背景重讀
				n.queue_free()
			continue
		var from: Vector2 = _prev.get(p["id"], p["pos"])      # 剛出現在地圖上的還沒有上一步
		n.position = WorldMapArt.at3(from.lerp(p["pos"], k))
		if p["fight"] != "":
			n.face_foe(p["pos"], world.party(p["fight"])["pos"])
		n.animate(p, from, running(), _cam.global_basis, _clock)
		var tag := n.get_node("Label") as Label3D
		if not tag.has_meta("y"):
			tag.set_meta("y", tag.position.y)
		# 交戰中兩支軍隊貼在一起：靠北（畫面上方）那支的名字抬高，並寫上「交戰中」，才不會疊在一起
		var upper: bool = p["fight"] != "" and p["pos"].y <= world.party(p["fight"])["pos"].y
		tag.position.y = float(tag.get_meta("y")) + (2.2 if upper else 0.0)
		var doing := "交戰中\n" if upper else ("攻城中\n" if WorldSiege.storming(world, p) else "圍城中\n") if p["siege"] != "" and p["fight"] == "" else ""
		tag.text = "%s%s  %s" % [doing, p["name"], WorldSkills.men_text(world, p)]
	var go: Dictionary = world.player()["go"]
	_dest.visible = go["kind"] != ""
	if _dest.visible:
		_dest.position = WorldMapArt.at3(go["at"], 0.3)


func _move_camera(delta: float) -> void:
	var pan := Vector2.ZERO
	if not ui.menu_open():
		pan = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if pan != Vector2.ZERO:
		_follow = false
		_focus = WorldDefs.clamp_to_map(_focus + pan * PAN_SPEED * (_dist / 62.0) * delta)
	elif _follow:
		var n: Node3D = _nodes[WorldDefs.PLAYER]
		_focus = _focus.lerp(Vector2(n.position.x, n.position.z), 1.0 - exp(-6.0 * delta))
	var a := deg_to_rad(PITCH)
	var to := Vector3(_focus.x, 0, _focus.y)
	for t in _village_tags:
		t.visible = _dist < TAGS_WITHIN
	_cam.position = to + Vector3(0, sin(a), cos(a)) * _dist
	_cam.look_at(to)


## 鏡頭看向地圖上的某一點（全圖點一下）
func look(p: Vector2) -> void:
	_follow = false
	_focus = WorldDefs.clamp_to_map(p)


func _shot(path: String, args: PackedStringArray) -> void:
	for a in args:
		if a.begins_with("--world-hours="):       # 先讓世界自己走幾小時，領主才會散開
			world.pass_hours(float(a.get_slice("=", 1)))
			_set_world(world)
	for a in args:
		if a.begins_with("--world-look="):
			var v := a.get_slice("=", 1).split_floats(",")
			look(Vector2(v[0], v[1]))
			_dist = v[2]
			if "--world-overview" in args:
				ui.show_lords = "--world-lords" in args
				ui.toggle_overview()
			for i in 30:                          # 剛開畫面就結束，引擎偶爾會卡在關閉
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(path)
			get_tree().quit()
			return
	world.go_point(WorldDefs.PLAYER, Vector2(-50, 8))
	for i in 40:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(path)
	_dist = 130.0
	_follow = false
	_focus = Vector2(0, 6)
	world.stop(WorldDefs.PLAYER)
	for i in 4:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(path.replace(".png", "_far.png"))
	test_losses()
	world.go_town(WorldDefs.PLAYER, "a_city")
	world.player()["safe"] = 1 << 30          # 截圖路上不要被領主攔下
	while world.player()["inside"] == "":
		world.tick()
		_read_events()
	_follow = true
	_dist = 50.0
	_focus = world.player()["pos"]
	for i in 4:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(path.replace(".png", "_town.png"))
	get_tree().quit()
