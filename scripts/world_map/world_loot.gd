class_name WorldLoot
extends RefCounted
## 掉落的裝備（2026-12-27）：倒下的敵人身上穿的、拿的、騎的，有機會撿到，放進 WorldState.eco.goods，到據點賣錢。
## 物品 id = "種類:編號"：weapon（WeaponDefs）、shield、armor（UnitDefs）、horse（TroopDefs.HORSES）。
## 盔甲多一段是哪一國做的（"armor:mail:b"），名字前面加國名、樣子不同（「瓦爾德馬克板甲」）；同一國同一種還有不同外觀的再多一段（ArmorStyles）；手套、靴子各國一樣，部落與舊存檔的沒有這一段。商店（WorldShop）、玩家穿戴（WorldGear）用同一套 id 與 price()。

const CHANCE := {"weapon": 0.30, "shield": 0.30, "armor": 0.25, "horse": 0.20}      # 每件撿得到的機會（其他壞了、跑了）
const BANDIT := 2.5                        # 強盜身上帶著搶來的東西，機會乘這個
const SELL := {"village": 0.25, "castle": 0.4, "city": 0.4}      # 賣出是買價的幾成
const MADE := {"a": "瓦爾德馬克", "b": "承胤", "c": "伊斯卡爾", "d": "斯卡德海姆", "e": "艾森哈特"}
const KINDS := ["weapon", "shield", "armor", "horse"]
## 武器買價；沒列的單手 40、雙手與長桿 60。名字有精製、優質、重型的 ×2，頂級、鋼鐵的 ×3
const WEAPON := {"dagger": 10, "short_sword": 15, "javelin": 15, "throwing_axe": 15, "spear": 25, "pike": 30, "axe_hs": 30, "bow": 30, "lance": 35,
	"cav_sword": 50, "cav_greatsword": 70, "spear_b": 35, "spear_b_fine": 35, "dao_b": 50, "dao_b_fine": 50, "dao_fine": 120}
const SHIELD_PER_HP := 0.15
const ARMOR_PER_REDUCE := 300.0            # 棉甲 30、鎖子甲 75、板甲 120
const HORSE_BASE := 1.0                    # 血量 × (1 + 馬鎧 × 4)：輕甲馬 168、戰馬 240、重型 352


## 舊存檔的物品 id：2027-01-01 承胤第 3、4 階步兵與重騎兵的盔甲改成各自一種（減傷不同了）
const RENAMED := {"armor:mail:b": "armor:shanwen:b", "armor:brigandine:b": "armor:elite_shanwen:b", "armor:mail:b:buren": "armor:buren:b",
	"armor:brigandine:b:elite_buren": "armor:elite_buren:b", "armor:mail:b:modao": "armor:modao:b", "armor:brigandine:b:mirror": "armor:mirror:b", "armor:mail:b:elite_modao": "armor:elite_modao:b",
	"armor:helmet:b:iron_pot": "armor:light_helm:b:iron_pot", "armor:helmet:b:hide_dome": "armor:light_helm:b:hide_dome", "armor:helmet:b:mask": "armor:great_helm:b:mask",      # 2027-01-02 步兵的頭盔每階變好
	"armor:helmet:a:kettle": "armor:light_helm:a:kettle", "armor:mail:a:plate_tabard": "armor:plate_tabard:a",
	"armor:gambeson:a:squire": "armor:squire_coat:a", "armor:mail:a:breast_mail": "armor:breast_mail:a", "armor:helmet:a:coif": "armor:thick_hood:a:coif", "armor:helmet:a:nasal": "armor:light_helm:a:nasal",
	"armor:mail:c:fur_scale": "armor:fur_scale:c", "armor:helmet:c:bear": "armor:great_helm:c:bear",
	"armor:mail:d:heavy_pelt": "armor:heavy_pelt:d", "armor:plate:d": "armor:guard_mail:d", "armor:gambeson:d:wolf": "armor:wolf:d",
	"armor:helmet:d:gilded": "armor:great_helm:d:gilded", "armor:helmet:d:wolf_mask": "armor:great_helm:d:wolf_mask",
	"armor:mail:d:maiden_mail": "armor:maiden_armor:d:maiden_mail", "armor:mail:d:maiden_scale": "armor:maiden_armor:d:maiden_scale", "armor:mail:d:maiden_scarf": "armor:maiden_armor:d:maiden_scarf",
	"armor:gambeson:c:sheepskin": "armor:sheepskin:c", "armor:gambeson:c:quilted_coat": "armor:quilted_coat:c", "armor:gambeson:c:royal_archer": "armor:royal_archer:c",
	"armor:leather_cap:c:ice_hood": "armor:thick_hood:c:ice_hood", "armor:helmet:c:tall_fur": "armor:light_helm:c:tall_fur",
	"armor:mail:c:rider_mail": "armor:rider_mail:c", "armor:mail:c:rider_scale": "armor:rider_scale:c", "armor:snow_coat:c:scout": "armor:scout:c", "armor:helmet:c:fur_brim": "armor:light_helm:c:fur_brim",
	"armor:gambeson:c:ranger": "armor:ranger:c", "armor:leather_cap:c:ranger_hood": "armor:thick_hood:c:ranger_hood", "armor:gambeson:d:red_tunic": "armor:red_tunic:d", "armor:mail:d:long_mail": "armor:long_mail:d",
	"armor:leather_cap:d:moss_hood": "armor:thick_hood:d:moss_hood", "armor:helmet:d:fur_hood": "armor:light_helm:d:fur_hood",
	"armor:gambeson:b:xbow_scale": "armor:light_scale:b:xbow_scale", "armor:mail:b:heavy_xbow": "armor:heavy_xbow:b", "armor:mail:b:elite_xbow": "armor:elite_xbow:b",
	"armor:helmet:b:iron_hat": "armor:light_helm:b:iron_hat", "armor:helmet:b:phoenix": "armor:great_helm:b:phoenix", "armor:helmet:b:elite_hat": "armor:great_helm:b:elite_hat",
	"armor:steel_mail:e:half_plate": "armor:half_plate:e", "armor:plate:e": "armor:royal_guard:e", "armor:helmet:e:sallet": "armor:great_helm:e:sallet", "armor:helmet:e:bucket": "armor:steel_great_helm:e:bucket",
	"armor:helmet:e:grey_coif": "armor:thick_hood:e:grey_coif", "armor:helmet:e:gorget_hat": "armor:great_helm:e:gorget_hat", "armor:helmet:e:beak_sallet": "armor:steel_great_helm:e:beak_sallet",
	"armor:steel_mail:e:breast_jack": "armor:breast_jack:e", "armor:mail:e:xbow_plate": "armor:xbow_plate:e", "armor:steel_mail:e:royal_xbow": "armor:royal_xbow:e",
	"armor:gambeson:e:light_rider": "armor:light_rider:e", "armor:steel_mail:e:rider_breast": "armor:rider_breast:e", "armor:steel_mail:e:knight": "armor:knight:e",
	"armor:steel_great_helm:e:knight_helm": "armor:knight_helm:e", "armor:helmet:e:barbute": "armor:light_helm:e:barbute",      # 2027-01-03 艾森哈特騎兵
	"armor:heavy_plate:e": "armor:steel_heavy_plate:e"}      # 2027-01-02 艾森哈特的重裝板甲減傷跟瓦爾德馬克的不同了


static func current_id(id: String) -> String:
	return RENAMED.get(id, id)


## {物品 id: 件數} 換成現在的 id；JSON 的數字讀回來是小數，順便變整數
static func renamed(items: Dictionary) -> Dictionary:
	var out := {}
	for id in items:
		out[current_id(id)] = int(out.get(current_id(id), 0)) + int(items[id])
	return out


static func info(id: String) -> Dictionary:
	var k := id.get_slice(":", 1)
	match id.get_slice(":", 0):
		"weapon": return WeaponDefs.by_id(k)
		"shield": return UnitDefs.SHIELDS[k]
		"armor": return UnitDefs.ARMORS[k]
	return TroopDefs.HORSES[k]


static func title(id: String) -> String:
	var made := id.get_slice(":", 2)          # 哪一國做的，只有盔甲有
	var style := id.get_slice(":", 3)
	if ArmorStyles.has(made, style):
		var n := ArmorStyles.name_of(made, style)
		return n if ArmorStyles.own(made, style) else Lang.t("{0}{1}", [MADE[made], n])
	if made != "" and ArmorStyles.BASE.get(made, {}).has(id.get_slice(":", 1)):
		return Lang.t("{0}{1}", [MADE[made], ArmorStyles.BASE[made][id.get_slice(":", 1)]])
	return Lang.t("{0}{1}", [MADE[made], info(id)["name"]]) if made != "" and not info(id).has("own") else str(info(id)["name"])


static func price(id: String) -> int:
	var d := info(id)
	match id.get_slice(":", 0):
		"weapon":
			var name: String = d["name"]
			var base: float = WEAPON.get(id.get_slice(":", 1), 40 if int(d["hands"]) == 1 else 60)
			var good := 3.0 if name.contains("頂級") or name.contains("鋼鐵") else (2.0 if name.contains("精製") or name.contains("優質") or name.begins_with("重") or name.contains("重弩") else 1.0)
			return roundi(base * good)
		"shield": return roundi(float(d.get("shield_hp", 0.0)) * SHIELD_PER_HP)
		"armor": return roundi(float(d["reduce"]) * ARMOR_PER_REDUCE)
	return roundi(float(d["hp"]) * (1.0 + float(d["armor_reduce"]) * 4.0) * HORSE_BASE)


static func sell_price(id: String, s: Dictionary) -> int:
	return maxi(int(price(id) * float(SELL[s["kind"]])), 1)


## 一件盔甲的物品 id。頭、身體記得是哪一國做的、什麼外觀（look = 穿的人的外型，見 ArmorStyles），手套、靴子各國一樣
static func armor_id(armor: String, nation: String, look := "") -> String:
	var part: String = UnitDefs.ARMORS[armor]["part"]
	if not nation in WearSet.NATIONS or not part in ["head", "body"]:
		return "armor:" + armor
	var style := ArmorStyles.of_look(look, nation, part)
	style = ArmorStyles.HEAVIER.get(armor, {}).get(style, style)
	return "armor:%s:%s" % [armor, nation] + (":" + style if style != "" else "")


## 一個人身上有哪些東西
static func kit(d: Dictionary) -> Array:
	var made := str(d["id"]).get_slice(":", 1).get_slice("_", 0)      # 國家代號："tt:a:a_knight#1"、"ld:a_king"。faction 只有兵種的第一組裝備才有
	if str(d["id"]).begins_with("ld:"):
		var ld := LordDefs.by_id(str(d["id"]).get_slice(":", 1).get_slice("@", 0))      # 凌鎮嶽的代號是 guhong，沒有國家開頭
		made = str(ld.get("fac", made))
	var out: Array = ["weapon:" + str(d["weapon_id"])]
	if d["sidearm_id"] != "":
		out.append("weapon:" + str(d["sidearm_id"]))
	if d["shield_id"] != "none":
		out.append("shield:" + str(d["shield_id"]))
	for part in UnitDefs.ARMOR_PARTS:
		if d["armor"][part] != "none":
			out.append(armor_id(d["armor"][part], made, str(d["look"])))
	if int(d["unit"]) == 2 and str(d["horse"]) != "":
		out.append("horse:" + _plain_horse(d["horse"]))
	return out


static var _horses := {}


## 只差毛色的馬算同一種
static func _plain_horse(id: String) -> String:
	if not _horses.has(id):
		for k in TroopDefs.HORSES:
			if TroopDefs.HORSES[k]["name"] == TroopDefs.HORSES[id]["name"]:
				_horses[id] = k
				break
	return _horses[id]


## rows = 敵方戰果列；share = 玩家分到幾成。同一個 seed 結果相同
static func roll(rows: Array, share: float, more: float, seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var out := {}
	for e in rows:
		var d := UnitDefs.get_def(UnitDefs.index_of(e["loadout"]))
		var mix: PackedInt32Array = d["mix"]      # 每人隨機配武器的兵種
		for i in int(e["dead"]):
			for id in kit(d if mix.is_empty() else UnitDefs.get_def(mix[rng.randi() % mix.size()])):
				if rng.randf() < float(CHANCE[id.get_slice(":", 0)]) * share * more:
					out[id] = int(out.get(id, 0)) + 1
	return out


static func add(w: WorldState, items: Dictionary) -> void:
	var goods: Dictionary = w.eco["goods"]
	for id in items:
		goods[id] = int(goods.get(id, 0)) + int(items[id])


## 從行李拿走 n 件；要先確定有這麼多
static func take(w: WorldState, id: String, n: int) -> void:
	var goods: Dictionary = w.eco["goods"]
	goods[id] = int(goods[id]) - n
	if goods[id] <= 0:
		goods.erase(id)


## 在這裡全部賣掉值多少；沒寫哪裡 = 城堡、城鎮
static func worth(items: Dictionary, s := {"kind": "city"}) -> int:
	var sum := 0
	for id in items:
		sum += int(items[id]) * sell_price(id, s)
	return sum


## 貴的在前
static func sorted(items: Dictionary) -> Array:
	var ids := items.keys()
	ids.sort_custom(func(a, b): return price(a) > price(b) if price(a) != price(b) else a < b)
	return ids


## 賣 n 件，回傳拿到多少錢
static func sell(w: WorldState, s: Dictionary, id: String, n: int) -> int:
	n = mini(n, int(w.eco["goods"].get(id, 0)))
	if n <= 0:
		return 0
	take(w, id, n)
	var got := n * sell_price(id, s)
	w.eco["gold"] += got
	return got


static func sell_all(w: WorldState, s: Dictionary) -> int:
	var got := 0
	for id in w.eco["goods"].keys():
		got += sell(w, s, id, 1 << 30)
	return got


## 「戰馬 2、鎖子甲 5、單手劍 3 等 24 件」
static func text(items: Dictionary) -> String:
	var ids := sorted(items)
	var n := 0
	for id in ids:
		n += int(items[id])
	return "、".join(ids.slice(0, 4).map(func(id): return "%s %d" % [title(id), items[id]])) + (" 等 %d 件" % n if ids.size() > 4 else "")
