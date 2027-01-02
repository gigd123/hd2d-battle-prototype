class_name WorldLords
extends RefCounted
## 領主在大地圖上怎麼行動（大地圖第 4 步，刻意做得簡單）。只下命令，移動與交戰由 WorldState 執行。數值在 WorldDefs。
## 每半小時依序判斷，前面的成立就不看後面：
##   1. 附近有強很多的敵軍 → 逃向己方據點
##   2. 兵力低於一半 → 回據點補兵（補滿才出來）
##   3. 附近有打得贏的敵軍 → 追（追太久、跑太遠就放棄）
##   4. 都沒有 → 換下一段路時，看要不要解圍、幫忙圍城、攻城（WorldSiege.idea），不然就在己方據點與國境之間巡邏
## 正在圍城的：怕了、兵太少、沒有勝算才走，見 WorldSiege.stay
## 把握多大才打、多怕才逃、追多久，因人而異：性格與交情見 WorldTemper
## p["plan"] = 目前在做什麼："patrol"、"refill"、"flee"、"chase"、"aid"（朋友被追，去打追他的人）、"siege"、"relief"、"rally"（跟著國王的大軍時見 WorldCampaign）

const PLAN_NAMES := {"patrol": "巡邏", "refill": "回據點補兵", "flee": "撤往據點", "chase": "追擊", "aid": "救援友軍", "siege": "攻城", "relief": "解圍", "rally": "集結", "home": "撤回境外"}


## 這位領主的固定資料，國籍照現在的（投向別國之後，駐地、作風跟著新的國家）
static func def_of(p: Dictionary) -> Dictionary:
	var d := WorldDefs.party_def(p["id"])
	if d.get("nation", p["nation"]) != p["nation"]:
		d = d.duplicate()
		d["nation"] = p["nation"]
	return d


static func think(w: WorldState, p: Dictionary) -> void:
	if p["fight"] != "":
		return
	if WorldBandits.is_one(p):
		WorldBandits.think(w, p)
		return
	if WorldTribes.think(w, p):                # 還沒有根據地的境外部落
		return
	if p["village"]:                           # 只有村莊的小領主平時待在村裡，國王召集才出門；村莊丟了住別座城，收復後回去
		_village(w, p)
		return
	if WorldSiege.storming(w, p):
		return
	if p["inside"] != "":
		var g := WorldSiege.at(w, p["inside"])
		if not g.is_empty():                   # 被圍：打得贏才出城迎戰
			_sortie(w, p, g)
			return
		if WorldCampaign.think(w, p):
			return
		if w.ticks >= maxi(int(p["rest"]), int(p["stay"])) and WorldState.sums(p)["n"] >= WorldState.sums(p)["cap"] and _worst_threat(w, p).is_empty():
			_patrol(w, p)
		return
	if not _worst_threat(w, p).is_empty():
		_to_town(w, p, "flee")
		return
	if p["siege"] != "" and WorldSiege.stay(w, p):
		return
	if WorldCampaign.think(w, p):
		return
	if p["plan"] == "refill" or WorldState.sums(p)["n"] < WorldState.sums(p)["cap"] * WorldDefs.LORD_REFILL_AT * WorldTemper.rate(p, "refill"):
		_to_town(w, p, "refill")
		return
	if _chase(w, p):
		return
	if p["go"]["kind"] == "" or not p["plan"] in ["patrol", "siege", "relief"]:
		_patrol(w, p)


static func _village(w: WorldState, p: Dictionary) -> void:
	if WorldSiege.storming(w, p):
		return
	if p["inside"] == "":
		if not _worst_threat(w, p).is_empty():
			_to_town(w, p, "flee")
			return
		if p["siege"] != "" and WorldSiege.stay(w, p):
			return
	if WorldCampaign.think(w, p):
		return
	var seat := WorldState.home(w, p)
	var there: bool = seat["kind"] == "village" and WorldSiege.at(w, seat["town"]).is_empty()
	if p["inside"] != "":
		if p["inside"] != seat["id"] and there and w.ticks >= int(p["rest"]) and WorldSiege.at(w, p["inside"]).is_empty():
			p["plan"] = "patrol"
			w.go_town(p["id"], seat["id"])
	elif p["go"]["kind"] != "town":
		p["plan"] = "patrol"
		w.go_town(p["id"], seat["id"] if there else w.nearest_town(p)["id"])


static func _sortie(w: WorldState, p: Dictionary, g: Dictionary) -> void:
	var by := WorldSiege.besiegers(w, g["town"])
	if g["storm"] or by.is_empty() or w.ticks < int(p["rest"]):
		return
	if by.any(func(q): return q["fight"] != "") or WorldBattle.odds(p, by[0]) * WorldState.sums(by[0])["str"] < WorldSiege._total(by) * WorldDefs.LORD_DARE * WorldTemper.rate(p, "dare"):
		return
	p["plan"] = "chase"
	p["since"] = w.ticks
	w.go_party(p["id"], by[0]["id"])


## 看得到的敵軍。在據點裡、交戰中、剛脫身的不算
static func _enemies(w: WorldState, p: Dictionary, within: float) -> Array:
	var out: Array = []
	var at: Vector2 = p["pos"]
	for q in w.parties:                        # 先比距離：大多數在這裡就排除了
		if at.distance_to(q["pos"]) <= within and WorldDiplomacy.foes(w, p, q) \
				and not WorldBandits.is_one(q) and q["inside"] == "" and q["fight"] == "" and not WorldSiege.storming(w, q) and w.ticks >= int(q["safe"]) \
				and (WorldDefs.grid == null or WorldDefs.grid.clear(p["pos"], q["pos"])):      # 隔著山、河、牆的不管
			out.append(q)
	return out


## 近處強到打不過的敵軍（最近的那支），沒有就是空的。沒有兵的軍隊看到誰都要跑
static func _worst_threat(w: WorldState, p: Dictionary) -> Dictionary:
	var best := {}
	var help := WorldCampaign.mass(w, p) * WorldTemper.rate(p, "brave")      # 一起行軍、圍城的友軍也算進來
	for q in _enemies(w, p, WorldDefs.LORD_FEAR_RANGE * WorldDefs.stretch):
		if WorldBattle.odds(p, q) * help / WorldCampaign.mass(w, q) * WorldDefs.LORD_FEAR < 1.0 and WorldState.sums(q)["n"] > 0 \
				and (best.is_empty() or p["pos"].distance_to(q["pos"]) < p["pos"].distance_to(best["pos"])):
			best = q
	return best


static func _to_town(w: WorldState, p: Dictionary, plan: String) -> void:
	if p["plan"] == plan and p["go"]["kind"] == "town":
		return
	p["plan"] = plan
	w.go_town(p["id"], w.nearest_town(p)["id"])


## 找最近的、打得贏的敵軍去追；已經在追就看要不要放棄。回傳有沒有在追
static func _chase(w: WorldState, p: Dictionary) -> bool:
	var patience := WorldDefs.LORD_CHASE_HOURS * WorldDefs.stretch / WorldDefs.pace * WorldTemper.rate(p, "chase")
	var chasing: String = p["go"]["id"] if p["plan"] in ["chase", "aid"] and p["go"]["kind"] == "party" else ""
	if chasing != "" and (w.ticks - int(p["since"])) * WorldState.TICK > patience:
		p["skip"] = w.ticks + int(patience / WorldState.TICK)     # 追不上：先不追任何人
		return false
	if w.ticks < int(p["skip"]):
		return false
	if _reinforce(w, p, chasing):
		return true
	var best := {}
	var aid := false                           # 朋友正被追：遠一點也去，先救他
	var sight := WorldDefs.LORD_SIGHT * WorldDefs.stretch
	for q in _enemies(w, p, sight * (WorldTemper.AID_REACH if WorldBonds.on() else 1.0)):
		var mate := WorldTemper.hunted(w, p, q) if WorldBonds.on() else {}
		var d: float = p["pos"].distance_to(q["pos"])
		if (mate.is_empty() and (aid or d > sight)) or not _may_chase(p, q) or WorldTemper.friends(w, p["id"], q["id"]):      # 朋友投向別國了：不主動打他
			continue
		var k := WorldBattle.odds(p, q) * WorldCampaign.mass(w, p) / WorldCampaign.mass(w, q)
		if not mate.is_empty():
			k *= (1.0 + float(WorldState.sums(mate)["str"]) / maxf(WorldState.sums(p)["str"], 0.001)) / WorldTemper.AID_DARE
		if k < WorldDefs.LORD_DARE * WorldTemper.rate(p, "dare"):
			continue
		if best.is_empty() or (not mate.is_empty() and not aid) or d < p["pos"].distance_to(best["pos"]):
			best = q
			aid = not mate.is_empty()
	if best.is_empty():
		return false
	if best["id"] != chasing:
		if chasing == "":
			p["since"] = w.ticks
		w.go_party(p["id"], best["id"])
	p["plan"] = "aid" if aid else "chase"
	return true


## 看得到的地方有友軍正在交戰：加上自己打得贏、友軍還沒穩贏，就趕過去。走近了 WorldFight.step 會讓他加入
static func _reinforce(w: WorldState, p: Dictionary, chasing: String) -> bool:
	for f in w.fights:
		var at: Vector2 = w.party(f["a"])["pos"]
		if p["pos"].distance_to(at) > WorldDefs.LORD_SIGHT * WorldDefs.stretch or (WorldDefs.grid != null and not WorldDefs.grid.clear(p["pos"], at)):
			continue
		for t in 2:
			var ours: Array = WorldFight.side(f, t).map(w.party)
			var theirs: Array = WorldFight.side(f, 1 - t).map(w.party)
			if ours[0]["nation"] != p["nation"] or theirs[0]["nation"] == p["nation"] or not _may_chase(p, theirs[0]) or WorldTemper.side_with(w, ours[0]["id"], p["id"]) < 0:
				continue
			var here := WorldDefs.terrain_at(at)
			if WorldFight.odds(ours, theirs, here) >= WorldDefs.SIEGE_ENOUGH or WorldFight.odds(ours + [p], theirs, here) < WorldDefs.REINFORCE * WorldTemper.rate(p, "dare"):
				continue
			var foe: String = theirs[0]["id"]
			if chasing != foe:
				p["since"] = w.ticks
				w.go_party(p["id"], foe)
			p["plan"] = "aid"
			return true
	return false


## 不追出國境的國家：只打踏進自己國境的敵軍
static func _may_chase(p: Dictionary, q: Dictionary) -> bool:
	return WorldDefs.grid == null or WorldDefs.STANCE[p["nation"]]["out"] or WorldDefs.grid.nation_at(q["pos"]) == p["nation"]


## 下一個巡邏點：同國的領主錯開，不會擠在一起
static func _patrol(w: WorldState, p: Dictionary) -> void:
	p["plan"] = "patrol"
	var post := WorldTribes.post(w, p)
	if post != "":                             # 部落要來打他的駐地：回去守著
		w.go_town(p["id"], post)
		return
	p["leg"] = int(p["leg"]) + 1
	var raid_leg := WorldTemper.raids_now(p)
	var go := WorldSiege.idea(w, p, raid_leg)
	if not go.is_empty():
		p["plan"] = go["plan"]
		if w.go_town(p["id"], go["town"]):
			return
		p["plan"] = "patrol"
	var seat: String = WorldState.home(w, p).get("id", "")
	if seat != "" and int(p["leg"]) % WorldDefs.HOME_SHARE == 0 and p["inside"] != seat:      # 五國地圖：巡幾段就回駐地待一陣子
		p["stay"] = w.ticks + int((WorldDefs.HOME_HOURS + WorldState.path_hours(p, WorldDefs.grid.find_path(p["pos"], WorldState.gate(WorldDefs.settlement(seat))))) / WorldState.TICK)
		w.go_town(p["id"], seat)
		return
	var pts := _beat(w, p)
	if WorldDefs.grid and raid_leg:
		var raid := _raid(w, p)
		if not raid.is_empty():
			pts = raid
	var k := absi(hash([p["id"], p["leg"]])) % pts.size()
	if p["pos"].distance_to(pts[k]) < 1.0:
		k = (k + 1) % pts.size()
	w.go_point(p["id"], pts[k])


static var _beats := {}                    # [領主 id, 現在的駐地] → 駐守時的巡邏點（五國地圖，從駐地算出來，只算一次）


## 這位領主輪流去的地方。A、B 原型是手寫的；五國地圖從駐地算，據點搬家、駐地丟了會自動跟著走
static func _beat(w: WorldState, p: Dictionary) -> Array:
	if WorldDefs.grid == null:
		return WorldDefs.PATROL[p["nation"]]
	var d := def_of(p)
	if d.get("field", false):
		var out := _own_border(w, d) + _raid(w, p)
		if not out.is_empty():                 # 沒有跟任何國家交戰：跟駐守的一樣待在駐地附近
			return out
	var home := WorldState.home(w, p)
	var key := [p["id"], home["id"]]
	if not _beats.has(key):
		_beats[key] = _guard_points(d, home)
	return _beats[key]


static var _warmed := {}


## 先把第一次會慢的東西算好（兵種資料、巡邏點，一位約 0.01～0.05 秒）。畫面在開場時一幀算一位，走起來才不會頓。回傳還有沒有沒算的
static func warm(w: WorldState) -> bool:
	if WorldDefs.grid == null:
		return false
	for p in w.parties:
		if WorldBandits.is_one(p):
			continue
		var key := [p["id"], WorldState.home(w, p).get("id", "")]
		if p["id"] != WorldDefs.PLAYER and not _warmed.has(key):
			_warmed[key] = true
			WorldState.sums(p)
			WorldSiege._guard_strength(p["nation"], 1)
			if not p["village"] and key[1] != "":      # 還沒有根據地的境外部落不巡邏
				_beat(w, p)
			return true
	return false


## 走過去最近的幾座敵國據點外面：幾座看國王的作風與他的性格，keep 的不去
static func _raid(w: WorldState, p: Dictionary) -> Array:
	var d := def_of(p)
	var n := WorldTemper.raid_count(d)
	var out: Array = []
	for r in WorldDefs.grid.roads(WorldState.home(w, p)["id"]):
		if out.size() >= n or float(r[1]) > WorldDefs.RAID_FAR:
			break
		var s := WorldDefs.settlement(r[0])
		if WorldDiplomacy.hostile(w, WorldSiege.nation(w, s), d["nation"]):
			out.append(_outside(s))
	return out


## 駐守：駐地外圍兩圈、直直走得到的點（太少時加幾個要繞路的）。境外（長城外、北方雪山）不去；keep、homeland 的連國境都不出
static func _guard_points(d: Dictionary, seat: Dictionary) -> Array:
	var g := WorldDefs.grid
	var home := WorldState.gate(seat)
	var out: Array = [home]
	var detour: Array = []
	for r in WorldDefs.BEAT_RINGS:
		for k in 8:
			var at := g.open_near(home + Vector2.from_angle(TAU * k / 8.0) * r * WorldDefs.stretch, 8.0 * WorldDefs.stretch)
			if at == Vector2.INF or g.nation_at(at) == "" or ((d.get("keep", false) or d.get("homeland", false)) and g.nation_at(at) != d["nation"]):
				continue
			if g.clear(home, at):
				out.append(at)
			else:
				detour.append(at)
	if out.size() < WorldDefs.GUARD_MIN:           # 島上、山谷裡直直走不出去：改去繞一點路就到的地方
		var cost := func(q): return g.path_cost(home, g.find_path(home, q))
		detour = detour.map(func(q): return [cost.call(q), q])
		detour.sort()
		out.append_array(detour.slice(0, WorldDefs.GUARD_MIN).map(func(e): return e[1]))
	return out


## 自己邊境據點的外面：離敵國據點最近的幾座
static func _own_border(w: WorldState, d: Dictionary) -> Array:
	var gaps: Array = []
	for s in WorldDefs.settlements:
		if s["capital"] or WorldSiege.nation(w, s) != d["nation"]:
			continue
		for r in WorldDefs.grid.roads(s["id"]):      # 近的在前，第一座敵國的就是最近的
			if WorldDiplomacy.hostile(w, WorldSiege.nation(w, WorldDefs.settlement(r[0])), d["nation"]):
				gaps.append([r[1], s["id"]])
				break
	gaps.sort()
	return gaps.slice(0, WorldDefs.BORDER_SPOTS).map(func(e): return _outside(WorldDefs.settlement(e[1])))


static func _outside(s: Dictionary) -> Vector2:
	return WorldDefs.grid.open_near(WorldState.gate(s) + Vector2(0, 12))
