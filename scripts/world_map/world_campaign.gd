class_name WorldCampaign
extends RefCounted
## 國王召集：把好幾位領主叫到一座據點外集結，排成縱隊一起行軍，去圍攻大據點、收復失土，或救被大軍圍住的城（只有五國地圖）。
## 叫了不一定都來：看性格、跟國王的交情（WorldTemper.answers）；朋友的城堡被圍，就算國王沒開口，好友們也會自己約好去救。
## 圍城、攻打、結算仍是 WorldSiege；數值在 WorldDefs「召集」那一段。資料在 WorldState.campaigns，一國同時最多一支（好友約的不算）：
##   {"nation", "kind" "attack" 攻城｜"relief" 救援, "target" 目標據點, "rally" 集結據點, "by" 帶頭的領主,
##    "camp" [x, y] 不在據點外集結時的紮營地（境外部落入侵，見 WorldTribes），
##    "who" [領主 id，順序就是紮營與出發的順序], "since" 何時召集, "march" 何時出發（-1 = 還在集結）, "pace" 整隊的速度（0 = 各走各的）,
##    "pals" 有這一格 = 不是國王召集，是好友自己約的：不集結，直接趕去會合}
## WorldState.calls = {國家: 最早何時可以再召集}


static func of(w: WorldState, id: String) -> Dictionary:
	for c in w.campaigns:
		if id in c["who"]:
			return c
	return {}


static func by_nation(w: WorldState, nation: String) -> Dictionary:
	for c in w.campaigns:
		if c["nation"] == nation and not c.has("pals"):
			return c
	return {}


## 不再跟著大軍（打輸退回據點、兵太少、逃走）
static func leave(w: WorldState, p: Dictionary) -> void:
	var c := of(w, p["id"])
	if not c.is_empty():
		c["who"].erase(p["id"])


static func members(w: WorldState, c: Dictionary) -> Array:
	return c["who"].map(func(id): return w.party(id))


## 正往這座據點去的自己國家的大軍（還沒圍上的也算），圍城的人才知道後面還有人
static func coming(w: WorldState, nation: String, town: String) -> Array:
	var c := by_nation(w, nation)
	if c.is_empty() or c["target"] != town or int(c["march"]) < 0:
		return []
	return members(w, c)


## 附近一起行動的友軍（大軍、一起圍城的）合起來是他自己的幾倍；一個人就是 1。判斷打不打、怕不怕時用
static func mass(w: WorldState, p: Dictionary) -> float:
	var mates: Array = []
	var c := of(w, p["id"])
	if not c.is_empty():
		mates = members(w, c)
	elif p["siege"] != "":
		mates = WorldSiege.besiegers(w, p["siege"])
	if mates.size() < 2:
		return 1.0
	var sum := 0.0
	for q in mates:
		if q["fight"] == "" and (q == p or (q["inside"] == "" and p["pos"].distance_to(q["pos"]) <= WorldDefs.CALL_NEAR)):
			sum += WorldState.sums(q)["str"]
	return maxf(sum / maxf(WorldState.sums(p)["str"], 0.001), 1.0)


# ---------------------------------------------------------------------------
# 領主跟著大軍時每次判斷做什麼。回傳 true = 照召集做，其他打算不看
# ---------------------------------------------------------------------------
static func think(w: WorldState, p: Dictionary) -> bool:
	var c := of(w, p["id"])
	if c.is_empty():
		return false
	if w.ticks < int(p["rest"]) or WorldState.sums(p)["n"] < WorldState.sums(p)["cap"] * WorldDefs.CALL_QUIT:
		leave(w, p)
		return false
	if int(c["march"]) < 0:
		var spot := camp(c, p["id"])
		if p["inside"] == "" and p["pos"].distance_to(spot) < 1.0:
			p["plan"] = "rally"
			return true                        # 到了，等其他人
		if p["plan"] != "rally" or p["go"]["kind"] != "point":
			p["plan"] = "rally"
			if not w.go_point(p["id"], spot):
				leave(w, p)
				return false
		return true
	var town := WorldDefs.settlement(c["target"])
	var near: bool = p["inside"] == "" and p["pos"].distance_to(WorldState.gate(town)) < WorldDefs.CALL_NEAR
	if c["kind"] == "relief" and near:
		if not WorldLords._chase(w, p):        # 等旁邊的人打完再上
			w.stop(p["id"])
			p["plan"] = "relief"
		return true
	if near and p["go"]["kind"] == "" and p["pos"].distance_to(WorldState.gate(town)) < 1.0:
		leave(w, p)                            # 走到了卻圍不成（別國先圍了）
		return false
	# 一位接一位出發，排成縱隊
	if w.ticks >= int(c["march"]) + int(c["who"].find(p["id"]) * WorldDefs.CALL_FILE / WorldState.TICK) \
			and (p["go"]["kind"] != "town" or p["go"]["id"] != c["target"]):
		p["plan"] = "siege" if c["kind"] == "attack" else "relief"
		if not w.go_town(p["id"], c["target"]):
			leave(w, p)
			return false
		p["march"] = c["pace"]
	return true


## 集結時每位的紮營位置：據點門口外，五個一排
static func camp(c: Dictionary, id: String) -> Vector2:
	var k: int = c["spots"].find(id)
	var gate := WorldGrid.vec(c["camp"]) if c.has("camp") else WorldState.gate(WorldDefs.settlement(c["rally"]))
	var gap := WorldDefs.CAMP_GAP
	var off := Vector2(((k % 5) - 2) * gap, 4.0 + (k / 5) * gap)
	if c.has("camp"):                          # 野外地方大：三個一排、隔開一點，名字才不會疊在一起
		off = Vector2(((k % 3) - 1) * WorldTribes.CAMP_GAP.x, (k / 3) * WorldTribes.CAMP_GAP.y)
	var at := WorldDefs.grid.open_near(gate + off)
	return gate if at == Vector2.INF or not WorldDefs.grid.clear(gate, at) else at


# ---------------------------------------------------------------------------
# 國王的打算
# ---------------------------------------------------------------------------
static func tick(w: WorldState) -> void:
	if w.ticks % int(1.0 / WorldState.TICK) != 0:
		return
	for c in w.campaigns.duplicate():
		_advance(w, c)
	_pals(w)
	var hour := w.ticks / int(1.0 / WorldState.TICK)
	var order: Array = WorldDefs.CALL_EVERY.keys()
	var nation: String = order[hour % order.size()]      # 每小時輪一國，計算不會擠在同一步
	if by_nation(w, nation).is_empty() and not _relief(w, nation) and w.ticks >= int(w.calls.get(nation, _first(nation))):
		if not _attack(w, nation):
			_wait(w, nation, WorldDefs.CALL_RETRY)


static func _first(nation: String) -> int:
	return int((WorldDefs.CALL_FIRST + WorldDefs.CALL_EVERY.keys().find(nation) * WorldDefs.CALL_STAGGER) * 24.0 / WorldState.TICK)


static func _wait(w: WorldState, nation: String, days: float) -> void:
	w.calls[nation] = w.ticks + int(days * 24.0 / WorldState.TICK)


static func _advance(w: WorldState, c: Dictionary) -> void:
	var town := WorldDefs.settlement(c["target"])
	var owner := WorldSiege.nation(w, town)
	var g := WorldSiege.at(w, c["target"])
	var hours := (w.ticks - int(c["since"])) * WorldState.TICK
	var over: bool = c["who"].is_empty() or hours > WorldDefs.CALL_LIMIT * 24.0
	if c["kind"] == "attack":
		over = over or owner == c["nation"] or (not g.is_empty() and g["nation"] != c["nation"])
	else:
		over = over or owner != c["nation"] or g.is_empty()
	if WorldSiege.nation(w, WorldDefs.settlement(c["rally"])) != c["nation"] and int(c["march"]) < 0:
		over = true
	if over:
		_end(w, c)
		return
	if int(c["march"]) >= 0:
		return
	var here := members(w, c).filter(func(p): return p["inside"] == "" and p["fight"] == "" and p["pos"].distance_to(camp(c, p["id"])) < 1.0)
	var all: bool = here.size() == c["who"].size()
	var patience := WorldDefs.CALL_GATHER if c["kind"] == "attack" else WorldDefs.CALL_GATHER_RELIEF
	if not all and hours < patience:
		return
	if here.is_empty() or _odds(w, c["kind"], here, town) < WorldDefs.CALL_GO:
		_end(w, c)                             # 來的人不夠，解散
		return
	c["who"] = here.map(func(p): return p["id"])
	c["march"] = w.ticks
	c["pace"] = here.map(func(p): return WorldState.sums(p)["speed"]).min()
	if not c["by"] in c["who"]:
		c["by"] = WorldSiege._lead(here)["id"]
	w.events.append({"kind": "news", "text": "%s 率領 %d 支軍隊（共 %d 人）從%s出發" % [WorldState._who(w.party(c["by"])), here.size(), _men(here), WorldDefs.settlement(c["rally"])["name"]]})


static func _end(w: WorldState, c: Dictionary) -> void:
	w.campaigns.erase(c)
	for p in members(w, c):
		if p["plan"] in ["rally", "relief"] or (p["plan"] == "siege" and p["siege"] == ""):
			w.stop(p["id"])
			p["march"] = 0.0
	if c["kind"] == "attack":
		_wait(w, c["nation"], WorldDefs.CALL_EVERY.get(c["nation"], WorldTribes.PUSH_EVERY))


static func _men(list: Array) -> int:
	return list.reduce(func(n, p): return n + int(WorldState.sums(p)["n"]), 0)


static func _odds(w: WorldState, kind: String, who: Array, town: Dictionary) -> float:
	if kind == "attack":
		return WorldSiege.odds(w, who, town)
	var by := WorldSiege.besiegers(w, town["id"])
	if by.is_empty():
		return 0.0
	return WorldSiege._total(who) * WorldBattle.edge(who[0]["nation"], by[0]["nation"], WorldDefs.terrain_at(WorldState.gate(town))) / maxf(WorldSiege._total(by), 0.001)


## 叫得動的領主：沒在打仗、圍城、休養，兵夠多，離集結的據點不遠；近的在前。只在國內活動的不去國外
static func _able(w: WorldState, nation: String, town: Dictionary, rally: Dictionary, within: float) -> Array:
	var far := {}
	for r in WorldDefs.grid.roads(rally["id"]):
		far[r[0]] = float(r[1])
	var out: Array = []
	for p in w.parties:
		if p["id"] == WorldDefs.PLAYER or p["nation"] != nation or p["fight"] != "" or p["siege"] != "" or w.ticks < int(p["rest"]) or of(w, p["id"]).has("pals"):
			continue
		if WorldState.sums(p)["n"] < WorldState.sums(p)["cap"] * WorldDefs.CALL_READY or not WorldSiege._may_go(WorldLords.def_of(p), town, true):
			continue
		if p["inside"] != "" and not WorldSiege.at(w, WorldDefs.settlement(p["inside"]).get("town", p["inside"])).is_empty():
			continue
		var home := WorldState.home(w, p)
		var d := maxf(float(far.get(home.get("town", home["id"]), 0.0)), (p["pos"] as Vector2).distance_to(rally["at"]))
		if d <= within:
			out.append([d, p["id"], p])
	out.sort()
	return out.map(func(e): return e[2])


## 離目標最近、沒有被圍的己方據點
static func _rally(w: WorldState, nation: String, town: String) -> Array:
	for r in WorldDefs.grid.roads(town):
		if WorldSiege.nation(w, WorldDefs.settlement(r[0])) == nation and WorldSiege.at(w, r[0]).is_empty():
			return r
	return []


## absent = 叫了不來的 [id…]
static func _call(w: WorldState, nation: String, kind: String, town: Dictionary, rally: String, who: Array, absent := []) -> void:
	var ids: Array = who.map(func(p): return p["id"])
	var king: String = WorldSiege._lead(who)["id"] if WorldTribes.has(nation) else "lord_%s_capital" % nation      # 部落沒有國王：兵最多的領主
	var c := {"nation": nation, "kind": kind, "target": town["id"], "rally": rally, "by": king if king in ids else WorldSiege._lead(who)["id"],
		"who": ids, "spots": ids.duplicate(), "since": w.ticks, "march": -1, "pace": 0.0}
	w.campaigns.append(c)
	var where: String = WorldDefs.settlement(rally)["name"]
	WorldTemper.snubbed(w, nation, absent)
	var missing := "" if absent.is_empty() else "；%s沒有響應" % ("、".join(absent.slice(0, 3).map(func(id): return w.party(id)["name"])) + ("等 %d 位" % absent.size() if absent.size() > 3 else ""))
	w.events.append({"kind": "call", "nation": nation, "absent": absent, "text": "%s 召集 %d 位領主在%s集結%s%s" % [w.party(king)["name"] + "（%s）" % TroopTree.faction(nation)["name"], who.size(), where, "，要救%s" % town["name"] if kind == "relief" else "", missing], "target": town["id"]})


## 出兵：在邊境附近挑最值得、打得下的。大據點優先，自己的失土更優先
static func _attack(w: WorldState, nation: String) -> bool:
	var best := {}
	var top := 0.0
	for s in WorldDefs.settlements:
		var owner := WorldSiege.nation(w, s)
		if not WorldDiplomacy.hostile(w, owner, nation) or not WorldSiege.at(w, s["id"]).is_empty() or WorldSiege._last(w, owner):
			continue
		var lost: bool = s["nation"] == nation
		if not lost and not WorldDefs.STANCE[nation]["out"]:
			continue                           # E 國只收復失土
		var from := _rally(w, nation, s["id"])
		if from.is_empty() or float(from[1]) > WorldDefs.CALL_REACH:
			continue
		var who: Array = []
		var absent: Array = []
		for p in _able(w, nation, s, WorldDefs.settlement(from[0]), WorldDefs.CALL_FROM):
			if not WorldTemper.answers(w, p["id"]):
				absent.append(p["id"])
				continue
			who.append(p)
			if who.size() >= int(WorldDefs.CALL_LORDS.get(nation, WorldTribes.PUSH_LORDS)):
				break
		if who.size() < 2:
			continue
		var k := WorldSiege.odds(w, who, s)
		if k < WorldDefs.CALL_DARE:
			continue
		var worth: float = WorldDefs.CALL_WORTH["capital" if s["capital"] else s["kind"]] * (WorldDefs.CALL_LOST if lost else 1.0) * (WorldTribes.RECLAIM_WORTH if lost and WorldTribes.has(owner) else 1.0)
		var luck := 0.8 + 0.4 * (absi(hash([w.ticks, s["id"]])) % 1000) / 1000.0      # 不要每次都打同一座
		var score := worth * minf(k, 2.0) * luck / (1.0 + float(from[1]) / WorldDefs.CALL_REACH)
		if score > top:
			top = score
			best = {"town": s, "rally": from[0], "who": who, "absent": absent}
	if best.is_empty():
		return false
	_call(w, nation, "attack", best["town"], best["rally"], best["who"], best["absent"])
	return true


## 救援：大據點被圍，或圍城的不只一支，附近的領主趕得到、合起來打得過就召集。只叫到夠用的人數。
## 一支軍隊圍一座城堡不用召集，附近的領主自己會去（WorldSiege.idea）；城主的好友見 _pals
static func _relief(w: WorldState, nation: String) -> bool:
	for g in w.sieges:
		var s := WorldDefs.settlement(g["town"])
		if g["storm"] or WorldSiege.nation(w, s) != nation or (s["kind"] == "castle" and WorldSiege.besiegers(w, s["id"]).size() < 2):
			continue
		var from := _rally(w, nation, s["id"])
		if from.is_empty() or float(from[1]) > WorldDefs.CALL_REACH:
			continue
		var who: Array = []
		var absent: Array = []
		var left := (int(g["until"]) - w.ticks) * WorldState.TICK + WorldDefs.STORM_HOURS      # 還有幾小時會被攻下
		var within := minf(left * WorldDefs.BASE_SPEED * WorldDefs.pace * 0.85 - float(from[1]), WorldDefs.CALL_FROM_RELIEF * WorldTemper.AID_REACH)
		var able := _able(w, nation, s, WorldDefs.settlement(from[0]), within)
		var close := able.filter(func(p): return WorldTemper.tie(w, p["id"], s["id"]) > 0)      # 好友先算，願意從遠一點的地方來；不夠再叫其他人
		if within > WorldDefs.CALL_FROM_RELIEF:
			able = _able(w, nation, s, WorldDefs.settlement(from[0]), WorldDefs.CALL_FROM_RELIEF)
		for p in close + able.filter(func(p): return not p in close):
			if not WorldTemper.answers(w, p["id"], s["id"]):
				absent.append(p["id"])
				continue
			who.append(p)
			if _odds(w, "relief", who, s) >= WorldDefs.CALL_DARE:
				break
		if who.size() < 2 or _odds(w, "relief", who, s) < WorldDefs.CALL_GO:
			continue
		_call(w, nation, "relief", s, from[0], who, absent)
		return true
	return false


## 朋友的城堡被圍（或朋友被圍在裡面）：好友們不等國王，自己約好直接趕去會合。趕得到、合起來打得過才去，只叫到夠用的人數
static func _pals(w: WorldState) -> void:
	for g in w.sieges:
		var s := WorldDefs.settlement(g["town"])
		var nation := WorldSiege.nation(w, s)
		if g["storm"] or s["kind"] != "castle" or not WorldDefs.CALL_EVERY.has(nation) or w.campaigns.any(func(c): return c["kind"] == "relief" and c["target"] == s["id"]):
			continue
		var left := (int(g["until"]) - w.ticks) * WorldState.TICK + WorldDefs.STORM_HOURS
		var who: Array = []
		for p in _able(w, nation, s, s, left * WorldDefs.BASE_SPEED * WorldDefs.pace * WorldTemper.AID_HASTE):
			if of(w, p["id"]).is_empty() and WorldTemper.tie(w, p["id"], s["id"]) > 0:
				who.append(p)
				if _odds(w, "relief", who, s) >= WorldDefs.CALL_DARE:
					break
		if who.is_empty() or _odds(w, "relief", who, s) < WorldDefs.CALL_GO:
			continue
		var lead: Dictionary = WorldSiege._lead(who)
		who.reverse()                          # 遠的先出發，到的時間才差不多
		var ids: Array = who.map(func(p): return p["id"])
		w.campaigns.append({"nation": nation, "kind": "relief", "target": s["id"], "rally": s["id"], "by": lead["id"], "pals": true,
			"who": ids, "spots": ids.duplicate(), "since": w.ticks, "march": w.ticks, "pace": 0.0})
		w.events.append({"kind": "call", "nation": nation, "friends": true, "target": s["id"],
			"text": "%s%s趕去救%s" % [WorldState._who(lead), " 約了 %d 位好友" % (who.size() - 1) if who.size() > 1 else " ", s["name"]]})
