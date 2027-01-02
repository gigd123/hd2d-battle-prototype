extends Node
## 大地圖檢查（不開畫面）：
##   godot --headless --path . res://scenes/world_map_check.tscn
##   後面加 -- travel、-- battles、-- lords、-- five、-- five_lords、-- preload、-- sight、-- siege、-- campaign、-- raids 可以只跑一部分（可同時跑）
## 檢查：走遍四個據點與四個角落、地形速度、進城補兵、傷兵恢復、追上軍隊、存檔讀檔後狀態相同且接著跑也相同、
## 戰場接口的各種收場、領主自動跑 100 天、五國世界地圖（五個首都互相走得到、繞路不穿過山水、入口與谷口真的是唯一通道）。結尾 PASS／FAIL。

var tmp_path := "user://world_map_check_%d.json" % OS.get_process_id()
var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[world_map] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


## 跑到玩家停下（或進據點）為止，回傳花了幾小時；跑太久回傳 -1
func _travel(w: WorldState) -> float:
	var t0 := w.ticks
	while w.player()["go"]["kind"] != "":
		w.tick()
		if w.ticks - t0 > 200.0 / WorldState.TICK:
			return -1.0
	return (w.ticks - t0) * WorldState.TICK


## 這位正在打的對面那一邊
func _foes_of(w: WorldState, id: String) -> Array:
	var f := WorldFight.of(w, id)
	return [] if f.is_empty() else WorldFight.side(f, 1 if id in WorldFight.side(f, 0) else 0)


func _heads(p: Dictionary) -> int:
	return WorldState.count(p, "n") + WorldState.count(p, "w")


## 戰報「陣亡 a、受傷 b、走散 c」的數字
func _nums(line: String) -> Array[int]:
	var out: Array[int] = []
	for k in ["陣亡 ", "受傷 ", "走散 "]:
		var m := RegEx.create_from_string(k + "(\\d+)").search(line)
		out.append(int(m.get_string(1)) if m else 0)
	return out


## 戰場接口：每種收場、許多種子，名冊人數都要對得起來
func _battles() -> void:
	var good := true
	var share := [0, 0]                # 倒下的人裡：受傷、全部
	var wins := 0
	var ends := {}
	for i in 200:
		var w := WorldState.new_game()
		w.ticks = i * 37
		var foe_id: String = ["b_lord1", "b_lord2", "b_lord3"][i % 3]
		var me := w.player()
		var foe := w.party(foe_id)
		me["troops"][0]["n"] -= 4          # 已經有傷兵的情況
		me["troops"][0]["w"] += 4
		var h0 := [_heads(me), _heads(foe)]
		var b := WorldBattle.create(w, foe_id)
		b.can_save = false
		good = good and b.setup.side_total(0) == WorldState.count(me, "n") and b.setup.side_total(1) == WorldState.count(foe, "n")
		if i % 4 == 0:
			b.auto_resolve()
			wins += int(b.won())
		else:
			var r := BattleResult.new()
			r.sides = [WorldBattle.fresh_rows(me), WorldBattle.fresh_rows(foe)]
			for sd in 2:
				for e in r.sides[sd]:          # 打到一半
					e["dead"] = int(e["start"]) / (2 + (i + sd) % 3)
					e["fled"] = (int(e["start"]) - e["dead"]) / 5
					e["alive"] = e["start"] - e["dead"] - e["fled"]
			r.player_down = i % 8 < 4
			[b.command, b.retreat, b.give_up][i % 4 - 1].call(r)
		ends[b.end] = int(ends.get(b.end, 0)) + 1
		# 玩家休養期間世界往前走，但人數只會在傷兵與健康之間變動；領主在據點裡會補兵，所以只在沒過時間時比
		var a := _nums(b.report[1])
		var heads := _heads(me)
		if b.end == WorldBattle.End.CAPTURED:
			good = good and heads <= h0[0] - a[0] - a[2]
		else:
			good = good and heads == h0[0] - a[0] - a[2]
		if b.end == WorldBattle.End.WIN or b.end == WorldBattle.End.RETREAT:
			var f := _nums(b.report[2])
			good = good and _heads(foe) == h0[1] - f[0] - f[2]
			share[0] += f[1]
			share[1] += f[0] + f[1]
		for p in [me, foe]:
			for r in p["troops"]:
				good = good and r["n"] >= 0 and r["w"] >= 0 and r["n"] + r["w"] <= r["cap"]
		if not good:
			chk("戰報與名冊", false, "第 %d 場 %s" % [i, b.report])
			return
		var again := b.report.duplicate()
		b.auto_resolve()
		good = good and again == b.report
	chk("200 場各種收場：名冊、戰報對得起來，同一場不會寫兩次", good, str(ends))
	chk("倒下的人約 3 成受傷", absf(share[0] / float(share[1]) - 0.3) < 0.02, "%.3f" % (share[0] / float(share[1])))
	chk("四種收場都出現過", ends.size() == 4)
	print("[world_map]     玩家 76 人自動結算對 100／85／70 人：50 場贏 %d 場" % wins)
	var w := WorldState.new_game()
	var b := WorldBattle.create(w, "b_lord3")
	b.can_save = false
	var t0 := w.ticks
	b.give_up(BattleResult.new())
	chk("戰敗後在最近的己方據點、時間往前走", w.player()["inside"] != "" and w.ticks - t0 >= WorldDefs.REST_HOURS / WorldState.TICK - 1)


## 領主自己跑 100 天：沒有卡住、沒有一國被打光、人數不會憑空多出來；中途存讀檔後結果相同
func _lords() -> void:
	for run in 3:
		var w := WorldState.new_game()
		w.ticks = run * 1009                   # 起點不同，戰鬥的運氣就不同
		w.go_town(WorldDefs.PLAYER, "a_city")
		var wins := {"a": 0, "b": 0}
		var still := {}
		var last := {}
		var worst := 0
		var low := {"a": 999, "b": 999}
		var good := true
		var v: WorldState = null
		for t in int(100 * 24 / WorldState.TICK):
			w.tick()
			if v != null:
				v.tick()
			elif t > 10000 and not w.fights.is_empty():     # 有人正在交戰時存檔
				w.save_json(tmp_path)
				v = WorldState.load_json(tmp_path)
			for e in w.events:
				if e["kind"] == "news" and " 擊敗 " in e["text"]:
					for d in WorldDefs.parties:
						if (e["text"] as String).begins_with(d["name"]):
							wins[d["nation"]] += 1
			w.events.clear()
			var tot := {"a": 0, "b": 0}
			for p in w.parties:
				if p["id"] == WorldDefs.PLAYER:
					continue
				tot[p["nation"]] += WorldState.count(p, "n")
				good = good and _heads(p) <= WorldState.count(p, "cap") and p["pos"] == WorldDefs.clamp_to_map(p["pos"])
				good = good and (p["fight"] == "" or p["fight"] in _foes_of(w, p["id"]))
				var idle: bool = last.get(p["id"]) == p["pos"] and p["inside"] == "" and p["fight"] == ""
				still[p["id"]] = int(still.get(p["id"], 0)) + 1 if idle else 0
				worst = maxi(worst, still[p["id"]])
				last[p["id"]] = p["pos"]
			for n in tot:
				low[n] = mini(low[n], tot[n])
		chk("100 天第 %d 次：雙方都打得贏、都沒被打光" % (run + 1), wins["a"] >= 5 and wins["b"] >= 5 and low["a"] > 0 and low["b"] > 0,
			"A 贏 %d、B 贏 %d，領主兵力最低 A %d B %d" % [wins["a"], wins["b"], low["a"], low["b"]])
		chk("　沒有軍隊卡在野外", worst * WorldState.TICK <= 2.0, "最久停 %.1f 小時" % (worst * WorldState.TICK))
		chk("　人數、位置、交戰對象沒有錯亂", good)
		chk("　交戰中存讀檔，跑完仍相同", v != null and v.to_dict() == w.to_dict())
	_caught()


## 玩家站在路上會被追上；撤離的代價；撤離後一段時間不會再被追
func _caught() -> void:
	var w := WorldState.new_game()
	var me := w.player()
	me["pos"] = w.party("b_lord1")["pos"] + Vector2(-12, 0)
	var by := ""
	for i in 2000:
		w.tick()
		for e in w.events:
			if e["kind"] == "meet" and e["id"] == WorldDefs.PLAYER and by == "":
				by = e["party"]
		w.events.clear()
		if by != "":
			break
	chk("站在敵軍附近會被追上", by != "", by)
	if by == "":
		return
	for r in me["troops"]:                 # 只剩步兵：一定比較慢
		if int(r["unit"]) == 2:
			r["n"] = 0
	w.party(by)["pos"] = Vector2(80, 0)
	me["pos"] = Vector2(0, 0)              # 河谷裡走得慢
	var n0 := WorldState.count(me, "n")
	var lost := WorldBattle.withdraw(w, by, true)
	chk("對方比較快：撤離走散約一成", lost == roundi(n0 * WorldDefs.WITHDRAW_LOSS) and WorldState.count(me, "n") == n0 - lost, "%d／%d" % [lost, n0])
	var again := false
	for i in int(WorldDefs.SAFE_HOURS / WorldState.TICK) - 1:
		w.tick()
		for e in w.events:
			again = again or (e["kind"] == "meet" and e["id"] == WorldDefs.PLAYER)
		w.events.clear()
	chk("撤離後 %d 小時內不會再被追上" % WorldDefs.SAFE_HOURS, not again)
	me["pos"] = Vector2(-80, 60)
	w.party(by)["pos"] = Vector2(0, 0)
	chk("自己比較快：撤離沒有損失", WorldBattle.withdraw(w, by, true) == 0)


func _ready() -> void:
	var parts := OS.get_cmdline_user_args()
	WorldDiplomacy.enabled = false             # 五國互相敵對的舊規則；外交在 world_diplomacy_check
	WorldEco.enabled = false                   # 這裡的檢查用 80 人、免費補兵的玩家；經濟與強盜在 world_eco_check
	if parts.is_empty() or "travel" in parts:
		_travels()
	if parts.is_empty() or "battles" in parts:
		_battles()
	if parts.is_empty() or "lords" in parts:
		_lords()
	if parts.is_empty() or "five" in parts:
		_five()
		WorldDefs.use(WorldDefs.AB)
	if parts.is_empty() or "five_lords" in parts:
		_five_lords()
		WorldDefs.use(WorldDefs.AB)
	if parts.is_empty() or "siege" in parts:
		await _siege()
		WorldDefs.use(WorldDefs.AB)
	if parts.is_empty() or "melee" in parts:
		await _melee()
	if parts.is_empty() or "clash" in parts:
		_clash()
	if parts.is_empty() or "storm" in parts:
		_storm()
	if parts.is_empty() or "defense" in parts:
		_defense()
	if parts.is_empty() or "campaign" in parts:
		_campaign()
		WorldDefs.use(WorldDefs.AB)
	if parts.is_empty() or "raids" in parts:
		await _raids()
		WorldDefs.use(WorldDefs.AB)
	if parts.is_empty() or "sight" in parts:
		await _sight()
		WorldDefs.use(WorldDefs.AB)
	if parts.is_empty() or "preload" in parts:
		await _preload()
		WorldDefs.use(WorldDefs.AB)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
	print("[world_map] ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)


## 攻城：圍城 → 攻打 → 易主 → 收復；被圍的進不去、不補兵；援軍解圍；玩家被趕出去；最後一座不會丟；畫面跟著換
func _siege() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var g := WorldDefs.grid
	var all := WorldDefs.settlements
	chk("據點路程表是新的（改過地圖要重跑 bake_town_roads）", all.all(func(s): return g.roads(s["id"]).size() == all.size() - 1)
		and all.slice(0, 67, 9).all(func(s):
			var r: Array = g.roads(s["id"])[5]
			var from := WorldState.gate(s)
			return absf(g.path_cost(from, g.find_path(from, WorldState.gate(WorldDefs.settlement(r[0])))) - float(r[1])) < maxf(2.0, float(r[1]) * 0.03)))
	var w := WorldState.new_game()
	var still := func(x: WorldState): for p in x.parties: p["rest"] = 1 << 30      # 別人都待著
	still.call(w)
	var s := WorldDefs.settlement("b_castle_lake")
	var town: String = s["id"]
	var a := w.party("lord_a_town")
	var b := w.party("lord_a_town_river")
	var foe := w.party("lord_" + town)
	var me := w.player()
	var go := func(x: WorldState, p: Dictionary, to: Dictionary) -> void:
		p["pos"] = WorldState.gate(to) + Vector2(0, 6)
		p["plan"] = "siege"
		x.go_town(p["id"], to["id"])
	for r in foe["troops"]:                    # 裡面的領主只剩一點人
		r["n"] = int(r["n"]) / 10
	WorldState.changed(foe)
	go.call(w, a, s)
	go.call(w, b, s)
	for i in 100:
		w.tick()
	chk("兩位領主一起圍城，隔開紮營", WorldSiege.besiegers(w, town).size() == 2 and a["pos"].distance_to(b["pos"]) > 2.0 and w.sieges.size() == 1)
	w.guards[town] = 40.0
	var few := WorldState.count(foe, "n") + WorldState.count(foe, "w")
	foe["rest"] = 0
	for i in 200:
		w.tick()
	chk("被圍時守軍與領主都補不到兵", w.guards[town] == 40.0 and WorldState.count(foe, "n") + WorldState.count(foe, "w") == few)
	var other := w.party("lord_b_castle")
	other["plan"] = "refill"
	other["pos"] = WorldState.gate(s) + Vector2(0, 6)
	w.go_town(other["id"], town)
	other["safe"] = 1 << 40
	other["rest"] = 1 << 30
	w._move(other, 100)
	chk("自己人也進不去被圍的城，會改去別座", other["inside"] == "" and w.nearest_town(other)["id"] != town)
	w.fall_back(other["id"], 1e6)
	me["nation"] = "b"                         # 換成 B 國的玩家，待在城裡
	me["inside"] = town
	var had := WorldState.count(me, "n")
	var news: Array = []
	var save: WorldState = null
	while not w.sieges.is_empty() and w.ticks < 2000:
		w.tick()
		if save != null:
			save.tick()
		elif w.sieges[0]["storm"]:
			w.save_json(tmp_path)
			save = WorldState.load_json(tmp_path)
		news.append_array(w.events)
		w.events.clear()
	var hours := w.ticks * WorldState.TICK
	chk("準備一天、攻打幾小時後攻下", WorldSiege.nation(w, s) == "a" and hours > WorldSiege.prep(s) + WorldDefs.CLASH_MIN - 1.0 and hours < WorldSiege.prep(s) + WorldDefs.STORM_HOURS + 3.0, "%.1f 小時" % hours)
	chk("攻打途中存讀檔，結果相同", save != null and save.to_dict() == w.to_dict())
	chk("帶頭的領主進城暫管，留了人守城", a["inside"] == town and WorldSiege.keeper(w, s) == a and WorldSiege.guard(w, s) > 0)
	chk("守城的領主退到別座城", foe["inside"] != town and WorldSiege.nation(w, WorldDefs.settlement(foe["inside"])) == "b" and WorldState.home(w, foe)["id"] != town)
	chk("玩家突圍，走散一成", me["inside"] != town and WorldState.count(me, "n") == had - roundi(had * WorldDefs.WITHDRAW_LOSS) and news.any(func(e): return e["kind"] == "expelled"))
	chk("村莊跟著換主人", WorldDefs.villages.filter(func(v): return v["town"] == town).all(func(v): return WorldSiege.nation(w, v) == "a"))
	chk("別國的據點不能進，被占的可以", WorldState.from_dict(w.to_dict()).party(a["id"])["inside"] == town)
	# 收復
	for p in [a, b]:
		w.fall_back(p["id"], 1e6)
		p["pos"] = WorldState.gate(WorldDefs.settlement("a_town"))
		p["inside"] = "a_town"
	var king := w.party("lord_b_capital")
	go.call(w, king, s)
	for i in int((WorldSiege.prep(s) + WorldDefs.STORM_HOURS + 2.0) / WorldState.TICK):
		w.tick()
	chk("收復後還給原本的領主", w.owners.is_empty() and WorldState.home(w, foe)["id"] == town)
	# 援軍解圍
	w = WorldState.new_game()
	still.call(w)
	a = w.party("lord_a_castle_moat")
	king = w.party("lord_b_capital")
	foe = w.party("lord_" + town)
	for r in foe["troops"]:
		r["n"] = int(r["n"]) / 10
	WorldState.changed(foe)
	w.guards[town] = 20.0                      # 守軍少一點，一位領主才圍得起來（這裡測解圍，不是測城多難打）
	go.call(w, a, s)
	for i in 40:
		w.tick()
	var began := w.sieges.size() == 1
	king["rest"] = 0
	king["pos"] = WorldState.gate(s) + Vector2(0, 30)
	king["inside"] = ""
	for i in 400:
		w.tick()
	chk("援軍打跑圍城的人就解圍", began and w.sieges.is_empty() and w.owners.is_empty(), str([began, w.sieges, a["plan"], king["plan"]]))
	# 最後一座
	for t in all:
		if t["nation"] == "e" and t["id"] != "e_castle":
			w.owners[t["id"]] = {"nation": "a", "by": "lord_a_town"}
	s = WorldDefs.settlement("e_castle")
	town = s["id"]
	go.call(w, w.party("lord_a_capital"), s)
	for i in 100:
		w.tick()
	chk("一國最後一座據點不會被圍", w.sieges.is_empty() and WorldState.home(w, w.party("lord_e_capital"))["id"] == "e_castle")
	# 畫面
	var view: Node = load("res://scenes/world_map.tscn").instantiate()
	add_child(view)
	view._set_world(w)
	await get_tree().process_frame
	view.ui.toggle_overview()
	await get_tree().process_frame
	var cap: Node3D = view._towns["e_capital"]
	chk("易主的據點換旗、換名字顏色，全圖打得開", (cap.get_node("Label") as Label3D).modulate == WorldMapArt.name_color("a") and not WorldMapUi._land["e_capital"].is_empty())
	view.ui.close_menu()
	view.new_game()
	chk("重新開局後換回來", (cap.get_node("Label") as Label3D).modulate == WorldMapArt.name_color("e"))
	view.free()


## 國王召集：集結 → 排隊行軍 → 圍攻城鎮；救援；打輸的人離隊；沒有人來就解散
## 多支軍隊對多支軍隊：附近友軍一起上、玩家走過去參戰、戰果分回各支名冊
func _melee() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var good := true
	var ends := {}
	for i in 120:
		var w := WorldState.new_game()
		w.ticks = i * 41
		var me := w.player()
		var by := {}
		for n in ["a", "b", "c"]:
			by[n] = w.parties.filter(func(p): return p["nation"] == n and p["id"] != WorldDefs.PLAYER)
		var ours: Array = by["a" if i % 3 else "c"].slice(i % 4, i % 4 + rng.randi_range(1, 3))      # 每三場幫一次別國
		var theirs: Array = by["b"].slice(i % 5, i % 5 + rng.randi_range(1, 4))
		for p in w.parties:
			p["inside"] = "x"
		for p in ours + theirs:
			p["inside"] = ""
			p["pos"] = WorldDefs.grid.open_near(me["pos"] + Vector2(0, 14), 3.0)
			for r in p["troops"]:
				var hurt := rng.randi_range(int(r["n"]) / 3, int(r["n"]) * 2 / 3)      # 不要碰到人數上限
				r["n"] -= hurt
				r["w"] += hurt
			WorldState.changed(p)
		me["inside"] = ""
		me["pos"] = ours[0]["pos"]
		w._begin_fight(ours[0], theirs[0])
		var c := WorldFight.choices(w, theirs[-1]["id"])
		good = good and c.size() == (1 if i % 3 else 2) and c[0]["friend"] == ours[0]["id"] and c[0]["enemy"] == theirs[0]["id"]
		var b := WorldBattle.create(w, theirs[0]["id"], ours[0]["id"])
		b.can_save = false
		good = good and b.us.size() == ours.size() + 1 and b.them.size() == theirs.size()
		var start := {}
		for t in 2:
			var n := 0
			for p in [b.us, b.them][t]:
				n += WorldState.count(p, "n")
				start[p["id"]] = _heads(p)
			good = good and n == b.setup.side_total(t)
		if i % 4 == 0:
			b.auto_resolve()
		else:
			var res := BattleResult.new()
			for t in 2:
				for r in b.setup.armies[t]:      # 打到一半，領主本人也可能倒下
					var n := int(r["count"])
					var dead := rng.randi_range(0, n)
					var fled := rng.randi_range(0, n - dead)
					res.sides[t].append({"loadout": r["loadout"], "unit": r["unit"], "name": "", "start": n, "dead": dead, "fled": fled, "alive": n - dead - fled})
			res.player_down = i % 8 < 4
			[b.command, b.retreat, b.give_up][i % 4 - 1].call(res)
		ends[b.end] = int(ends.get(b.end, 0)) + 1
		var all: Array = b.us + b.them
		for k in all.size():
			var p: Dictionary = all[k]
			var x := _nums(b.report[k + 1])
			for r in p["troops"]:
				good = good and r["n"] >= 0 and r["w"] >= 0 and r["n"] + r["w"] <= r["cap"]
			if b.end in [WorldBattle.End.WIN, WorldBattle.End.RETREAT]:      # 打輸會休養幾天，領主們又去做別的事
				good = good and p["fight"] == "" and _heads(p) == start[p["id"]] - x[0] - x[2]
				if p != me and (p in b.them) == b.won():
					good = good and p["inside"] != ""
		if not good:
			chk("多對多", false, "第 %d 場 %s 應該 %s 對 %s：%s" % [i, c, ours.map(func(p): return p["name"]), theirs.map(func(p): return p["name"]), b.report])
			return
	chk("120 場多對多：友軍一起上、選邊、每支名冊都對得起來，輸的一邊都退走", good, str(ends))
	# 走過去參戰的整段流程；人數上限
	var w := WorldState.new_game()
	var me := w.player()
	for p in w.parties:
		if p != me:
			p["inside"] = "x"
	var a := w.parties.filter(func(p): return p["nation"] == "a" and p != me)
	var e := w.parties.filter(func(p): return p["nation"] == "b")
	me["inside"] = ""
	var at := WorldDefs.grid.open_near(me["pos"] + Vector2(0, 14), 3.0)
	for p in a + e:
		p["inside"] = ""
		p["pos"] = at
	w._begin_fight(e[0], a[0])
	var f: Dictionary = w.fights[0]
	var men := [0, 1].map(func(t): return WorldFight.side(f, t).reduce(func(n, id): return n + WorldState.count(w.party(id), "n"), 0))
	chk("一邊最多 %d 人上場" % WorldDefs.JOIN_MEN, men[0] <= WorldDefs.JOIN_MEN and men[1] <= WorldDefs.JOIN_MEN and WorldFight.side(f, 0).size() > 2, str(men))
	w.go_party(WorldDefs.PLAYER, e[0]["id"])
	w.events.clear()
	for i in 400:
		if me["go"]["kind"] != "":
			w.tick()
	chk("走到交戰的地方可以參戰", w.events.any(func(v): return v["kind"] == "busy" and v["id"] == e[0]["id"]) and WorldFight.choices(w, e[0]["id"]) == [{"friend": a[0]["id"], "enemy": e[0]["id"]}])
	# 真的開一場戰場：領主都在場、帶頭的是主將、戰果分得回去
	var b := WorldBattle.create(w, e[0]["id"], a[0]["id"])
	b.can_save = false
	GameConfig.begin_world_battle(b)
	var field: Battlefield = load("res://scenes/battlefield.tscn").instantiate()
	add_child(field)
	var bm := field.battle
	var lords := [0, 0]
	for i in bm.count:
		lords[bm.team[i]] += int(LordDefs.is_lord(UnitDefs.get_def(bm.lo[i])["id"]))
	var boss: String = UnitDefs.get_def(bm.lo[bm.morale.lord[1]])["id"]
	chk("每位領主都上戰場，帶頭的是主將", lords == [b.us, b.them].map(func(l): return l.filter(func(p): return p != me and WorldBattle.lord_loadout(p) != "").size()) and boss == WorldBattle.lord_loadout(e[0]), "%s，%d 對 %d 人" % [lords, b.setup.side_total(0), b.setup.side_total(1)])
	var got := BattleResult.capture(bm)
	var parts := WorldFight.share(b.them, got.sides[1])
	chk("戰場的人數分得回各支軍隊", range(parts.size()).all(func(k): return parts[k].reduce(func(n, r): return n + int(r["start"]), 0) == WorldState.count(b.them[k], "n")))
	# 分批進場：場上最多 JOIN_MEN 人，其餘在場外；空出位置就進場，人數一直對得起來
	var late := [0, 1].map(func(t): return bm.waves.waiting(t) if bm.waves != null else 0)
	var total := [b.us, b.them].map(func(t): return t.reduce(func(n, p): return n + WorldState.count(p, "n"), 0))
	var caps := WorldFight.field_caps(b.us, b.them)
	chk("場上合計不超過設定，照兵力比例分，多的在場外等", late.max() > 0 and caps[0] + caps[1] == GameConfig.field_men and absf(float(caps[0]) / caps[1] - float(total[0]) / total[1]) < 0.02
		and [0, 1].all(func(t): return bm.alive_count[t] == caps[t] and bm.alive_count[t] + late[t] == total[t] and total[t] <= WorldDefs.JOIN_ALL), "場上 %s、場外 %s" % [bm.alive_count, late])
	if late.max() > 0:
		for t in 2:                            # 場上先少 200 人
			var k := 0
			for i in bm.count:
				if bm.team[i] == t and bm.state[i] != BattleManager.State.DEAD and k < 200:
					bm._kill(i)
					k += 1
		bm.battle_time = BattleWaves.FIRST
		for i in 3:
			await get_tree().physics_frame
		var came := [0, 1].map(func(t): return late[t] - bm.waves.waiting(t))
		var fine: bool = bm.winner == -1
		for i in bm.count:
			if bm.waves.waits(i):
				fine = fine and bm.state[i] == BattleManager.State.DEAD and bm.pos[i].y < -100.0
			elif bm.state[i] != BattleManager.State.DEAD:
				fine = fine and bm.pos[i].y > -50.0
		var counted := [0, 0]
		for i in bm.count:
			counted[bm.team[i]] += int(bm.state[i] != BattleManager.State.DEAD)
		chk("空出位置就進場一批", fine and [0, 1].all(func(t): return came[t] >= mini(late[t], 50) and counted[t] == bm.alive_count[t] and bm.alive_count[t] <= caps[t]), "進場 %s" % [came])
		got = BattleResult.capture(bm)
		chk("戰果：場外的算活著，總數不變", [0, 1].all(func(t): return got.total(t, "start") == total[t] and got.total(t, "dead") == 200 and got.total(t, "alive") == total[t] - 200))
	field.free()
	GameConfig.end_world_battle()


## 交戰隨時間消耗（WorldClash）：總傷亡、撤退、中途加入（野戰與攻打城牆）、玩家介入
func _clash() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	# 打到底的總傷亡跟自動結算一樣；差越多結束越快
	var good := true
	var took := []
	for k in [1.0, 0.9, 0.7, 0.5, 0.25]:
		var c := {"luck": [1.0, 1.0], "k": 0.0, "from": 0, "done": 0.0}
		WorldClash.rebase(c, k, 0)
		var n := [1000, 1000]
		var t := 0
		var end := -1
		while end < 0:
			t += int(WorldDefs.CLASH_STEP / WorldState.TICK)
			var sides: Array = n.map(func(m): return [{"loadout": "tt:a:a_spearman", "start": m, "dead": 0, "fled": 0, "alive": m}])
			end = WorldClash.step(c, sides, t, WorldDefs.FIGHT_HOURS, 2.0)
			n = sides.map(func(r): return r[0]["alive"])
		var want := [1000.0 * (1.0 - WorldDefs.AUTO_LOSE_DEAD), 1000.0 * (1.0 - WorldDefs.AUTO_WIN_LOSS * pow(k, WorldDefs.AUTO_WIN_POW))]
		if k >= 1.0:
			want.reverse()
		good = good and end == (0 if k >= 1.0 else 1) and absf(n[0] - want[0]) < 12.0 and absf(n[1] - want[1]) < 12.0
		took.append(t * WorldState.TICK)
	chk("分段扣兵，打到底的總傷亡跟自動結算一樣", good)
	chk("差越多結束越快", took == [8.0, 7.5, 6.0, 4.0, 2.0], str(took))
	# 野戰：人數一路變少、存讀檔相同、落後的提早撤退
	var w := _clash_world()
	var a := w.party("lord_a_capital")
	var b := w.party("lord_b_capital")
	var at := WorldDefs.grid.open_near(WorldState.gate(WorldDefs.settlement("b_capital")) + Vector2(0, 12), 4.0)      # 承胤不追出國境
	for p in [a, b]:
		p["inside"] = ""
		p["pos"] = at
	_scale(b, 0.5 * WorldState.sums(a)["str"] / WorldState.sums(b)["str"])
	var full := [WorldState.count(a, "n"), WorldState.count(b, "n")]
	w._begin_fight(a, b)
	var seen := []
	var save: WorldState = null
	while a["fight"] != "" and w.ticks < 400:
		w.tick()
		if save != null:
			save.tick()
		elif w.ticks == 45:
			save = WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
		if w.ticks % 20 == 0:
			seen.append(WorldState.count(b, "n"))
	chk("野戰的人數隨時間變少", seen.size() >= 2 and seen[0] < full[1] and seen[1] < seen[0], "%s，本來 %s" % [seen, full])
	chk("落後太多就提早撤退，比打到底多留下一些人", b["inside"] != "" and _heads(b) > full[1] * 0.42 and WorldState.count(a, "n") > full[0] * 0.9, "%d／%d" % [_heads(b), full[1]])
	chk("交戰途中存讀檔，結果相同", save != null and save.to_dict() == w.to_dict())
	# 野戰：快輸的時候援軍趕到，反過來贏
	w = _clash_world()
	a = w.party("lord_a_capital")
	b = w.party("lord_b_capital")
	var c2: Dictionary = w.parties.filter(func(p): return p["nation"] == "b" and p != b and not p["village"] and WorldTemper.side_with(w, b["id"], p["id"]) >= 0)[0]
	for p in [a, b]:
		p["inside"] = ""
		p["pos"] = at
	_scale(b, 0.7 * WorldState.sums(a)["str"] / WorldState.sums(b)["str"])
	w._begin_fight(a, b)
	for i in 25:
		w.tick()
	c2["inside"] = ""
	a["safe"] = 0
	c2["rest"] = 0
	c2["pos"] = WorldDefs.grid.open_near(at + Vector2(0, WorldDefs.LORD_SIGHT * WorldDefs.stretch * 0.5), 3.0)
	_scale(c2, 1.5 * WorldState.sums(a)["str"] / WorldState.sums(c2)["str"])
	var went := false
	while a["fight"] != "" and w.ticks < 800:
		WorldLords.think(w, c2)
		w.tick()
		went = went or c2["fight"] != ""
	chk("看到友軍交戰的領主趕去加入，戰局反過來", went and a["inside"] != "" and b["inside"] == "" and c2["inside"] == "", "%s %s %s" % [a["inside"], b["inside"], c2["inside"]])
	# 攻打城牆：援軍從城外加入守方
	w = _clash_world()
	var s: Dictionary = WorldDefs.settlements.filter(func(t): return t["nation"] == "b" and t["kind"] == "castle")[0]
	var storm := func(share: float) -> WorldState:      # lambda 裡改不到外面的 w、a
		var v := _clash_world()
		var by := v.party("lord_a_capital")
		for p in v.parties:
			if p["inside"] == s["id"] or WorldDefs.settlement(p["inside"]).get("town", "") == s["id"]:
				p["inside"] = "b_capital"
		by["inside"] = ""
		by["pos"] = WorldState.gate(s)
		v.guards[s["id"]] = 60.0
		_scale(by, share * WorldSiege._guard_strength("b", 60) / WorldSiege._edge("a", s, "b") / WorldState.sums(by)["str"])
		v.sieges.append({"town": s["id"], "nation": "a", "since": 0, "until": 0, "storm": false})
		by["siege"] = s["id"]
		for i in 25:
			v.tick()
		return v
	w = storm.call(1.5)
	a = w.party("lord_a_capital")
	var g := WorldSiege.at(w, s["id"])
	chk("攻打城牆時守軍隨時間變少", g["storm"] and WorldSiege.guard(w, s) < 60 and WorldState.count(a, "n") > 0, "守軍剩 %d" % WorldSiege.guard(w, s))
	b = w.party("lord_b_capital")
	b["inside"] = ""
	b["pos"] = a["pos"]
	b["plan"] = "relief"
	_scale(b, 3.0 * WorldState.sums(a)["str"] / WorldState.sums(b)["str"])
	var joined := WorldSiege.help(w, b, s["id"])
	var stay := WorldSiege.storming(w, b)
	save = null
	while not WorldSiege.at(w, s["id"]).is_empty() and w.ticks < 800:
		w.tick()
		if save != null:
			save.tick()
		elif w.ticks == 40:
			save = WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
	chk("援軍從城外加入守方，把攻方打退", joined and stay and WorldSiege.nation(w, s) == "b" and a["inside"] != "" and b["inside"] == "" and not WorldSiege.storming(w, b))
	chk("攻打途中有援軍時存讀檔，結果相同", save != null and save.to_dict() == w.to_dict())
	# 玩家：友軍攻到一半接手指揮；敵軍攻到一半從後面打他
	w = storm.call(1.5)
	a = w.party("lord_a_capital")
	g = WorldSiege.at(w, s["id"])
	var me := w.player()
	me["nation"] = "a"
	me["inside"] = ""
	me["pos"] = a["pos"]
	var left := WorldSiege.guard(w, s)
	WorldSiege.player_camp(w, s)
	w.events.clear()
	w.tick()
	chk("友軍攻到一半，玩家接手馬上進攻，守軍是剩下的人", w.events.any(func(e): return e["kind"] == "siege") and me["siege"] == s["id"] and WorldSiege.guard(w, s) >= left and WorldSiege.guard(w, s) < 60, "%d → %d" % [left, WorldSiege.guard(w, s)])
	w = storm.call(1.5)
	a = w.party("lord_a_capital")
	g = WorldSiege.at(w, s["id"])
	me = w.player()
	me["nation"] = "b"
	me["inside"] = ""
	me["pos"] = a["pos"]
	w.events.clear()
	w.go_party(WorldDefs.PLAYER, a["id"])
	for i in 3:
		w.tick()
	chk("玩家從後面攻打正在攻城的敵軍：他停下來迎戰", not g["storm"] and w.events.any(func(e): return e["kind"] == "meet" and e["id"] == a["id"]))


func _clash_world() -> WorldState:
	var w := WorldState.new_game()
	for p in w.parties:                        # 其他人都待在據點裡
		p["rest"] = 1 << 30
		p["safe"] = 1 << 30
	w.player()["inside"] = "a_capital"
	return w


## 把一支軍隊的兵力乘 k 倍（各列照比例）
func _scale(p: Dictionary, k: float) -> void:
	for r in p["troops"]:
		r["n"] = maxi(1, roundi(int(r["n"]) * k))
		r["cap"] = int(r["n"]) + int(r["w"])
	WorldState.changed(p)


## 玩家攻城：圍城、準備、友軍加入、進攻的各種收場、兩段式戰果合併
func _storm() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var w := WorldState.new_game()
	var me := w.player()
	var s := WorldDefs.settlement("b_wall_castle")
	me["inside"] = ""
	me["pos"] = WorldState.gate(s)
	for p in w.parties:
		p["rest"] = 1 << 30                    # 領主都待在城裡
	w.go_town(WorldDefs.PLAYER, s["id"])
	w.tick()
	chk("走到敵國據點門口", w.events.any(func(e): return e["kind"] == "arrive" and e["id"] == s["id"]) and WorldSiege.why_not(w, s) == "")
	w.guards[s["id"]] = 5.0                    # 先把守軍調少，友軍一個人才圍得住（這裡測撤圍，不是測城多難打）
	WorldSiege.player_camp(w, s)
	var mate: Dictionary = w.parties.filter(func(p): return p["nation"] == "a" and p != me)[0]
	mate["inside"] = ""
	mate["pos"] = WorldState.gate(s)
	WorldSiege.arrive(w, mate, s)
	mate["siege"] = s["id"]
	w.events.clear()
	var t0 := w.ticks
	while not w.events.any(func(e): return e["kind"] == "siege") and w.ticks - t0 < 4000:
		w.tick()
	chk("準備好會問玩家，友軍不會自己先攻", absf((w.ticks - t0) * WorldState.TICK - WorldSiege.prep(s)) < 1.0 and WorldSiege.prep_left(w, s) == 0.0 and not WorldSiege.at(w, s["id"])["storm"], "%.1f 小時" % ((w.ticks - t0) * WorldState.TICK))
	w.save_json(tmp_path)
	var v := WorldState.load_json(tmp_path)
	chk("圍城中存讀檔", v.to_dict() == w.to_dict())
	w.guards.erase(s["id"])                    # 後面的檢查用滿編守軍
	WorldSiege.player_leave(v)
	v.events.clear()
	v.tick()
	chk("撤圍後友軍還在圍", WorldSiege.besiegers(v, s["id"]).size() == 1 and not WorldSiege.at(v, s["id"]).is_empty())
	var seats: Array = WorldDefs.settlements.filter(func(x): return x["nation"] != "a")
	chk("每座據點都有攻城戰場", WorldDefs.settlements.all(func(x):
		var c := WorldBattle.new()
		c.town = x["id"]
		return SiegeLayout.of(c.siege_scene()) != null))
	# 各種收場：城牆那段就結束、打進街道才結束
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var ends := {}
	var good := true
	for i in 160:
		w = WorldState.new_game()
		w.ticks = i * 53
		me = w.player()
		s = seats[i % seats.size()]
		me["inside"] = ""
		me["pos"] = WorldState.gate(s)
		WorldSiege.player_camp(w, s)
		for p in w.parties.filter(func(p): return p["nation"] == "a" and p != me).slice(i % 5, i % 5 + i % 3):
			p["inside"] = ""
			p["siege"] = s["id"]
			p["pos"] = me["pos"]
		w.guards[s["id"]] = float(rng.randi_range(0, WorldSiege.guard_cap(s)))
		var owner := WorldSiege.nation(w, s)
		var b := WorldBattle.create_siege(w, s["id"])
		b.can_save = false
		var start := {}
		for t in 2:
			var n := 0
			for p in [b.us, b.them][t]:
				start[p["id"]] = _heads(p)
				n += _heads(p)
			good = good and n == b.setup.side_total(t)
		if i % 4 == 0:
			b.auto_resolve()
		else:
			GameConfig.begin_world_battle(b)
			var wall := _half(b.setup.armies.map(func(rows): return rows.map(func(r): return [r["loadout"], r["unit"], int(r["count"])])), rng)
			var res := wall
			if i % 3 == 0:                        # 打進街道：第二段只有活下來的人
				GameConfig.street = StreetCarry.new()
				GameConfig.street.wall = wall
				res = _half(wall.sides.map(func(rows): return rows.filter(func(r): return r["alive"] > 0).map(func(r): return [r["loadout"], r["unit"], r["alive"]])), rng)
			res.player_down = i % 8 < 4
			res.winner = i % 2
			[b.finish, b.retreat, b.give_up][i % 4 - 1].call(res)
			GameConfig.street = null
			GameConfig.end_world_battle()
		ends[b.end] = int(ends.get(b.end, 0)) + 1
		var won := b.won()
		# 玩家打輸要休養或被關幾天，這段時間友軍可能自己打下來，那就不該算在玩家頭上
		var by_friend: bool = b.end in [WorldBattle.End.LOSE, WorldBattle.End.CAPTURED] and str(w.owners.get(s["id"], {}).get("by", WorldDefs.PLAYER)) != WorldDefs.PLAYER
		good = good and (WorldSiege.nation(w, s) == ("a" if won else owner) or by_friend) and me["siege"] == ""
		var x: Array[int] = _nums(b.report[1])
		if won or b.end == WorldBattle.End.RETREAT:
			var left := WorldSiege.guard(w, s) if won and w.owners.get(s["id"], {}).get("by", "") == WorldDefs.PLAYER else 0
			good = good and _heads(me) == start[WorldDefs.PLAYER] - x[0] - x[2] - left
			if not won:
				x = _nums(b.report[1 + b.us.size()])
				good = good and WorldSiege.guard(w, s) == start[b.them[0]["id"]] - x[0] - x[2]
		for p in w.parties:
			for r in p["troops"]:
				good = good and r["n"] >= 0 and r["w"] >= 0
		if not good:
			chk("玩家攻城", false, "第 %d 場 %s 剩 %d 守軍 %d %s" % [i, s["name"], _heads(me), WorldSiege.guard(w, s), b.report])
			return
	chk("160 場攻城：各種收場、街道戰合併，名冊與守軍都對得起來", good and ends.size() == 4, str(ends))


## 玩家守城：被圍通知、問要不要守、突圍、沒人回答時照公式算、各種收場
func _defense() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var own: Array = WorldDefs.settlements.filter(func(x): return x["nation"] == "a")
	var good := true
	var ends := {}
	for i in 160:
		var w := WorldState.new_game()
		w.ticks = i * 59
		var me := w.player()
		var s: Dictionary = own[i % own.size()]
		me["inside"] = s["id"]
		me["pos"] = WorldState.gate(s)
		var foes: Array = w.parties.filter(func(p): return p["nation"] == "b").slice(i % 4, i % 4 + 1 + i % 3)
		for p in foes:
			p["inside"] = ""
			p["siege"] = s["id"]
			p["pos"] = me["pos"]
		w.sieges.append({"town": s["id"], "nation": "b", "since": w.ticks, "until": w.ticks, "storm": false})
		var b := WorldBattle.create_defense(w, s["id"])
		b.can_save = false
		var start := {}
		for t in 2:
			var n := 0
			for p in [b.us, b.them][t]:
				start[p["id"]] = _heads(p)
				n += WorldState.count(p, "n")
			good = good and n == b.setup.side_total(t)
		if i % 4 == 0:
			b.auto_resolve()
		else:
			GameConfig.begin_world_battle(b)
			good = good and GameConfig.siege_side == 1 and GameConfig.siege_armies[1] == b.setup.armies[0]
			var wall := _half(b.setup.armies.map(func(rows): return rows.map(func(r): return [r["loadout"], r["unit"], int(r["count"])])), rng)
			var res := wall
			if i % 3 == 0:
				GameConfig.street = StreetCarry.new()
				GameConfig.street.wall = wall
				res = _half(wall.sides.map(func(rows): return rows.filter(func(r): return r["alive"] > 0).map(func(r): return [r["loadout"], r["unit"], r["alive"]])), rng)
			res.player_down = i % 8 < 4
			res.winner = i % 2
			[b.finish, b.retreat, b.give_up][i % 4 - 1].call(res)
			GameConfig.street = null
			GameConfig.end_world_battle()
		ends[b.end] = int(ends.get(b.end, 0)) + 1
		var x := _nums(b.report[1])
		if b.won():
			var y := _nums(b.report[2])
			good = good and WorldSiege.nation(w, s) == "a" and me["inside"] == s["id"] and WorldSiege.guard(w, s) == start[b.us[1]["id"]] - y[0] - y[2] \
				and b.them.all(func(p): return p["siege"] == "" and p["inside"] != "")
		if b.won() or b.end == WorldBattle.End.RETREAT:
			good = good and _heads(me) == start[WorldDefs.PLAYER] - x[0] - x[2]
		if b.end == WorldBattle.End.RETREAT:
			good = good and WorldSiege.nation(w, s) == "b" and me["inside"] != s["id"] and me["inside"] != ""
		if not good:
			chk("玩家守城", false, "第 %d 場 %s %s" % [i, s["name"], b.report])
			return
	chk("160 場守城：各種收場，名冊、守軍、據點歸屬都對得起來", good and ends.size() == 4, str(ends))
	# 整段流程：敵軍來圍、準備好就問玩家
	for asking: bool in [true, false]:
		var w := WorldState.new_game()
		var me := w.player()
		var s := WorldDefs.settlement("a_castle_north")
		for p in w.parties:
			p["rest"] = 1 << 30
			if p["inside"] == s["id"]:
				p["inside"] = "a_capital"
		w.guards[s["id"]] = 5.0
		me["inside"] = s["id"]
		me["pos"] = WorldState.gate(s)
		w.asking = asking
		var foes: Array = w.parties.filter(func(p): return p["nation"] == "b").slice(0, 3)
		for p in foes:
			p["rest"] = 0
			p["inside"] = ""
			p["pos"] = me["pos"]
			WorldSiege.arrive(w, p, s)
		var told := w.events.any(func(e): return e["kind"] == "besieged")
		w.events.clear()
		var t0 := w.ticks
		while w.ticks - t0 < 1000 and not w.events.any(func(e): return e["kind"] in ["defend", "expelled"]):
			w.tick()
		var hours := (w.ticks - t0) * WorldState.TICK
		if asking:
			chk("被圍會通知，要攻城時會問玩家", told and w.events.any(func(e): return e["kind"] == "defend") and hours >= WorldSiege.prep(s) - 0.1 and not WorldSiege.at(w, s["id"])["storm"], "%.1f 小時" % hours)
			var n := WorldState.count(me, "n")
			var to := WorldSiege.break_out(w)
			chk("突圍走散一成，退到別座據點", to["id"] != s["id"] and me["inside"] == to["id"] and absi(WorldState.count(me, "n") - roundi(n * 0.9)) <= 1)
			w.events.clear()
			w.tick()
			chk("突圍後敵軍照樣攻城", WorldSiege.at(w, s["id"])["storm"])
		else:
			chk("休養、被關時不會問，照公式算", w.events.any(func(e): return e["kind"] == "expelled") and hours > WorldSiege.prep(s))


## 打到一半的戰果。armies：兩邊各 [[兵種, 步弓騎, 人數]…]
func _half(armies: Array, rng: RandomNumberGenerator) -> BattleResult:
	var res := BattleResult.new()
	for t in 2:
		for r in armies[t]:
			var dead := rng.randi_range(0, r[2])
			var fled := rng.randi_range(0, r[2] - dead)
			res.sides[t].append({"loadout": r[0], "unit": r[1], "name": "", "start": r[2], "dead": dead, "fled": fled, "alive": r[2] - dead - fled})
	return res


func _campaign() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var w := WorldState.new_game()
	for n in WorldDefs.CALL_EVERY:             # 其他國家先不要召集
		w.calls[n] = 1 << 40
	for p in w.parties:
		if p["nation"] != "a":
			p["rest"] = 1 << 30                # 別國的領主都待在城裡
	var foe := w.party("lord_b_town_canal")
	for r in foe["troops"]:
		r["n"] = 0
	WorldState.changed(foe)
	var s := WorldDefs.settlement("b_town_canal")
	var from := WorldCampaign._rally(w, "a", s["id"])
	var who := WorldCampaign._able(w, "a", s, WorldDefs.settlement(from[0]), 900.0).slice(0, 8)
	WorldCampaign._call(w, "a", "attack", s, from[0], who)
	var c: Dictionary = w.campaigns[0]
	chk("叫了 8 位，有只有村莊的小領主也會來", who.size() == 8 and w.parties.filter(func(p): return p["nation"] == "a" and p["village"]).all(func(p): return p in WorldCampaign._able(w, "a", s, WorldDefs.settlement(from[0]), 9999.0)))
	while int(c["march"]) < 0 and w.ticks < 4000 and not w.campaigns.is_empty():
		w.tick()
	var here := WorldCampaign.members(w, c)
	var apart := INF
	for p in here:
		for q in here:
			if p != q:
				apart = minf(apart, p["pos"].distance_to(q["pos"]))
	chk("到齊才出發，紮營沒有疊在一起", int(c["march"]) >= 0 and here.size() >= 6 and apart > 2.0, "%d 支，%.0f 小時，最近 %.1f" % [here.size(), w.hours(), apart])
	for i in int(20.0 / WorldState.TICK):
		w.tick()
	var on_road := here.filter(func(p): return p["go"]["kind"] == "town" and p["march"] > 0.0)
	var gap := 0.0
	for k in range(1, on_road.size()):
		gap = maxf(gap, on_road[k]["pos"].distance_to(on_road[k - 1]["pos"]))
	chk("排成縱隊、同一個速度", on_road.size() == here.size() and gap < 20.0, "%d 支，前後最遠 %.1f" % [on_road.size(), gap])
	w.save_json(tmp_path)
	var v := WorldState.load_json(tmp_path)
	var most := 0
	while not w.campaigns.is_empty() and w.ticks < 12000:
		w.tick()
		v.tick()
		most = maxi(most, WorldSiege.besiegers(w, s["id"]).size())
	chk("大軍一起圍攻，攻下城鎮", WorldSiege.nation(w, s) == "a" and most >= 5, "最多 %d 支一起圍，第 %.0f 天" % [most, w.hours() / 24.0])
	chk("行軍途中存讀檔，結果相同", v.to_dict() == w.to_dict())
	for i in int(24.0 * 12.0 / WorldState.TICK):
		w.tick()
	chk("打完各自回家，小領主回到村裡", w.parties.filter(func(p): return p["nation"] == "a" and p["village"]).all(func(p): return p["inside"] == WorldDefs.party_def(p["id"])["seat"]) and here.all(func(p): return p["march"] == 0.0))
	# 救援：A 國國王圍 B 國的城鎮，B 國召集附近的人（三位一起圍的話，趕得到的人打不贏，就不會召集）
	w = WorldState.new_game()
	for n in WorldDefs.CALL_EVERY:
		w.calls[n] = 1 << 40
	foe = w.party("lord_b_town_canal")         # 城裡的領主沒有兵：不然他會先出城攔截，圍不起來
	for r in foe["troops"]:
		r["n"] = 0
	WorldState.changed(foe)
	w.guards[s["id"]] = 10.0                   # 守軍少一點，國王一個人就圍得起來（這裡測救援召集）
	for id in ["lord_a_capital"]:
		var p := w.party(id)
		for r in p["troops"]:                  # A 國野戰剋 B 國：國王滿編的話，趕得到的人打不贏就不會召集
			r["n"] = int(r["n"] * 0.8)
		WorldState.changed(p)
		p["pos"] = WorldState.gate(s) + Vector2(0, 6)
		p["plan"] = "siege"
		w.go_town(id, s["id"])
	var called := ""
	for i in 1000:
		w.tick()
		for e in w.events:
			if e["kind"] == "call" and e["nation"] == "b" and e["target"] == s["id"]:
				called = e["text"]
		w.events.clear()
	chk("城鎮被圍，國王召集救援", called.contains("要救"), called)
	c = WorldCampaign.by_nation(w, "b")
	if not c.is_empty():
		var one: String = c["who"][0]
		w.fall_back(one, 72.0)
		chk("打輸退回據點就離隊", not one in c["who"])
		for id in c["who"].duplicate():
			w.fall_back(id, 72.0)
		for i in 25:
			w.tick()
		chk("沒有人了就解散", not c in w.campaigns)
	chk("舊存檔沒有召集的欄位也能讀", (func():
		var d := w.to_dict()
		for k in ["campaigns", "calls", "owners", "guards", "sieges"]:
			d.erase(k)
		for p in d["parties"]:
			p.erase("march")
			p.erase("siege")
		return WorldState.from_dict(d) != null).call())


## 跑到某個情況成立為止；最多跑幾天。回傳有沒有成立
func _until(w: WorldState, days: float, done: Callable) -> bool:
	for i in int(days * 24.0 / WorldState.TICK):
		if done.call():
			return true
		w.tick()
	return done.call()


## 部落的據點全被收復（120 天內），而且人都退走了
func _gone(w: WorldState) -> bool:
	return _until(w, 120.0, func(): return not w.owners.values().any(func(o): return WorldTribes.has(o["nation"]))) \
		and _until(w, 12.0, func(): return not w.parties.any(func(p): return WorldTribes.has(p["nation"])))


## 另一種亂數的開局，跑到部落剛攻下一座長城據點（承胤的兵先拿掉一大半）
func _raid_taken(k: int) -> WorldState:
	var w := WorldState.new_game()
	w.raids["seed"] = k
	w.player()["safe"] = 1 << 40
	_until(w, WorldTribes.FIRST_DAY + 8.1, func(): return not w.raids["now"].is_empty())
	var r: Dictionary = w.raids["now"]
	var seat := w.party("lord_" + r["target"])
	_until(w, WorldTribes.WARN_DAYS + 0.1, func(): return r["out"])
	var s := WorldDefs.settlement(r["target"])
	w.guards[s["id"]] = 5.0
	for row in seat["troops"]:
		row["n"] = 0
	WorldState.changed(seat)
	var idle: Array = []
	for p: Dictionary in w.parties:
		if p["nation"] == "b" and p != seat:
			for row in p["troops"]:
				row["n"] = ceili(int(row["n"]) * 0.3)
			p["rest"] = 1 << 40
			idle.append(p["id"])
			WorldState.changed(p)
	w.calls["b"] = 1 << 40
	_until(w, 8.0, func(): return WorldSiege.nation(w, s) == r["nation"])
	for id in idle:
		w.party(id)["rest"] = 0
	_until(w, 6.0, func(): return false)
	w.raids["next"] = 1 << 40
	return w


## 境外部落入侵：警報 → 出現在長城外 → 攻下、佔據 → 國王召集收復 → 退回境外；沒打下來也會走；玩家可以打他們
func _raids() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var g := WorldDefs.grid
	var all := WorldTribes.lords().values()
	var tribes := {}
	for d in all:
		tribes[d["tribe"]] = true
	chk("25 位部落領主、18 個部落，外型與旗都找得到", all.size() == 25 and tribes.size() == 18 and all.all(func(d): return not LordDefs.by_id(d["look"]).is_empty() and TribeFlags.TRIBES.has(d["tribe"])))
	chk("每座長城據點的紮營地在境外、走得到", WorldTribes.CAMPS.keys().all(func(id):
		var at: Vector2 = WorldTribes.CAMPS[id]
		return not g.blocked(at) and g.nation_at(at) == "" and not g.find_path(at, WorldState.gate(WorldDefs.settlement(id))).is_empty()))
	chk("部落之間不打，跟五國都是敵人", not WorldDefs.hostile("n", "m") and WorldDefs.hostile("n", "b") and WorldDefs.hostile("a", "o"))
	var spans := range(3000).map(func(k): return WorldTribes._rest_span(hash(k)))
	var soon := spans.filter(func(d): return d <= WorldTribes.EVERY.y).size() / 3000.0
	chk("結束後隔 30～40 天有三分之二機率再來", spans.min() >= WorldTribes.EVERY.x and absf(soon - WorldTribes.CHANCE) < 0.04, "%.2f，平均隔 %.0f 天" % [soon, spans.reduce(func(a, b): return a + b) / 3000.0])
	# 警報與出現
	var w := WorldState.new_game()
	w.player()["safe"] = 1 << 40
	var named := func(world: WorldState, what: String): return world.events.any(func(e): return e["kind"] == "raid" and e["text"].contains(what))
	chk("開局第 %d 天左右有警報" % WorldTribes.FIRST_DAY, _until(w, WorldTribes.FIRST_DAY + 0.1, func(): return named.call(w, "警報")) and w.hours() / 24.0 >= WorldTribes.FIRST_DAY - 0.1)
	var r: Dictionary = w.raids["now"]
	var tribal := func(world: WorldState): return world.parties.filter(func(p): return WorldTribes.has(p["nation"]))
	chk("警報時還沒出現在地圖上", tribal.call(w).is_empty() and not r["out"])
	var seat := w.party("lord_" + r["target"])
	chk("幾天後出現在長城外", _until(w, WorldTribes.WARN_DAYS + 0.1, func(): return r["out"]) and tribal.call(w).size() == r["who"].size() and tribal.call(w).all(func(p): return g.nation_at(p["pos"]) == ""))
	chk("一次最多 %d 個部落、同一個文化群" % WorldTribes.MAX_TRIBES, r["tribes"].size() in range(1, WorldTribes.MAX_TRIBES + 1) and tribal.call(w).all(func(p): return p["nation"] == r["nation"]))
	chk("被盯上的城主在駐地守著，或正趕回去", r["target"] in [seat["inside"], seat["go"]["id"]], "%s %s" % [seat["inside"], seat["plan"]])
	# 攻下：先把那座的守軍與城主拿掉一大半，確定打得下來
	var s := WorldDefs.settlement(r["target"])
	w.guards[s["id"]] = 5.0
	for row in seat["troops"]:
		row["n"] = 0
	WorldState.changed(seat)
	var idle: Array = []
	for p: Dictionary in w.parties:            # 其他領主也只剩一小半，攻下之前不補兵、不響應召集：不然誰先趕來解圍，會決定打不打得下來
		if p["nation"] == "b" and p != seat:
			for row in p["troops"]:
				row["n"] = ceili(int(row["n"]) * 0.3)
			p["rest"] = 1 << 40
			idle.append(p["id"])
			WorldState.changed(p)
	w.calls["b"] = 1 << 40                     # 攻下之後才看國王多快召集
	w.save_json(tmp_path)
	var v := WorldState.load_json(tmp_path)
	var t0 := w.ticks
	chk("攻下長城據點，換部落佔據", _until(w, 8.0, func(): return WorldSiege.nation(w, s) == r["nation"]))
	while v.ticks < w.ticks:
		v.tick()
	for x: WorldState in [w, v]:
		for id in idle:
			x.party(id)["rest"] = 0
	chk("攻下之後承胤帝國很快就能召集", int(w.calls["b"]) <= w.ticks + WorldTribes._days(WorldTribes.RECLAIM_DAYS))
	chk("掛的是部落的旗", TribeFlags.TRIBES.has(WorldTribes.flag_of(w.owners[s["id"]]["by"], r["nation"])))
	_until(w, 6.0, func(): return false)
	while v.ticks < w.ticks:
		v.tick()
	chk("入侵途中存讀檔，結果相同", v.to_dict() == w.to_dict(), "%.1f 天" % ((w.ticks - t0) * WorldState.TICK / 24.0))
	chk("佔到據點的領主以它為家", tribal.call(w).is_empty() or tribal.call(w).all(func(p): return WorldSiege.nation(w, WorldState.home(w, p)) == p["nation"]))
	w.raids["next"] = 1 << 40                  # 不要再來，看承胤帝國收不收得回來
	# 收復要看運氣（雙方互有攻守）：量過 23 種開局，改兵種前後各有 1～2 局拖過 120 天。第一局沒收回來就再開兩局，兩局都要收回來
	var back := _gone(w)
	if not back:
		print("[world_map] 第一局拖過 120 天，再開兩局")
		var more := [1, 4].map(func(k): return _raid_taken(k))
		back = more.all(func(x): return _gone(x))
		w = more[0]
	chk("承胤帝國收復，部落沒有根據地就退回境外", back, "第 %.0f 天" % (w.hours() / 24.0))
	chk("退走之後沒有人還在追他們、名單清乾淨", w.raids["now"].is_empty() and w.parties.all(func(p): return p["go"]["kind"] != "party" or not w.party(p["go"]["id"]).is_empty()) and w.campaigns.all(func(c): return not WorldTribes.has(c["nation"])))
	# 沒打下來：城主與守軍很強
	w = WorldState.new_game()
	w.player()["safe"] = 1 << 40
	var town := WorldTribes.test_now(w)
	chk("測試按鈕：馬上出現", town != "" and tribal.call(w).size() > 0 and WorldTribes.test_now(w) == "")
	var warmed := 0
	while WorldLords.warm(w) and warmed < 200:      # 讀到部落正在入侵的存檔時，開場也要先算巡邏點
		warmed += 1
	chk("部落在場時開場預算照樣做完", warmed > 0 and warmed < 200)
	for row in w.party("lord_" + town)["troops"]:
		row["n"] = int(row["n"]) * 4
		row["cap"] = int(row["cap"]) * 4
	WorldState.changed(w.party("lord_" + town))
	chk("打不下來就退回長城外、離開地圖", _until(w, WorldTribes.LIMIT_DAYS + 6.0, func(): return tribal.call(w).is_empty()) and WorldSiege.nation(w, WorldDefs.settlement(town)) == "b" and named.call(w, "沒有攻下"))
	chk("休養的領主暫時不會再來", w.raids["rest"].size() > 0 and w.raids["rest"].values().all(func(t): return int(t) > w.ticks))
	# 玩家在長城外打部落：總人數對得上，打輸的離開地圖
	w = WorldState.new_game()
	WorldTribes.test_now(w)
	var foe: Dictionary = tribal.call(w)[0]
	var me := w.player()
	me["inside"] = ""
	me["pos"] = foe["pos"]
	for row in me["troops"]:
		row["n"] = int(row["n"]) * 40
		row["cap"] = int(row["cap"]) * 40
	var b := WorldBattle.create(w, foe["id"])
	b.can_save = false
	chk("玩家對部落開戰：領主本人上場，附近的部落一起上", b.setup.nation[1] == foe["nation"] and b.setup.armies[1][0]["loadout"] == LordDefs.config_id(WorldTribes.lord(foe["id"])["look"]) and b.them.size() == tribal.call(w).size() and b.setup.side_total(1) + b.setup.waves[1].reduce(func(n, r): return n + int(r["count"]), 0) == b.them.reduce(func(n, p): return n + WorldState.count(p, "n"), 0))
	w.go_party("lord_b_wall_south", foe["id"])
	b.auto_resolve()
	w.tick()
	chk("打贏之後部落離開地圖", b.won() and b.them.all(func(p): return w.party(p["id"]).is_empty()) and "\n".join(b.report).contains("長城外") and w.party("lord_b_wall_south")["go"]["kind"] != "party", b.report[-1])
	# 玩家守長城、攻打部落佔的據點，兩種戰場都做得出設定
	w = WorldState.new_game()
	town = WorldTribes.test_now(w)
	var st := WorldDefs.settlement(town)
	me = w.player()
	me["nation"] = "b"
	me["pos"] = WorldState.gate(st)
	me["inside"] = town
	for p in tribal.call(w):
		p["pos"] = WorldState.gate(st)
		WorldSiege._camp(w, p, st)             # 直接圍上去，不管他們覺得打不打得過
	b = WorldBattle.create_defense(w, town)
	chk("玩家守城對部落", b.setup.nation[1] in WorldTribes.NATIONS and b.setup.side_total(1) > 0)
	me["inside"] = ""
	WorldSiege.won(w, st, tribal.call(w)[0])
	b = WorldBattle.create_siege(w, town)
	chk("玩家攻打部落佔的據點", WorldSiege.why_not(w, st) == "" and b.setup.nation[1] in WorldTribes.NATIONS and b.setup.side_total(1) > 0)
	chk("沒有入侵欄位的舊存檔也能讀", (func():
		var d := WorldState.new_game().to_dict()
		d.erase("raids")
		return WorldState.from_dict(d) != null).call())
	# 畫面：出現、換旗、離開地圖時節點拿掉
	var view: Node = load("res://scenes/world_map.tscn").instantiate()
	add_child(view)
	view.test_raid()
	await get_tree().process_frame
	w = view.world
	foe = tribal.call(w)[0]
	view._party_node(foe)
	st = WorldDefs.settlement(w.raids["now"]["target"])
	WorldSiege.won(w, st, foe)
	view._show_owners()
	chk("畫面：據點換上部落的旗、全圖開得起來", view._held[st["id"]][3] == WorldTribes.lord(foe["id"])["tribe"] and (func():
		view.ui.toggle_overview()
		view.ui.close_menu()
		return true).call())
	w.owners.clear()
	w.fall_back(foe["id"], 0.0)
	w.tick()
	view._drop_gone()
	view._draw_parties()
	chk("畫面：離開地圖的部落不會留下小人", not view._nodes.has(foe["id"]))
	view.queue_free()
	await get_tree().process_frame


## 可見範圍：附近的看得到、遠的看不到但照樣活動，追丟了會停，試走用的開關有作用
func _sight() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var view: Node = load("res://scenes/world_map.tscn").instantiate()
	add_child(view)
	var w: WorldState = view.world
	var me := w.player()
	me["inside"] = ""
	me["pos"] = WorldState.gate(WorldDefs.settlement("a_town"))
	var foe := w.party("lord_b_castle_lake")
	foe["inside"] = ""
	var r := WorldState.sight(me)
	chk("比領主看到你的距離遠", r > WorldDefs.LORD_SIGHT * WorldDefs.stretch and WorldDefs.FAR_FROM_PLAYER * WorldDefs.stretch > r * WorldDefs.SIGHT_KEEP)
	var shown := func(d: float) -> bool:
		foe["pos"] = me["pos"] + Vector2(d, 0)
		view.look(me["pos"])
		var n := 0
		var t0 := Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 20000 and not (view._nodes.has(foe["id"]) and view._nodes[foe["id"]].visible) and (n < 5 or view.sees(foe)):
			await get_tree().process_frame
			n += 1
		return view._nodes.has(foe["id"]) and view._nodes[foe["id"]].visible
	chk("範圍外看不到", not await shown.call(r + 1.0))
	chk("走進範圍就出現", await shown.call(r - 1.0))
	chk("在邊緣不會閃", await shown.call(r * WorldDefs.SIGHT_KEEP - 0.5))
	w.go_party(WorldDefs.PLAYER, foe["id"])
	await get_tree().process_frame
	chk("看得到就能追", me["go"]["kind"] == "party")
	foe["pos"] = me["pos"] + Vector2(r * 1.5, 0)
	for i in 3:
		await get_tree().process_frame
	chk("離開視線就停下、看不到、點不到", me["go"]["kind"] == "" and not view.sees(foe) and not view._nodes[foe["id"]].visible)
	view.sight_test = INF
	chk("試走：全部看得到", w.parties.all(func(p): return view.sees(p)) and not WorldState.save_far)
	view.sight_test = -1.0
	chk("試走：改回來", not view.sees(foe) and WorldState.save_far)
	view.free()


## 背景預讀：靠近敵軍會讀好，讀的正好是戰場要用的，走遠會放掉，做到一半開戰也不出錯
func _preload() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	GameConfig.hd_scene = GameConfig.art_mode == GameConfig.ArtMode.HD
	var w := WorldState.new_game()
	var me := w.player()
	me["inside"] = ""
	var pre := BattlePreload.new()
	for id in ["lord_b_wall_town", "lord_d_capital", "lord_c_castle_west"]:
		var foe := w.party(id)
		foe["inside"] = ""
		me["pos"] = foe["pos"] + Vector2(20, 0)
		var n := 0
		while n < 3000 and not (pre.party_ready(me) and pre.party_ready(foe)):
			pre.poll()
			pre.update(w, 0.016)
			await get_tree().process_frame
			n += 1
		chk("靠近%s，背景讀好" % foe["name"], n < 3000, "%d 幀" % n)
		pre.fight([me, foe])
		var held := BattlePreload._held.values()
		var b := WorldBattle.create(w, id)
		b.can_save = false
		GameConfig.begin_world_battle(b)
		var field: Battlefield = load("res://scenes/battlefield.tscn").instantiate()
		add_child(field)
		var used := field.battle.renderer._arts.filter(func(a): return a != null)
		var miss := used.filter(func(a): return not held.has(a))
		chk("戰場用到的圖都預讀了", miss.is_empty() and not used.is_empty(), "用到 %d 種，漏 %d 種" % [used.size(), miss.size()])
		field.free()
		GameConfig.end_world_battle()
	# 走到沒有敵軍的地方：只剩自己的
	for p in w.parties:
		if p != me:
			p["inside"] = "x"
	for i in 600:
		pre.poll()
		pre.update(w, 0.016)
		await get_tree().process_frame
	chk("走遠後放掉敵軍的圖", BattlePreload._held.size() == pre._needs(me).size(), "剩 %d 種" % BattlePreload._held.size())
	# 不停換對手、隨時打斷
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var foes := w.parties.filter(func(p): return WorldDefs.hostile(me["nation"], p["nation"]))
	for i in 25:
		var foe: Dictionary = foes[rng.randi() % foes.size()]
		for k in rng.randi_range(1, 20):
			pre.poll()
			pre.update(w, 0.2, foe["id"])
			await get_tree().process_frame
		if i % 3 == 0:
			pre.fight([me, foe])
			var good := true
			for a in BattlePreload._held.values():
				if a is SoldierArt and a.hd.layers.any(func(h): return h.color == null or h.normal == null):
					good = false
			if not good:
				chk("打斷後留著的圖都讀完了", false, foe["name"])
	pre.clear()
	chk("不停換對手、隨時打斷", BattlePreload._held.is_empty())


## 沿路每一步都不在山裡、水裡、牆裡
func _walk(w: WorldState) -> Array:
	var clean := true
	var t0 := w.ticks
	while w.player()["go"]["kind"] != "" and w.ticks - t0 < 600.0 / WorldState.TICK:
		w.tick()
		clean = clean and WorldDefs.grid.open_near(w.player()["pos"], 2.2) != Vector2.INF      # 轉角擦到不到一格不算
	return [(w.ticks - t0) * WorldState.TICK, clean]


## 路線有沒有經過某個入口附近
func _through(from: Vector2, path: PackedVector2Array, at: Vector2) -> bool:
	for q in path:
		if at.distance_to(Geometry2D.get_closest_point_to_segment(at, from, q)) < 27.0:      # 最寬的山口約 30 單位
			return true
		from = q
	return false


func _five() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var g := WorldDefs.grid
	var w := WorldState.new_game()
	for p in w.parties:                        # 先讓領主都待在城裡，不要干擾走路的檢查；領主另外檢查（five_lords）
		p["rest"] = 1 << 30
	var me := w.player()
	var caps := WorldDefs.settlements.filter(func(s): return s["capital"])
	chk("五個首都、E 國第二城與谷口城堡", caps.size() == 5 and not WorldDefs.settlement("e_town").is_empty() and WorldDefs.settlement("e_castle")["kind"] == "castle")
	for s in WorldDefs.settlements:
		chk("%s 在 %s 國境內、門口走得到" % [s["name"], s["nation"]], g.nation_at(s["at"]) == s["nation"] and not g.blocked(WorldState.gate(s)))
		chk("%s 有領主" % s["name"], not WorldDefs.lords_at(s["id"]).is_empty())
		if not s["capital"]:
			var cap: Dictionary = caps.filter(func(c): return c["nation"] == s["nation"])[0]
			me["pos"] = WorldState.gate(cap)
			var way := g.find_path(WorldState.gate(cap), WorldState.gate(s))
			chk("%s → %s" % [cap["name"], s["name"]], not way.is_empty(), "%.1f 天" % (WorldState.path_hours(me, way) / 24.0))
	chk("67 座城、94 座村莊", WorldDefs.settlements.size() == 67 and WorldDefs.villages.size() == 94)
	var lost: Array = []
	for v in WorldDefs.villages:
		var town := WorldDefs.settlement(v["town"])
		var near: Array = WorldDefs.settlements.map(func(s): return [(s["at"] as Vector2).distance_to(v["at"]), s["id"]])
		if g.nation_at(v["at"]) != town["nation"] or g.blocked(WorldState.gate(v)) or near.min()[1] != town["id"] \
				or g.find_path(WorldState.gate(town), WorldState.gate(v)).is_empty() or WorldDefs.lords_at(v["id"]).is_empty():
			lost.append(v["name"])
	chk("每座村莊都在自己國家、走得到、離所屬的據點最近、有領主", lost.is_empty(), "、".join(lost))
	chk("每座據點與村莊都有對應的實景", (WorldDefs.settlements + WorldDefs.villages).all(func(s): return s["scene"] in TownLayouts.FILES))
	w.go_town(WorldDefs.PLAYER, "a_village_mill")
	_walk(w)
	chk("自己的村莊走得到，停在村外", me["inside"] == "" and me["pos"].distance_to(WorldDefs.settlement("a_village_mill")["at"]) < WorldDefs.VILLAGE_REACH + 0.5)
	w.events.clear()
	_check_lord_battle()
	chk("77 位領主，一座據點或村莊最多一位住", WorldDefs.FIVE_LORDS.size() == 77 and WorldDefs.parties.size() == 78 and w.parties.map(func(p): return p["id"]).all(func(id): return w.parties.filter(func(q): return q["id"] == id).size() == 1))
	chk("領主的駐地、國籍都對得上", WorldDefs.FIVE_LORDS.all(func(l): return WorldDefs.settlement(l["seat"]).get("nation", "") == l["nation"]))
	# 五個首都兩兩之間：路線時間，並實際走其中五段
	var slow := 0
	for i in caps.size():
		for j in range(i + 1, caps.size()):
			var a := WorldState.gate(caps[i])
			var t0 := Time.get_ticks_usec()
			var path := g.find_path(a, WorldState.gate(caps[j]))
			slow = maxi(slow, Time.get_ticks_usec() - t0)
			me["pos"] = a
			var plan := WorldState.path_hours(me, path)
			var real := -1.0
			var good := not path.is_empty()
			if j == i + 1 or (i == 0 and j == 4):
				w.go_town(WorldDefs.PLAYER, caps[j]["id"])
				var r := _walk(w)
				real = r[0]
				good = good and r[1] and me["pos"].distance_to(WorldState.gate(caps[j])) < 0.5 and absf(real - plan) < maxf(2.0, plan * 0.05)
			chk("%s → %s" % [caps[i]["name"], caps[j]["name"]], good, "%.1f 天%s" % [plan / 24.0, "（實走 %.1f 天）" % (real / 24.0) if real >= 0.0 else ""])
	chk("找路不會卡住畫面", slow < 100000, "最慢 %.0f 毫秒" % (slow / 1000.0))
	# 入口：C 只有西南口與東南寬口，E 只有西與東北兩個；用「堵住全部入口就走不到」驗證沒有別的缺口
	var spot := {}
	for p in g.info["places"]:
		spot[p["name"]] = WorldGrid.vec(p["at"])
	var at := func(id: String) -> Vector2: return WorldState.gate(WorldDefs.settlement(id))
	var north: Vector2 = spot["伊斯卡爾西南入口"] + Vector2(-6, 20)
	chk("B 國北境 → C 走西南入口", g.nation_at(north) == "b" and _through(north, g.find_path(north, at.call("c_capital")), spot["伊斯卡爾西南入口"]))
	# 東南寬口：C 國從首都南邊的山到東邊海岸，跟 A、E、D 交界一路排開的點
	var east := [Vector2(1368, 278), Vector2(1395, 292), Vector2(1425, 306), Vector2(1450, 335), Vector2(1550, 330), Vector2(1572, 290), Vector2(1590, 255)] \
		.map(func(p): return Vector2((p.x - 204.0) / 2.0 - 424.0, (p.y + 10.0) / 2.0 - 250.0) * 1.5)
	var home: Vector2 = at.call("b_capital")
	var goal: Vector2 = at.call("c_capital")
	var pass_at: Vector2 = spot["伊斯卡爾西南入口"]
	var best := g.path_cost(home, g.find_path(home, goal))
	var own := g.path_cost(home, g.find_path(home, pass_at)) + g.path_cost(pass_at, g.find_path(pass_at, goal))
	chk("B 國首都 → C 國首都走自己的西南山口不會吃虧", own < best * 1.03, "山口／最快 = %.3f" % (own / best))
	for id in ["a_capital", "d_capital"]:
		var way := g.find_path(at.call(id), at.call("c_capital"))
		chk("%s → C 直接走東南寬口，不經過 B" % id, east.any(func(q): return _through(at.call(id), way, q)) and not _through(at.call(id), way, spot["伊斯卡爾西南入口"]))
	chk("森林地形有出現", range(0, 40000, 7).any(func(i): return g.type_at(Vector2(i % 1200 - 600, i / 1200 * 20 - 330)) == BattleTerrain.Type.FOREST))
	chk("A → E 走西谷口", _through(at.call("a_capital"), g.find_path(at.call("a_capital"), at.call("e_capital")), spot["艾森哈特西谷口"]))
	chk("D → E 走東北谷口", _through(at.call("d_capital"), g.find_path(at.call("d_capital"), at.call("e_capital")), spot["艾森哈特東北谷口"]))
	var west := Vector2(-450, 0)
	var gates: Array = []
	for e in g.info["walls"]:
		gates.append_array(e["gates"].map(func(q): return WorldGrid.vec(q["at"])))
	chk("長城北段兩個關口、南段一個", gates.size() == 3)
	chk("境外 → B 走關口", gates.any(func(q): return _through(west, g.find_path(west, at.call("b_capital")), q)))
	var bridges: Array = g.info["bridges"].filter(func(b): return b["big"]).map(func(b): return WorldGrid.vec(b["at"]))
	_shut([spot["伊斯卡爾西南入口"]] + east, "C 國", at.call("c_capital"), at.call("a_capital"))
	_shut([spot["艾森哈特西谷口"], spot["艾森哈特東北谷口"]], "E 國", at.call("e_capital"), at.call("a_capital"))
	_shut(gates, "長城", west, at.call("b_capital"))
	_shut(bridges + [spot["伊斯卡爾西南入口"]], "大河與湖", at.call("b_capital"), at.call("a_capital"))
	# 點在海裡、山裡、湖裡
	me["pos"] = at.call("a_capital")
	chk("點大海走不到、軍隊不動", not w.go_point(WorldDefs.PLAYER, Vector2(570, 345)) and me["go"]["kind"] == "")
	# 追軍隊、撤退、存讀檔
	var foe := w.party("lord_b_castle")
	foe["inside"] = ""
	foe["rest"] = 0
	foe["pos"] = at.call("e_capital")
	w.go_party(WorldDefs.PLAYER, foe["id"])
	for i in 400:
		w.tick()
	foe["pos"] = at.call("a_capital") + Vector2(20, 20)      # 目標跑到別處：要重新找路
	for i in 137:
		w.tick()
	chk("存檔", w.save_json(tmp_path))
	var v := WorldState.load_json(tmp_path)
	chk("讀檔後狀態相同", v != null and v.to_dict() == w.to_dict())
	w.events.clear()
	var r := _walk(w)
	chk("追上換過位置的軍隊", r[1] and w.events.any(func(e): return e["kind"] == "meet") and me["pos"].distance_to(foe["pos"]) <= WorldDefs.CONTACT + 0.5)
	if v != null:
		_walk(v)
		chk("讀檔後走完仍相同", v.to_dict() == w.to_dict())
	me["pos"] = at.call("e_castle")
	w.step_back(WorldDefs.PLAYER, WorldDefs.RETREAT_DIST)
	chk("撤退不會退進山裡、水裡", not g.blocked(me["pos"]))
	WorldDefs.use(WorldDefs.AB)
	chk("不同地圖的存檔不會混用", WorldState.load_json(tmp_path) == null)


## 五國領主自己跑 60 天：每位都在活動、不穿山過水、沒有卡住；打輸的退回自己的據點；中途存讀檔後結果相同
func _five_lords() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var w := WorldState.new_game()
	while WorldLords.warm(w):
		pass
	chk("%d 位領主都在自己的駐地開局" % (w.parties.size() - 1), w.parties.size() == WorldDefs.FIVE_LORDS.size() + 1
		and w.parties.all(func(p): return p["id"] == WorldDefs.PLAYER or WorldDefs.settlement(p["inside"])["nation"] == p["nation"]))
	w.go_town(WorldDefs.PLAYER, "a_capital")
	w.player()["inside"] = "a_capital"
	var last := {}
	var still := {}
	var walked := {}
	var fought := {}
	var big := 0                               # 同一場交戰最多幾支軍隊
	var worst := 0.0
	var wait := 0.0
	var camped := 0.0
	var army := {}
	var out := {}
	var wet := 0
	var good := true
	var slow := 0
	var v: WorldState = null
	for t in int(60 * 24 / WorldState.TICK):
		var t0 := Time.get_ticks_usec()
		w.tick()
		slow += Time.get_ticks_usec() - t0
		if v != null:
			v.tick()
		elif t > 14400 and not w.fights.is_empty() and not w.sieges.is_empty() and not w.owners.is_empty() and w.campaigns.any(func(c): return int(c["march"]) >= 0):
			w.save_json(tmp_path)
			v = WorldState.load_json(tmp_path)
		w.events.clear()
		for f in w.fights:
			fought[w.party(f["a"])["nation"]] = true
			fought[w.party(f["b"])["nation"]] = true
			big = maxi(big, WorldFight.side(f, 0).size() + WorldFight.side(f, 1).size())
		for p in w.parties:
			if p["id"] == WorldDefs.PLAYER or WorldTribes.has(p["nation"]):      # 境外部落見 _raids
				continue
			var id: String = p["id"]
			var gone: float = (p["pos"] as Vector2).distance_to(last.get(id, p["pos"]))
			walked[id] = float(walked.get(id, 0.0)) + gone
			still[id] = float(still.get(id, 0.0)) + WorldState.TICK if gone == 0.0 and p["inside"] == "" and p["fight"] == "" and p["siege"] == "" and not WorldSiege.storming(w, p) else 0.0      # 在城外幫守軍打攻城戰的不算停住
			var with := not WorldCampaign.of(w, id).is_empty()
			if with != bool(army.get(id, false)):      # 剛加入或離開大軍：重新算
				army[id] = with
				still[id] = 0.0
			if with:                               # 等國王的大軍到齊、出發、輪到自己打
				camped = maxf(camped, still[id])
			elif p["plan"] == "relief":            # 到了城外，等先到的友軍打完
				wait = maxf(wait, still[id])
			else:
				worst = maxf(worst, still[id])
			last[id] = p["pos"]
			if p["inside"] == "":
				wet += int(WorldDefs.grid.open_near(p["pos"], 2.25) == Vector2.INF)      # 擦到山腳一點點不算
			else:
				good = good and WorldSiege.nation(w, WorldDefs.settlement(p["inside"])) == p["nation"]
			good = good and _heads(p) <= WorldState.count(p, "cap") and (p["fight"] == "" or p["fight"] in _foes_of(w, id))
	for p in w.parties:                        # 只有村莊的小領主平時待在村裡
		if p["village"]:
			out[p["id"]] = walked[p["id"]] > 0.0
			walked.erase(p["id"])
	chk("每位有城的領主都有出門巡邏", walked.size() == 64 and walked.values().all(func(d): return d > 200.0), "走最少的 %.0f 單位" % walked.values().min())
	chk("國王召集時小領主有出門", out.values().has(true), "%d 位" % out.values().count(true))
	chk("一起行動的領主會一起打", big > 2, "最多 %d 支" % big)
	chk("五國都有領主交戰過", fought.has_all(["a", "b", "c", "d", "e"]), str(fought.keys()))
	chk("沒有領主走進山裡、水裡", wet == 0, "%d 步" % wet)
	chk("沒有領主卡在野外", worst <= 2.0 and wait <= 12.0 and camped <= WorldDefs.CALL_GATHER + 24.0, "最久停 %.1f 小時，解圍時最久等 %.1f 小時，跟著大軍最久等 %.1f 小時" % [worst, wait, camped])
	chk("人數、據點、交戰對象沒有錯亂", good)
	chk("交戰、圍城、易主、大軍行軍途中存讀檔，跑完仍相同", v != null and v.to_dict() == w.to_dict())
	chk("記住的人數跟名冊一致", w.parties.all(func(p):
		var s := WorldState.sums(p).duplicate()
		WorldState.changed(p)
		return s == WorldState.sums(p)))
	chk("四倍速時每秒計算不超過 0.1 秒", slow / 28800.0 * 80.0 < 100000.0, "%.0f 毫秒" % (slow / 28800.0 * 0.08))


## 把這些入口都堵住，兩邊就不該再走得通（證明沒有漏掉的缺口）
func _shut(spots: Array, what: String, a: Vector2, b: Vector2) -> void:
	var g := WorldGrid.open(WorldDefs.FIVE)
	for s in spots:
		for y in range(-9, 10):
			for x in range(-9, 10):
				var c := g._cell(s) + Vector2i(x, y)
				if Vector2(x, y).length() <= 9.0 and g._astar.is_in_boundsv(c):
					g._astar.set_point_solid(c)
	chk("%s堵住已知通道就走不到，沒有別的缺口" % what, g.find_path(a, b).is_empty())


func _travels() -> void:
	var w := WorldState.new_game()
	var me := w.player()
	chk("玩家開局 80 人", WorldState.count(me, "n") == 80 and w.parties.size() == 6)
	var far := WorldDefs.size * 0.5
	for c in [Vector2(-far.x, -far.y), Vector2(far.x, -far.y), Vector2(far.x, far.y), Vector2(-far.x, far.y)]:
		w.go_point(WorldDefs.PLAYER, c)
		var h := _travel(w)
		chk("走到角落 %s" % c, h > 0.0 and me["pos"].is_equal_approx(WorldDefs.clamp_to_map(c)), "%.1f 小時" % h)
	for s in WorldDefs.settlements:
		w.go_town(WorldDefs.PLAYER, s["id"])
		var h := _travel(w)
		var own: bool = s["nation"] == "a"
		chk("走到%s（%s）" % [s["name"], "進城" if own else "敵方，停在城外"], h > 0.0 and (me["inside"] == s["id"]) == own, "%.1f 小時" % h)
	# 五種區域都有出現的地形、速度倍率有套用
	me["inside"] = ""
	me["pos"] = Vector2(-80, 60)
	var plain := WorldState.speed(me)
	for r in [[Vector2(-44, 34), BattleTerrain.Type.FOREST], [Vector2(-62, -48), BattleTerrain.Type.HILLS], [Vector2(4, 0), BattleTerrain.Type.RIVER]]:
		me["pos"] = r[0]
		chk("%s的速度" % BattleTerrain.TYPE_NAMES[r[1]], WorldDefs.terrain_at(r[0]) == r[1] and is_equal_approx(WorldState.speed(me), plain * WorldDefs.TERRAIN_SPEED[r[1]]))
	# 補兵與傷兵
	for r in me["troops"]:
		var lost := int(r["n"]) / 2
		r["n"] -= lost
		r["w"] = lost / 2
	var n0 := WorldState.count(me, "n")
	var w0 := WorldState.count(me, "w")
	for i in int(12.0 / WorldState.TICK):
		w.tick()
	chk("野外不補兵、傷兵慢慢好", WorldState.count(me, "n") > n0 and WorldState.count(me, "n") + WorldState.count(me, "w") == n0 + w0)
	w.go_town(WorldDefs.PLAYER, "a_city")
	_travel(w)
	var t0 := w.ticks
	while WorldState.count(me, "n") < 80 and w.ticks - t0 < 400.0 / WorldState.TICK:
		w.tick()
	var same := true
	for r in me["troops"]:
		same = same and r["n"] == r["cap"] and r["w"] == 0
	chk("進城補回原本編成，沒有超過", same, "%.0f 小時" % ((w.ticks - t0) * WorldState.TICK))
	# 追軍隊
	w.events.clear()
	var prey := w.party("b_lord1")             # 前面過了幾千小時，他可能剛打輸在城裡補兵：補滿、放到野外、不追人
	for r in prey["troops"]:
		r["n"] = r["cap"]
		r["w"] = 0
	WorldState.changed(prey)
	prey["inside"] = ""
	prey["rest"] = 0
	prey["skip"] = w.ticks + int(200.0 / WorldState.TICK)
	var from: Vector2 = prey["pos"]
	w.go_party("b_lord1", "b_lord2")
	w.go_party(WorldDefs.PLAYER, "b_lord1")
	_travel(w)
	var met := false
	for e in w.events:
		met = met or (e["kind"] == "meet" and e["party"] == WorldDefs.PLAYER and e["id"] == "b_lord1")
	chk("追上移動中的軍隊", met and prey["pos"] != from and me["pos"].distance_to(prey["pos"]) <= WorldDefs.CONTACT + 0.5)
	# 存讀檔：走到一半、有傷兵時存
	w.go_town(WorldDefs.PLAYER, "a_castle")
	me["troops"][0]["n"] -= 3
	me["troops"][0]["w"] += 3
	for i in 137:
		w.tick()
	chk("存檔", w.save_json(tmp_path))
	var v := WorldState.load_json(tmp_path)
	chk("讀檔後狀態相同", v != null and v.to_dict() == w.to_dict())
	if v != null:
		for i in 3000:
			w.tick()
			v.tick()
		chk("讀檔後再跑 150 小時仍相同", v.to_dict() == w.to_dict() and w.player()["inside"] == "a_castle")
	# 舊存檔裡已經拿掉的兵種（2026-12-24 長戟兵）：併進接手兵種那一列
	var old := w.to_dict()
	old["parties"][0]["troops"] = [{"loadout": "tt:b:b_heavy_spear", "unit": 0, "cap": 8, "n": 7, "w": 1}, {"loadout": "tt:b:b_halberd", "unit": 0, "cap": 6, "n": 4, "w": 2}]
	var mr: Array = WorldState.from_dict(old).parties[0]["troops"]
	chk("舊存檔的長戟兵併進重裝長槍兵", mr.size() == 1 and mr[0]["cap"] == 14 and mr[0]["n"] == 11 and mr[0]["w"] == 3, str(mr))
	chk("壞檔回傳 null", WorldState.from_dict({"version": 1, "ticks": 0, "parties": []}) == null)


## 領主本人上戰場：佔名冊一個位置，總人數不變；打完併回名冊，人數對得上
func _check_lord_battle() -> void:
	var bad: Array = []
	for l in WorldDefs.FIVE_LORDS:
		if not l.has("look"):
			continue
		var w := WorldState.new_game()
		var id := WorldDefs.lord_id(l)
		var foe := w.party(id)
		var n := WorldState.count(foe, "n")
		var b := WorldBattle.create(w, id)
		var rows: Array = b.setup.armies[1]
		var sum := 0
		for r in rows:
			sum += int(r["count"])
		if rows[0]["loadout"] != LordDefs.config_id(l["look"]) or sum != n:
			bad.append("%s 出場 %s，%d／%d 人" % [l["name"], rows[0]["loadout"], sum, n])
		# 只有領主倒下：名冊少一個人（變傷兵或陣亡）。不走 finish：打輸會休養幾天，其他領主又打起來
		var res: Array = []
		for r in rows:
			var down := 1 if LordDefs.is_lord(r["loadout"]) else 0
			res.append({"loadout": r["loadout"], "unit": r["unit"], "name": "", "start": r["count"], "dead": down, "fled": 0, "alive": int(r["count"]) - down})
		WorldBattle._fold_lord(foe, res)
		WorldBattle._settle(foe, res, 1.0, 1.0)
		if WorldState.count(foe, "n") != n - 1:
			bad.append("%s 打完剩 %d，應該 %d" % [l["name"], WorldState.count(foe, "n"), n - 1])
	chk("領主本人帶隊出戰，總人數不變、打完人數對得上", bad.is_empty(), "、".join(bad.slice(0, 6)))
