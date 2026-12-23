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
	if p["fight"] != "":
		return
	if p["inside"] != "":
		if w.ticks >= int(p["rest"]) and WorldState.missing(p) == 0 and WorldState.count(p, "w") == 0 and _worst_threat(w, p).is_empty():
			_patrol(w, p)
		return
	if not _worst_threat(w, p).is_empty():
		_to_town(w, p, "flee")
		return
	if p["plan"] == "refill" or WorldState.count(p, "n") < WorldState.count(p, "cap") * WorldDefs.LORD_REFILL_AT:
		_to_town(w, p, "refill")
		return
	if _chase(w, p):
		return
	if p["plan"] != "patrol" or p["go"]["kind"] == "":
		_patrol(w, p)


## 看得到的敵軍。在據點裡、交戰中、剛脫身的不算
static func _enemies(w: WorldState, p: Dictionary, within: float) -> Array:
	var out: Array = []
	for q in w.parties:
		if q["nation"] != p["nation"] and q["inside"] == "" and q["fight"] == "" and w.ticks >= int(q["safe"]) \
				and p["pos"].distance_to(q["pos"]) <= within:
			out.append(q)
	return out


## 近處強到打不過的敵軍（最近的那支），沒有就是空的。沒有兵的軍隊看到誰都要跑
static func _worst_threat(w: WorldState, p: Dictionary) -> Dictionary:
	var mine := WorldBattle.party_strength(p)
	var best := {}
	for q in _enemies(w, p, WorldDefs.LORD_FEAR_RANGE):
		if WorldBattle.party_strength(q) > mine * WorldDefs.LORD_FEAR and WorldState.count(q, "n") > 0 \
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
	var chasing: String = p["go"]["id"] if p["plan"] == "chase" and p["go"]["kind"] == "party" else ""
	if chasing != "" and (w.ticks - int(p["since"])) * WorldState.TICK > WorldDefs.LORD_CHASE_HOURS:
		p["skip"] = w.ticks + int(WorldDefs.LORD_CHASE_HOURS / WorldState.TICK)     # 追不上：先不追任何人
		return false
	if w.ticks < int(p["skip"]):
		return false
	var mine := WorldBattle.party_strength(p)
	var best := {}
	for q in _enemies(w, p, WorldDefs.LORD_SIGHT):
		if mine < WorldBattle.party_strength(q) * WorldDefs.LORD_DARE:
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


## 下一個巡邏點：同國的領主錯開，不會擠在一起
static func _patrol(w: WorldState, p: Dictionary) -> void:
	var pts: Array = WorldDefs.PATROL[p["nation"]]
	p["plan"] = "patrol"
	p["leg"] = int(p["leg"]) + 1
	var k := absi(hash([p["id"], p["leg"]])) % pts.size()
	if p["pos"].distance_to(pts[k]) < 1.0:
		k = (k + 1) % pts.size()
	w.go_point(p["id"], pts[k])
