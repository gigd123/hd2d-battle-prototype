extends Node
## 大地圖經濟檢查（不開畫面）：godot --headless --path . res://scenes/world_eco_check.tscn
## 後面加 -- rules、-- play、-- view 可以只跑一部分。結尾 PASS／FAIL。
##   rules  開局、價錢、徵兵、買糧、軍餉、缺糧、戰利品、被俘、強盜、存讀檔
##   play   電腦替玩家從 20 人玩 60 天（打強盜、回城補人買糧、照自動結算），看收支養不養得起；加 --seeds=幾次、--from=從第幾次
##   view   視窗打得開、按鈕有作用

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[world_eco] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var parts := Array(OS.get_cmdline_user_args())
	var all := not parts.any(func(a): return a in ["rules", "play", "view"])
	if all or "rules" in parts:
		_rules()
	if all or "play" in parts:
		_play(parts)
	if all or "view" in parts:
		await _view()
	print("[world_eco] ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)


## 其他軍隊都待著，只看玩家
func _quiet() -> WorldState:
	var w := WorldState.new_game()
	for p in w.parties.filter(WorldBandits.is_one):
		w.parties.erase(p)
	for p in w.parties:
		p["rest"] = 1 << 30
	return w


func _hours(w: WorldState, h: float) -> void:
	for i in roundi(h / WorldState.TICK):
		w.tick()
		for p in w.parties.filter(WorldBandits.is_one):
			w.parties.erase(p)


func _rules() -> void:
	var w := WorldState.new_game()
	var me := w.player()
	chk("開局 20 人、都是第 1 階、有錢有糧", WorldEco.heads(me) == 20 and me["troops"].all(func(r): return WorldEco.tier(r["loadout"]) == 1) and w.eco["gold"] == 300 and is_equal_approx(WorldEco.food_days(w), 10.0))
	chk("開局附近有強盜，看不到、不比玩家多太多", w.parties.filter(WorldBandits.is_one).size() == WorldBandits.START and w.parties.filter(WorldBandits.is_one).all(func(p):
		return p["pos"].distance_to(me["pos"]) >= WorldState.sight(me) and WorldState.count(p, "n") >= 5 and WorldState.count(p, "n") <= 22))
	var k4 := WorldEco.wage("tt:a:a_heavy_knight")
	chk("4 階騎兵日餉是 3 階步兵的 2 倍以上，5 階再更貴", k4 >= 2 * WorldEco.wage("tt:a:a_heavy_inf") and WorldEco.wage("tt:e:e_grand_knight") > k4, "%d、%d、%d" % [WorldEco.wage("tt:a:a_heavy_inf"), k4, WorldEco.wage("tt:e:e_grand_knight")])
	# 每座自己的據點都徵得到人，而且沒有領主私兵
	var good := true
	for s in WorldDefs.settlements + WorldDefs.villages:
		var of := WorldEco.offers(w, s)
		good = good and not of.is_empty() and of.all(func(o): return not TroopTree.faction(s["nation"])["troops"][o["loadout"].get_slice(":", 2)].has("lord_only") and (s["kind"] != "village" or WorldEco.tier(o["loadout"]) == 1))
	chk("161 座據點與村莊都有人可以徵、沒有領主私兵、村莊只有第 1 階", good)
	# 徵兵
	w = _quiet()
	me = w.player()
	var s := WorldDefs.settlement("a_capital")
	var o: Dictionary = WorldEco.offers(w, s)[0]
	var got := WorldEco.hire(w, s, o["loadout"], 1)
	chk("徵一人扣錢、名額少一", got == 1 and w.eco["gold"] == 300 - o["price"] and WorldEco.heads(me) == 21 and WorldEco.offers(w, s)[0]["left"] == o["left"] - 1)
	w.eco["gold"] = 1000000
	var n := 0
	for i in 40:
		for t in WorldDefs.settlements:
			for q in WorldEco.offers(w, t):
				n += WorldEco.hire(w, t, q["loadout"], 99)
	chk("徵到上限為止", WorldEco.heads(me) == WorldEco.LIMIT, str(WorldEco.heads(me)))
	var before := WorldEco.offers(w, s).map(func(q): return q["left"])
	w.ticks += int(WorldEco.RESTOCK_DAYS * 24.0 / WorldState.TICK)
	chk("過幾天換一批人", WorldEco.offers(w, s).all(func(q): return q["left"] > 0), str(before))
	# 遣散、買糧
	w = _quiet()
	me = w.player()
	me["troops"][0]["n"] -= 3
	me["troops"][0]["w"] += 3
	WorldEco.dismiss(w, me["troops"][0]["loadout"], 5)
	chk("遣散先送走傷兵", me["troops"][0]["w"] == 0 and me["troops"][0]["n"] == 9 and WorldEco.heads(me) == 15)
	w.eco["food"] = 0.0
	n = WorldEco.buy_food(w, WorldDefs.settlement("a_village_mill"), 100)
	chk("買糧：村莊便宜、錢算對", n == 100 and w.eco["gold"] == 260 and w.eco["food"] == 100.0)
	WorldEco.buy_food(w, WorldDefs.settlement("a_village_mill"), 99999)
	chk("最多帶 20 天份", WorldEco.food_days(w) <= WorldEco.CARRY_DAYS and WorldEco.food_days(w) > 19.0)
	# 過日子
	w = _quiet()
	me = w.player()
	_hours(w, 24.0)
	chk("在野外一天：軍餉 20 金、吃 20 份糧、不會憑空多人", w.eco["gold"] == 280 and absf(w.eco["food"] - 180.0) < 0.01 and WorldEco.heads(me) == 20, "%d 金、%.2f 份" % [w.eco["gold"], w.eco["food"]])
	me["inside"] = "a_capital"
	_hours(w, 24.0)
	chk("在城裡一天：軍餉 20＋伙食 10，自己帶的糧不動，也不會免費補兵", absi(w.eco["gold"] - 250) <= 1 and absf(w.eco["food"] - 180.0) < 0.01 and WorldEco.heads(me) == 20, "%d 金" % w.eco["gold"])
	me["inside"] = ""
	w.eco["food"] = 0.0
	me["troops"][0]["n"] -= 4
	me["troops"][0]["w"] += 4
	var news: Array = []
	w.events.clear()
	_hours(w, 30.0)
	news = w.events.filter(func(e): return e["kind"] == "eco")
	chk("沒東西吃：有人離開、會通知、傷兵不會好", WorldEco.hungry(w) and WorldEco.heads(me) < 20 and not news.is_empty() and WorldState.count(me, "w") == 4, "剩 %d 人" % WorldEco.heads(me))
	w.eco["gold"] = 0
	_hours(w, 24.0 * 20.0)
	chk("一直沒錢沒糧也會剩 10 個人", WorldState.count(me, "n") == WorldEco.LOYAL)
	for r in me["troops"]:
		r["n"] = 0
	me["troops"][0]["n"] = 2
	WorldEco.trim(me)
	n = 0
	for v in WorldDefs.villages.filter(func(v): return v["nation"] == "a"):
		for q in WorldEco.offers(w, v):
			n += WorldEco.hire(w, v, q["loadout"], 99)
	chk("幾乎打光又沒錢：村民免費跟你走，補到 10 人", WorldEco.heads(me) == 10 and w.eco["gold"] == 0, "%d 人" % n)
	for r in me["troops"]:
		r["n"] = 0
		r["w"] = 0
	WorldEco.trim(me)
	_hours(w, 48.0)
	var back := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
	chk("一個人都沒有也不出錯", me["troops"].is_empty() and w.to_dict() == back.to_dict(), _diff(w.to_dict(), back.to_dict()) + _diff(back.to_dict(), w.to_dict()))
	# 發不出軍餉：貴的先走
	w = _quiet()
	me = w.player()
	WorldEco._add(me, "tt:a:a_heavy_knight", 10)
	w.eco["gold"] = 0
	_hours(w, 24.0)
	chk("發不出軍餉：最貴的先走", WorldEco.heads(me) == 28 and me["troops"][-1]["n"] == 8, str(me["troops"][-1]["n"]))
	# 戰鬥
	_fights()


## 兩份世界哪裡不同，給人看的
func _diff(a: Variant, b: Variant, at := "") -> String:
	if a is Dictionary and b is Dictionary:
		for k in a:
			if not b.has(k) or [b[k]] != [a[k]]:
				return _diff(a[k], b.get(k), at + "/" + str(k))
	if a is Array and b is Array and a.size() == b.size():
		for i in a.size():
			if [a[i]] != [b[i]]:
				return _diff(a[i], b[i], at + "/" + str(i))
	return "" if [a] == [b] else "%s：%s ≠ %s" % [at, var_to_str(a).left(80), var_to_str(b).left(80)]


func _fights() -> void:
	var ends := {}
	var good := true
	for i in 60:
		var w := WorldState.new_game()
		w.ticks = i * 480
		var me := w.player()
		var foe: Dictionary = w.parties.filter(WorldBandits.is_one)[i % 3] if i % 2 == 0 else w.party("lord_b_castle_lake")
		foe["inside"] = ""
		foe["pos"] = me["pos"]
		var bandit := WorldBandits.is_one(foe)
		if i % 4 == 1:                         # 有時候給玩家一支大軍，打得贏領主
			WorldEco._add(me, "tt:a:a_heavy_knight", 100)
		var b := WorldBattle.create(w, foe["id"])
		b.can_save = false
		var gold: int = w.eco["gold"]
		b.auto_resolve()
		ends[[bandit, b.end]] = int(ends.get([bandit, b.end], 0)) + 1
		if b.end == WorldBattle.End.WIN:
			good = good and w.eco["gold"] > gold and b.report[-1].begins_with("戰利品")
			good = good and (w.party(foe["id"]).is_empty() if bandit else WorldSiege.nation(w, WorldDefs.settlement(foe["inside"])) == "b")
			if i < 6:
				print("[world_eco]     %s　%s" % [b.report[0], b.report[-1]])
		good = good and me["troops"].all(func(r): return r["cap"] == r["n"] + r["w"] and r["cap"] > 0)
	chk("60 場：打贏有錢、強盜打輸就消失、名冊對得起來", good, str(ends))
	# 跟友軍一起打：照兵力分
	var w := _quiet()
	var me := w.player()
	var mate := w.party("lord_a_town")
	var foe := w.party("lord_b_castle_lake")
	for p in [mate, foe]:
		p["inside"] = ""
		p["pos"] = me["pos"]
	var b := WorldBattle.create(w, foe["id"])
	var res := BattleResult.new()
	res.sides = [WorldFight.fresh(b.us), WorldFight.fresh(b.them)]
	for e in res.sides[1]:
		e["dead"] = e["start"]
		e["alive"] = 0
	var shared: int = WorldEco.spoils(b, res)["gold"]
	b.us = [me]
	var alone: int = WorldEco.spoils(b, res)["gold"]
	chk("跟友軍一起打，戰利品照兵力分", shared > 0 and shared < alone / 5, "20 人跟著 190 人的友軍分 %d 金，自己吃是 %d" % [shared, alone])
	var had: int = w.eco["gold"]
	WorldEco.captured(w)
	chk("被俘：錢少一半、沒糧", w.eco["gold"] == had / 2 and w.eco["food"] == 0.0)
	# 存讀檔後接著跑相同；舊存檔沒有經濟也能讀
	w = WorldState.new_game()
	w.go_town(WorldDefs.PLAYER, "a_village_mill")
	for i in 700:
		w.tick()
	WorldEco.hire(w, WorldDefs.settlement("a_village_mill"), WorldEco.offers(w, WorldDefs.settlement("a_village_mill"))[0]["loadout"], 2)
	var v := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
	good = v.to_dict() == w.to_dict()
	var why := _diff(w.to_dict(), v.to_dict())
	for i in 24 * 10 * 20:
		w.tick()
		v.tick()
	chk("存讀檔後狀態相同，接著跑 10 天也相同（含強盜）", good and v.to_dict() == w.to_dict() and w.parties.any(WorldBandits.is_one), why + _diff(w.to_dict(), v.to_dict()))
	var old := w.to_dict()
	old.erase("eco")
	chk("沒有經濟的舊存檔讀得進來", WorldState.from_dict(JSON.parse_string(JSON.stringify(old, "", true, true))).eco["gold"] == WorldEco.START_GOLD)


# ---------------------------------------------------------------------------
# 從 20 人玩 60 天
# ---------------------------------------------------------------------------
func _play(args: Array) -> void:
	var seeds := 2
	var from := 0
	for a in args:
		if a.begins_with("--seeds="):
			seeds = int(a.get_slice("=", 1))
		if a.begins_with("--from="):
			from = int(a.get_slice("=", 1))
	var fine := 0                              # 開局的兵加錢值 500 金，至少要翻倍
	for i in seeds:
		var r := _life(from + i)
		fine += int(r["worth"] >= 1000)
	chk("從 20 人開始玩 60 天，兵加錢的身價至少翻倍", fine == seeds, "%d／%d" % [fine, seeds])


## 規則很笨的玩家：看得到打得贏的強盜就追；沒錢沒糧、人少就回最近的自己村莊或據點補；被領主追就躲進城
func _life(k: int) -> Dictionary:
	var w := WorldState.new_game()
	var home: Dictionary = WorldDefs.settlements.filter(func(s): return s["nation"] == "a")[k * 5 % 18]
	w.player()["pos"] = WorldState.gate(home)
	for p in w.parties.filter(WorldBandits.is_one):
		w.parties.erase(p)
	w.ticks = k * 7
	var me := w.player()
	var log := {"win": 0, "lose": 0, "loot": 0, "wage": 0, "left": 0, "lord": 0}
	var line := ""
	var visit := 0
	for t in int(60 * 24 / WorldState.TICK):
		w.tick()
		for e in w.events:
			if e["kind"] == "eco":
				log["left"] += 1
			if e["kind"] == "meet" and WorldDefs.PLAYER in [e["party"], e["id"]]:
				var id: String = e["id"] if e["party"] == WorldDefs.PLAYER else e["party"]
				var foe := w.party(id)
				if foe.is_empty() or foe["nation"] == me["nation"]:
					continue
				if not WorldBandits.is_one(foe):
					log["lord"] += 1
				if WorldBattle.odds(me, foe) < 1.0:
					WorldBattle.withdraw(w, id, e["party"] != WorldDefs.PLAYER)
					continue
				var b := WorldBattle.create(w, id)
				b.can_save = false
				var g: int = w.eco["gold"]
				b.auto_resolve()
				log["win" if b.won() else "lose"] += 1
				log["loot"] += maxi(w.eco["gold"] - g, 0)
				break
			if e["kind"] == "arrive" and e["party"] == WorldDefs.PLAYER:
				_shop(w, WorldDefs.settlement(e["id"]))
				visit = w.ticks
		w.events.clear()
		if t % 480 == 0 and t % (480 * 10) == 0:
			line += " %d人/%d金" % [WorldEco.heads(me), w.eco["gold"]]
		if t % 10 != 0 or w.ticks < int(me["rest"]):
			continue
		if me["inside"] != "" and w.ticks - visit > 240:
			me["inside"] = ""
		if me["go"]["kind"] == "party" and not w.party(me["go"]["id"]).is_empty():
			continue
		var pick := {}
		for p in w.parties:
			if WorldBandits.is_one(p) and p["pos"].distance_to(me["pos"]) < WorldState.sight(me) and WorldBattle.odds(me, p) > 1.25:
				pick = p
		if not pick.is_empty() and WorldEco.food_days(w) > 1.0:
			w.go_party(WorldDefs.PLAYER, pick["id"])
		elif me["go"]["kind"] == "":
			# 沒看到：在自己國家的村莊之間走，順便補人補糧
			var near: Array = WorldDefs.villages.filter(func(v): return v["nation"] == "a" and v["at"].distance_to(me["pos"]) < 160.0 and v["at"].distance_to(me["pos"]) > 12.0)
			if not near.is_empty():
				w.go_town(WorldDefs.PLAYER, near[(t / 10 + k) % near.size()]["id"])
	log["men"] = WorldEco.heads(me)
	log["worth"] = int(w.eco["gold"])
	for r in me["troops"]:
		log["worth"] += int(r["cap"]) * WorldEco.hire_price(r["loadout"])
	print("[world_eco]     第 %d 次（%s）每 10 天：%s → %d 人、%d 金、日餉 %d；勝 %d 敗 %d、戰利品 %d 金、缺糧缺餉 %d 次、遇到領主 %d 次" % [k, home["name"], line, log["men"], w.eco["gold"], WorldEco.wages(me), log["win"], log["lose"], log["loot"], log["left"], log["lord"]])
	return log


## 先留 5 天軍餉，剩下的錢徵兵；糧補到 10 天
func _shop(w: WorldState, s: Dictionary) -> void:
	if WorldSiege.nation(w, s) != w.player()["nation"]:
		return
	WorldEco.buy_food(w, s, maxi(int(WorldEco.eaters(w.player()) * 10.0 - float(w.eco["food"])), 0))
	for o in WorldEco.offers(w, s):
		while o["left"] > 0 and int(w.eco["gold"]) - int(o["price"]) >= WorldEco.wages(w.player()) * 8 or o["price"] == 0:
			if WorldEco.hire(w, s, o["loadout"], 1) == 0:
				break
			o["left"] -= 1


func _view() -> void:
	var view: Node = load("res://scenes/world_map.tscn").instantiate()
	add_child(view)
	for i in 3:
		await get_tree().process_frame
	var w: WorldState = view.world
	print("[world_eco]     ", view.ui._top.text)
	chk("狀態列有錢和糧", "金幣 300" in view.ui._top.text and "夠吃 10.0 天" in view.ui._top.text)
	w.eco["gold"] = 5000
	for id in ["a_village_mill", "a_capital"]:
		WorldEcoUi.show(view.ui, id)
		await get_tree().process_frame
		var had := WorldEco.heads(w.player())
		for i in 3:
			var plus: Array = view.ui._menu.find_children("*", "Button", true, false).filter(func(b): return b.text == "＋5" and not b.disabled)
			plus[-1].pressed.emit()
			await get_tree().process_frame
		chk("%s：按徵兵有用" % id, WorldEco.heads(w.player()) > had)
		had = WorldEco.heads(w.player())
		view.ui._menu.find_children("*", "Button", true, false).filter(func(b): return b.text == "－1")[0].pressed.emit()
		var food: float = w.eco["food"]
		view.ui._menu.find_children("*", "Button", true, false).filter(func(b): return b.text == "買滿")[0].pressed.emit()
		chk("%s：遣散、買糧有用" % id, WorldEco.heads(w.player()) == had - 1 and w.eco["food"] > food)
		view.ui.close_menu()
	view._read_events()
	w.events.append({"kind": "arrive", "party": WorldDefs.PLAYER, "id": "a_village_mill"})
	view._read_events()
	chk("走到自己的村莊會打開視窗", view.ui.menu_open())
	view.ui.close_menu()
	var foe: Dictionary = w.parties.filter(WorldBandits.is_one)[0]
	foe["pos"] = w.player()["pos"] + Vector2(5, 0)
	view.ui.show_encounter(foe["id"], true)
	await get_tree().process_frame
	chk("遇到強盜的視窗打得開", view.ui.menu_open())
	view.ui.close_menu()
	WorldBandits.remove(w, foe)
	view._read_events()
	for i in 3:
		await get_tree().process_frame
	view.free()
