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
##
## 以下欄位「尚未生效」：先把位置留好，數值與用法之後再決定（提案 2.1 的等級與熟練度）。
##   level         等級
##   melee_skill   近戰熟練度
##   bow_skill     弓箭熟練度
##   riding_skill  騎術熟練度
const ALL := [
	{"id": "infantry", "name": "步兵", "hp": 100.0, "walk": 3.0, "run": 4.2,
		"radius": 0.38, "height": 1.8, "spacing": 1.4, "mounted": false,
		"level": 1, "melee_skill": 0, "bow_skill": 0, "riding_skill": 0},
	{"id": "archer", "name": "弓兵", "hp": 70.0, "walk": 3.0, "run": 4.0,
		"radius": 0.38, "height": 1.8, "spacing": 1.4, "mounted": false,
		"level": 1, "melee_skill": 0, "bow_skill": 0, "riding_skill": 0},
	{"id": "cavalry", "name": "騎兵", "hp": 150.0, "walk": 5.0, "run": 9.5,
		"radius": 0.75, "height": 2.5, "spacing": 2.4, "mounted": true,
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
