extends Node
## 任務與旅店傭兵的檢查（不開畫面）：godot --headless --path . res://scenes/world_quests_check.tscn
## 後面加 -- rules、-- view、-- play 可以只跑一部分；play 是電腦代玩（--seeds=幾次 --from=第幾次 --days=幾天，一次約 1 分鐘），只印結果。結尾 PASS／FAIL。

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[world_quests] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var parts := Array(OS.get_cmdline_user_args())
	var all := not parts.any(func(a): return a in ["rules", "view", "play"])
	if all or "rules" in parts:
		_offers()
		_rules()
		_inn()
		_rumors()
	if all or "view" in parts:
		await _view()
	if "play" in parts:
		_play(parts)
	print("[world_quests] ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)


func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	return r


func _big(w: WorldState, n := 300) -> void:
	WorldEco._add(w.player(), "tt:a:a_swordsman", n)


## 直接出一件指定的任務並接下
func _take(w: WorldState, key: String, kind: String, to := "") -> Dictionary:
	var q := WorldQuests.make(w, key, kind, _rng())
	if q.is_empty():
		return {}
	if to != "":
		q["to"] = to
	WorldQuests.board(w, key)
	w.quests["board"][key]["list"] = [q]
	return q if WorldQuests.accept(w, q) else {}


func _fight(w: WorldState, foe: String, how: WorldBattle.End) -> WorldBattle:
	w.party(foe)["inside"] = ""
	w.party(foe)["pos"] = w.player()["pos"] + Vector2(1, 0)
	var b := WorldBattle.create(w, foe)
	return _end(b, how)


func _end(b: WorldBattle, how: WorldBattle.End) -> WorldBattle:
	b.can_save = false
	var res := BattleResult.new()
	res.player_side = 0
	res.sides = [WorldFight.fresh(b.us), WorldFight.fresh(b.them)]
	res.winner = 0 if how == WorldBattle.End.WIN else 1
	b._close(how, res)
	return b


func _hours(w: WorldState, h: float) -> void:
	for i in int(h / WorldState.TICK):
		w.tick()


## 各地出的任務：都合理、看得懂、同一批不變
func _offers() -> void:
	var w := WorldState.new_game()
	_big(w, 80)
	w.eco["renown"] = 200
	var seen := {}
	var keys: Array = []
	for s in WorldDefs.settlements + WorldDefs.villages:
		if s["nation"] == "a":
			keys.append("office:" + s["id"])
			if WorldInn.has(s):
				keys.append("inn:" + s["id"])
	for p in w.parties:
		if p["nation"] == "a" and WorldBonds.is_lord(p["id"]):
			keys.append("lord:" + p["id"])
	var empty := 0
	var total := 0
	var bad: Array = []
	for day in 4:
		for key in keys:
			var list := WorldQuests.board(w, key)
			total += 1
			empty += int(list.is_empty())
			for q in list:
				seen[q["kind"]] = seen.get(q["kind"], []) + [q["gold"]]
				if q["gold"] <= 0 or q["days"] <= 1 or WorldQuests.pitch(w, q).contains("{") or WorldQuests.goal(w, q).contains("{") or (WorldQuests.spots(w, q).is_empty() and q["kind"] != "beat"):
					bad.append(q)
			if WorldQuests.board(w, key) != list:
				bad.append(key)
		_hours(w, 24 * 5)
	for kind in WorldQuests.KINDS:
		var g: Array = seen.get(kind, [])
		print("[world_quests]     %s %d 件，酬勞 %s" % [WorldQuests.KINDS[kind]["name"], g.size(), "%d～%d 金" % [g.min(), g.max()] if not g.is_empty() else "—"])
	chk("每一件都寫得出說明、有酬勞與期限，同一批內容不變", bad.is_empty(), str(bad.slice(0, 2)))
	chk("平常的八種都出現過（解圍要剛好有城被圍）", WorldQuests.KINDS.keys().all(func(k): return seen.has(k) or k == "relief"))
	chk("大多數人都有事要託你", empty * 4 < total, "%d／%d 沒有事" % [empty, total])


func _rules() -> void:
	var w := WorldState.new_game()
	var me := w.player()
	var king := "lord:lord_a_capital"
	var lord := "lord:lord_a_castle"
	chk("國王要有名聲才理你，討厭你的領主、別國的不託你", WorldQuests.closed(w, king) != "" and WorldQuests.closed(w, "office:b_capital") != "" and WorldQuests.closed(w, lord) == "")
	w.bonds["me"]["lord_a_castle"] = WorldBonds.COLD
	chk("討厭你的領主不託你", WorldQuests.closed(w, lord) != "" and WorldQuests.board(w, lord).is_empty())
	w.bonds["me"].clear()
	chk("人太少不會叫你去攻城", WorldQuests.make(w, lord, "take", _rng()).is_empty() and WorldQuests.make(w, lord, "beat", _rng()).is_empty())
	# 剿匪
	var q := _take(w, "office:a_village_mill", "bounty")
	var gold: int = w.eco["gold"]
	_big(w)
	me["inside"] = ""
	var b := _fight(w, q["to"], WorldBattle.End.WIN)
	var seat: String = WorldQuests._friend(w, "office:a_village_mill")
	chk("打散那股強盜就完成，馬上拿錢，村長託的算給這裡的領主好感", w.quests["on"].is_empty() and w.quests["done"] == 1 and w.eco["gold"] == gold + q["gold"] and WorldBonds.of(w, seat) == 1, b.report[-1])
	# 運貨、巡視、護送
	q = _take(w, "office:a_capital", "goods")
	w.go_town(WorldDefs.PLAYER, q["to"])
	me["safe"] = 1 << 30
	var plan: int = q["days"]
	while me["go"]["kind"] != "" and w.ticks < int(q["until"]):
		w.tick()
	chk("運貨走到就完成，期限夠用", w.quests["done"] == 2 and me["inside"] == q["to"], "期限 %d 天，剩 %d 天" % [plan, WorldQuests.days_left(w, q)])
	w.events.clear()
	q = _take(w, "office:a_castle", "patrol")
	for id in q["list"].duplicate():
		w.go_town(WorldDefs.PLAYER, id)
		while me["go"]["kind"] != "":
			w.tick()
	chk("巡視完所有村莊就完成", w.quests["done"] == 3 and q["got"] == q["n"], "；".join(w.events.filter(func(e): return e["kind"] == "eco").map(func(e): return e["text"])))
	me["pos"] = WorldState.gate(WorldDefs.settlement("a_capital"))
	me["inside"] = ""
	q = _take(w, "inn:a_capital", "escort")
	q["sprung"] = false
	w.go_town(WorldDefs.PLAYER, q["to"])
	me["safe"] = 0
	w.parties = w.parties.filter(func(p): return not WorldBandits.is_one(p))      # 路上沒有別的強盜
	var met := ""
	while me["go"]["kind"] != "" and met == "":
		w.tick()
		for e in w.events:
			if e["kind"] == "meet" and e["id"] == WorldDefs.PLAYER and w.party(e["party"]).has("hunt"):
				met = e["party"]
		w.events.clear()
	chk("護送途中有埋伏追上來", met != "", "%d 人" % (WorldState.count(w.party(met), "n") if met != "" else 0))
	if met != "":
		b = _fight(w, met, WorldBattle.End.LOSE)
		chk("打輸就失敗，那家旅店暫時不託你", w.quests["on"].is_empty() and WorldQuests.closed(w, q["from"]) != "" and not w.party(met).has("hunt"), b.report[-1])
	# 送信、交人
	w = WorldState.new_game()
	me = w.player()
	q = _take(w, lord, "letter")
	var to: String = q["to"]
	chk("跟收信人見面就交出去", WorldQuests.met(w, "lord_a_capital" if to != "lord_a_capital" else "lord_a_town").is_empty() and WorldQuests.met(w, to).size() == 1 and WorldBonds.of(w, "lord_a_castle") >= 1)
	q = _take(w, "lord:lord_a_town", "recruits")
	q["unit"] = 0
	chk("人不夠交不出去", WorldQuests.hand_over(w, q) == "" and w.quests["on"].size() == 1)
	_big(w, 20)
	var heads := WorldEco.heads(me)
	gold = w.eco["gold"]
	var line := WorldQuests.hand_over(w, q)
	chk("交人：少掉指定的人數，拿到錢", WorldEco.heads(me) == heads - int(q["n"]) and w.eco["gold"] == gold + int(q["gold"]), line)
	# 打仗的
	_big(w)
	me["inside"] = ""
	q = _take(w, lord, "beat", "b")
	_fight(w, "lord_c_castle", WorldBattle.End.WIN)
	chk("打贏別國的不算", w.quests["on"].size() == 1)
	_fight(w, "lord_b_castle_lake", WorldBattle.End.WIN)
	chk("打贏指定國家的領主就完成", w.quests["on"].is_empty())
	q = _take(w, king, "take") if WorldQuests.closed(w, king) == "" else _take(w, lord, "take")
	var goal := WorldDefs.settlement(q["to"])
	me["pos"] = WorldState.gate(goal)
	WorldSiege.player_camp(w, goal)
	b = _end(WorldBattle.create_siege(w, q["to"]), WorldBattle.End.WIN)
	chk("自己攻下指定的據點就完成", w.quests["on"].is_empty() and WorldSiege.nation(w, goal) == "a", b.report[-1])
	q = _take(w, lord, "take")
	w.owners[q["to"]] = {"nation": "a", "by": "lord_a_town"}
	w.events.clear()
	_hours(w, 1)
	chk("友軍先攻下就取消，不算你的錯", w.quests["on"].is_empty() and WorldQuests.closed(w, lord) == "", w.events.filter(func(e): return e["kind"] == "eco")[0]["text"])
	# 解圍
	var foe := w.party("lord_b_castle_lake")
	foe["pos"] = WorldState.gate(WorldDefs.settlement("a_castle_north"))
	foe["inside"] = ""
	foe["fight"] = ""
	WorldSiege._camp(w, foe, WorldDefs.settlement("a_castle_north"))
	if WorldSiege.at(w, "a_castle_north").is_empty():
		w.sieges.append({"town": "a_castle_north", "nation": "b", "since": w.ticks, "until": w.ticks + 10000, "storm": false})
	foe["siege"] = "a_castle_north"
	me["pos"] = foe["pos"]
	q = _take(w, lord, "relief")
	b = _fight(w, foe["id"], WorldBattle.End.WIN)
	chk("打退圍城的敵軍就完成", not q.is_empty() and w.quests["on"].is_empty(), b.report[-1])
	# 期限、放棄、上限
	q = _take(w, "office:a_castle", "patrol")
	q["until"] = w.ticks + 1
	var was := WorldBonds.of(w, WorldQuests._friend(w, "office:a_castle"))
	_hours(w, 1)
	chk("過期算失敗，扣一點好感", w.quests["on"].is_empty() and WorldBonds.of(w, WorldQuests._friend(w, "office:a_castle")) == was - 1)
	for i in 7:
		w.quests["sour"].clear()
		_take(w, "office:" + ["a_castle", "a_village_mill", "a_village_river"][i % 3], "bounty" if i % 3 > 0 else "patrol")
	chk("同時最多 %d 件" % WorldQuests.MAX, w.quests["on"].size() == WorldQuests.MAX)
	WorldInn.hire(w, WorldDefs.settlement("a_capital"), 0, 1)
	var v := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
	var same := v.to_dict() == w.to_dict()
	_hours(w, 24 * 4)
	_hours(v, 24 * 4)
	chk("存讀檔相同，接著跑 4 天也相同", same and v.to_dict() == w.to_dict())
	var old := w.to_dict()
	old.erase("quests")
	chk("舊存檔讀得進來", WorldState.from_dict(JSON.parse_string(JSON.stringify(old))).quests == WorldQuests.fresh())


func _inn() -> void:
	var w := WorldState.new_game()
	w.eco["gold"] = 1000000
	w.eco["renown"] = 100000
	var by := {}
	var none := 0
	var foreign := 0
	var n := 0
	for i in 60:
		w.ticks = i * int(5 * 24 / WorldState.TICK)
		for s in WorldDefs.settlements.filter(func(e): return WorldInn.has(e)):
			var list := WorldInn.bands(w, s)
			none += int(list.is_empty())
			for b in list:
				n += 1
				by[WorldEco.tier(b["loadout"])] = by.get(WorldEco.tier(b["loadout"]), 0) + 1
				foreign += int(b["loadout"].get_slice(":", 1) != s["nation"])
	chk("傭兵都是第 2～4 階，有本地也有別國的", by.keys().all(func(t): return t in [2, 3, 4]) and foreign > 0, "%s，別國 %d／%d，沒人的旅店 %d 次" % [by, foreign, n, none])
	var town := WorldDefs.settlement("a_capital")
	w.ticks = 0
	while WorldInn.bands(w, town).is_empty():
		w.ticks += int(5 * 24 / WorldState.TICK)
	var b: Dictionary = WorldInn.bands(w, town)[0]
	var heads := WorldEco.heads(w.player())
	var got := WorldInn.hire(w, town, b["i"], 2)
	var got2 := WorldInn.hire(w, town, b["i"], 99)
	chk("雇用：扣錢、加人、雇完就沒了；比徵兵貴", got == 2 and got + got2 == b["left"] and WorldEco.heads(w.player()) == heads + b["left"] and w.eco["gold"] == 1000000 - b["left"] * b["price"]
		and WorldInn.bands(w, town)[0]["left"] == 0 and b["price"] >= WorldEco.hire_price(b["loadout"]) * 2)
	chk("城堡、村莊沒有旅店", WorldInn.bands(w, WorldDefs.settlement("a_castle")).is_empty())


func _rumors() -> void:
	var w := WorldState.new_game()
	var near := WorldRumors.gangs(w, "a_capital")
	chk("旅店說得出附近的強盜", near.size() == WorldRumors.GANGS, "，".join(near.map(WorldRumors.gang_text)))
	chk("剛開局沒有戰事", WorldRumors.wars(w, "a_capital").is_empty())
	# 圍城、集結、行軍、交戰
	var foe := w.party("lord_d_capital")
	foe["siege"] = "a_castle"
	w.sieges.append({"town": "a_castle", "nation": "d", "since": 0, "until": 999999, "storm": false})
	var c := {"nation": "e", "kind": "attack", "target": "a_town", "rally": "e_capital", "by": "lord_e_capital", "who": ["lord_e_capital"], "spots": ["lord_e_capital"], "since": 0, "march": -1, "pace": 0.0}
	w.campaigns.append(c)
	var goal: String = WorldDefs.settlement("a_town")["name"]
	var said := WorldRumors.wars(w, "a_capital")
	chk("說得出圍城；還在集結的不說要打哪裡", said.size() == 2 and said.any(func(t): return WorldDefs.settlement("a_castle")["name"] in t) and not said.any(func(t): return goal in t), "；".join(said))
	c["march"] = 1
	said = WorldRumors.wars(w, "a_capital")
	chk("大軍出發後說得出往哪裡去", said.any(func(t): return goal in t), "；".join(said))
	c["nation"] = "a"
	chk("自己國家的召集不重複說", WorldRumors.wars(w, "a_capital").size() == 1)
	# 打聽領主
	w.eco["gold"] = WorldRumors.PRICE + WorldRumors.PRICE_FOE
	var a := WorldRumors.ask(w, "lord_a_castle")
	var b := WorldRumors.ask(w, "lord_e_capital")
	chk("打聽領主：自己國家的比較便宜，錢不夠就不說", a != "" and b != "" and w.eco["gold"] == 0 and WorldRumors.ask(w, "lord_b_capital") == "" and w.quests["heard"].size() == 2, a + b)
	var at := WorldRumors.spot(w.quests["heard"][1])
	w.party("lord_e_capital")["pos"] += Vector2(50, 0)
	chk("標的是打聽時的位置，再問一次才更新", WorldRumors.spot(w.quests["heard"][1]) == at)
	w.eco["gold"] = 1000
	WorldRumors.ask(w, "lord_e_capital")
	chk("再問一次換成新的，不會重複", w.quests["heard"].size() == 2 and WorldRumors.spot(w.quests["heard"][1]) != at)
	var back := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict())))
	chk("存檔記得聽到的消息", back.quests["heard"] == w.quests["heard"], str(back.quests["heard"]))
	var old := w.to_dict()
	old["quests"].erase("heard")
	chk("舊存檔讀得進來", WorldState.from_dict(JSON.parse_string(JSON.stringify(old))).quests["heard"] == [])
	w.ticks += int(WorldRumors.MARK_DAYS * 24.0 / WorldState.TICK)
	WorldRumors.tick(w)
	chk("兩天後不再標", w.quests["heard"].is_empty())


func _press(view: Node, text: String) -> void:
	view.ui._menu.find_children("*", "Button", true, false).filter(func(b): return b.text.begins_with(text) and not b.disabled)[0].pressed.emit()


func _view() -> void:
	var view: Node = load("res://scenes/world_map.tscn").instantiate()
	add_child(view)
	await get_tree().process_frame
	var w: WorldState = view.world
	w.eco["gold"] = 100000
	var me := w.player()
	me["inside"] = "a_capital"
	view.ui.show_town("a_capital")
	chk("首都面板有旅店與鎮長", view.ui._town_quest.get_child(1).visible and "鎮長" in view.ui._town_quest.get_child(0).text)
	view.ui._town_quest.get_child(0).pressed.emit()
	_press(view, "接下")
	chk("在鎮長那裡接得到任務", w.quests["on"].size() == 1 and view.ui.menu_open())
	_press(view, "離開")
	while WorldInn.bands(w, WorldDefs.settlement("a_capital")).is_empty():
		w.ticks += 2400
	w.quests["on"][0]["until"] = 1 << 30
	view.ui._town_quest.get_child(1).pressed.emit()
	var had := WorldEco.heads(me)
	_press(view, "＋1")
	chk("旅店雇得到傭兵", WorldEco.heads(me) == had + 1 and view.ui.menu_open())
	_press(view, "「最近有什麼消息")
	chk("聽到的強盜記在地圖上", w.quests["heard"].size() == WorldRumors.gangs(w, "a_capital").size() and view.ui.menu_open())
	_press(view, "「我想打聽")
	var gold: int = w.eco["gold"]
	_press(view, w.party("lord_a_castle")["name"])
	chk("付錢打聽到領主", w.eco["gold"] == gold - WorldRumors.PRICE and w.quests["heard"].any(func(h): return h["id"] == "lord_a_castle"))
	_press(view, "返回")
	_press(view, "返回")
	_press(view, "＋1")
	chk("問完回到旅店", view.ui.menu_open())
	view.ui.close_menu()
	var far: Dictionary = w.quests["heard"].filter(func(h): return h["id"] == "lord_a_castle")[0]
	for i in 3:
		await get_tree().process_frame
	var marks: Array = view.find_children("*", "Label3D", true, false).filter(func(l): return l.visible and l.text == "？" + w.party(far["id"])["name"])
	chk("地圖上標出打聽到的領主", marks.size() == 1 and marks[0].position.distance_to(WorldMapArt.at3(WorldRumors.spot(far), WorldQuestMarks.UP_GANG)) < 0.1)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_J
	key.pressed = true
	view._unhandled_input(key)
	_press(view, "放棄")
	chk("放棄要按兩次", w.quests["on"].size() == 1)
	_press(view, "確定放棄")
	chk("按 J 看任務、放棄", w.quests["on"].is_empty() and view.ui.menu_open())
	view.ui.close_menu()
	WorldEcoUi.show(view.ui, "a_village_mill")
	_press(view, "找村長")
	_press(view, "離開")
	chk("村莊視窗找得到村長，離開回到原本的視窗", view.ui.menu_open())
	WorldBondsUi.talk(view.ui, "lord_a_castle")
	_press(view, "「有什麼事")
	chk("領主可以託事", view.ui.menu_open())
	for kind in ["bounty", "patrol", "recruits"]:
		w.quests["sour"].clear()
		_take(w, "office:a_castle", kind)
	for i in 3:
		await get_tree().process_frame
	WorldQuestsUi.journal(view.ui)
	view.ui.close_menu()
	view.ui.toggle_overview()
	await get_tree().process_frame
	view.ui.close_menu()
	view.free()


# ---------------------------------------------------------------------------
# 電腦代玩：到處接任務、照著做，看賺多少、做得完幾成
# ---------------------------------------------------------------------------
func _arg(args: Array, name: String, other: int) -> int:
	for a in args:
		if a.begins_with("--%s=" % name):
			return int(a.get_slice("=", 1))
	return other


func _play(args: Array) -> void:
	for i in _arg(args, "seeds", 1):
		_life(_arg(args, "from", 0) + i, _arg(args, "days", 40))


func _life(k: int, days: int) -> void:
	var w := WorldState.new_game()
	var st: CharacterStats = GameConfig.char_stats["knight"]
	st.reset_growth()
	var me := w.player()
	me["pos"] = WorldState.gate(WorldDefs.settlements.filter(func(s): return s["nation"] == "a")[k * 5 % 18])
	var log := {}
	var pay := 0
	var line := ""
	var war := {"win": 0, "lose": 0, "quit": 0}
	var note := func(text: String) -> void:
		for how: String in ["任務完成", "任務失敗", "任務取消"]:
			if text.begins_with(how):
				var key: String = how.substr(2) + " " + text.get_slice("「", 1).get_slice("：", 0)
				log[key] = log.get(key, 0) + 1
	for t in int(days * 24 / WorldState.TICK):
		w.tick()
		var evs := w.events
		w.events = []
		for e in evs:
			if e["kind"] == "eco":
				note.call(e["text"])
			if e["kind"] == "meet" and WorldDefs.PLAYER in [e["party"], e["id"]]:
				var id: String = e["id"] if e["party"] == WorldDefs.PLAYER else e["party"]
				var foe := w.party(id)
				if foe.is_empty():
					continue
				if foe["nation"] == me["nation"]:
					WorldQuests.met(w, id).map(note)
					_ask(w, "lord:" + id)
					continue
				if WorldBattle.odds(me, foe) < 1.0:
					WorldBattle.withdraw(w, id, e["party"] != WorldDefs.PLAYER)
					war["quit"] += 1
					continue
				var b := WorldBattle.create(w, id)
				b.can_save = false
				b.auto_resolve()
				b.report.map(note)
				war["win" if b.won() else "lose"] += 1
				while st.spend_point("command"):
					pass
				break
			if e["kind"] == "arrive" and e["party"] == WorldDefs.PLAYER:
				_visit(w, e["id"], note)
		if t % 4800 == 0:
			line += " %d人/%d金/聲望%d" % [WorldEco.heads(me), w.eco["gold"], w.eco["renown"]]
		if t % 10 != 0 or w.ticks < int(me["rest"]):
			continue
		if me["go"]["kind"] == "":
			_next(w, k + t / 10)
	print("[world_quests]     第 %d 次每 10 天：%s → %d 人、%d 金、聲望 %d；完成 %d 件；戰 %s；%s" % [k, line, WorldEco.heads(me), w.eco["gold"], w.eco["renown"], w.quests["done"], war, log])


func _ask(w: WorldState, key: String) -> void:
	for q in WorldQuests.board(w, key).duplicate():
		if q["kind"] in ["take", "relief", "beat", "recruits"] or (q["kind"] == "bounty" and WorldBattle.odds(w.player(), w.party(q["to"])) < 1.1):
			continue
		WorldQuests.accept(w, q)


func _visit(w: WorldState, id: String, note: Callable) -> void:
	var s := WorldDefs.settlement(id)
	if WorldSiege.nation(w, s) != "a":
		return
	WorldLoot.sell_all(w, s)
	WorldEco.buy_food(w, s, maxi(int(WorldEco.eaters(w.player()) * 10.0 - float(w.eco["food"])), 0))
	for o in WorldEco.offers(w, s):
		while o["left"] > 0 and int(w.eco["gold"]) - int(o["price"]) >= WorldEco.wages(w.player()) * 8 and WorldEco.hire(w, s, o["loadout"], 1) > 0:
			o["left"] -= 1
	for r in w.player()["troops"].duplicate():
		for to in WorldUpgrade.options(r["loadout"]).slice(0, 1):
			if int(w.eco["gold"]) > WorldEco.wages(w.player()) * 8 + WorldUpgrade.price(r["loadout"], to) * WorldUpgrade.ready(r):
				WorldUpgrade.upgrade(w, r["loadout"], to, 99)
	for p in w.parties:
		if p["inside"] == id and WorldBonds.is_lord(p["id"]):
			WorldQuests.met(w, p["id"]).map(note)
			_ask(w, "lord:" + p["id"])
	_ask(w, "office:" + id)
	if WorldInn.has(s):
		_ask(w, "inn:" + id)


## 先做期限最近的；沒有事就去附近的據點問
func _next(w: WorldState, k: int) -> void:
	var on: Array = w.quests["on"].duplicate()
	on.sort_custom(func(a, b): return a["until"] < b["until"])
	for q in on:
		var to: String = q["list"][0] if q["kind"] == "patrol" else q["to"]
		if not WorldDefs.settlement(to).is_empty():
			if w.go_town(WorldDefs.PLAYER, to):
				return
		elif w.party(to)["inside"] != "":
			if w.go_town(WorldDefs.PLAYER, w.party(to)["inside"]):
				return
		elif w.go_party(WorldDefs.PLAYER, to):
			return
	var me := w.player()
	var near: Array = (WorldDefs.villages + WorldDefs.settlements).filter(func(v): return WorldSiege.nation(w, v) == "a" and v["at"].distance_to(me["pos"]) < 160.0 and v["at"].distance_to(me["pos"]) > 12.0)
	if not near.is_empty():
		w.go_town(WorldDefs.PLAYER, near[k % near.size()]["id"])
