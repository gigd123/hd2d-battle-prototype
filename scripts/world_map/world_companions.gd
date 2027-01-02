class_name WorldCompanions
extends RefCounted
## 夥伴（2026-12-28，只有五國地圖）：有名字、可以加入玩家隊伍的人。Leo 定的規則：分新人、老手、名將三種；隊伍不設人數上限；
## 成長跟玩家同一套（每級 1 點，人物技能與隊伍技能共用）；戰後經驗另外給、不扣玩家的，自己殺敵也算；不會死，只會重傷。
## 其餘數值都在最上面，全部暫定。視窗在 WorldCompanionsUi，戰場上的紀錄在 BattleCompanions，單挑在 WorldDuel。
##
## 資料在 WorldState.mates：
##   on     在隊裡的 {id: {"st": CharacterStats, "hurt": 還要養幾小時傷（0 = 健康）, "wear": {部位: 玩家給的盔甲（WorldLoot 的 id）}}}
##   off    離隊的人的 {id: CharacterStats}：等級留著，之後可以再招回來
##   roles  {職位: "" 自動排｜"me" 玩家自己｜夥伴 id}
##   feat   玩家一場仗最多親手打倒幾人　　retry  {id: 到第幾個 tick 才能再單挑}　　won  單挑贏過的 id
##
## 裝備跟等級換（stages）；玩家可以從行李拿盔甲給夥伴穿（wear_item），那個部位就照給的算，減傷與外觀都跟著變（WearSet），武器照舊。
## 沒給過東西的人外觀照原本的兵種。離隊時還給玩家。
##
## 戰場上每位夥伴是一個士兵，配置 "cp:<id>" 由 arm() 現做（借一個兵種的裝備與外型，能力用自己的），接在 UnitDefs 最後面。

# --- 錢 ---
const PRICE := {"novice": Vector2i(80, 25), "veteran": Vector2i(300, 50)}      # 底、每級；名將不收錢，看條件
const WAGE := Vector2i(2, 1)               # 日薪：底、每級
const UNPAID_DAYS := 3                     # 連續幾天軍餉發不齊開始有人走，之後每天走一位，薪水最高的先
# --- 傷 ---
const HURT_DAYS := 5.0                     # 重傷養幾天；醫術照樣加快
# --- 在哪裡 ---
const STAY_DAYS := 6.5                     # 新人、老手每幾天換一座城
const NEAR_HOME := 0.65                    # 有幾成機會在玩家自己國家的城
const RETRY_DAYS := 2.0                    # 單挑輸了幾天後才能再試

const GRADES := {"novice": "新人", "veteran": "老手", "famous": "名將"}
## 職位 → 用哪個隊伍技能。統率、行軍固定看玩家
const ROLES := {"scouting": "斥侯", "medicine": "軍醫", "supply": "軍需官", "engineering": "工程師"}

## 名單。skills 已經花掉的點（其餘留給玩家）；stages 幾級起換哪個兵種的裝備 [等級, "國家:兵種", 盔甲（不寫就照兵種）]；lord = 用 LordDefs 那一位的外型與武器。
## hp 剛加入時（體魄是 skills 寫的那幾點）的血量，要個別調整就直接改；之後體魄每加 1 點照比例多 4%（CharacterStats.HP_PER）。
##   Leo 2026-12-31：同體魄士兵（100 × 體魄）的倍數，名將 1.5、老手 1.25、新人 1
## need 名將的條件：renown 聲望、level 玩家等級、duel 單挑贏過、feat 一場仗親手打倒幾人、riders 部隊裡有幾名騎兵。
## 人物背景要保密的不寫在這裡：放在劇情設定檔（WorldBonds.story 的 "companions"），沒有那個檔就用這裡的一般說法
const ROSTER := [
	{"id": "a_colette", "name": "柯蕾特", "nation": "a", "grade": "novice", "woman": true, "level": 1, "hp": 100, "skills": {}, "prof": {"bow": 15},
		"stages": [[1, "a:a_militia_archer"], [6, "a:a_archer"], [13, "a:a_archer", TroopTree.A_ARCHER3]],
		"story": "瓦爾德馬克護林人的女兒，從小替家裡趕野豬，箭射得比哥哥們都準，卻沒上過戰場。",
		"join": "「林子裡的野豬我早就射膩了。帶我去看看外面的世界，酬勞少一點沒關係。」"},
	{"id": "a_barnaby", "name": "巴納比", "nation": "a", "grade": "veteran", "level": 12, "hp": 130, "skills": {"engineering": 6, "physique": 1, "power": 1}, "prof": {"one_hand": 60},
		"stages": [[1, "a:a_swordsman"], [15, "a:a_heavy_inf"]],
		"story": "蓋了二十年城牆的木匠頭，後來發現拆牆的工錢更高。哪根梁撐得住、哪根撐不住，敲兩下就知道。",
		"join": "「城牆我蓋過也拆過。你要圍城，就別讓外行人搭梯子。」"},
	{"id": "b_ahe", "name": "程阿禾", "nation": "b", "grade": "novice", "level": 4, "hp": 100, "skills": {"medicine": 2}, "prof": {"one_hand": 10, "polearm": 10},
		"stages": [[1, "b:b_levy"], [6, "b:b_dao_shield"], [13, "b:b_heavy_dao"], [18, "b:b_elite_dao"]],
		"story": "承胤藥鋪的學徒，跟著商隊走到半路，商隊散了，只剩一箱藥材和半本抄來的藥方。",
		"join": "「我會認藥、會包傷口，打架還在學。給我一口飯吃就好。」"},
	{"id": "b_pengjichu", "name": "彭季楚", "nation": "b", "grade": "veteran", "level": 12, "hp": 135, "lord": "b_pengjichu",
		"skills": {"physique": 2, "power": 3, "riding": 3}, "prof": {"polearm": 75, "two_hand": 65},
		"stages": [[1, "b:b_elite_cav"]],
		"story": "承胤富裕人家的么子，家業有兄姊操持，便自己提著一把戟出來掙錢。為人敦厚，有話直說，就是見了錢眼睛會亮，專挑盜賊的窩下手。",
		"join": "「盜賊搶來的錢，我再搶回來，睡得很安穩。酬勞先講清楚，要衝鋒的時候我走第一個。」"},
	{"id": "b_qi", "name": "祁照野", "nation": "b", "grade": "famous", "level": 20, "hp": 174,
		"skills": {"physique": 4, "power": 5, "riding": 4, "shield": 2, "horse_archery": 3}, "prof": {"polearm": 120, "one_hand": 110, "bow": 100},
		"stages": [[1, "b:b_hongyi_rider"]], "need": {"renown": 500, "level": 10, "duel": true},
		"story": "承胤帝國的前騎兵軍官，離開軍中以後輾轉到了這裡，不提自己的過去。",
		"join": "「願賭服輸。從今天起，我的馬跟著你的旗走。」"},
	{"id": "f_darovik", "name": "達羅維克", "nation": "f", "grade": "famous", "level": 20, "hp": 180,
		"skills": {"physique": 5, "power": 5, "riding": 6, "shield": 2}, "prof": {"polearm": 125, "one_hand": 115},
		"stages": [[1, "f:f_iron_horn"]], "need": {"renown": 600, "level": 12, "riders": 20},
		"story": "長城外鐵角部的貴族，戴著有角的鐵盔，牽著一匹披甲的馬，獨自來到五國境內。旅店裡的人都不敢坐同一張桌子。",
		"join": "「你的騎兵騎得不錯，還不夠好。我來教他們怎麼把一面牆撞開。」"},
	{"id": "c_nisha", "name": "尼莎", "nation": "c", "grade": "novice", "woman": true, "level": 6, "hp": 100, "skills": {"scouting": 2, "riding": 1}, "prof": {"bow": 25, "one_hand": 10},
		"stages": [[1, "c:c_reindeer_scout"], [12, "c:c_snow_deer"]],
		"story": "伊斯卡爾的牧鹿人，為了找走失的鹿群越走越南，乾脆一路走到了雪化掉的地方。",
		"join": "「我的鹿跑得比你們的馬久。你要知道前面有誰，問我就對了。」"},
	{"id": "c_talvi", "name": "塔爾維", "nation": "c", "grade": "veteran", "level": 13, "hp": 125, "skills": {"scouting": 4, "archery": 4, "run": 1}, "prof": {"bow": 75, "one_hand": 30},
		"stages": [[1, "c:c_strongbow"], [16, "c:c_royal_bow"]],
		"story": "在雪線上追了半輩子獵物的老獵人，看腳印就說得出幾個人、幾匹馬、走了多久。",
		"join": "「人比狼好追，人走路不看後面。酬勞照規矩給，我就替你看路。」"},
	{"id": "d_solveig", "name": "索薇格", "nation": "d", "grade": "veteran", "woman": true, "level": 14, "hp": 140, "skills": {"shield": 4, "physique": 3, "power": 3}, "prof": {"one_hand": 80},
		"stages": [[1, "d:d_shieldmaiden"]],
		"story": "斯卡德海姆的盾女，家裡的長屋分給了弟妹，自己帶著一面盾出來找仗打。",
		"join": "「你站前面，我就站你旁邊。你站後面，我就另外找人。」"},
	{"id": "d_eskil", "name": "艾斯基爾", "nation": "d", "grade": "famous", "level": 20, "hp": 186, "lord": "d_eskil",
		"skills": {"physique": 6, "power": 6, "throwing": 3, "run": 4}, "prof": {"two_hand": 120, "one_hand": 90},
		"stages": [[1, "d:d_elite_berserker"]], "need": {"renown": 400, "feat": 12},
		"story": "斯卡德海姆的老雅爾，把領地交給了後輩，自己扛著斧頭離開，說是要找一場值得講給酒館聽的仗。",
		"join": "「聽說有人一個下午放倒了一打人，原來就是你。算我一份！」"},
	{"id": "e_hannes", "name": "漢內斯", "nation": "e", "grade": "novice", "level": 3, "hp": 100, "skills": {"supply": 1}, "prof": {"one_hand": 5},
		"stages": [[1, "e:e_levy"], [6, "e:e_infantry"], [13, "e:e_heavy_inf"], [18, "e:e_royal_guard"]],
		"story": "艾森哈特礦場的帳房，因為把少掉的鋼料照實寫進帳本，丟了差事。",
		"join": "「糧食、鹽、鞋子，我都算得清楚。你們最好有人算得清楚。」"},
	{"id": "e_dietmar", "name": "狄特瑪", "nation": "e", "grade": "veteran", "level": 11, "hp": 135, "skills": {"medicine": 5, "physique": 2}, "prof": {"crossbow": 65, "one_hand": 30},
		"stages": [[1, "e:e_elite_xbow"], [14, "e:e_heavy_xbow"], [19, "e:e_royal_xbow"]],
		"story": "在艾森哈特軍中縫了十五年傷口的軍醫，退伍後發現平民嫌自己手太重。",
		"join": "「我的手重，但我縫過的人多半還站著。帶夠烈酒，不是給我喝的。」"},
]

static var _helpers := {}                  # 職位 → 擔任的夥伴的技能點數（WorldSkills 讀這個）；沒有人擔任的不在裡面
static var _want: Array = []               # 現在能上場的：[{"id", "hp", "stats", "stage"}]
static var _guest: Array = []              # 單挑的對手
static var _armed := ""                    # UnitDefs 現在接著的是哪一份


static func on() -> bool:
	return WorldEco.on()


static func def(id: String) -> Dictionary:
	for d in ROSTER:
		if d["id"] == id:
			return d
	return {}


## "cp:<id>"、"cp:<id>@dis"（落馬）→ id；不是夥伴 = ""
static func id_of(loadout: String) -> String:
	return loadout.substr(3).get_slice("@", 0) if loadout.begins_with("cp:") else ""


# ---------------------------------------------------------------------------
# 資料
# ---------------------------------------------------------------------------
static func fresh() -> Dictionary:
	var roles := {}
	for r in ROLES:
		roles[r] = ""
	return {"on": {}, "off": {}, "roles": roles, "feat": 0, "retry": {}, "won": []}


static func write(m: Dictionary) -> Dictionary:
	var out := m.duplicate(true)
	for id in m["on"]:
		out["on"][id] = {"st": m["on"][id]["st"].to_dict(), "hurt": m["on"][id]["hurt"], "wear": m["on"][id]["wear"].duplicate()}
	for id in m["off"]:
		out["off"][id] = m["off"][id].to_dict()
	return out


static func read(d: Dictionary) -> Dictionary:
	var out := fresh()
	for id in d.get("on", {}):
		if not def(id).is_empty():
			out["on"][id] = {"st": _load(d["on"][id]["st"]), "hurt": snappedf(d["on"][id]["hurt"], WorldState.GRAIN), "wear": {}}
			var gave: Dictionary = d["on"][id].get("wear", {})
			for part in UnitDefs.ARMOR_PARTS:      # 已經從遊戲拿掉的東西不要
				var item := WorldLoot.current_id(str(gave.get(part, "")))
				if WorldGear._known(item) and WorldGear.slot(item) == part:
					out["on"][id]["wear"][part] = item
	for id in d.get("off", {}):
		if not def(id).is_empty():
			out["off"][id] = _load(d["off"][id])
	for r in ROLES:
		var who := str(d.get("roles", {}).get(r, ""))
		out["roles"][r] = who if who in ["", "me"] or out["on"].has(who) else ""
	out["feat"] = int(d.get("feat", 0))
	for id in d.get("retry", {}):
		out["retry"][id] = int(d["retry"][id])
	out["won"] = d.get("won", []).duplicate()
	return out


static func _load(d: Dictionary) -> CharacterStats:
	var st := CharacterStats.new()
	st.load_dict(d)
	return st


## 這位現在的能力：在隊裡的、離隊時的、還沒加入過的
static func stats(w: WorldState, id: String) -> CharacterStats:
	if w.mates["on"].has(id):
		return w.mates["on"][id]["st"]
	if w.mates["off"].has(id):
		return w.mates["off"][id]
	var d := def(id)
	var st := CharacterStats.from_profile("")
	st.level = d["level"]
	for k in d["skills"]:
		st.set_skill(k, d["skills"][k])
	for k in d["prof"]:
		st.set_prof(k, d["prof"][k])
	st.points = st.earned_points() - st.total_points()
	return st


static func ids(w: WorldState) -> Array:
	return w.mates["on"].keys()


static func hurt(w: WorldState, id: String) -> bool:
	return w.mates["on"].has(id) and float(w.mates["on"][id]["hurt"]) > 0.0


static func hurt_days(w: WorldState, id: String) -> int:
	return ceili(float(w.mates["on"][id]["hurt"]) / WorldSkills.heal_mult() / 24.0)


## 隊伍、職位、等級有變就呼叫：重算薪水、吃的糧、職位加成、誰能上場。戰鬥還開著時也可以呼叫（不動 UnitDefs）
static func sync(w: WorldState) -> void:
	_guest = []
	_want = []
	_helpers = {}
	var me := w.player()
	me.erase("mates_pay")
	me.erase("mates_eat")
	if not on():
		return
	var pay := 0
	var eat := 0
	for id in ids(w):
		var st := stats(w, id)
		pay += wage(st)
		eat += 2 if _line(id, st) == "cavalry" else 1
		if not hurt(w, id):
			_want.append(_entry(id, st, 1.0, worn(w, id)))
	if pay > 0:
		me["mates_pay"] = pay
		me["mates_eat"] = eat
	var who := assigned(w)
	for r in who:
		if who[r] != "":
			_helpers[r] = stats(w, who[r]).skill(r)
	WorldSiege.hurry(w)                        # 正在圍城時工程師換人，馬上算進去
	BattlePreload.player_changed()


# ---------------------------------------------------------------------------
# 錢、職位
# ---------------------------------------------------------------------------
static func price(w: WorldState, id: String) -> int:
	var p: Vector2i = PRICE.get(def(id)["grade"], Vector2i.ZERO)
	return p.x + p.y * stats(w, id).level


static func wage(st: CharacterStats) -> int:
	return WAGE.x + WAGE.y * st.level


## 擔任這個職位的夥伴有幾點；沒有人擔任 = -1（用玩家自己的）
static func helper(skill: String) -> int:
	return int(_helpers.get(skill, -1)) if on() else -1


## 每個職位現在是誰："" = 玩家自己。一人一職；指定的先排，其餘自動給加最多的人（要比玩家自己高）。養傷的不算
static func assigned(w: WorldState) -> Dictionary:
	var out := {}
	var busy := []
	for r in ROLES:
		var who: String = w.mates["roles"][r]
		if who != "" and who != "me":
			busy.append(who)
			out[r] = "" if hurt(w, who) else who
		elif who == "me":
			out[r] = ""
	var mine: CharacterStats = GameConfig.char_stats["knight"]
	var gain: Array = []
	for r in ROLES:
		if out.has(r):
			continue
		for id in ids(w):
			var g := stats(w, id).skill(r) - mine.skill(r)
			if g > 0 and not hurt(w, id) and not id in busy:
				gain.append([-g, r, id])
	gain.sort()
	for e in gain:
		if not out.has(e[1]) and not e[2] in busy:
			out[e[1]] = e[2]
			busy.append(e[2])
	for r in ROLES:
		if not out.has(r):
			out[r] = ""
	return out


## 指定職位：who = "" 自動、"me" 玩家自己、夥伴 id。原本擔任別職的人換過來
static func assign(w: WorldState, role: String, who: String) -> void:
	for r in ROLES:
		if who not in ["", "me"] and w.mates["roles"][r] == who:
			w.mates["roles"][r] = ""
	w.mates["roles"][role] = who
	sync(w)


static func spend(w: WorldState, id: String, skill: String) -> bool:
	if not stats(w, id).spend_point(skill):
		return false
	sync(w)
	return true


# ---------------------------------------------------------------------------
# 找人、加入、離開
# ---------------------------------------------------------------------------
static func _cities(w: WorldState, mine: bool) -> Array:
	return WorldDefs.settlements.filter(func(s): return s["kind"] == "city" and (WorldSiege.nation(w, s) == w.player()["nation"]) == mine)


## 還沒加入的人現在在哪座城的旅店。名將待在同一座；其他人每 STAY_DAYS 換一座。算出來的，不用存
static func where(w: WorldState, id: String) -> String:
	var own := _cities(w, true)
	var far := _cities(w, false)
	var rng := RandomNumberGenerator.new()
	if def(id)["grade"] == "famous":
		rng.seed = hash([id, "home"])
	else:
		rng.seed = hash([id, int(w.hours() / (STAY_DAYS * 24.0) + float(absi(hash(id)) % 100) / 100.0)])
	var home: bool = rng.randf() < NEAR_HOME or def(id)["grade"] == "famous"
	var list := own if (home and not own.is_empty()) or far.is_empty() else far
	return list[rng.randi() % list.size()]["id"]


## 在這座城旅店裡的人
static func here(w: WorldState, town: String) -> Array:
	return loose(w).filter(func(id): return where(w, id) == town) if on() else []


static func loose(w: WorldState) -> Array:
	return ROSTER.map(func(d): return d["id"]).filter(func(id): return not w.mates["on"].has(id))


## 名將的條件 [{"text", "ok", "duel"}]。以前加入過的不用再證明一次
static func needs(w: WorldState, id: String) -> Array:
	var n: Dictionary = def(id).get("need", {})
	if n.is_empty() or w.mates["off"].has(id):
		return []
	var out: Array = []
	if n.has("renown"):
		out.append({"text": Lang.t("聲望 {0}（現在 {1}）", [n["renown"], w.eco["renown"]]), "ok": int(w.eco["renown"]) >= int(n["renown"])})
	if n.has("level"):
		var lv: int = GameConfig.char_stats["knight"].level
		out.append({"text": Lang.t("你的等級 {0}（現在 {1}）", [n["level"], lv]), "ok": lv >= int(n["level"])})
	if n.has("riders"):
		var have := riders(w)
		out.append({"text": Lang.t("部隊裡有 {0} 名騎兵（現在 {1}）", [n["riders"], have]), "ok": have >= int(n["riders"])})
	if n.has("feat"):
		out.append({"text": Lang.t("在一場仗裡親手打倒 {0} 人（目前最多 {1} 人）", [n["feat"], w.mates["feat"]]), "ok": int(w.mates["feat"]) >= int(n["feat"])})
	if n.has("duel"):
		out.append({"text": "在單挑中打贏對方", "ok": id in w.mates["won"], "duel": true})
	return out


## 玩家部隊裡能打的騎兵有幾名
static func riders(w: WorldState) -> int:
	var n := 0
	for r in w.player()["troops"]:
		n += int(r["n"]) if int(r["unit"]) == BattleManager.UnitType.CAVALRY else 0
	return n


## 可不可以單挑："" = 可以，不然是原因
static func duel_wait(w: WorldState, id: String) -> String:
	if needs(w, id).any(func(e): return not e["ok"] and not e.has("duel")):
		return "「你還沒有跟我交手的分量。」"
	if w.player()["fight"] != "" or w.ticks < int(w.mates["retry"].get(id, 0)):
		return Lang.t("「先把傷養好，{0} 天後再來。」", [ceili((int(w.mates["retry"].get(id, 0)) - w.ticks) * WorldState.TICK / 24.0)])
	return ""


## 招募。錢不夠、條件不到回傳 false
static func hire(w: WorldState, id: String) -> bool:
	var cost := price(w, id)
	if w.mates["on"].has(id) or int(w.eco["gold"]) < cost or needs(w, id).any(func(e): return not e["ok"]):
		return false
	w.eco["gold"] = int(w.eco["gold"]) - cost
	w.mates["on"][id] = {"st": stats(w, id), "hurt": 0.0, "wear": {}}
	w.mates["off"].erase(id)
	sync(w)
	return true


## 離隊：能力留著，回去各地旅店，之後可以再招；玩家給的盔甲放回行李
static func leave(w: WorldState, id: String) -> void:
	for part in worn(w, id):
		WorldLoot.add(w, {worn(w, id)[part]: 1})
	w.mates["off"][id] = stats(w, id)
	w.mates["on"].erase(id)
	for r in ROLES:
		if w.mates["roles"][r] == id:
			w.mates["roles"][r] = ""
	sync(w)


## 軍餉發不齊的那一天呼叫（WorldEco._pay）：連續 UNPAID_DAYS 天起，每天走一位薪水最高的
static func unpaid(w: WorldState) -> void:
	if int(w.eco["late"]) < UNPAID_DAYS or w.mates["on"].is_empty():
		return
	var list := ids(w)
	list.sort_custom(func(a, b): return wage(stats(w, a)) > wage(stats(w, b)))
	leave(w, list[0])
	WorldEco._tell(w, Lang.t("連續 {0} 天領不到薪水，{1}離隊了；之後還能在旅店找回來", [w.eco["late"], def(list[0])["name"]]))


static func tick(w: WorldState) -> void:
	if w.mates["on"].is_empty() or w.ticks % int(1.0 / WorldState.TICK) != 0:
		return
	var healed := []
	for id in ids(w):
		if hurt(w, id):
			w.mates["on"][id]["hurt"] = snappedf(maxf(float(w.mates["on"][id]["hurt"]) - WorldSkills.heal_mult(), 0.0), WorldState.GRAIN)
			if not hurt(w, id):
				healed.append(id)
	if not healed.is_empty():
		sync(w)
		for id in healed:
			WorldEco._tell(w, Lang.t("{0}的傷養好了，可以再上場", [def(id)["name"]]))


## 人物背景、加入時說的話：劇情設定檔有寫就用那邊的
static func words(id: String, key: String) -> String:
	return str(WorldBonds.story().get("companions", {}).get(id, {}).get(key, def(id)[key]))


# ---------------------------------------------------------------------------
# 換盔甲
# ---------------------------------------------------------------------------
## 玩家給這位穿的 {部位: 物品 id}；沒有的部位穿自己的
static func worn(w: WorldState, id: String) -> Dictionary:
	return w.mates["on"][id]["wear"] if w.mates["on"].has(id) else {}


## 從行李拿一件盔甲給這位穿上，原本給的那一件放回行李
static func wear_item(w: WorldState, id: String, item: String) -> bool:
	if not item.begins_with("armor:") or int(w.eco["goods"].get(item, 0)) <= 0 or not w.mates["on"].has(id):
		return false
	var part := WorldGear.slot(item)
	var old := str(worn(w, id).get(part, ""))
	if old == item:
		return false
	WorldLoot.take(w, item, 1)
	worn(w, id)[part] = item
	if old != "":
		WorldLoot.add(w, {old: 1})
	sync(w)
	return true


## 拿回來，那個部位換回自己的
static func unwear(w: WorldState, id: String, part: String) -> void:
	if worn(w, id).has(part):
		WorldLoot.add(w, {worn(w, id)[part]: 1})
		worn(w, id).erase(part)
		sync(w)


## 四部位盔甲（UnitDefs.ARMORS 的 id）：自己的，加上玩家給的
static func armor(t: Dictionary, wear: Dictionary) -> Dictionary:
	var out: Dictionary = (t["armor"] as Dictionary).duplicate()
	if not wear.is_empty():
		out.erase("total")
	for part in wear:
		out[part] = (wear[part] as String).get_slice(":", 1)
	return out


## 現在總共減傷幾成。有些兵種的減傷是直接寫的（kit 的 over），換掉幾件就加減幾件的差
static func reduce(t: Dictionary, wear: Dictionary) -> float:
	var own := UnitDefs.armor_reduce(t["armor"], UnitDefs.ARMOR_CAP_HERO)
	var kit = t.get("kit", {})
	if kit is Dictionary and kit.get("over", {}).has("armor_reduce"):
		return clampf(float(kit["over"]["armor_reduce"]) + UnitDefs.armor_reduce(armor(t, wear), UnitDefs.ARMOR_CAP_HERO) - own, 0.0, UnitDefs.ARMOR_CAP_HERO)
	return UnitDefs.armor_reduce(armor(t, wear), UnitDefs.ARMOR_CAP_HERO)


## 有給盔甲時畫成哪一套圖（WearSet 的名字）；base = 原本的外型。頭、身體都沒換就照原本的
static func outfit(id: String, t: Dictionary, wear: Dictionary, base: String, bare := false) -> String:
	if not (wear.has("body") or wear.has("head")):
		return "look_" + base
	var home: String = def(id)["nation"]
	var art := BakedSpriteSet.get_set(WearSet.ART, true)
	var fam := art != null and art.has_layer("body_own_" + id)          # 名將、彭季楚自己的盔甲有專屬的圖
	var hat := art != null and art.has_layer("helm_own_" + id)
	var own := {}
	for part in ["head", "body"]:
		own[part] = str(wear.get(part, WorldLoot.armor_id(t["armor"][part], home, base) if t["armor"][part] != "none" else ""))
	if fam and not hat and not wear.has("head"):          # 彭季楚本來就不戴頭盔
		own["head"] = ""
	var from: String = WearSet.WEAPONS_FROM.get(base, base) if wear.has("body") or not fam else base
	return WearSet.name_of(id, own["body"], own["head"], home, "look_" + from, bare,
		t["line"] == "archer" or "bow" in str(t.get("kit", {}).get("weapon", "")), fam and not wear.has("body"), hat and not wear.has("head"))


# ---------------------------------------------------------------------------
# 戰場上的配置
# ---------------------------------------------------------------------------
## 現在這個等級穿哪一套
static func stage(id: String, st: CharacterStats) -> Array:
	var out: Array = def(id)["stages"][0]
	for s in def(id)["stages"]:
		if st.level >= int(s[0]):
			out = s
	return out


## 這一套當成一個兵種的資料：借用的兵種複製一份，只留第一組裝備
static func troop(id: String, st: CharacterStats) -> Dictionary:
	var s := stage(id, st)
	var fac := TroopTree.faction((s[1] as String).get_slice(":", 0))
	var t: Dictionary
	if def(id).has("lord"):
		t = LordDefs.troop_of(fac, LordDefs.by_id(def(id)["lord"]))
	else:
		t = (fac["troops"][(s[1] as String).get_slice(":", 1)] as Dictionary).duplicate(true)
		if t.has("mix"):
			t["kit"] = t["mix"][0]
	t.erase("mix")
	if s.size() > 2:
		t["armor"] = s[2]
	return t


static func _line(id: String, st: CharacterStats) -> String:
	return troop(id, st)["line"]


## 站在旅店裡的樣子（TownFolk 的 kind）：新人穿便服，其他人穿自己的裝備
static func look(w: WorldState, id: String) -> String:
	var d := def(id)
	if worn(w, id).has("body") or worn(w, id).has("head"):
		var t := troop(id, stats(w, id))
		return "as:" + outfit(id, t, worn(w, id), str(t["look"]), true)
	if d.has("lord"):
		return "lord:" + d["lord"]
	if d["grade"] == "novice":
		return "as:look_p_%s_%s" % [d["nation"], "woman" if d.get("woman", false) else "man"]
	return "as:look_" + str(troop(id, stats(w, id))["look"])


## 這位現在的血量：名單上的 hp，體魄比名單上多的部分照比例加
static func hp_of(id: String, st: CharacterStats) -> float:
	var d := def(id)
	return float(d["hp"]) * st.hp_mult() / (1.0 + CharacterStats.HP_PER * int(d["skills"].get("physique", 0)))


static func _entry(id: String, st: CharacterStats, tough := 1.0, wear := {}) -> Dictionary:
	var s := st.to_dict()
	return {"id": id, "hp": hp_of(id, st) * tough, "stage": stage(id, st)[0], "skills": s["skills"], "prof": s["prof"], "line": _line(id, st), "wear": wear.duplicate()}


## 把能上場的夥伴（與單挑對手）接到 UnitDefs 後面。沒變就不動。只在大地圖上、開戰前呼叫：戰鬥進行中換掉，士兵的配置編號會亂
static func arm() -> void:
	var list := _want + _guest
	var key := str(list)
	if key == _armed:
		return
	BattlePreload.settle()                     # 背景在讀的圖用的是舊編號
	var by_id := {}
	for c in UnitDefs.ALL:
		by_id[c["id"]] = c
	var out: Array = []
	for e in list:
		var cs := CharacterStats.from_profile("")
		cs.load_dict({"level": 99, "skills": e["skills"], "prof": e["prof"]})
		cs.level = int(e["stage"])
		var t := troop(e["id"], cs)
		var fac := TroopTree.faction(def(e["id"])["nation"])
		var wear: Dictionary = e["wear"]
		var from := out.size()
		var own := t.duplicate()
		if not wear.is_empty():
			if t.get("kit") is Dictionary and t["kit"].get("over", {}).has("armor_reduce"):
				t["kit"] = t["kit"].duplicate(true)
				t["kit"]["over"]["armor_reduce"] = reduce(own, wear)
			t["armor"] = armor(own, wear)
		var skills := {}
		for d in CharacterStats.SKILLS:
			if cs.skill(d["id"]) > 0:
				skills[d["id"]] = cs.skill(d["id"])
		var main := TroopTree.make_config(fac, t, "cp:" + e["id"], {"prof": e["prof"], "hp_mult": float(e["hp"]) / TroopDefs.BASE_HP, "skills": skills, "cs": cs}, by_id, out)
		for c in out.slice(from):                  # 落馬、盾破、換武器之後也是同一身
			if not wear.is_empty() and str(c.get("look", "")) != "":
				c["look"] = outfit(e["id"], own, wear, c["look"]).trim_prefix("look_")
		main["name"] = def(e["id"])["name"]
		main["named"] = true
		main["tier"] = int(t["tier"])
	UnitDefs.set_extra(out)
	_armed = key


static func _row(e: Dictionary) -> Dictionary:
	return {"unit": int(TroopTree.LINES[e["line"]]), "loadout": "cp:" + e["id"], "count": 1}


## 這一場上場的夥伴，接在玩家那邊的編成最後面
static func rows() -> Array:
	arm()
	return _want.map(_row)


## 單挑的對手
static func guest_row(w: WorldState, id: String, tough: float) -> Dictionary:
	sync(w)
	_guest = [_entry(id, stats(w, id), tough)]
	arm()
	return _row(_guest[0])


# ---------------------------------------------------------------------------
# 戰後（WorldBattle）
# ---------------------------------------------------------------------------
## 經驗、重傷。回傳戰報那幾行（重傷另外在 hurt_line）。自己殺敵的經驗在戰場上已經加了（BattleCompanions）
static func after_battle(b: WorldBattle, res: BattleResult) -> Array[String]:
	var w := b.world
	var out: Array[String] = []
	w.mates["feat"] = maxi(int(w.mates["feat"]), res.player_kills)
	var pool := 0.0
	for e in res.sides[1]:
		pool += int(e["dead"]) * CharacterStats.kill_xp(WorldEco.tier(e["loadout"]))
	pool *= CharacterStats.XP_POOL_SHARE / (b.us.size() if b.auto else 1)
	var dead := {}
	for e in res.sides[0]:
		if id_of(e["loadout"]) != "":
			dead[id_of(e["loadout"])] = int(e["dead"])
	var rng := RandomNumberGenerator.new()
	rng.seed = b.setup.seed_value + 4
	var risk := float(res.total(0, "dead")) / maxf(res.total(0, "start"), 1.0)
	var got: Array[String] = []
	for id in ids(w):
		if hurt(w, id) or not (b.auto or dead.has(id)):
			continue
		var st := stats(w, id)
		if b.auto:
			st.begin_battle()
			dead[id] = int(rng.randf() < risk)      # 自動結算：我方倒下幾成，夥伴就有幾成機會重傷
		if GameConfig.growth_enabled:
			st.gain_pool(pool)
			st.end_battle(b.won())
			var up := st.level - int(st.battle["level"])
			got.append(Lang.t("{0} +{1}", [def(id)["name"], roundi(float(st.battle["xp"]))]) + (Lang.t("（升到 {0} 級）", [st.level]) if up > 0 else ""))
		if int(dead[id]) > 0:
			w.mates["on"][id]["hurt"] = HURT_DAYS * 24.0
	sync(w)
	if not got.is_empty():
		out.append(Lang.t("夥伴經驗：{0}", [Lang.list(got)]))
	return out


## 戰報最後：誰在養傷、還要幾天。打輸休養的那幾天已經算進去了
static func hurt_line(w: WorldState) -> String:
	var list := ids(w).filter(func(id): return hurt(w, id)).map(func(id): return Lang.t("{0}（約 {1} 天）", [def(id)["name"], hurt_days(w, id)]))
	return Lang.t("夥伴養傷：{0}", [Lang.list(list)]) if not list.is_empty() else ""
