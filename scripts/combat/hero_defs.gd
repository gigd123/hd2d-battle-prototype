class_name HeroDefs
extends RefCounted
## 玩家可切換操控的英雄（原創角色）。外型在 tools/sprite_baker/hero_parts.gd（烘焙設定 configs/hd_hero.json），
## 武器資料沿用 WeaponDefs 的欄位格式（沒寫的欄位用 WeaponDefs.DEFAULT），之後要併進共用武器表時可以原樣搬過去。
##
## 英雄武器多兩個欄位：
##   combo       連段：依序出哪種招式（"swing" 橫掃｜"thrust" 突刺），連按時循環；停手超過 COMBO_RESET 秒從頭開始
##   thrust      突刺招式要覆寫的欄位（其餘沿用武器本身）；奔跑中（按住 Shift 往前）出手一律是突刺
## 英雄只影響玩家自己，不改任何士兵數值。

const COMBO_RESET := 0.6

const HERO := {
	"id": "guhong",
	"name": "凌鎮嶽",
	"epithet": "「孤鴻」",       # 稱號（Leo 2026-12-27 定名），全名寫成「孤鴻」凌鎮嶽，見 full_name()
	"title": "「孤鴻」凌鎮嶽・孤鴻斬",
	"art": "hero",              # 戰場（戴盔）的圖集 art/hd/hero；舊畫面 art/baked/hero
	"art_bare": "hero_bare",    # 城鎮裡不戴盔的圖集，只有站、走、跑、騎馬
	"style": "charger",         # 戰鬥風格（HeroStyles）：衝陣。之後孤鴻當電腦英雄時照這個行動；玩家操控時配點頁可套用建議配點
	"max_hp": 400.0,
	"walk_speed": 5.0,
	"run_speed": 8.8,
	"weapon": {
		"id": "guhong_zhan", "name": "孤鴻斬", "prof": "two_hand", "layer": "guhong_zhan", "kind": "swing", "anim": "heavy", "hands": 2,
		"shield": false, "block": "weapon", "block_reduce": 0.7, "block_angle_deg": 65.0,
		# 孤鴻斬＝雙手重型斬馬刀（2026-12-24 換掉方天畫戟）。Leo 同意攻擊距離照刀長縮短、
		# 熟練度改雙手：橫掃 2.9 → 2.3（騎馬 3.3 → 2.7）、突刺 3.3 → 2.6（3.7 → 3.0）；傷害、速度、人數照舊
		# 大範圍橫掃：掃過 220°、一次最多 7 人、擊退強；太貼身使不開（傷害打折）
		"reach_foot": 2.3, "reach_mounted": 2.7, "damage": 34.0, "speed_damage": 3.6,
		"windup": 0.26, "swing": 0.24, "recover": 0.32, "arc_deg": 220.0, "max_targets": 7,
		"knockback": 1.7, "min_dist": 0.9, "close_mult": 0.6, "attack_move": 0.45,
		# 破盾：橫掃算重型揮斬兵器（中高、像大劍）；突刺跟長槍一樣普通
		"shield_dmg": 1.3, "break_dmg": 0.5, "break_react": "heavy",
		"combo": ["swing", "swing", "thrust"],
		# 突刺：出手快、刺得遠、最多穿 2 人，不會像長槍那樣貼身卡住
		"thrust": {
			"kind": "thrust", "anim": "thrust", "reach_foot": 2.6, "reach_mounted": 3.0,
			"damage": 30.0, "speed_damage": 4.5, "windup": 0.16, "swing": 0.14, "recover": 0.26,
			"max_targets": 2, "knockback": 1.2, "min_dist": 0.0, "close_mult": 1.0, "stuck": false,
			"shield_dmg": 1.0, "break_dmg": 0.2, "break_react": "light",
		},
	},
	# 震天弓（Leo 2026-12-24：定位也參考岳飛，弓要名列前茅、比多數常規兵種的弓好）：切換武器鍵和孤鴻斬互換。
	# 傷害是玩家一般弓（18～45）的 1.6 倍、箭快兩成多，拉滿慢 0.2 秒；士兵最好的頂級強弓是 1.4 倍加一點穿甲
	"bow": {
		"id": "zhentian_bow", "name": "震天弓", "prof": "bow", "layer": "zhentian_bow", "kind": "bow", "anim": "bow", "hands": 2,
		"shield": false, "block": "none", "max_targets": 1, "attack_move": 0.5,
		"shield_dmg": 0.6, "break_dmg": 0.0, "break_react": "none",
		"draw_time": 1.0, "min_draw": 0.3, "arrow_dmg_min": 29.0, "arrow_dmg_max": 72.0,
		"arrow_speed_min": 40.0, "arrow_speed_max": 76.0, "recover": 0.35,
	},
}

## 換穿外觀（試做，2026-12-31）：臉、盔甲、頭盔分開的圖集 art/hd/hero_wear（零件在 tools/sprite_baker/wear_rigs.gd）。
## 只換外觀，減傷等數值不變。整套都是原本的 = 照舊用 HERO["art"]，畫面一個像素都不變
const WEAR_ART := "hero_wear"
const WEAR := {
	"armor": {"guhong": "孤鴻札甲（原本）", "a_knight": "瓦爾德馬克騎士"},
	"helm": {"guhong": "鴻翼盔（原本）", "a_knight": "瓦爾德馬克騎士", "none": "不戴"},
}
static var wear := {"armor": "guhong", "helm": "guhong"}

static var _weapon: Dictionary = {}
static var _thrust: Dictionary = {}
static var _bow: Dictionary = {}


## 全名，含稱號：「孤鴻」凌鎮嶽
static func full_name() -> String:
	return HERO["epithet"] + HERO["name"]


## 有沒有換掉原本的盔甲或頭盔
static func wearing() -> bool:
	return wear["armor"] != "guhong" or wear["helm"] != "guhong"


## 測試功能：換下一件（slot = "armor"、"helm"）
static func next_wear(slot: String) -> void:
	var ids: Array = WEAR[slot].keys()
	wear[slot] = ids[(ids.find(wear[slot]) + 1) % ids.size()]


## 換穿時由後往前疊哪些圖層。原本的札甲有披風，箭袋已經畫在裡面，武器也用被披風擋過的那一份（"hero/"）
static func wear_layers(weapon_layer: String, no_helm := false) -> Array:
	var helm: String = "none" if no_helm else wear["helm"]
	var own: bool = wear["armor"] == "guhong"
	var out := ["face_guhong", "armor_" + wear["armor"], "hair_guhong" if helm == "none" else "helm_" + helm]
	return out + (["hero/" + weapon_layer] if own else ["quiver_guhong", weapon_layer])


## 英雄武器（橫掃招式，已補上 WeaponDefs.DEFAULT）
static func weapon() -> Dictionary:
	if _weapon.is_empty():
		_weapon = WeaponDefs.DEFAULT.duplicate()
		_weapon.merge(HERO["weapon"], true)
		_thrust = _weapon.duplicate()
		_thrust.merge(HERO["weapon"]["thrust"], true)
	return _weapon


## 英雄武器的突刺招式
static func weapon_thrust() -> Dictionary:
	weapon()
	return _thrust


## 英雄的弓
static func bow() -> Dictionary:
	if _bow.is_empty():
		_bow = WeaponDefs.DEFAULT.duplicate()
		_bow.merge(HERO["bow"], true)
	return _bow


static func summary(use_bow := false) -> String:
	if use_bow:
		return WeaponDefs.summary(bow())
	var w := weapon()
	return Lang.t("{0}（{1}）：左鍵橫掃 {2}°、最多 {3} 人，連按第三下突刺 {4} m；奔跑中出手直接突刺；右鍵用刀格擋", [
		HERO["name"], w["name"], int(w["arc_deg"]), int(w["max_targets"]), "%.1f" % float(_thrust["reach_foot"])])
