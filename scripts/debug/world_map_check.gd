extends Node
## 大地圖檢查（不開畫面）：
##   godot --headless --path . res://scenes/world_map_check.tscn
##   後面加 -- travel、-- battles、-- lords 可以只跑一部分（三個可同時跑）
## 檢查：走遍四個據點與四個角落、地形速度、進城補兵、傷兵恢復、追上軍隊、存檔讀檔後狀態相同且接著跑也相同、
## 戰場接口的各種收場、領主自動跑 100 天。結尾 PASS／FAIL。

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
					for d in WorldDefs.PARTIES:
						if (e["text"] as String).begins_with(d["name"]):
							wins[d["nation"]] += 1
			w.events.clear()
			var tot := {"a": 0, "b": 0}
			for p in w.parties:
				if p["id"] == WorldDefs.PLAYER:
					continue
				tot[p["nation"]] += WorldState.count(p, "n")
				good = good and _heads(p) <= WorldState.count(p, "cap") and p["pos"] == WorldDefs.clamp_to_map(p["pos"])
				good = good and (p["fight"] == "" or w.party(p["fight"])["fight"] == p["id"])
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
	if parts.is_empty() or "travel" in parts:
		_travels()
	if parts.is_empty() or "battles" in parts:
		_battles()
	if parts.is_empty() or "lords" in parts:
		_lords()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
	print("[world_map] ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)


func _travels() -> void:
	var w := WorldState.new_game()
	var me := w.player()
	chk("玩家開局 80 人", WorldState.count(me, "n") == 80 and w.parties.size() == 6)
	var far := WorldDefs.SIZE * 0.5
	for c in [Vector2(-far.x, -far.y), Vector2(far.x, -far.y), Vector2(far.x, far.y), Vector2(-far.x, far.y)]:
		w.go_point(WorldDefs.PLAYER, c)
		var h := _travel(w)
		chk("走到角落 %s" % c, h > 0.0 and me["pos"].is_equal_approx(WorldDefs.clamp_to_map(c)), "%.1f 小時" % h)
	for s in WorldDefs.SETTLEMENTS:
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
	w.go_party("b_lord1", "b_lord2")
	w.go_party(WorldDefs.PLAYER, "b_lord1")
	_travel(w)
	var met := false
	for e in w.events:
		met = met or (e["kind"] == "meet" and e["party"] == WorldDefs.PLAYER and e["id"] == "b_lord1")
	chk("追上移動中的軍隊", met and me["pos"].distance_to(w.party("b_lord1")["pos"]) <= WorldDefs.CONTACT + 0.5)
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
