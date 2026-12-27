class_name WorldTribes
extends RefCounted
## 境外部落入侵長城（2026-12-27，最簡單的版本；只有五國地圖）。境外沒有據點：部落平時不在地圖上，入侵時才出現在長城外。
## 一次入侵：警報 → 幾天後在長城外紮營 → 一起進攻一座長城據點 → 攻下就佔據、當成根據地繼續往內打；沒打下來就退回境外、離開地圖。
## 行軍、圍城、攻打、結算都沿用 WorldCampaign 與 WorldSiege；佔到據點之後照一般領主行動（WorldLords），據點全丟了就撤回境外。
## 四個文化群各當成一國（"n" 蒼原、"o" 赤日、"f" 黑林、"m" 裂海），彼此不打（部落聯盟）；一次入侵是同一個文化群裡的 1～3 個部落。
## 領主是 LordDefs 裡有 tribe 的 25 位，id = "tribe_" + LordDefs 的 id。資料在 WorldState.raids：
##   {"seed" 這一局的亂數種子（每次重新開局，來的部落與時間都不同）, "next" 下一次警報的 tick, "last" 上次來的文化群, "rest" {領主 id: 何時可以再來},
##    "now" 進行中的入侵 {"nation", "tribes" [部落 id], "who" [領主 id], "target" 要打的據點, "at" 何時出現, "out" 已經出現}，沒有就是空的}

const NATIONS := ["n", "o", "f", "m"]

# --- 頻率與規模（暫定，改這裡就好）---
const FIRST_DAY := 30.0                    # 開局第幾天左右第一次警報（Leo 2026-12-27）
const FIRST_SWING := 3.0                   # 前後差幾天
const EVERY := Vector2(30.0, 40.0)         # 上一次入侵結束後，隔幾天看一次部落要不要來（Leo 2026-12-27）
const CHANCE := 2.0 / 3.0                  # 每次有多少機率會來；沒來就再隔 EVERY 天
const WARN_DAYS := 4.0                     # 警報後幾天出現在長城外
const CAMP_HOURS := 24.0                   # 在長城外紮營多久才進攻
const CAMP_GAP := Vector2(15, 10)          # 紮營時左右、前後隔多遠
const MAX_TRIBES := 3                      # 一次最多來幾個部落（最少一個）
const MAX_LORDS := 8                       # 地圖上最多同時幾位部落領主（含已經佔據據點的）
const DARE := Vector2(0.35, 0.85)          # 每次隨機一個數字：兵力比（已算城牆、守軍、城主）不到就再找一個部落一起來。數字越大越常攻下
const LIMIT_DAYS := 8.0                    # 出現後幾天還沒攻下就撤
const REST_DAYS := 25.0                    # 撤回境外的領主隔幾天才會再來，兵也補滿了
const SIZE := {"盟主": 170, "首領": 130}   # 帶兵數，照頭銜；其他人 SIZE_OTHER
const SIZE_OTHER := 100
const PUSH_FIRST := 8.0                    # 佔到據點幾天後，開始一起出兵往內打
const PUSH_EVERY := 15.0                   # 之後每隔幾天
const PUSH_LORDS := 5
const RECLAIM_DAYS := 2.0                  # 被佔的國家最快幾天後召集領主收復
const RECLAIM_WORTH := 3.0                 # 國王挑目標時，被部落佔走的失土再乘幾倍

## 長城據點 → 部落在哪裡紮營（長城外約一天路程）。要打的就是這幾座
const CAMPS := {"b_wall_town": Vector2(-325, -45), "b_wall_castle": Vector2(-280, -140), "b_wall_south": Vector2(-405, 150)}

# --- 自動結算用的強弱（估的：照 2026-12-25 蠻族 100 對 100 野戰與攻守城電腦對打換算，不分地形）---
## 第一國的兵力乘上多少再跟部落比，寫法同 WorldDefs.MATCHUP
const EDGE := {
	"an": 1.18, "ao": 1.17, "af": 0.94, "am": 1.45, "bn": 0.85, "bo": 1.09, "bf": 0.90, "bm": 1.39, "cn": 1.16, "co": 1.0, "cf": 0.95, "cm": 1.41,
	"dn": 0.81, "do": 1.11, "df": 1.01, "dm": 1.33, "en": 1.19, "eo": 1.18, "ef": 0.99, "em": 1.51,
}
const STORM := {"n": 0.7, "o": 1.15, "f": 0.95, "m": 0.9}      # 攻城時再乘多少：蒼原全是騎兵，不擅長攻城
const HOLD := {"n": 0.65, "o": 1.15, "f": 0.85, "m": 1.5}      # 守城時再乘多少：裂海最會守


static func has(nation: String) -> bool:
	return nation in NATIONS


# ---------------------------------------------------------------------------
# 領主名冊
# ---------------------------------------------------------------------------
static var _lords := {}                    # 領主 id → 資料，欄位同 WorldDefs.parties，多一個 tribe


static func lords() -> Dictionary:
	if _lords.is_empty():
		for l in LordDefs.LORDS:
			if l.has("tribe"):
				_lords["tribe_" + l["id"]] = {"id": "tribe_" + l["id"], "name": TribeFlags.TRIBES[l["tribe"]]["name"] + LordDefs.full_name(l), "look": l["id"],
					"nation": l["fac"], "tribe": l["tribe"], "size": int(SIZE.get(l["title"], SIZE_OTHER)), "at": Vector2.ZERO}
	return _lords


## 不是部落領主就是空的
static func lord(id: String) -> Dictionary:
	return lords().get(id, {}) if id.begins_with("tribe_") else {}


## 這位領主、這座被佔的據點掛哪面旗：部落的，不是部落就用國家的
static func flag_of(id: String, nation: String) -> String:
	return lord(id).get("tribe", nation)


# ---------------------------------------------------------------------------
# 根據地
# ---------------------------------------------------------------------------
## 部落佔著的據點：自己打下的優先。沒有就是空的
static func base(w: WorldState, p: Dictionary) -> Dictionary:
	var best := {}
	for s in WorldDefs.settlements:
		if WorldSiege.nation(w, s) == p["nation"]:
			if w.owners[s["id"]]["by"] == p["id"]:
				return s
			best = s if best.is_empty() else best
	return best


## 打輸之後沒有地方退（沒有根據地，或根據地都被圍）：離開地圖
static func homeless(w: WorldState, p: Dictionary) -> bool:
	return has(p["nation"]) and not WorldDefs.settlements.any(func(s): return WorldSiege.nation(w, s) == p["nation"] and WorldSiege.at(w, s["id"]).is_empty())


## 退回境外：這一步結束時從地圖上拿掉。回傳的「據點」只有名字，給戰報用
static func leave(w: WorldState, p: Dictionary) -> Dictionary:
	var out := _exit(p["pos"])
	p["go"] = WorldState._no_go()
	p["siege"] = ""
	p["march"] = 0.0
	p["inside"] = ""
	p["plan"] = "home"
	p["pos"] = out
	p["gone"] = true
	WorldCampaign.leave(w, p)
	return {"id": "", "name": "長城外", "at": out}


## 最近的紮營地
static func _exit(from: Vector2) -> Vector2:
	var all: Array = CAMPS.values()
	return all.reduce(func(a, b): return a if from.distance_to(a) <= from.distance_to(b) else b)


static func _sweep(w: WorldState) -> void:
	for p in w.parties.filter(func(q): return q.get("gone", false)):
		w.parties.erase(p)
		w.raids["rest"][p["id"]] = w.ticks + _days(REST_DAYS)
		for q in w.parties:                    # 正在追他的停下來
			if q["go"]["kind"] == "party" and q["go"]["id"] == p["id"]:
				w.stop(q["id"])


# ---------------------------------------------------------------------------
# 部落領主的判斷（WorldLords.think 先問這裡）。回傳 true = 已經決定了；有根據地就照一般領主行動
# ---------------------------------------------------------------------------
static func think(w: WorldState, p: Dictionary) -> bool:
	if not has(p["nation"]) or not base(w, p).is_empty():
		return false
	if WorldSiege.storming(w, p):
		return true
	var c := WorldCampaign.of(w, p["id"])
	var late: bool = not c.is_empty() and w.ticks - int(c["since"]) > _days(LIMIT_DAYS)
	if p["plan"] != "home" and not late and WorldLords._worst_threat(w, p).is_empty():
		if (p["siege"] != "" and WorldSiege.stay(w, p)) or WorldCampaign.think(w, p):
			return true
	# 打不過、沒打下來、根據地丟了：走回長城外
	var out := _exit(p["pos"])
	if p["inside"] == "" and p["pos"].distance_to(out) < 6.0:
		leave(w, p)
	elif p["plan"] != "home" or p["go"]["kind"] != "point":
		WorldCampaign.leave(w, p)
		p["plan"] = "home"
		if not w.go_point(p["id"], out):
			leave(w, p)
	return true


## 駐地被部落盯上的領主回去守著，不出門巡邏。回傳那座據點（"" = 沒事）
static func post(w: WorldState, p: Dictionary) -> String:
	var r: Dictionary = w.raids.get("now", {})
	if r.is_empty() or has(p["nation"]) or WorldDefs.party_def(p["id"]).get("seat", "") != r["target"]:
		return ""
	var s := WorldDefs.settlement(r["target"])
	return s["id"] if WorldSiege.nation(w, s) == p["nation"] and WorldSiege.at(w, s["id"]).is_empty() else ""


# ---------------------------------------------------------------------------
# 入侵
# ---------------------------------------------------------------------------
static func fresh() -> Dictionary:
	return {"seed": 0, "next": _days(FIRST_DAY), "last": "", "rest": {}, "now": {}}


## 真的開新局時（畫面）給一個隨機種子；檢查與模擬不呼叫，每次結果才會相同
static func start(w: WorldState, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	w.raids["seed"] = seed_value
	w.raids["next"] = _days(FIRST_DAY + rng.randf_range(-FIRST_SWING, FIRST_SWING))


## 讀存檔：JSON 的數字讀回來是小數；沒有這一段的舊存檔，從讀檔時起算第一次
static func read(d: Dictionary, ticks: int) -> Dictionary:
	var out := fresh()
	if d.is_empty():
		out["next"] += ticks
		return out
	out["seed"] = int(d.get("seed", 0))
	out["next"] = int(d["next"])
	out["last"] = d["last"]
	for id in d["rest"]:
		out["rest"][id] = int(d["rest"][id])
	var r: Dictionary = d["now"].duplicate(true)
	if not r.is_empty() and CAMPS.has(r["target"]) and r["who"].all(func(id): return not lord(id).is_empty()):
		r["at"] = int(r["at"])
		out["now"] = r
	return out


static func tick(w: WorldState) -> void:
	_sweep(w)
	if w.ticks % int(1.0 / WorldState.TICK) != 0:
		return
	var r: Dictionary = w.raids["now"]
	if r.is_empty():
		if w.ticks >= int(w.raids["next"]):
			_warn(w, WARN_DAYS)
	elif not r["out"]:
		if w.ticks >= int(r["at"]):
			_appear(w, r)
	elif WorldCampaign.by_nation(w, r["nation"]).is_empty():
		_over(w, r)
	_push(w)


## 警報：決定誰來、打哪座
static func _warn(w: WorldState, days: float) -> bool:
	var r := _plan(w)
	if r.is_empty():
		w.raids["next"] = w.ticks + _days(3.0)      # 沒有人能來，或長城據點都在部落手上
		return false
	r["at"] = w.ticks + _days(days)
	r["out"] = false
	w.raids["now"] = r
	w.raids["last"] = r["nation"]
	_say(w, r["target"], "長城外傳來警報：%s正在集結，約 %d 天後進攻%s" % [title(r), ceili(days + CAMP_HOURS / 24.0), WorldDefs.settlement(r["target"])["name"]])
	return true


## 「蒼原遊牧的蒼鷹部、逐日部」
static func title(r: Dictionary) -> String:
	return "%s的%s" % [TroopTree.faction(r["nation"])["name"], "、".join(r["tribes"].map(func(t): return TribeFlags.TRIBES[t]["name"]))]


## 決定打哪座長城據點、哪個文化群、來幾個部落：隨機排好順序，部落一個一個加，加到覺得打得下（DARE）為止。
## 都不夠強就挑兵力比最高的那一組。已經佔著據點的文化群可以連續來（增援）
static func _plan(w: WorldState) -> Dictionary:
	var here := w.parties.filter(func(p): return has(p["nation"])).size()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([w.raids["seed"], w.ticks, "raid"])
	var dare := rng.randf_range(DARE.x, DARE.y)
	var best := {}
	var most := 0.0
	for id: String in _shuffled(CAMPS.keys(), rng):
		var s := WorldDefs.settlement(id)
		var owner := WorldSiege.nation(w, s)
		if has(owner) or not WorldSiege.at(w, id).is_empty() or WorldSiege._last(w, owner):
			continue
		for nation: String in _shuffled(NATIONS, rng):
			if nation == w.raids["last"] and base(w, {"nation": nation, "id": ""}).is_empty():
				continue
			var free := _free(w, nation)
			var r := {"nation": nation, "tribes": [], "who": [], "target": id}
			for t: String in _shuffled(free.keys(), rng):
				if here + r["who"].size() + free[t].size() > MAX_LORDS:
					continue
				r["tribes"].append(t)
				r["who"].append_array(free[t])
				var k := WorldSiege.odds(w, r["who"].map(func(q): return WorldState._new_party(lord(q))), s, _seated(w, s, owner))
				if k > most:
					most = k
					best = r.duplicate(true)
				if k >= dare:
					return r
				if r["tribes"].size() >= MAX_TRIBES:
					break
	return best


## 這個文化群能來的領主（不在地圖上、休整好了）：{部落: [領主 id…]}
static func _free(w: WorldState, nation: String) -> Dictionary:
	var out := {}
	for id in lords():
		if lord(id)["nation"] == nation and w.party(id).is_empty() and w.ticks >= int(w.raids["rest"].get(id, 0)):
			out[lord(id)["tribe"]] = out.get(lord(id)["tribe"], []) + [id]
	return out


## 出門在外、聽到警報會回來守的城主
static func _seated(w: WorldState, s: Dictionary, owner: String) -> Array:
	return w.parties.filter(func(p): return p["nation"] == owner and p["inside"] != s["id"] and WorldDefs.party_def(p["id"]).get("seat", "") == s["id"])


static func _shuffled(list: Array, rng: RandomNumberGenerator) -> Array:
	var out := list.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var t = out[i]
		out[i] = out[k]
		out[k] = t
	return out


## 出現在長城外紮營，過 CAMP_HOURS 一起出發
static func _appear(w: WorldState, r: Dictionary) -> void:
	r["out"] = true
	var old := WorldCampaign.by_nation(w, r["nation"])      # 根據地正要出兵：先取消，一國一次只有一支大軍
	if not old.is_empty():
		WorldCampaign._end(w, old)
	var c := {"nation": r["nation"], "kind": "attack", "target": r["target"], "rally": r["target"], "camp": _pair(CAMPS[r["target"]]), "by": r["who"][0],
		"who": r["who"].duplicate(), "spots": r["who"].duplicate(), "since": w.ticks, "march": w.ticks + int(CAMP_HOURS / WorldState.TICK), "pace": 0.0}
	var army: Array = []
	for id in r["who"]:
		var p := WorldState._new_party(lord(id))
		p["pos"] = WorldCampaign.camp(c, id)
		p["plan"] = "rally"
		w.parties.append(p)
		army.append(p)
	c["by"] = WorldSiege._lead(army)["id"]
	c["pace"] = army.map(func(p): return WorldState.sums(p)["speed"]).min()
	w.campaigns.append(c)
	_say(w, r["target"], "%s出現在長城外，共 %d 支軍隊、%d 人，準備進攻%s" % [title(r), army.size(), WorldCampaign._men(army), WorldDefs.settlement(r["target"])["name"]])


static func _over(w: WorldState, r: Dictionary) -> void:
	var s := WorldDefs.settlement(r["target"])
	if WorldSiege.nation(w, s) != r["nation"]:
		_say(w, "", "%s沒有攻下%s，退回長城外" % [title(r), s["name"]])
	w.raids["now"] = {}
	w.raids["next"] = w.ticks + _days(_rest_span(hash([w.raids["seed"], w.ticks, r["target"]])))


## 這次結束到下一次警報隔幾天：每隔 EVERY 天擲一次，沒擲中就再隔 EVERY 天
static func _rest_span(seed_value: int) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var days := rng.randf_range(EVERY.x, EVERY.y)
	while rng.randf() >= CHANCE:
		days += rng.randf_range(EVERY.x, EVERY.y)
	return days


## 據點換主人時（WorldSiege._take）：部落打下的，通知玩家，也讓原本的國王早點召集收復
static func taken(w: WorldState, s: Dictionary, owner: String, lead: Dictionary) -> void:
	if not has(lead["nation"]):
		return
	w.calls[owner] = mini(int(w.calls.get(owner, WorldCampaign._first(owner))), w.ticks + _days(RECLAIM_DAYS))
	w.calls[lead["nation"]] = maxi(int(w.calls.get(lead["nation"], 0)), w.ticks + _days(PUSH_FIRST))
	w.events.append({"kind": "raid", "text": "", "toast": "%s攻下%s，部落越過長城了" % [TribeFlags.TRIBES[lord(lead["id"])["tribe"]]["name"], s["name"]]})


## 佔到據點的文化群每隔幾天一起出兵往內打，跟國王召集同一套
static func _push(w: WorldState) -> void:
	for nation: String in NATIONS:
		if w.calls.has(nation) and w.ticks >= int(w.calls[nation]) and WorldCampaign.by_nation(w, nation).is_empty() and not base(w, {"nation": nation, "id": ""}).is_empty():
			if not WorldCampaign._attack(w, nation):
				WorldCampaign._wait(w, nation, WorldDefs.CALL_RETRY)


static func _say(w: WorldState, town: String, text: String) -> void:
	w.events.append({"kind": "raid", "text": text, "toast": text if town != "" else ""})


## 測試用：馬上出現在長城外（不等警報）。回傳要打的據點 id，"" = 已經有一場或沒有人能來
static func test_now(w: WorldState) -> String:
	if not w.raids["now"].is_empty() or not _warn(w, 0.0):
		return ""
	w.events.clear()
	_appear(w, w.raids["now"])
	return w.raids["now"]["target"]


static func _days(d: float) -> int:
	return int(d * 24.0 / WorldState.TICK)


static func _pair(p: Vector2) -> Array:
	return [p.x, p.y]
