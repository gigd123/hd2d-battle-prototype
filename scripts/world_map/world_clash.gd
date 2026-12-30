class_name WorldClash
extends RefCounted
## 電腦對電腦的交戰怎麼隨時間消耗（Leo 2026-12-30）：野戰（WorldState.fights）與攻打城牆（WorldSiege 的 storm）共用。數值在 WorldDefs「交戰消耗」。
## 每 CLASH_STEP 小時照雙方兵力比扣一次兵，地圖上看到的人數就是當下剩下的，玩家中途加入打的也是這些人。
##
## 打到底的總傷亡跟自動結算（WorldBattle.resolve）一樣：敗方倒下 AUTO_LOSE_DEAD，勝方 AUTO_WIN_LOSS ×（弱÷強）^AUTO_WIN_POW。
## 有人中途加入就用雙方當下剩下的兵力重新算一段。落後太多的一方可以提早撤退，兩邊都少死一些人。
##
## 一段消耗 {"luck": [一邊, 另一邊] 開打時決定的運氣, "k": 0 方兵力 ÷ 1 方兵力（已乘相剋、城牆、運氣）, "from": 這一段從哪個 tick 開始, "done": 做完幾成}


static func begin(seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var luck := func(): return snappedf(rng.randf_range(1.0 - WorldDefs.AUTO_LUCK, 1.0 + WorldDefs.AUTO_LUCK), WorldState.GRAIN)
	return {"luck": [luck.call(), luck.call()], "k": 0.0, "from": 0, "done": 0.0}


## 開打、有人加入：照雙方當下的兵力重新算。odds = 0 方 ÷ 1 方（還沒乘運氣）
static func rebase(c: Dictionary, odds: float, ticks: int) -> void:
	c["k"] = snappedf(clampf(odds * float(c["luck"][0]) / float(c["luck"][1]), 0.0001, 9999.0), WorldState.GRAIN)
	c["from"] = ticks
	c["done"] = 0.0


## 現在哪一邊佔上風
static func ahead(c: Dictionary) -> int:
	return 0 if float(c["k"]) >= 1.0 else 1


## 弱的一方是強的一方的幾成
static func gap(c: Dictionary) -> float:
	return minf(float(c["k"]), 1.0 / float(c["k"]))


## 打一步。sides = 兩邊的戰果列（全員存活，見 WorldBattle.fresh_rows），直接改；even = 勢均力敵要打幾小時；
## quits = 落後的一方倒下幾成就撤退（> 1 = 不撤）。回傳 0／1 = 這一邊贏了，-1 = 還沒分出勝負
static func step(c: Dictionary, sides: Array, ticks: int, even: float, quits: float) -> int:
	var win := ahead(c)
	var k := gap(c)
	var hours := maxf(even * k, WorldDefs.CLASH_MIN)
	var was := float(c["done"])
	var now := snappedf(minf((ticks - int(c["from"])) * WorldState.TICK / hours, 1.0), WorldState.GRAIN)
	c["done"] = now
	var total := [0.0, 0.0]
	total[win] = WorldDefs.AUTO_WIN_LOSS * pow(k, WorldDefs.AUTO_WIN_POW)
	total[1 - win] = WorldDefs.AUTO_LOSE_DEAD
	for t in 2:                                # 這一步要從還站著的人裡扣掉幾成
		WorldBattle._lose_share(sides[t], (now - was) * total[t] / (1.0 - was * total[t]), 0.0)
	var left: int = sides[1 - win].reduce(func(n, e): return n + int(e["alive"]), 0)
	if now >= 1.0 or left == 0 or (k < WorldDefs.CLASH_QUIT_GAP and now * WorldDefs.AUTO_LOSE_DEAD >= quits):
		return win
	return -1


## 這位帶頭時，落後到倒下幾成就撤退：膽子大的撐比較久。沒有性格的（部落、強盜）照基本值
static func quits(lead: Dictionary) -> float:
	return clampf(WorldDefs.CLASH_QUIT * WorldTemper.rate(lead, "brave"), 0.3, 0.85)


## 打完一步寫回各支軍隊：own = [[軍隊, 他自己的戰果列]…]。over = 分出勝負了，lost = 這支是敗方：還站著的逃散，LOSER_BACK 歸隊
static func write(own: Array, over: bool, lost: Array) -> void:
	for e in own:
		if over and e[0] in lost:
			for r in e[1]:
				r["fled"] = int(r["fled"]) + int(r["alive"])
				r["alive"] = 0
		WorldBattle._settle(e[0], e[1], WorldDefs.LOSER_BACK, 1.0)


## 存檔讀回來最後一位會差一點，再取一次才會跟存之前一模一樣
static func read(d: Dictionary) -> Dictionary:
	var fix := func(v): return snappedf(float(v), WorldState.GRAIN)
	return {"luck": (d["luck"] as Array).map(fix), "k": fix.call(d["k"]), "from": int(d["from"]), "done": fix.call(d["done"])}
