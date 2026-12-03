class_name UnitDefs
extends RefCounted
## 士兵的「裝備」資料表（資料驅動，跟玩家的 WeaponDefs 分開）。
##
## 兵種（TroopDefs，scripts/battle/troop_defs.gd）決定身體：生命、速度、半徑、AI 類型（近戰／弓兵／騎兵）。
## 裝備分成四張表，再由「武器配置」（ALL）組起來：
##   WEAPONS  主武器（也放副武器）：攻擊距離、傷害、出手間隔、揮砍角度、反騎兵
##   SHIELDS  盾：擋近戰、擋箭、舉盾效果（"none" = 沒有盾）
##   ARMORS   盔甲（尚未生效）："none" = 沒穿；數值與傷害公式之後再決定
##   ALL      武器配置 = 主武器 + 盾 + 盔甲 + 副武器，屬於哪個兵種
## 每個配置只屬於一個兵種，所以「配置編號」同時也是士兵圖集的編號（畫面依它組圖）。
## 戰鬥程式只看 get_def() 攤平後的結果（欄位名稱跟以前一樣），所以拆表不會改變戰鬥。
##
## 攤平後的欄位（沒寫的用 DEFAULT）：
##   unit          屬於哪個兵種（0 步兵、1 弓兵、2 騎兵、3 劍盾兵［攻城戰守方專用］）
##   layer / anim  預渲染圖層與動作組（"swing" 揮砍、"thrust" 前刺、"heavy" 雙手重擊、"bow"）
##   shield        有沒有盾（畫面）；block = 正面近戰擋下機率；arrow_mult = 正面中箭的傷害倍率
##   reach         近戰攻擊距離（公尺）
##   dmg_min/max   每一擊的傷害範圍；cd_min/max = 出手間隔（秒）
##   arc_deg       揮砍角度：出手那一刻，正前方這個角度內、距離內的敵人都可能被砍到
##   max_targets   一擊最多命中幾人
##   accuracy      每個目標的命中率（代表閃避、擦過，沒有實際格擋動作前先用機率）
##   min_dist      目標比這更近：傷害 × close_mult；backoff = 會往後退拉開距離（長槍）
##   knock         擊退倍率
##   vs_cavalry    打騎兵的傷害倍率（長槍類較高）
##   charge_mult   騎兵衝撞的傷害倍率（騎槍較高）
##   guard_arrow   舉盾時，從舉盾方向（左右各 60° 內）射來的箭的傷害倍率（有盾的配置才有）
##   guard_block   舉盾時，從舉盾方向來的近戰被擋下的機率
##   guard_charge  舉盾時，從舉盾方向撞來的騎兵衝撞（傷害、擊退）倍率
##   set_spear     長槍迎擊倍率：騎兵從正面（面向左右各 60° 內）衝撞這個人時，騎兵反被槍刺中的傷害倍率（0 = 不會迎擊）
##   weapon_id / shield_id / armor_id / sidearm_id   組成這個配置的裝備（WEAPONS／SHIELDS／ARMORS 的 id，沒有副武器是 ""）
##   armor_def / armor_arrow / armor_speed           盔甲數值（尚未生效）
const DEFAULT := {
	"id": "?", "name": "?", "unit": 0, "layer": "sword", "anim": "swing", "shield": false,
	"block": 0.0, "arrow_mult": 1.0, "reach": 1.5, "dmg_min": 10.0, "dmg_max": 15.0,
	"cd_min": 1.2, "cd_max": 1.8, "arc_deg": 100.0, "max_targets": 2, "accuracy": 0.75,
	"min_dist": 0.0, "close_mult": 1.0, "backoff": false, "knock": 1.0, "vs_cavalry": 1.0,
	"charge_mult": 1.0, "hidden": false, "guard_arrow": 1.0, "guard_block": 0.0, "guard_charge": 1.0,
	"set_spear": 0.0,
}

## 武器（主武器與副武器共用這張表）。ranged = 遠程武器：近戰數值改用配置的副武器
const WEAPONS := {
	"spear": {"name": "長槍", "layer": "spear", "anim": "thrust",
		"reach": 2.1, "dmg_min": 9.0, "dmg_max": 14.0, "arc_deg": 30.0, "max_targets": 1,
		"min_dist": 1.0, "close_mult": 0.5, "backoff": true, "vs_cavalry": 1.3, "set_spear": 1.0},
	"sword": {"name": "劍", "layer": "sword", "anim": "swing",
		"reach": 1.5, "dmg_min": 10.0, "dmg_max": 15.0, "cd_min": 0.85, "cd_max": 1.25,
		"arc_deg": 110.0, "max_targets": 2},
	"pike": {"name": "雙手長槍", "layer": "spear", "anim": "thrust",
		"reach": 2.5, "dmg_min": 11.0, "dmg_max": 16.0, "arc_deg": 30.0, "max_targets": 1,
		"min_dist": 1.1, "close_mult": 0.5, "backoff": true, "vs_cavalry": 1.8, "set_spear": 1.4},
	# 大劍：大範圍重擊；目前沒有反騎兵（vs_cavalry 1、不迎擊），提案 3.2 之後再決定
	"greatsword": {"name": "大劍", "layer": "greatsword", "anim": "heavy",
		"reach": 2.0, "dmg_min": 15.0, "dmg_max": 21.0, "cd_min": 1.6, "cd_max": 2.2,
		"arc_deg": 160.0, "max_targets": 3, "knock": 1.3},
	"axe_2h": {"name": "雙手斧", "layer": "axe_ts", "anim": "heavy",
		"reach": 1.7, "dmg_min": 17.0, "dmg_max": 24.0, "cd_min": 1.7, "cd_max": 2.3,
		"arc_deg": 140.0, "max_targets": 2, "knock": 1.4},
	"mace_2h": {"name": "雙手錘", "layer": "mace_ts", "anim": "heavy",
		"reach": 1.6, "dmg_min": 13.0, "dmg_max": 19.0, "cd_min": 1.6, "cd_max": 2.2,
		"arc_deg": 130.0, "max_targets": 2, "knock": 3.0},
	# 弓：放箭的數值目前在 BattleManager 的 ARROW_* 常數；近身時用副武器
	"bow": {"name": "弓", "layer": "bow", "anim": "bow", "ranged": true},
	# 短刀：弓兵的副武器（以前寫成「弓身與短刀」），傷害約步兵一半
	"dagger": {"name": "短刀", "layer": "sword", "anim": "swing",
		"reach": 1.4, "dmg_min": 5.0, "dmg_max": 8.0, "arc_deg": 90.0, "max_targets": 1},
	"lance": {"name": "騎槍", "layer": "spear", "anim": "thrust",
		"reach": 2.0, "dmg_min": 11.0, "dmg_max": 16.0, "arc_deg": 40.0, "max_targets": 1, "charge_mult": 1.3},
	# 騎兵的劍：馬上揮砍，距離比步兵的劍長
	"cav_sword": {"name": "騎兵劍", "layer": "sword", "anim": "swing",
		"reach": 1.9, "dmg_min": 11.0, "dmg_max": 16.0, "cd_min": 0.9, "cd_max": 1.3,
		"arc_deg": 110.0, "max_targets": 2},
}

## 盾。目前同一面盾配不同武器的數值不一樣（例：配長槍時單手撐槍，擋得比配劍少），先照舊分開寫
const SHIELDS := {
	"none": {"name": "無", "shield": false},
	"inf_spear": {"name": "步兵盾（配長槍）", "shield": true,
		"block": 0.15, "arrow_mult": 0.75, "guard_arrow": 0.3, "guard_block": 0.45, "guard_charge": 0.5},
	"inf_sword": {"name": "步兵盾（配劍）", "shield": true,
		"block": 0.3, "arrow_mult": 0.6, "guard_arrow": 0.2, "guard_block": 0.6, "guard_charge": 0.45},
	"cav_lance": {"name": "騎兵盾（配騎槍）", "shield": true,
		"block": 0.15, "arrow_mult": 0.75, "guard_arrow": 0.35, "guard_block": 0.4, "guard_charge": 0.7},
	"cav_sword": {"name": "騎兵盾（配劍）", "shield": true,
		"block": 0.3, "arrow_mult": 0.6, "guard_arrow": 0.25, "guard_block": 0.55, "guard_charge": 0.7},
	# 攻城戰專用（沿用攻城平衡版本）
	"siege_plain": {"name": "盾（攻城，不擋）", "shield": true},
	"siege_guard": {"name": "劍盾兵的盾（攻城）", "shield": true, "block": 0.4, "arrow_mult": 0.5},
}

## 盔甲（尚未生效：戰鬥程式還沒讀這些數值）
##   armor_def    近戰減傷（0～1）
##   armor_arrow  箭傷減傷（0～1）
##   armor_speed  移動速度倍率（重甲會變慢）
const ARMORS := {
	"none": {"name": "無甲", "armor_def": 0.0, "armor_arrow": 0.0, "armor_speed": 1.0},
}

## 武器配置：weapon 主武器、shield 盾、armor 盔甲、sidearm 副武器（"" = 沒有）、over = 只給這個配置的數值覆寫
const ALL := [
	# --- 步兵 ---
	{"id": "spear_shield", "name": "長槍＋盾", "unit": 0, "weapon": "spear", "shield": "inf_spear", "armor": "none", "sidearm": ""},
	{"id": "sword_shield", "name": "劍＋盾", "unit": 0, "weapon": "sword", "shield": "inf_sword", "armor": "none", "sidearm": ""},
	{"id": "pike", "name": "雙手長槍", "unit": 0, "weapon": "pike", "shield": "none", "armor": "none", "sidearm": ""},
	{"id": "greatsword", "name": "大劍", "unit": 0, "weapon": "greatsword", "shield": "none", "armor": "none", "sidearm": ""},
	{"id": "axe_2h", "name": "雙手斧", "unit": 0, "weapon": "axe_2h", "shield": "none", "armor": "none", "sidearm": ""},
	{"id": "mace_2h", "name": "雙手錘", "unit": 0, "weapon": "mace_2h", "shield": "none", "armor": "none", "sidearm": ""},
	# --- 弓兵（6 公尺外放箭；2.2 公尺內用副武器短刀） ---
	{"id": "bow", "name": "弓", "unit": 1, "weapon": "bow", "shield": "none", "armor": "none", "sidearm": "dagger"},
	# --- 騎兵 ---
	{"id": "lance", "name": "騎槍＋盾", "unit": 2, "weapon": "lance", "shield": "cav_lance", "armor": "none", "sidearm": ""},
	{"id": "cav_sword", "name": "劍＋盾", "unit": 2, "weapon": "cav_sword", "shield": "cav_sword", "armor": "none", "sidearm": ""},
	# --- 攻城戰專用（hidden：不出現在選單）：沿用攻城平衡版本的數值，長槍兵與騎兵的盾不擋 ---
	{"id": "siege_spear", "name": "長槍＋盾（攻城）", "unit": 0, "weapon": "spear", "shield": "siege_plain", "armor": "none", "sidearm": "",
		"hidden": true, "over": {"vs_cavalry": 1.0, "set_spear": 0.0}},
	{"id": "siege_lance", "name": "騎槍＋盾（攻城）", "unit": 2, "weapon": "lance", "shield": "siege_plain", "armor": "none", "sidearm": "",
		"hidden": true, "over": {"charge_mult": 1.0}},
	# --- 攻城戰守方的劍盾兵（數值沿用攻城平衡版本） ---
	{"id": "siege_sword_shield", "name": "劍盾兵", "unit": 3, "weapon": "sword", "shield": "siege_guard", "armor": "none", "sidearm": "",
		"hidden": true, "over": {"max_targets": 1}},
]

## 只描述武器本身、不影響近戰數值的欄位（副武器攤平時略過）
const _WEAPON_ONLY := ["name", "layer", "anim", "ranged"]


## 把一個配置攤平成戰鬥程式用的欄位：DEFAULT ← 副武器（遠程武器的近戰）← 主武器 ← 盾 ← 盔甲 ← 覆寫
static func _flatten(c: Dictionary) -> Dictionary:
	var r: Dictionary = DEFAULT.duplicate()
	var w: Dictionary = WEAPONS[c["weapon"]]
	var side: String = c.get("sidearm", "")
	if side != "" and w.get("ranged", false):
		for k in WEAPONS[side]:
			if not k in _WEAPON_ONLY:
				r[k] = WEAPONS[side][k]
	for k in w:
		if k != "name" and k != "ranged":
			r[k] = w[k]
	for k in SHIELDS[c["shield"]]:
		if k != "name":
			r[k] = SHIELDS[c["shield"]][k]
	for k in ARMORS[c["armor"]]:
		if k != "name":
			r[k] = ARMORS[c["armor"]][k]
	r.merge(c.get("over", {}), true)
	r["id"] = c["id"]
	r["name"] = c["name"]
	r["unit"] = c["unit"]
	r["hidden"] = c.get("hidden", false)
	r["weapon_id"] = c["weapon"]
	r["shield_id"] = c["shield"]
	r["armor_id"] = c["armor"]
	r["sidearm_id"] = side
	return r


static var _resolved: Array = []


static func count() -> int:
	return ALL.size()


static func get_def(i: int) -> Dictionary:
	if _resolved.is_empty():
		for c in ALL:
			_resolved.append(_flatten(c))
	return _resolved[clampi(i, 0, ALL.size() - 1)]


static func index_of(id: String) -> int:
	for i in ALL.size():
		if ALL[i]["id"] == id:
			return i
	return -1


## 這個兵種可以選的配置（編號）。劍盾兵是攻城戰專用，不出現在選單裡
static func options_for(unit: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	for i in ALL.size():
		if int(ALL[i]["unit"]) == unit and not ALL[i].get("hidden", false):
			out.append(i)
	return out


## 攻城戰的預設配置（保留攻城平衡時的數值）
static func siege_default_for(unit: int) -> int:
	match unit:
		0:
			return index_of("siege_spear")
		2:
			return index_of("siege_lance")
	return default_for(unit)


## 兵種的預設配置（沿用改版前的裝備：步兵長槍盾、弓兵弓、騎兵騎槍盾、劍盾兵）
static func default_for(unit: int) -> int:
	match unit:
		1:
			return index_of("bow")
		2:
			return index_of("lance")
		3:
			return index_of("siege_sword_shield")
	return index_of("spear_shield")


## 配置 id 轉編號；找不到或不屬於該兵種時退回該兵種的預設
static func resolve(id: String, unit: int) -> int:
	var i := index_of(id)
	if i < 0 or int(ALL[i]["unit"]) != unit or ALL[i].get("hidden", false):
		return default_for(unit)
	return i
