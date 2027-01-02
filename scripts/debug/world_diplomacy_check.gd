extends Node
## 外交的檢查（不開畫面）：godot --headless --path . res://scenes/world_diplomacy_check.tscn
## 後面加 -- rules、-- run、-- view 可以只跑一部分。結尾 PASS／FAIL。
##   rules  開局關係、敵我判斷、停戰時戰鬥與圍城收掉、到期、國王的打算、玩家建議與破壞停戰、任務取消、舊存檔
##   run    領主自己跑 70 天：不交戰的兩國沒有互打、圍城，存讀檔後結果相同
##   view   關係表、跟國王談國事、走到停戰國據點、攻擊停戰國領主

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[world_diplomacy] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	WorldBonds._story = {}
	var parts := Array(OS.get_cmdline_user_args())
	if parts.is_empty() or "rules" in parts:
		_opening()
		_truce()
		_kings()
		_player()
		_old_save()
	if parts.is_empty() or "run" in parts:
		_run()
	if parts.is_empty() or "view" in parts:
		await _view()
	print("[world_diplomacy] ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)


func _near(w: WorldState, id: String, to: Vector2) -> Dictionary:
	var p := w.party(id)
	p["inside"] = ""
	p["pos"] = to
	return p


func _opening() -> void:
	var w := WorldState.new_game()
	chk("十組關係都排了，照字母順序", WorldDiplomacy.OPENING.size() == 10 and WorldDiplomacy.OPENING.keys().all(func(k): return k[0] < k[2]))
	chk("開局：A 打 B、D，D 也打 C，E 沒有戰事", WorldDiplomacy.wars(w, "a") == ["b", "d"] and WorldDiplomacy.wars(w, "c") == ["d"] and WorldDiplomacy.wars(w, "e").is_empty())
	chk("強盜、部落照舊是敵人，部落彼此不打", WorldDiplomacy.hostile(w, "a", "bandit") and WorldDiplomacy.hostile(w, "n", "b") and not WorldDiplomacy.hostile(w, "n", "m"))
	chk("沒有紀錄的新國家當作交戰", WorldDiplomacy.hostile(w, "a", "new") and not WorldDiplomacy.hostile(w, "new", "new"))
	WorldDiplomacy._sign(w, "a", "new", "peace")
	chk("新國家也能訂和約", not WorldDiplomacy.hostile(w, "new", "a"))
	var v := WorldState.new_game()
	WorldDiplomacy.declare(v, "b", "c")
	chk("和平改成交戰：雙方都不再算太平", WorldDiplomacy.hostile(v, "c", "b") and not v.diplomacy["calm"].has("b") and v.events[-1]["kind"] == "pact" and v.events[-1]["text"].contains("宣戰"), v.events[-1]["text"])


## 打到一半就停戰：野戰、攻城、召集、追擊全部收掉，玩家也撤圍
func _truce() -> void:
	var w := WorldState.new_game()
	var at: Vector2 = WorldState.gate(WorldDefs.settlement("b_castle_lake"))
	var a := _near(w, "lord_a_castle_cross", at + Vector2(0, 30))
	var b := _near(w, "lord_b_castle_palace", at + Vector2(1, 30))
	w._begin_fight(a, b)
	var s := WorldDefs.settlement("b_castle_lake")
	var q := _near(w, "lord_a_castle_bridge", at)
	WorldSiege.player_camp(w, s)
	WorldSiege._camp(w, q, s)
	WorldSiege.at(w, s["id"])["storm"] = true
	WorldSiege.at(w, s["id"]).merge({"clash": WorldClash.begin(1), "aid": [], "hurt": 0.0})
	var t := _near(w, "lord_a_castle_vine", at + Vector2(10, 10))
	t["go"] = {"kind": "party", "at": at, "id": b["id"]}
	var who := [w.party("lord_a_town"), w.party("lord_a_castle_moat")]
	WorldCampaign._call(w, "a", "attack", WorldDefs.settlement("b_castle"), "a_castle_bridge", who)
	var d := _near(w, "lord_d_castle_ring", at + Vector2(-20, 20))
	var a2 := _near(w, "lord_a_castle_bend", at + Vector2(-20, 21))
	w._begin_fight(d, a2)
	w.events.clear()
	WorldDiplomacy.make_truce(w, "a", "b")
	chk("停戰：打到一半的戰鬥停手，別場照打", w.fights.size() == 1 and a["fight"] == "" and b["fight"] == "" and a2["fight"] != "")
	chk("圍城撤走、玩家也是", w.sieges.is_empty() and q["siege"] == "" and w.player()["siege"] == "" and w.events[-1]["text"].contains("撤圍"), w.events[-1]["text"])
	chk("召集、追擊取消", w.campaigns.is_empty() and t["go"]["kind"] == "")
	chk("停戰後領主不追對方", WorldLords._enemies(w, t, 60.0).all(func(p): return p["nation"] != "b"))
	w.go_town(q["id"], s["id"])
	WorldSiege.arrive(w, q, s)
	chk("停戰後圍不成城，玩家也不行", w.sieges.is_empty() and WorldSiege.why_not(w, s) != "")
	w.ticks = int(WorldDiplomacy.pact(w, "a", "b")["until"])
	w.diplomacy["calm"]["b"] = w.ticks
	WorldDiplomacy.pact(w, "a", "b")["until"] = w.ticks
	WorldDiplomacy._expire(w, "a", "b")
	chk("到期沒人想打就和平", WorldDiplomacy.state(w, "a", "b") == "peace")
	# 沒有任何敵人的機動領主也有地方巡邏
	for n in ["b", "c", "d", "e"]:
		WorldDiplomacy._sign(w, "a", n, "peace")
	var f := w.party("lord_a_castle")
	chk("沒有敵國時機動領主在駐地附近巡邏", WorldLords._raid(w, f).is_empty() and WorldLords._beat(w, f).size() >= 2)


func _kings() -> void:
	var w := WorldState.new_game()
	chk("好戰的國王比較想打", WorldDiplomacy.war_wish(w, "a", "e") > WorldDiplomacy.war_wish(w, "c", "e") and WorldDiplomacy.war_wish(w, "d", "e") > WorldDiplomacy.war_wish(w, "e", "d"))
	chk("相隔太遠不會打", WorldDiplomacy.war_wish(w, "b", "d") < -500.0 and WorldDiplomacy.war_wish(w, "e", "b") < -500.0)
	var was := WorldDiplomacy.war_wish(w, "c", "a")
	w.owners["c_castle_east"] = {"nation": "a", "by": "lord_a_capital"}
	chk("據點被占走就更想打回來", WorldDiplomacy.war_wish(w, "c", "a") > was)
	var calm := WorldDiplomacy.peace_wish(w, "a", "b")
	WorldDiplomacy.battle(w, "b", "a", 12)
	chk("打輸的想談和、佔上風的不想", WorldDiplomacy.peace_wish(w, "a", "b") > calm and WorldDiplomacy.lead(w, "b", "a") == 12)
	chk("剛開戰談不成", not WorldDiplomacy.agree(w, "a", "b"))
	w.ticks = WorldDiplomacy._days(150)
	chk("打很久就談得成", WorldDiplomacy.agree(w, "a", "b") and WorldDiplomacy.agree(w, "b", "a"))
	w.bonds["king"] = true
	WorldDiplomacy._think(w, "a")
	WorldDiplomacy._think(w, "b")
	chk("玩家當國王時不替他決定", WorldDiplomacy.state(w, "a", "b") == "war")


func _player() -> void:
	var w := WorldState.new_game()
	var king := WorldBonds.king_id("a")
	w.eco["renown"] = 100
	chk("聲望不夠，國王不聽", WorldDiplomacy.why_not(w, "b", "peace").contains("聲望"))
	w.eco["renown"] = 400
	chk("停戰期間不能建議開戰", WorldDiplomacy.why_not(w, "c", "war").contains("停戰"))
	var said := WorldDiplomacy.suggest(w, "b", "peace")
	chk("剛開戰勸不動，會說原因", WorldDiplomacy.state(w, "a", "b") == "war" and said != "", said)
	chk("短時間不能再提", WorldDiplomacy.why_not(w, "d", "peace") != "")
	w.ticks = WorldDiplomacy._days(70)
	var v := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
	v.eco["renown"] = 2000
	v.bonds["me"][king] = 80
	chk("交情、聲望高，國王比較聽得進去", WorldDiplomacy.weight(v) > WorldDiplomacy.weight(w) + 20.0)
	said = WorldDiplomacy.suggest(v, "b", "peace")
	chk("打了 70 天，有份量的人勸得動", WorldDiplomacy.state(v, "a", "b") == "truce", said)
	WorldDiplomacy._sign(v, "a", "c", "peace")
	WorldDiplomacy._sign(v, "a", "d", "peace")
	v.ticks += WorldDiplomacy._days(20)
	said = WorldDiplomacy.suggest(v, "c", "war")
	chk("沒有戰事時勸得動國王開戰", WorldDiplomacy.hostile(v, "a", "c"), said)
	# 任務：打擊敵軍、攻下據點在停戰時取消，不算失敗
	w = WorldState.new_game()
	var rng := RandomNumberGenerator.new()
	w.player()["troops"][0]["n"] += 80
	var job := WorldQuests.make(w, "lord:" + king, "take", rng)
	chk("任務只叫你打交戰國", WorldDiplomacy.hostile(w, "a", WorldSiege.nation(w, WorldDefs.settlement(job["to"]))) and WorldQuests.make(w, "lord:" + king, "beat", rng)["to"] in ["b", "d"])
	WorldDiplomacy.make_truce(w, "a", "b")
	WorldDiplomacy.make_truce(w, "a", "d")
	chk("停戰後任務取消，也不再出這種任務", WorldQuests.dead(w, job) != "" and WorldQuests.make(w, "lord:" + king, "take", rng).is_empty() and WorldQuests.make(w, "lord:" + king, "beat", rng).is_empty(), WorldQuests.dead(w, job))
	# 破壞停戰
	w.eco["renown"] = 400
	var me := w.player()
	var foe := _near(w, "lord_b_castle_palace", me["pos"] + Vector2(1, 0))
	var pal := _near(w, "lord_a_castle_cross", me["pos"] + Vector2(-1, 0))
	chk("停戰國的領主不是敵人", not WorldDiplomacy.foes(w, me, foe) and WorldLords._enemies(w, foe, 30.0).is_empty())
	var b := WorldBattle.create(w, foe["id"], "", true)
	chk("被追上才還手不算破壞停戰", w.eco["renown"] == 400 and b.us == [me])
	b = WorldBattle.create(w, foe["id"])
	chk("攻擊停戰國：友軍不幫，扣聲望與好感", b.us == [me] and not pal in b.us and w.eco["renown"] == 360 and WorldBonds.of(w, foe["id"]) == WorldDiplomacy.BREAK_HIM
		and WorldBonds.of(w, king) == WorldDiplomacy.BREAK_KING and WorldBonds.of(w, "lord_b_capital") < 0 and WorldBonds.of(w, "lord_c_capital") == 0)
	chk("那一國的領主會追玩家，不追玩家的友軍", WorldDiplomacy.foes(w, foe, me) and not WorldDiplomacy.foes(w, foe, pal) and WorldDiplomacy.state(w, "a", "b") == "truce")
	chk("對方的國王記著", int(WorldDiplomacy.pact(w, "a", "b")["wrong"]["b"]) == 1)
	b.can_save = false
	b.auto_resolve()
	chk("戰報寫得出後果", b.report.any(func(l): return l.contains("停戰時攻擊")))
	w.ticks = WorldDiplomacy._days(40)
	chk("過一陣子氣就消了", not WorldDiplomacy.foes(w, foe, me))


func _old_save() -> void:
	var w := WorldState.new_game()
	w.ticks = WorldDiplomacy._days(50)
	var s := WorldDefs.settlement("c_castle_east")
	var p := _near(w, "lord_a_castle_north", WorldState.gate(s))
	w.sieges.append({"town": s["id"], "nation": "a", "since": w.ticks, "until": w.ticks + 1000, "storm": false})
	p["siege"] = s["id"]
	var d: Dictionary = JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true))
	d.erase("diplomacy")
	var v := WorldState.from_dict(d)
	chk("舊存檔從開局的關係算起，停戰國的圍城收掉", WorldDiplomacy.days_left(v, "a", "c") == 30 and v.sieges.is_empty() and v.party(p["id"])["siege"] == "")
	WorldDiplomacy.enabled = false
	chk("關掉外交就都是敵人", WorldDiplomacy.hostile(WorldState.new_game(), "c", "e"))
	WorldDiplomacy.enabled = true


func _run() -> void:
	var w := WorldState.new_game()
	w.player()["safe"] = 1 << 40
	w.player()["inside"] = "a_capital"
	w.diplomacy["pairs"]["a|b"]["since"] = -WorldDiplomacy._days(40)      # 早一點輪到談和
	var bad := 0
	var v: WorldState = null
	var news := 0
	for i in WorldDiplomacy._days(70):
		w.tick()
		news += w.events.filter(func(e): return e["kind"] == "pact").size()
		w.events.clear()
		if i % 20 == 0:
			for f in w.fights:
				bad += int(not WorldDiplomacy.hostile(w, w.party(f["a"])["nation"], w.party(f["b"])["nation"]))
			for g in w.sieges:
				bad += int(not WorldDiplomacy.hostile(w, g["nation"], WorldSiege.nation(w, WorldDefs.settlement(g["town"]))))
		if i == WorldDiplomacy._days(35):
			v = WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
		elif v != null:
			v.tick()
			v.events.clear()
	chk("70 天裡不交戰的兩國沒有互打、圍城", bad == 0 and news >= 3, "%d 次外交消息" % news)
	chk("存讀檔後接著跑，結果相同", v.to_dict() == w.to_dict())


func _press(view: Node, text: String) -> void:
	view.ui._menu.find_children("*", "Button", true, false).filter(func(b): return b.text.begins_with(text))[0].pressed.emit()


func _view() -> void:
	var view: Node = load("res://scenes/world_map.tscn").instantiate()
	add_child(view)
	await get_tree().process_frame
	var w: WorldState = view.world
	view.ui.show_diplomacy()
	chk("關係表打得開", view.ui.menu_open())
	await get_tree().process_frame
	_press(view, "關閉")
	w.eco["renown"] = 500
	var king := WorldBonds.king_id("a")
	WorldBondsUi.talk(view.ui, king)
	_press(view, "「我想談談")
	_press(view, "建議談和")
	chk("跟國王談過國事", w.diplomacy["asked"] == w.ticks)
	_press(view, "離開")
	_press(view, "離開")
	chk("離開會回到交談、再關掉", not view.ui.menu_open())
	w.events = [{"kind": "arrive", "party": WorldDefs.PLAYER, "id": "c_castle_east"}]
	view._read_events()
	chk("走到停戰國的據點：不能圍城", not view.ui.menu_open() and view.ui._toast.text.contains("不在交戰"), view.ui._toast.text)
	var foe := _near(w, "lord_c_castle_east", w.player()["pos"] + Vector2(2, 0))
	w.events = [{"kind": "meet", "party": WorldDefs.PLAYER, "id": foe["id"]}]
	view._read_events()
	_press(view, "攻擊對方")
	chk("停戰國的領主先交談，要打會說明後果", view.ui.foe == foe["id"] and view.ui._menu.find_children("*", "Label", true, false).any(func(l): return l.text.contains("友軍不會幫你")))
	_press(view, "離開")
	WorldDiplomacy.make_truce(w, "a", "d")
	view._read_events()
	chk("跟自己國家有關的會跳提示", view.ui._toast.text.contains("停戰"), view.ui._toast.text)
	await get_tree().process_frame
	view.ui.close_menu()
	view.free()
