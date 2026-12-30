class_name WorldEco
extends RefCounted
## 玩家的金錢、軍餉、糧食、徵兵、戰利品（2026-12-27，只有五國地圖）。數值都在這個檔最上面，全部暫定。
## 領主還沒有自己的錢：他們照舊在據點免費補兵。以後做據點財富時，改 _slots()（人數）與 TIERS（品質）就好。
##
## 資料在 WorldState.eco：
##   gold    金幣（整數）　　tab  在城裡吃飯還沒湊到 1 金的零頭
##   food    糧食幾份（一人一天一份，騎兵連馬兩份）
##   late／hungry  連續幾天發不出軍餉／連續幾小時沒東西吃
##   hired   這一批已經徵走的人 {據點 id: {"k": 第幾批, 兵種 id: 人數}}；每批有哪些人是算出來的，不用存
##   renown  聲望，不會低於 0
##   goods   行李：撿到、買來還沒穿的裝備 {物品 id: 件數}，見 WorldLoot
##   gear    玩家身上穿戴的，見 WorldGear　　bought  這一批商店已經買走的，見 WorldShop

static var enabled := true                 # 檢查舊規則時關掉：玩家 80 人、免費補兵

# --- 開局 ---
const START_GOLD := 300
const START_FOOD_DAYS := 10.0
const START := {"infantry": 14, "archer": 6}      # 都是第 1 階
# --- 部隊上限（含傷兵）＝ LIMIT ＋ 統率每點 CharacterStats.COMMAND_PER ＋ 聲望每 100 點 RENOWN_MEN。爵位以後再加（Leo 2026-12-27）---
const LIMIT := 50
const RENOWN_MEN := 2
# --- 聲望：打贏才有，看雙方強弱（Leo 2026-12-27）---
# 點數 ＝（對方兵力抵幾個第 2 階兵 × RENOWN_FOE ＋ 據點或解圍的份）×（對方兵力 ÷ 我方兵力）的平方。兵力只算人數與兵階。
# 勢均力敵 ×1；兩倍兵力打人 ×0.25；差 RENOWN_EASY 以下完全沒有，反覆欺負弱小的據點刷不到；以少勝多最多 × RENOWN_BEST。跟友軍一起打照兵力分
const RENOWN_FOE := 2.0
const RENOWN_EASY := 0.25
const RENOWN_BEST := 2.0
const RENOWN_TOWN := {"castle": 300, "city": 600, "capital": 750}
const RENOWN_RELIEF := 300                 # 守住據點、打退圍城的敵軍
# --- 每人的價錢與日餉，第 1～5 階 ---
const HIRE := [10, 25, 60, 120, 240]
const WAGE := [1, 2, 4, 7, 11]
const HIRE_CAV := 3.0                      # 同階騎兵是步兵的幾倍（Leo：同階騎兵的軍費要貴很多）
const WAGE_CAV := 2.5                      # 4 階騎兵 18 = 3 階步兵的 4.5 倍
# --- 徵兵 ---
const RESTOCK_DAYS := 5.0                  # 幾天換一批
const SLOTS := {"village": Vector2i(6, 10), "castle": Vector2i(5, 8), "city": Vector2i(10, 16), "capital": Vector2i(10, 16)}
const TIERS := {"village": [1.0], "castle": [0.5, 0.5], "city": [0.5, 0.5], "capital": [0.5, 0.5]}      # 第 1、2 階各佔多少；更高階靠升級，見 WorldUpgrade（Leo 2026-12-27）
const LINE_SHARE := {"infantry": 0.55, "archer": 0.30, "cavalry": 0.15}
# --- 糧食 ---
const FOOD_PRICE := {"village": 0.4, "city": 0.5, "castle": 0.7}      # 一份幾金
const FOOD_SNOW := 1.3                     # C 國糧食貴幾倍
const CARRY_DAYS := 20.0                   # 最多帶幾天份
# --- 發不出軍餉、沒東西吃 ---
const HUNGRY_HEAL := 0.25                  # 斷糧時傷兵恢復剩幾成；斷糧超過一天才開始有人離開
const LEAVE := 0.05                        # 第一天走掉幾成，之後每天多這麼多
const LEAVE_MAX := 0.20
const LOYAL := 10                          # 剩這麼多人就不會再走
# --- 戰利品：掉落的裝備（WorldLoot）與軍糧，照你在我方佔的兵力分 ---
const LOOT_FOOD := 2.0                     # 對方每人帶著幾份糧
const LOOT_TOWN := {"castle": 600, "city": 1500, "capital": 1800}      # 攻下據點的獎金
# --- 你暫管的據點每天的收入，被圍時沒有 ---
const INCOME := {"castle": 50, "city": 100, "capital": 120}
const CAPTURED_LOSE := 0.5                 # 被俘時錢被搜走幾成，糧食與撿到的裝備全沒了


static func on() -> bool:
	return enabled and WorldDefs.grid != null


static func setup(w: WorldState) -> void:
	var me := w.player()
	me["troops"] = []
	for line in START:
		_add(me, TroopTree.config_id(me["nation"], _picks(me["nation"], line, 1)[0]), START[line])
	w.eco = {"gold": START_GOLD, "tab": 0.0, "food": eaters(me) * START_FOOD_DAYS, "late": 0, "hungry": 0, "hired": {}, "goods": {}, "renown": 0,
		"gear": WorldGear.START.duplicate(true), "bought": {}}
	WorldBandits.fill(w)


## 存檔裡沒有這一份的（加入經濟之前的五國存檔）：給開局的錢與糧，原本的部隊留著
static func load_eco(w: WorldState, d: Dictionary) -> Dictionary:
	if not on():
		return d
	for p in w.parties.filter(WorldBandits.is_one):      # 分種類之前的存檔
		p.merge({"gang": "any", "land": "a"})
	if d.is_empty():
		return {"gold": START_GOLD, "tab": 0.0, "food": eaters(w.player()) * START_FOOD_DAYS, "late": 0, "hungry": 0, "hired": {}, "goods": {}, "renown": 0,
			"gear": WorldGear.START.duplicate(true), "bought": {}}
	var e := d.duplicate(true)
	for k in ["gold", "late", "hungry"]:
		e[k] = int(e[k])
	e["renown"] = int(e.get("renown", 0))
	for k in ["tab", "food"]:
		e[k] = snappedf(e[k], WorldState.GRAIN)
	for id in e["goods"]:
		e["goods"][id] = int(e["goods"][id])
	e["gear"] = WorldGear.load_gear(e.get("gear", {}))
	e["bought"] = e.get("bought", {})      # 有商店之前的存檔沒有
	for book in ["hired", "bought"]:
		for id in e[book]:
			for k in e[book][id]:
				e[book][id][k] = int(e[book][id][k])
	return e


# ---------------------------------------------------------------------------
# 價錢與開銷
# ---------------------------------------------------------------------------
static func tier(loadout: String) -> int:
	return clampi(int(UnitDefs.get_def(UnitDefs.index_of(WorldBattle._base(loadout))).get("tier", 1)), 1, HIRE.size())


static func _mounted(loadout: String) -> bool:
	return int(UnitDefs.get_def(UnitDefs.index_of(WorldBattle._base(loadout)))["unit"]) == 2


static func hire_price(loadout: String) -> int:
	return roundi(HIRE[tier(loadout) - 1] * (HIRE_CAV if _mounted(loadout) else 1.0))


static func wage(loadout: String) -> int:
	return roundi(WAGE[tier(loadout) - 1] * (WAGE_CAV if _mounted(loadout) else 1.0))


## 整支部隊一天的軍餉，連夥伴的薪水；傷兵也要發
static func wages(p: Dictionary) -> int:
	var sum := 0
	for r in p["troops"]:
		sum += (int(r["n"]) + int(r["w"])) * wage(r["loadout"])
	return sum + int(p.get("mates_pay", 0))


## 一天吃幾份：一人一份，騎兵的馬再一份
static func eaters(p: Dictionary) -> int:
	var sum := 0
	for r in p["troops"]:
		sum += (int(r["n"]) + int(r["w"])) * (2 if int(r["unit"]) == 2 else 1)
	return sum + int(p.get("mates_eat", 0))


## 玩家的部隊一天實際要吃幾份：後勤、生存技能會減少
static func need(w: WorldState) -> float:
	return eaters(w.player()) * WorldSkills.food_mult(w.player())


static func renown_men(w: WorldState) -> int:
	return int(w.eco["renown"]) / 100 * RENOWN_MEN


## 對方兵力是我方的 k 倍時，聲望乘多少
static func renown_mult(k: float) -> float:
	return 0.0 if k <= RENOWN_EASY else minf(k * k, RENOWN_BEST)


## 現在最多能帶幾人。人數已經超過時不會趕人，只是不能再徵
static func limit(w: WorldState) -> int:
	return LIMIT + WorldSkills.command_men() + renown_men(w)


static func heads(p: Dictionary) -> int:
	return WorldState.count(p, "n") + WorldState.count(p, "w")


static func food_days(w: WorldState) -> float:
	return float(w.eco["food"]) / maxf(need(w), 1.0)


static func food_price(s: Dictionary) -> float:
	return float(FOOD_PRICE[s["kind"]]) * (FOOD_SNOW if s["nation"] == "c" else 1.0)


# ---------------------------------------------------------------------------
# 時間
# ---------------------------------------------------------------------------
static func tick(w: WorldState) -> void:
	var hour := int(1.0 / WorldState.TICK)
	if w.ticks % hour == 0:
		trim(w.player())
		_eat(w)
		if w.ticks % (hour * 24) == 0:
			_pay(w)
	WorldBandits.tick(w)


## 玩家的部隊沒有固定編成：上限就是現有的人（所以據點不會免費補兵），走光的兵種拿掉
static func trim(p: Dictionary) -> void:
	for r in p["troops"]:
		var men := int(r["n"]) + int(r["w"])
		if r.has("xp") and men < int(r["cap"]):      # 少掉的人把自己那份經驗帶走
			r["xp"] = int(r["xp"]) * men / int(r["cap"])
		r["cap"] = men
	p["troops"] = p["troops"].filter(func(r): return r["cap"] > 0)


## 在己方據點裡吃城裡的，照市價付錢；在外面、或沒錢時吃自己帶的
static func _eat(w: WorldState) -> void:
	var e := w.eco
	var me := w.player()
	var eat := need(w) / 24.0
	if me["inside"] != "":
		var cost := float(e["tab"]) + eat * food_price(WorldDefs.settlement(me["inside"]))
		if int(e["gold"]) >= int(cost):
			e["gold"] -= int(cost)
			e["tab"] = snappedf(cost - int(cost), WorldState.GRAIN)
			e["hungry"] = 0
			return
	var left := snappedf(float(e["food"]) - eat, WorldState.GRAIN)
	e["food"] = maxf(left, 0.0)
	if left >= 0.0:
		e["hungry"] = 0
		return
	e["hungry"] += 1
	if int(e["hungry"]) == 1:
		_tell(w, "糧食吃完了，傷兵恢復變慢，超過一天會有人離開；到自己國家的村莊、據點可以買")
	elif int(e["hungry"]) % 24 == 1:
		var gone := _leave(me, int(e["hungry"]) / 24 - 1)
		if gone > 0:
			_tell(w, Lang.t("斷糧超過一天，{0} 人離開", [gone]))


static func hungry(w: WorldState) -> bool:
	return int(w.eco.get("hungry", 0)) > 0


## 玩家暫管的據點今天收多少
static func income(w: WorldState) -> int:
	var sum := 0
	for id in w.owners:
		if w.owners[id].get("by", "") == WorldDefs.PLAYER and WorldSiege.at(w, id).is_empty():
			sum += int(INCOME[_size_of(WorldDefs.settlement(id))])
	return sum


static func _pay(w: WorldState) -> void:
	var e := w.eco
	e["gold"] += income(w)
	var due := wages(w.player())
	if int(e["gold"]) >= due:
		e["gold"] -= due
		e["late"] = 0
		return
	var short := due - int(e["gold"])
	e["gold"] = 0
	var gone := _leave(w.player(), int(e["late"]))
	e["late"] += 1
	WorldCompanions.unpaid(w)
	_tell(w, Lang.t("軍餉少發 {0} 金，{1} 人離開", [short, gone]) if gone > 0 else Lang.t("軍餉少發 {0} 金", [short]))


## 有人離開：軍餉最高的先走（養不起貴的兵）。day = 第幾天（0 起算）。回傳走了幾人
static func _leave(p: Dictionary, day: int) -> int:
	var men := WorldState.count(p, "n")
	var go := clampi(ceili(men * minf(LEAVE * (day + 1), LEAVE_MAX)), 0, maxi(men - LOYAL, 0))
	var rows: Array = p["troops"].duplicate()
	rows.sort_custom(func(a, b): return wage(a["loadout"]) > wage(b["loadout"]))
	var left := go
	for r in rows:
		var k := mini(left, int(r["n"]))
		r["n"] -= k
		left -= k
	trim(p)
	return go


static func _tell(w: WorldState, text: String) -> void:
	w.events.append({"kind": "eco", "party": WorldDefs.PLAYER, "text": text})


# ---------------------------------------------------------------------------
# 徵兵、遣散、買糧
# ---------------------------------------------------------------------------
## 這國這條兵種線第 t 階徵得到的兵種 id；領主私兵、稀有兵種不賣
static func _picks(nation: String, line: String, t: int) -> Array:
	var fac := TroopTree.faction(nation)
	return fac["order"].filter(func(id):
		var d: Dictionary = fac["troops"][id]
		return d["line"] == line and int(d["tier"]) == t and not d.has("lord_only") and not d.get("rare", false))


## 這國最低階的騎兵：部隊裡沒有騎兵時，大地圖上的玩家借他的樣子
static func first_rider(nation: String) -> String:
	for t in range(1, HIRE.size() + 1):
		var ids := _picks(nation, "cavalry", t)
		if not ids.is_empty():
			return TroopTree.config_id(nation, ids[0])
	return ""


static func _size_of(s: Dictionary) -> String:
	return "capital" if s.get("capital", false) else s["kind"]


## 第幾批；每座據點換批的時間錯開
static func _batch(w: WorldState, s: Dictionary) -> int:
	return int(w.hours() / (RESTOCK_DAYS * 24.0) + float(absi(hash(s["id"])) % 100) / 100.0)


static func restock_hours(w: WorldState, s: Dictionary) -> float:
	var span := RESTOCK_DAYS * 24.0
	return (_batch(w, s) + 1 - float(absi(hash(s["id"])) % 100) / 100.0) * span - w.hours()


## 這一批有幾人
static func _slots(s: Dictionary, rng: RandomNumberGenerator) -> int:
	var r: Vector2i = SLOTS[_size_of(s)]
	return rng.randi_range(r.x, r.y)


## 這裡現在徵得到的人：[{"loadout", "left" 剩幾人, "price"}]，步弓騎、低階在前。兵種照據點原本的國家（占來的城是當地人）
static func offers(w: WorldState, s: Dictionary) -> Array:
	var rng := RandomNumberGenerator.new()
	var k := _batch(w, s)
	rng.seed = hash([s["id"], k])
	var n := {}
	for i in _slots(s, rng):
		var t := _draw(rng, TIERS[_size_of(s)]) + 1
		var line: String = LINE_SHARE.keys()[_draw(rng, LINE_SHARE.values())]
		var ids := _picks(s["nation"], line, t)
		if ids.is_empty():
			ids = _picks(s["nation"], "infantry", t)
		if ids.is_empty():
			continue
		var id := TroopTree.config_id(s["nation"], ids[rng.randi() % ids.size()])
		n[id] = int(n.get(id, 0)) + 1
	var took: Dictionary = w.eco["hired"].get(s["id"], {})
	var out: Array = []
	for id in n:
		var left: int = n[id] - (int(took.get(id, 0)) if int(took.get("k", -1)) == k else 0)
		out.append({"loadout": id, "left": left, "price": hire_price(id)})
	out.sort_custom(func(a, b): return _rank(a["loadout"]) < _rank(b["loadout"]))
	return out


static func _draw(rng: RandomNumberGenerator, share: Array) -> int:
	var x := rng.randf()
	for i in share.size():
		x -= float(share[i])
		if x < 0.0:
			return i
	return share.size() - 1


static func _rank(loadout: String) -> int:
	return int(UnitDefs.get_def(UnitDefs.index_of(loadout))["unit"]) * 10000 + tier(loadout) * 1000 + UnitDefs.index_of(loadout) % 1000


## 徵 n 個人；錢、名額、上限不夠就少徵。回傳實際徵了幾人
static func hire(w: WorldState, s: Dictionary, loadout: String, n: int) -> int:
	for o in offers(w, s):
		if o["loadout"] != loadout:
			continue
		n = mini(n, mini(o["left"], limit(w) - heads(w.player())))
		n = mini(n, int(w.eco["gold"]) / int(o["price"]))
		if n <= 0:
			return 0
		var k := _batch(w, s)
		var took: Dictionary = w.eco["hired"].get(s["id"], {})
		if int(took.get("k", -1)) != k:
			took = {"k": k}
		took[loadout] = int(took.get(loadout, 0)) + n
		w.eco["hired"][s["id"]] = took
		w.eco["gold"] -= n * int(o["price"])
		_add(w.player(), loadout, n)
		return n
	return 0


static func _add(p: Dictionary, loadout: String, n: int) -> void:
	for r in p["troops"]:
		if r["loadout"] == loadout:
			r["n"] += n
			r["cap"] += n
			return
	p["troops"].append({"loadout": loadout, "unit": int(UnitDefs.get_def(UnitDefs.index_of(loadout))["unit"]), "cap": n, "n": n, "w": 0})


## 遣散：先送走傷兵。沒有退錢
static func dismiss(w: WorldState, loadout: String, n: int) -> void:
	for r in w.player()["troops"]:
		if r["loadout"] == loadout:
			var hurt := mini(n, int(r["w"]))
			r["w"] -= hurt
			r["n"] -= mini(n - hurt, int(r["n"]))
	trim(w.player())


## 還能再帶幾份糧：載重看人數，不看後勤
static func food_room(w: WorldState) -> int:
	return maxi(int(eaters(w.player()) * CARRY_DAYS - float(w.eco["food"])), 0)


## 買幾份糧；錢或載重不夠就少買。回傳買了幾份
static func buy_food(w: WorldState, s: Dictionary, n: int) -> int:
	n = mini(n, mini(food_room(w), int(int(w.eco["gold"]) / food_price(s))))
	if n <= 0:
		return 0
	w.eco["gold"] -= mini(ceili(n * food_price(s)), int(w.eco["gold"]))
	w.eco["food"] = snappedf(float(w.eco["food"]) + n, WorldState.GRAIN)
	return n


# ---------------------------------------------------------------------------
# 戰後（WorldBattle）
# ---------------------------------------------------------------------------
## 打贏拿到什麼 {"gold" 攻下據點的獎金, "food", "items"}。要在傷亡寫回名冊之前算：照開戰時玩家佔我方兵力的比例分
static func spoils(b: WorldBattle, res: BattleResult) -> Dictionary:
	var mine := 0.0
	var all := 0.0
	for p in b.us:
		var s := WorldBattle.party_strength(p)
		all += s
		mine += s if p["id"] == WorldDefs.PLAYER else 0.0
	var share := mine / maxf(all, 0.001)
	var men := 0
	for e in res.sides[1]:
		men += int(e["start"])
	var gold: int = LOOT_TOWN[_size_of(WorldDefs.settlement(b.town))] if b.town != "" and not b.defend else 0
	var foe := 0.0
	for p in b.them:
		foe += WorldBattle.party_strength(p)
	var fame := foe / float(WorldDefs.TIER_WORTH[1]) * RENOWN_FOE
	if b.town != "" and not b.defend:
		fame += RENOWN_TOWN[_size_of(WorldDefs.settlement(b.town))]
	elif b.defend or b.them.any(func(p): return p.get("siege", "") != ""):
		fame += RENOWN_RELIEF
	fame *= renown_mult(foe / maxf(all, 0.001))
	return {"renown": roundi(fame * share), "gold": roundi(gold * share), "food": roundi(men * LOOT_FOOD * share), "items": WorldLoot.roll(res.sides[1], share, WorldLoot.BANDIT if WorldBandits.is_one(b.them[0]) else 1.0, b.setup.seed_value + 3)}


## 收下戰利品，回傳戰報那幾行
static func take_spoils(w: WorldState, got: Dictionary) -> Array[String]:
	trim(w.player())
	var food := mini(got["food"], food_room(w))
	w.eco["gold"] += int(got["gold"])
	w.eco["food"] = snappedf(float(w.eco["food"]) + food, WorldState.GRAIN)
	WorldLoot.add(w, got["items"])
	var out: Array[String] = [Lang.t("戰利品：{0} 份軍糧、{1}（在城裡約賣 {2} 金）", [food, WorldLoot.text(got["items"]), WorldLoot.worth(got["items"])]) if not got["items"].is_empty() \
		else Lang.t("戰利品：{0} 份軍糧", [food])]
	if int(got["gold"]) > 0:
		out.append(Lang.t("攻下據點分到 {0} 金", [got["gold"]]))
	w.eco["renown"] += int(got["renown"])
	if int(got["renown"]) > 0:
		out.append(Lang.t("聲望 +{0}（現在 {1}）", [got["renown"], w.eco["renown"]]))
	return out


## 自動結算也給全軍經驗池（跟親自打的同一條規則），不然統率升不上去。回傳戰報那一行，沒有就是空的
static func lead_xp(b: WorldBattle, res: BattleResult) -> String:
	if not GameConfig.growth_enabled:
		return ""
	var sum := 0.0
	for e in res.sides[1]:
		sum += int(e["dead"]) * CharacterStats.kill_xp(tier(e["loadout"]))
	var st: CharacterStats = GameConfig.char_stats["knight"]
	var xp := sum * CharacterStats.XP_POOL_SHARE / b.us.size()
	var up := st.gain_xp(xp)
	GameConfig.save_progress()
	return Lang.t("經驗 +{0}", [roundi(xp)]) + (Lang.t("，升到 {0} 級，技能點 +{1}", [st.level, up * CharacterStats.POINTS_PER_LEVEL]) if up > 0 else "")


## 被俘：錢被搜走一半，糧食與行李裡的裝備全沒了；身上穿的留著。回傳戰報那一行
static func captured(w: WorldState) -> String:
	var lost := int(int(w.eco["gold"]) * CAPTURED_LOSE)
	w.eco["gold"] -= lost
	w.eco["food"] = 0.0
	w.eco["goods"] = {}
	return Lang.t("被搜走 {0} 金，糧食和行李裡的裝備全部丟了", [lost])
