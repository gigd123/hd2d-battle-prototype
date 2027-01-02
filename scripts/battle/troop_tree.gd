class_name TroopTree
extends RefCounted
## 兵種升級樹（提案 Phase 6 骨架，2026-12-10）。國家、文化還沒定，所以這裡是「通用樹」：
## 步兵、弓兵、騎兵三條線，每條 3 階，可以分支。之後每個國家只要一個資料檔（scripts/battle/factions/）
## 覆寫這棵樹：改名字、換裝備、刪分支、加自己的特色兵，不用改程式。
##
## 一般士兵的能力跟著「階級」走（TIER_RULES），不各自配點（2026-12-13 第二輪起也有技能點數）：
##   prof     熟練度（兵種會用的武器類別給這個值，其他給 prof_low；0～100）：只加快出手（跟玩家同一條公式 CharacterStats.prof_time_mult）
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
##   prof_level 這個兵種「會用的武器類別」的熟練度（蓋過階級的 prof；例如狂戰士 80／100）
##   skills    技能點數覆寫，例如 {"power": 8}
##   physique  體魄點數覆寫
##   look      專屬外型，只影響畫面：讀 art/hd/look_<名稱>/（tools/sprite_baker/nation_rigs.gd 烘的）；沒寫 = 照武器選通用外型
##   horse     騎的馬（TroopDefs.HORSES 的 id；沒寫 = 兵種原本的馬）
##   tags      AI 行為標籤（TAGS 的 id 陣列），例如 ["avoid_spears"]；行為寫在 BattleManager，不寫死在國家裡
##   special   true = 特色兵，可以跳階升級（蠻族：第 3 階直接升第 5 階）
##   rare      true = 不能從一般兵升級、也沒有下一階（赤日的戰象）；不檢查從第 1 階走不走得到
##   start     true = 起點兵種，可以直接從第 2 階以上開始（D 國斯卡德海姆貴族騎兵）；沒寫 = 只有第 1 階是起點
##   lord_only 只有某些領主才有（文字，給選單看），例如 B 國鴻翼背嵬。不進國家預設軍團，寫在國家檔的 lord_armies
##   origin    起點說明（只給選單看），例如 A 國騎士線的 "貴族"
##   snow      雪地適應（2026-12-16 C 國）：{"move": 移動倍率, "atk": 近戰出手間隔倍率, "shot": 放箭間隔倍率}。
##             戰場是雪地時才生效：先抵消雪地的全軍減速（步 0.88／騎 0.80），再乘上這些倍率；其他地形完全不影響。
##             寫在兵種資料，不寫在 AI（BattleManager._build_loadout_tables 開戰時乘進速度與間隔）
##
## 戰鬥時每個兵種會變成一個（隱藏的）UnitDefs 武器配置，id = "tt:<國家>:<兵種>"，所以戰鬥、存檔、
## 結算、圖集都照原本的「配置」流程跑，不用另外處理。

const MAX_TIER := 5          # 2026-12-16：E 國騎兵有第 5 階（其他國家最多 4 階）
const LINES := {"infantry": 0, "archer": 1, "cavalry": 2}
const LINE_NAMES := {"infantry": "步兵", "archer": "弓兵", "cavalry": "騎兵"}

## 階級決定的能力（一般士兵跟著階級走，不各自配點）
##   skill    其他技能（近戰技能、持盾、步法、騎術、弓術）每項給幾點；給哪幾項看兵種用的裝備（_focus_skills），
##            兵種可以用 "skills" 覆寫。2026-12-13 第二輪 Leo：一般兵種也有技能點數與武器熟練度，照階級固定配點
##   prof_low 兵種「不會用」的武器類別的熟練度（會用的類別 = prof）。Leo：單手、雙手、長柄都用的三種都高，只用一種的只有那種高
const TIER_RULES := {
	1: {"name": "新兵", "prof": 0, "prof_low": 0, "physique": 0, "skill": 0},
	2: {"name": "正規", "prof": 30, "prof_low": 10, "physique": 2, "skill": 2},     # 出手快 4.5%、生命 +8%、近戰技能 +6%
	3: {"name": "精銳", "prof": 60, "prof_low": 20, "physique": 5, "skill": 4},     # 出手快 9%、生命 +20%、近戰技能 +12%
	4: {"name": "頂尖", "prof": 80, "prof_low": 20, "physique": 7, "skill": 6},     # 2026-12-13 加：出手快 12%、生命 +28%、近戰技能 +18%
	5: {"name": "傳奇", "prof": 100, "prof_low": 30, "physique": 8, "skill": 7},    # 2026-12-16 加（只有 E 國艾森哈特禁衛騎士）：出手快 15%、生命 +32%、近戰技能 +21%
}

## 彈藥（Leo 2026-12-14）：第幾階起的遠程兵算「高階」，帶兩袋箭或弩矢（投擲武器不管幾階都最多一袋）
const AMMO_BAGS_TIER := 3
const AMMO_BAGS_HIGH := 2

## AI 行為標籤（2026-12-13，三國兵種樹；Leo 同意做成兵種標籤、不寫死在國家）。行為在 BattleManager：
const TAGS := {
	"anti_armor": "優先射重甲（弩兵）：挑目標時盔甲越重越優先",
	"avoid_spears": "避開長槍陣（重騎兵）：電腦指揮時，開場繞側翼不挑長槍隊",
	"skirmish": "避開重騎兵（輕騎兵）：電腦指揮時，開場前不去迎衝過來的重騎兵",
	"aggressive": "積極接敵（目前沒有兵種使用）：電腦指揮時不等對射，看到敵人就衝",
	"assault": "突擊（雪熊戰士、狂戰士、精銳狂戰士）：電腦指揮推進時排到持盾或持長槍的友軍後面，前排接敵後再衝",
	"shield_advance": "攻城舉盾推進（D 國重步兵）：攻城時在城外往雲梯走、梯腳排隊都朝城牆舉盾擋箭",
}

## 盔甲套組（示意數值；總減傷 = 四件加總，上限 UnitDefs.ARMOR_CAP）
const A_NONE := {"head": "none", "body": "none", "hands": "none", "legs": "none"}
const NO_ARMOR_REF := A_NONE
## 第 1 階至少有鞋子、第 2 階起至少有皮手套（Leo 2027-01-02）；通用樹是測試用的，第 1 階照舊什麼都不穿
const A_SHOES := {"head": "none", "body": "none", "hands": "none", "legs": "leather_shoes"}            # 1%
const A_STRAW := {"head": "none", "body": "none", "hands": "none", "legs": "straw_sandals"}            # 1%（承胤）
const A_FUR := {"head": "none", "body": "none", "hands": "none", "legs": "fur_boots"}                  # 1%（北方）
const A_LIGHT := {"head": "leather_cap", "body": "gambeson", "hands": "gloves", "legs": "leg_wraps"}   # 20%
const A_MEDIUM := {"head": "helmet", "body": "mail", "hands": "gloves", "legs": "boots"}              # 44%
const A_ARCHER3 := {"head": "helmet", "body": "gambeson", "hands": "gloves", "legs": "boots"}         # 29%
const A_HEAVY := {"head": "helmet", "body": "mail", "hands": "gauntlets", "legs": "greaves"}          # 54%
# 2026-12-13 三國兵種樹
const A_LIGHT_MED := {"head": "helmet", "body": "gambeson", "hands": "gloves", "legs": "leg_wraps"}  # 27%
const A_MAIL_LIGHT := {"head": "helmet", "body": "mail", "hands": "gloves", "legs": "none"}           # 40%（精銳狂戰士的外觀；數值 2026-12-16 改 42%，見 nation_d.gd）
const A_MED_HEAVY := {"head": "helmet", "body": "brigandine", "hands": "gauntlets", "legs": "boots"} # 55%
const A_PLATE := {"head": "helmet", "body": "plate", "hands": "gauntlets", "legs": "greaves"}         # 69%（極重型）
const A_ROYAL := {"head": "great_helm", "body": "heavy_plate", "hands": "gauntlets", "legs": "greaves", "total": 0.72}     # 72%（頂級重型；四件相加是 75%，兵種維持原本的 72%）
# 2026-12-16 C 伊斯卡爾王國、E 艾森哈特王國（Leo：E 的盔甲比其他國家多一些；C 精銳步兵不超過 D 精銳重裝 69%）
## 特殊兵種自己的身體盔甲（2026-12-31），四件相加就是那個兵種的總減傷
const A_GALE := {"head": "helmet", "body": "gale_plate", "hands": "gauntlets", "legs": "greaves"}          # 65%
const A_IRONROCK := {"head": "great_helm", "body": "ironrock_plate", "hands": "gauntlets", "legs": "greaves"}  # 77%
const A_LYNX := {"head": "helmet", "body": "lynx_plate", "hands": "gauntlets", "legs": "greaves"}          # 62%
const A_BERSERKER := {"head": "great_helm", "body": "berserker_mail", "hands": "gauntlets", "legs": "greaves"}  # 55%
const A_BEAR := {"head": "great_helm", "body": "bear_mail", "hands": "gloves", "legs": "boots"}                # 50%
const A_SNOW_SCOUT := {"head": "leather_cap", "body": "scout", "hands": "gloves", "legs": "boots"}         # 30%
const A_SNOW_RIDER := {"head": "helmet", "body": "snow_coat", "hands": "gloves", "legs": "boots"}          # 39%
const A_C_NOBLE := {"head": "great_helm", "body": "noble_scale", "hands": "gauntlets", "legs": "greaves"}  # 67%
const A_C_ELITE := {"head": "great_helm", "body": "brigandine", "hands": "gauntlets", "legs": "greaves"}  # 64%（C 伊斯卡爾精銳衛士、貴族騎士）
const A_E1 := {"head": "helmet", "body": "gambeson", "hands": "gloves", "legs": "boots"}             # 29%（E 金屬輕甲）
const A_E2 := {"head": "helmet", "body": "steel_mail", "hands": "gloves", "legs": "boots"}           # 49%（E 中重甲）
const A_E3 := {"head": "helmet", "body": "steel_mail", "hands": "gauntlets", "legs": "greaves"}      # 59%（E 重甲）
const A_E3_KNIGHT := {"head": "steel_great_helm", "body": "steel_mail", "hands": "steel_gauntlets", "legs": "steel_greaves"}  # 66%（E 艾森哈特騎士）
const A_E4_KNIGHT := {"head": "great_helm", "body": "steel_heavy_plate", "hands": "gauntlets", "legs": "greaves", "total": 0.72}  # 72%（E 艾森哈特重裝騎士；四件相加是 74%，Leo 2026-12-28 定維持 72%）
const A_E5 := {"head": "steel_great_helm", "body": "steel_plate", "hands": "steel_gauntlets", "legs": "steel_greaves"}  # 80%（E 超重甲；四件相加剛好 80%）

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
	"res://scripts/battle/factions/nation_c.gd",
	"res://scripts/battle/factions/nation_e.gd",
	# 蠻族四個文化群：外型做好一群、打開一群
	"res://scripts/battle/factions/tribe_n.gd",
	"res://scripts/battle/factions/tribe_o.gd",
	"res://scripts/battle/factions/tribe_f.gd",
	"res://scripts/battle/factions/tribe_m.gd",
]

## 雪地適應欄位（見檔頭 snow）
const SNOW_KEYS := ["move", "atk", "shot"]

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
	# 拿掉從起點走不到的兵種（例如刪掉第 2 階後，它底下的第 3 階）
	var reach := {}
	var stack: Array = []
	for tid in troops:
		if is_start(troops[tid]) or troops[tid].get("rare", false):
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
	return {"id": id, "name": fname, "short": str(f.get("short", "")), "tier_rules": rules, "troops": troops, "order": kept,
		"desc": str(f.get("desc", "")), "army": f.get("army", []), "lord_armies": f.get("lord_armies", []), "terrain_speed": f.get("terrain_speed", {}), "siege_hold": f.get("siege_hold", 0.0),
		"weapon_art": f.get("weapon_art", {}), "flag": f.get("flag", {}), "lines": f.get("lines", LINES.keys())}


## 兵種的能力（階級規則＋兵種自己的覆寫）：
##   prof   每類熟練度：兵種會用的武器類別 = 階級的 prof，其他 = prof_low（第 1 階都是 0）
##   skills 技能點數：體魄照階級；其他依兵種的裝備挑幾項（_focus_skills），每項給階級的 skill 點
static func stats_of(fac: Dictionary, troop: Dictionary) -> Dictionary:
	var rule: Dictionary = fac["tier_rules"][int(troop["tier"])]
	var used := weapon_classes(troop)
	var prof := {}
	for d in CharacterStats.PROFS:
		prof[d["id"]] = int(troop.get("prof_level", rule["prof"])) if (used.is_empty() or used.has(d["id"])) else int(rule.get("prof_low", rule["prof"]))
	prof.merge(troop.get("prof", {}), true)
	var cs := CharacterStats.new()
	cs.set_skill("physique", int(troop.get("physique", rule["physique"])))
	var pts := int(rule.get("skill", 0))
	for sk in _focus_skills(troop):
		cs.set_skill(sk, pts)
	for sk in troop.get("skills", {}):
		cs.set_skill(sk, int(troop["skills"][sk]))
	var skills := {}
	for d in CharacterStats.SKILLS:
		if cs.skill(d["id"]) > 0:
			skills[d["id"]] = cs.skill(d["id"])
	return {"prof": prof, "hp_mult": cs.hp_mult(), "physique": cs.skill("physique"), "skills": skills, "cs": cs}


## 兵種的所有裝備組（mix 的每一組；只寫 kit 就一組；舊寫法 loadout 回傳空）
static func kits_of(troop: Dictionary) -> Array:
	if troop.has("mix"):
		return troop["mix"]
	if troop.has("kit"):
		return [troop["kit"]]
	return []


## 裝備組；舊寫法（loadout）從手寫配置換成一組 {weapon, shield, sidearm}
static func equip_of(troop: Dictionary) -> Array:
	var ks := kits_of(troop)
	if not ks.is_empty() or not troop.has("loadout"):
		return ks
	for b in UnitDefs.ALL:
		if b["id"] == troop["loadout"]:
			return [{"weapon": b["weapon"], "shield": b["shield"], "sidearm": b.get("sidearm", "")}]
	return []


## 兵種會用到的武器類別（單手、雙手、長桿、弓、弩）：每一組裝備的主武器、騎槍、副武器、投矛丟完換的武器
static func weapon_classes(troop: Dictionary) -> Dictionary:
	var out := {}
	var ids: Array = []
	for k in equip_of(troop):
		for key in ["weapon", "lance", "sidearm"]:
			if str(k.get(key, "")) != "":
				ids.append(str(k[key]))
		if k.has("spent"):
			ids.append(str(k["spent"]["weapon"]))
		if k.has("ranged"):
			ids.append(str(k["ranged"]))
		if k.has("close"):
			ids.append(str(k["close"]["weapon"]))
	for w in ids:
		out[CharacterStats.weapon_class(WeaponDefs.by_id(w))] = true
	return out


## 依裝備挑要點的技能：近戰（近戰技能）、有盾（持盾）、步行（步法）、騎馬（騎術）、弓或投矛（弓術；弩不吃技能）
static func _focus_skills(troop: Dictionary) -> Array:
	var out: Array = []
	var line := str(troop["line"])
	out.append("riding" if line == "cavalry" else "run")
	var shield := false
	var bow := false
	var thrown := false
	for k in equip_of(troop):
		if str(k.get("shield", "none")) != "none":
			shield = true
		if str(k.get("close", {}).get("shield", "none")) != "none":
			shield = true
		var w := WeaponDefs.by_id(str(k["weapon"]))
		if k.has("ranged") and str(WeaponDefs.by_id(str(k["ranged"]))["prof"]) == "bow":
			bow = true
		if is_thrown(w) or str(k.get("throw", "")) != "":
			thrown = true
		elif w["kind"] == "bow" and str(w["prof"]) == "bow":
			bow = true
	if line != "archer":
		out.append("power")
	if shield:
		out.append("shield")
	if bow:
		out.append("archery")
		if line == "cavalry":
			out.append("horse_archery")     # 騎射兵：馬上吃騎射、下馬吃弓術（2026-12-23）
	if thrown:
		out.append("throwing")
	return out


## 投擲武器（投矛）：吃投擲技能，不吃弓術
static func is_thrown(w: Dictionary) -> bool:
	return w["kind"] == "bow" and str(w.get("troop", {}).get("proj", "")) in ["javelin", "axe"]


## 起點兵種：第 1 階，或自己標了 start
static func is_start(t: Dictionary) -> bool:
	return int(t.get("tier", 0)) == 1 or t.get("start", false)


## 已經拿掉的兵種 → 接手的兵種（舊的戰鬥設定、大地圖存檔裡還會有）
const REPLACED := {
	"tt:b:b_halberd": "tt:b:b_heavy_spear",
	"tt:b:b_strongbow": "tt:b:b_crossbow",
	"tt:d:d_tribal_rider": "tt:d:d_clan_rider",
	"tt:d:d_light_cav": "tt:d:d_clan_rider",
}


static func current_id(loadout: String) -> String:
	return REPLACED.get(loadout, loadout)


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
	# 兵種照國家檔的順序；領主（LordDefs，2026-12-24）全部接在最後，原本配置的編號不變
	var todo: Array = []             # [國家, 兵種資料, 兵種 id, 配置 id, 領主資料]
	for fac in factions():
		for tid in fac["order"]:
			todo.append([fac, fac["troops"][tid], tid, config_id(fac["id"], tid), {}])
	for l in LordDefs.LORDS:
		var lf := faction(l["fac"])
		todo.append([lf, LordDefs.troop_of(lf, l), l["troop"], LordDefs.config_id(l["id"]), l])
	for job in todo:
		var fac: Dictionary = job[0]
		var t: Dictionary = job[1]
		var cid: String = job[3]
		var lord: Dictionary = job[4]
		var st := stats_of(fac, t if lord.is_empty() else LordDefs.stats_troop(fac, lord))      # 領主只留一組裝備，熟練度仍照整個兵種算
		var label := "T%d %s" % [int(t["tier"]), t["name"]]
		# 兵種名稱已經帶國名（艾森哈特騎士）就不再加一次；沒帶國名的特殊單位（雪熊戰士）、蠻族照舊加在前面
		if fac["id"] != GENERIC_ID and (fac["short"] == "" or not str(t["name"]).begins_with(fac["short"])):
			label = "%s %s" % [fac["name"], label]
		if not lord.is_empty():
			label = "%s %s" % [fac["name"], LordDefs.full_name(lord)]
		if not lord.is_empty():
			st["hp_mult"] = float(lord["hp"]) / TroopDefs.BASE_HP      # 領主的血量是寫死的數字（LordDefs 的 hp），不照體魄
		var main := make_config(fac, t, cid, st, by_id, out)
		# 主配置：可以在選單選、帶兵種資訊
		main["name"] = label
		main["tree"] = lord.is_empty()
		main["faction"] = fac["id"]
		main["troop"] = job[2]
		main["tier"] = int(t["tier"])
	return out


## 一個兵種資料 t ＋ 一份能力 st（stats_of 的格式）→ 配置，全部加進 out，回傳主配置。夥伴（WorldCompanions）也用這一段，能力是自己的
static func make_config(fac: Dictionary, t: Dictionary, cid: String, st: Dictionary, by_id: Dictionary, out: Array) -> Dictionary:
	var cs: CharacterStats = st["cs"]
	var extra := {"armor": t.get("armor", A_NONE), "prof": st["prof"], "hp_mult": st["hp_mult"], "tags": t.get("tags", []),
		"skills": st["skills"]}
	if cs.power_bonus() > 0.0:
		extra["dmg_mult"] = 1.0 + cs.power_bonus()
	if cs.skill("archery") > 0:
		extra["pdmg_mult"] = cs.bow_dmg_mult()
	if str(t["line"]) == "cavalry":
		# 騎射（2026-12-23 Leo）：騎在馬上的配置改吃騎射的傷害，邊跑邊射散布變大（UnitDefs 只套在騎兵＋弓的配置；落馬後照弓術）
		extra["pdmg_mult_mounted"] = cs.bow_dmg_mult(true)
		extra["move_spread"] = cs.move_spread_extra()
	if cs.skill("throwing") > 0:
		extra["pdmg_mult"] = cs.throw_dmg_mult()      # 投矛兵（只會有其中一種投射武器）
	if cs.skill("shield") > 0:
		extra["shield_hp_mult"] = cs.shield_hp_mult()
	extra["tier"] = int(t["tier"])     # 落馬、破盾、混編的配置也帶著階級（擊殺經驗看這個）
	extra["_run"] = cs.run_mult()
	extra["_ride"] = cs.ride_mult()
	if t.has("horse"):
		extra["horse"] = t["horse"]
	if t.has("snow"):
		extra["snow"] = t["snow"]
	if t.has("look"):
		extra["look"] = t["look"]          # 專屬外型：落馬、盾破了也還是同一套
	if not (fac["terrain_speed"] as Dictionary).is_empty():
		extra["terrain_speed"] = fac["terrain_speed"]     # 地形移動倍率照兵種原屬國家（混編也一樣）
	if not (fac["weapon_art"] as Dictionary).is_empty():
		extra["weapon_art"] = fac["weapon_art"]           # 國家的兵器外觀（只管畫面）
	if str(t["line"]) == "archer" and int(t["tier"]) >= AMMO_BAGS_TIER:
		extra["ammo_bags"] = AMMO_BAGS_HIGH     # 只乘在箭、弩矢上（UnitDefs._flatten），投擲武器照樣一袋
	var main: Dictionary
	var kits := kits_of(t)
	if kits.is_empty():
		var made := {}
		_clone(by_id, str(t["loadout"]), cid, extra, made, out)
		main = made[str(t["loadout"])]
	else:
		var mix: Array = []
		for kk in kits.size():
			var kid := cid if kk == 0 else "%s#%d" % [cid, kk]
			var m := _gen_kit(kid, str(t["line"]), kits[kk], extra, out)
			mix.append([m["id"], int(kits[kk].get("w", 1))])
			if kk == 0:
				main = m
		if kits.size() > 1:
			main["mix"] = mix
	return main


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
	_finish_extra(c)
	made[base_id] = c
	out.append(c)
	for k in ["dismount", "broken", "spent", "alt"]:
		if str(b.get(k, "")) != "":
			c[k] = _clone(by_id, str(b[k]), cid, extra, made, out)
	# 落馬配置的名字也標上兵種，結算看得懂
	if c["id"] != cid:
		c["name"] = "%s（%s）" % [b["name"], cid.get_slice(":", 2)]
	return c["id"]



## 步法（步行）、騎術（騎馬）換成配置的速度倍率；暫存欄位拿掉
static func _finish_extra(c: Dictionary) -> void:
	var sp := float(c.get("_ride", 1.0)) if int(c["unit"]) == 2 else float(c.get("_run", 1.0))
	c.erase("_run")
	c.erase("_ride")
	if sp != 1.0:
		c["spd_mult"] = sp
	else:
		c.erase("spd_mult")


## 一組裝備（kit）生成這組要用的所有配置，回傳主配置。kit 欄位：
##   weapon   主武器（騎兵是近戰武器；遠程兵是弓、弩、投矛）
##   shield   盾（UnitDefs.SHIELDS；沒寫 = "none"）
##   sidearm  遠程兵近身用的副武器
##   lance    騎兵另外帶的騎槍：衝鋒時用騎槍（主配置），撞上敵人後換成 weapon（alt），拉開距離再換回騎槍
##   spent    彈藥用完換成的近戰 {weapon, shield}；沒寫時弓、弩、投矛自動用「副武器＋原本的盾」（沒有副武器用短刀）
##   over     數值覆寫（例如方盾出手慢）
##   bags_add 多帶幾袋彈藥（2026-12-16 D 國遠程兵拿雙手副武器的多一袋箭／一份投矛；投擲武器也算）
##   ranged   另外背著的弓弩（步兵線、騎兵線）：遠的時候射，敵人逼近收起來拿 weapon（騎兵拿 lance）。見 BattleWeaponSets
##   volley   騎兵每次拿出 ranged 射幾支就收起來（沒寫 = BattleWeaponSets.CAV_VOLLEY）
##   foot_ranged 騎兵下馬、落馬後步戰用的弓弩（2026-12-27 鐵岩騎士）：規則同步兵的 ranged。
##            沒寫但有 ranged = 自己下馬時帶著原本那把，被打落馬就沒有
##   close    步兵線：被貼身、在雲梯與城牆上換成的 {weapon, shield}。見 BattleWeaponSets
##   cover    騎兵線：主武器沒有盾時，遇到弓弩改拿的 {weapon, shield}，近身再換回主武器；下馬後照樣換（韓書）。見 BattleWeaponSets
##   second   騎兵線：另外帶的一把近戰武器，馬上、步戰都由 AI 依身邊的敵人換（彭季楚）。不能跟 cover 一起用。見 BattleWeaponSets
##   look     這一組專屬的外型（蓋過兵種的 look）：同一個兵種混著幾種外觀，例如 D 國盾女
##   w        mix 裡的比重
## 自動生成：盾破了（沒有盾）、落馬（同一把武器，數值換成 WeaponDefs 的 foot）、盾破了又落馬
static func _gen_kit(cid: String, line: String, kit: Dictionary, extra: Dictionary, out: Array) -> Dictionary:
	var sh := str(kit.get("shield", "none"))
	var w := str(kit["weapon"])
	var mk := func(id: String, unit: int, weapon: String, shield: String, side: String) -> Dictionary:
		var c := {"id": id, "name": _kit_name(weapon, shield, side), "unit": unit, "weapon": weapon, "shield": shield,
			"armor": NO_ARMOR_REF, "sidearm": side, "hidden": true}
		if kit.has("over"):
			c["over"] = kit["over"]
		if int(kit.get("bags_add", 0)) > 0:
			c["ammo_add_bags"] = int(kit["bags_add"])
		if str(kit.get("throw", "")) != "":
			c["throw"] = kit["throw"]
			c["name"] += "＋" + str(WeaponDefs.by_id(str(kit["throw"]))["name"])
		c.merge(extra, true)
		if kit.has("look"):
			c["look"] = kit["look"]
		_finish_extra(c)
		out.append(c)
		return c
	if line == "cavalry" and WeaponDefs.by_id(w).get("kind", "") == "bow":
		return _gen_horse_archer(cid, kit, sh, w, mk)
	if line == "cavalry":
		var lance := str(kit.get("lance", ""))
		var pre := cid + "@melee" if lance != "" else cid
		var m: Dictionary = mk.call(pre, 2, w, sh, "")
		var md: Dictionary = mk.call(cid + "@dis", 0, w, sh, "")
		m["dismount"] = md["id"]
		var rg := str(kit.get("ranged", ""))
		var mb := {}
		var mbd := {}
		if sh != "none":
			mb = mk.call(cid + "@br", 2, w, "none", "")
			mbd = mk.call(cid + "@br_dis", 0, w, "none", "")
			m["broken"] = mb["id"]
			md["broken"] = mbd["id"]
			mb["dismount"] = mbd["id"]
		if kit.has("cover"):
			_add_cover(cid, kit["cover"], m, md, mk)
		var duo := {}
		if kit.has("second"):
			duo = _add_second(cid, str(kit["second"]), m, md, mk)
		if str(kit.get("foot_ranged", "")) != "":
			_add_foot_bow(cid, str(kit["foot_ranged"]), sh, md, mbd, mk)
		elif rg != "":
			_add_foot_bow(cid, rg, sh, md, mbd, mk, true)
		if lance == "":
			if rg != "":
				_add_cav_bow(cid, rg, sh, [m], [mb], mk, int(kit.get("volley", 0)))
			return m
		var l: Dictionary = mk.call(cid, 2, lance, sh, "")
		l["dismount"] = md["id"]
		l["alt"] = m["id"]
		m["alt"] = l["id"]
		if not duo.is_empty():
			duo["alt"] = l["id"]
			l["ws"] = {"role": "main", "main": m["id"], "duo": true}      # 拿騎槍時不換，撞上後換成主武器才開始判斷
		if sh != "none":
			var lb: Dictionary = mk.call(cid + "@lance_br", 2, lance, "none", "")
			lb["dismount"] = mbd["id"]
			lb["alt"] = mb["id"]
			mb["alt"] = lb["id"]
			l["broken"] = lb["id"]
			if rg != "":
				_add_cav_bow(cid, rg, sh, [l, m], [lb, mb], mk, int(kit.get("volley", 0)))
		elif rg != "":
			_add_cav_bow(cid, rg, sh, [l, m], [{}], mk, int(kit.get("volley", 0)))
		return l
	var side := str(kit.get("sidearm", ""))
	var unit := int(LINES[line])
	var c: Dictionary = mk.call(cid, unit, w, sh, side)
	var cb := {}
	if sh != "none":
		cb = mk.call(cid + "@br", unit, w, "none", side)
		c["broken"] = cb["id"]
	var spent: Dictionary = kit.get("spent", {})
	if spent.is_empty() and WeaponDefs.by_id(w).get("kind", "") == "bow" and int(WeaponDefs.by_id(w).get("troop", {}).get("ammo", 0)) > 0:
		spent = {"weapon": side if side != "" else "dagger", "shield": sh}   # 2026-12-14 彈藥上限：箭、弩矢用完拿副武器變步兵
	if not spent.is_empty():
		var sw := str(spent["weapon"])
		var ssh := str(spent.get("shield", "none"))
		var s1: Dictionary = mk.call(cid + "@spent", 0, sw, ssh, "")
		c["spent"] = s1["id"]
		var s2 := s1
		if ssh != "none":
			s2 = mk.call(cid + "@spent_br", 0, sw, "none", "")
			s1["broken"] = s2["id"]
		if not cb.is_empty():
			cb["spent"] = s2["id"]
	if kit.has("ranged") or kit.has("close"):
		var ws := {"main": cid}
		if kit.has("ranged"):
			var b: Dictionary = mk.call(cid + "@bow", int(LINES["archer"]), str(kit["ranged"]), "none", "")
			b["spent"] = cid
			b["ws"] = {"role": "bow", "main": cid, "bow": b["id"]}
			ws["bow"] = b["id"]
		if kit.has("close"):
			var kw := str(kit["close"]["weapon"])
			var ksh := str(kit["close"].get("shield", "none"))
			var k1: Dictionary = mk.call(cid + "@close", unit, kw, ksh, "")
			ws["close"] = k1["id"]
			k1["ws"] = ws.merged({"role": "close"})
			if ksh != "none":
				var k2: Dictionary = mk.call(cid + "@close_br", unit, kw, "none", "")
				k1["broken"] = k2["id"]
				k2["ws"] = ws.merged({"role": "close"})
		c["ws"] = ws.merged({"role": "main"})
	return c


## 擋箭用的單手武器加盾（kit 的 cover）：馬上、步戰各一個，盾破了再各一個。角色是 close，cover = 照「遇到弓弩」的規則換
static func _add_cover(cid: String, cover: Dictionary, mounted: Dictionary, foot: Dictionary, mk: Callable) -> void:
	var w := str(cover["weapon"])
	var sh := str(cover["shield"])
	var on_foot := []
	for q in [["@dis_", 0, w, foot], ["@", 2, w, mounted]]:
		var good: Dictionary = mk.call(cid + q[0] + "cover", q[1], q[2], sh, "")
		var bare: Dictionary = mk.call(cid + q[0] + "cover_br", q[1], q[2], "none", "")
		good["broken"] = bare["id"]
		var ws := {"main": q[3]["id"], "close": good["id"], "cover": true}
		for c in [good, bare]:
			c["ws"] = ws.merged({"role": "close"})
		q[3]["ws"] = ws.merged({"role": "main"})
		if on_foot.is_empty():
			on_foot = [good, bare]
		else:
			good["dismount"] = on_foot[0]["id"]
			bare["dismount"] = on_foot[1]["id"]


## 另外帶的近戰武器（kit 的 second）：馬上、步戰各一個。角色是 close，duo = 依身邊的敵人換。回傳馬上的那個
static func _add_second(cid: String, w: String, mounted: Dictionary, foot: Dictionary, mk: Callable) -> Dictionary:
	var a: Dictionary = mk.call(cid + "@second", 2, w, "none", "")
	var b: Dictionary = mk.call(cid + "@dis_second", 0, w, "none", "")
	a["dismount"] = b["id"]
	for q in [[mounted, a], [foot, b]]:
		var ws := {"main": q[0]["id"], "close": q[1]["id"], "duo": true}
		q[0]["ws"] = ws.merged({"role": "main"})
		q[1]["ws"] = ws.merged({"role": "close"})
	return a


## 騎兵下馬後步戰用的弓弩（kit 的 foot_ranged）：好盾、破盾各一個。盾背著，換回近戰武器時耐久照舊。led = 自己下馬的才有（落馬的沒有）
static func _add_foot_bow(cid: String, rg: String, sh: String, good: Dictionary, broken: Dictionary, mk: Callable, led := false) -> void:
	var ok := {}
	for q in [[cid + "@dis_bow", sh, good], [cid + "@br_dis_bow", "none", broken]]:
		var main: Dictionary = q[2]
		if main.is_empty():
			continue
		var b: Dictionary = mk.call(q[0], int(LINES["archer"]), rg, q[1], "")
		var rw := WeaponDefs.by_id(rg)
		if led and rw["troop"].get("foot", {}).has("layer"):
			# 帶騎弩的領主（許忠、本特雅爾）沒有步戰踩弩上弦的圖，沿用馬上的動作；要用弩的動作就寫 foot_ranged
			b["over"] = (b.get("over", {}) as Dictionary).merged({"layer": rw["layer"], "anim": rw["anim"], "reload": false, "shot_anim": UnitDefs.DEFAULT["shot_anim"]})
		b["spent"] = main["id"]
		if ok.is_empty():
			ok = b
		else:
			ok["broken"] = b["id"]
		var ws := {"main": main["id"], "bow": b["id"], "led": led}
		b["ws"] = ws.merged({"role": "bow"})
		main["ws"] = ws.merged({"role": "main"})


## 騎兵另外背的弓（kit 的 ranged）：好盾、破盾各一個拿弓的配置，跟同一個人的騎槍、近戰配置互相對應。
## 箭用完換成 main 的第一個（有騎槍就是騎槍）；馬死了照原本的落馬配置（不帶弓）
static func _add_cav_bow(cid: String, rg: String, sh: String, good: Array, broken: Array, mk: Callable, volley := 0) -> void:
	var ok := {}
	for pair in [[cid + "@bow", sh, good], [cid + "@bow_br", "none", broken]]:
		var mains: Array = pair[2]
		if (mains[0] as Dictionary).is_empty():
			continue
		var b: Dictionary = mk.call(pair[0], 2, rg, pair[1], "")
		b["spent"] = mains[0]["id"]
		b["dismount"] = mains[0]["dismount"]
		if ok.is_empty():
			ok = b
		else:
			ok["broken"] = b["id"]
		var ws := {"main": mains[0]["id"], "bow": b["id"], "volley": volley}
		b["ws"] = ws.merged({"role": "bow"})
		for m in mains:
			m["ws"] = ws.merged({"role": "main"})


## 騎射手（2026-12-17，騎兵線的主武器是弓）：弓＋副武器（騎兵劍）騎在馬上。
## 箭用完 → spent：拿副武器的一般騎兵（還騎著馬）；馬死了 → dismount：拿副武器的步行版（落馬不帶弓，簡化）；
## 自己下馬（攻守城、M 鍵）→ foot_bow：拿原本騎弓的弓兵，箭用完再換成拿副武器的步行版
static func _gen_horse_archer(cid: String, kit: Dictionary, sh: String, w: String, mk: Callable) -> Dictionary:
	var side := str(kit.get("sidearm", "cav_sword"))
	var c: Dictionary = mk.call(cid, 2, w, sh, side)
	var sp: Dictionary = mk.call(cid + "@spent", 2, side, sh, "")
	var dis: Dictionary = mk.call(cid + "@dis", 0, side, sh, "")
	c["spent"] = sp["id"]
	c["dismount"] = dis["id"]
	sp["dismount"] = dis["id"]
	var fb: Dictionary = mk.call(cid + "@dis_arc", int(LINES["archer"]), w, sh, side)
	fb["spent"] = dis["id"]
	c["foot_bow"] = fb["id"]
	if sh != "none":
		var cb: Dictionary = mk.call(cid + "@br", 2, w, "none", side)
		var spb: Dictionary = mk.call(cid + "@spent_br", 2, side, "none", "")
		var disb: Dictionary = mk.call(cid + "@br_dis", 0, side, "none", "")
		c["broken"] = cb["id"]
		sp["broken"] = spb["id"]
		dis["broken"] = disb["id"]
		cb["spent"] = spb["id"]
		cb["dismount"] = disb["id"]
		spb["dismount"] = disb["id"]
		var fbb: Dictionary = mk.call(cid + "@br_dis_arc", int(LINES["archer"]), w, "none", side)
		fb["broken"] = fbb["id"]
		fbb["spent"] = disb["id"]
		cb["foot_bow"] = fbb["id"]
	return c


## 生成配置的名字（結算、提示用）：武器＋盾（＋副武器）
static func _kit_name(weapon: String, shield: String, side: String) -> String:
	var n := str(WeaponDefs.by_id(weapon)["name"])
	if shield != "none":
		n += "＋" + str(UnitDefs.SHIELDS[shield]["name"])
	if side != "":
		n += "（副武器 %s）" % WeaponDefs.by_id(side)["name"]
	return n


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
			if is_start(t):
				roots[t["line"]] = true
			var kits := kits_of(t)
			if kits.is_empty():
				var b: Dictionary = base.get(t.get("loadout", ""), {})
				if b.is_empty():
					errs.append("%s：配置 %s 不存在" % [tag, t.get("loadout", "")])
				elif int(b["unit"]) != int(LINES[t["line"]]):
					errs.append("%s：配置 %s 不屬於%s" % [tag, b["id"], LINE_NAMES[t["line"]]])
			for k in kits:
				var ws: Array = [str(k.get("weapon", ""))]
				for key in ["lance", "sidearm"]:
					if str(k.get(key, "")) != "":
						ws.append(str(k[key]))
				if k.has("spent"):
					ws.append(str(k["spent"]["weapon"]))
				if k.has("ranged"):
					ws.append(str(k["ranged"]))
				if k.has("foot_ranged"):
					ws.append(str(k["foot_ranged"]))
				if k.has("close"):
					ws.append(str(k["close"]["weapon"]))
				if k.has("second"):
					ws.append(str(k["second"]))
				for wid in ws:
					if WeaponDefs.index_of(wid) < 0:
						errs.append("%s：武器 %s 不存在" % [tag, wid])
				for shk in [str(k.get("shield", "none")), str(k.get("spent", {}).get("shield", "none")), str(k.get("close", {}).get("shield", "none"))]:
					if not UnitDefs.SHIELDS.has(shk):
						errs.append("%s：盾 %s 不存在" % [tag, shk])
				var is_bow: bool = WeaponDefs.index_of(ws[0]) >= 0 and WeaponDefs.by_id(ws[0])["kind"] == "bow"
				# 騎兵線拿弓 = 騎射手（2026-12-17），可以
				if is_bow != (t["line"] == "archer") and not (is_bow and t["line"] == "cavalry"):
					errs.append("%s：%s線的主武器 %s 不對" % [tag, LINE_NAMES[t["line"]], ws[0]])
				if str(k.get("lance", "")) != "" and t["line"] != "cavalry":
					errs.append("%s：只有騎兵能帶騎槍" % tag)
				if k.has("ranged") and (t["line"] == "archer" or WeaponDefs.by_id(str(k["ranged"]))["kind"] != "bow"):
					errs.append("%s：背著的弓弩 %s 不對" % [tag, k["ranged"]])
				if k.has("foot_ranged") and (t["line"] != "cavalry" or WeaponDefs.by_id(str(k["foot_ranged"]))["kind"] != "bow"):
					errs.append("%s：下馬後的弓弩 %s 不對" % [tag, k["foot_ranged"]])
				if k.has("second") and (t["line"] != "cavalry" or k.has("cover") or str(k.get("shield", "none")) != "none"):
					errs.append("%s：另一把近戰武器 %s 不對（只有騎兵、不拿盾、沒有 cover）" % [tag, k["second"]])
				if k.has("close") and t["line"] != "infantry":
					errs.append("%s：只有步兵帶貼身武器" % tag)
				if str(k.get("throw", "")) != "":
					var thw := str(k["throw"])
					if WeaponDefs.index_of(thw) < 0 or not is_thrown(WeaponDefs.by_id(thw)):
						errs.append("%s：投擲武器 %s 不對" % [tag, thw])
					elif t["line"] == "archer":
						errs.append("%s：遠程兵不另外帶投擲武器" % tag)
			for part in t.get("armor", {}):
				if part == "total":      # 總減傷直接寫的（UnitDefs.armor_reduce）
					if float(t["armor"][part]) > UnitDefs.ARMOR_CAP:
						errs.append("%s：盔甲總減傷 %s 超過上限" % [tag, t["armor"][part]])
					continue
				var a: Dictionary = UnitDefs.ARMORS.get(t["armor"][part], {})
				if a.is_empty() or (a["part"] != "" and a["part"] != part):
					errs.append("%s：%s 部位的盔甲 %s 不對" % [tag, part, t["armor"][part]])
			if t.has("horse") and not TroopDefs.HORSES.has(t["horse"]):
				errs.append("%s：馬 %s 不存在" % [tag, t["horse"]])
			for sk in t.get("snow", {}):
				if not sk in SNOW_KEYS or float(t["snow"][sk]) <= 0.0:
					errs.append("%s：雪地適應 %s 不對" % [tag, sk])
			for tg in t.get("tags", []):
				if not TAGS.has(tg):
					errs.append("%s：AI 標籤 %s 不存在" % [tag, tg])
			for u in t["upgrades"]:
				var ut: Dictionary = fac["troops"][u]
				if int(ut["tier"]) != tier + 1 and not (ut.get("special", false) and int(ut["tier"]) > tier):
					errs.append("%s → %s：升級要剛好高一階" % [tag, u])
				if ut["line"] != t["line"]:
					errs.append("%s → %s：不能跨兵種線升級" % [tag, u])
		for line in fac["lines"]:
			if not roots.has(line):
				errs.append("%s：%s線沒有起點兵種" % [fac["id"], LINE_NAMES[line]])
		# 預設混合軍團：兵種要存在、比例加起來 > 0
		var sum := 0.0
		for row in fac["army"]:
			if not fac["troops"].has(str(row[0])):
				errs.append("%s：預設軍團的兵種 %s 不存在" % [fac["id"], row[0]])
			elif fac["troops"][str(row[0])].has("lord_only"):
				errs.append("%s：%s 只屬於某些領主，不能進預設軍團" % [fac["id"], row[0]])
			sum += float(row[1])
		for a in fac["lord_armies"]:
			for row in a["army"]:
				if not fac["troops"].has(str(row[0])):
					errs.append("%s：%s的兵種 %s 不存在" % [fac["id"], a["name"], row[0]])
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


## 領主自己的編成（國家檔的 lord_armies）：[{id: "國家:編成", name, desc, size}]，id 可以直接給 army_rows
static func lord_armies(fac_id: String) -> Array:
	var fac := faction(fac_id)
	return fac.get("lord_armies", []).map(func(a: Dictionary) -> Dictionary:
		return {"id": "%s:%s" % [fac_id, a["id"]], "name": "%s：%s" % [fac["name"], a["name"]], "desc": fac["desc"], "size": int(a.get("size", 100))})


## 兵種配置的名稱去掉前面的國名（已經知道是哪一國的地方用，欄位才放得下）
static func plain_name(d: Dictionary) -> String:
	return str(d["name"]).trim_prefix(str(faction(str(d.get("faction", ""))).get("name", "")) + " ")


## 編成預設帶幾人：國家與大部分領主 100，領主編成可以自己寫 size（孤鴻 85）
static func army_size(id: String) -> int:
	for a in lord_armies(id.get_slice(":", 0)):
		if a["id"] == id:
			return a["size"]
	return 100


## 領主帶的第 1 階兵（Leo 2026-12-27：大約一成），從第 2 階換來，第 3 階以上不動
const LORD_RECRUITS := 0.10


## 國家的預設混合軍團，依比例分配 total 人（最大餘數法，合計剛好 total；比例 0 的不出現）。
## 回傳戰鬥設定的編成列 [{unit, loadout, count}]（BattleSetup.armies 的格式），之後玩家可以自己改人數＝調比例
## fac_id 也可以是領主的編成 "b:guhong"（見 lord_armies）
## recruits：把多少百分點的第 2 階兵換成同一條線的第 1 階（最多換掉一半）。領主的編成一定會換；
## 國家預設軍團不換，但領主拿它當自己的軍隊時要換（WorldState._new_party）
static func army_rows(id: String, total: int, recruits := 0.0) -> Array:
	var fac_id := id.get_slice(":", 0)
	var fac := faction(fac_id)
	var army: Array = fac.get("army", [])
	if id.contains(":"):
		army = []
		for a in fac.get("lord_armies", []):
			if a["id"] == id.get_slice(":", 1):
				army = a["army"]
		recruits = LORD_RECRUITS
	var counts := _split(army.map(func(row): return float(row[1])), total)
	if counts.is_empty():
		return []
	var ids: Array = army.map(func(row): return str(row[0]))
	if recruits > 0.0:
		_add_recruits(fac, ids, counts, roundi(recruits * total))
	var out: Array = []
	for k in ids.size():
		if counts[k] <= 0:
			continue
		var t: Dictionary = fac["troops"][ids[k]]
		out.append({"unit": int(LINES[t["line"]]), "loadout": config_id(fac_id, ids[k]), "count": counts[k]})
	return out


## 照比例把 total 分成整數（最大餘數法，合計剛好 total）；比例全是 0 回傳空的
static func _split(weights: Array, total: int) -> Array:
	var sum := 0.0
	for x: float in weights:
		sum += x
	if sum <= 0.0:
		return []
	var counts: Array = []
	var rems: Array = []
	var used := 0
	for x: float in weights:
		var exact: float = total * x / sum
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
	return counts


## 第 2 階兵照比例讓出 want 個名額給自己的第 1 階（升級樹上的前一階；沒有前一階的不換），最多讓出一半。直接改 ids、counts
static func _add_recruits(fac: Dictionary, ids: Array, counts: Array, want: int) -> void:
	var first := {}                            # 第幾列 → 它的第 1 階
	var second := 0
	for k in ids.size():
		if int(fac["troops"][ids[k]]["tier"]) != 2:
			continue
		var low := parents_of(fac, ids[k]).filter(func(p): return int(fac["troops"][p]["tier"]) == 1)
		if not low.is_empty():
			first[k] = low[0]
			second += counts[k]
	var from: Array = first.keys()
	var give := _split(from.map(func(k): return float(counts[k])), mini(want, second / 2))
	for g in range(give.size() - 1, -1, -1):   # 從後面插，前面的位置才不會跑掉；新兵排在自己那種第 2 階旁邊，站位不變
		if give[g] > 0:
			counts[from[g]] -= give[g]
			var at := ids.find(first[from[g]])
			if at >= 0:                        # 兩種第 2 階出自同一種新兵：併成一列
				counts[at] += give[g]
			else:
				ids.insert(from[g] + 1, first[from[g]])
				counts.insert(from[g] + 1, give[g])


## 誰可以升級成這個兵種（上一階）
static func parents_of(fac: Dictionary, troop_id: String) -> Array:
	var out: Array = []
	for tid in fac["order"]:
		if (fac["troops"][tid]["upgrades"] as Array).has(troop_id):
			out.append(tid)
	return out


## 兵種裝備的文字：「騎槍＋劍＋盾」，每人隨機的列出每一組與比例
static func equip_text(t: Dictionary) -> String:
	var kits := kits_of(t)
	if kits.is_empty():
		return str(UnitDefs.get_def(UnitDefs.index_of(str(t["loadout"])))["name"])
	var tot := 0
	for k in kits:
		tot += int(k.get("w", 1))
	var parts: Array[String] = []
	for k in kits:
		var n := ""
		if str(k.get("lance", "")) != "":
			n = str(WeaponDefs.by_id(str(k["lance"]))["name"]) + "＋"
		n += str(WeaponDefs.by_id(str(k["weapon"]))["name"])
		if str(k.get("shield", "none")) != "none":
			n += "＋" + str(UnitDefs.SHIELDS[str(k["shield"])]["name"])
		if str(k.get("sidearm", "")) != "":
			n += "（近身：%s）" % WeaponDefs.by_id(str(k["sidearm"]))["name"]
		if str(k.get("throw", "")) != "":
			var tw := WeaponDefs.by_id(str(k["throw"]))
			n += "＋%s×%d" % [tw["name"], int(tw["troop"]["ammo"]) * (1 + int(k.get("bags_add", 0)))]
		var mw := WeaponDefs.by_id(str(k["weapon"]))
		if mw.get("kind", "") == "bow" and int(mw.get("troop", {}).get("ammo", 0)) > 0:
			var bags := AMMO_BAGS_HIGH if (str(t["line"]) == "archer" and int(t["tier"]) >= AMMO_BAGS_TIER and not is_thrown(mw)) else 1
			bags += int(k.get("bags_add", 0))
			n += "×%d" % (int(mw["troop"]["ammo"]) * bags)
		if k.has("spent"):
			var sp: Dictionary = k["spent"]
			n += "（丟完：%s%s）" % [WeaponDefs.by_id(str(sp["weapon"]))["name"],
				("＋" + str(UnitDefs.SHIELDS[str(sp.get("shield", "none"))]["name"])) if str(sp.get("shield", "none")) != "none" else ""]
		if k.has("ranged"):
			var bw := WeaponDefs.by_id(str(k["ranged"]))
			n += "＋%s×%d" % [bw["name"], int(bw["troop"]["ammo"])]
		if k.has("close"):
			n += "（貼身：%s" % WeaponDefs.by_id(str(k["close"]["weapon"]))["name"]
			if str(k["close"].get("shield", "none")) != "none":
				n += "＋" + str(UnitDefs.SHIELDS[str(k["close"]["shield"])]["name"])
			n += "）"
		if kits.size() > 1:
			n += " %d%%" % roundi(100.0 * int(k.get("w", 1)) / tot)
		parts.append(n)
	return "｜".join(parts)


## 技能點數的文字：「近戰 4、步法 4」
static func skills_text(st: Dictionary) -> String:
	var a: Array[String] = []
	for d in CharacterStats.SKILLS:
		if d["id"] != "physique" and st["skills"].has(d["id"]):
			a.append("%s %d" % [d["name"], int(st["skills"][d["id"]])])
	return "、".join(a) if not a.is_empty() else "—"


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
	if t.has("lord_only"):
		extra += "\n只屬於：%s" % t["lord_only"]
	if t.has("origin"):
		extra += "\n起點：%s" % t["origin"]
	if t.has("snow"):
		extra += "\n雪地適應：%s" % snow_text(t["snow"])
	for tg in t.get("tags", []):
		extra += "\nAI：%s" % TAGS.get(tg, tg)
	var parents := parents_of(fac, troop_id)
	return "%s　%s線第 %d 階（%s）\n生命 ×%.2f（體魄 %d）　技能 %s\n熟練度 %s\n盔甲減傷 %d%%　武器 %s%s\n升級自：%s\n可升級：%s" % [
		t["name"], LINE_NAMES[t["line"]], int(t["tier"]), fac["tier_rules"][int(t["tier"])]["name"],
		st["hp_mult"], st["physique"], skills_text(st), "、".join(prof_txt) if not prof_txt.is_empty() else "0",
		roundi(float(d["armor_reduce"]) * 100.0), equip_text(t), extra,
		names.call(parents) if not parents.is_empty() else "—（起點兵種）", names.call(t["upgrades"])]


## 雪地適應的文字：「不受雪地減速、移動 +15%、放箭快 20%」
static func snow_text(sn: Dictionary) -> String:
	var a: Array[String] = ["不受雪地減速"]
	if float(sn.get("move", 1.0)) != 1.0:
		a.append("移動 %+d%%" % roundi((float(sn["move"]) - 1.0) * 100.0))
	if float(sn.get("atk", 1.0)) != 1.0:
		a.append("出手快 %d%%" % roundi((1.0 - float(sn["atk"])) * 100.0))
	if float(sn.get("shot", 1.0)) != 1.0:
		a.append("放箭快 %d%%" % roundi((1.0 - float(sn["shot"])) * 100.0))
	return "、".join(a)


## 整棵樹的文字（--scenario=troop_tree_test 印出來，方便貼給別人看）
static func dump(fac_id: String) -> String:
	var fac := faction(fac_id)
	var lines: Array[String] = ["【%s】" % fac["name"]]
	for line in LINES:
		lines.append("%s線" % LINE_NAMES[line])
		for tid in fac["order"]:
			var t: Dictionary = fac["troops"][tid]
			if t["line"] == line and is_start(t):
				_dump_node(fac, tid, 1, lines)
	return "\n".join(lines)


static func _dump_node(fac: Dictionary, tid: String, depth: int, lines: Array[String]) -> void:
	var t: Dictionary = fac["troops"][tid]
	var d := UnitDefs.get_def(UnitDefs.index_of(config_id(fac["id"], tid)))
	var st := stats_of(fac, t)
	# 顯示最高的熟練度與它的類別（C 國弓兵只覆寫弓的熟練度，跟階級的值不同）
	var pv := 0
	for k in st["prof"]:
		pv = maxi(pv, int(st["prof"][k]))
	var hi: Array[String] = []
	for k in st["prof"]:
		if pv > 0 and int(st["prof"][k]) == pv:
			hi.append(CharacterStats.class_name_of(k))
	lines.append("%sT%d %s　%s　盔甲 %d%%　生命 ×%.2f　熟練度 %d（%s）　技能 %s%s" % ["　　".repeat(depth), int(t["tier"]), t["name"],
		equip_text(t), roundi(float(d["armor_reduce"]) * 100.0),
		st["hp_mult"], pv, "、".join(hi) if not hi.is_empty() else "—", skills_text(st),
		("　雪地：" + snow_text(t["snow"])) if t.has("snow") else ""])
	for u in t["upgrades"]:
		_dump_node(fac, u, depth + 1, lines)
