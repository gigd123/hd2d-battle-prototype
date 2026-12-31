extends Node
## 夥伴的檢查（不開畫面）：godot --headless --fixed-fps 60 --path . res://scenes/world_companions_check.tscn
## 後面加 -- rules（名冊、招募、職位、薪水、傷、存檔）、-- battle（真的帶進戰場、單挑）、-- view（視窗）可以只跑一部分。結尾 PASS／FAIL。

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[companions] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	var parts := OS.get_cmdline_user_args()
	if parts.is_empty() or "rules" in parts:
		_roster()
		_hiring()
		_roles()
		_money()
		_after()
		_wear()
	if parts.is_empty() or "battle" in parts:
		await _field()
		await _storm()
		await _duel()
	if parts.is_empty() or "view" in parts:
		await _view()
	print("[companions] ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)


func _new() -> WorldState:
	GameConfig.char_stats["knight"].reset_growth()
	var w := WorldState.new_game()
	w.eco["gold"] = 9000
	return w


func _roster() -> void:
	var w := _new()
	var n := {"novice": 0, "veteran": 0, "famous": 0}
	var homes := {}
	var bad := []
	for d in WorldCompanions.ROSTER:
		n[d["grade"]] += 1
		homes[d["nation"]] = int(homes.get(d["nation"], 0)) + 1
		var st := WorldCompanions.stats(w, d["id"])
		var lv: Array = {"novice": [1, 8], "veteran": [10, 14], "famous": [20, 20]}[d["grade"]]
		var free: Array = {"novice": [0, 7], "veteran": [3, 4], "famous": [0, 4]}[d["grade"]]
		if st.level < lv[0] or st.level > lv[1] or st.points < free[0] or st.points > free[1] or st.points + st.total_points() != st.level - 1:
			bad.append([d["id"], st.level, st.points])
		for s in d["stages"]:
			if not TroopTree.faction((s[1] as String).get_slice(":", 0))["troops"].has((s[1] as String).get_slice(":", 1)):
				bad.append([d["id"], s])
		var kind := WorldCompanions.look(w, d["id"])
		if kind.begins_with("as:") and BakedSpriteSet.get_set(kind.get_slice(":", 1), true) == null:
			bad.append([d["id"], kind])
	chk("新人 4、老手 5、名將 3，承胤 3 位、其他四國各 2 位，境外部落 1 位", n == {"novice": 4, "veteran": 5, "famous": 3} and homes == {"a": 2, "b": 3, "f": 1, "c": 2, "d": 2, "e": 2})
	chk("等級、留給玩家的點、裝備、旅店裡的外型都對", bad.is_empty(), str(bad))
	# 走動
	var moved := {}
	var own := 0
	var all := 0
	for day in 60:
		w.ticks = int(day * 24.0 / WorldState.TICK)
		for id in WorldCompanions.loose(w):
			var at := WorldCompanions.where(w, id)
			moved[id] = moved.get(id, {})
			moved[id][at] = true
			if WorldCompanions.def(id)["grade"] != "famous":
				all += 1
				own += int(WorldDefs.settlement(at)["nation"] == w.player()["nation"])
	chk("名將待在同一座城，其他人會換城", moved.keys().all(func(id): return moved[id].size() == 1 if WorldCompanions.def(id)["grade"] == "famous" else moved[id].size() >= 5),
		"在自己國家的比例 %.0f%%" % (100.0 * own / all))


func _hiring() -> void:
	var w := _new()
	var cost := WorldCompanions.price(w, "a_colette")
	w.eco["gold"] = cost - 1
	chk("錢不夠請不動", not WorldCompanions.hire(w, "a_colette") and w.mates["on"].is_empty())
	w.eco["gold"] = 9000
	var pay := WorldEco.wages(w.player())
	var eat := WorldEco.eaters(w.player())
	var men := WorldEco.heads(w.player())
	for id in ["a_colette", "a_barnaby", "b_ahe", "b_pengjichu", "c_nisha", "c_talvi", "d_solveig", "e_hannes", "e_dietmar"]:
		WorldCompanions.hire(w, id)
	chk("九位都能一起帶，不佔部隊上限", w.mates["on"].size() == 9 and WorldEco.heads(w.player()) == men)
	chk("薪水、糧食算進去", WorldEco.wages(w.player()) > pay and WorldEco.eaters(w.player()) > eat, "軍餉 %d → %d" % [pay, WorldEco.wages(w.player())])
	chk("名將條件沒到不能加入", not WorldCompanions.hire(w, "b_qi") and WorldCompanions.duel_wait(w, "b_qi") != "" and not WorldCompanions.hire(w, "d_eskil"))
	w.eco["renown"] = 500
	GameConfig.char_stats["knight"].level = 10
	chk("聲望、等級到了可以單挑，還沒贏不能加入", WorldCompanions.duel_wait(w, "b_qi") == "" and not WorldCompanions.hire(w, "b_qi"))
	w.mates["won"].append("b_qi")
	w.mates["feat"] = 12
	w.eco["renown"] = 600
	GameConfig.char_stats["knight"].level = 12
	chk("騎兵不夠，達羅維克不肯來", not WorldCompanions.hire(w, "f_darovik"))
	_riders(w)
	chk("條件到齊就能加入", WorldCompanions.hire(w, "b_qi") and WorldCompanions.hire(w, "d_eskil") and WorldCompanions.hire(w, "f_darovik") and WorldCompanions.loose(w).is_empty())
	# 存檔
	WorldCompanions.spend(w, "a_barnaby", "engineering")
	w.mates["on"]["e_hannes"]["hurt"] = 50.0
	WorldCompanions.assign(w, "medicine", "b_ahe")
	WorldCompanions.leave(w, "c_nisha")
	var d: Dictionary = JSON.parse_string(JSON.stringify(w.to_dict()))
	var w2 := WorldState.from_dict(d)
	# 從沒存過的能力少幾個 0 的欄位，所以比讀回來再存一次的
	var w3 := WorldState.from_dict(w2.to_dict())
	chk("存檔讀回來一樣", JSON.stringify(w2.to_dict()["mates"]) == JSON.stringify(w3.to_dict()["mates"]) and w2.mates["on"].has_all(w.mates["on"].keys()) and w2.mates["on"]["e_hannes"]["hurt"] == 50.0
		and w2.mates["roles"] == w.mates["roles"] and w2.mates["off"].has("c_nisha") and w2.player()["mates_pay"] == w.player()["mates_pay"] and WorldCompanions.stats(w2, "a_barnaby").skill("engineering") == 7)
	d.erase("mates")
	chk("沒有夥伴的舊存檔讀得進來", WorldState.from_dict(d).mates["on"].is_empty() and WorldCompanions.rows().is_empty())


func _riders(w: WorldState) -> void:
	w.player()["troops"].append({"unit": 2, "loadout": "tt:a:a_light_cav", "n": 20, "w": 0, "cap": 20})
	WorldState.changed(w.player())


func _roles() -> void:
	var w := _new()
	chk("沒有夥伴用玩家自己的", WorldSkills.level("medicine") == 0 and WorldCompanions.helper("medicine") == -1)
	for id in ["a_barnaby", "b_ahe", "e_dietmar", "c_talvi"]:
		WorldCompanions.hire(w, id)
	chk("自動排最適合的人", WorldCompanions.assigned(w) == {"scouting": "c_talvi", "medicine": "e_dietmar", "supply": "", "engineering": "a_barnaby"} and WorldSkills.level("medicine") == 5, str(WorldCompanions.assigned(w)))
	WorldCompanions.assign(w, "medicine", "b_ahe")
	chk("可以指定人", WorldSkills.level("medicine") == 2)
	WorldCompanions.assign(w, "supply", "b_ahe")
	chk("一人一職，空出來的自動補", WorldSkills.level("medicine") == 5 and w.mates["roles"]["medicine"] == "" and WorldSkills.level("supply") == 0)
	WorldCompanions.assign(w, "medicine", "me")
	chk("可以指定玩家自己", WorldSkills.level("medicine") == 0)
	WorldCompanions.assign(w, "medicine", "")
	w.mates["on"]["e_dietmar"]["hurt"] = 24.0
	WorldCompanions.sync(w)
	chk("養傷時職位沒有加成，也不上場", WorldSkills.level("medicine") == 0 and not WorldCompanions.rows().any(func(r): return r["loadout"] == "cp:e_dietmar"), str(WorldSkills.level("medicine")))
	for i in int(30.0 / WorldState.TICK):
		w.ticks += 1
		WorldCompanions.tick(w)
	chk("傷養好了自動回到職位", not WorldCompanions.hurt(w, "e_dietmar") and WorldSkills.level("medicine") == 5)


func _money() -> void:
	var w := _new()
	for id in ["a_colette", "a_barnaby"]:
		WorldCompanions.hire(w, id)
	w.eco["gold"] = 0
	w.eco["late"] = 0
	var left := []
	for day in 5:
		w.eco["gold"] = 0
		WorldEco._pay(w)
		left.append(w.mates["on"].size())
	chk("連續三天發不出薪水開始離隊，貴的先走", left == [2, 2, 1, 0, 0], str(left))
	w.eco["gold"] = 9000
	chk("離隊的人可以再招，等級留著", WorldCompanions.hire(w, "a_barnaby") and WorldCompanions.stats(w, "a_barnaby").level == 12)


func _foe(w: WorldState) -> Dictionary:
	var foe := w.party("lord_b_castle_lake")
	foe["inside"] = ""
	foe["pos"] = w.player()["pos"] + Vector2(1, 0)
	return foe


func _after() -> void:
	var w := _new()
	for id in ["a_colette", "d_solveig"]:
		WorldCompanions.hire(w, id)
	w.player()["troops"][0]["n"] = 300
	WorldState.changed(w.player())
	var b := WorldBattle.create(w, _foe(w)["id"])
	b.can_save = false
	b.auto_resolve()
	chk("自動結算也有夥伴經驗", b.won() and b.report.any(func(l): return l.begins_with("夥伴經驗")) and WorldCompanions.stats(w, "a_colette").level > 1, " ／ ".join(b.report))


## 給夥伴換盔甲：行李進出、減傷、外觀、存檔
func _wear() -> void:
	var w := _new()
	w.mates["won"] = ["b_qi"]
	w.eco["renown"] = 500
	GameConfig.char_stats["knight"].level = 10
	for id in ["a_colette", "b_qi"]:
		WorldCompanions.hire(w, id)
	w.eco["goods"] = {"armor:plate:a": 1, "armor:mail:b": 1, "armor:helmet:a": 1, "armor:leather_cap": 1, "weapon:sword": 1}
	var own := WorldCompanions.look(w, "a_colette")
	chk("給盔甲、換一件舊的回到行李；武器、沒有的東西不能給", WorldCompanions.wear_item(w, "a_colette", "armor:mail:b") and WorldCompanions.wear_item(w, "a_colette", "armor:plate:a")
		and w.eco["goods"].get("armor:mail:b", 0) == 1 and not w.eco["goods"].has("armor:plate:a") and not WorldCompanions.wear_item(w, "a_colette", "weapon:sword")
		and not WorldCompanions.wear_item(w, "a_colette", "armor:plate:a"))
	WorldCompanions.wear_item(w, "b_qi", "armor:leather_cap")
	WorldCompanions.arm()
	var at := {}
	for l in range(UnitDefs.base_count(), UnitDefs.count()):
		var d := UnitDefs.get_def(l)
		at[d["id"]] = d
	var got: Dictionary = at["cp:a_colette"]
	chk("減傷照穿的算；直接寫減傷的兵種加減差額", absf(got["armor_reduce"] - 0.4) < 0.001 and absf(at["cp:b_qi"]["armor_reduce"] - (0.72 - 0.10)) < 0.001, "%.2f、%.2f" % [got["armor_reduce"], at["cp:b_qi"]["armor_reduce"]])
	chk("外觀跟著變，落馬、換武器也是同一身", got["look"] == "wear~look_a_militia_archer~face_a_colette+body_a_plate+hair_a_colette+tail_a_colette+quiver"
		and at.keys().filter(func(k): return k.begins_with("cp:b_qi")).all(func(k): return "body_own_b_qi+helm_a_leather_cap" in at[k]["look"]), str(got["look"]))
	chk("大廳、旅店裡看到的也是這一身", WorldCompanions.look(w, "a_colette").contains("body_a_plate") and own != WorldCompanions.look(w, "a_colette"))
	var v := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict())))
	chk("存檔記得給過的盔甲", v.mates["on"]["a_colette"]["wear"] == {"body": "armor:plate:a"} and v.mates["on"]["b_qi"]["wear"] == {"head": "armor:leather_cap"})
	WorldCompanions.unwear(w, "b_qi", "head")
	WorldCompanions.leave(w, "a_colette")
	chk("拿回來、離隊時盔甲都回到行李", w.eco["goods"] == {"armor:plate:a": 1, "armor:mail:b": 1, "armor:helmet:a": 1, "armor:leather_cap": 1, "weapon:sword": 1})


## 進一場戰場，回傳 [戰場, 夥伴 id → 士兵編號]
func _open(b: WorldBattle) -> Battlefield:
	b.can_save = false
	get_tree().paused = false                  # 上一場的結算畫面會停住時間
	GameConfig.begin_world_battle(b)
	var field: Battlefield = load("res://scenes/battlefield.tscn").instantiate()
	add_child(field)
	return field


func _run(field: Battlefield, secs: float, done := func(): return false) -> void:
	for i in int(secs * Engine.physics_ticks_per_second):
		if field.battle.winner != -1 or done.call():
			return
		await get_tree().physics_frame


func _team() -> WorldState:
	var w := _new()
	w.eco["renown"] = 900
	w.mates["feat"] = 20
	w.mates["won"] = ["b_qi"]
	GameConfig.char_stats["knight"].level = 12
	_riders(w)
	for d in WorldCompanions.ROSTER:
		WorldCompanions.hire(w, d["id"])
	w.player()["troops"][0]["n"] = 60
	WorldState.changed(w.player())
	return w


func _field() -> void:
	var w := _team()
	var had := UnitDefs.count()
	var foe := _foe(w)
	for r in foe["troops"]:
		r["n"] = ceili(int(r["n"]) * 0.3)
	WorldState.changed(foe)
	var b := WorldBattle.create(w, foe["id"])
	chk("夥伴的配置接在最後面", UnitDefs.count() > UnitDefs.base_count() and b.setup.armies[0].size() >= 12, "%d → %d 種" % [had, UnitDefs.count()])
	var field := _open(b)
	var bm := field.battle
	var c := bm.companions
	chk("十二位都上場，頭上有名字", c != null and c.at.size() == 12 and c._tags.size() == 12)
	if c == null:
		field.free()
		GameConfig.end_world_battle()
		return
	for i in c.at:
		var st: CharacterStats = c._stats[i]
		var want := TroopDefs.BASE_HP * WorldCompanions.TOUGH * st.hp_mult()
		if absf(bm.hp[i] - want) > 0.5:
			chk("%s 的血量" % c.at[i], false, "%.0f／%.0f" % [bm.hp[i], want])
	bm.issue_order(0, BattleManager.Order.CHARGE, Vector3.ZERO, Vector3.ZERO, BattleManager.MASK_ALL)
	await _run(field, 80.0)
	var hits := 0
	for st: CharacterStats in c._stats.values():
		hits += (st.battle.get("kill_tiers", []) as Array).reduce(func(n, v): return n + int(v), 0)
	chk("自己殺敵有記", hits > 0, "12 位共 %d 人；我方剩 %d、敵方剩 %d" % [hits, bm.alive_count[0], bm.alive_count[1]])
	print("[companions]     ", "\n                 ".join(c.summary_lines()))
	var down: Array = c.at.keys().filter(func(i): return bm.state[i] == BattleManager.State.DEAD and bm.fled[i] == 0).map(func(i): return c.at[i])
	var res := BattleResult.capture(bm)
	res.winner = 0
	b.finish(res)
	var hurt := WorldCompanions.ids(w).filter(func(id): return WorldCompanions.hurt(w, id))
	down.sort()
	hurt.sort()
	chk("倒下的人重傷，其他人沒事，沒有人死", hurt == down and w.mates["on"].size() == 12, str(hurt))
	print("[companions]     ", " ／ ".join(b.report))
	field.free()
	GameConfig.end_world_battle()


func _storm() -> void:
	var w := _team()
	w.player()["pos"] = WorldState.gate(WorldDefs.settlement("b_castle_lake"))
	w.player()["siege"] = "b_castle_lake"
	var field := _open(WorldBattle.create_siege(w, "b_castle_lake"))
	chk("攻城也都上場", field.battle.companions != null and field.battle.companions.at.size() == 12)
	await _run(field, 5.0)
	field.free()
	GameConfig.end_world_battle()


func _duel() -> void:
	for win in [true, false]:
		var w := _new()
		w.eco["renown"] = 500
		GameConfig.char_stats["knight"].level = 10
		var men := WorldEco.heads(w.player())
		var b := WorldDuel.challenge(w, "b_qi")
		var field := _open(b)
		var bm := field.battle
		if win:
			chk("單挑場上只有對手一個人", bm.count == 1 and bm.team[0] == 1 and bm.duel and UnitDefs.get_def(bm.lo[0])["name"] == "祁照野", "生命 %.0f" % bm.hp[0])
			await _run(field, 2.0)
			bm._damage_preknocked(0, 99999.0, Vector3.ZERO, BattleManager.Src.PLAYER)
			await _run(field, 3.0)
		else:
			var near := [999.0]
			await _run(field, 120.0, func():
				near[0] = minf(near[0], bm.pos[0].distance_to(field.player.global_position))
				return false)
			chk("對手會自己打過來，站著不動會輸", bm.winner == 1, "%.0f 秒，最近 %.1f 公尺" % [bm.battle_time, near[0]])
		await get_tree().process_frame
		if not b.done:
			b.finish(BattleResult.capture(bm))
		if win:
			chk("打贏就加入", bm.winner == 0 and w.mates["on"].has("b_qi"), " ／ ".join(b.report))
		else:
			chk("打輸沒加入、部隊沒有損失、過幾天才能再試", not w.mates["on"].has("b_qi") and WorldEco.heads(w.player()) == men and WorldCompanions.duel_wait(w, "b_qi") != "", " ／ ".join(b.report))
		field.free()
		GameConfig.end_world_battle()


func _view() -> void:
	var tree := get_tree()
	var map: Node3D = (load("res://scenes/world_map.tscn") as PackedScene).instantiate()
	await tree.process_frame
	tree.root.add_child(map)
	tree.current_scene = map
	for i in 5:
		await tree.process_frame
	var w: WorldState = map.world
	w.eco["gold"] = 3000
	var town := WorldCompanions.where(w, "a_colette")
	var again := func(): pass
	WorldQuestsUi.inn(map.ui, town, "", "work")
	_press(map.ui, "跟柯蕾特談談")
	_press(map.ui, "請對方加入")
	chk("從旅店招得到人", w.mates["on"].has("a_colette"))
	WorldCompanionsUi.show(map.ui)
	w.eco["goods"] = {"armor:mail:b": 1}
	_press(map.ui, "看能力")
	_press(map.ui, "換盔甲")
	_press(map.ui, "給對方穿")
	chk("視窗裡換得了盔甲", WorldCompanions.worn(w, "a_colette").get("body", "") == "armor:mail:b")
	_press(map.ui, "拿回來")
	_press(map.ui, "返回")
	_press(map.ui, "返回")
	_press(map.ui, "換人")
	_press(map.ui, "你自己")
	chk("職位換得了", w.mates["roles"].values().has("me"))
	WorldCompanionsUi.rumors(map.ui, again)
	for id in WorldCompanions.loose(w):
		WorldCompanionsUi.talk(map.ui, id)
	map.ui.close_menu()
	# 走進旅店，跟名將搭話、單挑、打輸回大地圖
	w.eco["renown"] = 500
	GameConfig.char_stats["knight"].level = 10
	town = WorldCompanions.where(w, "b_qi")
	w.player()["pos"] = WorldState.gate(WorldDefs.settlement(town))
	WorldVisit.enter(map, town, "inn")
	for i in 12:
		await tree.process_frame
	var room := tree.current_scene as RoomScene
	chk("名將在旅店裡", room != null and room.lay["npcs"].any(func(e): return e[1] == "祁照野"), "" if room == null else str(room.lay["npcs"].map(func(e): return e[1])))
	var who: Array = room.lay["npcs"].filter(func(e): return e[1] == "祁照野")
	if not who.is_empty():
		who[0][6].call()
		_press(RoomScene.visit.ui, "「跟我單挑")
		for i in 12:
			await tree.process_frame
		var field := tree.current_scene as Battlefield
		chk("從旅店進到單挑", field != null and field.battle.duel)
		if field:
			field.battle.player.dead = true
			for i in 30:
				await tree.process_frame
			chk("分出勝負", GameConfig.world_battle.done)
			tree.change_scene_to_file("res://scenes/world_map.tscn")
			for i in 12:
				await tree.process_frame
			chk("回到大地圖，沒有加入，記得要等幾天", not tree.current_scene.world.mates["on"].has("b_qi") and tree.current_scene.world.mates["retry"].has("b_qi"))


func _press(ui: WorldMapUi, text: String) -> void:
	for b: Button in ui._menu.find_children("*", "Button", true, false):
		if b.text.begins_with(text) and not b.disabled:
			b.pressed.emit()
			return
	chk("找得到按鈕「%s」" % text, false, str(ui._menu.find_children("*", "Button", true, false).map(func(b): return b.text)))
