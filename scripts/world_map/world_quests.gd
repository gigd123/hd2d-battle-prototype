class_name WorldQuests
extends RefCounted
## 通用任務（2026-12-28，只有五國地圖）：國王、領主、鎮長、管家、村長、旅店都會託你辦事。數值都在最上面，全部暫定；視窗在 WorldQuestsUi，旅店的傭兵在 WorldInn。
## 只有自己國家的人會託你。做完馬上拿到酬勞，不用回去覆命；要交人的才要去找託你的人。
##
## 誰託的用一個字串記（key）："lord:領主 id"、"office:據點 id"（鎮長、管家、村長）、"inn:據點 id"
## 資料在 WorldState.quests：
##   on     接下的任務 [任務…]　　n  編到第幾號　　done  做完幾件
##   board  {key: {"k": 第幾批, "list": [還沒接的任務…]}}，換批就重出
##   sour   {key: 到第幾個 tick 為止不再託你}：上次沒辦好
##   hired  旅店這一批已經雇走的傭兵，見 WorldInn
## 任務 = {"id", "kind", "from": key, "to": 對象（據點、軍隊、國家的 id）, "days" 期限幾天, "until" 到第幾個 tick, "gold", "renown", "bond",
##         "n" 要幾個, "got" 做了幾個, 另外 patrol 有 "list" 還沒去的村莊、recruits 有 "unit"、"tier"、goods 有 "what"、bounty 有 "gang"（名字）、escort 有 "start"（全程多遠）、"sprung"（遇過埋伏沒）}

const MAX := 5                             # 同時最多幾件
const EVERY := 5.0                         # 每位隔幾天換一批事情
const SOUR_DAYS := 5.0                     # 沒辦好，幾天內不再託你
const KING_RENOWN := 100                   # 國王只找有名聲的人
## 誰會託什麼：各種的比重
const ASK := {
	"king": {"relief": 6.0, "take": 3.0, "beat": 2.0, "recruits": 2.0},
	"lord": {"relief": 2.0, "bounty": 2.0, "letter": 3.0, "recruits": 2.0, "beat": 2.0},
	"mayor": {"bounty": 2.0, "goods": 3.0, "escort": 2.0},
	"steward": {"bounty": 2.0, "patrol": 3.0, "recruits": 2.0},
	"elder": {"bounty": 3.0, "goods": 2.0},
	"inn": {"escort": 3.0, "bounty": 2.0, "goods": 1.0},
}
const MANY := {"king": 2, "lord": 1, "mayor": 2, "steward": 1, "elder": 1, "inn": 2}
## 領主的性格喜歡託什麼：比重再乘幾倍
const LIKE := {"warlike": {"beat": 2.5}, "kind": {"bounty": 2.0}, "wary": {"letter": 0.4}}
const PAY := {"greedy": 0.8}               # 貪利的給得少
const PAY_KING := 1.3
## 每一種：期限（0 = 照路程算）、聲望、好感（鎮長、管家、村長託的，好感算給這裡的領主，只有 BOND_OFFICE）
const KINDS := {
	"bounty": {"name": "剿匪", "days": 10, "renown": 5, "bond": 3},
	"letter": {"name": "送信", "days": 0, "renown": 2, "bond": 2},
	"goods": {"name": "運貨", "days": 0, "renown": 3, "bond": 2},
	"escort": {"name": "護送商人", "days": 0, "renown": 8, "bond": 3},
	"patrol": {"name": "巡視村莊", "days": 0, "renown": 3, "bond": 3},
	"recruits": {"name": "補充兵員", "days": 15, "renown": 5, "bond": 4},
	"beat": {"name": "打擊敵軍", "days": 20, "renown": 20, "bond": 5},
	"take": {"name": "攻下據點", "days": 25, "renown": 60, "bond": 8},
	"relief": {"name": "解圍", "days": 6, "renown": 40, "bond": 8},
}
const BOND_OFFICE := 1
const BOND_FAIL := -3
const BOND_FAIL_OFFICE := -1
# --- 酬勞（金）---
const GOLD_BOUNTY := Vector2(40, 7)        # 底、強盜每人；戰利品另外拿
const GOLD_LETTER := Vector2(30, 35)       # 底、每走一天
const GOLD_GOODS := Vector2(40, 45)
const GOLD_ESCORT := Vector2(80, 70)
const GOLD_PATROL := Vector2(50, 40)
const GOLD_RECRUITS := Vector2(40, 1.6)    # 底、徵兵價的幾倍
const GOLD_BEAT := 350
const GOLD_TAKE := {"castle": 800, "city": 1500, "capital": 2000}      # 攻下據點的獎金另外拿
const GOLD_RELIEF := 600
# --- 多遠、多少 ---
const NEAR := 150.0                        # 強盜離託你的人多遠以內
const TRIP := Vector2(80, 420)             # 運貨、護送：路程（換算成平原）
const SLACK := Vector2(2.0, 2.0)           # 期限 ＝ 路程天數 × x ＋ y 天
const MEN := {"beat": 40, "take": 60, "relief": 30}      # 你至少要有這麼多健康的人，才會託這種
const RECRUITS := {"steward": [2, Vector2i(6, 10)], "lord": [2, Vector2i(6, 12)], "king": [3, Vector2i(6, 10)]}      # 第幾階以上、幾人
const GOODS := ["糧食", "木料", "鹽", "布匹", "鐵料", "藥草"]
# --- 護送途中的埋伏 ---
const AMBUSH := 0.6                        # 遇到的機率
const AMBUSH_AT := 0.6                     # 剩下幾成路程時
const AMBUSH_MEN := Vector2(0.5, 0.9)      # 兵力是你的幾倍
const AMBUSH_FAR := 24.0                   # 在你前面多遠
const AMBUSH_SPEED := 1.1


static func on() -> bool:
	return WorldEco.on()


static func fresh() -> Dictionary:
	return {"on": [], "n": 0, "done": 0, "board": {}, "sour": {}, "hired": {}, "heard": []}


static func read(d: Dictionary) -> Dictionary:
	var out := fresh()
	out.merge(_whole(d), true)
	return out


## JSON 的數字讀回來都是小數；任務裡的數字全是整數
static func _whole(v: Variant) -> Variant:
	if v is float:
		return int(v)
	if v is Array:
		return v.map(_whole)
	if v is Dictionary:
		var out := {}
		for k in v:
			out[k] = _whole(v[k])
		return out
	return v


# ---------------------------------------------------------------------------
# 誰託的
# ---------------------------------------------------------------------------
static func _id(key: String) -> String:
	return key.get_slice(":", 1)


## "king"、"lord"、"mayor"、"steward"、"elder"、"inn"
static func role(key: String) -> String:
	match key.get_slice(":", 0):
		"lord":
			return "king" if _id(key) == WorldBonds.king_id(WorldDefs.party_def(_id(key))["nation"]) else "lord"
		"inn":
			return "inn"
	return {"city": "mayor", "castle": "steward", "village": "elder"}[WorldDefs.settlement(_id(key))["kind"]]


static func office_name(town: String) -> String:
	return {"city": "鎮長", "castle": "管家", "village": "村長"}[WorldDefs.settlement(town)["kind"]]


static func who(w: WorldState, key: String) -> String:
	if key.begins_with("lord:"):
		return w.party(_id(key)).get("name", "")
	return Lang.t("{0}的{1}", [WorldDefs.settlement(_id(key))["name"], "旅店" if key.begins_with("inn:") else office_name(_id(key))])


## 辦好、辦壞時，哪位領主對你的好感會變（"" = 沒有）
static func _friend(w: WorldState, key: String) -> String:
	if key.begins_with("lord:"):
		return _id(key)
	if key.begins_with("inn:"):
		return ""
	var s := WorldDefs.settlement(_id(key))
	var now := WorldSiege.keeper(w, s)
	if not now.is_empty():
		return now["id"] if WorldBonds.is_lord(now["id"]) else ""
	for l in WorldDefs.lords_at(s["id"]):
		if WorldBonds.serves(w, l):
			return WorldDefs.lord_id(l)
	return ""


static func _mine(w: WorldState, key: String) -> bool:
	var nation: String = w.player()["nation"]
	if key.begins_with("lord:"):
		return w.party(_id(key)).get("nation", "") == nation
	return WorldSiege.nation(w, WorldDefs.settlement(_id(key))) == nation


## 託你的人現在在哪座據點，或離哪座最近
static func _site(w: WorldState, key: String) -> Dictionary:
	if not key.begins_with("lord:"):
		return WorldDefs.settlement(_id(key))
	var p := w.party(_id(key))
	return WorldDefs.settlement(p["inside"]) if p["inside"] != "" else near(p["pos"])


static func near(at: Vector2) -> Dictionary:
	var best := {}
	for s in WorldDefs.settlements:
		if best.is_empty() or at.distance_to(s["at"]) < at.distance_to(best["at"]):
			best = s
	return best


## 為什麼現在沒有事情要託你（"" = 有）
static func closed(w: WorldState, key: String) -> String:
	if not _mine(w, key):
		return "別國的人不會把事情託給你"
	if role(key) == "king" and int(w.eco["renown"]) < KING_RENOWN:
		return Lang.t("國王只把事情交給有名聲的人：聲望要 {0}，現在 {1}", [KING_RENOWN, w.eco["renown"]])
	if key.begins_with("lord:") and WorldBonds.of(w, _id(key)) <= WorldBonds.COLD:
		return "對方討厭你，不想把事情交給你"
	var left := int(w.quests["sour"].get(key, 0)) - w.ticks
	if left > 0:
		return Lang.t("上次的事沒有辦好，{0} 天後再來", [ceili(left * WorldState.TICK / 24.0)])
	return ""


# ---------------------------------------------------------------------------
# 出任務
# ---------------------------------------------------------------------------
static func _batch(w: WorldState, key: String) -> int:
	return int(w.hours() / (EVERY * 24.0) + float(absi(hash(key)) % 100) / 100.0)


## 這位現在有哪些事可以接。同一批只出一次，接走就沒了，要等換批
static func board(w: WorldState, key: String) -> Array:
	if closed(w, key) != "":
		return []
	var k := _batch(w, key)
	var all: Dictionary = w.quests["board"]
	if int(all.get(key, {}).get("k", -1)) != k:
		for old in all.keys():                 # 順便丟掉別人過期的
			if int(all[old]["k"]) != _batch(w, old):
				all.erase(old)
		all[key] = {"k": k, "list": _draw_up(w, key, k)}
	all[key]["list"] = all[key]["list"].filter(func(q): return dead(w, q) == "")
	return all[key]["list"]


static func _draw_up(w: WorldState, key: String, k: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([key, k, "quest"])
	var who_ := role(key)
	var pool: Dictionary = ASK[who_].duplicate()
	var traits: Array = WorldBonds.nature(_id(key)) if key.begins_with("lord:") else []
	for t in traits:
		for kind in LIKE.get(t, {}):
			if pool.has(kind):
				pool[kind] *= float(LIKE[t][kind])
	var out: Array = []
	while out.size() < int(MANY[who_]) and not pool.is_empty():
		var kind: String = pool.keys()[_roll(rng, pool.values())]
		pool.erase(kind)
		var q := make(w, key, kind, rng)
		if q.is_empty():
			continue                           # 現在沒有這種事，換一種
		var pay := PAY_KING if who_ == "king" else 1.0
		for t in traits:
			pay *= float(PAY.get(t, 1.0))
		q["gold"] = roundi(int(q["gold"]) * pay / 5.0) * 5
		out.append(q)
	return out


static func _roll(rng: RandomNumberGenerator, share: Array) -> int:
	var x: float = rng.randf() * share.reduce(func(a, b): return a + b, 0.0)
	for i in share.size():
		x -= float(share[i])
		if x < 0.0:
			return i
	return share.size() - 1


## 出一件這種事；條件不合就是空的
static func make(w: WorldState, key: String, kind: String, rng: RandomNumberGenerator) -> Dictionary:
	var s := _site(w, key)
	var me := w.player()
	if WorldState.count(me, "n") < int(MEN.get(kind, 0)):
		return {}
	var q := {"id": 0, "kind": kind, "from": key, "to": "", "days": KINDS[kind]["days"], "until": 0, "gold": 0, "renown": KINDS[kind]["renown"],
		"bond": KINDS[kind]["bond"] if key.begins_with("lord:") else BOND_OFFICE, "n": 1, "got": 0}
	match kind:
		"bounty":
			var at: Vector2 = s["at"] if not key.begins_with("lord:") else w.party(_id(key))["pos"]
			var gangs := w.parties.filter(func(p): return WorldBandits.is_one(p) and not p.has("hunt") and at.distance_to(p["pos"]) < NEAR and not _wanted(w, p["id"]))
			if gangs.is_empty():
				return {}
			gangs.sort_custom(func(a, b): return WorldState.sums(a)["str"] < WorldState.sums(b)["str"])
			var fair := gangs.filter(func(p): return WorldBattle.odds(me, p) >= 0.8)
			var g: Dictionary = fair[rng.randi() % fair.size()] if not fair.is_empty() else gangs[0]      # 都太強就挑最弱的
			q["to"] = g["id"]
			q["gang"] = g["name"]              # 打散之後查不到名字
			q["gold"] = GOLD_BOUNTY.x + GOLD_BOUNTY.y * WorldState.count(g, "n")
		"letter":
			var them := w.parties.filter(func(p): return p["nation"] == me["nation"] and WorldBonds.is_lord(p["id"]) and p["id"] != _id(key) and p["pos"].distance_to(s["at"]) > TRIP.x)
			if them.is_empty():
				return {}
			var p: Dictionary = them[rng.randi() % them.size()]
			q["to"] = p["id"]
			_trip(q, p["pos"].distance_to(s["at"]) * 1.4, GOLD_LETTER)
			q["days"] += 3                     # 對方會到處走
		"goods", "escort":
			var from := WorldDefs.settlement(s.get("town", s["id"]))
			var to: Array = []
			if s["kind"] == "village":         # 村莊的東西運到自己的城、附近的城
				to.append([from["id"], maxf(from["at"].distance_to(s["at"]) * 1.3, 30.0)])
			for r in WorldDefs.grid.roads(from["id"]):
				if float(r[1]) >= TRIP.x and float(r[1]) <= (TRIP.x * 2.0 if s["kind"] == "village" else TRIP.y):
					to.append(r)
			to = to.filter(func(r): return WorldSiege.nation(w, WorldDefs.settlement(r[0])) == me["nation"] and WorldSiege.at(w, r[0]).is_empty())
			if to.is_empty():
				return {}
			var r: Array = to[rng.randi() % to.size()]
			q["to"] = r[0]
			_trip(q, float(r[1]), GOLD_GOODS if kind == "goods" else GOLD_ESCORT)
			if kind == "goods":
				q["what"] = rng.randi() % GOODS.size()
			else:
				q["start"] = int(s["at"].distance_to(WorldDefs.settlement(r[0])["at"]))
				q["sprung"] = rng.randf() >= AMBUSH      # 這一趟不會遇到的，一開始就當作遇過了
		"patrol":
			var v := WorldDefs.villages.filter(func(e): return WorldSiege.nation(w, e) == me["nation"])
			v.sort_custom(func(a, b): return s["at"].distance_squared_to(a["at"]) < s["at"].distance_squared_to(b["at"]))
			v = v.slice(0, 5)
			while v.size() > 3:
				v.remove_at(rng.randi() % v.size())
			if v.is_empty():
				return {}
			q["n"] = v.size()
			q["list"] = []
			var at: Vector2 = s["at"]
			var far := 0.0
			while not v.is_empty():            # 從這裡出發，每次去最近的一座：照這樣走的路程算期限
				v.sort_custom(func(a, b): return at.distance_squared_to(a["at"]) < at.distance_squared_to(b["at"]))
				far += at.distance_to(v[0]["at"])
				at = v[0]["at"]
				q["list"].append(v.pop_front()["id"])
			_trip(q, far * 1.4, GOLD_PATROL)
		"recruits":
			var r: Array = RECRUITS[role(key)]
			q["to"] = _id(key)
			q["tier"] = r[0]
			q["n"] = rng.randi_range(r[1].x, r[1].y)
			q["unit"] = 1 if rng.randf() < 0.35 else 0
			q["gold"] = GOLD_RECRUITS.x + GOLD_RECRUITS.y * int(q["n"]) * int(WorldEco.HIRE[int(r[0]) - 1])
		"beat":
			var foes := WorldDefs.settlements.filter(func(e): return WorldDiplomacy.hostile(w, WorldSiege.nation(w, e), me["nation"]))
			foes.sort_custom(func(a, b): return s["at"].distance_squared_to(a["at"]) < s["at"].distance_squared_to(b["at"]))
			if foes.is_empty():
				return {}
			q["to"] = WorldSiege.nation(w, foes[rng.randi() % mini(foes.size(), 8)])      # 離得近的國家
			q["gold"] = GOLD_BEAT
		"take":
			var goals: Array = []
			for e in WorldDefs.settlements:
				var g := WorldSiege.at(w, e["id"])
				if not WorldDiplomacy.hostile(w, WorldSiege.nation(w, e), me["nation"]) or WorldSiege._last(w, WorldSiege.nation(w, e)) or (not g.is_empty() and g["nation"] != me["nation"]):
					continue
				var from := WorldCampaign._rally(w, me["nation"], e["id"])
				if not from.is_empty() and float(from[1]) <= WorldDefs.CALL_REACH:
					goals.append([float(from[1]) * (1.0 if e["kind"] == "castle" else 1.6), e["id"]])      # 城堡優先
			if goals.is_empty():
				return {}
			goals.sort()
			q["to"] = goals[rng.randi() % mini(goals.size(), 4)][1]
			q["gold"] = GOLD_TAKE[WorldEco._size_of(WorldDefs.settlement(q["to"]))]
		"relief":
			var g := w.sieges.filter(func(e): return not e["storm"] and WorldSiege.nation(w, WorldDefs.settlement(e["town"])) == me["nation"])
			if g.is_empty():
				return {}
			q["to"] = g[rng.randi() % g.size()]["town"]
			q["gold"] = GOLD_RELIEF
	q["gold"] = int(q["gold"])
	return q


## 照路程算期限與酬勞
static func _trip(q: Dictionary, cost: float, pay: Vector2) -> void:
	var days := cost / (WorldDefs.BASE_SPEED * WorldDefs.pace * 24.0)
	q["days"] = ceili(days * SLACK.x + SLACK.y)
	q["gold"] = pay.x + pay.y * days


## 這股強盜已經有人託了
static func _wanted(w: WorldState, id: String) -> bool:
	var all: Array = w.quests["on"].duplicate()
	for b in w.quests["board"].values():
		all.append_array(b["list"])
	return all.any(func(q): return q["kind"] == "bounty" and q["to"] == id)


# ---------------------------------------------------------------------------
# 接、放棄、交人
# ---------------------------------------------------------------------------
static func from(w: WorldState, key: String) -> Array:
	return w.quests["on"].filter(func(q): return q["from"] == key)


static func accept(w: WorldState, q: Dictionary) -> bool:
	var list := board(w, q["from"])
	if w.quests["on"].size() >= MAX or not q in list:
		return false
	list.erase(q)
	w.quests["n"] += 1
	q["id"] = w.quests["n"]
	q["until"] = w.ticks + int(int(q["days"]) * 24.0 / WorldState.TICK)
	w.quests["on"].append(q)
	return true


static func drop(w: WorldState, q: Dictionary) -> String:
	return _fail(w, q, "放棄了")


## 名冊裡符合要求、健康的有幾人（補充兵員）
static func fit(w: WorldState, q: Dictionary) -> int:
	return w.player()["troops"].filter(func(r): return _fits(r, q)).reduce(func(n, r): return n + int(r["n"]), 0)


static func _fits(r: Dictionary, q: Dictionary) -> bool:
	return int(r["unit"]) == int(q["unit"]) and WorldEco.tier(r["loadout"]) >= int(q["tier"])


## 把人交出去，低階的先。人不夠就什麼都不做，回傳 ""
static func hand_over(w: WorldState, q: Dictionary) -> String:
	if fit(w, q) < int(q["n"]):
		return ""
	var rows: Array = w.player()["troops"].filter(func(r): return _fits(r, q))
	rows.sort_custom(func(a, b): return WorldEco.tier(a["loadout"]) < WorldEco.tier(b["loadout"]))
	var left := int(q["n"])
	for r in rows:
		var k := mini(left, int(r["n"]))
		r["n"] -= k
		left -= k
	WorldEco.trim(w.player())
	return _finish(w, q)


# ---------------------------------------------------------------------------
# 結果
# ---------------------------------------------------------------------------
static func _finish(w: WorldState, q: Dictionary) -> String:
	_close(w, q)
	w.quests["done"] += 1
	w.eco["gold"] += int(q["gold"])
	w.eco["renown"] += int(q["renown"])
	var out := Lang.t("任務完成「{0}」：{1} 金、聲望 +{2}", [title(w, q), q["gold"], q["renown"]])
	var f := _friend(w, q["from"])
	if f != "":
		out += Lang.t("、{0} 好感 +{1}", [w.party(f)["name"], WorldBonds.change(w, f, int(q["bond"]))])
	return out


static func _fail(w: WorldState, q: Dictionary, why: String) -> String:
	_close(w, q)
	w.quests["sour"][q["from"]] = w.ticks + int(SOUR_DAYS * 24.0 / WorldState.TICK)
	var out := Lang.t("任務失敗「{0}」：{1}", [title(w, q), why])
	var f := _friend(w, q["from"])
	if f != "":
		out += Lang.t("，{0} 好感 {1}", [w.party(f)["name"], WorldBonds.change(w, f, BOND_FAIL if q["from"].begins_with("lord:") else BOND_FAIL_OFFICE)])
	return out


## 拿掉這件事；埋伏的人不再追你
static func _close(w: WorldState, q: Dictionary) -> void:
	w.quests["on"].erase(q)
	for p in w.parties:
		if p.get("hunt", "") == str(q["id"]):
			p.erase("hunt")
			p["slow"] = WorldBandits.SLOW
			WorldState.changed(p)


## 事情已經不用辦了的原因（"" = 還要辦）。不算你的錯
static func dead(w: WorldState, q: Dictionary) -> String:
	if not _mine(w, q["from"]):
		return "託你的人已經不在這個國家"
	var mine: String = w.player()["nation"]
	match q["kind"]:
		"bounty":
			return "那股強盜已經散了" if w.party(q["to"]).is_empty() else ""
		"letter":
			return "收信的人已經不在這個國家" if w.party(q["to"]).get("nation", "") != mine else ""
		"goods", "escort":
			return "目的地被敵軍佔領了" if WorldSiege.nation(w, WorldDefs.settlement(q["to"])) != mine else ""
		"beat":
			return Lang.t("已經不跟{0}打仗了", [TroopTree.faction(q["to"])["name"]]) if not WorldDiplomacy.hostile(w, q["to"], mine) else ""
		"take":
			if not WorldDiplomacy.hostile(w, WorldSiege.nation(w, WorldDefs.settlement(q["to"])), mine) and WorldSiege.nation(w, WorldDefs.settlement(q["to"])) != mine:
				return Lang.t("已經不跟{0}打仗了", [TroopTree.faction(WorldSiege.nation(w, WorldDefs.settlement(q["to"])))["name"]])
			return "友軍已經攻下那裡" if WorldSiege.nation(w, WorldDefs.settlement(q["to"])) == mine else ""
		"relief":
			if WorldSiege.nation(w, WorldDefs.settlement(q["to"])) != mine:
				return "那裡已經失守"
			return "那裡已經解圍了" if WorldSiege.at(w, q["to"]).is_empty() else ""
	return ""


static func _tell(w: WorldState, text: String) -> void:
	w.events.append({"kind": "eco", "party": WorldDefs.PLAYER, "text": text})


## 每小時看一次：不用辦了、過期、到了、該遇到埋伏
static func tick(w: WorldState) -> void:
	if w.ticks % int(1.0 / WorldState.TICK) != 0:
		return
	WorldRumors.tick(w)
	var me := w.player()
	for q in w.quests["on"].duplicate():
		var why := dead(w, q)
		if why != "":
			_tell(w, Lang.t("任務取消「{0}」：{1}", [title(w, q), why]))
			_close(w, q)
		elif q["kind"] in ["goods", "escort"] and me["inside"] == q["to"]:      # 打輸退回來，剛好就在這裡
			_tell(w, _finish(w, q))
		elif w.ticks >= int(q["until"]):
			if q["kind"] in ["goods", "escort"] and not WorldSiege.at(w, q["to"]).is_empty():
				_tell(w, Lang.t("任務取消「{0}」：{1}", [title(w, q), "目的地被圍，進不去"]))
				_close(w, q)
			else:
				_tell(w, _fail(w, q, "過了期限"))
		elif q["kind"] == "escort" and not q["sprung"]:
			_ambush(w, q)


static func _ambush(w: WorldState, q: Dictionary) -> void:
	var me := w.player()
	var left: float = me["pos"].distance_to(WorldDefs.settlement(q["to"])["at"])
	if me["inside"] != "" or me["go"].get("path", []).is_empty() or left > int(q["start"]) * AMBUSH_AT or left < AMBUSH_FAR * 1.5:
		return
	var at: Vector2 = me["pos"]
	var far := AMBUSH_FAR
	for p in me["go"]["path"]:                 # 沿著要走的路往前
		if at.distance_to(p) >= far:
			at = at.move_toward(p, far)
			break
		far -= at.distance_to(p)
		at = p
	at = WorldDefs.grid.open_near(at)
	if at == Vector2.INF or at.distance_to(me["pos"]) < AMBUSH_FAR * 0.5:
		return
	q["sprung"] = true
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([w.ticks, q["id"], "ambush"])
	var men := roundi(WorldBattle.party_strength(me) * rng.randf_range(AMBUSH_MEN.x, AMBUSH_MEN.y) / float(WorldDefs.TIER_WORTH[1]))
	var land := WorldDefs.grid.nation_at(at)
	var p := WorldBandits.make("any", land if land in WorldBandits.GANGS["any"]["many"] else me["nation"], "quest_%d" % int(q["id"]), at, clampi(men, 5, 45))
	p["hunt"] = str(q["id"])
	p["slow"] = AMBUSH_SPEED
	w.parties.append(p)
	_tell(w, "前面有強盜埋伏，衝著你護送的商人來了")


## 玩家走到一座據點、村莊（WorldState._move）
static func arrived(w: WorldState, town: String) -> void:
	var here := WorldDefs.settlement(town)
	for q in w.quests["on"].duplicate():
		if q["kind"] in ["goods", "escort"] and q["to"] == town and (w.player()["inside"] == town or here["kind"] == "village"):
			_tell(w, _finish(w, q))
		elif q["kind"] == "patrol" and town in q["list"]:
			q["list"].erase(town)
			q["got"] += 1
			_tell(w, _finish(w, q) if q["list"].is_empty() else Lang.t("巡視過{0}，還有 {1} 座村莊", [here["name"], q["list"].size()]))


## 跟這位見面：把要給他的信交出去。回傳做完的那幾行
static func met(w: WorldState, id: String) -> Array[String]:
	var out: Array[String] = []
	for q in w.quests["on"].duplicate():
		if q["kind"] == "letter" and q["to"] == id:
			out.append(_finish(w, q))
	return out


## 玩家打完一仗（WorldBattle._after）。saved = 這一仗替哪座據點解圍（"" = 沒有）。回傳戰報要加的幾行
static func after_battle(b: WorldBattle, saved: String) -> Array[String]:
	var w := b.world
	var out: Array[String] = []
	var win := b.end == WorldBattle.End.WIN
	for q in w.quests["on"].duplicate():
		var good := false
		var bad := ""
		match q["kind"]:
			"bounty":
				good = win and b.them.any(func(p): return p["id"] == q["to"])
			"beat":
				good = win and b.them.any(func(p): return WorldBonds.is_lord(p["id"]) and p["nation"] == q["to"])
			"take":
				good = win and not b.defend and b.town == q["to"]
			"relief":
				good = win and saved == q["to"]
			"escort":
				bad = "商人在混戰中被搶了" if b.end in [WorldBattle.End.LOSE, WorldBattle.End.CAPTURED] else ""
			"goods":
				bad = "你被俘，貨物全丟了" if b.end == WorldBattle.End.CAPTURED else ""
		if good:
			out.append(_finish(w, q))
		elif bad != "":
			out.append(_fail(w, q, bad))
	return out


# ---------------------------------------------------------------------------
# 說明文字
# ---------------------------------------------------------------------------
static func _name(id: String) -> String:
	return WorldDefs.settlement(id).get("name", "")


## 任務清單、戰報裡的標題
static func title(w: WorldState, q: Dictionary) -> String:
	var name: String = KINDS[q["kind"]]["name"]
	match q["kind"]:
		"letter":
			return Lang.t("{0}：{1}", [name, w.party(q["to"]).get("name", "")])
		"goods", "escort", "take", "relief":
			return Lang.t("{0}：{1}", [name, _name(q["to"])])
		"bounty":
			return Lang.t("{0}：{1}", [name, q["gang"]])
		"beat":
			return Lang.t("{0}：{1}", [name, TroopTree.faction(q["to"])["name"]])
	return Lang.t("{0}：{1}", [name, who(w, q["from"])])


static func troop_text(q: Dictionary) -> String:
	return Lang.t("第 {0} 階以上的{1}", [q["tier"], ["步兵", "弓兵", "騎兵"][int(q["unit"])]])


## 對方怎麼跟你說
static func pitch(w: WorldState, q: Dictionary) -> String:
	match q["kind"]:
		"bounty":
			var g := w.party(q["to"])
			return Lang.t("「{0}附近有一股{1}，大約 {2} 個人，攔路搶東西。請你去把他們趕散。」", [near(g["pos"])["name"], g["name"], WorldRumors.about(g, 5)])
		"letter":
			return Lang.t("「這封信要親手交給{0}。聽說對方目前{1}。」", [w.party(q["to"])["name"], whereabouts(w, q["to"])])
		"goods":
			return Lang.t("「這批{0}要運到{1}，路上小心，別讓人搶了。」", [GOODS[int(q["what"])], _name(q["to"])])
		"escort":
			return Lang.t("「有位商人要去{0}，路上不太平，想跟著你的隊伍走。」", [_name(q["to"])])
		"patrol":
			return Lang.t("「好一陣子沒人去看過附近的村莊了。請你走一趟{0}，讓大家安心。」", [Lang.list(q["list"].map(_name))])
		"recruits":
			return Lang.t("「這裡人手不夠。帶 {0} 個{1}過來，錢不會少給。」", [q["n"], troop_text(q)])
		"beat":
			return Lang.t("「{0}的軍隊最近太囂張。去打贏他們任何一位領主。」", [TroopTree.faction(q["to"])["name"]])
		"take":
			return Lang.t("「{0}是我們的下一個目標。你帶兵去，或是跟著友軍，把那裡拿下來。」", [_name(q["to"])])
		"relief":
			return Lang.t("「{0}被敵軍圍住了，撐不了多久。快去打退他們！」", [_name(q["to"])])
	return ""


## 接下之後要做什麼、做到哪
static func goal(w: WorldState, q: Dictionary) -> String:
	match q["kind"]:
		"bounty":
			var g := w.party(q["to"])
			return Lang.t("打散這股{0}（{1} 人），目前{2}", [g["name"], WorldSkills.men_text(w, g), whereabouts(w, g["id"])])
		"letter":
			return Lang.t("找到{0}談話，對方目前{1}", [w.party(q["to"])["name"], whereabouts(w, q["to"])])
		"goods":
			return Lang.t("把{0}運到{1}；被俘會全丟", [GOODS[int(q["what"])], _name(q["to"])])
		"escort":
			return Lang.t("平安走到{0}；路上打輸就失敗", [_name(q["to"])])
		"patrol":
			return Lang.t("去過 {0}／{1} 座村莊，還沒去：{2}", [q["got"], q["n"], Lang.list(q["list"].map(_name))])
		"recruits":
			return Lang.t("帶 {0} 個{1}去見{2}（你有 {3} 個，傷兵不算）", [q["n"], troop_text(q), who(w, q["from"]), fit(w, q)]) \
				+ (Lang.t("，對方目前{0}", [whereabouts(w, _id(q["from"]))]) if q["from"].begins_with("lord:") else "")
		"beat":
			return Lang.t("打贏{0}的任何一位領主，跟友軍一起打也算", [TroopTree.faction(q["to"])["name"]])
		"take":
			return Lang.t("攻下{0}，跟友軍一起攻也算；友軍自己先攻下就取消", [_name(q["to"])])
		"relief":
			return Lang.t("打退圍攻{0}的敵軍，或進城一起守住", [_name(q["to"])])
	return ""


static func whereabouts(w: WorldState, id: String) -> String:
	var p := w.party(id)
	return Lang.t("在{0}", [_name(p["inside"])]) if p["inside"] != "" else Lang.t("在{0}附近", [near(p["pos"])["name"]])


static func pay_text(q: Dictionary) -> String:
	return Lang.t("酬勞 {0} 金、聲望 +{1}", [q["gold"], q["renown"]])


static func days_left(w: WorldState, q: Dictionary) -> int:
	return ceili((int(q["until"]) - w.ticks) * WorldState.TICK / 24.0)


## 地圖上要標在哪（打擊敵軍沒有固定的地方）
static func spots(w: WorldState, q: Dictionary) -> Array:
	match q["kind"]:
		"bounty", "letter":
			var p := w.party(q["to"])
			return [p["pos"]] if not p.is_empty() else []
		"goods", "escort", "take", "relief":
			return [WorldDefs.settlement(q["to"])["at"]]
		"patrol":
			return q["list"].map(func(id): return WorldDefs.settlement(id)["at"])
		"recruits":
			if q["from"].begins_with("lord:"):
				var p := w.party(_id(q["from"]))
				return [p["pos"]] if not p.is_empty() else []
			return [WorldDefs.settlement(_id(q["from"]))["at"]]
	return []
