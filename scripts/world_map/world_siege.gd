class_name WorldSiege
extends RefCounted
## 大地圖第 5 步：領主攻城與據點易主（只有五國地圖）。數值在 WorldDefs「攻城」那一段，資料在 WorldState：
##   owners  被別國占走的據點 {據點 id: {"nation" 現在歸哪國, "by" 帶頭打下來、暫管的領主 id}}；沒列的歸原本的國家
##   guards  守軍不滿的據點 {據點 id: 現在幾人（有小數）}；沒列的是滿的
##   sieges  進行中的圍城 [{"town", "nation" 攻方, "since", "until" 何時攻打或打完, "storm" 正在攻打, "engine" 玩家選的攻城武器（ENGINES，沒選過就沒有這欄）}]。
##           攻方是誰看每支軍隊的 p["siege"]（正在圍哪座）
## 流程：領主走到城門 → 圍城準備 SIEGE_PREP 小時 → 夠強就攻打城牆，隨時間消耗到分出勝負（WorldClash）；攻打途中雙方的援軍都能加入；不夠強就等援軍，等太久撤圍。
## 圍城時城裡的領主與附近的友軍會出來打攻方（一般的領主交戰），打跑了就解圍。
## 村莊跟著所屬的據點換主人。每國最後一座據點不會被圍，免得國家消失後領主沒有地方回。

## 玩家圍城時選一種來造（解鎖點數與時間是 Leo 2026-12-30 定的），雲梯與攻城槌一定有。need = 工程幾點解鎖；time = 準備時間乘多少；
## kit = 戰場上的器械（GameConfig.siege_engines）；edge = 自動結算時攻方兵力乘多少（攻城測試場 300 攻 200 量的，見 README「圍城時選攻城武器」）。
## 領主攻城照舊只有雲梯與攻城槌，時間照 WorldDefs.SIEGE_PREP
const ENGINES := [
	{"id": "", "name": "雲梯與攻城槌", "need": 0, "time": 1.0, "kit": "", "edge": 1.0},
	{"id": "tower", "name": "攻城塔", "need": 3, "time": 2.0, "kit": "belfry:0", "edge": 1.15},
	{"id": "stone", "name": "投石機", "need": 7, "time": 2.0, "kit": "fast_catapult", "edge": 1.15},
	{"id": "tower_stone", "name": "攻城塔與投石機", "need": 7, "time": 4.0, "kit": "belfry:0,fast_catapult", "edge": 1.2},
	{"id": "towers", "name": "兩座攻城塔", "need": 10, "time": 4.0, "kit": "belfry:0,belfry:1", "edge": 1.2},
	{"id": "all", "name": "兩座攻城塔與投石機", "need": 10, "time": 6.0, "kit": "belfry:0,belfry:1,fast_catapult", "edge": 1.3},
]


static func on() -> bool:
	return WorldDefs.grid != null


## 這座據點（或村莊）現在歸哪一國
static func nation(w: WorldState, s: Dictionary) -> String:
	if w.owners.is_empty():
		return s["nation"]
	var o: Dictionary = w.owners.get(s.get("town", s["id"]), {})
	return o.get("nation", s["nation"])


## 暫管的領主；沒有易主就是空的
static func keeper(w: WorldState, s: Dictionary) -> Dictionary:
	var o: Dictionary = w.owners.get(s.get("town", s["id"]), {})
	return w.party(o["by"]) if o.has("by") else {}


static func at(w: WorldState, town: String) -> Dictionary:
	for g in w.sieges:
		if g["town"] == town:
			return g
	return {}


## 圍這座據點的軍隊
static func besiegers(w: WorldState, town: String) -> Array:
	return w.parties.filter(func(p): return p["siege"] == town)


## 正在攻打城牆的軍隊不能分身：不會被追、不會追人
static func storming(w: WorldState, p: Dictionary) -> bool:
	if p["siege"] != "":
		return at(w, p["siege"]).get("storm", false)
	return w.sieges.any(func(g): return g["storm"] and p["id"] in g["aid"])


## 攻打途中守方的援軍從城外加入。成功回傳 true
static func help(w: WorldState, p: Dictionary, town: String) -> bool:
	var g := at(w, town)
	if not g.get("storm", false) or nation(w, WorldDefs.settlement(town)) != p["nation"] or p["fight"] != "" or WorldState.sums(p)["n"] <= 0:
		return false
	g["aid"].append(p["id"])
	g["clash"]["k"] = 0.0                      # 下一步照新的兵力重新算
	p["go"] = WorldState._no_go()
	w.events.append({"kind": "news", "text": "%s 趕到%s城外，加入守方" % [WorldState._who(p), WorldDefs.settlement(town)["name"]]})
	return true


## 攻打停下來，回到圍城：援軍放手，已經倒下的人不會回來。過一小時夠強才會再攻
static func halt(w: WorldState, town: String) -> void:
	var g := at(w, town)
	if g.get("storm", false):
		_calm(w, g)
		g["until"] = w.ticks + int(1.0 / WorldState.TICK)


static func _calm(w: WorldState, g: Dictionary) -> void:
	g["storm"] = false
	var s := WorldDefs.settlement(g["town"])
	_set_guard(w, s, guard(w, s) + float(g["hurt"]) * WorldDefs.WOUNDED_SHARE)      # 倒下的守軍有些只是受傷
	for k in ["clash", "aid", "hurt"]:
		g.erase(k)


static func guard_cap(s: Dictionary) -> int:
	return WorldDefs.GUARD["capital" if s.get("capital", false) else s["kind"]]


static func guard(w: WorldState, s: Dictionary) -> int:
	return int(w.guards.get(s["id"], guard_cap(s)))


static var _per_man := {}                  # 國家 → 預設軍團平均一個人的兵力


static func _guard_strength(who: String, n: int) -> float:
	if not _per_man.has(who):
		var sum := 0.0
		for r in TroopTree.army_rows(who, 100):
			sum += int(r["count"]) * WorldBattle._worth(r["loadout"])
		_per_man[who] = sum / 100.0
	return n * float(_per_man[who])


## 城裡會一起守的領主（玩家在城裡不算，見 _expel_player）
static func defenders(w: WorldState, town: String) -> Array:
	var out: Array = w.parties.filter(func(p): return p["inside"] == town and p["id"] != WorldDefs.PLAYER)
	for p in w.parties:                        # 還待在附近村莊的小領主也進城幫忙
		if p["village"] and p["inside"] != town and WorldDefs.settlement(p["inside"]).get("town", "") == town:
			out.append(p)
	return out


static func engine(id: String) -> Dictionary:
	for e in ENGINES:
		if e["id"] == id:
			return e
	return ENGINES[0]


## 玩家在這座據點外造的攻城武器
static func built(w: WorldState, town: String) -> Dictionary:
	return engine(at(w, town).get("engine", ""))


## 攻方兵力要乘上多少再跟守方比。五國之間不用野戰的相剋（WorldDefs.MATCHUP）：攻城時騎兵一律下馬，野戰靠騎兵佔的便宜不見了
## （2026-12-29 電腦對打 125 場：不用相剋猜中 86% 的勝負，用了只有 74%）。跟部落打照舊用估的 WorldTribes.EDGE
static func _edge(who: String, s: Dictionary, owner: String) -> float:
	var field := WorldBattle.edge(who, owner, WorldDefs.terrain_at(WorldState.gate(s))) if WorldTribes.has(who) or WorldTribes.has(owner) else 1.0
	return field / float(WorldDefs.WALL[s["nation"]]) \
		* float(WorldTribes.STORM.get(who, 1.0)) / float(WorldTribes.HOLD.get(owner, 1.0))


## 這些軍隊攻這座據點的兵力比，已算進城牆與裡面的領主。more = 還會趕回來守的
static func odds(w: WorldState, attackers: Array, s: Dictionary, more := []) -> float:
	if attackers.is_empty():
		return 0.0
	var owner := nation(w, s)
	var a := 0.0
	for p in attackers:
		a += WorldState.sums(p)["str"]
	var d := _guard_strength(owner, guard(w, s))
	for p in defenders(w, s["id"]) + more:
		d += WorldState.sums(p)["str"]
	if w.player()["inside"] == s["id"]:        # 玩家可能會親自守
		d += WorldState.sums(w.player())["str"]
	var g := at(w, s["id"])
	var tools: float = engine(g["engine"])["edge"] if g.has("engine") and g["nation"] == attackers[0]["nation"] else 1.0
	return a * _edge(attackers[0]["nation"], s, owner) * tools / maxf(d, 0.001)


# ---------------------------------------------------------------------------
# 領主的打算（WorldLords 換巡邏點時問）
# ---------------------------------------------------------------------------
## 該不該去攻城、幫忙圍城、解圍。回傳要去的據點與打算 {"town", "plan"}，沒有就是空的
static func idea(w: WorldState, p: Dictionary, raid_leg: bool) -> Dictionary:
	if not on():
		return {}
	var d := WorldLords.def_of(p)
	var home := WorldState.home(w, p)
	var near: Array = WorldDefs.grid.roads(home["id"])
	var me: String = p["nation"]
	var plain := {}
	for r in near:                             # 自己的據點被圍：打得贏就去解圍。朋友的城優先，遠一點、把握小一點也去；仇人的不去
		if float(r[1]) > WorldDefs.SIEGE_HELP * WorldTemper.AID_REACH or w.sieges.is_empty():
			break
		var s := WorldDefs.settlement(r[0])
		var g := at(w, r[0])
		if g.is_empty():
			continue
		var they := besiegers(w, r[0])
		if plain.is_empty() and g["nation"] == me and float(r[1]) <= WorldDefs.SIEGE_HELP and _may_go(d, s) and not g["storm"] \
				and odds(w, they, s) < WorldDefs.SIEGE_ENOUGH:
			plain = {"town": r[0], "plan": "siege"}
		var tie := WorldTemper.tie(w, p["id"], r[0]) if nation(w, s) == me else -1
		if tie < 0 or (tie == 0 and (float(r[1]) > WorldDefs.SIEGE_HELP or not plain.is_empty())):
			continue
		if _may_go(d, s) and w.ticks >= int(p["skip"]) and _total(they) * WorldDefs.LORD_DARE * WorldTemper.rate(p, "dare") * (WorldTemper.AID_DARE if tie > 0 else 1.0) <= WorldState.sums(p)["str"] * WorldBattle.edge(me, g["nation"], WorldDefs.terrain_at(WorldState.gate(s))):
			plain = {"town": r[0], "plan": "relief"}
			if tie > 0:
				return plain
	if not raid_leg or not plain.is_empty():
		return plain
	var left := WorldTemper.raid_count(d)
	var best := {}
	var most := WorldDefs.SIEGE_DARE * WorldTemper.rate(p, "siege")
	for r in near:
		if float(r[1]) > WorldDefs.SIEGE_FAR:
			break
		var s := WorldDefs.settlement(r[0])
		var owner := nation(w, s)
		if not WorldDiplomacy.hostile(w, owner, me):
			continue
		var lost: bool = s["nation"] == me     # 收復失土：每位領主都願意，不看國王作風與性格
		if not lost:
			left -= 1
			if left < 0:
				continue
		if not at(w, r[0]).is_empty() or _last(w, owner):
			continue
		var k := odds(w, [p], s) * (WorldDefs.SIEGE_LOST if lost else 1.0)
		if k > most:
			most = k
			best = {"town": r[0], "plan": "siege"}
	return best


## 守長城的、國王（keep）只在自己原本的國土裡打；homeland 的只有國王召集（called）才出去
static func _may_go(d: Dictionary, s: Dictionary, called := false) -> bool:
	return s["nation"] == d["nation"] or (not d.get("keep", false) and (called or not d.get("homeland", false)) and WorldDefs.STANCE[d["nation"]]["out"])


static func _total(list: Array) -> float:
	var sum := 0.0
	for p in list:
		sum += WorldState.sums(p)["str"]
	return sum


## 這個國家只剩一座據點。部落不算：全丟了就退回境外
static func _last(w: WorldState, who: String) -> bool:
	if WorldTribes.has(who):
		return false
	var n := 0
	for s in WorldDefs.settlements:
		if nation(w, s) == who:
			n += 1
			if n > 1:
				return false
	return true


# ---------------------------------------------------------------------------
# 圍城
# ---------------------------------------------------------------------------
## 領主走到敵國據點門口：開始圍城，或加入自己國家的圍城。不成（別國先圍了、情況變了）就什麼都不做，下次判斷會去巡邏
static func arrive(w: WorldState, p: Dictionary, s: Dictionary) -> void:
	var owner := nation(w, s)
	var g := at(w, s["id"])
	if not WorldDiplomacy.hostile(w, owner, p["nation"]) or _last(w, owner) or (not g.is_empty() and g["nation"] != p["nation"]):
		return
	if g.is_empty():
		if odds(w, _with(w, [p], s), s) < WorldDefs.SIEGE_STAY:
			return                             # 走過來的路上有領主回城了
		w.sieges.append({"town": s["id"], "nation": p["nation"], "since": w.ticks, "until": w.ticks + int(prep(s) / WorldState.TICK), "storm": false})
		w.events.append({"kind": "news", "text": "%s 圍攻%s" % [WorldState._who(p), s["name"]]})
		if w.player()["inside"] == s["id"]:
			w.events.append({"kind": "besieged", "party": WorldDefs.PLAYER, "id": s["id"]})
	_camp(w, p, s)


static func _camp(w: WorldState, p: Dictionary, s: Dictionary) -> void:
	var k := besiegers(w, s["id"]).size()
	p["siege"] = s["id"]
	if at(w, s["id"]).get("storm", false):
		at(w, s["id"])["clash"]["k"] = 0.0      # 攻打途中加入：下一步照新的兵力重新算
		w.events.append({"kind": "news", "text": "%s 趕到，一起攻打%s" % [WorldState._who(p), s["name"]]})
	if k > 0:                                  # 後到的在旁邊紮營，不要疊在一起
		var spot := WorldDefs.grid.open_near(WorldState.gate(s) + Vector2(WorldDefs.CAMP_GAP * (k + 1) / 2 * (1 if k % 2 == 1 else -1), 0.0), WorldDefs.CAMP_GAP)
		if spot != Vector2.INF and WorldDefs.grid.clear(p["pos"], spot):
			p["pos"] = spot


# ---------------------------------------------------------------------------
# 玩家攻城：走到敵國據點門口可以圍城（或加入自己國家的圍城），準備好了自己決定什麼時候進攻。
# 進攻的那一仗在 WorldBattle（create_siege），打完用下面的 won／lost 寫回。
# ---------------------------------------------------------------------------
## 玩家為什麼不能圍這座據點（"" = 可以）
static func why_not(w: WorldState, s: Dictionary) -> String:
	var g := at(w, s["id"])
	if WorldState.count(w.player(), "n") == 0:
		return "沒有能上場的士兵"
	if not WorldDiplomacy.hostile(w, nation(w, s), w.player()["nation"]):
		return Lang.t("我國跟{0}不在交戰，不能攻打", [TroopTree.faction(nation(w, s))["name"]])
	if _last(w, nation(w, s)):
		return "這是這個國家最後一座據點，還不能攻打"
	if not g.is_empty() and g["nation"] != w.player()["nation"]:
		return "別國的軍隊正在圍這座據點"
	return ""


## tool = 造哪一種攻城武器（ENGINES 的 id）。加入友軍的圍城也可以選，從友軍開始圍的時候算起
static func player_camp(w: WorldState, s: Dictionary, tool := "") -> void:
	var me := w.player()
	if at(w, s["id"]).get("storm", false):     # 友軍正在攻打：接手指揮，用他們剩下的人馬上進攻
		_calm(w, at(w, s["id"]))
		me["go"] = WorldState._no_go()
		_camp(w, me, s)
		at(w, s["id"])["until"] = w.ticks
		return
	if at(w, s["id"]).is_empty():
		w.sieges.append({"town": s["id"], "nation": me["nation"], "since": w.ticks, "until": w.ticks + int(my_prep(s) / WorldState.TICK), "storm": false})
	if tool != "":
		var g := at(w, s["id"])
		g["engine"] = tool
		g["until"] = maxi(int(g["since"]) + int(my_prep(s, tool) / WorldState.TICK), w.ticks)
	me["go"] = WorldState._no_go()
	_camp(w, me, s)
	hurry(w)


## 玩家在圍的城照他的工程技能提早準備好（加入友軍的圍城、圍到一半加點）
static func hurry(w: WorldState) -> void:
	var g := at(w, w.player()["siege"])
	if not g.is_empty() and not g["storm"]:
		var done := int(g["since"]) + int(my_prep(WorldDefs.settlement(g["town"]), g.get("engine", "")) / WorldState.TICK)
		g["until"] = mini(int(g["until"]), maxi(done, w.ticks))


## 圍城準備還要幾小時（0 = 可以進攻）。玩家自己國家圍的、或還沒人圍的，照玩家在場時算。tool = 還沒造的話，改造這一種
static func prep_left(w: WorldState, s: Dictionary, tool := "") -> float:
	var g := at(w, s["id"])
	if g.is_empty():
		return my_prep(s, tool)
	return maxf((my_prep(s, g.get("engine", tool)) if g["nation"] == w.player()["nation"] else prep(s)) - (w.ticks - int(g["since"])) * WorldState.TICK, 0.0)


## 玩家撤圍；友軍還在的話會自己決定要不要攻
static func player_leave(w: WorldState) -> void:
	var g := at(w, w.player()["siege"])
	if g.has("engine"):                        # 玩家的攻城武器帶走了，友軍照自己的準備時間
		g.erase("engine")
		g["until"] = mini(int(g["until"]), maxi(int(g["since"]) + int(prep(WorldDefs.settlement(g["town"])) / WorldState.TICK), w.ticks))
	w.player()["siege"] = ""


## 守軍寫成一支軍隊的樣子，才能跟領主們一起上戰場、一起算傷亡
static func garrison(w: WorldState, s: Dictionary) -> Dictionary:
	var owner := nation(w, s)
	var n := guard(w, s)
	return {"id": "guard:%s:%s" % [owner, s["id"]], "name": "守軍", "nation": owner, "pos": WorldState.gate(s), "inside": s["id"], "siege": "", "fight": "", "plan": "",
		"troops": TroopTree.army_rows(owner, n).map(func(r): return {"loadout": r["loadout"], "unit": r["unit"], "cap": r["count"], "n": r["count"], "w": 0}) if n > 0 else []}


## 玩家那一仗打贏：據點易主。lead = 帶頭的，由他暫管、留人守城
static func won(w: WorldState, s: Dictionary, lead: Dictionary) -> void:
	var inside := defenders(w, s["id"])
	var owner := nation(w, s)
	var g := {"nation": lead["nation"]}
	w.sieges.erase(at(w, s["id"]))
	for p in besiegers(w, s["id"]):
		p["siege"] = ""
	_take(w, g, s, owner, lead, inside)


## 加上正在趕來的大軍
static func _with(w: WorldState, by: Array, s: Dictionary) -> Array:
	var out := by.duplicate()
	for p in WorldCampaign.coming(w, by[0]["nation"], s["id"]):
		if not p in out:
			out.append(p)
	return out


static func prep(s: Dictionary) -> float:
	return WorldDefs.SIEGE_PREP["capital" if s["capital"] else s["kind"]]


static func my_prep(s: Dictionary, tool := "") -> float:
	return float(WorldDefs.PLAYER_PREP["castle" if s["kind"] == "castle" and not s["capital"] else "city"]) * WorldSkills.prep_mult() * float(engine(tool)["time"])


## 圍城中的領主每次判斷：還要不要圍。回傳 true = 繼續圍（其他打算都不看）
static func stay(w: WorldState, p: Dictionary) -> bool:
	var g := at(w, p["siege"])
	if g.is_empty():
		p["siege"] = ""
		return false
	if g["storm"]:
		return true
	var s := WorldDefs.settlement(p["siege"])
	if odds(w, _with(w, besiegers(w, p["siege"]), s), s) >= WorldDefs.SIEGE_STAY and WorldState.sums(p)["n"] >= WorldState.sums(p)["cap"] * WorldDefs.LORD_REFILL_AT:
		return true
	p["siege"] = ""
	return false


static func tick(w: WorldState) -> void:
	if w.ticks % int(1.0 / WorldState.TICK) == 0:
		for id in w.guards.keys():             # 守軍慢慢補；被圍時補不進來
			if at(w, id).is_empty():
				w.guards[id] = snappedf(w.guards[id] + WorldDefs.GUARD_GROW, 0.01)
				if w.guards[id] >= guard_cap(WorldDefs.settlement(id)):
					w.guards.erase(id)
	for g in w.sieges.duplicate():
		var by := besiegers(w, g["town"])
		var s := WorldDefs.settlement(g["town"])
		if by.is_empty():
			if g["storm"]:
				_calm(w, g)
			w.sieges.erase(g)
			w.events.append({"kind": "news", "text": "%s解圍" % s["name"]})
			continue
		if w.ticks < int(g["until"]) or by.any(func(p): return p["fight"] != ""):
			continue                           # 正在跟援軍打：打完再攻
		if w.player() in by:                   # 玩家也在圍：問他要不要進攻
			g["until"] = w.ticks + int(WorldDefs.SIEGE_ASK / WorldState.TICK)
			w.events.append({"kind": "siege", "party": WorldDefs.PLAYER, "id": g["town"]})
			continue
		if g["storm"]:
			_step(w, g, by, s)
		elif odds(w, by, s) >= WorldDefs.SIEGE_STORM and _with(w, by, s).size() <= by.size():      # 大軍到齊才攻
			if w.asking and w.player()["inside"] == s["id"]:      # 玩家在城裡：問他要親自守城還是突圍
				w.events.append({"kind": "defend", "party": WorldDefs.PLAYER, "id": s["id"]})
				continue
			g["storm"] = true
			g["clash"] = WorldClash.begin(hash([w.ticks, s["id"], _lead(by)["id"]]))
			g["aid"] = []
			g["hurt"] = 0.0
			g["until"] = w.ticks + int(WorldDefs.CLASH_STEP / WorldState.TICK)
			w.events.append({"kind": "news", "text": "%s 開始攻打%s" % [WorldState._who(_lead(by)), s["name"]]})
		elif (w.ticks - int(g["since"])) * WorldState.TICK >= WorldDefs.SIEGE_PATIENCE:
			for p in by:
				p["siege"] = ""


## 帶頭的：兵力最多的那位
static func _lead(by: Array) -> Dictionary:
	var best: Dictionary = by[0]
	for p in by:
		if WorldState.sums(p)["str"] > WorldState.sums(best)["str"]:
			best = p
	return best


## 攻打城牆的一步：守軍、城裡的領主、趕來的援軍對攻方，照兵力比扣兵
static func _step(w: WorldState, g: Dictionary, by: Array, s: Dictionary) -> void:
	g["until"] = w.ticks + int(WorldDefs.CLASH_STEP / WorldState.TICK)
	var owner := nation(w, s)
	var lead := _lead(by)
	var inside := defenders(w, s["id"])
	var aid: Array = g["aid"].map(w.party).filter(func(p): return not p.is_empty())
	var hold := inside + aid
	var own: Array = (by + hold).map(func(p): return [p, WorldBattle.fresh_rows(p)])
	var sides := [[], []]
	for e in own:
		sides[0 if e[0] in by else 1].append_array(e[1])
	var men := guard(w, s)
	var guards: Array = TroopTree.army_rows(owner, men).map(func(r): return {"loadout": r["loadout"], "unit": r["unit"], "name": "", "start": r["count"], "dead": 0, "fled": 0, "alive": r["count"]}) if men > 0 else []
	sides[1].append_array(guards)
	var c: Dictionary = g["clash"]
	if float(c["k"]) == 0.0:                   # 開打、有人加入
		WorldClash.rebase(c, WorldBattle.strength(sides[0]) * _edge(g["nation"], s, owner) / maxf(WorldBattle.strength(sides[1]), 0.001), w.ticks - int(WorldDefs.CLASH_STEP / WorldState.TICK))
	var end := WorldClash.step(c, sides, w.ticks, WorldDefs.STORM_HOURS, WorldClash.quits(lead) if WorldClash.ahead(c) == 1 else 2.0)      # 守城的不會撤
	WorldClash.write(own, end >= 0, hold if end == 0 else by)
	var alive := 0
	for r in guards:
		alive += int(r["alive"])
	g["hurt"] = float(g["hurt"]) + men - alive
	w.guards[s["id"]] = float(alive)
	if end >= 0:
		_settle(w, g, by, s, end == 0, inside, aid)


static func _settle(w: WorldState, g: Dictionary, by: Array, s: Dictionary, won: bool, inside: Array, aid: Array) -> void:
	var owner := nation(w, s)
	var lead := _lead(by)
	_calm(w, g)
	w.sieges.erase(g)
	for p in by:
		p["siege"] = ""
	if won:
		WorldBonds.bump_all(w, by, WorldBonds.LORDS_WON)
		_take(w, g, s, owner, lead, inside + aid)
		return
	for p in by:
		w.fall_back(p["id"], WorldDefs.REST_HOURS)
	w.events.append({"kind": "news", "text": "%s 攻打%s失敗" % [WorldState._who(lead), s["name"]]})
	WorldDiplomacy.battle(w, owner, g["nation"])


static func _take(w: WorldState, g: Dictionary, s: Dictionary, owner: String, lead: Dictionary, inside: Array) -> void:
	if s["nation"] == g["nation"]:
		w.owners.erase(s["id"])                # 收復：還給原本的領主
	else:
		w.owners[s["id"]] = {"nation": g["nation"], "by": lead["id"]}
	w.events.append({"kind": "news", "text": "%s %s%s（原屬%s）" % [WorldState._who(lead), "收復" if s["nation"] == g["nation"] else "攻下", s["name"], TroopTree.faction(owner)["name"]]})
	WorldTribes.taken(w, s, owner, lead)
	WorldDiplomacy.taken(w, s, owner, g["nation"])
	# 留一部分人守城，不會憑空多出守軍
	var left := 0
	var carry := [0.5]
	var share := minf(WorldDefs.LEAVE_SHARE, guard_cap(s) / maxf(WorldState.sums(lead)["n"], 1.0))
	for r in lead["troops"]:
		var k := WorldBattle._part(r["n"], share, carry)
		r["n"] -= k
		left += k
	WorldState.changed(lead)
	_set_guard(w, s, left)
	for p in inside:
		w.fall_back(p["id"], WorldDefs.REST_HOURS)
	for p in w.parties:                        # 住在村裡、沒有幫忙守到的小領主也待不下去
		if p["id"] != WorldDefs.PLAYER and p["inside"] != "" and nation(w, WorldDefs.settlement(p["inside"])) != p["nation"]:
			w.fall_back(p["id"], 0.0)
	lead["go"] = WorldState._no_go()
	lead["pos"] = WorldState.gate(s)
	lead["inside"] = s["id"]
	if lead["id"] != WorldDefs.PLAYER:
		lead["plan"] = "patrol"
	lead["stay"] = w.ticks + int(WorldDefs.HOLD_HOURS / WorldState.TICK)
	_expel_player(w, s)


static func _set_guard(w: WorldState, s: Dictionary, n: float) -> void:
	if n >= guard_cap(s):
		w.guards.erase(s["id"])
	else:
		w.guards[s["id"]] = snappedf(n, 0.01)


## 玩家待在被攻下的據點裡：突圍，走散一成的人，退到最近的己方據點
static func _expel_player(w: WorldState, s: Dictionary) -> void:
	if w.player()["inside"] == s["id"] and nation(w, s) != w.player()["nation"]:
		var t := break_out(w)
		w.events.append({"kind": "expelled", "party": WorldDefs.PLAYER, "id": s["id"], "to": t["id"]})


## 突圍：走散一成的人，退到最近的己方據點（不會是被圍的那座）。回傳那座據點
static func break_out(w: WorldState) -> Dictionary:
	var me := w.player()
	var carry := [0.5]
	for r in me["troops"]:
		r["n"] -= WorldBattle._part(r["n"], WorldDefs.WITHDRAW_LOSS, carry)
	return w.fall_back(WorldDefs.PLAYER, 0.0)
