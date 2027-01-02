class_name WorldDiplomacy
extends RefCounted
## 外交（2027-01-02 第一版，只有五國地圖）：五國兩兩之間是交戰、停戰（有期限）或和平，國王自己決定開戰與談和。數值都在最上面，全部暫定；視窗在 WorldDiplomacyUi。
## 停戰、和平的兩國：領主不互打、不騷擾、不圍城，打到一半的戰鬥與圍城當場停下；被占走的據點不歸還，留著當下次開戰的理由。
## 強盜跟誰都打；境外部落彼此不打、跟五國永遠是敵人（WorldDefs.hostile），不在這裡。
##
## 判斷敵我一律用這裡的 hostile（國家對國家）或 foes（軍隊對軍隊，多看玩家跟那一國有沒有過節）。
## 資料在 WorldState.diplomacy（空的 = 沒有外交，大家都是敵人）：
##   pairs  {"a|b": {"state": "war"｜"truce"｜"peace", "since", "until" 停戰到第幾個 tick, "score": {國家: 這場戰爭打出幾分}, "wrong": {國家: 在停戰、和平中被對方攻擊過幾次}}}
##          國家代號可以是任何字串。沒列的一對當作交戰，所以之後玩家或領主自立的國家，建國時寫進要停戰、和平的就好
##   calm   {國家: 從何時開始沒有跟任何國家交戰}
##   next   {國家: 第幾個 tick 之後才會再主動宣戰}
##   asked  玩家上次向國王建議是第幾個 tick
##   feud   {國家: 到第幾個 tick 為止，那一國的領主把玩家當敵人}
##   log    最近的大事 [{"t", "what" "war"｜"truce"｜"peace", "a", "b", "why"}…]，新的在後面

static var enabled := true                 # 檢查舊規則時關掉：五國永遠互相敵對

const NATIONS := ["a", "b", "c", "d", "e"]

# --- 開局（照世界觀排的，Leo 還沒定案）---
const OPENING := {
	"a|b": ["war", "承胤擋住西進的大河，是六十多年的舊戰線"],
	"a|d": ["war", "斯卡德海姆占著瓦爾德馬克原本的東岸"],
	"c|d": ["war", "斯卡德海姆沿著海岸往雪原擴張"],
	"a|c": ["truce", "瓦爾德馬克不想同時打三邊", 30.0],      # 第三個是停戰還剩幾天
	"a|e": ["truce", "艾森哈特仍不承認瓦爾德馬克的王位", 40.0],
	"d|e": ["truce", "邊界相鄰，暫時各守各的", 50.0],
	"b|c": ["peace", "承繼昭曜帝國與雪境部落的交情"],
	"c|e": ["peace", "曾經聯手擊退瓦爾德馬克"],
	"b|e": ["peace", "相隔遙遠，沒有舊怨"],
	"b|d": ["peace", "相隔遙遠，沒有舊怨"],
}

# --- 國王的脾氣。bold 多想打仗；tire 每天累積多少厭戰；fronts 覺得同時能打幾國 ---
const KINGS := {
	"a": {"bold": 34, "tire": 0.65, "fronts": 2},
	"b": {"bold": 8, "tire": 1.1, "fronts": 1},
	"c": {"bold": 8, "tire": 1.1, "fronts": 1},
	"d": {"bold": 38, "tire": 0.6, "fronts": 2},
	"e": {"bold": -15, "tire": 1.5, "fronts": 1},
}
const KING_OTHER := {"bold": 10, "tire": 1.1, "fronts": 1}      # 之後自立的國家
const GRUDGE := {"a|d": 8, "d|a": 4, "a|e": 6, "e|a": 6, "a|b": 4, "b|a": 4,
	"b|c": -12, "c|b": -12, "c|e": -12, "e|c": -12}      # 舊怨，負的是舊交情："我|對方"
const NEAR := 240.0                        # 最近的兩座據點比這個遠（換算成平原）就不會想打：承胤打不到斯卡德海姆、艾森哈特

# --- 想不想開戰（war_wish）：到 WAR_AT 就宣戰 ---
const WAR_AT := 46.0
const WAR_PEACE := 8.0                     # 訂了和約的要更想打才會翻臉
const CLAIM := {"castle": 7, "city": 12, "capital": 25}      # 對方占著我原本的據點
const CLAIM_MAX := 35
const POWER := 25.0                        # 兵力比對方多一倍加多少；最多上下 POWER_MAX
const POWER_MAX := 15.0
const BUSY := 7                            # 對方每跟一國交戰
const WRONG := 10                          # 對方在停戰、和平時攻擊過我們的人，每次
const FRONT := 14                          # 我已經在跟幾國打，每國；到了 fronts 改扣 FRONT_FULL
const FRONT_FULL := 60
const LOST := 4                            # 自己的據點還在別國手上，每座；最多 LOST_MAX
const LOST_MAX := 16
const RAIDED := 20                         # 部落正要打過來，或佔著我的據點
const REST := 0.5                          # 沒有戰事每過一天
const REST_MAX := 24.0
const MOOD := 8.0                          # 說不準的心情，每 MOOD_DAYS 天換一次
const MOOD_DAYS := 10.0

# --- 想不想談和（peace_wish）：兩國加起來到 PEACE_SUM、而且各自都有 PEACE_MIN 就停戰 ---
const PEACE_SUM := 100.0
const PEACE_MIN := 25.0
const WAR_DAYS := 15.0                     # 至少打幾天
const LOSING := 1.5                        # 每落後一分；佔上風的反過來不想談
const LOSING_MAX := 30.0
const BLOOD := 1.0                         # 對方每得一分（我們打輸、丟據點），最多 BLOOD_MAX
const BLOOD_MAX := 25.0
const MANY := 12                           # 除了這一國，還在跟幾國打，每國
const SCORE := {"battle": 1, "castle": 3, "city": 6, "capital": 10}      # 打贏一仗（野戰或守住據點）、攻下據點得幾分

const TRUCE_DAYS := 30.0                   # 談和後停戰幾天；到期時想打就再開戰，不然改成和平
const GAP_DAYS := 15.0                     # 宣戰之後幾天內不再向別國宣戰
const THINK_DAYS := 2                      # 國王幾天考慮一次
const LOG := 12

# --- 玩家向自己的國王建議 ---
const ASK_RENOWN := 300                    # 要多少聲望
const ASK_DAYS := 15.0
const ASK_PUSH := 15.0                     # 國王聽進去多少：底＋好感÷ASK_BOND＋聲望÷ASK_FAME
const ASK_BOND := 4.0
const ASK_FAME := 100.0
const ASK_MAX := 20.0                      # 好感、聲望各自最多加多少
# --- 玩家在停戰、和平時攻擊對方的領主 ---
const BREAK_HIM := -15                     # 被攻擊的那位
const BREAK_THEM := -4                     # 那一國其他領主
const BREAK_KING := -10                    # 自己的國王
const BREAK_US := -4                       # 自己國家正直、忠誠的領主
const BREAK_RENOWN := 0.1                  # 聲望少幾成，至少 BREAK_RENOWN_MIN
const BREAK_RENOWN_MIN := 20
const FEUD_DAYS := 10.0


static func on() -> bool:
	return enabled and WorldDefs.grid != null


static func fresh() -> Dictionary:
	if not on():
		return {}
	var out := {"pairs": {}, "calm": {}, "next": {}, "asked": -_days(ASK_DAYS), "feud": {}, "log": []}
	for k in OPENING:
		var o: Array = OPENING[k]
		out["pairs"][k] = _pact(o[0], 0, _days(o[2]) if o.size() > 2 else 0)
	for n in NATIONS:
		if not OPENING.keys().any(func(k): return n in k and OPENING[k][0] == "war"):
			out["calm"][n] = 0
		out["next"][n] = _days(GAP_DAYS)
	return out


## 讀存檔：JSON 的數字讀回來是小數。沒有外交的舊存檔照開局的關係算，打到一半的停戰國由 settle 收掉
static func read(d: Dictionary, ticks: int) -> Dictionary:
	var out := fresh()
	if out.is_empty():
		return out
	if d.is_empty():
		for k in out["pairs"]:
			out["pairs"][k]["since"] = ticks
			out["pairs"][k]["until"] += ticks if out["pairs"][k]["state"] == "truce" else 0
		for n in NATIONS:
			if out["calm"].has(n):
				out["calm"][n] = ticks
			out["next"][n] += ticks
		return out
	return WorldQuests._whole(d)


static func _pact(state: String, since: int, until := 0) -> Dictionary:
	return {"state": state, "since": since, "until": until, "score": {}, "wrong": {}}


static func _days(d: float) -> int:
	return int(d * 24.0 / WorldState.TICK)


static func key(a: String, b: String) -> String:
	return a + "|" + b if a < b else b + "|" + a


# ---------------------------------------------------------------------------
# 敵我
# ---------------------------------------------------------------------------
## 這兩國的關係紀錄；沒有就是空的（當作交戰）
static func pact(w: WorldState, a: String, b: String) -> Dictionary:
	return w.diplomacy.get("pairs", {}).get(key(a, b), {})


static func state(w: WorldState, a: String, b: String) -> String:
	return pact(w, a, b).get("state", "war")


## 兩國現在是不是敵人
static func hostile(w: WorldState, a: String, b: String) -> bool:
	return WorldDefs.hostile(a, b) and (w.diplomacy.is_empty() or state(w, a, b) == "war")


## 兩支軍隊是不是敵人：停戰中玩家打過他們的人，那一國的領主還在氣頭上時也算
static func foes(w: WorldState, p: Dictionary, q: Dictionary) -> bool:
	if hostile(w, p["nation"], q["nation"]):
		return true
	return p["nation"] != q["nation"] and ((p["id"] == WorldDefs.PLAYER and feud(w, q["nation"]) > 0) or (q["id"] == WorldDefs.PLAYER and feud(w, p["nation"]) > 0))


## 那一國的領主還會把玩家當敵人多久（tick）
static func feud(w: WorldState, nation: String) -> int:
	return maxi(int(w.diplomacy.get("feud", {}).get(nation, 0)) - w.ticks, 0)


## 正在跟這一國交戰的國家
static func wars(w: WorldState, nation: String) -> Array:
	return NATIONS.filter(func(n): return hostile(w, n, nation)) if not w.diplomacy.is_empty() else []


static func king(w: WorldState, nation: String) -> Dictionary:
	return w.party(WorldBonds.king_id(nation))


# ---------------------------------------------------------------------------
# 戰況：誰佔上風，影響談和
# ---------------------------------------------------------------------------
static func battle(w: WorldState, won: String, lost: String, pts: int = SCORE["battle"]) -> void:
	var c := pact(w, won, lost)
	if c.get("state", "") == "war":
		c["score"][won] = int(c["score"].get(won, 0)) + pts


static func taken(w: WorldState, s: Dictionary, was: String, now: String) -> void:
	battle(w, now, was, SCORE["capital" if s["capital"] else s["kind"]])


## 我比對方多幾分
static func lead(w: WorldState, me: String, foe: String) -> int:
	var sc: Dictionary = pact(w, me, foe).get("score", {})
	return int(sc.get(me, 0)) - int(sc.get(foe, 0))


# ---------------------------------------------------------------------------
# 國王的打算。每一項 [幾分, 為什麼想, 為什麼不想]，說明給宣戰消息與國王的回話用
# ---------------------------------------------------------------------------
static var _gaps := {}                     # 兩國最近的兩座據點多遠


static func gap(a: String, b: String) -> float:
	var k := key(a, b)
	if not _gaps.has(k):
		var best := INF
		for s in WorldDefs.settlements:
			if s["nation"] == a:
				for r in WorldDefs.grid.roads(s["id"]):
					if WorldDefs.settlement(r[0])["nation"] == b:
						best = minf(best, float(r[1]))
						break                  # 近的在前
		_gaps[k] = best
	return _gaps[k]


static func _strength(w: WorldState, nation: String) -> float:
	var sum := 0.0
	for p in w.parties:
		if p["nation"] == nation and p["id"] != WorldDefs.PLAYER:
			sum += float(WorldState.sums(p)["str"])
	return sum


static func _power(w: WorldState, me: String, foe: String) -> float:
	return clampf((_strength(w, me) / maxf(_strength(w, foe), 1.0) - 1.0) * POWER, -POWER_MAX, POWER_MAX)


## 部落正要打過來，或佔著這一國的據點
static func raided(w: WorldState, nation: String) -> bool:
	var r: Dictionary = w.raids.get("now", {})
	if not r.is_empty() and WorldSiege.nation(w, WorldDefs.settlement(r["target"])) == nation:
		return true
	return w.owners.keys().any(func(id): return WorldDefs.settlement(id)["nation"] == nation and WorldTribes.has(w.owners[id]["nation"]))


static func _mood(w: WorldState, me: String, foe: String) -> float:
	return (absi(hash([me, foe, w.raids["seed"], int(w.hours() / (MOOD_DAYS * 24.0))])) % 1000 / 500.0 - 1.0) * MOOD


static func war_reasons(w: WorldState, me: String, foe: String) -> Array:
	var k: Dictionary = KINGS.get(me, KING_OTHER)
	var claim := 0
	var lost := 0
	for id in w.owners:
		var s := WorldDefs.settlement(id)
		if s["nation"] == me:
			lost += LOST
			if w.owners[id]["nation"] == foe:
				claim += int(CLAIM["capital" if s["capital"] else s["kind"]])
	var mine := wars(w, me).size()
	var power := _power(w, me, foe)
	var out := [
		[float(k["bold"]), "國王想擴張國土", "國王不想輕易開戰"],
		[float(GRUDGE.get(me + "|" + foe, 0)), "兩國的舊怨", "兩國有舊交情"],
		[float(mini(claim, CLAIM_MAX)), "要收復被占走的據點", ""],
		[power, "對方兵力比較弱", "對方兵力比較強"],
		[float(wars(w, foe).filter(func(n): return n != me).size() * BUSY), "對方正忙著跟別國打仗", ""],
		[float(int(pact(w, me, foe).get("wrong", {}).get(me, 0)) * WRONG), "對方在停戰時攻擊我們的人", ""],
		[-float(FRONT_FULL if mine >= int(k["fronts"]) else mine * FRONT), "", "我們還在跟別國打仗"],
		[-float(mini(lost, LOST_MAX)), "", "自己的據點都還沒收復"],
		[-float(RAIDED) if raided(w, me) else 0.0, "", "境外部落正威脅我們"],
		[minf((w.ticks - int(w.diplomacy["calm"].get(me, 0))) / float(_days(1.0)) * REST, REST_MAX) if mine == 0 else 0.0, "國內安定，軍隊休養夠久", ""],
		[_mood(w, me, foe), "", ""],
	]
	if gap(me, foe) > NEAR:
		out.append([-999.0, "", "兩國相隔太遠"])
	if state(w, me, foe) == "peace":
		out.append([-WAR_PEACE, "", "兩國才訂了和約"])
	return out


static func peace_reasons(w: WorldState, me: String, foe: String) -> Array:
	var k: Dictionary = KINGS.get(me, KING_OTHER)
	var behind := -lead(w, me, foe)
	var power := _power(w, me, foe)
	var hurt := int(pact(w, me, foe).get("score", {}).get(foe, 0))
	return [
		[(w.ticks - int(pact(w, me, foe).get("since", 0))) / float(_days(1.0)) * float(k["tire"]), "仗打得太久了", ""],
		[clampf(behind * LOSING, -LOSING_MAX, LOSING_MAX), "戰況對我們不利", "我們正佔上風"],
		[minf(hurt * BLOOD, BLOOD_MAX), "我們損失太多了", ""],
		[_mood(w, me, foe), "", ""],
		[-power, "對方兵力比較強", "對方兵力比較弱"],
		[float(maxi(wars(w, me).size() - 1, 0) * MANY), "我們同時在跟好幾國打仗", ""],
		[float(RAIDED) if raided(w, me) else 0.0, "境外部落正威脅我們", ""],
		[-float(k["bold"]) * 0.5, "國王本來就不想打仗", "國王還想打下去"],
	]


static func _sum(list: Array) -> float:
	return list.reduce(func(n, e): return n + float(e[0]), 0.0)


## 影響最大的理由。col = 1 想的、2 不想的
static func _why(list: Array, col: int) -> String:
	var best := ""
	var top := 0.0
	for e in list:
		var n := float(e[0]) if col == 1 else -float(e[0])
		if e[col] != "" and n > top:
			top = n
			best = e[col]
	return best


static func war_wish(w: WorldState, me: String, foe: String) -> float:
	return _sum(war_reasons(w, me, foe))


static func peace_wish(w: WorldState, me: String, foe: String) -> float:
	return _sum(peace_reasons(w, me, foe))


## 談不談得成。push = 玩家勸 me 的國王多少
static func agree(w: WorldState, me: String, foe: String, push := 0.0) -> bool:
	var a := peace_wish(w, me, foe) + push
	var b := peace_wish(w, foe, me)
	return a >= PEACE_MIN and b >= PEACE_MIN and a + b >= PEACE_SUM


static func tick(w: WorldState) -> void:
	if w.diplomacy.is_empty() or w.ticks % int(1.0 / WorldState.TICK) != 0:
		return
	for k in w.diplomacy["pairs"]:
		var c: Dictionary = w.diplomacy["pairs"][k]
		if c["state"] == "truce" and w.ticks >= int(c["until"]):
			_expire(w, k.get_slice("|", 0), k.get_slice("|", 1))
	var hour := w.ticks / int(1.0 / WorldState.TICK) % (THINK_DAYS * 24)
	var gap_hours := THINK_DAYS * 24 / NATIONS.size()
	if hour % gap_hours == 0 and hour / gap_hours < NATIONS.size():      # 各國錯開
		_think(w, NATIONS[hour / gap_hours])


## 這一國的國王由玩家當（稱王還沒做）：不替他決定
static func _rules_self(w: WorldState, nation: String) -> bool:
	return w.bonds["king"] and w.player()["nation"] == nation


static func _think(w: WorldState, me: String) -> void:
	if _rules_self(w, me):
		return
	for foe in wars(w, me):
		if w.ticks - int(pact(w, me, foe)["since"]) >= _days(WAR_DAYS) and not _rules_self(w, foe) and agree(w, me, foe):
			make_truce(w, me, foe)
			return
	if w.ticks < int(w.diplomacy["next"].get(me, 0)):
		return
	var best := ""
	var top := WAR_AT
	for foe in NATIONS:
		if foe != me and state(w, me, foe) == "peace" and war_wish(w, me, foe) >= top:
			top = war_wish(w, me, foe)
			best = foe
	if best != "":
		declare(w, me, best)


## 停戰到期：還想打的一方再開戰，都不想就訂和約
static func _expire(w: WorldState, a: String, b: String) -> void:
	var wish := {a: war_wish(w, a, b), b: war_wish(w, b, a)}
	var who: String = a if wish[a] >= wish[b] else b
	if float(wish[who]) >= WAR_AT and not _rules_self(w, who):
		declare(w, who, b if who == a else a)
		return
	_sign(w, a, b, "peace")
	_log(w, "peace", a, b, "")


# ---------------------------------------------------------------------------
# 宣戰、停戰
# ---------------------------------------------------------------------------
static func _sign(w: WorldState, a: String, b: String, to: String, until := 0) -> void:
	var was := pact(w, a, b)
	var now := _pact(to, w.ticks, until)
	if to != "war":                            # 開戰算是討回公道，被偷襲的帳一筆勾銷
		now["wrong"] = was.get("wrong", {})
	w.diplomacy["pairs"][key(a, b)] = now
	for n in [a, b]:
		if not wars(w, n).is_empty():
			w.diplomacy["calm"].erase(n)
		elif not w.diplomacy["calm"].has(n):
			w.diplomacy["calm"][n] = w.ticks


static func declare(w: WorldState, me: String, foe: String, said := "") -> void:
	var why := _why(war_reasons(w, me, foe), 1) if said == "" else said
	_sign(w, me, foe, "war")
	w.diplomacy["next"][me] = w.ticks + _days(GAP_DAYS)
	_log(w, "war", me, foe, why)


static func make_truce(w: WorldState, a: String, b: String) -> void:
	_sign(w, a, b, "truce", w.ticks + _days(TRUCE_DAYS))
	var freed := settle(w)
	_log(w, "truce", a, b, "你的軍隊已經撤圍" if freed else "")


static func _log(w: WorldState, what: String, a: String, b: String, why: String) -> void:
	var e := {"t": w.ticks, "what": what, "a": a, "b": b, "why": why}
	w.diplomacy["log"] = (w.diplomacy["log"] + [e]).slice(-LOG)
	w.events.append({"kind": "pact", "nations": [a, b], "text": line(e)})


## 一件大事寫成一句
static func line(e: Dictionary) -> String:
	var who := [TroopTree.faction(e["a"])["name"], TroopTree.faction(e["b"])["name"]]
	var out := Lang.t({"war": "{0}向{1}宣戰", "truce": "{0}與{1}停戰 {2} 天", "peace": "{0}與{1}停戰期滿，訂下和約"}[e["what"]], who + [int(TRUCE_DAYS)])
	return out if e["why"] == "" else Lang.t("{0}：{1}", [out, e["why"]])


## 不再交戰的兩國：打到一半的停手，圍城的撤走，召集、追擊取消。回傳玩家有沒有因此撤圍
static func settle(w: WorldState) -> bool:
	for f in w.fights.duplicate():
		if not hostile(w, w.party(f["a"])["nation"], w.party(f["b"])["nation"]):
			WorldFight.clear(w, f)
	for c in w.campaigns.duplicate():
		if c["kind"] == "attack" and not _enemy_town(w, c["nation"], c["target"]) and WorldSiege.nation(w, WorldDefs.settlement(c["target"])) != c["nation"]:
			WorldCampaign._end(w, c)
	var freed := false
	for g in w.sieges.duplicate():
		if _enemy_town(w, g["nation"], g["town"]):
			continue
		if g["storm"]:
			WorldSiege._calm(w, g)
		for p in WorldSiege.besiegers(w, g["town"]):
			p["siege"] = ""
			freed = freed or p["id"] == WorldDefs.PLAYER
		w.sieges.erase(g)
	for p in w.parties:
		var go: Dictionary = p["go"]
		if p["id"] == WorldDefs.PLAYER or go["kind"] == "":
			continue
		if go["kind"] == "party":
			var q := w.party(go["id"])
			if not q.is_empty() and q["nation"] != p["nation"] and not foes(w, p, q):
				w.stop(p["id"])
		elif go["kind"] == "town" and p["plan"] == "siege" and not _enemy_town(w, p["nation"], go["id"]) and WorldSiege.nation(w, WorldDefs.settlement(go["id"])) != p["nation"]:
			w.stop(p["id"])
	return freed


static func _enemy_town(w: WorldState, nation: String, town: String) -> bool:
	return hostile(w, WorldSiege.nation(w, WorldDefs.settlement(town)), nation)


# ---------------------------------------------------------------------------
# 玩家
# ---------------------------------------------------------------------------
## 為什麼不能向國王提這件事（"" = 可以）。what = "war"｜"peace"
static func why_not(w: WorldState, foe: String, what: String) -> String:
	var me: String = w.player()["nation"]
	var boss := king(w, me)
	if boss.is_empty():
		return "國王不在了"
	if WorldEco.on() and int(w.eco["renown"]) < ASK_RENOWN:
		return Lang.t("國王只跟有名望的人談國事：聲望要 {0}，現在 {1}", [ASK_RENOWN, w.eco["renown"]])
	if WorldBonds.of(w, boss["id"]) <= WorldBonds.COLD:
		return "國王討厭你，不想聽你說話"
	var left := int(w.diplomacy["asked"]) + _days(ASK_DAYS) - w.ticks
	if left > 0:
		return Lang.t("國王才聽過你的意見，{0} 天後再說", [ceili(left * WorldState.TICK / 24.0)])
	if what == "war" and state(w, me, foe) == "truce":
		return Lang.t("停戰還有 {0} 天", [days_left(w, me, foe)])
	return ""


static func days_left(w: WorldState, a: String, b: String) -> int:
	return ceili((int(pact(w, a, b).get("until", 0)) - w.ticks) * WorldState.TICK / 24.0)


## 國王會聽進去多少
static func weight(w: WorldState) -> float:
	var boss := king(w, w.player()["nation"])
	return ASK_PUSH + clampf(WorldBonds.of(w, boss["id"]) / ASK_BOND, -ASK_MAX, ASK_MAX) + minf((int(w.eco["renown"]) if WorldEco.on() else 0) / ASK_FAME, ASK_MAX)


## 向國王建議開戰、談和。結果照國王現在的打算，不擲骰。回傳國王怎麼說
static func suggest(w: WorldState, foe: String, what: String) -> String:
	var no := why_not(w, foe, what)
	if no != "":
		return no
	var me: String = w.player()["nation"]
	w.diplomacy["asked"] = w.ticks
	if what == "war":
		var list := war_reasons(w, me, foe)
		if _sum(list) + weight(w) < WAR_AT:
			return _refuse(list)
		declare(w, me, foe, "國王採納了你的建議")
		return "「你說得對，是時候了。傳令下去，準備開戰！」"
	var mine := peace_reasons(w, me, foe)
	if _sum(mine) + weight(w) < PEACE_MIN:
		return _refuse(mine)
	if not agree(w, me, foe, weight(w)):
		var theirs := _why(peace_reasons(w, foe, me), 2)
		return Lang.t("「我派了使者去，{0}不肯談和。他們回話說：{1}。」", [TroopTree.faction(foe)["name"], theirs if theirs != "" else "現在還不是時候"])
	make_truce(w, me, foe)
	return "「也好，讓士兵們回家吧。」使者帶回了停戰的約定"


static func _refuse(list: Array) -> String:
	var why := _why(list, 2)
	return Lang.t("國王搖了搖頭：「{0}。」", [why.replace("國王", "我") if why != "" else "現在還不是時候"])


## 玩家在停戰、和平時攻擊這支軍隊（WorldBattle.create）：扣好感、聲望，那一國的領主一陣子內見到你就打。回傳戰報要加的一行
static func violate(w: WorldState, foe: Dictionary) -> String:
	var me: String = w.player()["nation"]
	var him: String = foe["nation"]
	var c := pact(w, me, him)
	c["wrong"][him] = int(c["wrong"].get(him, 0)) + 1
	w.diplomacy["feud"][him] = w.ticks + _days(FEUD_DAYS)
	var boss := WorldBonds.king_id(me)
	for p in w.parties:
		var id: String = p["id"]
		if not WorldBonds.is_lord(id):
			continue
		if id == foe["id"]:
			WorldBonds.change(w, id, BREAK_HIM)
		elif p["nation"] == him:
			WorldBonds.change(w, id, BREAK_THEM)
		elif id == boss:
			WorldBonds.change(w, id, BREAK_KING)
		elif p["nation"] == me and WorldBonds._any(id, ["upright", "loyal"]):
			WorldBonds.change(w, id, BREAK_US)
	var fame := 0
	if WorldEco.on():
		fame = mini(maxi(roundi(int(w.eco["renown"]) * BREAK_RENOWN), BREAK_RENOWN_MIN), int(w.eco["renown"]))
		w.eco["renown"] -= fame
	return Lang.t("你在{0}時攻擊{1}的軍隊：聲望 -{2}，國王與{1}的領主對你的好感下降，{3} 天內{1}的領主見到你就會動手",
		[word(state(w, me, him)), TroopTree.faction(him)["name"], fame, int(FEUD_DAYS)])


static func word(st: String) -> String:
	return {"war": "交戰", "truce": "停戰", "peace": "和平"}[st]


## 那一國跟玩家的國家現在的關係；自己國家、強盜、部落、沒有外交時是空的
static func tag(w: WorldState, nation: String) -> String:
	var me: String = w.player()["nation"]
	if w.diplomacy.is_empty() or nation == me or not nation in NATIONS:
		return ""
	return word(state(w, me, nation))
