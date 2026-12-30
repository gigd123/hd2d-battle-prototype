class_name WorldSkills
extends RefCounted
## 玩家的隊伍技能（2026-12-28，只有五國地圖）：只影響大地圖，不加士兵的傷害、血量或任何戰場上的能力。數值都在這裡，全部暫定。
##
## 跟人物技能共用技能點，每升一級 1 點（Leo 2026-12-28）；戰場技能以後另外算。
## 等級與點數存在騎士那一份 CharacterStats，重新開局一起歸零。領主沒有這些技能，只有統率（WorldDefs.COMMAND）。

const MARCH_PER := 0.02          # 行軍：10 點 +20%
const SCOUT_PER := 0.03          # 斥侯：10 點看遠 30%
## 斥侯幾點起看得出別國軍隊的：兵種比例、準確人數、往哪裡去。更低只看得到大約人數（Leo 2026-12-29）
const SCOUT_MIX := 3
const SCOUT_COUNT := 6
const SCOUT_GOAL := 10
## 大約人數的分段：落在哪一段就寫「約 100～150」
const BANDS := [1, 10, 20, 30, 50, 75, 100, 150, 200, 300, 400, 500, 700, 1000, 1500, 2000]
## 生存：在野外（不在據點裡）派人狩獵採集，每點少消耗幾成糧食；順序同 BattleTerrain.Type（平原、丘陵、森林、河谷、雪地）。跟後勤相加
const WILD_PER := [0.01, 0.02, 0.03, 0.03, 0.01]
const HEAL_PER := 0.10           # 醫術：10 點傷兵恢復快一倍
const SAVE_PER := 0.02           # 醫術：倒下的人多幾成變傷兵而不是陣亡；10 點 30% → 50%
const FOOD_PER := 0.04           # 後勤：10 點少消耗 40%，在哪裡都有效。帶得動的份數不變，所以也撐得更久
const SIEGE_PER := 0.075         # 工程：10 點圍城準備時間少 75%（Leo 2026-12-30）；另外解鎖攻城武器，見 WorldSiege.ENGINES
## 工程幾點解鎖什麼，要跟 WorldSiege.ENGINES 一致
const SIEGE_UNLOCK := [[3, "攻城塔"], [7, "投石機"], [10, "兩座攻城塔"]]


## 現在用幾點：斥侯、醫術、後勤、工程有夥伴擔任職位時看那一位，不然看玩家自己（統率、行軍、生存固定看玩家）
static func level(id: String) -> int:
	if not WorldEco.on():
		return 0
	var mate := WorldCompanions.helper(id)
	return mate if mate >= 0 else GameConfig.char_stats["knight"].skill(id)


## 部隊上限多幾人
static func command_men() -> int:
	return level("command") * CharacterStats.COMMAND_PER


static func speed_mult() -> float:
	return 1.0 + MARCH_PER * level("march")


static func sight_mult() -> float:
	return 1.0 + SCOUT_PER * level("scouting")


static func heal_mult() -> float:
	return 1.0 + HEAL_PER * level("medicine")


## 倒下的士兵有多少變傷兵，其餘陣亡
static func wounded_share() -> float:
	return WorldDefs.WOUNDED_SHARE + SAVE_PER * level("medicine")


## 糧食消耗的倍率：後勤到處有效，生存只在野外、看腳下的地形
static func food_mult(me: Dictionary) -> float:
	var wild: float = WILD_PER[WorldDefs.terrain_at(me["pos"])] if me["inside"] == "" else 0.0
	return 1.0 - FOOD_PER * level("supply") - wild * level("survival")


# ---------------------------------------------------------------------------
# 斥侯：看得出別國軍隊多少事
# ---------------------------------------------------------------------------
## 看得出這支軍隊的某件事嗎（need = SCOUT_*）。自己國家的、沒有經濟的地圖都看得出來
static func knows(w: WorldState, p: Dictionary, need: int) -> bool:
	return not WorldEco.on() or p["nation"] == w.player()["nation"] or level("scouting") >= need


## 幾人：準確的數字，或「約 100～150」
static func men_text(w: WorldState, p: Dictionary) -> String:
	var n := WorldState.count(p, "n")
	if n <= 0 or knows(w, p, SCOUT_COUNT):
		return str(n)
	for i in range(BANDS.size() - 1, 0, -1):
		if n >= BANDS[i - 1]:
			return Lang.t("約 {0}～{1}", [BANDS[i - 1], BANDS[i]])
	return str(n)


## 三種兵各佔幾成，四捨五入到 10%
static func mix_text(p: Dictionary) -> String:
	var by := WorldState.by_unit(p)
	var out: Array[String] = []
	for u in 3:
		var share := roundi(10.0 * by[u] / maxf(WorldState.count(p, "n"), 1.0)) * 10
		if share > 0:
			out.append(Lang.t("{0} {1}%", [["步兵", "弓兵", "騎兵"][u], share]))
	return "、".join(out)


## 往哪個方向走、可能要去哪裡；沒在走是空的
static func heading_text(w: WorldState, p: Dictionary) -> String:
	var go: Dictionary = p["go"]
	if go["kind"] == "" or p["fight"] != "":
		return ""
	if go["kind"] == "party" and go["id"] == WorldDefs.PLAYER:
		return "正朝你過來"
	var to: Vector2 = go["at"]
	if go["kind"] == "party" and not w.party(go["id"]).is_empty():
		to = w.party(go["id"])["pos"]
	var side := wrapi(roundi((to - p["pos"]).angle() / (PI / 4.0)), 0, 8)
	var dir: String = ["東", "東南", "南", "西南", "西", "西北", "北", "東北"][side]
	match go["kind"]:
		"town":
			return Lang.t("往{0}走，可能要去{1}", [dir, WorldDefs.settlement(go["id"])["name"]])
		"party":
			if not w.party(go["id"]).is_empty():
				return Lang.t("往{0}走，可能在追{1}", [dir, w.party(go["id"])["name"]])
	return Lang.t("往{0}走", [dir])


static func prep_mult() -> float:
	return 1.0 - SIEGE_PER * level("engineering")


## 第 v 點的效果，一句話
static func effect(id: String, v: int) -> String:
	match id:
		"command":
			return Lang.t("部隊上限 +{0} 人", [CharacterStats.COMMAND_PER * v])
		"march":
			return Lang.t("走路快 {0}%", [roundi(MARCH_PER * v * 100)])
		"scouting":
			return Lang.t("看得遠 {0}%；{1}", [roundi(SCOUT_PER * v * 100), "還看得出別國軍隊往哪裡去" if v >= SCOUT_GOAL else "看得出別國軍隊的準確人數" if v >= SCOUT_COUNT
				else "看得出別國軍隊的兵種比例" if v >= SCOUT_MIX else "別國軍隊只看得到大約人數"])
		"survival":
			return Lang.t("野外狩獵採集，糧食消耗減少：森林、河谷 {0}%，丘陵 {1}%，平原、雪地 {2}%",
				[2, 1, 0].map(func(t): return roundi(WILD_PER[t] * v * 100)))
		"medicine":
			return Lang.t("傷兵恢復快 {0}%，倒下的人 {1}% 救得回來", [roundi(HEAL_PER * v * 100), roundi((WorldDefs.WOUNDED_SHARE + SAVE_PER * v) * 100)])
		"supply":
			return Lang.t("糧食消耗減少 {0}%", [roundi(FOOD_PER * v * 100)])
		"engineering":
			var got: Array = SIEGE_UNLOCK.filter(func(u): return v >= u[0]).map(func(u): return u[1])
			var next: Array = SIEGE_UNLOCK.filter(func(u): return v < u[0])
			return Lang.t("圍城準備時間少 {0}%", ["%.1f" % (SIEGE_PER * v * 100) if v % 2 else str(roundi(SIEGE_PER * v * 100))]) + (Lang.t("；已解鎖{0}", [Lang.list(got)]) if not got.is_empty() else "") \
				+ (Lang.t("（{0} 點解鎖{1}）", next[0]) if not next.is_empty() else "")
	return ""


## 加一點，人物技能也從這裡加。回傳有沒有加成
static func spend(w: WorldState, id: String) -> bool:
	if not GameConfig.char_stats["knight"].spend_point(id):
		return false
	WorldCompanions.sync(w)                    # 自己變強了，自動排的職位可能換人；正在圍城時加工程也馬上算進去
	GameConfig.save_progress()
	return true
