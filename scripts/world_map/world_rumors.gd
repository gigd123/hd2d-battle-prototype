class_name WorldRumors
extends RefCounted
## 旅店的情報（只有五國地圖，數值暫定）：老闆免費說附近的強盜與戰事；花錢可以打聽一位領主現在在哪裡。
## 說的都是打聽當下的真實情況，之後對方會走動。強盜與領主的位置在大地圖上標「？」，MARK_DAYS 天後消失。
## 資料在 WorldState.quests["heard"]：[{"id" 軍隊, "at" [x, y] 打聽時的位置, "tick" 何時聽到, "until" 標到何時}]

const GANGS := 3                           # 最多說幾股強盜
const GANG_NEAR := 150.0                   # 離旅店多遠以內
const WARS := 4                            # 最多說幾件戰事，跟自己國家有關的先說
const WAR_NEAR := 260.0                    # 別人的戰事，離旅店多遠以內才說
const PRICE := 20                          # 打聽自己國家的領主
const PRICE_FOE := 50                      # 打聽別國、部落的領主
const MARK_DAYS := 2.0


# ---------------------------------------------------------------------------
# 免費的消息
# ---------------------------------------------------------------------------
## 附近的強盜，近的先說
static func gangs(w: WorldState, town: String) -> Array:
	var from: Vector2 = WorldDefs.settlement(town)["at"]
	var list := w.parties.filter(func(p): return WorldBandits.is_one(p) and from.distance_to(p["pos"]) <= GANG_NEAR)
	list.sort_custom(func(a, b): return from.distance_squared_to(a["pos"]) < from.distance_squared_to(b["pos"]))
	return list.slice(0, GANGS)


static func gang_text(p: Dictionary) -> String:
	return Lang.t("{0}附近有一股{1}，大約 {2} 人", [WorldQuests.near(p["pos"])["name"], p["name"], about(p, 5)])


## 圍城、別國的召集、領主交戰。每件是一句話；自己國家的召集玩家本來就知道，不說
static func wars(w: WorldState, town: String) -> Array[String]:
	var from: Vector2 = WorldDefs.settlement(town)["at"]
	var mine: String = w.player()["nation"]
	var all: Array = []                        # [自己國家的事排前面, 多遠, 一句話]
	for g in w.sieges:
		var s := WorldDefs.settlement(g["town"])
		var owner := WorldSiege.nation(w, s)
		var men := 0
		for p in WorldSiege.besiegers(w, g["town"]):
			men += WorldEco.heads(p)
		all.append([mine in [owner, g["nation"]], from.distance_to(s["at"]),
			Lang.t("{0}的軍隊正在攻打{1}的{2}，大約 {3} 人" if g["storm"] else "{0}的軍隊圍住了{1}的{2}，大約 {3} 人", [_land(g["nation"]), _land(owner), s["name"], tens(men, 10)])])
	for c in w.campaigns:
		if c["nation"] == mine or c.has("pals") or not WorldSiege.at(w, c["target"]).is_empty():
			continue                           # 已經圍上的，上面說過了
		var to := WorldDefs.settlement(c["target"])
		var at := WorldDefs.settlement(c["rally"])
		var men := 0
		for p in WorldCampaign.members(w, c):
			men += WorldEco.heads(p)
		if men == 0:
			continue
		var ours := WorldSiege.nation(w, to) == mine
		if int(c["march"]) < 0:                # 還在集結：不知道要去哪裡
			all.append([ours, from.distance_to(at["at"]), Lang.t("{0}的領主正在{1}附近集結，大約 {2} 人", [_land(c["nation"]), at["name"], tens(men, 10)])])
		else:
			all.append([ours, from.distance_to(to["at"]), Lang.t("{0}的大軍正往{1}去，大約 {2} 人", [_land(c["nation"]), to["name"], tens(men, 10)])])
	for f in w.fights:
		var a := w.party(f["a"])
		var b := w.party(f["b"])
		all.append([mine in [a["nation"], b["nation"]], from.distance_to(a["pos"]),
			Lang.t("{0}和{1}正在{2}附近交戰", [name_of(a), name_of(b), WorldQuests.near(a["pos"])["name"]])])
	all = all.filter(func(e): return e[0] or e[1] <= WAR_NEAR)
	all.sort_custom(func(x, y): return x[1] < y[1] if x[0] == y[0] else x[0])
	var out: Array[String] = []
	for e in all.slice(0, WARS):
		out.append(e[2])
	return out


# ---------------------------------------------------------------------------
# 花錢打聽領主
# ---------------------------------------------------------------------------
## 這個國家可以打聽的領主；nation = "tribe" 是已經來到地圖上的部落領主
static func lords(w: WorldState, nation: String) -> Array:
	return w.parties.filter(func(p): return WorldTribes.has(p["nation"]) if nation == "tribe" else p["nation"] == nation and WorldBonds.is_lord(p["id"]))


static func price(w: WorldState, p: Dictionary) -> int:
	return PRICE if p["nation"] == w.player()["nation"] else PRICE_FOE


## 付錢打聽。錢不夠回傳空字串
static func ask(w: WorldState, id: String) -> String:
	var p := w.party(id)
	var cost := price(w, p)
	if int(w.eco["gold"]) < cost:
		return ""
	w.eco["gold"] = int(w.eco["gold"]) - cost
	hear(w, p)
	return lord_text(w, p)


static func lord_text(w: WorldState, p: Dictionary) -> String:
	var where := WorldQuests.whereabouts(w, p["id"])
	var men := about(p, 10)
	if p["fight"] != "":
		return Lang.t("「{0}{1}，帶著大約 {2} 人，正在跟人交戰。」", [p["name"], where, men])
	if p["inside"] != "" or not WorldLords.PLAN_NAMES.has(p["plan"]):
		return Lang.t("「{0}{1}，手下大約 {2} 人。」", [p["name"], where, men])
	return Lang.t("「{0}{1}，帶著大約 {2} 人，看樣子是在{3}。」", [p["name"], where, men, Lang.t(WorldLords.PLAN_NAMES[p["plan"]])])


# ---------------------------------------------------------------------------
# 記在地圖上
# ---------------------------------------------------------------------------
## 記下他現在的位置，舊的消息換掉
static func hear(w: WorldState, p: Dictionary) -> void:
	forget(w, p["id"])
	w.quests["heard"].append({"id": p["id"], "at": [roundi(p["pos"].x), roundi(p["pos"].y)], "tick": w.ticks, "until": w.ticks + int(MARK_DAYS * 24.0 / WorldState.TICK)})


static func forget(w: WorldState, id: String) -> void:
	w.quests["heard"] = w.quests["heard"].filter(func(h): return h["id"] != id)


## 過期的、已經散掉的不再標
static func tick(w: WorldState) -> void:
	if not w.quests["heard"].is_empty():
		w.quests["heard"] = w.quests["heard"].filter(func(h): return w.ticks < int(h["until"]) and not w.party(h["id"]).is_empty())


static func spot(h: Dictionary) -> Vector2:
	return Vector2(h["at"][0], h["at"][1])


## 大約幾人：四捨五入到 step 的倍數
static func about(p: Dictionary, step: int) -> int:
	return tens(WorldEco.heads(p), step)


static func tens(n: int, step: int) -> int:
	return maxi(roundi(float(n) / step), 1) * step


static func name_of(p: Dictionary) -> String:
	return Lang.t("{0}（{1}）", [p["name"], _land(p["nation"])]) if p["id"] != WorldDefs.PLAYER else p["name"]


static func _land(nation: String) -> String:
	return TroopTree.faction(nation)["name"]
