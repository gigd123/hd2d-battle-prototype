class_name WorldVisit
extends RefCounted
## 從大地圖走進據點：城裡的街道、村莊、領主大廳、旅店。直接進室內的，走到門口就回到大地圖；
## 從街道進室內的，出來先回街道，走出城門才回大地圖。
## 大地圖整個場景先拿下來留著（世界、鏡頭、開著的面板都不動，時間停住），出來時直接放回去，不用重新載入。
## 街道用 TownScene、室內用 RoomScene，格局照據點的實景（RoomLayouts）；裡面有誰、能做什麼照世界現在的狀態換掉（furnish）。

const DAY := [6, 17, 20]                   # 幾點起是白天、黃昏、夜晚
## 街上的地點能做什麼：名稱裡有這個字 → 商店的哪一頁（WorldShopUi.TABS）；recruit = 徵兵與糧食。照順序取第一個
const STALLS := [["武器店", "weapon"], ["鍛造場", "weapon"], ["軍械庫", "weapon"], ["防具店", "armor"], ["馬商", "horse"], ["糧商", "food"], ["糧行", "food"], ["漁市", "food"], ["魚市場", "food"],
	["漁獲市場", "food"], ["曬網場", "food"], ["曬魚場", "food"], ["市集", "recruit"], ["兵營", "recruit"], ["訓練場", "recruit"], ["王室衛隊", "recruit"]]
const STALL_REACH := 5.8                   # 店門口站多近算到；實景檢查保證走得到 5.4 以內

var map: Node3D                            # 大地圖（world_map_view.gd），在室內時不在場景樹裡
var town := ""
var kind := ""                             # street 街道、hall 大廳、inn 旅店
var walked := false                        # 從街道走進室內的
var ui: WorldRoomUi


## 這座據點有沒有這種地方。旅店只有城鎮有，村莊只有外面（街道）
static func has(s: Dictionary, what: String) -> bool:
	return WorldQuests.on() and (s["kind"] != "village" or what == "street") and (what != "inn" or WorldInn.has(s))


static func room_of(s: Dictionary, what: String) -> String:
	return RoomLayouts.room_of(s["scene"], s["nation"], what)


static func enter(view: Node3D, at: String, what: String) -> void:
	var v := WorldVisit.new()
	v.map = view
	v.town = at
	v.kind = what
	view.waiting = false
	view.ui.close_menu()
	view.save()
	TownScene.back = {}
	TownScene.visit = v
	if what == "street":
		await v._street(view.get_tree(), view)
	else:
		await RoomScene.visit_room(view.get_tree(), room_of(WorldDefs.settlement(at), what), v, view)


func _street(tree: SceneTree, keep: Node = null) -> void:
	kind = "street"
	walked = false
	await TownScene.visit_town(tree, WorldDefs.settlement(town)["scene"], self, keep)


## 從街道走進一間室內
func go_in(tree: SceneTree, room: String) -> void:
	kind = RoomLayouts.ROOMS[room]["kind"]
	walked = true
	await RoomScene.visit_room(tree, room, self)


## 現在的時段，室內的光跟著大地圖的時間
func part_of_day() -> String:
	var h := fmod(map.world.hours() + 6.0, 24.0)
	return "day" if h >= DAY[0] and h < DAY[1] else ("dusk" if h >= DAY[1] and h < DAY[2] else "night")


# ---------------------------------------------------------------------------
# 回去
# ---------------------------------------------------------------------------
## 從門口出去：從街道進來的回街道，其他回大地圖
func leave() -> void:
	if walked:
		_street(ui.get_tree())
	else:
		to_map()


## 直接回大地圖。在場景自己的處理途中呼叫，所以等這一幀做完才換
func to_map() -> void:
	_back.call_deferred()


func _back() -> void:
	if TownScene.visit != self:                # 同一幀按了兩次
		return
	TownScene.visit = null
	TownScene.back = {}
	var tree := ui.get_tree()
	var room := tree.current_scene
	tree.paused = false
	room.get_parent().remove_child(room)
	room.queue_free()
	tree.root.add_child(map)
	tree.current_scene = map
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameConfig.hd_scene = GameConfig.art_mode == GameConfig.ArtMode.HD


## 不回大地圖了（回初始選單、關掉遊戲）：先存檔，再把大地圖放掉
func drop() -> void:
	map.save()
	map.free()
	TownScene.visit = null


# ---------------------------------------------------------------------------
# 裡面有誰、能做什麼
# ---------------------------------------------------------------------------
## 這座據點的主人：暫管的人，不然是駐在這裡、還在這個國家的領主；都沒有才是兼管的。空的 = 沒有主人
func master() -> Dictionary:
	var w: WorldState = map.world
	var now := WorldSiege.keeper(w, WorldDefs.settlement(town))
	if not now.is_empty():
		return now
	var list := WorldDefs.lords_at(town).filter(func(l): return WorldBonds.serves(w, l))
	for l in list:
		if l["seat"] == town:
			return w.party(WorldDefs.lord_id(l))
	return {} if list.is_empty() else w.party(WorldDefs.lord_id(list[0]))


## 現在在這座據點裡的領主，主人排第一
func lords() -> Array:
	var out: Array = map.world.parties.filter(func(p): return p["inside"] == town and WorldBonds.is_lord(p["id"]))
	var boss: String = master().get("id", "")
	var i := out.find_custom(func(p): return p["id"] == boss)
	if i > 0:
		out.push_front(out.pop_at(i))
	return out


## 玩家帶著自己的武器、盾、馬
func dress(p: PlayerController) -> void:
	var w: WorldState = map.world
	if not w.eco.has("gear"):
		return
	p.configure(0, WorldGear.weapons(w))
	if p.horse:
		WorldGear.dress(p, w)
	else:
		p.set_shield(w.eco["gear"]["shield"].get_slice(":", 1))


## 街上的這個地點能做什麼："" = 沒有、"out" = 出城
static func stall(place: Array) -> String:
	if (place[3] as String).begins_with("出口"):
		return "out"
	for e in STALLS:
		if e[0] in place[0]:
			return e[1]
	return ""


## 街道的格局：換成據點的名字；能做的事由 doors 提示，牌子不再寫「之後開放」。回傳新的一份，原本的格局是共用的
func street(lay: Dictionary) -> Dictionary:
	var out := lay.duplicate()
	out["name"] = WorldDefs.settlement(town)["name"]
	out["places"] = (lay["places"] as Array).map(func(p): return [p[0], p[1], p[2], "" if stall(p) != "" else p[3]] + p.slice(4))
	if is_village():
		_village(out)
	return out


func is_village() -> bool:
	return WorldDefs.settlement(town)["kind"] == "village"


func way_out() -> String:
	return "離開村子，回到大地圖" if is_village() else "出城，回到大地圖"


## 村長與在村裡的領主，站在離村口近的村民位置上（原本的村民讓開）
func _village(lay: Dictionary) -> void:
	var gate: Vector2 = lay["spawn"]
	var folk: Array = (lay["people"] as Array).filter(func(e): return e[0] == "folk")
	folk.sort_custom(func(a, b): return gate.distance_squared_to(a[1][0]) < gate.distance_squared_to(b[1][0]))
	var who := [["folk", "村長", func(): WorldVisitUi.steward(ui, self)]]
	for p in lords():
		var id: String = p["id"]
		who.append(["lord:" + WorldBonds.key(id), p["name"], func(): WorldBondsUi.talk(ui, id)])
	var npcs := []
	for i in mini(who.size(), folk.size()):
		var at: Vector2 = folk[i][1][0]
		npcs.append([who[i][0], who[i][1], at.x, at.y, (gate - at).normalized(), "", who[i][2]])
	lay["npcs"] = npcs
	lay["people"] = (lay["people"] as Array).filter(func(e): return not e in folk.slice(0, npcs.size()))


## 街上能互動的地點：[提示文字, 平面圖座標, 做什麼, 騎著馬也行]。place 用原本的格局（牌子還在）
func stalls(lay: Dictionary) -> Array:
	var out := []
	for p in lay["places"]:
		var what := stall(p)
		var at := Vector2(p[1], p[2])
		if what == "out":
			out.append([way_out(), at, to_map, true])
		elif what == "recruit":
			out.append([Lang.t("在{0}徵兵、買糧", [p[0]]), at, func(): WorldEcoUi.show(ui, town), false])
		elif what != "":
			out.append([Lang.t("在{0}買賣", [p[0]]), at, func(): WorldShopUi.show(ui, town, what), false])
	return out


## 把格局裡的人換成世界現在的人。npcs 第七欄 = 搭話時做什麼
func furnish(lay: Dictionary) -> void:
	lay["name"] = "%s・%s" % [WorldDefs.settlement(town)["name"], (lay["name"] as String).get_slice("・", 1)]
	# 已經能做的事，牌子不再寫「之後開放」
	lay["places"] = (lay["places"] as Array).map(func(p): return [p[0], p[1], p[2], "" if "任務" in p[3] or "傭兵" in p[3] else p[3]])
	if kind == "inn":
		lay["npcs"] = inn_people(lay)
	else:
		_hall(lay)


func _hall(lay: Dictionary) -> void:
	var st: Vector2 = lay["steward_at"]
	var npcs := [["folk", WorldQuests.office_name(town), st.x, st.y, RoomLayouts.S, "", func(): WorldVisitUi.steward(ui, self)]]
	var here := lords()
	var boss: String = master().get("id", "")
	var spots := [[lay["lord_at"], RoomLayouts.S]] if not here.is_empty() and here[0]["id"] == boss else []
	# 來作客的領主站在原本閒人站的位置，離主座近的先站；站不下的可以問鎮長、管家
	var seat: Vector2 = lay["lord_at"]
	var idle: Array = (lay["people"] as Array).filter(func(e): return e[0] != "guard" and (e[1] as Array).size() == 1)
	idle.sort_custom(func(a, b): return seat.distance_squared_to(a[1][0]) < seat.distance_squared_to(b[1][0]))
	idle = idle.slice(0, here.size() - spots.size())
	lay["people"] = (lay["people"] as Array).filter(func(e): return not e in idle)
	spots += idle.map(func(e): return [e[1][0], e[2]])
	for i in mini(here.size(), spots.size()):
		var id: String = here[i]["id"]
		var at: Vector2 = spots[i][0]
		npcs.append(["lord:" + WorldBonds.key(id), here[i]["name"], at.x, at.y, spots[i][1], "", func(): WorldBondsUi.talk(ui, id)])
	lay["npcs"] = npcs


## 旅店：老闆（第一個人）介紹工作，傭兵桌旁的人談傭兵，其他人照舊只有一句話
func inn_people(lay: Dictionary) -> Array:
	var out: Array = (lay["npcs"] as Array).map(func(e): return e.duplicate())
	out[0].append(func(): WorldQuestsUi.inn(ui, town, "", "work"))
	out[hirer(lay)].append(func(): WorldQuestsUi.inn(ui, town, "", "men"))
	# 找隊伍的人（WorldCompanions）：坐在原本閒人的位置，離老闆近的先
	var bar := Vector2(out[0][2], out[0][3])
	var idle: Array = (lay["people"] as Array).filter(func(e): return e[0] == "folk" and (e[1] as Array).size() == 1)
	idle.sort_custom(func(a, b): return bar.distance_squared_to(a[1][0]) < bar.distance_squared_to(b[1][0]))
	var here := WorldCompanions.here(map.world, town)
	idle.resize(mini(here.size(), idle.size()))
	for i in idle.size():
		var id: String = here[i]
		var at: Vector2 = idle[i][1][0]
		out.append([WorldCompanions.look(map.world, id), WorldCompanions.def(id)["name"], at.x, at.y, idle[i][2], "", func(): WorldCompanionsUi.talk(ui, id)])
	lay["people"] = (lay["people"] as Array).filter(func(e): return not e in idle)
	return out


## 第幾個人談傭兵：離傭兵桌最近的，不算老闆
static func hirer(lay: Dictionary) -> int:
	var at := Vector2.ZERO
	for p in lay["places"]:
		if "傭兵" in p[0]:
			at = Vector2(p[1], p[2])
	var best := 1
	for i in range(1, lay["npcs"].size()):
		var e: Array = lay["npcs"][i]
		var b: Array = lay["npcs"][best]
		if at.distance_to(Vector2(e[2], e[3])) < at.distance_to(Vector2(b[2], b[3])):
			best = i
	return best
