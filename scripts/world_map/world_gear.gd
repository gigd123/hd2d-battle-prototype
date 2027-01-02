class_name WorldGear
extends RefCounted
## 玩家自己穿戴的裝備（2026-12-28，只有五國地圖）：從行李（eco.goods）換上去，帶進戰場。
## eco.gear = {"weapons": [物品 id...] 第一把是開戰時拿的, "shield", "head", "body", "hands", "legs", "horse"}，沒穿 = ""。
## 盾和馬只能換不能空著（單手武器都帶盾，野戰都從馬上開始）；武器至少留一把。
## 盔甲記得是哪一國做的（id 最後一段，"armor:mail:b"），名字、樣子不同（WearSet）。
## 身上的東西不會壞、不會掉：馬戰死、盾破了，下一場又是好的；被俘也留著（行李會被拿走，見 WorldEco.captured）。

const MAX_WEAPONS := 3
const SLOTS := ["shield", "head", "body", "hands", "legs", "horse"]
const SLOT_NAMES := {"weapon": "武器", "shield": "盾牌", "head": "頭", "body": "身體", "hands": "手", "legs": "腳", "horse": "馬匹"}
## 開局：跟加入商店之前一樣的武器、盾、馬，沒有盔甲
const START := {"weapons": ["weapon:sword", "weapon:spear", "weapon:bow"], "shield": "shield:inf_shield",
	"head": "", "body": "", "hands": "", "legs": "", "horse": "horse:warhorse"}
## 玩家不能用的盾：方盾要架在地上，攻城那兩面是守軍專用的
const NO_SHIELD := ["none", "pavise", "siege_plain", "siege_guard"]


## 玩家能不能用。不能用的（騎槍、弩、投矛、各種精製武器）只能賣
static func usable(id: String) -> bool:
	var k := id.get_slice(":", 1)
	match id.get_slice(":", 0):
		"weapon": return WeaponDefs.is_player(WeaponDefs.index_of(k))
		"shield": return not k in NO_SHIELD
		"horse": return not TroopDefs.HORSES[k].get("no_mount", false)
	return true


## 放在哪一格："weapon"、"shield"、"head"…
static func slot(id: String) -> String:
	return str(WorldLoot.info(id)["part"]) if id.begins_with("armor:") else id.get_slice(":", 0)


## 換得上去嗎：要能用；武器要有空位、不能帶兩把一樣的
static func can_wear(w: WorldState, id: String) -> bool:
	var g: Dictionary = w.eco["gear"]
	if not usable(id):
		return false
	if slot(id) == "weapon":
		return g["weapons"].size() < MAX_WEAPONS and not id in g["weapons"]
	return g[slot(id)] != id


## 從行李拿出來穿上，原本那一件放回行李
static func wear(w: WorldState, id: String) -> bool:
	if int(w.eco["goods"].get(id, 0)) <= 0 or not can_wear(w, id):
		return false
	WorldLoot.take(w, id, 1)
	var g: Dictionary = w.eco["gear"]
	if slot(id) == "weapon":
		g["weapons"].append(id)
		return true
	var old: String = g[slot(id)]
	g[slot(id)] = id
	if old != "":
		WorldLoot.add(w, {old: 1})
	return true


static func can_remove(w: WorldState, id: String) -> bool:
	var g: Dictionary = w.eco["gear"]
	match slot(id):
		"weapon": return g["weapons"].size() > 1 and id in g["weapons"]
		"shield", "horse": return false
	return g[slot(id)] == id


## 脫下來放回行李
static func remove(w: WorldState, id: String) -> bool:
	if not can_remove(w, id):
		return false
	if slot(id) == "weapon":
		w.eco["gear"]["weapons"].erase(id)
	else:
		w.eco["gear"][slot(id)] = ""
	WorldLoot.add(w, {id: 1})
	return true


## 這把武器排到第一把，開戰時先拿它
static func first(w: WorldState, id: String) -> void:
	var ws: Array = w.eco["gear"]["weapons"]
	if id in ws:
		ws.erase(id)
		ws.push_front(id)


# ---------------------------------------------------------------------------
# 帶進戰場
# ---------------------------------------------------------------------------
## 沒有經濟的地圖回傳空的：照「戰鬥設定」上次的選擇
static func weapons(w: WorldState) -> Array:
	return w.eco["gear"]["weapons"].map(func(id): return id.get_slice(":", 1)) if w.eco.has("gear") else []


## 四部位盔甲（UnitDefs.ARMORS 的 id）
static func armor(w: WorldState) -> Dictionary:
	var out := {}
	for part in UnitDefs.ARMOR_PARTS:
		var id: String = w.eco["gear"][part]
		out[part] = id.get_slice(":", 1) if id != "" else "none"
	return out


## 身上這一套畫成什麼樣子（WearSet 的名字）：頭、身體照穿的那一件，手、腳跟著身體。bare = 不戴頭盔（城裡）
static func outfit(w: WorldState, bare := false) -> String:
	var g: Dictionary = w.eco["gear"]
	return WearSet.name_of("player", g["body"], g["head"], w.player()["nation"], "player", bare, "weapon:bow" in g["weapons"])


## 玩家換上這一身（武器由 BattleSetup.player_weapons 給）；室內沒有馬
static func dress(p: PlayerController, w: WorldState) -> void:
	if not w.eco.has("gear"):
		return
	p.armor = armor(w)
	p.set_shield(w.eco["gear"]["shield"].get_slice(":", 1))
	if p.horse:
		p.horse.set_own(w.eco["gear"]["horse"].get_slice(":", 1))
	p.set_outfit(outfit(w, p.peaceful))


# ---------------------------------------------------------------------------
# 存讀檔、文字
# ---------------------------------------------------------------------------
## 存檔裡沒有、或那件東西已經從遊戲拿掉的：用開局那一件
static func load_gear(d: Dictionary) -> Dictionary:
	var out := START.duplicate(true)
	var ws: Array = d.get("weapons", []).filter(func(id): return _known(id) and usable(id))
	if not ws.is_empty():
		out["weapons"] = ws
	for k in SLOTS:
		var id := WorldLoot.current_id(str(d.get(k, out[k])))
		if (id == "" and not k in ["shield", "horse"]) or (_known(id) and usable(id) and slot(id) == k):
			out[k] = id
	return out


static func _known(id: String) -> bool:
	var k := id.get_slice(":", 1)
	match id.get_slice(":", 0):
		"weapon": return WeaponDefs.ALL.any(func(d): return d["id"] == k)
		"shield": return UnitDefs.SHIELDS.has(k)
		"armor": return UnitDefs.ARMORS.has(k) and k != "none"
		"horse": return TroopDefs.HORSES.has(k)
	return false


## 一行說明：傷害、耐久、減傷、馬的血與速度
static func text(id: String) -> String:
	var d := WorldLoot.info(id)
	match id.get_slice(":", 0):
		"weapon":
			if not usable(id):
				return "你不會用，只能賣"
			if d["kind"] == "bow":
				return Lang.t("雙手　傷害 {0}～{1}", [int(d["arrow_dmg_min"]), int(d["arrow_dmg_max"])])
			return Lang.t("{0}　傷害 {1}　距離 {2}", ["雙手" if int(d["hands"]) == 2 else "單手", int(d["damage"]), "%.2f" % float(d["reach"])])
		"shield":
			if not usable(id):
				return "你不會用，只能賣"
			return Lang.t("耐久 {0}　擋左右各 {1} 度", [int(d["shield_hp"]), int(d["block_angle_deg"])])
		"armor":
			return Lang.t("{0}　減傷 {1}%", [SLOT_NAMES[d["part"]], roundi(float(d["reduce"]) * 100.0)])
	return Lang.t("血 {0}　馬鎧 {1}%　速度 {2}%", [int(d["hp"]), roundi(float(d["armor_reduce"]) * 100.0), roundi(float(d.get("speed", 1.0)) * 100.0)]) + ("　雪地快" if d.has("snow_move") else "")


## 跟身上那件比：1 比較好、-1 比較差、0 一樣或不好比（武器、馬各有長短）
static func better(w: WorldState, id: String) -> int:
	if not id.get_slice(":", 0) in ["armor", "shield"] or not usable(id):
		return 0
	var key := "reduce" if id.begins_with("armor:") else "shield_hp"
	var old: String = w.eco["gear"][slot(id)]
	return int(signf(float(WorldLoot.info(id)[key]) - (float(WorldLoot.info(old)[key]) if old != "" else 0.0)))


static func reduce(w: WorldState) -> int:
	return roundi(UnitDefs.armor_reduce(armor(w), UnitDefs.ARMOR_CAP_HERO) * 100.0)
