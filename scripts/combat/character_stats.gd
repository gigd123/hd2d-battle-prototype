class_name CharacterStats
extends RefCounted
## 人物技能點數與武器熟練度（2026-12-08 第一版，數值等試玩調）。
##
## 適用：玩家（騎士）、英雄、領主 NPC；一般士兵（兵種升級樹）也用同一套公式，點數依階級固定給（TroopTree.TIER_RULES）。
## 全部是 0 時，所有倍率剛好 1.0（＝跟改版前完全一樣）。
##
## 分工（避免加成疊來疊去）：
##   人物技能   管「數值量」：速度、血量、盾耐久、傷害
##   熟練度     只管「時間」：出手（蓄力、揮出、收招）快多少；弓是拉弓與放箭後的收招。不加傷害、不加格擋（Leo 2026-12-08）
##
## 人物技能（每項 0～SKILL_MAX 點）：
##   run      跑速   步行與奔跑速度 +RUN_PER／點
##   riding   騎術   騎馬時馬的速度 +RIDE_PER／點（快步、全速都算；衝撞傷害本來就看速度，所以也會變痛一點）
##   archery  弓術   弓箭傷害 +BOW_DMG_PER／點、箭速 +BOW_SPEED_PER／點（箭飛得快＝拋物線比較平、比較準）。弩不吃弓術
##   throwing 投擲   投擲武器（投矛）傷害 +THROW_DMG_PER／點、飛行速度 +THROW_SPEED_PER／點（2026-12-13 Leo 加；投矛不吃弓術）
##   physique 體魄   最大生命 +HP_PER／點
##   shield   盾防   盾牌耐久 +SHIELD_HP_PER／點、舉盾可擋的角度每點 +SHIELD_ANGLE_PER 度（武器格擋不算）
##   power    強擊   所有近戰武器傷害 +POWER_PER／點（猛擊技能不算）。跟指揮官戰士型的傷害倍率共用上限 MELEE_BONUS_CAP
##
## 武器熟練度（每類 0～PROF_MAX）：動作時間 × (1 − PROF_SPEED_PER × 熟練度)
##   one_hand 單手｜two_hand 雙手｜polearm 長桿｜bow 弓｜crossbow 弩（目前還沒有弩，先留欄位）
##   武器屬於哪一類看 WeaponDefs 的 "prof" 欄位

const SKILL_MAX := 10
const PROF_MAX := 120          # 2026-12-13：100 → 120（精銳狂戰士 120）
const PROF_STEP := 10

const RUN_PER := 0.015          # 10 點：步行 5.0 → 5.75、奔跑 8.5 → 9.8 m/s
const RIDE_PER := 0.015         # 10 點：全速 16.8 → 19.3 m/s
const BOW_DMG_PER := 0.03       # 10 點：+30%
const BOW_SPEED_PER := 0.025    # 10 點：箭速 +25%
const THROW_DMG_PER := 0.03     # 10 點：+30%（比照弓術）
const THROW_SPEED_PER := 0.025  # 10 點：+25%
const HP_PER := 0.04            # 10 點：騎士 250 → 350、孤鴻 400 → 560
const SHIELD_HP_PER := 0.06     # 10 點：盾 120 → 192
const SHIELD_ANGLE_PER := 1.5   # 10 點：75° → 90°
const POWER_PER := 0.03         # 10 點：近戰 +30%（騎砍式每點 +3%）
## 強擊＋指揮官戰士型（×1.2）合計最多 +40%：滿點強擊再加戰士型是 1.4，不是 1.3 × 1.2 = 1.56
const MELEE_BONUS_CAP := 0.4
const PROF_SPEED_PER := 0.0015  # 100：動作時間 ×0.85（快 15%）；120：×0.82

const SKILLS := [
	{"id": "run", "name": "跑速"},
	{"id": "riding", "name": "騎術"},
	{"id": "archery", "name": "弓術"},
	{"id": "throwing", "name": "投擲"},
	{"id": "physique", "name": "體魄"},
	{"id": "shield", "name": "盾防"},
	{"id": "power", "name": "強擊"},
]
const PROFS := [
	{"id": "one_hand", "name": "單手"},
	{"id": "two_hand", "name": "雙手"},
	{"id": "polearm", "name": "長桿"},
	{"id": "bow", "name": "弓"},
	{"id": "crossbow", "name": "弩"},
]

## 角色配置（之後各英雄、領主各一筆）。目前全部 0 ＝ 跟改版前一樣
const PROFILES := {
	"knight": {"skills": {}, "prof": {}},     # 玩家
	"guhong": {"skills": {}, "prof": {}},     # 英雄孤鴻
	"lord": {"skills": {}, "prof": {}},       # 電腦主將（目前只吃體魄）
}

var skills := {}
var prof := {}


static func from_profile(id: String) -> CharacterStats:
	var s := CharacterStats.new()
	var p: Dictionary = PROFILES.get(id, {})
	for d in SKILLS:
		s.skills[d["id"]] = int(p.get("skills", {}).get(d["id"], 0))
	for d in PROFS:
		s.prof[d["id"]] = int(p.get("prof", {}).get(d["id"], 0))
	return s


func skill(id: String) -> int:
	return int(skills.get(id, 0))


func set_skill(id: String, v: int) -> void:
	skills[id] = clampi(v, 0, SKILL_MAX)


func set_prof(id: String, v: int) -> void:
	prof[id] = clampi(v, 0, PROF_MAX)


func total_points() -> int:
	var n := 0
	for d in SKILLS:
		n += skill(d["id"])
	return n


func run_mult() -> float:
	return 1.0 + RUN_PER * skill("run")


func ride_mult() -> float:
	return 1.0 + RIDE_PER * skill("riding")


func bow_dmg_mult() -> float:
	return 1.0 + BOW_DMG_PER * skill("archery")


func arrow_speed_mult() -> float:
	return 1.0 + BOW_SPEED_PER * skill("archery")


func throw_dmg_mult() -> float:
	return 1.0 + THROW_DMG_PER * skill("throwing")


func throw_speed_mult() -> float:
	return 1.0 + THROW_SPEED_PER * skill("throwing")


func hp_mult() -> float:
	return 1.0 + HP_PER * skill("physique")


func shield_hp_mult() -> float:
	return 1.0 + SHIELD_HP_PER * skill("shield")


func shield_angle_bonus() -> float:
	return SHIELD_ANGLE_PER * skill("shield")


## 強擊的加成（不含倍率的 1）
func power_bonus() -> float:
	return POWER_PER * skill("power")


## 近戰傷害倍率：強擊＋其他加成（other_mult，例如戰士型 1.2）合計不超過 MELEE_BONUS_CAP
func melee_mult(other_mult := 1.0) -> float:
	if power_bonus() <= 0.0:
		return other_mult        # 沒點強擊：跟改版前一樣，只有戰士型自己的倍率（它有自己的上限 CAP_PLAYER_DMG）
	return 1.0 + minf(power_bonus() + (other_mult - 1.0), MELEE_BONUS_CAP)


## 這把武器的動作時間倍率（熟練度 0 = 1.0）
func time_mult(wdef: Dictionary) -> float:
	return prof_time_mult(float(prof.get(weapon_class(wdef), 0)))


static func prof_time_mult(p: float) -> float:
	return 1.0 - PROF_SPEED_PER * clampf(p, 0.0, PROF_MAX)


static func weapon_class(wdef: Dictionary) -> String:
	return String(wdef.get("prof", "one_hand"))


static func class_name_of(cls: String) -> String:
	for d in PROFS:
		if d["id"] == cls:
			return d["name"]
	return cls


## 一行效果說明（測試選單用）
func skill_effect(id: String) -> String:
	var v := skill(id)
	match id:
		"run":
			return "步行／奔跑速度 +%d%%" % roundi(RUN_PER * v * 100)
		"riding":
			return "馬速 +%d%%" % roundi(RIDE_PER * v * 100)
		"archery":
			return "弓箭傷害 +%d%%、箭速 +%d%%" % [roundi(BOW_DMG_PER * v * 100), roundi(BOW_SPEED_PER * v * 100)]
		"physique":
			return "最大生命 +%d%%" % roundi(HP_PER * v * 100)
		"shield":
			return "盾耐久 +%d%%、可擋角度 +%.1f°" % [roundi(SHIELD_HP_PER * v * 100), SHIELD_ANGLE_PER * v]
		"power":
			return "近戰傷害 +%d%%（跟戰士型合計最多 +%d%%）" % [roundi(POWER_PER * v * 100), roundi(MELEE_BONUS_CAP * 100)]
	return ""


func prof_effect(id: String) -> String:
	var v := float(prof.get(id, 0))
	var pct := roundi((1.0 - prof_time_mult(v)) * 100)
	if id == "crossbow":
		return "裝填快 %d%%（還沒有弩）" % pct
	if id == "bow":
		return "拉弓與收招快 %d%%" % pct
	return "出手快 %d%%" % pct


## 文字格式 "run:5,power:10"（啟動參數 --skills= / --prof= 用）
func apply_text(txt: String, is_prof: bool) -> void:
	for part in txt.split(",", false):
		var kv := part.split(":")
		if kv.size() != 2:
			continue
		if is_prof:
			set_prof(kv[0].strip_edges(), int(kv[1]))
		else:
			set_skill(kv[0].strip_edges(), int(kv[1]))
