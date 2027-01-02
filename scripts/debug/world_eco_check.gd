extends Node
## 大地圖經濟檢查（不開畫面）：godot --headless --path . res://scenes/world_eco_check.tscn
## 後面加 -- rules、-- skills、-- shop、-- play、-- view 可以只跑一部分。結尾 PASS／FAIL。
##   skills 隊伍技能：點數、六項效果、視窗
##   rules  開局、價錢、徵兵、買糧、軍餉、缺糧、戰利品、被俘、強盜、存讀檔
##   shop   商店的貨色、買賣、穿脫、存讀檔，真的開一場野戰與攻城看裝備有沒有帶進去
##   play   電腦替玩家從 20 人玩 60 天（打強盜、回城補人買糧、照自動結算），看收支養不養得起；加 --seeds=幾次、--from=從第幾次、--mix（隊伍技能輪流加；不加就全部加統率）
##   view   視窗打得開、按鈕有作用

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[world_eco] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var parts := Array(OS.get_cmdline_user_args())
	var all := not parts.any(func(a): return a in ["rules", "skills", "shop", "play", "view"])
	if all or "rules" in parts:
		_rules()
	if all or "shop" in parts:
		_shop_rules()
		_dressed()
	if all or "skills" in parts:
		await _skills()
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
	var gang := w.parties.filter(WorldBandits.is_one)
	var men := gang.map(func(p): return WorldState.count(p, "n"))
	chk("五國境內都有強盜，開局看不到、6～32 人、都是第 2 階", gang.size() == 72 and gang.all(func(p):
		return p["pos"].distance_to(me["pos"]) >= WorldState.sight(me) and WorldDefs.grid.nation_at(p["pos"]) == p["land"] and p["troops"].all(func(r): return WorldEco.tier(r["loadout"]) == 2))
		and men.min() >= 6 and men.max() <= 32, "%d 股，%s" % [gang.size(), men])
	var before_at := gang.map(func(p): return p["pos"])
	chk("四國各有自己的強盜，艾森哈特只有流寇", ["any", "a", "b", "c", "d"].map(func(k): return gang.filter(func(p): return p["gang"] == k).size()) == [29, 12, 12, 9, 10]
		and gang.filter(func(p): return p["land"] == "e").all(func(p): return p["name"] == "流寇"))
	var slow := Time.get_ticks_usec()
	for i in 24 * 20:
		w.tick()
	slow = Time.get_ticks_usec() - slow
	var moved := 0
	for i in gang.size():
		moved += int(gang[i]["pos"].distance_to(before_at[i]) > 20.0)
	chk("一天後多半走遠了，沒走到境外，本國的多半還在本國", moved > 54 and gang.all(func(p): return WorldDefs.grid.nation_at(p["pos"]) != "")
		and gang.filter(func(p): return p["gang"] != "any" and WorldDefs.grid.nation_at(p["pos"]) != p["land"]).size() <= 4, "%d 股，四倍速每秒計算 %.0f 毫秒" % [moved, slow / 480.0 * 0.08])
	w = WorldState.new_game()
	me = w.player()
	var k4 := WorldEco.wage("tt:a:a_heavy_knight")
	chk("4 階騎兵日餉是 3 階步兵的 2 倍以上，5 階再更貴", k4 >= 2 * WorldEco.wage("tt:a:a_heavy_inf") and WorldEco.wage("tt:e:e_grand_knight") > k4, "%d、%d、%d" % [WorldEco.wage("tt:a:a_heavy_inf"), k4, WorldEco.wage("tt:e:e_grand_knight")])
	# 每座自己的據點都徵得到人，而且沒有領主私兵
	var good := true
	for s in WorldDefs.settlements + WorldDefs.villages:
		var of := WorldEco.offers(w, s)
		good = good and not of.is_empty() and of.all(func(o): return not TroopTree.faction(s["nation"])["troops"][o["loadout"].get_slice(":", 2)].has("lord_only") and WorldEco.tier(o["loadout"]) <= (1 if s["kind"] == "village" else 2))
	chk("161 座據點與村莊都有人可以徵、沒有領主私兵、村莊只有第 1 階、其他最高第 2 階", good)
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
	chk("徵到上限為止", WorldEco.heads(me) == 50, str(WorldEco.heads(me)))
	var st: CharacterStats = GameConfig.char_stats["knight"]
	st.set_skill("command", 10)
	w.eco["renown"] = 1250
	chk("上限＝50＋統率 10 點 100＋聲望 1250 點 24", WorldEco.limit(w) == 174)
	st.set_skill("command", 0)
	WorldEco.captured(w)
	chk("被俘不扣聲望", w.eco["renown"] == 1250)
	w.eco["renown"] = 0
	chk("聲望倍率：欺負弱小沒有、均勢 1、以少勝多最多 2", [0.2, 0.5, 1.0, 3.0].map(WorldEco.renown_mult) == [0.0, 0.25, 1.0, 2.0])
	var leads := WorldDefs.FIVE_LORDS.map(func(l): return WorldDefs.command(WorldDefs.lord_id(l)))
	chk("五位國王與凌鎮嶽統率 10，其他領主 6～10", leads.min() >= 6 and leads.max() == 10 and ["a_capital", "b_capital", "c_capital", "d_capital", "e_capital", "b_wall_town"].all(func(t): return WorldDefs.command("lord_" + t) == 10)
		and WorldDefs.command(WorldBandits.NATION) == 0, "平均 %.1f" % (leads.reduce(func(a, c): return a + c) / float(leads.size())))
	w.eco["gold"] = 1000000
	var before := WorldEco.offers(w, s).map(func(q): return q["left"])
	w.ticks += int(WorldEco.RESTOCK_DAYS * 24.0 / WorldState.TICK)
	chk("領主的帶兵數都在自己的上限內", WorldDefs.FIVE_LORDS.all(func(l): return l["size"] <= WorldDefs.lord_limit(l)))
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
	w.events.clear()
	_hours(w, 23.0)
	chk("斷糧第一天：會通知、還沒有人離開", WorldEco.hungry(w) and WorldEco.heads(me) == 20 and w.events.any(func(e): return e["kind"] == "eco"))
	_hours(w, 6.0)
	chk("超過一天開始有人離開", WorldEco.heads(me) < 20, "剩 %d 人" % WorldEco.heads(me))
	var heal := []
	for food in [0.0, 9999.0]:
		var q := _quiet()
		q.eco["food"] = food
		q.player()["troops"][0]["n"] = 4
		q.player()["troops"][0]["w"] = 10
		_hours(q, 24.0)
		heal.append(10 - WorldState.count(q.player(), "w"))
	chk("斷糧時傷兵恢復比較慢，但還是會好", heal[1] >= 2 and heal[0] < heal[1], str(heal))
	w.eco["gold"] = 0
	_hours(w, 24.0 * 20.0)
	chk("一直沒錢沒糧也會剩 10 個人", WorldState.count(me, "n") == WorldEco.LOYAL)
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
	_upgrades()
	# 戰鬥
	_fights()


## 士兵升級（WorldUpgrade）
func _upgrades() -> void:
	# 每個徵得到的兵種一路升上去都走得通、價錢與經驗大於 0、不會升成領主私兵；最高升得到第幾階
	var good := true
	var top := {}
	for nation in ["a", "b", "c", "d", "e"]:
		var todo: Array = []
		for line in WorldEco.LINE_SHARE:
			for t in [1, 2]:
				todo.append_array(WorldEco._picks(nation, line, t).map(func(id): return TroopTree.config_id(nation, id)))
		top[nation] = 0
		while not todo.is_empty():
			var from: String = todo.pop_back()
			top[nation] = maxi(top[nation], WorldEco.tier(from))
			for to in WorldUpgrade.options(from):
				good = good and WorldEco.tier(to) > WorldEco.tier(from) and WorldUpgrade.price(from, to) > 0 and WorldUpgrade.need(from) > 0 \
					and not TroopTree.faction(nation)["troops"][to.get_slice(":", 2)].has("lord_only") and WorldUpgradeUi._gear(to) != ""
				todo.append(to)
	chk("五國的兵都能升到第 3 階以上，路線照兵種樹", good and top.values().min() >= 3, str(top))
	var w := _quiet()
	var me := w.player()
	var r: Dictionary = me["troops"][0]
	var from: String = r["loadout"]
	var to: String = WorldUpgrade.options(from)[0]
	chk("沒經驗不能升", WorldUpgrade.upgrade(w, from, to, 1) == 0 and WorldUpgrade.ready_all(me) == 0)
	r["xp"] = 5 * WorldUpgrade.need(from) + 3
	var cost := WorldUpgrade.price(from, to)
	w.eco["gold"] = cost * 3 + 1
	chk("錢只夠三個就升三個，人數不變、剩下的經驗還在", WorldUpgrade.upgrade(w, from, to, 99) == 3 and w.eco["gold"] == 1 and WorldEco.heads(me) == 20
		and r["n"] == 11 and r["xp"] == 2 * WorldUpgrade.need(from) + 3 and me["troops"][-1]["loadout"] == to and me["troops"][-1]["n"] == 3)
	w.eco["gold"] = 100000
	r["w"] = r["n"] - 1
	r["n"] = 1
	chk("傷兵不能升；不在樹上的不能升", WorldUpgrade.ready(r) == 1 and WorldUpgrade.upgrade(w, from, from, 1) == 0 and WorldUpgrade.upgrade(w, from, to, 99) == 1)
	r["xp"] = 100
	WorldEco.dismiss(w, from, 5)
	chk("走了一半的人，經驗少一半", r["cap"] == 5 and r["xp"] == 50)
	WorldUpgrade.drill(me, 100000.0)
	chk("經驗最多存到每個人都能升一階", r["xp"] == 5 * WorldUpgrade.need(from))
	WorldEco._add(me, from, 5)
	chk("新兵進來，合計的經驗不變", r["xp"] == 5 * WorldUpgrade.need(from) and r["cap"] == 10)
	var res := BattleResult.new()
	res.sides = [[{"loadout": from, "start": 20, "dead": 5, "fled": 0, "alive": 15}], [{"loadout": to, "start": 20, "dead": 8, "fled": 12, "alive": 0}]]
	chk("20 人打倒 8 個第 2 階：每人 6", is_equal_approx(WorldUpgrade.per_head(res), 6.0))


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
		var foe: Dictionary = w.parties.filter(WorldBandits.is_one)[i * 5 % 72] if i % 2 == 0 else w.party("lord_b_castle_lake")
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
			good = good and w.eco["gold"] == gold and b.report.any(func(t): return t.begins_with("戰利品")) and not w.eco["goods"].is_empty()
			good = good and (w.party(foe["id"]).is_empty() if bandit else WorldSiege.nation(w, WorldDefs.settlement(foe["inside"])) == "b")
			if i < 6:
				print("[world_eco]     %s" % "　".join(b.report))
		good = good and me["troops"].all(func(r): return r["cap"] == r["n"] + r["w"] and r["cap"] > 0 and r["xp"] <= r["cap"] * WorldUpgrade.need(r["loadout"]))
		good = good and (b.end != WorldBattle.End.WIN or b.report.any(func(t): return t.begins_with("士兵經驗")))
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
	var shared: int = WorldLoot.worth(WorldEco.spoils(b, res)["items"])
	b.us = [me]
	var alone: int = WorldLoot.worth(WorldEco.spoils(b, res)["items"])
	chk("跟友軍一起打，戰利品照兵力分", shared > 0 and shared < alone / 4, "20 人跟著 190 人的友軍分 %d 金，自己吃是 %d" % [shared, alone])
	# 境外部落（WorldTribes）也掉得出裝備；打輸退出地圖
	good = true
	for id in WorldTribes.lords():
		var q := WorldState.new_game()
		var raider := WorldState._new_party(WorldTribes.lord(id))
		raider["pos"] = q.player()["pos"]
		q.parties.append(raider)
		WorldEco._add(q.player(), "tt:a:a_heavy_knight", 300)
		var fight := WorldBattle.create(q, id)
		fight.can_save = false
		fight.auto_resolve()
		q.tick()
		good = good and fight.won() and not q.eco["goods"].is_empty() and WorldLoot.text(q.eco["goods"]) != "" and q.party(id).is_empty()
	chk("25 位部落領主打輸都掉裝備、離開地圖", good)
	# 賣裝備、暫管收入、攻城獎金
	good = true
	for u in UnitDefs.count():
		if UnitDefs.get_def(u)["tree"]:
			good = good and WorldLoot.kit(UnitDefs.get_def(u)).all(func(k): return WorldLoot.title(k) != "" and WorldLoot.price(k) > 0)
	chk("所有兵種的裝備都有名字和價錢", good)
	w.eco["goods"] = {"weapon:sword": 3, "horse:warhorse": 1}
	var had: int = w.eco["gold"]
	WorldLoot.sell(w, WorldDefs.settlement("a_capital"), "weapon:sword", 1)
	chk("賣一把劍", w.eco["gold"] == had + 16 and w.eco["goods"]["weapon:sword"] == 2)
	WorldLoot.sell_all(w, WorldDefs.settlement("a_capital"))
	chk("全部賣掉", w.eco["gold"] == had + 48 + 96 and w.eco["goods"].is_empty())
	w.owners["b_castle_lake"] = {"nation": "a", "by": WorldDefs.PLAYER}
	w.owners["b_town_forge"] = {"nation": "a", "by": WorldDefs.PLAYER}
	w.owners["b_castle"] = {"nation": "a", "by": "lord_a_town"}
	chk("暫管城堡 50、城鎮 100，別人管的不算", WorldEco.income(w) == 150)
	b.us = [me]
	b.town = "b_capital"
	var fair: int = WorldEco.spoils(b, res)["renown"]
	WorldEco._add(me, "tt:a:a_heavy_knight", 2000)
	chk("大軍打小城沒有聲望，兵力相當才有", WorldEco.spoils(b, res)["renown"] == 0 and fair > 0, "%d" % fair)
	chk("攻下首都 1800 金", WorldEco.spoils(b, res)["gold"] == 1800)
	w.eco["goods"] = {"weapon:sword": 3}
	had = w.eco["gold"]
	WorldEco.captured(w)
	chk("被俘：錢少一半、糧與裝備全沒", w.eco["gold"] == had - had / 2 and w.eco["food"] == 0.0 and w.eco["goods"].is_empty())
	# 存讀檔後接著跑相同；舊存檔沒有經濟也能讀
	w = WorldState.new_game()
	w.go_town(WorldDefs.PLAYER, "a_village_mill")
	for i in 700:
		w.tick()
	WorldUpgrade.drill(w.player(), 25.0)
	WorldUpgrade.upgrade(w, w.player()["troops"][0]["loadout"], WorldUpgrade.options(w.player()["troops"][0]["loadout"])[0], 4)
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
# 隊伍技能（WorldSkills）
# ---------------------------------------------------------------------------
func _skills() -> void:
	var st: CharacterStats = GameConfig.char_stats["knight"]
	st.reset_growth()
	var w := _quiet()
	chk("1 級沒有技能點", st.points == 0 and not WorldSkills.spend(w, "march"))
	st.gain_xp(CharacterStats.xp_need(1) + CharacterStats.xp_need(2))
	chk("升兩級得 2 點，人物技能與隊伍技能共用", st.level == 3 and st.points == 2 and WorldSkills.spend(w, "march") and WorldSkills.spend(w, "power") and st.points == 0 and not WorldSkills.spend(w, "march") and st.total_points() == 2)
	var copy := CharacterStats.new()
	copy.load_dict(JSON.parse_string(JSON.stringify(st.to_dict())))
	chk("存讀檔一樣", copy.skill("march") == 1 and copy.skill("power") == 1 and copy.points == 0)
	st.reset_growth()
	st.points = 1
	# 每一項都跟 0 點比，而且只有玩家有
	var me := w.player()
	var lord: Dictionary = w.parties.filter(func(p): return WorldBonds.is_lord(p["id"]))[0]
	var both := func(f: Callable, id: String) -> Array:
		st.set_skill(id, 0)
		var a := [f.call(me), f.call(lord)]
		st.set_skill(id, 10)
		var out := [f.call(me) / a[0], f.call(lord) / a[1]]
		st.set_skill(id, 0)
		return out
	var near := func(a: Array, b: Array) -> bool: return absf(a[0] - b[0]) < 0.001 and absf(a[1] - b[1]) < 0.001
	chk("行軍 10 點快兩成，領主不變", near.call(both.call(func(p):
		WorldState.changed(p)
		return WorldState.sums(p)["speed"], "march"), [1.2, 1.0]))
	chk("斥侯 10 點看遠三成", near.call(both.call(func(p): return WorldState.sight(p), "scouting"), [1.3, 1.0]))
	var foe: Dictionary = w.parties.filter(func(p): return WorldBonds.is_lord(p["id"]) and p["nation"] != me["nation"])[0]
	var kept: Array = foe["troops"]
	foe["troops"] = [{"loadout": kept[0]["loadout"], "unit": 0, "cap": 84, "n": 84, "w": 0}, {"loadout": kept[0]["loadout"], "unit": 1, "cap": 36, "n": 36, "w": 0}]
	var seen := []
	for v in [0, 3, 6, 10]:
		st.set_skill("scouting", v)
		seen.append([WorldSkills.men_text(w, foe), WorldSkills.knows(w, foe, WorldSkills.SCOUT_MIX), WorldSkills.knows(w, foe, WorldSkills.SCOUT_GOAL)])
	st.set_skill("scouting", 0)
	chk("斥侯 0／3／6／10 點：大約人數、兵種比例、準確人數、目的地", seen == [["約 100～150", false, false], ["約 100～150", true, false], ["120", true, false], ["120", true, true]] and WorldSkills.mix_text(foe) == "步兵 70%、弓兵 30%", str(seen))
	chk("自己國家的一直看得到準確人數", WorldSkills.men_text(w, me) == str(WorldState.count(me, "n")))
	var town: Dictionary = WorldDefs.settlements[0]
	foe["go"] = {"kind": "town", "at": foe["pos"] + Vector2(0, -20), "id": town["id"]}
	var head := WorldSkills.heading_text(w, foe)
	foe["go"] = {"kind": "party", "at": me["pos"], "id": WorldDefs.PLAYER}
	chk("往哪裡去：方向、據點、朝玩家來", head == "往北走，可能要去" + town["name"] and WorldSkills.heading_text(w, foe) == "正朝你過來", head)
	foe["go"] = WorldState._no_go()
	foe["troops"] = kept
	WorldState.changed(foe)
	var heal := func(p: Dictionary) -> float:
		p["heal"] = 0.0
		p["troops"][0]["w"] = 10
		WorldState.changed(p)
		w._recover(p, 1)
		return p["heal"]
	chk("醫術 10 點傷兵恢復快一倍", near.call(both.call(heal, "medicine"), [2.0, 1.0]))
	var down := func(p: Dictionary) -> float:
		var keep: Array = p["troops"]
		p["troops"] = [{"loadout": keep[0]["loadout"], "unit": 0, "cap": 100, "n": 100, "w": 0}]
		WorldBattle._settle(p, [{"loadout": keep[0]["loadout"], "start": 100, "dead": 100, "fled": 0, "alive": 0}], 1.0, 1.0)
		var hurt := float(p["troops"][0]["w"])
		p["troops"] = keep
		return hurt
	chk("醫術 10 點：倒下 100 人，傷兵 30 → 50", near.call(both.call(down, "medicine"), [5.0 / 3.0, 1.0]))
	st.set_skill("supply", 10)
	w = _quiet()
	chk("後勤 10 點：同樣的糧撐更久，載重不變", is_equal_approx(WorldEco.food_days(w), 10.0 / 0.6) and WorldEco.food_room(w) == 200)
	_hours(w, 24.0)
	chk("後勤 10 點：20 人一天吃 12 份", absf(w.eco["food"] - 188.0) < 0.01, "%.2f" % w.eco["food"])
	# 生存：只在野外，看地形，跟後勤相加
	st.set_skill("survival", 10)
	me = w.player()
	var here: Array = [me["pos"], me["inside"]]
	var mult := []
	me["inside"] = ""
	for f in [[BattleTerrain.Type.FOREST, "supply", 0], [BattleTerrain.Type.FOREST, "supply", 10], [BattleTerrain.Type.PLAINS, "supply", 0]]:
		st.set_skill("supply", f[2])
		me["pos"] = _spot(f[0])
		mult.append(snappedf(WorldSkills.food_mult(me), 0.001))
	me["inside"] = here[1] if here[1] != "" else WorldDefs.settlements[0]["id"]
	mult.append(WorldSkills.food_mult(me))
	chk("生存 10 點：森林少三成、加後勤共七成、平原一成、據點裡沒有", str(mult) == "[0.7, 0.3, 0.9, 1.0]", str(mult))
	me["pos"] = here[0]
	me["inside"] = here[1]
	st.set_skill("survival", 0)
	st.set_skill("supply", 0)
	# 工程
	w = _quiet()
	me = w.player()
	var s: Dictionary = WorldDefs.settlements.filter(func(t): return t["nation"] == "b" and t["kind"] == "castle")[0]
	me["pos"] = WorldState.gate(s)
	WorldSiege.player_camp(w, s)
	chk("工程 0 點：城堡準備 24 小時", is_equal_approx(WorldSiege.prep_left(w, s), 24.0))
	_hours(w, 4.0)
	st.set_skill("engineering", 9)
	chk("圍到一半加到 10 點：剩 24 × 0.25 − 4 小時", WorldSkills.spend(w, "engineering") and absf(WorldSiege.prep_left(w, s) - 2.0) < 0.001 and absi(int(WorldSiege.at(w, s["id"])["until"]) - w.ticks - 40) <= 1)
	w.asking = true
	w.events.clear()
	_hours(w, 2.1)
	chk("時間到就通知可以進攻", w.events.any(func(e): return e["kind"] == "siege"))
	# 攻城武器：時間、進戰場的器械、存讀檔、撤圍；幾點解鎖
	st.set_skill("engineering", 0)
	var open := func(v: int) -> int: return WorldSiege.ENGINES.filter(func(e): return e["need"] <= v).size()
	chk("0／3／7／10 點能造 1／2／4／6 種", [0, 2, 3, 6, 7, 9, 10].map(open) == [1, 1, 2, 2, 4, 4, 6])
	var steps: Array = WorldSiege.ENGINES.map(func(e): return e["need"])
	chk("技能說明的解鎖點數跟實際一致", WorldSkills.SIEGE_UNLOCK.map(func(u): return u[0]) == [steps[1], steps[2], steps[4]])
	st.set_skill("engineering", 10)
	var city: Dictionary = WorldDefs.settlements.filter(func(t): return t["nation"] == "b" and t["kind"] == "city" and not t["capital"])[0]
	var cap: Dictionary = WorldDefs.settlements.filter(func(t): return t["nation"] == "b" and t["capital"])[0]
	var hours := func(at_: Dictionary) -> Array: return WorldSiege.ENGINES.map(func(e): return roundi(WorldSiege.my_prep(at_, e["id"])))
	chk("10 點的準備時間：城堡 6～36、城鎮與首都都是 1.5 倍", hours.call(s) == [6, 12, 12, 24, 24, 36] and hours.call(city) == [9, 18, 18, 36, 36, 54] and hours.call(cap) == hours.call(city), str(hours.call(s)))
	st.set_skill("engineering", 0)
	var bad := []
	for e in WorldSiege.ENGINES:
		w = _quiet()
		me = w.player()
		me["pos"] = WorldState.gate(s)
		var need_h := 24.0 * float(e["time"])
		var before := WorldSiege.prep_left(w, s, e["id"])
		WorldSiege.player_camp(w, s, e["id"])
		var g := WorldSiege.at(w, s["id"])
		var again := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
		var fight := WorldBattle.create_siege(w, s["id"])
		if not is_equal_approx(before, need_h) or not is_equal_approx(WorldSiege.prep_left(w, s), need_h) or int(g["until"]) != w.ticks + int(need_h / WorldState.TICK) \
				or again.to_dict() != w.to_dict() or fight.setup.siege_engines != e["kit"]:
			bad.append([e["id"], before, WorldSiege.prep_left(w, s), fight.setup.siege_engines])
	chk("每種攻城武器：準備時間、存讀檔、帶進戰場", bad.is_empty(), str(bad))
	var pal: Dictionary = w.parties.filter(func(p): return p["nation"] == me["nation"] and p != me)[0]
	pal["inside"] = ""
	pal["siege"] = s["id"]
	WorldSiege.player_leave(w)
	chk("撤圍後友軍沒有玩家的攻城武器，照自己的時間", WorldSiege.built(w, s["id"])["id"] == "" and int(WorldSiege.at(w, s["id"])["until"]) == w.ticks + int(24.0 / WorldState.TICK))
	WorldEco.enabled = false
	chk("沒有經濟的地圖不算隊伍技能", WorldSkills.prep_mult() == 1.0)
	WorldEco.enabled = true
	# 視窗
	st.reset_growth()
	var view: Node = load("res://scenes/world_map.tscn").instantiate()
	add_child(view)
	for i in 3:
		await get_tree().process_frame
	view.test_level()
	view.ui.refresh()
	chk("右下按鈕寫有幾點可以加", "5 點" in view.ui._skills_btn.text, view.ui._skills_btn.text)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_K
	key.pressed = true
	view._unhandled_input(key)
	for i in 6:                                # 第 6 次沒點數了，按鈕按不動
		await get_tree().process_frame
		var plus: Array = view.ui._menu.find_children("*", "Button", true, false).filter(func(b): return b.text == "＋1").slice(CharacterStats.SKILLS.size() - 1)
		if not plus[i].disabled:
			plus[i].pressed.emit()
	chk("按 K 打開、每一列的＋1 加對技能、點數用完就停", CharacterStats.PARTY_SKILLS.map(func(d): return st.skill(d["id"])) == [1, 1, 1, 1, 0, 0, 0] and st.skill(CharacterStats.SKILLS[-1]["id"]) == 1 and st.points == 0)
	view.free()
	st.reset_growth()


## 地圖上隨便一個這種地形的位置
static func _spot(terrain: int) -> Vector2:
	for y in range(0, int(WorldDefs.size.y), 4):
		for x in range(0, int(WorldDefs.size.x), 4):
			var p := Vector2(x, y) - WorldDefs.size * 0.5
			if WorldDefs.terrain_at(p) == terrain:
				return p
	return Vector2.INF


# ---------------------------------------------------------------------------
# 商店與裝備
# ---------------------------------------------------------------------------
func _shop_rules() -> void:
	var w := _quiet()
	# 每座據點、20 批貨：都買得到東西、都能穿、品質不超過據點大小、買價高於賣價
	var good := true
	var seen := {}
	var full := {}
	for s in WorldDefs.settlements + WorldDefs.villages:
		for k in 20:
			w.ticks = int(k * WorldEco.RESTOCK_DAYS * 24.0 / WorldState.TICK)
			var of := WorldShop.offers(w, s)
			if s["kind"] == "village":
				good = good and of.is_empty()
				continue
			good = good and not of.is_empty()
			for o in of:
				good = good and WorldGear.usable(o["id"]) and o["left"] > 0 and o["price"] > WorldLoot.price(o["id"]) and WorldGear.text(o["id"]) != "" \
					and WorldShop.pool(s["nation"])[o["id"]] <= WorldShop.TOP[WorldEco._size_of(s)]
				seen.get_or_add(s["nation"], {})[o["id"]] = true
	chk("67 座據點 20 批貨都有東西、都能用、不超過據點的階級；村莊不賣裝備", good)
	for n in ["a", "b", "c", "d", "e"]:
		full[n] = "%d／%d" % [seen[n].size(), WorldShop.pool(n).size()]
		good = good and seen[n].size() == WorldShop.pool(n).size()
	chk("每國做得出來的東西遲早都會上架", good, str(full))
	chk("各國有特色：陌刀只在承胤、鹿只在伊斯卡爾、禁衛騎士板甲只在艾森哈特", ["weapon:modao", "horse:snow_deer", "armor:steel_plate:e"].map(func(id): return "".join(["a", "b", "c", "d", "e"].filter(func(n): return WorldShop.pool(n).has(id)))) == ["b", "c", "e"])
	var weapons := {}
	for n in WorldShop.WEAPONS:
		weapons.merge(WorldShop.WEAPONS[n])
	chk("玩家能用的武器都有地方買", WeaponDefs.player_indices().all(func(i): return weapons.has(WeaponDefs.ALL[i]["id"])))
	# 買賣
	w = _quiet()
	var s := WorldDefs.settlement("a_capital")
	var o: Dictionary = WorldShop.offers(w, s).filter(func(q): return WorldShop.kind(q["id"]) == "armor")[-1]
	w.eco["gold"] = o["price"] - 1
	chk("錢不夠買不成", not WorldShop.buy(w, s, o["id"]) and w.eco["goods"].is_empty())
	w.eco["gold"] = 100000
	var n := 0
	while WorldShop.buy(w, s, o["id"]):
		n += 1
	chk("買到缺貨為止、扣錢、進行李", n == o["left"] and w.eco["gold"] == 100000 - n * o["price"] and w.eco["goods"] == {o["id"]: n} and not WorldShop.buy(w, s, "weapon:不存在"))
	chk("買了再賣一定虧", WorldLoot.sell_price(o["id"], s) < o["price"] / 2)
	w.ticks += int(WorldEco.RESTOCK_DAYS * 24.0 / WorldState.TICK)
	chk("過幾天換一批貨", WorldShop.offers(w, s).all(func(q): return q["left"] > 0))
	var food: float = w.eco["food"]
	var had: int = w.eco["gold"]
	chk("賣糧：錢對、最多賣光、沒有套利", WorldShop.sell_food(w, s, 100) == 20 and w.eco["food"] == food - 100.0 and w.eco["gold"] == had + 20 and WorldShop.sell_food(w, s, 99999) > 0 and w.eco["food"] >= 0.0
		and WorldEco.FOOD_PRICE.values().max() * WorldEco.FOOD_SNOW * WorldShop.FOOD_SELL < WorldEco.FOOD_PRICE.values().min())
	# 穿脫
	w = _quiet()
	var g: Dictionary = w.eco["gear"]
	w.eco["goods"] = {"armor:mail": 1, "armor:plate": 1, "shield:large_shield": 1, "shield:pavise": 1, "horse:snow_deer": 1, "horse:war_elephant": 1, "weapon:modao": 1, "weapon:sword": 1, "weapon:lance": 1}
	chk("穿盔甲、換一件舊的回到行李", WorldGear.wear(w, "armor:mail") and WorldGear.wear(w, "armor:plate") and g["body"] == "armor:plate" and w.eco["goods"]["armor:mail"] == 1 and not w.eco["goods"].has("armor:plate") and WorldGear.reduce(w) == 40)
	var old_gear: Dictionary = g.duplicate(true)
	g.merge({"head": "armor:steel_great_helm", "body": "armor:steel_plate", "hands": "armor:steel_gauntlets", "legs": "armor:steel_greaves"}, true)
	var best := ["steel_great_helm", "steel_plate", "steel_gauntlets", "steel_greaves"].reduce(func(a, k): return a + float(UnitDefs.ARMORS[k]["reduce"]), 0.0) as float
	chk("玩家、夥伴穿齊最好的四件可以超過士兵的 80%，最多 90%", WorldGear.reduce(w) == roundi(minf(best, 0.9) * 100.0)
		and is_equal_approx(WorldCompanions.reduce({"armor": {}}, {"head": g["head"], "body": g["body"], "hands": g["hands"], "legs": g["legs"]}), minf(best, 0.9)), "%d%%" % WorldGear.reduce(w))
	g.merge(old_gear, true)
	chk("換盾、換馬；方盾、戰象、騎槍不能用", WorldGear.wear(w, "shield:large_shield") and WorldGear.wear(w, "horse:snow_deer") and w.eco["goods"]["horse:warhorse"] == 1
		and not WorldGear.wear(w, "shield:pavise") and not WorldGear.wear(w, "horse:war_elephant") and not WorldGear.wear(w, "weapon:lance"))
	var cav := ["cav_sword", "cav_axe", "cav_mace", "cav_greatsword"]
	chk("騎兵武器撿到還是同一把，玩家能用", cav.all(func(k): return range(UnitDefs.count()).any(func(u): return WorldLoot.kit(UnitDefs.get_def(u)).has("weapon:" + k)) and WorldGear.usable("weapon:" + k)))
	chk("武器滿了、重複的不能帶，放下一把才行", not WorldGear.wear(w, "weapon:modao") and WorldGear.remove(w, "weapon:bow") and not WorldGear.wear(w, "weapon:sword") and WorldGear.wear(w, "weapon:modao") and w.eco["goods"]["weapon:bow"] == 1)
	WorldGear.first(w, "weapon:modao")
	chk("先拿陌刀", WorldGear.weapons(w) == ["modao", "sword", "spear"])
	chk("盾、馬不能空著，武器至少一把", not WorldGear.remove(w, "shield:large_shield") and not WorldGear.remove(w, "horse:snow_deer") and WorldGear.remove(w, "weapon:sword") and WorldGear.remove(w, "weapon:spear") and not WorldGear.remove(w, "weapon:modao"))
	chk("沒有的東西穿不上", not WorldGear.wear(w, "armor:helmet"))
	WorldShop.buy(w, s, WorldShop.offers(w, s)[0]["id"])
	var v := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
	chk("裝備、買走的貨存讀檔相同", v.to_dict() == w.to_dict() and v.eco["bought"].size() == 1, _diff(w.to_dict(), v.to_dict()))
	var old := w.to_dict()
	old["eco"].erase("gear")
	old["eco"].erase("bought")
	v = WorldState.from_dict(JSON.parse_string(JSON.stringify(old, "", true, true)))
	chk("沒有商店的舊存檔：給開局那一身", v.eco["gear"] == WorldGear.START and v.eco["bought"].is_empty())
	w.eco["goods"]["armor:mail:b:buren"] = 2      # 2027-01-01 承胤盔甲改成各自一種
	w.eco["goods"]["armor:buren:b"] = 1
	v = WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict())))
	chk("舊存檔的承胤盔甲換成新的那一件", v.eco["goods"].get("armor:buren:b", 0) == 3 and not v.eco["goods"].has("armor:mail:b:buren")
		and WorldGear.load_gear({"body": "armor:brigandine:b"})["body"] == "armor:elite_shanwen:b")
	chk("壞掉的裝備紀錄也讀得進來", WorldGear.load_gear({"weapons": ["weapon:沒有"], "body": "armor:helmet", "shield": "", "horse": "horse:沒有"}) == WorldGear.START)
	WorldEco.captured(w)
	chk("被俘：行李沒了、身上的還在", w.eco["goods"].is_empty() and w.eco["gear"]["body"] == "armor:plate")
	chk("開局的裝備沒有被改到", WorldState.new_game().eco["gear"] == WorldGear.START and WorldGear.START["body"] == "")


## 真的進戰場：玩家身上是買來的那一身
func _dressed() -> void:
	for siege in [false, true]:
		var w := _quiet()
		w.eco["goods"] = {"armor:plate": 1, "armor:helmet": 1, "shield:large_shield": 1, "horse:light_horse": 1, "weapon:modao": 1}
		WorldGear.remove(w, "weapon:bow")
		for id in w.eco["goods"].keys():
			WorldGear.wear(w, id)
		var b: WorldBattle
		if siege:
			w.player()["pos"] = WorldState.gate(WorldDefs.settlement("b_castle_lake"))
			w.player()["siege"] = "b_castle_lake"
			b = WorldBattle.create_siege(w, "b_castle_lake")
		else:
			var foe := w.party("lord_b_castle_lake")
			foe["inside"] = ""
			foe["pos"] = w.player()["pos"]
			b = WorldBattle.create(w, foe["id"])
		b.can_save = false
		GameConfig.begin_world_battle(b)
		var field: Battlefield = load("res://scenes/battlefield.tscn").instantiate()
		add_child(field)
		var p := field.player
		chk("%s：武器、盾、馬、盔甲都帶進去" % ("攻城" if siege else "野戰"), p.weapon_set.map(func(i): return WeaponDefs.ALL[i]["id"]) == ["sword", "spear", "modao"]
			and p.shield_max == 170.0 * p.stats().shield_hp_mult() and p.shield_hp == p.shield_max and p.horse.kind == "light_horse" and p.horse.max_hp == 140.0 and p.horse.hp == 140.0 and (siege or p.mounted))
		var hp := p.hp
		p.take_damage(100.0)
		chk("板甲＋鐵盔挨 100 只扣 48", absf(hp - p.hp - 48.0) < 0.01, "%.1f" % (hp - p.hp))
		p.horse.take_damage(1000.0)
		p.horse.ride_as("heavy_horse")
		var stolen := p.horse.max_hp
		p.horse.revive()
		chk("騎走別的馬照那匹的數值，重生變回自己的", stolen == 160.0 and p.horse.kind == "light_horse" and p.horse.hp == 140.0)
		field.free()
		GameConfig.end_world_battle()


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
	# 打輸被俘會失去一半的錢，單次會有運氣：5 次以上才判定，八成要翻倍（2026-12-27 量 0～9 號是 9／10）
	if seeds >= 5:
		chk("從 20 人開始玩 60 天，兵加錢的身價至少翻倍的有八成", fine * 5 >= seeds * 4, "%d／%d" % [fine, seeds])
	else:
		print("[world_eco]     身價至少翻倍：%d／%d（5 次以上才判定）" % [fine, seeds])


## 規則很笨的玩家：看得到打得贏的強盜就追；沒錢沒糧、人少就回最近的自己村莊或據點補；被領主追就躲進城
func _life(k: int) -> Dictionary:
	var w := WorldState.new_game()
	var st: CharacterStats = GameConfig.char_stats["knight"]
	st.reset_growth()
	var home: Dictionary = WorldDefs.settlements.filter(func(s): return s["nation"] == "a")[k * 5 % 18]
	w.player()["pos"] = WorldState.gate(home)
	var gang := w.parties.filter(WorldBandits.is_one)      # 換一批強盜，每次才不一樣
	for p in gang:
		w.parties.erase(p)
	w.ticks = k * 7
	WorldBandits.fill(w)
	var me := w.player()
	var log := {"win": 0, "lose": 0, "loot": 0, "wage": 0, "left": 0, "lord": 0, "ups": 0, "up_gold": 0}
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
				var g := WorldLoot.worth(w.eco["goods"])
				b.auto_resolve()
				while st.points > 0:
					var next := CharacterStats.PARTY_SKILLS.map(func(d): return st.skill(d["id"])) if "--mix" in OS.get_cmdline_user_args() else [0]
					if not st.spend_point(CharacterStats.PARTY_SKILLS[next.find(next.min())]["id"]):
						break
				log["win" if b.won() else "lose"] += 1
				_train(w, log)
				log["loot"] += maxi(WorldLoot.worth(w.eco["goods"]) - g, 0)
				break
			if e["kind"] == "arrive" and e["party"] == WorldDefs.PLAYER:
				_shop(w, WorldDefs.settlement(e["id"]))
				_train(w, log)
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
	print("[world_eco]     第 %d 次（%s）每 10 天：%s → %d 人、%d 金、日餉 %d；勝 %d 敗 %d、戰利品 %d 金、缺糧缺餉 %d 次、遇到領主 %d 次、聲望 %d、統率 %d、上限 %d" % [k, home["name"], line, log["men"], w.eco["gold"], WorldEco.wages(me), log["win"], log["lose"], log["loot"], log["left"], log["lord"], w.eco["renown"], st.skill("command"), WorldEco.limit(w)])
	var by := [0, 0, 0, 0, 0]
	for r in me["troops"]:
		by[WorldEco.tier(r["loadout"]) - 1] += int(r["cap"])
	print("[world_eco]         第 1～5 階 %s；升級 %d 人次、花 %d 金；第一次有第 3 階：第 %s 天、第 4 階：第 %s 天" % [by, log["ups"], log["up_gold"], log.get(3, "—"), log.get(4, "—")])
	return log


## 升得起的都升（留幾天軍餉），貴的兵先；分支輪流選
func _train(w: WorldState, log: Dictionary) -> void:
	var me := w.player()
	for r in me["troops"].duplicate():
		var ups := WorldUpgrade.options(r["loadout"])
		while WorldUpgrade.ready(r) > 0:
			var to: String = ups[int(log["ups"]) % ups.size()]
			var cost := WorldUpgrade.price(r["loadout"], to)
			if int(w.eco["gold"]) - cost < WorldEco.wages(me) * 8 or WorldUpgrade.upgrade(w, r["loadout"], to, 1) == 0:
				break
			log["ups"] += 1
			log["up_gold"] += cost
			if not log.has(WorldEco.tier(to)):
				log[WorldEco.tier(to)] = w.ticks / 480


## 先留 5 天軍餉，剩下的錢徵兵；糧補到 10 天
func _shop(w: WorldState, s: Dictionary) -> void:
	if WorldSiege.nation(w, s) != w.player()["nation"]:
		return
	WorldLoot.sell_all(w, s)
	WorldEco.buy_food(w, s, maxi(int(WorldEco.eaters(w.player()) * 10.0 - float(w.eco["food"])), 0))
	for o in WorldEco.offers(w, s):
		while o["left"] > 0 and int(w.eco["gold"]) - int(o["price"]) >= WorldEco.wages(w.player()) * 8:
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
	var from: String = w.player()["troops"][0]["loadout"]
	WorldUpgrade.drill(w.player(), 1000.0)
	view.ui.refresh()
	chk("右下的部隊按鈕寫有幾人可以升級", "可升級" in view.ui._troops_btn.text, view.ui._troops_btn.text)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_U
	key.pressed = true
	view._unhandled_input(key)
	await get_tree().process_frame
	var all: Array = view.ui._menu.find_children("*", "Button", true, false).filter(func(b): return b.text.begins_with("全升") and not b.disabled)
	all[0].pressed.emit()
	await get_tree().process_frame
	chk("按 U 打開部隊視窗，按全升有用", view.ui.menu_open() and not w.player()["troops"].any(func(r): return r["loadout"] == from))
	view.ui.close_menu()
	# 商店、裝備視窗
	var press := func(text: String, k := 0) -> bool:
		var bs: Array = view.ui._menu.find_children("*", "Button", true, false).filter(func(b): return b.text.begins_with(text) and not b.disabled)
		if bs.size() > k:
			bs[k].pressed.emit()
		return bs.size() > k
	w.eco["goods"] = {"weapon:sword": 3, "horse:warhorse": 1}
	var gold: int = w.eco["gold"]
	view.ui.show_town("a_capital")
	WorldShopUi.show(view.ui, "a_capital")
	chk("行李裡的劍賣得掉、全部賣掉有用", press.call("賣 1") and press.call("行李全部賣掉") and w.eco["gold"] == gold + 144 and w.eco["goods"].is_empty())
	w.eco["gold"] = 100000
	chk("買一件武器放進行李", press.call("買") and w.eco["goods"].size() == 1)
	for tab in ["盾牌", "盔甲", "馬匹"]:
		press.call(tab)
		press.call("買來換上")
	chk("盾、盔甲、馬買來就換上，舊的盾和馬在行李", WorldGear.reduce(w) > 0 and w.eco["goods"].size() >= 2, "%s" % w.eco["gear"])
	w.eco["food"] = 100.0
	chk("糧食頁可以買賣", press.call("糧食") and press.call("賣 1 天份") and w.eco["food"] < 100.0 and press.call("買滿") and WorldEco.food_days(w) > 19.0)
	WorldShopUi.show(view.ui, "a_village_mill")
	chk("村莊的商店沒有貨可以買，還是能賣", not press.call("買來換上") and press.call("行李全部賣掉"))
	view.ui.close_menu()
	key = InputEventKey.new()
	key.physical_keycode = KEY_I
	key.pressed = true
	view._unhandled_input(key)
	chk("按 I 打開裝備，脫得下來也穿得回去", view.ui.menu_open() and press.call("脫下") and WorldGear.reduce(w) == 0 and press.call("換上") and WorldGear.reduce(w) > 0 and press.call("放下") and WorldGear.weapons(w).size() == 2)
	view.ui.close_menu()
	var st: CharacterStats = GameConfig.char_stats["knight"]
	st.gain_xp(5000.0)
	st.spend_point("command")
	view._fresh_world()
	var kept := st.level
	view._can_save = true
	var fresh: WorldState = view._fresh_world()
	view._can_save = false
	chk("重新開局：等級、統率、聲望歸零；截圖、檢查用的不動", kept > 1 and st.level == 1 and st.points == 0 and st.skill("command") == 0 and fresh.eco["renown"] == 0)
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
