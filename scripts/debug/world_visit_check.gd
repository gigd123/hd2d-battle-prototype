extends Node
## 從大地圖走進大廳、旅店的檢查（不開畫面）：godot --headless --path . res://scenes/world_visit_check.tscn
## 後面加 -- rules（67 座據點都有室內、裡面的人對不對）、-- walk（真的進出幾次）可以只跑一部分。結尾 PASS／FAIL。

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[world_visit] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var parts := OS.get_cmdline_user_args()
	if not "walk" in parts:
		_rules()
	if not "rules" in parts:
		await _walk()
	print("[world_visit] ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)


func _visit(w: WorldState, town: String, kind: String) -> WorldVisit:
	var v := WorldVisit.new()
	v.map = load("res://scripts/world_map/world_map_view.gd").new()
	v.map.world = w
	v.town = town
	v.kind = kind
	return v


func _lay(v: WorldVisit) -> Dictionary:
	var lay := RoomLayouts.room(WorldVisit.room_of(WorldDefs.settlement(v.town), v.kind), "")
	v.furnish(lay)
	return lay


func _rules() -> void:
	var w := WorldState.new_game()
	var bad := []
	for s in WorldDefs.settlements:
		var doors := RoomLayouts.doors(TownLayouts.layout(s["scene"])).map(func(d): return d["room"])
		var want := [WorldVisit.room_of(s, "hall")] + ([WorldVisit.room_of(s, "inn")] if WorldVisit.has(s, "inn") else [])
		if not WorldVisit.has(s, "hall") or not want.all(func(r): return RoomLayouts.ROOMS.has(r) and r in doors) or want.size() != (2 if s["kind"] == "city" else 1):
			bad.append([s["name"], want, doors])
	chk("%d 座據點的大廳、旅店跟走進實景看到的是同一間" % WorldDefs.settlements.size(), bad.is_empty(), str(bad))
	# 街道：每座都要出得了城、有地方買東西
	bad = []
	for s in WorldDefs.settlements:
		var lay0 := TownLayouts.layout(s["scene"])
		var v0 := _visit(w, s["id"], "street")
		var do: Array = lay0["places"].map(func(p): return WorldVisit.stall(p))
		if do.count("out") != 1 or (s["kind"] == "city" and not (do.has("recruit") and (do.has("weapon") or do.has("horse")))) or v0.stalls(lay0).any(func(e): return e.size() != 4):
			bad.append([s["name"], do])
		if v0.street(lay0)["name"] != s["name"] or v0.street(lay0)["places"].any(func(p): return "買賣" in p[3] or "大地圖" in p[3]):
			bad.append([s["name"], "牌子"])
		v0.map.free()
	chk("每座據點的街道都有一個出城的門，城鎮能買賣、徵兵", bad.is_empty(), str(bad))
	bad = []
	for s in WorldDefs.villages:
		var lay0 := TownLayouts.layout(s["scene"])
		var v0 := _visit(w, s["id"], "street")
		var small: Array = w.parties.filter(func(p): return WorldBonds.is_lord(p["id"]) and p["village"])
		for p in small:
			p["inside"] = ""
		small[0]["inside"] = s["id"]
		var lay1 := v0.street(lay0)
		if not WorldVisit.has(s, "street") or v0.stalls(lay0).filter(func(e): return e[3]).size() != 1 or lay1["npcs"].size() != 2 or lay1["npcs"][0][1] != "村長" \
				or lay1["people"].size() + 2 != lay0["people"].size():
			bad.append([s["name"], lay1["npcs"].size(), lay0["people"].size()])
		v0.map.free()
	chk("%d 座村莊都走得進去，有村長、有村口，領主在村裡也找得到" % WorldDefs.villages.size(), bad.is_empty(), str(bad))
	w = WorldState.new_game()
	chk("村莊沒有室內", not WorldDefs.villages.any(func(s): return WorldVisit.has(s, "hall") or WorldVisit.has(s, "inn")))
	bad = []
	var inns := []
	for s in WorldDefs.settlements:
		var v := _visit(w, s["id"], "hall")
		var lay := _lay(v)
		var boss := v.master()
		var first: Array = lay["npcs"][1] if lay["npcs"].size() > 1 else []
		if boss.get("inside", "") == s["id"] and (first.is_empty() or first[1] != boss["name"] or Vector2(first[2], first[3]) != lay["lord_at"]):
			bad.append([s["name"], boss["name"], first])
		if lay["npcs"].any(func(e): return e.size() < 7) or lay["places"].any(func(p): return "任務" in p[3]):
			bad.append([s["name"], "有人不能搭話"])
		if s["kind"] == "city":
			v.kind = "inn"
			lay = _lay(v)
			var men: int = WorldVisit.hirer(lay)
			if not ("老闆" in lay["npcs"][0][1] or "掌櫃" in lay["npcs"][0][1]) or lay["npcs"][men][0] == "folk" or lay["npcs"][men].size() < 7 or not lay["places"].any(func(p): return "傭兵" in p[0]):
				bad.append([s["name"], lay["npcs"].map(func(e): return e[1]), men])
			inns.append(lay["npcs"][men][1])
		v.map.free()
	chk("開局時每位城主坐在自己的大廳，旅店有老闆、有人談傭兵", bad.is_empty(), str(bad))
	print("[world_visit]    談傭兵的人：", inns)
	# 很多領主擠在同一座城
	var least := 99
	for s in WorldDefs.settlements:
		for p in w.parties:
			if WorldBonds.is_lord(p["id"]):
				p["inside"] = s["id"] if p["nation"] == s["nation"] else ""
		var v := _visit(w, s["id"], "hall")
		var lay := _lay(v)
		var spots := {}
		for e in lay["npcs"]:
			spots[Vector2(e[2], e[3])] = true
		if spots.size() != lay["npcs"].size():
			chk(s["name"] + " 的人沒有站在同一個位置", false)
		least = mini(least, lay["npcs"].size() - 1)
		v.map.free()
	chk("來作客的領主有地方站", least >= 2, "最少的一間站得下 %d 位" % least)
	# 主人出門、換人管
	w = WorldState.new_game()
	var v := _visit(w, "a_town", "hall")
	v.master()["inside"] = ""
	chk("領主出門時主座是空的", _lay(v)["npcs"].size() == 1 and "出門" in WorldVisitUi.where(v), WorldVisitUi.where(v))
	w.owners["a_town"] = {"nation": "b", "by": WorldDefs.PLAYER}
	chk("玩家暫管時管家認得", v.master()["id"] == WorldDefs.PLAYER and "您" in WorldVisitUi.where(v))
	var parts := []
	for t in [0.0, 12.0, 15.0]:
		w.ticks = int(t / WorldState.TICK)
		parts.append(v.part_of_day())
	chk("室內的時段跟著大地圖", parts == ["day", "dusk", "night"], str(parts))
	v.map.free()


# ---------------------------------------------------------------------------
func _wait(n := 6) -> void:
	for i in n:
		await get_tree().process_frame


func _press(ui: WorldMapUi, text: String) -> bool:
	for b: Button in ui._menu.find_children("*", "Button", true, false):
		if b.text.begins_with(text) and not b.disabled:
			b.pressed.emit()
			return true
	chk("找得到按鈕「%s」" % text, false)
	return false


## 玩家走到這個人旁邊按互動鍵
func _talk(room: TownScene, text: String) -> void:
	for d in get_tree().get_nodes_in_group(Interaction.GROUP):
		if d is RoomDoor and text in d.text:
			room.player.global_position = d.global_position + Vector3(0, 0.1, 0.5)
			var it := Interaction.best(room.player)
			chk("走近會出現「%s」" % it.get("text", ""), text in it.get("text", ""))
			it["act"].call()
			await _wait(2)
			return
	chk("室內找得到「%s」" % text, false)


func _walk() -> void:
	var tree := get_tree()
	var map: Node3D = (load("res://scenes/world_map.tscn") as PackedScene).instantiate()
	await _wait(1)
	tree.root.add_child(map)
	tree.current_scene = map
	await _wait()
	var w: WorldState = map.world
	w.player()["inside"] = "a_capital"
	map.ui.show_town("a_capital")
	await _wait(2)
	var ticks := w.ticks
	var time0 := HdField.time_of_day
	map.waiting = true
	var t0 := Time.get_ticks_msec()
	map.ui._town_quest.get_child(2).pressed.emit()
	await _wait(10)
	var room := tree.current_scene as RoomScene
	chk("走進大廳", room != null and not map.is_inside_tree(), "%d ms，%s" % [Time.get_ticks_msec() - t0, room.lay["name"] if room else ""])
	ticks = w.ticks
	var ui: WorldRoomUi = RoomScene.visit.ui
	await _talk(room, "鎮長")
	chk("跟鎮長說話時室內停住", ui.menu_open() and tree.paused)
	_press(ui, "「有什麼事")
	_press(ui, "接下")
	chk("在大廳接得到任務", w.quests["on"].size() == 1)
	_press(ui, "離開")
	_press(ui, "「現在有哪些領主")
	_press(ui, "離開")
	chk("看完領主回到鎮長的視窗", ui.menu_open())
	var esc := InputEventAction.new()
	esc.action = "menu"
	esc.pressed = true
	Input.parse_input_event(esc)
	await _wait(3)
	chk("Esc 關掉視窗，不會跳出選單", not ui.menu_open() and room._menu == null and not tree.paused)
	await _talk(room, "國王")
	chk("跟國王談話", ui.menu_open())
	ui.close_menu()
	await _wait(2)
	await _talk(room, "離開")
	await _wait()
	chk("從門口回到同一張大地圖", tree.current_scene == map and map.is_inside_tree() and map.world == w and map.ui._town.visible and RoomScene.visit == null)
	chk("在室內時大地圖的時間沒有走", w.ticks == ticks and HdField.time_of_day == time0)
	chk("地圖的鏡頭接回來", map._cam.current)
	while WorldInn.bands(w, WorldDefs.settlement("a_capital")).is_empty():
		w.ticks += 2400
	w.quests["on"][0]["until"] = 1 << 30
	map.ui._town_quest.get_child(3).pressed.emit()
	await _wait(10)
	room = tree.current_scene as RoomScene
	ui = RoomScene.visit.ui
	var had := WorldEco.heads(w.player())
	await _talk(room, room.lay["npcs"][WorldVisit.hirer(room.lay)][1])
	_press(ui, "＋1")
	chk("在旅店裡雇得到傭兵", WorldEco.heads(w.player()) == had + 1 and ui.menu_open())
	ui.close_menu()
	await _wait(2)
	await _talk(room, room.lay["npcs"][0][1])
	_press(ui, "「最近有什麼消息")
	_press(ui, "「我想打聽")
	_press(ui, "返回")
	_press(ui, "返回")
	chk("在旅店裡問得到消息，問完回到老闆", ui.menu_open() and ui._menu.find_children("*", "Button", true, false).any(func(b): return b.text.begins_with("「最近有什麼消息")))
	chk("老闆只談工作", ui.menu_open() and not ui._menu.find_children("*", "Button", true, false).any(func(b): return b.text == "＋1"))
	ui.close_menu()
	await _wait(2)
	var q: Dictionary = w.quests["on"][0]
	ui.show_quests()
	await _wait(2)
	if not WorldQuests.spots(w, q).is_empty():
		_press(ui, "看在哪裡")
		await _wait()
		chk("任務「看在哪裡」回到大地圖", tree.current_scene == map and not tree.paused)
		map.ui._town_quest.get_child(3).pressed.emit()
		await _wait(10)
		room = tree.current_scene as RoomScene
	room.leave()
	await _wait()
	await _streets(map)
	await _village(map)
	var last := tree.current_scene as TownScene
	last.to_menu()
	await _wait()
	chk("從街上回初始選單，大地圖有放掉", not is_instance_valid(map) and RoomScene.visit == null and tree.current_scene != null)


## 街道 → 店、市集 → 大廳 → 回街道 → 出城 → 再進來
func _streets(map: Node3D) -> void:
	var tree := get_tree()
	var w: WorldState = map.world
	var t0 := Time.get_ticks_msec()
	map.ui._town_quest.get_child(4).pressed.emit()
	await _wait(10)
	var town := tree.current_scene as TownScene
	chk("走進街道", town != null and not town is RoomScene and town.lay["name"] == "瓦爾德馬克首都", "%d ms" % (Time.get_ticks_msec() - t0))
	chk("帶著自己的馬", town.horse.own_kind == w.eco["gear"]["horse"].get_slice(":", 1))
	town.horse.teleport(town.horse.global_position + Vector3(30, 0, 0), 0.0)      # 移開，不然提示會是上馬
	var ui: WorldRoomUi = TownScene.visit.ui
	for e in [["在武器店買賣", "商店"], ["在市集徵兵", "徵兵"]]:
		await _talk(town, e[0])
		chk("%s：視窗打開" % e[0], ui.menu_open() and tree.paused and ui._menu.find_children("*", "Label", true, false)[0].text.contains(e[1]))
		ui.close_menu()
		await _wait(2)
	ui.show_gear()
	await _wait(2)
	w.eco["gear"]["horse"] = "horse:light_horse"
	ui.close_menu()
	await _wait(2)
	chk("在街上換馬，旁邊的馬跟著換", town.horse.own_kind == "light_horse")
	await _talk(town, "進入領主大廳")
	await _wait(10)
	chk("從街道走進大廳，看得到國王", tree.current_scene is RoomScene and (tree.current_scene as RoomScene).lay["npcs"].any(func(e): return "國王" in e[1]))
	await _talk(tree.current_scene, "離開")
	await _wait(10)
	town = tree.current_scene as TownScene
	var door: Dictionary = RoomLayouts.doors(town.lay).filter(func(d): return "大廳" in d["text"])[0]
	chk("出來回到街上的大廳門口", not town is RoomScene and town.player.global_position.distance_to(town.at(door["at"])) < 4.0)
	var gate: Array = TownLayouts.layout("a_town")["places"].filter(func(p): return WorldVisit.stall(p) == "out")[0]
	town.player.global_position = town.at(Vector2(gate[1], gate[2]), 0.1)
	town.player.mounted = true
	town.cam_rig.pitch_deg = 30.0
	chk("騎著馬也能出城", "出城" in Interaction.best(town.player).get("text", ""), Interaction.best(town.player).get("text", ""))
	town.player.mounted = false
	await _talk(town, "出城")
	await _wait()
	chk("從城門回到同一張大地圖", tree.current_scene == map and TownScene.visit == null and TownScene.back.is_empty())


## 村莊視窗 → 走進村裡 → 村長 → 徵兵 → 村口 → 再進去
func _village(map: Node3D) -> void:
	var tree := get_tree()
	var w: WorldState = map.world
	map.leave_town()
	WorldEcoUi.show(map.ui, "a_village_mill")
	_press(map.ui, "走進村裡")
	await _wait(10)
	var town := tree.current_scene as TownScene
	chk("走進村莊", town != null and town.lay["name"] == "磨坊村")
	town.horse.teleport(town.horse.global_position + Vector3(30, 0, 0), 0.0)
	var ui: WorldRoomUi = TownScene.visit.ui
	await _talk(town, "村長")
	_press(ui, "「我想徵兵")
	chk("村長那裡能徵兵，不會再出現「走進村裡」", ui.menu_open() and not ui._menu.find_children("*", "Button", true, false).any(func(b): return b.text == "走進村裡"))
	w.eco["gold"] = 1000
	_press(ui, "離開")
	await _wait(2)
	await _talk(town, "村長")
	_press(ui, "「有什麼事")
	chk("村長託事的視窗", ui.menu_open())
	ui.close_menu()
	await _wait(2)
	await _talk(town, "離開村子")
	await _wait()
	chk("從村口回到大地圖", tree.current_scene == map and w.player()["inside"] == "" and not map.ui._town.visible)
	WorldVisit.enter(map, "a_village_mill", "street")
	await _wait(10)
