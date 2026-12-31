class_name WorldBonds
extends RefCounted
## 好感、領主性格、俘虜與招降（2026-12-27，只有五國地圖）。數值與性格都在這個檔最上面，全部暫定；視窗在 WorldBondsUi。
## 好感 -100～100。玩家對每位領主一個數字；領主之間 = 出身算出來的底（base）＋發生過的事（存檔只記後者，會慢慢淡掉）。
## 領主不會死：打輸只是退場，或被你俘虜後放走、付贖金、投向你。
##
## 資料在 WorldState.bonds：
##   me      {領主 id: 對玩家的好感}，沒列的是 0
##   them    {"id|id": 兩位領主之間多了、少了多少}，id 照字母順序
##   gift    {領主 id: 第幾個 tick 送過禮}
##   held    [領主 id…] 剛俘虜、等玩家處置的
##   king    玩家稱王了沒。建國還沒做，現在都是 false；做的時候設這一格，玩家的部隊換成自己的國家代號
##   crowns  {領主 id: 他自立的國家代號}。自立也還沒做，招降條件先讀這一格
##   exiled  [領主 id…] 離開大陸、不會再出現的
##
## 有些領主的招降條件和私下的交情屬於劇情，不進版本庫：放在 STORY 其中一個檔，沒有那個檔就全部照一般規則。格式（代號同下面 NATURE 的鍵）：
##   {"ties": {"代號|代號": 好感}, "recruit": {"代號": {"need": 需要的好感, "weak": 他的國家要衰弱, "king": 玩家要稱王, "cities"／"castles"／"lords": 玩家陣營至少幾座城鎮、城堡、幾位領主,
##     "leader": 他追隨的領主, "follow": 那位投向你之後需要的好感, "sworn": 那位自立為王時絕不離開, "crown_need": 那位自立為王時需要的好感}}}

const STORY := ["user://world_story.json", "res://private/world_story.json"]

# --- 性格 ---
const TRAITS := {
	"upright": "正直", "loyal": "忠誠", "kind": "溫厚", "warlike": "好戰", "proud": "高傲", "wary": "多疑", "greedy": "貪利", "pragmatic": "務實",
}
## 每位領主 1～2 種。Leo 設定過的照設定，其餘是 Claude 排的。鍵是 look，凌鎮嶽是 guhong；境外部落的領主沒有
const NATURE := {
	"a_king": ["warlike", "proud"], "a_marshal": ["upright", "loyal"], "a_edwin": ["kind"], "a_cheff": ["pragmatic"], "a_gerwin": ["upright"], "a_clement": ["pragmatic"],
	"a_grant": ["warlike", "loyal"], "a_hesser": ["proud"], "a_reynard": ["pragmatic"], "a_corwin": ["wary"], "a_rupert": ["loyal"], "a_beaumont": ["greedy", "proud"],
	"a_deane": ["warlike"], "a_ashlin": ["kind"], "a_oswin": ["pragmatic"], "a_chris": ["upright"], "a_durand": ["greedy"], "a_edward": ["upright", "warlike"],
	"a_alban": ["upright"], "a_tobin": ["warlike"], "a_jerome": ["pragmatic"], "a_wilbur": ["kind"], "a_glenn": ["greedy"],
	"b_emperor": ["wary"], "guhong": ["upright", "loyal"], "b_shi": ["loyal"], "b_suheng": ["pragmatic"], "b_fang": ["greedy"], "b_gu": ["pragmatic"], "b_xuzhong": ["wary"],
	"b_cao": ["loyal", "proud"], "b_xiedong": ["kind"], "b_wei": ["upright"], "b_heshuo": ["warlike"], "b_zhou": ["pragmatic"], "b_huoyuan": ["kind"], "b_pei": ["proud"],
	"b_xue": ["loyal"], "b_qin": ["warlike"], "b_shenyue": ["pragmatic"], "b_hanlie": ["warlike", "proud"], "b_tian": ["kind"], "b_du": ["wary"],
	"c_king": ["wary", "pragmatic"], "c_elin": ["kind"], "c_haakon": ["warlike"], "c_usha": ["wary"], "c_herold": ["kind", "pragmatic"], "c_signe": ["loyal"],
	"c_rodmar": ["proud"], "c_ulfar": ["warlike"], "c_adalbert": ["upright"], "c_ttt1619": ["pragmatic", "kind"], "c_naima": ["kind"], "c_jorg": ["greedy"],
	"c_anselm": ["upright"], "c_tibor": ["loyal"], "c_herbert": ["pragmatic"],
	"d_chief": ["warlike", "proud"], "d_harvar": ["pragmatic"], "d_bengt": ["upright", "pragmatic"], "d_sigrid": ["upright", "warlike"], "d_branka": ["warlike"], "d_gorm": ["proud"],
	"d_magnus": ["upright"], "d_jorn": ["kind"], "d_halstein": ["loyal"], "d_ingvi": ["upright"], "d_folke": ["warlike", "loyal"], "d_runa": ["wary"], "d_torvald": ["kind"], "d_oddny": ["greedy"],
	"e_king": ["kind", "upright"], "e_matilda": ["upright", "loyal"], "e_konrad": ["warlike", "loyal"], "e_rudolf": ["kind"], "e_greta": ["upright"],
}
# --- 領主之間的底 ---
const SAME_NATION := 10
const FAMILY := {"e": 25}                  # 艾森哈特的國王與領主同一家族
const ALIKE := 8                           # 每個相同的性格（高傲的除外：互相看不順眼）
const CLASH := [["warlike", "kind"], ["upright", "greedy"], ["proud", "proud"], ["upright", "wary"]]
const CLASH_COST := 10
const WHIM := 6                            # 說不出原因的好惡，上下浮動多少
## 圈子：同一圈的多這麼多
const CIRCLES := [
	{"with": ["guhong", "b_xuzhong", "b_xiedong", "b_shenyue"], "add": 40},                          # 長城的將領
	{"with": ["d_bengt", "d_jorn", "d_magnus", "d_folke", "d_torvald"], "add": 40},                  # 貓爪團
	{"with": ["c_elin", "c_usha", "c_herold", "c_signe", "c_ulfar", "c_naima"], "add": 15},          # 雪境部落
	{"with": ["c_king", "c_haakon", "c_rodmar", "c_adalbert", "c_ttt1619", "c_jorg", "c_anselm", "c_tibor", "c_herbert"], "add": 10},      # 外來的貴族騎士
]
## 好友、堂兄弟、舅甥、親信；鍵照字母順序
const TIES := {"a_chris|a_edward": 30, "a_chris|a_gerwin": 30, "a_edward|a_grant": 30, "b_cao|b_emperor": 35, "e_king|e_konrad": 15,
	"a_cheff|a_chris": 36, "a_cheff|a_edward": 36,            # Cheff 跟這兩位交好（Leo 2026-12-31）
	# Ttt1619 是貴族，但跟雪境部落的領主也處得來（Leo 2026-12-31）；烏爾法好戰，跟溫厚的本來合不來，多補一點
	"c_elin|c_ttt1619": 10, "c_herold|c_ttt1619": 10, "c_naima|c_ttt1619": 10, "c_signe|c_ttt1619": 10, "c_ttt1619|c_ulfar": 20, "c_ttt1619|c_usha": 10}
const FADE_DAYS := 10                      # 發生過的事每幾天淡掉 1 點
# --- 領主之間發生的事 ---
const LORDS_WON := 2                       # 一起打贏、一起攻下據點
const LORDS_SAVED := 5                     # 替人解圍
const LORDS_FOUGHT := -1                   # 互相打過一仗
# --- 玩家做的事 ---
const WON := 4                             # 跟友軍一起打贏
const SAVED := 4                           # 那一仗是幫他們解圍、守城，再加
const SEAT_HELD := 5                       # 守住他的城，人不在場也會知道
const SEAT_BACK := 10                      # 替他收復
const LOST := 1                            # 一起打輸
const DESERTED := -5                       # 丟下友軍自己撤退；正直、好戰的看得更重
const DESERTED_MORE := -8
const BEAT := -2                           # 打敗他；好戰的佩服，不記恨
const BEAT_PROUD := -5
const FRIEND := 40                         # 交情多少以上算朋友：你打敗他，他的朋友 -1；放走他，朋友 +2
const FOE := -20                           # 多少以下算仇人：你打敗他，仇人 +1
const WARY_GAIN := 0.7                     # 多疑的人好感加得慢
const COLD := -30                          # 低到這樣，野戰時不會過來幫你
# --- 送禮 ---
const GIFTS := [[100, 2], [300, 5], [800, 9]]      # 幾金、加多少
const GIFT_DAYS := 10                      # 同一位隔幾天才收
const GIFT_TOP := 40                       # 送禮最多加到這裡，再上去要靠交情
const GIFT_LIKE := {"greedy": 1.5, "upright": 0.6}
# --- 俘虜 ---
const CATCH := 0.35                        # 打贏野戰，每位敵方領主被你抓到的機率
const CATCH_TOWN := 0.6                    # 攻下據點，守在裡面的
const FREE := 10                           # 放走
const FREE_LIKE := {"upright": 14, "kind": 14, "proud": 6}
const RANSOM := {"village": 200, "castle": 400, "city": 700, "capital": 1500}
const RANSOM_COST := -6
const RANSOM_LIKE := {"greedy": -2, "proud": -12}
const EXILE_RENOWN := 200                  # 放亡國的君主流亡，聲望加多少
# --- 招降（一般領主）---
const NEED := 60
const NEED_TRAIT := {"loyal": 25, "upright": 10, "pragmatic": -10}
const NEED_WEAK := -20                     # 他的國家衰弱時；務實的再 NEED_WEAK_PRAG
const NEED_WEAK_PRAG := -10
const NEED_KING := 4                       # 他跟國王的交情除以這個，最多上下 NEED_KING_MAX
const NEED_KING_MAX := 10
const NEED_RANGE := Vector2i(40, 100)
const LEFT_KING := -40                     # 投向你之後：他和舊國王之間、你和舊國王之間
const TOOK_LORD := -15


static func on() -> bool:
	return WorldDefs.grid != null


static func fresh() -> Dictionary:
	return {"me": {}, "them": {}, "gift": {}, "held": [], "king": false, "crowns": {}, "exiled": []}


## 讀存檔：JSON 的數字讀回來是小數；舊存檔沒有這一份就從頭算
static func read(d: Dictionary) -> Dictionary:
	var out := fresh()
	for k in ["me", "them", "gift"]:
		for id in d.get(k, {}):
			out[k][id] = int(d[k][id])
	for k in ["held", "exiled"]:
		out[k] = Array(d.get(k, [])).duplicate()
	out["king"] = bool(d.get("king", false))
	out["crowns"] = d.get("crowns", {}).duplicate()
	return out


# ---------------------------------------------------------------------------
# 誰
# ---------------------------------------------------------------------------
## 有名字的領主（五國、境外部落）；玩家、強盜、守軍不是
static func is_lord(id: String) -> bool:
	return on() and id != WorldDefs.PLAYER and not WorldDefs.party_def(id).is_empty()


static func key(id: String) -> String:
	return WorldDefs.party_def(id).get("look", "guhong")


## 代號 → 領主 id（"" = 不在地圖上）
static func id_of(look: String) -> String:
	for d in WorldDefs.parties:
		if d["id"] != WorldDefs.PLAYER and d.get("look", "guhong") == look:
			return d["id"]
	return ""


static func nature(id: String) -> Array:
	return NATURE.get(key(id), [])


static func nature_text(id: String) -> String:
	return Lang.list(nature(id).map(func(t): return TRAITS[t]))


static func king_id(nation: String) -> String:
	return "lord_%s_capital" % nation


static func word(n: int) -> String:
	for r in [[80, "生死之交"], [FRIEND, "交情深厚"], [15, "友善"], [-14, "普通"], [-39, "冷淡"], [-79, "厭惡"]]:
		if n >= int(r[0]):
			return r[1]
	return "仇視"


static var _story: Variant = null


static func story() -> Dictionary:
	if _story == null:
		_story = {}
		for path in STORY:
			if FileAccess.file_exists(path):
				var d = JSON.parse_string(FileAccess.get_file_as_string(path))
				if d is Dictionary:
					_story = d
					break
				push_warning("劇情設定讀不出來：" + path)
	return _story


# ---------------------------------------------------------------------------
# 好感
# ---------------------------------------------------------------------------
static func of(w: WorldState, id: String) -> int:
	return int(w.bonds["me"].get(id, 0))


## 玩家對這位領主的好感加減 n。回傳實際變了多少
static func change(w: WorldState, id: String, n: int) -> int:
	if n > 0 and "wary" in nature(id):
		n = maxi(roundi(n * WARY_GAIN), 1)
	var was := of(w, id)
	var now := clampi(was + n, -100, 100)
	w.bonds["me"][id] = now
	return now - was


static func _pair(a: String, b: String) -> String:
	return a + "|" + b if a < b else b + "|" + a


static var _bases := {}


## 兩位領主沒發生過什麼事時的好感
static func base(a: String, b: String) -> int:
	var pair := _pair(a, b)
	if _bases.has(pair):
		return _bases[pair]
	var ka := key(a)
	var kb := key(b)
	var na: String = WorldDefs.party_def(a)["nation"]
	var n := 0
	if na == WorldDefs.party_def(b)["nation"]:
		n += int(FAMILY.get(na, SAME_NATION))
	for t in nature(a):
		if t != "proud" and t in nature(b):
			n += ALIKE
	for c in CLASH:
		if (c[0] in nature(a) and c[1] in nature(b)) or (c[1] in nature(a) and c[0] in nature(b)):
			n -= CLASH_COST
	for c in CIRCLES:
		if ka in c["with"] and kb in c["with"]:
			n += int(c["add"])
	n += int(TIES.get(_pair(ka, kb), 0)) + int(story().get("ties", {}).get(_pair(ka, kb), 0))
	n += absi(hash(pair)) % (WHIM * 2 + 1) - WHIM
	_bases[pair] = clampi(n, -100, 100)
	return _bases[pair]


static func between(w: WorldState, a: String, b: String) -> int:
	return clampi(base(a, b) + int(w.bonds["them"].get(_pair(a, b), 0)), -100, 100)


static func bump(w: WorldState, a: String, b: String, n: int) -> void:
	if a == b or not is_lord(a) or not is_lord(b):
		return
	var pair := _pair(a, b)
	w.bonds["them"][pair] = clampi(int(w.bonds["them"].get(pair, 0)) + n, -100, 100)


## 一群領主互相加減
static func bump_all(w: WorldState, team: Array, n: int) -> void:
	for i in team.size():
		for k in range(i + 1, team.size()):
			bump(w, team[i]["id"], team[k]["id"], n)


static func tick(w: WorldState) -> void:
	if w.ticks % int(FADE_DAYS * 24.0 / WorldState.TICK) != 0:
		return
	var them: Dictionary = w.bonds["them"]
	for k in them.keys():
		them[k] -= signi(them[k])
		if them[k] == 0:
			them.erase(k)


## 跟這位最好、最壞的領主：[[好感, id]…]，好的在前，各取 most 位
static func circle(w: WorldState, id: String, most := 3) -> Dictionary:
	var all: Array = []
	for p in w.parties:
		if p["id"] != id and is_lord(p["id"]):
			all.append([between(w, id, p["id"]), p["id"]])
	all.sort()
	var bad := all.filter(func(e): return e[0] <= FOE).slice(0, most)
	all.reverse()
	return {"good": all.filter(func(e): return e[0] >= FRIEND).slice(0, most), "bad": bad}


# ---------------------------------------------------------------------------
# 戰後
# ---------------------------------------------------------------------------
## 領主對領主打完（WorldState._end_fight）。saved = 這一仗替他們解了圍
static func lords_fought(w: WorldState, win: Array, lose: Array, saved: Array) -> void:
	bump_all(w, win, LORDS_WON)
	for p in win:
		for q in lose:
			bump(w, p["id"], q["id"], LORDS_FOUGHT)
		for q in saved:
			if not q in win:
				bump(w, p["id"], q["id"], LORDS_SAVED)


## 玩家打完一仗（WorldBattle._after）。回傳戰報要加的幾行
static func after_battle(b: WorldBattle) -> Array[String]:
	var w := b.world
	var got := {}                              # 領主 id → 變了多少
	var add := func(id: String, n: int) -> void:
		var d := change(w, id, n)
		if d != 0:
			got[id] = int(got.get(id, 0)) + d
	var mates := b.us.slice(1).filter(func(p): return is_lord(p["id"]))
	var foes := b.them.filter(func(p): return is_lord(p["id"]))
	var win := b.end == WorldBattle.End.WIN
	for p in mates:
		if win:
			add.call(p["id"], WON + (SAVED if b.relief else 0))
		elif b.end == WorldBattle.End.RETREAT:
			add.call(p["id"], DESERTED_MORE if _any(p["id"], ["upright", "warlike"]) else DESERTED)
		else:
			add.call(p["id"], LOST)
	var caught: Array[String] = []
	if win:
		bump_all(w, mates, LORDS_WON)
		for p in foes:
			if not "warlike" in nature(p["id"]):
				add.call(p["id"], BEAT_PROUD if "proud" in nature(p["id"]) else BEAT)
			_ripple(w, p["id"], -1, 1, foes + mates, add)
		if b.town != "":
			_seat(w, b, mates, add)
		caught = _catch(b, foes)
	var out: Array[String] = []
	var ids := got.keys()
	ids.sort_custom(func(x, y): return absi(got[x]) > absi(got[y]))
	if not ids.is_empty():
		var names := Lang.list(ids.slice(0, 5).map(func(id): return "%s %+d" % [w.party(id)["name"], got[id]]))
		out.append(Lang.t("好感：{0}", [names]) if ids.size() <= 5 else Lang.t("好感：{0}，另有 {1} 位也聽說了", [names, ids.size() - 5]))
	if not caught.is_empty():
		out.append(Lang.t("俘虜了 {0}，等你處置", [Lang.list(caught)]))
	return out


static func _any(id: String, traits: Array) -> bool:
	return traits.any(func(t): return t in nature(id))


## 消息傳開：他的朋友、仇人對玩家的看法跟著變
static func _ripple(w: WorldState, id: String, friends: int, foes: int, skip: Array, add: Callable) -> void:
	for q in w.parties:
		if is_lord(q["id"]) and q["id"] != id and not q in skip:
			var n := between(w, id, q["id"])
			if n >= FRIEND:
				add.call(q["id"], friends)
			elif n <= FOE and foes != 0:
				add.call(q["id"], foes)


## 守住、收復了哪位領主的城：他人不在場也會感謝
static func _seat(w: WorldState, b: WorldBattle, mates: Array, add: Callable) -> void:
	var s := WorldDefs.settlement(b.town)
	if s["nation"] != w.player()["nation"]:
		return
	for l in WorldDefs.lords_at(b.town):
		var p := w.party(WorldDefs.lord_id(l))
		if not p.is_empty() and p["nation"] == s["nation"] and (not b.defend or not p in mates):
			add.call(p["id"], SEAT_HELD if b.defend else SEAT_BACK)


static func _catch(b: WorldBattle, foes: Array) -> Array[String]:
	var rng := RandomNumberGenerator.new()
	rng.seed = b.setup.seed_value + 4
	var out: Array[String] = []
	for p in foes:
		var hit := rng.randf() < (CATCH_TOWN if b.town != "" and not b.defend else CATCH)
		if hit and not WorldTribes.has(p["nation"]) and not p["id"] in b.world.bonds["held"]:
			b.world.bonds["held"].append(p["id"])
			out.append(p["name"])
	return out


# ---------------------------------------------------------------------------
# 俘虜、送禮
# ---------------------------------------------------------------------------
## 亡國的君主：放走就離開大陸，不能要贖金
static func fallen_king(w: WorldState, id: String) -> bool:
	return w.bonds["crowns"].has(id) and holdings(w, w.bonds["crowns"][id]) == Vector2i.ZERO


## 放走。回傳好感變了多少
static func set_free(w: WorldState, id: String) -> int:
	w.bonds["held"].erase(id)
	if fallen_king(w, id):
		_exile(w, id)
		return 0
	_ripple(w, id, 2, 0, [], func(q, n): change(w, q, n))
	return change(w, id, _by_trait(id, FREE_LIKE, FREE))


static func ransom_price(id: String) -> int:
	return RANSOM[WorldEco._size_of(WorldDefs.settlement(WorldDefs.party_def(id)["seat"]))]


static func ransom(w: WorldState, id: String) -> int:
	w.bonds["held"].erase(id)
	w.eco["gold"] += ransom_price(id)
	return change(w, id, _by_trait(id, RANSOM_LIKE, RANSOM_COST))


## 性格對應的數字；兩種性格都有列就取影響比較大的
static func _by_trait(id: String, table: Dictionary, plain: int) -> int:
	var hits := nature(id).filter(func(t): return table.has(t)).map(func(t): return int(table[t]))
	hits.sort_custom(func(a, b): return absi(a) > absi(b))
	return plain if hits.is_empty() else hits[0]


## 為什麼現在不能送禮（"" = 可以）
static func no_gift(w: WorldState, id: String) -> String:
	if of(w, id) >= GIFT_TOP:
		return "你們的交情已經不是送禮能再增進的了"
	var left := int(w.bonds["gift"].get(id, -1000000000)) + int(GIFT_DAYS * 24.0 / WorldState.TICK) - w.ticks
	return Lang.t("最近才收過你的禮，{0} 天後再說", [ceili(left * WorldState.TICK / 24.0)]) if left > 0 else ""


static func gift(w: WorldState, id: String, k: int) -> int:
	if no_gift(w, id) != "" or int(w.eco["gold"]) < int(GIFTS[k][0]):
		return 0
	w.eco["gold"] -= int(GIFTS[k][0])
	w.bonds["gift"][id] = w.ticks
	var n := float(GIFTS[k][1])
	for t in nature(id):
		n *= float(GIFT_LIKE.get(t, 1.0))
	return change(w, id, mini(maxi(roundi(n), 1), GIFT_TOP - of(w, id)))


# ---------------------------------------------------------------------------
# 招降
# ---------------------------------------------------------------------------
## 這一國現在有幾座城鎮（含首都）、幾座城堡
static func holdings(w: WorldState, nation: String) -> Vector2i:
	var out := Vector2i.ZERO
	for s in WorldDefs.settlements:
		if WorldSiege.nation(w, s) == nation:
			out += Vector2i(1, 0) if s["kind"] == "city" else Vector2i(0, 1)
	return out


## 這一國有幾位領主，玩家不算
static func lords(w: WorldState, nation: String) -> int:
	return w.parties.filter(func(p): return p["nation"] == nation and is_lord(p["id"])).size()


## 衰弱（Leo 2026-12-27）：城鎮＋城堡不到玩家陣營的一半，而且丟過自己的據點（艾森哈特本來就小，不算衰弱）
static func weak(w: WorldState, nation: String) -> bool:
	var a := holdings(w, nation)
	var b := holdings(w, w.player()["nation"])
	return (a.x + a.y) * 2 < b.x + b.y and WorldDefs.settlements.any(func(s): return s["nation"] == nation and WorldSiege.nation(w, s) != nation)


## 能不能勸他投向玩家這一邊：{"need": 要多少好感, "why": 還差什麼（空的 = 他會答應）}。結果是固定的，不擲骰
static func judge(w: WorldState, id: String) -> Dictionary:
	var p := w.party(id)
	var mine: String = w.player()["nation"]
	var no := func(text: String) -> Dictionary: return {"need": 0, "why": [text]}
	if p["nation"] == mine:
		return no.call("對方已經在你這一邊")
	if WorldTribes.has(p["nation"]):
		return no.call("境外的部落不會歸順")
	if w.bonds["crowns"].has(id):              # 自立為王的：先滅他的國家，再俘虜他本人
		if not fallen_king(w, id) or not id in w.bonds["held"]:
			return no.call("對方已經自立為王，要先擊敗對方的王國、俘虜本人")
		return _by_heart(w, id, int(_rule(id).get("need", NEED)), [])
	if id == king_id(p["nation"]):
		return no.call("一國之君不會投向別人")
	var r := _rule(id)
	if r.is_empty():
		return _by_heart(w, id, _need(w, id), [])
	var boss := id_of(r.get("leader", ""))
	if boss != "" and not w.party(boss).is_empty():
		if w.party(boss)["nation"] == mine:
			return _by_heart(w, id, int(r.get("follow", r["need"])), [])
		if w.bonds["crowns"].has(boss):
			if r.get("sworn", false) or not r.has("crown_need"):
				return no.call(Lang.t("對方誓死追隨 {0}", [w.party(boss)["name"]]))
			return _by_heart(w, id, int(r["crown_need"]), [])
	var why: Array[String] = []
	if r.get("king", false) and not w.bonds["king"]:
		why.append("對方只會追隨一國之君，你還沒有稱王")
	var have := holdings(w, mine)
	for e in [["cities", have.x, "你這一邊要有 {0} 座城鎮（現在 {1}）"], ["castles", have.y, "你這一邊要有 {0} 座城堡（現在 {1}）"], ["lords", lords(w, mine), "你這一邊要有 {0} 位領主（現在 {1}）"]]:
		if int(e[1]) < int(r.get(e[0], 0)):
			why.append(Lang.t(e[2], [int(r[e[0]]), e[1]]))
	if r.get("weak", false) and not weak(w, p["nation"]):
		why.append(Lang.t("{0}還沒有衰弱，不會離開", [TroopTree.faction(p["nation"])["name"]]))
	return _by_heart(w, id, int(r["need"]), why)


static func _rule(id: String) -> Dictionary:
	return story().get("recruit", {}).get(key(id), {})


static func _by_heart(w: WorldState, id: String, need: int, why: Array[String]) -> Dictionary:
	if of(w, id) < need:
		why.append(Lang.t("交情還不夠：要 {0}，現在 {1}", [need, of(w, id)]))
	return {"need": need, "why": why}


## 一般領主需要多少好感
static func _need(w: WorldState, id: String) -> int:
	var n := NEED
	for t in nature(id):
		n += int(NEED_TRAIT.get(t, 0))
	var nation: String = w.party(id)["nation"]
	if weak(w, nation):
		n += NEED_WEAK + (NEED_WEAK_PRAG if "pragmatic" in nature(id) else 0)
	if not w.party(king_id(nation)).is_empty():
		n += clampi(between(w, id, king_id(nation)) / NEED_KING, -NEED_KING_MAX, NEED_KING_MAX)
	return clampi(n, NEED_RANGE.x, NEED_RANGE.y)


## 投向玩家這一邊：帶著部隊過來，封地留在原本的國家（分封還沒做）。條件不夠就什麼都不做
static func recruit(w: WorldState, id: String) -> bool:
	if not judge(w, id)["why"].is_empty():
		return false
	var p := w.party(id)
	var old: String = p["nation"]
	_hand_over(w, id)
	WorldCampaign.leave(w, p)
	w.bonds["held"].erase(id)
	w.bonds["crowns"].erase(id)
	p["nation"] = w.player()["nation"]
	p["go"] = WorldState._no_go()
	p["plan"] = "patrol"
	p["siege"] = ""
	p["march"] = 0.0
	WorldState.changed(p)
	if p["inside"] != "":                      # 人還在舊國的城裡：帶兵離開
		w.fall_back(id, WorldDefs.REST_HOURS)
	var king := king_id(old)
	if not w.party(king).is_empty():
		bump(w, id, king, LEFT_KING)
		change(w, king, TOOK_LORD)
	w.events.append({"kind": "news", "text": Lang.t("{0} 離開{1}，投向{2}", [p["name"], TroopTree.faction(old)["name"], TroopTree.faction(p["nation"])["name"]])})
	return true


## 他替舊國暫管的據點交給國王
static func _hand_over(w: WorldState, id: String) -> void:
	for t in w.owners:
		if w.owners[t]["by"] == id:
			w.owners[t]["by"] = king_id(w.owners[t]["nation"])


static func _exile(w: WorldState, id: String) -> void:
	var p := w.party(id)
	_hand_over(w, id)
	WorldCampaign.leave(w, p)
	w.parties.erase(p)
	for q in w.parties:
		if q["go"]["kind"] == "party" and q["go"]["id"] == id:
			w.stop(q["id"])
	w.bonds["exiled"].append(id)
	if WorldEco.on():
		w.eco["renown"] += EXILE_RENOWN
	w.events.append({"kind": "news", "text": Lang.t("{0} 離開奧維薩大陸，流亡海外", [p["name"]])})


## 現在還替原本的國家守著駐地嗎（投向別國、流亡的不算）
static func serves(w: WorldState, l: Dictionary) -> bool:
	return w.party(WorldDefs.lord_id(l)).get("nation", "") == l["nation"]
