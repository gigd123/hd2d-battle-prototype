class_name TroopTree
extends RefCounted
## 兵種升級樹（提案 Phase 6 骨架，2026-12-10）。國家、文化還沒定，所以這裡是「通用樹」：
## 步兵、弓兵、騎兵三條線，每條 3 階，可以分支。之後每個國家只要一個資料檔（scripts/battle/factions/）
## 覆寫這棵樹：改名字、換裝備、刪分支、加自己的特色兵，不用改程式。
##
## 一般士兵不用人物技能點數，能力跟著「階級」走（TIER_RULES）：
##   prof     熟練度（五類都給同一個值，0～100）：只加快出手（跟玩家同一條公式 CharacterStats.prof_time_mult）
##   physique 體魄點數：生命 × CharacterStats 的體魄倍率（每點 +4%，跟玩家同一條公式）
## 裝備（武器、盾、四部位盔甲、馬）由每個兵種自己寫；武器與盾直接拿 UnitDefs 現有的武器配置當底。
##
## 第 1 階 = 現在的士兵，數值完全不變：熟練度 0、沒穿盔甲、體魄 0、用各兵種原本的預設配置
## （步兵長槍＋盾、弓兵弓、騎兵騎槍＋盾）。原本選單裡的配置（劍＋盾、大劍、雙手斧…）也都等於第 1 階。
## 第 2、3 階的盔甲、熟練度、體魄是「示意的第一版數值」，還沒試玩過。
##
## 每個兵種（TREE 的一筆）的欄位：
##   id        唯一代號（國家檔用它覆寫）
##   name      顯示名稱
##   line      哪一條線："infantry" 步兵｜"archer" 弓兵｜"cavalry" 騎兵（決定身體與 AI：BattleManager 的 UnitType）
##   tier      第幾階（1～MAX_TIER）
##   loadout   拿哪個 UnitDefs 武器配置當底（武器＋盾＋副武器；落馬、破盾後的配置也跟著自動生成）
##   armor     四部位盔甲（UnitDefs.ARMORS 的 id）；沒寫 = 沒穿
##   upgrades  可以升級成哪些兵種（下一階的 id；多個 = 分支）
## 選填（沒寫就用 TIER_RULES）：
##   prof      熟練度覆寫，例如 {"bow": 80}（只蓋寫到的類別）
##   physique  體魄點數覆寫
##   horse     騎的馬（TroopDefs.HORSES 的 id；沒寫 = 兵種原本的馬）
##   tags      AI 行為標籤（TAGS 的 id 陣列），例如 ["avoid_spears"]；行為寫在 BattleManager，不寫死在國家裡
##   origin    起點說明（只給選單看），例如 A 國騎士線的 "貴族"
##
## 戰鬥時每個兵種會變成一個（隱藏的）UnitDefs 武器配置，id = "tt:<國家>:<兵種>"，所以戰鬥、存檔、
## 結算、圖集都照原本的「配置」流程跑，不用另外處理。

const MAX_TIER := 4
const LINES := {"infantry": 0, "archer": 1, "cavalry": 2}
const LINE_NAMES := {"infantry": "步兵", "archer": "弓兵", "cavalry": "騎兵"}

## 階級決定的能力（一般士兵跟著階級走，不各自配點）
const TIER_RULES := {
	1: {"name": "新兵", "prof": 0, "physique": 0},
	2: {"name": "正規", "prof": 30, "physique": 2},     # 出手快 4.5%、生命 +8%
	3: {"name": "精銳", "prof": 60, "physique": 5},     # 出手快 9%、生命 +20%
	4: {"name": "頂尖", "prof": 80, "physique": 7},     # 2026-12-13 加（A 國皇家騎士、D 國精銳重裝步兵）：出手快 12%、生命 +28%
}

## AI 行為標籤（2026-12-13，三國兵種樹；Leo 同意做成兵種標籤、不寫死在國家）。行為在 BattleManager：
const TAGS := {
	"anti_armor": "優先射重甲（弩兵）：挑目標時盔甲越重越優先",
	"avoid_spears": "不反覆撞長槍陣（重騎兵）：電腦指揮時避開正面的長槍隊，衝進長槍隊打不動就撤出來換目標",
	"skirmish": "避開重騎兵（輕騎兵）：電腦指揮時不去攔重騎兵，重騎兵靠近就先退開，專打弓兵與落單的部隊",
	"aggressive": "積極接敵（狂戰士）：電腦指揮時不等對射，看到敵人就衝",
}

## 盔甲套組（示意數值；總減傷 = 四件加總，上限 UnitDefs.ARMOR_CAP）
const A_NONE := {"head": "none", "body": "none", "hands": "none", "legs": "none"}
const A_LIGHT := {"head": "leather_cap", "body": "gambeson", "hands": "none", "legs": "none"}          # 15%
const A_MEDIUM := {"head": "helmet", "body": "mail", "hands": "gloves", "legs": "boots"}              # 44%
const A_ARCHER3 := {"head": "helmet", "body": "gambeson", "hands": "gloves", "legs": "boots"}         # 29%
const A_HEAVY := {"head": "helmet", "body": "mail", "hands": "gauntlets", "legs": "greaves"}          # 54%
# 2026-12-13 三國兵種樹
const A_LIGHT_MED := {"head": "helmet", "body": "gambeson", "hands": "gloves", "legs": "none"}       # 25%
const A_MED_HEAVY := {"head": "helmet", "body": "brigandine", "hands": "gauntlets", "legs": "boots"} # 55%
const A_PLATE := {"head": "helmet", "body": "plate", "hands": "gauntlets", "legs": "greaves"}         # 69%（極重型）
const A_ROYAL := {"head": "great_helm", "body": "plate", "hands": "gauntlets", "legs": "greaves"}     # 72%（頂級重型）

## 通用樹
const TREE := [
	# --- 步兵：新兵 → 長槍／劍盾／雙手 三支 → 各自的精銳 ---
	{"id": "inf_recruit", "name": "新兵步兵", "line": "infantry", "tier": 1, "loadout": "spear_shield", "armor": A_NONE,
		"upgrades": ["inf_spearman", "inf_swordsman", "inf_twohander"]},
	{"id": "inf_spearman", "name": "長槍兵", "line": "infantry", "tier": 2, "loadout": "spear_shield", "armor": A_LIGHT,
		"upgrades": ["inf_pavise_spear", "inf_pikeman"]},
	{"id": "inf_swordsman", "name": "劍盾兵", "line": "infantry", "tier": 2, "loadout": "sword_shield", "armor": A_LIGHT,
		"upgrades": ["inf_heavy_sword", "inf_pavise_sword"]},
	{"id": "inf_twohander", "name": "雙手兵", "line": "infantry", "tier": 2, "loadout": "greatsword", "armor": A_LIGHT,
		"upgrades": ["inf_greatsword", "inf_axeman", "inf_maceman"]},
	{"id": "inf_pavise_spear", "name": "方盾長槍兵", "line": "infantry", "tier": 3, "loadout": "spear_pavise", "armor": A_MEDIUM, "upgrades": []},
	{"id": "inf_pikeman", "name": "長戟兵", "line": "infantry", "tier": 3, "loadout": "pike", "armor": A_MEDIUM, "upgrades": []},
	{"id": "inf_heavy_sword", "name": "重裝劍盾兵", "line": "infantry", "tier": 3, "loadout": "sword_shield", "armor": A_HEAVY, "upgrades": []},
	{"id": "inf_pavise_sword", "name": "方盾劍士", "line": "infantry", "tier": 3, "loadout": "sword_pavise", "armor": A_MEDIUM, "upgrades": []},
	{"id": "inf_greatsword", "name": "大劍士", "line": "infantry", "tier": 3, "loadout": "greatsword", "armor": A_MEDIUM, "upgrades": []},
	{"id": "inf_axeman", "name": "雙手斧兵", "line": "infantry", "tier": 3, "loadout": "axe_2h", "armor": A_MEDIUM, "upgrades": []},
	{"id": "inf_maceman", "name": "重錘兵", "line": "infantry", "tier": 3, "loadout": "mace_2h", "armor": A_MEDIUM, "upgrades": []},
	# --- 弓兵：一條直線（之後有弩再在第 3 階分支）---
	{"id": "arc_recruit", "name": "新兵弓手", "line": "archer", "tier": 1, "loadout": "bow", "armor": A_NONE, "upgrades": ["arc_archer"]},
	{"id": "arc_archer", "name": "弓箭手", "line": "archer", "tier": 2, "loadout": "bow", "armor": A_LIGHT, "upgrades": ["arc_marksman"]},
	{"id": "arc_marksman", "name": "神射手", "line": "archer", "tier": 3, "loadout": "bow", "armor": A_ARCHER3, "upgrades": []},
	# --- 騎兵：新兵 → 槍騎／劍騎 → 重騎兵（披甲戰馬）／精銳劍騎 ---
	{"id": "cav_recruit", "name": "新兵騎兵", "line": "cavalry", "tier": 1, "loadout": "lance", "armor": A_NONE,
		"upgrades": ["cav_lancer", "cav_rider"]},
	{"id": "cav_lancer", "name": "槍騎兵", "line": "cavalry", "tier": 2, "loadout": "lance", "armor": A_LIGHT, "upgrades": ["cav_knight"]},
	{"id": "cav_rider", "name": "劍騎兵", "line": "cavalry", "tier": 2, "loadout": "cav_sword", "armor": A_LIGHT, "upgrades": ["cav_elite_rider"]},
	{"id": "cav_knight", "name": "重騎兵", "line": "cavalry", "tier": 3, "loadout": "lance", "armor": A_HEAVY, "horse": "barded_horse", "upgrades": []},
	{"id": "cav_elite_rider", "name": "精銳劍騎兵", "line": "cavalry", "tier": 3, "loadout": "cav_sword", "armor": A_MEDIUM, "upgrades": []},
]

## 國家檔（每個國家一個 .gd，裡面一個 const FACTION）。目前只有示範用的範例檔，真正的國家還沒定
const FACTION_FILES := [
	"res://scripts/battle/factions/example_faction.gd",
	"res://scripts/battle/factions/nation_a.gd",
	"res://scripts/battle/factions/nation_b.gd",
	"res://scripts/battle/factions/nation_d.gd",
]

const GENERIC_ID := "generic"
const GENERIC_NAME := "通用"


## 所有國家（含通用）：[{id, name, tier_rules, troops: {id: 兵種}}]，依 FACTION_FILES 順序，通用在最前面
static var _factions: Array = []


static func factions() -> Array:
	if _factions.is_empty():
		_factions.append(_build(GENERIC_ID, GENERIC_NAME, {}))
		for path in FACTION_FILES:
			var scr = load(path)
			if scr == null or not ("FACTION" in scr):
				push_warning("國家檔讀不到：%s" % path)
				continue
			var f: Dictionary = scr.FACTION
			_factions.append(_build(str(f["id"]), str(f["name"]), f))
	return _factions


static func faction(id: String) -> Dictionary:
	for f in factions():
		if f["id"] == id:
			return f
	return {}


## 通用樹 ← 國家檔：tier_rules（部分覆寫）、override（逐兵種改欄位）、remove（刪掉，連帶斷掉的分支一起拿掉）、add（新兵種）
static func _build(id: String, fname: String, f: Dictionary) -> Dictionary:
	var rules := {}
	for t in TIER_RULES:
		rules[t] = (TIER_RULES[t] as Dictionary).duplicate()
		rules[t].merge(f.get("tier_rules", {}).get(t, {}), true)
	var troops := {}
	var order: Array = []
	# own_tree = true：這國的樹整棵自己寫在 add（不從通用樹改），樹的形狀可以完全不同（2026-12-13 Leo 同意）
	if not f.get("own_tree", false):
		for d in TREE:
			troops[d["id"]] = (d as Dictionary).duplicate(true)
			order.append(d["id"])
	for tid in f.get("override", {}):
		if troops.has(tid):
			troops[tid].merge(f["override"][tid], true)
		else:
			push_warning("%s：覆寫的兵種 %s 不在通用樹裡" % [fname, tid])
	for tid in f.get("remove", []):
		troops.erase(tid)
		order.erase(tid)
	for d in f.get("add", []):
		troops[d["id"]] = (d as Dictionary).duplicate(true)
		if not order.has(d["id"]):
			order.append(d["id"])
	for tid in troops:
		var ups: Array = []
		for u in troops[tid].get("upgrades", []):
			if troops.has(u):
				ups.append(u)
		troops[tid]["upgrades"] = ups
	# 拿掉從第 1 階走不到的兵種（例如刪掉第 2 階後，它底下的第 3 階）
	var reach := {}
	var stack: Array = []
	for tid in troops:
		if int(troops[tid]["tier"]) == 1:
			stack.append(tid)
	while not stack.is_empty():
		var tid: String = stack.pop_back()
		if reach.has(tid):
			continue
		reach[tid] = true
		stack.append_array(troops[tid]["upgrades"])
	var kept: Array = []
	for tid in order:
		if reach.has(tid):
			kept.append(tid)
		else:
			troops.erase(tid)
	return {"id": id, "name": fname, "tier_rules": rules, "troops": troops, "order": kept,
		"desc": str(f.get("desc", "")), "army": f.get("army", [])}


## 兵種的能力（階級規則＋兵種自己的覆寫）
static func stats_of(fac: Dictionary, troop: Dictionary) -> Dictionary:
	var rule: Dictionary = fac["tier_rules"][int(troop["tier"])]
	var prof := {}
	for d in CharacterStats.PROFS:
		prof[d["id"]] = int(rule["prof"])
	prof.merge(troop.get("prof", {}), true)
	var cs := CharacterStats.new()
	cs.set_skill("physique", int(troop.get("physique", rule["physique"])))
	return {"prof": prof, "hp_mult": cs.hp_mult(), "physique": cs.skill("physique")}


static func config_id(fac_id: String, troop_id: String) -> String:
	return "tt:%s:%s" % [fac_id, troop_id]


## 生成 UnitDefs 的武器配置（UnitDefs 第一次用到時呼叫一次）。base_all = UnitDefs.ALL（避免反過來呼叫 UnitDefs）
## 每個兵種：底配置複製一份，換上盔甲、熟練度、生命倍率、馬；它的落馬、破盾配置也各複製一份（id 加 "@原配置"），
## 盔甲和熟練度跟著帶過去（摔下馬、盾破了還是同一個人）
static func build_configs(base_all: Array) -> Array:
	var by_id := {}
	for c in base_all:
		by_id[c["id"]] = c
	var out: Array = []
	for fac in factions():
		for tid in fac["order"]:
			var t: Dictionary = fac["troops"][tid]
			var st := stats_of(fac, t)
			var cid := config_id(fac["id"], tid)
			var label := "T%d %s" % [int(t["tier"]), t["name"]]
			if fac["id"] != GENERIC_ID:
				label = "%s %s" % [fac["name"], label]
			var extra := {"armor": t.get("armor", A_NONE), "prof": st["prof"], "hp_mult": st["hp_mult"], "tags": t.get("tags", [])}
			if t.has("horse"):
				extra["horse"] = t["horse"]
			var made := {}
			_clone(by_id, str(t["loadout"]), cid, extra, made, out)
			# 主配置：可以在選單選、帶兵種資訊
			var main: Dictionary = made[str(t["loadout"])]
			main["name"] = label
			main["tree"] = true
			main["faction"] = fac["id"]
			main["troop"] = tid
			main["tier"] = int(t["tier"])
	return out


static func _clone(by_id: Dictionary, base_id: String, cid: String, extra: Dictionary, made: Dictionary, out: Array) -> String:
	if made.has(base_id):
		return made[base_id]["id"]
	var b: Dictionary = by_id.get(base_id, {})
	if b.is_empty():
		push_warning("兵種樹：找不到配置 %s" % base_id)
		return ""
	var c: Dictionary = b.duplicate(true)
	c["id"] = cid if made.is_empty() else "%s@%s" % [cid, base_id]
	c["hidden"] = true
	c.merge(extra, true)
	made[base_id] = c
	out.append(c)
	for k in ["dismount", "broken", "spent"]:
		if str(b.get(k, "")) != "":
			c[k] = _clone(by_id, str(b[k]), cid, extra, made, out)
	# 落馬配置的名字也標上兵種，結算看得懂
	if c["id"] != cid:
		c["name"] = "%s（%s）" % [b["name"], cid.get_slice(":", 2)]
	return c["id"]


## 檢查樹（測試與啟動時用）：回傳問題清單，空 = 沒問題
static func validate() -> Array:
	var errs: Array = []
	var base := {}
	for c in UnitDefs.ALL:
		base[c["id"]] = c
	for fac in factions():
		var roots := {}
		for tid in fac["order"]:
			var t: Dictionary = fac["troops"][tid]
			var tag := "%s/%s" % [fac["id"], tid]
			if not LINES.has(t.get("line", "")):
				errs.append("%s：line 不對" % tag)
				continue
			var tier := int(t.get("tier", 0))
			if tier < 1 or tier > MAX_TIER:
				errs.append("%s：tier %d 超出 1～%d" % [tag, tier, MAX_TIER])
			if tier == 1:
				roots[t["line"]] = true
			var b: Dictionary = base.get(t.get("loadout", ""), {})
			if b.is_empty():
				errs.append("%s：配置 %s 不存在" % [tag, t.get("loadout", "")])
			elif int(b["unit"]) != int(LINES[t["line"]]):
				errs.append("%s：配置 %s 不屬於%s" % [tag, b["id"], LINE_NAMES[t["line"]]])
			for part in t.get("armor", {}):
				var a: Dictionary = UnitDefs.ARMORS.get(t["armor"][part], {})
				if a.is_empty() or (a["part"] != "" and a["part"] != part):
					errs.append("%s：%s 部位的盔甲 %s 不對" % [tag, part, t["armor"][part]])
			if t.has("horse") and not TroopDefs.HORSES.has(t["horse"]):
				errs.append("%s：馬 %s 不存在" % [tag, t["horse"]])
			for tg in t.get("tags", []):
				if not TAGS.has(tg):
					errs.append("%s：AI 標籤 %s 不存在" % [tag, tg])
			for u in t["upgrades"]:
				var ut: Dictionary = fac["troops"][u]
				if int(ut["tier"]) != tier + 1:
					errs.append("%s → %s：升級要剛好高一階" % [tag, u])
				if ut["line"] != t["line"]:
					errs.append("%s → %s：不能跨兵種線升級" % [tag, u])
		for line in LINES:
			if not roots.has(line):
				errs.append("%s：%s線沒有第 1 階" % [fac["id"], LINE_NAMES[line]])
		# 預設混合軍團：兵種要存在、比例加起來 > 0
		var sum := 0.0
		for row in fac["army"]:
			if not fac["troops"].has(str(row[0])):
				errs.append("%s：預設軍團的兵種 %s 不存在" % [fac["id"], row[0]])
			sum += float(row[1])
		if not fac["army"].is_empty() and sum <= 0.0:
			errs.append("%s：預設軍團比例加起來是 0" % fac["id"])
	return errs


## 有預設混合軍團的國家（測試選單用）：[{id, name, desc}]
static func nations() -> Array:
	var out: Array = []
	for f in factions():
		if not (f["army"] as Array).is_empty():
			out.append({"id": f["id"], "name": f["name"], "desc": f["desc"]})
	return out


## 國家的預設混合軍團，依比例分配 total 人（最大餘數法，合計剛好 total；比例 0 的不出現）。
## 回傳戰鬥設定的編成列 [{unit, loadout, count}]（BattleSetup.armies 的格式），之後玩家可以自己改人數＝調比例
static func army_rows(fac_id: String, total: int) -> Array:
	var fac := faction(fac_id)
	var army: Array = fac.get("army", [])
	var sum := 0.0
	for row in army:
		sum += float(row[1])
	if sum <= 0.0:
		return []
	var counts: Array = []
	var rems: Array = []
	var used := 0
	for row in army:
		var exact := float(total) * float(row[1]) / sum
		counts.append(int(floor(exact)))
		rems.append(exact - floor(exact))
		used += int(floor(exact))
	while used < total:
		var best := 0
		for k in rems.size():
			if rems[k] > rems[best]:
				best = k
		counts[best] += 1
		rems[best] = -1.0
		used += 1
	var out: Array = []
	for k in army.size():
		if counts[k] <= 0:
			continue
		var t: Dictionary = fac["troops"][str(army[k][0])]
		out.append({"unit": int(LINES[t["line"]]), "loadout": config_id(fac_id, str(army[k][0])), "count": counts[k]})
	return out


## 誰可以升級成這個兵種（上一階）
static func parents_of(fac: Dictionary, troop_id: String) -> Array:
	var out: Array = []
	for tid in fac["order"]:
		if (fac["troops"][tid]["upgrades"] as Array).has(troop_id):
			out.append(tid)
	return out


## 選單提示用的一段說明：階級、能力、裝備、升級路線
static func describe(fac_id: String, troop_id: String) -> String:
	var fac := faction(fac_id)
	if fac.is_empty() or not fac["troops"].has(troop_id):
		return ""
	var t: Dictionary = fac["troops"][troop_id]
	var st := stats_of(fac, t)
	var d := UnitDefs.get_def(UnitDefs.index_of(config_id(fac_id, troop_id)))
	var names := func(ids: Array) -> String:
		var a: Array[String] = []
		for i in ids:
			a.append(str(fac["troops"][i]["name"]))
		return "、".join(a) if not a.is_empty() else "—"
	var prof_txt := []
	for k in st["prof"]:
		if int(st["prof"][k]) > 0:
			prof_txt.append("%s %d" % [CharacterStats.class_name_of(k), int(st["prof"][k])])
	var extra := ""
	if t.has("horse"):
		extra += "\n馬：%s" % TroopDefs.HORSES[t["horse"]]["name"]
	if t.has("origin"):
		extra += "\n起點：%s" % t["origin"]
	for tg in t.get("tags", []):
		extra += "\nAI：%s" % TAGS.get(tg, tg)
	var parents := parents_of(fac, troop_id)
	return "%s　%s線第 %d 階（%s）\n生命 ×%.2f（體魄 %d）　熟練度 %s\n盔甲減傷 %d%%　武器 %s%s\n升級自：%s\n可升級：%s" % [
		t["name"], LINE_NAMES[t["line"]], int(t["tier"]), fac["tier_rules"][int(t["tier"])]["name"],
		st["hp_mult"], st["physique"], "、".join(prof_txt) if not prof_txt.is_empty() else "0",
		roundi(float(d["armor_reduce"]) * 100.0), UnitDefs.get_def(UnitDefs.index_of(str(t["loadout"])))["name"], extra,
		names.call(parents) if not parents.is_empty() else "—（起點兵種）", names.call(t["upgrades"])]


## 整棵樹的文字（--scenario=troop_tree_test 印出來，方便貼給別人看）
static func dump(fac_id: String) -> String:
	var fac := faction(fac_id)
	var lines: Array[String] = ["【%s】" % fac["name"]]
	for line in LINES:
		lines.append("%s線" % LINE_NAMES[line])
		for tid in fac["order"]:
			var t: Dictionary = fac["troops"][tid]
			if t["line"] == line and int(t["tier"]) == 1:
				_dump_node(fac, tid, 1, lines)
	return "\n".join(lines)


static func _dump_node(fac: Dictionary, tid: String, depth: int, lines: Array[String]) -> void:
	var t: Dictionary = fac["troops"][tid]
	var d := UnitDefs.get_def(UnitDefs.index_of(config_id(fac["id"], tid)))
	var st := stats_of(fac, t)
	lines.append("%sT%d %s　%s　盔甲 %d%%　生命 ×%.2f　熟練度 %d" % ["　　".repeat(depth), int(t["tier"]), t["name"],
		UnitDefs.get_def(UnitDefs.index_of(str(t["loadout"])))["name"], roundi(float(d["armor_reduce"]) * 100.0),
		st["hp_mult"], int(fac["tier_rules"][int(t["tier"])]["prof"])])
	for u in t["upgrades"]:
		_dump_node(fac, u, depth + 1, lines)
