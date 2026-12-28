class_name WorldSkills
extends RefCounted
## 玩家的隊伍技能（2026-12-28，只有五國地圖）：只影響大地圖，不加士兵的傷害、血量或任何戰場上的能力。數值都在這裡，全部暫定。
##
## 跟人物技能共用技能點，每升一級 1 點（Leo 2026-12-28）；戰場技能以後另外算。
## 等級與點數存在騎士那一份 CharacterStats，重新開局一起歸零。領主沒有這些技能，只有統率（WorldDefs.COMMAND）。

const MARCH_PER := 0.03          # 行軍：10 點 +30%，跟全騎兵的加成一樣
const SCOUT_PER := 0.10          # 斥侯：10 點看到 2 倍遠
const HEAL_PER := 0.10           # 醫術：10 點傷兵恢復快一倍
const SAVE_PER := 0.02           # 醫術：倒下的人多幾成變傷兵而不是陣亡；10 點 30% → 50%
const FOOD_PER := 0.04           # 後勤：10 點少吃 40%。帶得動的份數不變，所以也撐得更久
const SIEGE_PER := 0.05          # 工程：10 點圍城準備時間減半


## 現在用幾點：斥侯、醫術、後勤、工程有夥伴擔任職位時看那一位，不然看玩家自己（統率、行軍固定看玩家）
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


static func food_mult() -> float:
	return 1.0 - FOOD_PER * level("supply")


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
			return Lang.t("看得遠 {0}%", [roundi(SCOUT_PER * v * 100)])
		"medicine":
			return Lang.t("傷兵恢復快 {0}%，倒下的人 {1}% 救得回來", [roundi(HEAL_PER * v * 100), roundi((WorldDefs.WOUNDED_SHARE + SAVE_PER * v) * 100)])
		"supply":
			return Lang.t("糧食少吃 {0}%", [roundi(FOOD_PER * v * 100)])
		"engineering":
			return Lang.t("圍城準備時間少 {0}%", [roundi(SIEGE_PER * v * 100)])
	return ""


## 加一點，人物技能也從這裡加。回傳有沒有加成
static func spend(w: WorldState, id: String) -> bool:
	if not GameConfig.char_stats["knight"].spend_point(id):
		return false
	WorldCompanions.sync(w)                    # 自己變強了，自動排的職位可能換人；正在圍城時加工程也馬上算進去
	GameConfig.save_progress()
	return true
