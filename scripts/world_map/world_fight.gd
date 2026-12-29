class_name WorldFight
extends RefCounted
## 野戰裡誰跟誰一邊：附近的友軍會一起上，所以可以多支軍隊對多支軍隊。領主之間、玩家參戰都用同一套。數值在 WorldDefs。
## 一場交戰（WorldState.fights）：{"a": id, "b": id, "al": [id…], "bl": [id…], "until": tick}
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


## 一邊的軍隊分成 [一開始就上場的, 場外等的]：照順序排，放得進 JOIN_MEN 的先上，帶頭的一定上場
static func split(team_: Array) -> Array:
	var out := [[], []]
	var men := 0
	for p in team_:
		var n: int = WorldState.count(p, "n")
		var fits: bool = out[0].is_empty() or men + n <= WorldDefs.JOIN_MEN
		men += n if fits else 0
		out[0 if fits else 1].append(p)
	return out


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
