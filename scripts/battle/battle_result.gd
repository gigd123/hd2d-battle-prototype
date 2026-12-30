class_name BattleResult
extends RefCounted
## 一場戰鬥的戰果：誰贏、每一方每個兵種開場幾人、陣亡、逃離、存活幾人。
## 只讀 BattleManager，不影響戰鬥。結算畫面用它列各兵種傷亡；之後大地圖也用同一份把傷亡寫回軍隊名冊。
##
## 兵種用編成列的配置 id 記（"tt:a:a_spearman"、"spear_shield"），跟 BattleSetup.armies 的 loadout 相同：
## 落馬、盾破、彈藥用完、每人隨機配武器，都還是算原本那個兵種。同一方同兵種分成好幾列時合併成一筆。

## 0 藍、1 紅、2 平手、-1 還沒分出勝負
var winner := -1
var time := 0.0
## [藍, 紅]，每方是 [{"loadout", "unit", "name", "start", "dead", "fled", "alive"}]，照開場生成的順序。
## 玩家自己不是士兵，不在裡面；電腦主將是士兵，算在他所屬的兵種裡
var sides: Array = [[], []]
## 玩家陣營（-1 = 沒有玩家）、結束時是不是倒下、整場倒下幾次
var player_side := -1
var player_down := false
var player_deaths := 0
var player_kills := 0


static func capture(bm: BattleManager) -> BattleResult:
	var r := BattleResult.new()
	r.winner = bm.winner
	r.time = bm.battle_time
	if bm.player != null:
		r.player_side = bm.player.team
		r.player_down = bm.player.dead
		r.player_deaths = bm.player.deaths
		r.player_kills = bm.player.total_kills
	var at := [{}, {}]                      # 每方：配置編號 → 那一筆
	for i in bm.count:
		var t: int = bm.team[i]
		var l: int = bm.lo_troop[i]
		if not at[t].has(l):
			var d := UnitDefs.get_def(l)
			var row := {"loadout": str(d["id"]), "unit": int(bm.ut0[i]), "name": str(d["name"]),
				"start": 0, "dead": 0, "fled": 0, "alive": 0}
			at[t][l] = row
			r.sides[t].append(row)
		var e: Dictionary = at[t][l]
		e["start"] += 1
		if bm.state[i] != BattleManager.State.DEAD or (bm.waves != null and bm.waves.waits(i)):      # 還在場外等的援軍也活著
			e["alive"] += 1
		elif bm.fled[i] != 0:
			e["fled"] += 1
		else:
			e["dead"] += 1
	return r


## 一方某一欄的合計（"start"、"dead"、"fled"、"alive"）
func total(t: int, key: String) -> int:
	var n := 0
	for e in sides[t]:
		n += int(e[key])
	return n


func to_dict() -> Dictionary:
	return {"version": 1, "winner": winner, "time": time, "sides": sides.duplicate(true),
		"player_side": player_side, "player_down": player_down, "player_deaths": player_deaths}


## 純文字：每個兵種一行（結算的「複製結果」用）
func troop_lines() -> Array[String]:
	var out: Array[String] = []
	for t in 2:
		for e in sides[t]:
			if not BattleSetup.morale_on:
				out.append(Lang.t("{0}　{1}　開場 {2}　陣亡 {3}　存活 {4}", [BattleSetup.SIDE_NAMES[t], e["name"], e["start"], e["dead"], e["alive"]]))
				continue
			out.append(Lang.t("{0}　{1}　開場 {2}　陣亡 {3}　逃離 {4}　存活 {5}", [BattleSetup.SIDE_NAMES[t], e["name"], e["start"], e["dead"], e["fled"], e["alive"]]))
	return out
