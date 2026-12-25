class_name WorldLords
extends RefCounted
## 領主在大地圖上怎麼行動（大地圖第 4 步，刻意做得簡單）。只下命令，移動與交戰由 WorldState 執行。數值在 WorldDefs。
## 每半小時依序判斷，前面的成立就不看後面：
##   1. 附近有強很多的敵軍 → 逃向己方據點
##   2. 兵力低於一半 → 回據點補兵（補滿才出來）
##   3. 附近有打得贏的敵軍 → 追（追太久、跑太遠就放棄）
##   4. 都沒有 → 在己方據點與國境之間巡邏
## p["plan"] = 目前在做什麼："patrol"、"refill"、"flee"、"chase"

const PLAN_NAMES := {"patrol": "巡邏", "refill": "回據點補兵", "flee": "撤往據點", "chase": "追擊"}


static func think(w: WorldState, p: Dictionary) -> void:
	if p["fight"] != "" or p["village"]:       # 只有村莊的小領主等國王召集（還沒做），平時待在村裡
		return
	if p["inside"] != "":
		if w.ticks >= maxi(int(p["rest"]), int(p["stay"])) and WorldState.sums(p)["n"] >= WorldState.sums(p)["cap"] and _worst_threat(w, p).is_empty():
			_patrol(w, p)
		return
	if not _worst_threat(w, p).is_empty():
		_to_town(w, p, "flee")
		return
	if p["plan"] == "refill" or WorldState.sums(p)["n"] < WorldState.sums(p)["cap"] * WorldDefs.LORD_REFILL_AT:
		_to_town(w, p, "refill")
		return
	if _chase(w, p):
		return
	if p["plan"] != "patrol" or p["go"]["kind"] == "":
		_patrol(w, p)


## 看得到的敵軍。在據點裡、交戰中、剛脫身的不算
static func _enemies(w: WorldState, p: Dictionary, within: float) -> Array:
	var out: Array = []
	var at: Vector2 = p["pos"]
	for q in w.parties:                        # 先比距離：大多數在這裡就排除了
		if at.distance_to(q["pos"]) <= within and WorldDefs.hostile(p["nation"], q["nation"]) \
				and q["inside"] == "" and q["fight"] == "" and w.ticks >= int(q["safe"]) \
				and (WorldDefs.grid == null or WorldDefs.grid.clear(p["pos"], q["pos"])):      # 隔著山、河、牆的不管
			out.append(q)
	return out


## 近處強到打不過的敵軍（最近的那支），沒有就是空的。沒有兵的軍隊看到誰都要跑
static func _worst_threat(w: WorldState, p: Dictionary) -> Dictionary:
	var best := {}
	for q in _enemies(w, p, WorldDefs.LORD_FEAR_RANGE * WorldDefs.stretch):
		if WorldBattle.odds(p, q) * WorldDefs.LORD_FEAR < 1.0 and WorldState.sums(q)["n"] > 0 \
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
	var patience := WorldDefs.LORD_CHASE_HOURS * WorldDefs.stretch / WorldDefs.pace
	var chasing: String = p["go"]["id"] if p["plan"] == "chase" and p["go"]["kind"] == "party" else ""
	if chasing != "" and (w.ticks - int(p["since"])) * WorldState.TICK > patience:
		p["skip"] = w.ticks + int(patience / WorldState.TICK)     # 追不上：先不追任何人
		return false
	if w.ticks < int(p["skip"]):
		return false
	var best := {}
	for q in _enemies(w, p, WorldDefs.LORD_SIGHT * WorldDefs.stretch):
		if WorldBattle.odds(p, q) < WorldDefs.LORD_DARE or not _may_chase(p, q):
			continue
		if best.is_empty() or p["pos"].distance_to(q["pos"]) < p["pos"].distance_to(best["pos"]):
			best = q
	if best.is_empty():
		return false
	if best["id"] != chasing:
		if chasing == "":
			p["since"] = w.ticks
		p["plan"] = "chase"
		w.go_party(p["id"], best["id"])
	return true


## 不追出國境的國家：只打踏進自己國境的敵軍
static func _may_chase(p: Dictionary, q: Dictionary) -> bool:
	return WorldDefs.grid == null or WorldDefs.STANCE[p["nation"]]["out"] or WorldDefs.grid.nation_at(q["pos"]) == p["nation"]


## 下一個巡邏點：同國的領主錯開，不會擠在一起
static func _patrol(w: WorldState, p: Dictionary) -> void:
	p["plan"] = "patrol"
	p["leg"] = int(p["leg"]) + 1
	var seat: String = WorldDefs.party_def(p["id"]).get("seat", "")
	if seat != "" and int(p["leg"]) % WorldDefs.HOME_SHARE == 0 and p["inside"] != seat:      # 五國地圖：巡幾段就回駐地待一陣子
		p["stay"] = w.ticks + int((WorldDefs.HOME_HOURS + WorldState.path_hours(p, WorldDefs.grid.find_path(p["pos"], WorldState.gate(WorldDefs.settlement(seat))))) / WorldState.TICK)
		w.go_town(p["id"], seat)
		return
	var pts := _beat(p)
	if WorldDefs.grid and int(p["leg"]) % WorldDefs.HOME_SHARE == WorldDefs.HOME_SHARE / 2:
		var raid := _raid(p)
		if not raid.is_empty():
			pts = raid
	var k := absi(hash([p["id"], p["leg"]])) % pts.size()
	if p["pos"].distance_to(pts[k]) < 1.0:
		k = (k + 1) % pts.size()
	w.go_point(p["id"], pts[k])


static var _beats := {}                    # 領主 id → 巡邏點（五國地圖，從駐地算出來，只算一次）


## 這位領主輪流去的地方。A、B 原型是手寫的；五國地圖從駐地算，據點搬家會自動跟著走
static func _beat(p: Dictionary) -> Array:
	if WorldDefs.grid == null:
		return WorldDefs.PATROL[p["nation"]]
	if not _beats.has(p["id"]):
		var d := WorldDefs.party_def(p["id"])
		_beats[p["id"]] = _own_border(d) + _raid(p) if d.get("field", false) else _guard_points(d)
	return _beats[p["id"]]


## 先把一位領主的巡邏點算好（要找好幾條路，約 0.05～0.1 秒）。畫面在開場時一幀算一位，走起來才不會頓。回傳還有沒有沒算的
static func warm(w: WorldState) -> bool:
	if WorldDefs.grid == null:
		return false
	for p in w.parties:
		if p["id"] != WorldDefs.PLAYER and not p["village"] and not (_beats.has(p["id"]) and _raids.has(p["id"])):
			_beat(p)
			_raid(p)
			return true
	return false


static var _raids := {}                    # 領主 id → 去騷擾的敵國據點外面


## 走過去最近的幾座敵國據點外面：幾座看國王的作風（STANCE），keep 的不去
static func _raid(p: Dictionary) -> Array:
	if not _raids.has(p["id"]):
		var d := WorldDefs.party_def(p["id"])
		_raids[p["id"]] = [] if d.get("keep", false) else _raid_points(d, int(WorldDefs.STANCE[d["nation"]]["field" if d.get("field", false) else "guard"]))
	return _raids[p["id"]]


## 駐守：駐地外圍兩圈、直直走得到的點（太少時加幾個要繞路的）。境外（長城外、北方雪山）不去；keep 的連國境都不出
static func _guard_points(d: Dictionary) -> Array:
	var g := WorldDefs.grid
	var home := WorldState.gate(WorldDefs.settlement(d["seat"]))
	var out: Array = [home]
	var detour: Array = []
	for r in WorldDefs.BEAT_RINGS:
		for k in 8:
			var at := g.open_near(home + Vector2.from_angle(TAU * k / 8.0) * r * WorldDefs.stretch, 8.0 * WorldDefs.stretch)
			if at == Vector2.INF or g.nation_at(at) == "" or (d.get("keep", false) and g.nation_at(at) != d["nation"]):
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
static func _own_border(d: Dictionary) -> Array:
	var foes := WorldDefs.settlements.filter(func(s): return WorldDefs.hostile(s["nation"], d["nation"]))
	var own := WorldDefs.settlements.filter(func(s): return s["nation"] == d["nation"] and not s["capital"])
	var gap := func(s): return foes.map(func(f): return (s["at"] as Vector2).distance_to(f["at"])).min()
	own.sort_custom(func(a, b): return gap.call(a) < gap.call(b))
	return own.slice(0, WorldDefs.BORDER_SPOTS).map(_outside)


static func _outside(s: Dictionary) -> Vector2:
	return WorldDefs.grid.open_near(WorldState.gate(s) + Vector2(0, 12))


## 走過去最近的 n 座敵國據點外面。直線最近的兩倍座數才找路，不用每座都算
static func _raid_points(d: Dictionary, n: int) -> Array:
	var g := WorldDefs.grid
	var home := WorldState.gate(WorldDefs.settlement(d["seat"]))
	var foes: Array = WorldDefs.settlements.filter(func(s): return WorldDefs.hostile(s["nation"], d["nation"])).map(_outside)
	foes.sort_custom(func(a, b): return home.distance_to(a) < home.distance_to(b))
	foes = foes.slice(0, n * 2).map(func(at): return [g.path_cost(home, g.find_path(home, at)), at])
	foes.sort()
	return foes.slice(0, n).map(func(f): return f[1])
