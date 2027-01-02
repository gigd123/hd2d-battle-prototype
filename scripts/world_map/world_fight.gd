class_name WorldFight
extends RefCounted
## 野戰裡誰跟誰一邊：附近的友軍會一起上，所以可以多支軍隊對多支軍隊。領主之間、玩家參戰都用同一套。數值在 WorldDefs。
## 一場交戰（WorldState.fights）：{"a": id, "b": id, "al": [id…], "bl": [id…], "until": 下一次扣兵的 tick, "clash": 消耗的進度（WorldClash）}
##   a 追上 b；al、bl 是兩邊跟著打的友軍。每位的 p["fight"] = 對面帶頭那位的 id。玩家不會在裡面（他參戰就進戰場）


## 這位正在打的那一場，沒有就是空的
static func of(w: WorldState, id: String) -> Dictionary:
	for f in w.fights:
		if id in side(f, 0) or id in side(f, 1):
			return f
	return {}


## 一場交戰其中一邊的所有 id，帶頭的在最前面
static func side(f: Dictionary, t: int) -> Array:
	return [f["a"]] + f["al"] if t == 0 else [f["b"]] + f["bl"]


## 這一邊由 lead 帶頭時有誰：[領主…]。已經在打的都算，再加附近能來的友軍（近的先，總人數到 JOIN_MEN 為止）。
## men = 這一邊已經有多少人（玩家）；at = 在哪裡打；most = 這一邊最多幾人（玩家的野戰是 JOIN_ALL，多的分批進場）
static func team(w: WorldState, lead: String, at: Vector2, men := 0, most := WorldDefs.JOIN_MEN) -> Array:
	var f := of(w, lead)
	var ids: Array = [lead] if f.is_empty() else side(f, 0 if lead in side(f, 0) else 1)
	var out: Array = ids.map(func(id): return w.party(id))
	for p in out:
		men += WorldState.sums(p)["n"]
	return out + mates(w, w.party(lead), at, ids, men, most)


## p 附近能一起打的友軍：同一支大軍、一起圍城的算 CALL_NEAR 之內，其他要在 JOIN_RANGE 之內；
## 朋友遠一點也來、從敵人面前退走的也回頭一起打，仇人不來（WorldTemper.side_with）。
## 在據點裡、別處交戰、攻城中、正要逃或回去補兵的不來
static func mates(w: WorldState, p: Dictionary, at: Vector2, have: Array, men: int, most := WorldDefs.JOIN_MEN) -> Array:
	if WorldBandits.is_one(p):                 # 強盜各走各的
		return []
	var c := WorldCampaign.of(w, p["id"])
	var near: Array = []
	for q in w.parties:
		var d := at.distance_to(q["pos"])
		if d > maxf(WorldDefs.CALL_NEAR, WorldDefs.JOIN_RANGE * WorldDefs.stretch * WorldTemper.AID_JOIN) or q["nation"] != p["nation"] or q["id"] == WorldDefs.PLAYER or q["id"] in have:
			continue
		var with := WorldTemper.side_with(w, p["id"], q["id"])
		if q["inside"] != "" or q["fight"] != "" or q["plan"] == "refill" or (q["plan"] == "flee" and with < 1) or WorldState.sums(q)["n"] <= 0 or WorldSiege.storming(w, q):
			continue
		var together: bool = (p["siege"] != "" and q["siege"] == p["siege"]) or (not c.is_empty() and WorldCampaign.of(w, q["id"]) == c)
		if with < 0 and not (together and p["id"] != WorldDefs.PLAYER):
			continue                           # 討厭帶頭的，不來幫忙；同一支大軍裡的領主還是會一起打
		if d <= maxf(WorldDefs.CALL_NEAR if together else 0.0, WorldDefs.JOIN_RANGE * WorldDefs.stretch * (WorldTemper.AID_JOIN if with > 0 else 1.0)) \
				and (WorldDefs.grid == null or WorldDefs.grid.clear(at, q["pos"])):
			near.append([d, q["id"]])
	near.sort()
	var out: Array = []
	for e in near:
		var q := w.party(e[1])
		if men + WorldState.sums(q)["n"] <= most:
			men += WorldState.sums(q)["n"]
			out.append(q)
	return out


## 玩家跟這位的那場交戰有沒有關係：自己國家在打就只能幫自己人，不相干的可以選一邊。
## 回傳可以幫的帶頭領主 [{"friend": id, "enemy": id}…]
static func choices(w: WorldState, id: String) -> Array:
	var f := of(w, id)
	if f.is_empty():
		return []
	var out: Array = [{"friend": f["a"], "enemy": f["b"]}, {"friend": f["b"], "enemy": f["a"]}]
	var mine := out.filter(func(c): return w.party(c["friend"])["nation"] == w.player()["nation"])
	return out if mine.is_empty() else mine


## 打一步：先看附近有沒有友軍加入，再扣兵。回傳 0／1 = 哪一邊贏，-1 = 還在打
static func step(w: WorldState, f: Dictionary) -> int:
	f["until"] = w.ticks + int(WorldDefs.CLASH_STEP / WorldState.TICK)
	var at: Vector2 = w.party(f["a"])["pos"]
	var came := false
	for t in 2:
		var have := side(f, t)
		var men := 0
		for id in have:
			men += WorldState.sums(w.party(id))["n"]
		for q in mates(w, w.party(have[0]), at, have, men):
			join(w, f, t, q)
			came = true
	var a: Array = side(f, 0).map(w.party)
	var b: Array = side(f, 1).map(w.party)
	var c: Dictionary = f["clash"]
	if came or float(c["k"]) == 0.0:
		WorldClash.rebase(c, odds(a, b, WorldDefs.terrain_at(at)), w.ticks - (0 if came else int(WorldDefs.CLASH_STEP / WorldState.TICK)))
		if came:
			return -1                          # 新的一段，下一步才扣兵
	var own: Array = (a + b).map(func(p): return [p, WorldBattle.fresh_rows(p)])
	var sides := [[], []]
	for k in own.size():
		sides[int(k >= a.size())].append_array(own[k][1])
	var weak: Array = b if WorldClash.ahead(c) == 0 else a
	var won := WorldClash.step(c, sides, w.ticks, WorldDefs.FIGHT_HOURS, WorldClash.quits(weak[0]))
	WorldClash.write(own, won >= 0, weak)
	return won


## 中途加入 t 這一邊
static func join(w: WorldState, f: Dictionary, t: int, q: Dictionary) -> void:
	f["al" if t == 0 else "bl"].append(q["id"])
	q["go"] = WorldState._no_go()
	q["fight"] = f["b" if t == 0 else "a"]
	w.events.append({"kind": "news", "text": "%s 趕到，加入%s 這一邊" % [WorldState._who(q), w.party(side(f, t)[0])["name"]]})


## 這位在交戰裡佔不佔上風（滑鼠提示）
static func mood(w: WorldState, p: Dictionary) -> String:
	var f := of(w, p["id"])
	if f.is_empty() or float(f["clash"]["k"]) == 0.0:
		return "剛開打"
	if WorldClash.gap(f["clash"]) >= 0.9:
		return "難分勝負"
	return "佔上風" if p["id"] in side(f, WorldClash.ahead(f["clash"])) else "落下風"


## 結束一場交戰的紀錄（結果由呼叫的人算）
static func clear(w: WorldState, f: Dictionary) -> void:
	w.fights.erase(f)
	for id in side(f, 0) + side(f, 1):
		w.party(id)["fight"] = ""


## 「某某」或「某某等 3 支軍隊」
static func title(team_: Array, who := func(p): return p["name"]) -> String:
	return who.call(team_[0]) + ("等 %d 支軍隊" % team_.size() if team_.size() > 1 else "")


# ---------------------------------------------------------------------------
# 名冊 ↔ 戰果：一邊有好幾支軍隊時，同兵種合成一列上場，打完照各自帶來的人數分回去
# ---------------------------------------------------------------------------
## 上場的編成（BattleSetup.armies 的一邊）：領主們在最前面，帶頭的第一個（戰場上他是主將）
## siege = 攻城：領主排在後面，不然他會被派去推攻城槌
static func rows(team_: Array, siege := false) -> Array:
	var lords: Array = []
	var out: Array = []
	for p in team_:
		for r in WorldBattle._with_lord(p, WorldBattle._rows(p)):
			if LordDefs.is_lord(r["loadout"]):
				lords.append(r)
			else:
				_add(out, r, ["count"])
	return out + lords if siege else lords + out


## 兩邊場上各最多幾人：照設定的合計人數（GameConfig.field_men），依兩軍兵力分
static func field_caps(a: Array, b: Array) -> Array:
	var n := [a, b].map(func(t): return t.reduce(func(s, p): return s + WorldState.count(p, "n"), 0))
	return BattleSetup.field_caps(n[0], n[1], GameConfig.field_men)


## 一邊分成 [一開始就上場的編成列, 場外等的編成列]：照軍隊順序排，帶頭的先上，輪到放不下的那一支就各兵種照比例拆開。
## 場外的照軍隊一支一支進場，不合併兵種；戰果照兵種合計再分回各支（share），所以怎麼拆都對得起來
static func split(team_: Array, cap: int) -> Array:
	var lords: Array = []
	var up: Array = []
	var wait: Array = []
	for p in team_:
		var part := BattleSetup.split_rows(WorldBattle._with_lord(p, WorldBattle._rows(p)), maxi(cap, 0))
		for r in part[0]:
			cap -= int(r["count"])
			if LordDefs.is_lord(r["loadout"]):
				lords.append(r)
			else:
				_add(up, r, ["count"])
		wait.append_array(BattleSetup.batches(part[1]))
	return [lords + up, wait]


## 還沒開打的戰果列（全員存活）
static func fresh(team_: Array) -> Array:
	var out: Array = []
	for p in team_:
		for r in WorldBattle.fresh_rows(p):
			_add(out, r, ["start", "alive"])
	return out


static func _add(out: Array, r: Dictionary, keys: Array) -> void:
	for o in out:
		if o["loadout"] == r["loadout"]:
			for k in keys:
				o[k] = int(o[k]) + int(r[k])
			return
	out.append(r)


## 戰果分回各支軍隊：回傳每支自己的戰果列，順序同 team_
static func share(team_: Array, res: Array) -> Array:
	var out: Array = []
	var seats: Array = []                      # 領主本人上場時，他佔的那一列少一個人
	for p in team_:
		var ld := WorldBattle.lord_loadout(p)
		var own := res.filter(func(e): return ld != "" and e["loadout"] == ld).map(func(e): return e.duplicate())
		out.append(own)
		seats.append("" if own.is_empty() else WorldBattle._lord_seat(p))
	for e in res:
		if LordDefs.is_lord(e["loadout"]):
			continue
		var n: Array = []
		for k in team_.size():
			n.append(0)
			for r in team_[k]["troops"]:
				if r["loadout"] == e["loadout"]:
					n[k] = int(r["n"]) - int(seats[k] == e["loadout"])
		var start := _split(int(e["start"]), n)
		var dead := _split(int(e["dead"]), start)
		var left: Array = range(start.size()).map(func(k): return start[k] - dead[k])
		var fled := _split(int(e["fled"]), left)
		for k in team_.size():
			if start[k] > 0:
				out[k].append({"loadout": e["loadout"], "unit": e["unit"], "name": e["name"],
					"start": start[k], "dead": dead[k], "fled": fled[k], "alive": left[k] - fled[k]})
	for k in team_.size():
		WorldBattle._fold_lord(team_[k], out[k])
	return out


## 把 total 照 parts 的比例拆成整數：加起來剛好 total，每份不超過自己的 part
static func _split(total: int, parts: Array) -> Array:
	var out: Array = []
	var pool := 0
	for n in parts:
		pool += int(n)
	for n in parts:
		var k := roundi(float(total) * n / pool) if pool > 0 else 0
		out.append(k)
		total -= k
		pool -= int(n)
	return out


static func strength(team_: Array) -> float:
	var s := 0.0
	for p in team_:
		s += float(WorldState.sums(p)["str"])
	return s


## a 邊對 b 邊的相剋倍率：幫別國打時一邊可能有兩國的兵，照兵力加權
static func edge(a: Array, b: Array, terrain: int) -> float:
	var s := 0.0
	for p in a:
		s += float(WorldState.sums(p)["str"]) * WorldBattle.edge(p["nation"], b[0]["nation"], terrain)
	return s / maxf(strength(a), 0.001) if s > 0.0 else 1.0


static func odds(a: Array, b: Array, terrain: int) -> float:
	return strength(a) * edge(a, b, terrain) / maxf(strength(b), 0.001)
