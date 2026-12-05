class_name TroopDefs
extends RefCounted
## 兵種表（資料驅動）：兵種決定「身體」，手上拿什麼由 UnitDefs 的武器配置決定。
##
## 編號 = BattleManager.UnitType（0 步兵、1 弓兵、2 騎兵、3 劍盾兵［攻城戰守方專用］）。
## BattleManager 開頭的 U_HP、U_WALK 等陣列都是從這張表取出來的，改數值只要改這裡。
##
## 欄位：
##   name      顯示名稱
##   hp        生命
##   walk/run  走路、跑步速度（m/s；騎兵是馬的速度）
##   radius    碰撞半徑（公尺）；height = 身高（判斷箭有沒有射中）；spacing = 隊形間距
##   mounted   騎在馬上（目前只是標示，騎兵的行為仍看兵種編號）
##   horse     騎的馬（HORSES 的 id；"" = 步行）。馬有自己的血量（Phase 4，2026-12-04）：
##             打到騎兵的攻擊有一定機率打在馬身上（BattleManager 的 HORSE_HIT_*），馬死了騎士摔下來變步兵、短暫倒地，
##             拿原本的武器繼續打（UnitDefs 配置的 dismount）。
##   rider_hp  有馬時騎士自己的生命（馬另算）；沒馬血量時（--no-horse-hp、攻城戰）照舊用 hp = 人馬一條血
##
## 熟練度（2026-12-03 Leo 決定：只加快出手速度、增加一些傷害，不影響命中與格擋）：
##   melee_skill   近戰熟練度：近戰出手間隔 × skill_cd_mult、傷害 × skill_dmg_mult（弓兵的副武器也算）
##   bow_skill     弓箭熟練度：箭的傷害 × skill_dmg_mult（射速要改 C++，之後再接）
## 目前所有兵種都是 0（= 跟以前完全一樣）；之後兵種升級樹再給數值。
##
## 以下欄位「尚未生效」：
##   level         等級
##   riding_skill  騎術熟練度
##
## 每 1 點熟練度：出手間隔縮短 SKILL_CD_PER、傷害增加 SKILL_DMG_PER（暫定，100 點 = 快 20%、傷害 +30%）
const SKILL_CD_PER := 0.002
const SKILL_DMG_PER := 0.003

## 馬（Phase 4）：hp 生命、armor_reduce 馬鎧減傷（0～UnitDefs.ARMOR_CAP；目前都沒有馬鎧）。
## 之後 Phase 5（空馬、重新上馬）也從這張表取：騎士死了但馬還活著時，馬的剩餘血量留在 BattleManager.horse_hp（還沒做空馬）
const HORSES := {
	"warhorse": {"name": "戰馬", "hp": 90.0, "armor_reduce": 0.0},
}

const ALL := [
	{"id": "infantry", "name": "步兵", "hp": 100.0, "walk": 3.0, "run": 4.2,
		"radius": 0.38, "height": 1.8, "spacing": 1.4, "mounted": false,
		"level": 1, "melee_skill": 0, "bow_skill": 0, "riding_skill": 0},
	{"id": "archer", "name": "弓兵", "hp": 70.0, "walk": 3.0, "run": 4.0,
		"radius": 0.38, "height": 1.8, "spacing": 1.4, "mounted": false,
		"level": 1, "melee_skill": 0, "bow_skill": 0, "riding_skill": 0},
	{"id": "cavalry", "name": "騎兵", "hp": 150.0, "walk": 5.0, "run": 9.5,
		"radius": 0.75, "height": 2.5, "spacing": 2.4, "mounted": true, "horse": "warhorse", "rider_hp": 80.0,
		"level": 1, "melee_skill": 0, "bow_skill": 0, "riding_skill": 0},
	# 劍盾兵：目前只有攻城戰守方用
	{"id": "swordsman", "name": "劍盾兵", "hp": 100.0, "walk": 3.0, "run": 4.2,
		"radius": 0.38, "height": 1.8, "spacing": 1.4, "mounted": false,
		"level": 1, "melee_skill": 0, "bow_skill": 0, "riding_skill": 0},
]


static func count() -> int:
	return ALL.size()


static func get_def(unit: int) -> Dictionary:
	return ALL[clampi(unit, 0, ALL.size() - 1)]


## 取出某個欄位、依兵種編號排成一列（BattleManager 的 U_* 陣列）
static func column(key: String) -> Array:
	var out := []
	for d in ALL:
		out.append(d[key])
	return out


## 兵種騎的馬（沒有馬是空字典）
static func horse_of(unit: int) -> Dictionary:
	return HORSES.get(get_def(unit).get("horse", ""), {})


## 熟練度換算成出手間隔倍率（熟練度 0 = 1.0）
static func skill_cd_mult(skill: float) -> float:
	return 1.0 - SKILL_CD_PER * skill


## 熟練度換算成傷害倍率（熟練度 0 = 1.0）
static func skill_dmg_mult(skill: float) -> float:
	return 1.0 + SKILL_DMG_PER * skill
