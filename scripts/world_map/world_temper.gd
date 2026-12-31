class_name WorldTemper
extends RefCounted
## 領主的性格與彼此的好感怎麼影響大地圖上的行動（2026-12-27，只有五國地圖）。性格名冊、好感的算法在 WorldBonds。
## 國王的作風（WorldDefs.STANCE）仍是大框架：E 國照樣不出國境，keep 的照樣只守國內；性格是在這個框架裡有人衝得快、有人慢。
## 這裡只回答「他願不願意」，實際的命令在 WorldLords、WorldSiege、WorldCampaign。數值都在這一段，全部暫定。
## 沒有性格的（玩家、強盜、境外部落、A、B 原型）全部是 1 倍、一定響應，跟以前一樣。

# --- 性格 → 倍率。沒列的是 1；兩種性格相乘 ---
const TEMPER := {
	#            dare 要多大把握才追、才解圍   brave 敵人要強幾倍才逃   chase 追多久   siege 要多大把握才去圍城   refill 剩幾成就回去補兵
	"warlike": {"dare": 0.85, "brave": 1.2, "chase": 1.4, "siege": 0.92, "refill": 0.8},
	"proud": {"dare": 0.95, "brave": 1.1, "chase": 1.2},
	"greedy": {"siege": 0.93},
	"pragmatic": {"dare": 1.1, "chase": 0.8, "siege": 1.05, "refill": 1.15},
	"wary": {"dare": 1.2, "brave": 0.85, "chase": 0.7, "siege": 1.15, "refill": 1.3},
}
## 自己去敵境騷擾、攻城：比國王的作風多看幾座據點
const RAID := {"warlike": 1, "greedy": 1, "wary": -1, "kind": -9}
const EAGER := ["warlike"]                 # 這些性格去敵境的次數加倍

# --- 國王召集時，多少機率（%）會來 ---
const ANSWER := 85
const ANSWER_ATTACK := {"loyal": 30, "warlike": 15, "upright": 5, "proud": -10, "kind": -15, "wary": -45}
const ANSWER_RELIEF := {"loyal": 30, "upright": 15, "kind": 10, "warlike": 5, "proud": -10, "wary": -30, "greedy": -30}
const ANSWER_KING := 3                     # 他跟國王的交情除以這個，最多上下 ANSWER_KING_MAX
const ANSWER_KING_MAX := 15
const ANSWER_MIN := 10
const ANSWER_ALWAYS := ["c_ttt1619"]        # 不看性格，一定會來（Leo 2026-12-31）
const ANSWER_DAYS := 3.0                   # 同一件事隔幾天才會改變心意
const SNUB := -2                           # 不來的，跟國王的交情

# --- 朋友、仇人（好感 WorldBonds.FRIEND 以上、FOE 以下）---
const AID_REACH := 1.5                     # 朋友被圍、被追，多遠以內會去救：平常的幾倍
const AID_DARE := 0.8                      # 救朋友時把握小一點也去
const AID_JOIN := 2.0                      # 朋友開打，多遠會一起上：平常的幾倍
const AID_HASTE := 0.8                     # 估計朋友趕不趕得到時，速度打幾折（繞路、地形）
const DUTY := ["loyal", "upright"]         # 這些性格公私分明，仇人被圍、開戰也照樣去幫


static var _cache := {}


static func _of(id: String) -> Dictionary:
	if WorldDefs.grid == null:
		return {}
	if not _cache.has(id):
		var out := {}
		for t in WorldBonds.nature(id):
			for k in TEMPER.get(t, {}):
				out[k] = float(out.get(k, 1.0)) * float(TEMPER[t][k])
		_cache[id] = out
	return _cache[id]


static func rate(p: Dictionary, what: String) -> float:
	return _of(p["id"]).get(what, 1.0)


static func _nature(id: String) -> Array:
	return WorldBonds.nature(id) if WorldDefs.grid != null else []


## 這一段路要不要去敵境：每 HOME_SHARE 段的中間那段；好戰的再多一段
static func raids_now(p: Dictionary) -> bool:
	var k := int(p["leg"]) % WorldDefs.HOME_SHARE
	return k == WorldDefs.HOME_SHARE / 2 or (k == WorldDefs.HOME_SHARE / 2 + 1 and _nature(p["id"]).any(func(t): return t in EAGER))


## 他會去打、去騷擾幾座最近的敵國據點。d 是 WorldLords.def_of
static func raid_count(d: Dictionary) -> int:
	var stance: Dictionary = WorldDefs.STANCE[d["nation"]]
	if d.get("keep", false) or d.get("homeland", false) or not stance["out"]:
		return 0
	var n := int(stance["field" if d.get("field", false) else "guard"])
	for t in _nature(d["id"]):
		n += int(RAID.get(t, 0))
	return maxi(n, 0)


# ---------------------------------------------------------------------------
# 國王召集
# ---------------------------------------------------------------------------
## 會來的機率（%）。town = 要救的據點（"" = 出兵攻城）
static func answer_chance(w: WorldState, id: String, town := "") -> int:
	var nation: String = w.party(id)["nation"]
	var king := WorldBonds.king_id(nation)
	if id == king or _nature(id).is_empty() or w.party(king).is_empty():
		return 100
	if WorldBonds.key(id) in ANSWER_ALWAYS or (town != "" and tie(w, id, town) > 0):
		return 100
	var n := ANSWER + clampi(WorldBonds.between(w, id, king) / ANSWER_KING, -ANSWER_KING_MAX, ANSWER_KING_MAX)
	for t in _nature(id):
		n += int((ANSWER_RELIEF if town != "" else ANSWER_ATTACK).get(t, 0))
	return clampi(n, ANSWER_MIN, 100)


static func answers(w: WorldState, id: String, town := "") -> bool:
	var when := w.ticks / int(ANSWER_DAYS * 24.0 / WorldState.TICK)
	return absi(hash([id, town, when, "call"])) % 100 < answer_chance(w, id, town)


## 召集發出去之後：沒來的，國王記在心裡
static func snubbed(w: WorldState, nation: String, absent: Array) -> void:
	for id in absent:
		WorldBonds.bump(w, id, WorldBonds.king_id(nation), SNUB)


# ---------------------------------------------------------------------------
# 朋友與仇人
# ---------------------------------------------------------------------------
static func friends(w: WorldState, a: String, b: String) -> bool:
	return WorldBonds.is_lord(a) and WorldBonds.is_lord(b) and WorldBonds.between(w, a, b) >= WorldBonds.FRIEND


## p 願不願意跟 lead 一起上（lead 可以是玩家）：1 = 朋友，遠一點也來；-1 = 討厭他，不來（領主之間，公私分明的照來）；0 = 普通
static func side_with(w: WorldState, lead: String, id: String) -> int:
	if not WorldBonds.on() or not WorldBonds.is_lord(id):
		return 0
	if lead == WorldDefs.PLAYER:
		var n := WorldBonds.of(w, id)
		return 1 if n >= WorldBonds.FRIEND else (-1 if n <= WorldBonds.COLD else 0)
	if not WorldBonds.is_lord(lead):
		return 0
	var n := WorldBonds.between(w, id, lead)
	if n >= WorldBonds.FRIEND:
		return 1
	return -1 if n <= WorldBonds.COLD and not _nature(id).any(func(t): return t in DUTY) else 0


## 這座據點跟他的關係：1 = 裡面有他的朋友，或那是朋友的城；-1 = 那是仇人的城、裡面也沒有朋友，他不想管；0 = 普通
static func tie(w: WorldState, id: String, town: String) -> int:
	var nation: String = w.party(id)["nation"]
	var out := 0
	var ids := WorldSiege.defenders(w, town).map(func(p): return p["id"])
	var seats: Array = []
	for l in WorldDefs.lords_at(town):
		if WorldBonds.serves(w, l) and l["nation"] == nation:
			seats.append(WorldDefs.lord_id(l))
	for q in ids + seats:
		if q == id:
			return 0                           # 自己的城：照平常的規則守
		if friends(w, id, q) and w.party(q)["nation"] == nation:
			return 1
		if q in seats and WorldBonds.between(w, id, q) <= WorldBonds.FOE and not _nature(id).any(func(t): return t in DUTY):
			out = -1
	return out


## 正在被 foe 追、或從牠附近逃走的朋友，沒有就是空的
static func hunted(w: WorldState, p: Dictionary, foe: Dictionary) -> Dictionary:
	if foe["go"]["kind"] != "party":
		return {}
	var q := w.party(foe["go"]["id"])
	return q if not q.is_empty() and q != p and q["nation"] == p["nation"] and q["inside"] == "" and friends(w, p["id"], q["id"]) else {}


# ---------------------------------------------------------------------------
# 介面
# ---------------------------------------------------------------------------
const HABITS := {
	"upright": "友軍被圍時多半會去救，不計較私人恩怨", "loyal": "國王召集一定到", "kind": "樂意救援友軍，對出兵攻打別國興趣不高", "warlike": "敢跟比自己強的敵人打",
	"proud": "不太把國王的召集放在心上，也不肯輕易撤退", "wary": "時常不響應召集，敵軍一多就避開", "greedy": "國王要救人時常常推託", "pragmatic": "有把握才打，追不上就算了",
}
const HABITS_OUT := {"kind": "不會自己去侵擾別國", "warlike": "常自己帶兵深入敵境", "greedy": "喜歡找機會攻城", "wary": "不常離開自己的地盤"}      # 會自己出門的領主才有

const HABIT_HOMELAND := "沒有召集時，先守好自己的領地和國家"
const HABIT_KIND_HOME := "樂意救援友軍"


## 這位領主的作風，一種性格一句。照實際的規則寫：國王自己不用響應召集，守在國內的、住村莊的不會自己去敵境
static func habits(w: WorldState, id: String) -> Array:
	var p := w.party(id)
	var d := WorldLords.def_of(p)
	var out: Array = []
	if WorldBonds.key(id) in ANSWER_ALWAYS:
		out.append("國王召集一定到")
	if d.get("homeland", false):
		out.append(HABIT_HOMELAND)
	for t in _nature(id):
		if d.get("homeland", false) and t == "kind":
			out.append(HABIT_KIND_HOME)            # 溫厚的那兩句跟上面的重複或矛盾
			continue
		if HABITS_OUT.has(t) and not p["village"] and not d.get("keep", false) and WorldDefs.STANCE[d["nation"]]["out"]:
			out.append(HABITS_OUT[t])
		if id != WorldBonds.king_id(p["nation"]) or not t in ["loyal", "proud", "wary", "greedy"]:
			out.append(HABITS[t])
	return out
