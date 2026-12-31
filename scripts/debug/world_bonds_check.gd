extends Node
## 好感、性格、俘虜、招降的檢查（不開畫面）：godot --headless --path . res://scenes/world_bonds_check.tscn
## 後面加 -- rules、-- acts、-- run、-- view 可以只跑一部分。結尾 PASS／FAIL。劇情設定檔用假的，不讀真的那一份。
##   rules  性格名冊、增減、送禮、俘虜、招降條件、存讀檔；有真的劇情設定檔時，檢查裡面的代號與格式
##   acts   性格與交情影響行動：響應召集、約好友救援、遠近參戰、追擊、騷擾敵境
##   run    領主自己跑 60 天，中途有人投向別國，存讀檔後結果相同
##   view   視窗打得開、按鈕有作用

const BOSS := "lord_a_castle"              # 假的劇情設定裡用到的三位；玩家改當承胤那一邊的人
const MATE := "lord_a_castle_north"
const SWORN := "lord_a_castle_east"

var ok := true


func chk(what: String, good: bool, detail := "") -> void:
	ok = ok and good
	print("[world_bonds] %s %s%s" % ["OK " if good else "NG ", what, ("：" + detail) if detail != "" else ""])


func _ready() -> void:
	WorldDefs.use(WorldDefs.FIVE)
	_story_file()
	WorldBonds._story = {"ties": {"a_corwin|a_king": -30}, "recruit": {
		"a_grant": {"need": 70, "king": true, "cities": 3, "castles": 8, "lords": 12, "weak": true},
		"a_reynard": {"need": 60, "weak": true, "leader": "a_grant", "follow": 30, "crown_need": 95},
		"a_corwin": {"need": 50, "weak": true, "leader": "a_grant", "follow": 30, "sworn": true}}}
	var parts := Array(OS.get_cmdline_user_args())
	var all := not parts.any(func(a): return a in ["rules", "acts", "run", "view"])
	if all or "rules" in parts:
		_rules()
		_judge()
	if all or "acts" in parts:
		_acts()
	if all or "run" in parts:
		_run()
	if all or "view" in parts:
		await _view()
	print("[world_bonds] ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)


## 玩家與某支敵軍、友軍打一場，直接指定怎麼收場
func _fight(w: WorldState, foe: String, mates: Array, win: bool, retreat := false) -> WorldBattle:
	var me := w.player()
	for id in mates + [foe]:
		w.party(id)["inside"] = ""
		w.party(id)["pos"] = me["pos"] + Vector2(1, 0)
	var b := WorldBattle.create(w, foe)
	b.can_save = false
	var res := BattleResult.new()
	res.player_side = 0
	res.sides = [WorldFight.fresh(b.us), WorldFight.fresh(b.them)]
	if retreat:
		b.retreat(res)
	else:
		res.winner = 0 if win else 1
		b.finish(res)
	return b


## 把一國的據點給另一國，留下前 keep 座
func _give(w: WorldState, from: String, to: String, keep: int) -> void:
	var n := 0
	for s in WorldDefs.settlements:
		if s["nation"] == from:
			n += 1
			if n > keep:
				w.owners[s["id"]] = {"nation": to, "by": WorldBonds.king_id(to)}


func _rules() -> void:
	var w := WorldState.new_game()
	var ids := WorldDefs.FIVE_LORDS.map(func(l): return WorldDefs.lord_id(l))
	chk("77 位領主都有 1～2 種性格，名冊沒有多的", ids.all(func(id): return WorldBonds.nature(id).size() in [1, 2] and WorldBonds.nature(id).all(func(t): return WorldBonds.TRAITS.has(t)))
		and WorldBonds.NATURE.size() == 77 and WorldBonds.NATURE.keys().all(func(k): return WorldBonds.id_of(k) != ""))
	var keys: Array = WorldBonds.TIES.keys().map(func(k): return k.split("|")).reduce(func(a, k): return a + Array(k), [])
	for c in WorldBonds.CIRCLES:
		keys.append_array(c["with"])
	chk("圈子、交情裡的人都存在，鍵照字母順序", keys.all(func(k): return WorldBonds.NATURE.has(k)) and WorldBonds.TIES.keys().all(func(k): return k.get_slice("|", 0) < k.get_slice("|", 1)))
	var a := WorldBonds.id_of("a_edward")
	var b := WorldBonds.id_of("a_chris")
	var all: Array = []
	for i in ids.size():
		for k in range(i + 1, ids.size()):
			all.append(WorldBonds.base(ids[i], ids[k]))
	chk("兩邊看到的一樣；好友算朋友；五國沒有互相仇視的開局", WorldBonds.between(w, a, b) == WorldBonds.between(w, b, a) and WorldBonds.between(w, a, b) >= WorldBonds.FRIEND, "最低 %d、最高 %d" % [all.min(), all.max()])
	# 打仗
	var me := w.player()
	me["troops"] = [{"loadout": me["troops"][0]["loadout"], "unit": 0, "cap": 300, "n": 300, "w": 0}]
	var mate := "lord_a_castle_moat"
	var foe := "lord_b_castle_palace"          # 高傲
	var v := _fight(w, foe, [mate], true)
	chk("一起打贏加好感，打敗高傲的扣得多", v.us.size() == 2 and WorldBonds.of(w, mate) == WorldBonds.WON and WorldBonds.of(w, foe) == WorldBonds.BEAT_PROUD, v.report[-1])
	w.party(foe)["siege"] = "a_castle"
	_fight(w, foe, [mate], true)
	chk("打跑圍城的敵軍加更多", WorldBonds.of(w, mate) == WorldBonds.WON * 2 + WorldBonds.SAVED)
	var was := WorldBonds.of(w, mate)
	_fight(w, foe, [mate], false, true)
	chk("丟下友軍撤退扣好感", WorldBonds.of(w, mate) == was + WorldBonds.DESERTED)
	w.bonds["me"][mate] = WorldBonds.COLD
	me["inside"] = ""
	chk("討厭玩家的不來幫忙", _fight(w, foe, [mate], true).us.size() == 1)
	var caught := 0
	for i in 200:
		w.bonds["held"] = []
		w.ticks += 7
		for r in w.party(foe)["troops"]:
			r["n"] = 5
		_fight(w, foe, [], true)
		caught += w.bonds["held"].size()
	chk("俘虜機率", absf(caught / 200.0 - WorldBonds.CATCH) < 0.1, "%d／200" % caught)
	# 俘虜
	var fair := WorldBonds.id_of("b_wei")
	w.bonds["held"] = [foe, fair]
	w.bonds["me"][foe] = 0
	var gold: int = w.eco["gold"]
	WorldBonds.set_free(w, fair)
	WorldBonds.ransom(w, foe)
	chk("放走加好感，要贖金拿錢扣好感", w.bonds["held"].is_empty() and WorldBonds.of(w, fair) >= 14 and WorldBonds.of(w, foe) == -12 and w.eco["gold"] == gold + 400)
	# 送禮
	w = WorldState.new_game()
	w.eco["gold"] = 100000
	var greedy := WorldBonds.id_of("b_fang")
	chk("送禮：貪利的加得多，10 天內不再收", WorldBonds.gift(w, greedy, 1) == 8 and WorldBonds.gift(w, greedy, 1) == 0 and w.eco["gold"] == 99700)
	for i in 30:
		w.ticks += int(WorldBonds.GIFT_DAYS * 24.0 / WorldState.TICK)
		WorldBonds.gift(w, greedy, 2)
	chk("送禮有上限", WorldBonds.of(w, greedy) == WorldBonds.GIFT_TOP, WorldBonds.no_gift(w, greedy))
	# 淡掉
	WorldBonds.bump(w, a, b, 3)
	w.ticks = 0
	WorldBonds.tick(w)
	chk("領主之間的事會淡掉", WorldBonds.between(w, a, b) == clampi(WorldBonds.base(a, b) + 2, -100, 100))
	w.bonds["king"] = true
	var back := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
	chk("存讀檔相同，沒有這一份的舊存檔讀得進來", back.to_dict() == w.to_dict())
	var old := w.to_dict()
	old.erase("bonds")
	chk("舊存檔從零開始", WorldState.from_dict(JSON.parse_string(JSON.stringify(old))).bonds == WorldBonds.fresh())


func _why(w: WorldState, id: String) -> int:
	return WorldBonds.judge(w, id)["why"].size()


## 招降條件：玩家站在承胤那一邊，對象是瓦爾德馬克的領主
func _judge() -> void:
	var w := WorldState.new_game()
	w.player()["nation"] = "b"
	var plain := WorldBonds.id_of("a_clement")
	chk("一般領主好感不夠會拒絕，國王絕不", _why(w, plain) == 1 and not WorldBonds.recruit(w, plain) and w.party(plain)["nation"] == "a" and _why(w, WorldBonds.king_id("a")) == 1)
	var need: int = WorldBonds.judge(w, plain)["need"]
	chk("忠誠的比務實的難", WorldBonds.judge(w, WorldBonds.id_of("a_rupert"))["need"] >= need + 25, "%d" % need)
	# 衰弱：不到一半，而且丟過據點
	chk("艾森哈特本來就小，不算衰弱", not WorldBonds.weak(w, "e") and not WorldBonds.weak(w, "a"))
	_give(w, "a", "c", 9)
	chk("剛好一半還不算", not WorldBonds.weak(w, "a"), "%s 對 %s" % [WorldBonds.holdings(w, "a"), WorldBonds.holdings(w, "b")])
	_give(w, "a", "c", 8)
	chk("少於一半才算，招降變容易", WorldBonds.weak(w, "a") and WorldBonds.judge(w, plain)["need"] == maxi(need - 30, WorldBonds.NEED_RANGE.x))
	# 劇情條件：追隨者
	for id in [BOSS, MATE, SWORN]:
		w.bonds["me"][id] = 60
	chk("衰弱而且交情夠：兩位追隨者答應，主將還差稱王與交情", _why(w, MATE) == 0 and _why(w, SWORN) == 0 and _why(w, BOSS) == 2, "；".join(WorldBonds.judge(w, BOSS)["why"]))
	w.bonds["crowns"][BOSS] = "a"              # 自立為王（建國系統還沒做，借瓦爾德馬克當他的國家）
	chk("主將稱王：死忠的絕不，另一位要非常高的交情，本人要先滅國", _why(w, SWORN) == 1 and WorldBonds.judge(w, SWORN)["need"] == 0 and WorldBonds.judge(w, MATE)["need"] == 95 and _why(w, BOSS) == 1)
	w.bonds["me"][BOSS] = 80
	w.bonds["held"] = [BOSS]
	chk("俘虜了但國家還在，不行", _why(w, BOSS) == 1)
	w.bonds["crowns"][BOSS] = "gone"           # 一座據點都沒有的國家 = 被滅了
	chk("國滅、被俘、交情夠：可以", _why(w, BOSS) == 0)
	var v := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
	v.party(BOSS)["inside"] = ""
	v.bonds["held"] = []
	chk("沒被俘就不行", _why(v, BOSS) == 1)
	v.bonds["held"] = [BOSS]
	var fame: int = v.eco["renown"]
	WorldBonds.set_free(v, BOSS)
	var again := WorldState.from_dict(JSON.parse_string(JSON.stringify(v.to_dict(), "", true, true)))
	chk("亡國的君主放走：流亡、聲望增加，讀檔不會再出現", v.party(BOSS).is_empty() and v.eco["renown"] == fame + 200 and again.party(BOSS).is_empty() and v.bonds["held"].is_empty())
	# 主將投向玩家之後
	w.bonds["me"][MATE] = 30
	w.bonds["me"][SWORN] = 29
	chk("主將投向玩家：帶著部隊換邊，國籍、封地正確", WorldBonds.recruit(w, BOSS) and w.party(BOSS)["nation"] == "b" and w.bonds["held"].is_empty() and WorldSiege.nation(w, WorldDefs.settlement(w.party(BOSS)["inside"])) == "b")
	chk("他的人變得好招降，但還是要有交情", _why(w, MATE) == 0 and _why(w, SWORN) == 1)
	# 全部條件：主將沒稱王時
	w = WorldState.new_game()
	w.player()["nation"] = "b"
	w.bonds["me"][BOSS] = 70
	w.bonds["king"] = true
	_give(w, "a", "c", 8)
	chk("稱王、據點、領主、交情、對方衰弱都有：主將答應", _why(w, BOSS) == 0, "；".join(WorldBonds.judge(w, BOSS)["why"]))
	_give(w, "b", "c", 4)
	chk("據點不夠就不行", _why(w, BOSS) >= 2, "；".join(WorldBonds.judge(w, BOSS)["why"]))


## 真的那一份（不在版本庫裡，沒有就跳過）：只檢查格式，不印內容
func _story_file() -> void:
	var d := WorldBonds.story()
	if d.is_empty():
		print("[world_bonds] 沒有劇情設定檔，全部照一般規則")
		return
	var known := func(k): return WorldBonds.NATURE.has(k)
	var pairs: Array = d.get("ties", {}).keys().map(func(k): return k.split("|"))
	var rules: Dictionary = d.get("recruit", {})
	chk("劇情設定檔的代號與格式", pairs.all(func(k): return k.size() == 2 and known.call(k[0]) and known.call(k[1]) and k[0] < k[1])
		and rules.keys().all(known) and rules.values().all(func(r): return r.has("need") and (not r.has("leader") or known.call(r["leader"]))))


## 只剩這幾位在外面站好，其他領主全部待在城裡休養、不響應、不出門
func _only(at: Dictionary) -> WorldState:
	var w := WorldState.new_game()
	for n in WorldDefs.CALL_EVERY:
		w.calls[n] = 1 << 40
	for p in w.parties:
		if not at.has(p["id"]):
			p["rest"] = 1 << 30
			continue
		p["pos"] = at[p["id"]]
		p["inside"] = ""
	w.player()["pos"] = WorldState.gate(WorldDefs.settlement("a_capital"))
	return w


func _acts() -> void:
	var w := WorldState.new_game()
	var id := func(look): return WorldBonds.id_of(look)
	var c := func(look, town := ""): return WorldTemper.answer_chance(w, id.call(look), town)
	chk("響應出兵：國王、忠誠的一定來，好戰的比多疑的高很多", c.call("a_king") == 100 and c.call("a_rupert") == 100 and c.call("a_deane") >= c.call("a_corwin") + 40,
		"狄恩 %d、柯文 %d、海瑟 %d、艾許林 %d" % [c.call("a_deane"), c.call("a_corwin"), c.call("a_hesser"), c.call("a_ashlin")])
	chk("救援：溫厚的比出兵願意，貪利的比出兵不願意", c.call("a_ashlin", "a_town_port") > c.call("a_ashlin") and c.call("a_glenn", "a_town_silver") < c.call("a_glenn"))
	chk("好友的城一定來", c.call("a_chris", "a_castle_hunt") == 100 and WorldTemper.tie(w, id.call("a_chris"), "a_castle_hunt") == 1)
	var came := 0
	for i in 400:
		w.ticks = i * int(WorldTemper.ANSWER_DAYS * 24.0 / WorldState.TICK)
		came += int(WorldTemper.answers(w, id.call("a_corwin")))
	chk("實際來的次數符合機率", absf(came / 4.0 - c.call("a_corwin")) < 8.0, "%d／400" % came)
	w.ticks = 0
	var was := WorldBonds.between(w, id.call("a_corwin"), id.call("a_king"))
	var wall := WorldDefs.settlement("b_castle")
	WorldCampaign._call(w, "a", "attack", wall, "a_castle", [w.party(id.call("a_king")), w.party(id.call("a_deane"))], [id.call("a_corwin")])
	chk("沒來的：消息裡看得到，跟國王的交情變差", w.events[-1]["text"].contains("柯文男爵沒有響應") and WorldBonds.between(w, id.call("a_corwin"), id.call("a_king")) == was + WorldTemper.SNUB, w.events[-1]["text"])
	# 去敵境
	var raids := func(look): return WorldTemper.raid_count(WorldLords.def_of(w.party(id.call(look))))
	chk("好戰的多去、溫厚的不去；艾森哈特照樣不出國境", raids.call("a_deane") == 3 and raids.call("a_ashlin") == 0 and raids.call("b_qin") == 1 and raids.call("b_wei") == 0 and raids.call("e_konrad") == 0)
	# Ttt1619（Leo 2026-12-31）：召集一定來、也肯出國境；沒有召集就守在國內。跟部落領主比一般貴族好
	var ttt: String = id.call("c_ttt1619")
	var td := WorldLords.def_of(w.party(ttt))
	var abroad := WorldDefs.settlement("e_castle")
	chk("Ttt1619：召集一定到，平時不出國境", c.call("c_ttt1619") == 100 and c.call("c_ttt1619", "c_castle_east") == 100 and raids.call("c_ttt1619") == 0
		and WorldSiege._may_go(td, abroad, true) and not WorldSiege._may_go(td, abroad) and WorldLords._beat(w, w.party(ttt)).all(func(q): return WorldDefs.grid.nation_at(q) == "c"), "、".join(WorldTemper.habits(w, ttt)))
	var tribe := ["c_elin", "c_usha", "c_herold", "c_signe", "c_ulfar", "c_naima"]
	var warm := func(look): return tribe.reduce(func(n, k): return n + WorldBonds.base(id.call(look), id.call(k)), 0) / 6.0
	chk("Ttt1619 跟部落領主的交情比其他貴族好", ["c_haakon", "c_rodmar", "c_adalbert", "c_jorg", "c_anselm", "c_tibor", "c_herbert"].all(func(k): return warm.call("c_ttt1619") >= warm.call(k) + 8.0), "%.0f，哈康 %.0f" % [warm.call("c_ttt1619"), warm.call("c_haakon")])
	chk("Cheff 跟愛德華、克里斯是朋友", ["a_edward", "a_chris"].all(func(k): return WorldTemper.friends(w, id.call("a_cheff"), id.call(k))), "%d、%d" % [WorldBonds.base(id.call("a_cheff"), id.call("a_edward")), WorldBonds.base(id.call("a_cheff"), id.call("a_chris"))])
	# 境外部落、玩家、強盜照舊
	chk("沒有性格的不受影響", WorldTemper.rate(w.player(), "dare") == 1.0 and WorldTemper.answer_chance(w, WorldDefs.PLAYER) == 100)
	# 貓爪團：山貓的城堡被一支軍隊圍住，國王不會召集，好友自己約好去救
	var cape := WorldDefs.settlement("d_castle_cape")
	var foe: String = id.call("a_marshal")
	w = _only({foe: WorldState.gate(cape)})
	var pack: Array = ["d_jorn", "d_magnus", "d_folke", "d_torvald"].map(func(k): return id.call(k))
	for q in w.parties:
		if q["nation"] == "d":
			q["rest"] = 0
			q["stay"] = 1 << 30
	w.party(foe)["siege"] = cape["id"]
	w.sieges.append({"town": cape["id"], "nation": "a", "since": 0, "until": 1 << 30, "storm": false})
	WorldCampaign._pals(w)
	chk("好友約好去救", not WorldCampaign._relief(w, "d") and w.campaigns.size() == 1, "" if w.events.is_empty() else w.events[-1]["text"])
	chk("去的只有好友", not w.campaigns.is_empty() and w.campaigns[0]["who"].all(func(q): return q in pack))
	var v := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
	while not w.campaigns.is_empty() and w.ticks < 2000:
		w.tick()
		v.tick()
	chk("去救的路上存讀檔，結果相同", v.to_dict() == w.to_dict())
	chk("解圍成功", w.sieges.is_empty() and WorldSiege.nation(w, cape) == "d", "%.0f 小時" % w.hours())
	# 遠近參戰：25 單位外，好友來，普通交情的不來
	var at := WorldState.gate(WorldDefs.settlement("d_castle_wood")) + Vector2(0, 6)
	var lead: String = id.call("d_jorn")
	var spot := Vector2.INF
	for k in 16:
		var g := WorldDefs.grid.open_near(at + Vector2.from_angle(TAU * k / 16.0) * 24.0)
		if spot == Vector2.INF and g != Vector2.INF and at.distance_to(g) > 18.0 and at.distance_to(g) < 28.0 and WorldDefs.grid.clear(at, g):
			spot = g
	var pal: String = id.call("d_folke")
	var other: String = id.call("d_harvar")
	w = _only({lead: at, pal: spot, other: spot})
	var team := WorldFight.team(w, lead, at).map(func(q): return q["id"])
	chk("好友從遠一點的地方趕來一起打，普通交情的不來", spot != Vector2.INF and pal in team and not other in team)
	w.party(pal)["pos"] = at
	w.party(other)["pos"] = at
	WorldBonds.bump(w, lead, other, -100)
	team = WorldFight.team(w, lead, at).map(func(q): return q["id"])
	chk("討厭帶頭的，在旁邊也不幫", pal in team and not other in team)
	WorldBonds.bump(w, lead, pal, -200)
	chk("忠誠、正直的公私分明，照樣幫", pal in WorldFight.team(w, lead, at).map(func(q): return q["id"]))
	# 朋友被追：把握不夠時不會自己去打，但朋友被追就去
	var hunter: String = id.call("a_king")
	w = _only({lead: at, pal: spot, hunter: at.lerp(spot, 0.5)})
	w.party(hunter)["troops"][0]["n"] = 1
	WorldState.changed(w.party(hunter))
	for r in w.party(pal)["troops"]:
		r["n"] = int(r["n"] * 0.75)
	WorldState.changed(w.party(pal))
	var alone := WorldLords._chase(w, w.party(pal))
	w.go_party(hunter, lead)
	chk("朋友被追，去救", not alone and WorldLords._chase(w, w.party(pal)) and w.party(pal)["plan"] == "aid" and w.party(pal)["go"]["id"] == hunter)
	w.party(lead)["nation"] = "a"
	w.party(pal)["go"] = WorldState._no_go()
	w.party(hunter)["inside"] = "a_capital"
	chk("好友投向別國，不會主動打他", not WorldLords._chase(w, w.party(pal)))


func _run() -> void:
	var w := WorldState.new_game()
	for i in int(24.0 * 25.0 / WorldState.TICK):
		w.tick()
	var who: Array = w.parties.filter(func(p): return p["nation"] in ["b", "e"] and WorldBonds.is_lord(p["id"]) and p["fight"] == "" and not WorldSiege.storming(w, p) and p["id"] != WorldBonds.king_id(p["nation"])).slice(0, 8)
	who += w.parties.filter(func(p): return p["nation"] == "b" and p["village"]).slice(0, 1)
	for p in who:
		w.bonds["me"][p["id"]] = 100
		WorldBonds.recruit(w, p["id"])
	var over: Array = who.filter(func(p): return p["nation"] == "a")
	chk("各種領主（守城、機動、只有村莊）都能投向別國", over.size() == who.size() and who.any(func(p): return p["village"]), "%d 位" % over.size())
	var v := WorldState.from_dict(JSON.parse_string(JSON.stringify(w.to_dict(), "", true, true)))
	var slow := Time.get_ticks_usec()
	for i in int(24.0 * 35.0 / WorldState.TICK):
		w.tick()
	slow = Time.get_ticks_usec() - slow
	for i in int(24.0 * 35.0 / WorldState.TICK):
		v.tick()
	chk("又過 35 天：還是新國家的人、沒有卡在敵城、存讀檔結果相同", over.all(func(p): return p["nation"] == "a" and (p["inside"] == "" or WorldSiege.nation(w, WorldDefs.settlement(p["inside"])) == "a")) and v.to_dict() == w.to_dict(),
		"四倍速每秒計算 %.0f 毫秒" % (slow / (24.0 * 35.0 / WorldState.TICK) * 0.08))
	var them: Array = w.bonds["them"].values()
	chk("領主之間有增有減，沒有衝到底", not them.is_empty() and them.max() < 60 and them.min() > -60, "%d 對，%d～%d" % [them.size(), them.min(), them.max()])


func _press(view: Node, text: String) -> void:
	view.ui._menu.find_children("*", "Button", true, false).filter(func(b): return b.text.begins_with(text))[0].pressed.emit()


func _view() -> void:
	var view: Node = load("res://scenes/world_map.tscn").instantiate()
	add_child(view)
	await get_tree().process_frame
	var w: WorldState = view.world
	var id := "lord_b_castle_palace"
	w.eco["gold"] = 1000
	w.party(id)["inside"] = ""
	w.party(id)["pos"] = w.player()["pos"] + Vector2(6, 0)
	view.ui.show_encounter(id)
	_press(view, "交談")
	_press(view, "300")
	chk("遭遇時可以交談、送禮", WorldBonds.of(w, id) == 5 and w.eco["gold"] == 700)
	_press(view, "勸對方")
	chk("交情不夠會拒絕", w.party(id)["nation"] == "b" and view.ui.menu_open())
	_press(view, "離開")
	chk("離開交談回到遭遇視窗", view.ui.foe == id)
	view.ui.close_menu()
	w.bonds["held"] = [id]
	await get_tree().process_frame
	chk("有俘虜會跳出視窗，一定要選", view.ui.menu_open() and view.ui._locked)
	_press(view, "以禮相待")
	chk("放走之後好感增加", w.bonds["held"].is_empty() and WorldBonds.of(w, id) == 11 and not view.ui.menu_open())
	w.bonds["me"][id] = 100
	w.bonds["held"] = [id]
	await get_tree().process_frame
	_press(view, "勸對方")
	chk("俘虜答應投向你", w.party(id)["nation"] == "a" and not view.ui.menu_open())
	WorldBondsUi.in_town(view.ui, "a_capital")
	_press(view, w.party("lord_a_capital")["name"])
	chk("城裡找得到領主", view.ui.menu_open())
	for n in ["a", "b", "c", "d", "e"]:
		WorldBondsUi.roster(view.ui, n)
	await get_tree().process_frame
	view.ui.close_menu()
	view.free()
