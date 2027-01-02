class_name WorldShop
extends RefCounted
## 據點的商店（2026-12-28，只有五國地圖）：賣武器、盾、盔甲、馬給玩家自己穿戴，也買賣糧食、收撿來的裝備。數值都在最上面，全部暫定。
## 物品用 WorldLoot 的 id（"armor:mail"）。買來的放進 eco.goods，穿到身上見 WorldGear。村莊不賣裝備，只收東西、賣糧食。
##
## 貨色：這國的兵用什麼，店裡就賣什麼（讀兵種樹，樹改了貨色跟著變）；武器只賣玩家拿得動的，照 WEAPONS。
## 跟徵兵同一批換貨（WorldEco._batch），有哪些貨是算出來的，存檔只記買走的：eco.bought = {據點 id: {"k": 第幾批, 物品 id: 件數}}。
## 以後做據點財富：改 wealth()（件數）與 TOP（品質）就好。

const KINDS := ["weapon", "shield", "armor", "horse"]
## 店裡賣到這國第幾階兵的裝備
const TOP := {"castle": 2, "city": 3, "capital": 5}
## 一批有幾種貨（最少、最多），每種 STOCK 件
const VARIETY := {
	"castle": {"weapon": Vector2i(2, 3), "shield": Vector2i(1, 2), "armor": Vector2i(2, 4), "horse": Vector2i(0, 1)},
	"city": {"weapon": Vector2i(3, 5), "shield": Vector2i(2, 3), "armor": Vector2i(6, 9), "horse": Vector2i(1, 2)},
	"capital": {"weapon": Vector2i(4, 6), "shield": Vector2i(3, 4), "armor": Vector2i(11, 15), "horse": Vector2i(2, 4)},
}
const STOCK := Vector2i(1, 2)
## 全新的賣 WorldLoot.price 的幾倍。撿來的舊貨照原本的價錢收（WorldLoot.SELL），所以買了再賣一定虧
const MARKUP := {"weapon": 3.0, "shield": 5.0, "armor": 5.0, "horse": 3.0}
const FOOD_SELL := 0.4                     # 賣糧是當地糧價的幾成
## 各國店裡的武器（玩家能用的，WeaponDefs 的 player）與從第幾階開始有
const WEAPONS := {
	"a": {"sword": 1, "spear": 1, "bow": 1, "axe_hl": 1, "mace_hl": 2, "greatsword": 2, "mace_ts": 3, "cav_sword": 2, "cav_axe": 2, "cav_mace": 2, "cav_greatsword": 3},
	"b": {"sword": 1, "spear": 1, "bow": 1, "mace_hs": 2, "axe_tl": 2, "mace_ts": 3, "modao": 3, "spear_b": 2, "spear_b_fine": 3, "modao_fine": 3, "cav_sword": 2},
	"c": {"sword": 1, "spear": 1, "bow": 1, "axe_hs": 1, "axe_hl": 2, "axe_ts": 2, "mace_ts": 2, "cav_sword": 2},
	"d": {"sword": 1, "axe_hs": 1, "bow": 1, "axe_ts": 1, "greatsword": 2, "axe_hl": 2, "mace_tl": 3, "axe_tl": 3},
	"e": {"sword": 1, "spear": 1, "mace_hs": 1, "bow": 1, "mace_hl": 2, "greatsword": 2, "mace_ts": 3, "mace_tl": 3, "cav_sword": 2},
}


## 據點財富：1 = 普通，貨的種類乘這個。還沒做，先一律 1
static func wealth(_w: WorldState, _s: Dictionary) -> float:
	return 1.0


static func has_shop(s: Dictionary) -> bool:
	return VARIETY.has(WorldEco._size_of(s))


static func kind(id: String) -> String:
	return id.get_slice(":", 0)


static func price(id: String) -> int:
	return roundi(WorldLoot.price(id) * float(MARKUP[kind(id)]))


static var _pools := {}


## 這國做得出來的東西 {物品 id: 最低第幾階的兵在用}；領主私兵、稀有兵種的不賣
static func pool(nation: String) -> Dictionary:
	if _pools.has(nation):
		return _pools[nation]
	var out := {}
	for id in WEAPONS[nation]:
		out["weapon:" + id] = WEAPONS[nation][id]
	for line in WorldEco.LINE_SHARE:
		for t in range(1, WorldEco.HIRE.size() + 1):
			for troop in WorldEco._picks(nation, line, t):
				var d := UnitDefs.get_def(UnitDefs.index_of(TroopTree.config_id(nation, troop)))
				var mix: PackedInt32Array = d["mix"]
				for one in ([d] if mix.is_empty() else Array(mix).map(UnitDefs.get_def)):
					for id in WorldLoot.kit(one):
						if kind(id) != "weapon" and WorldGear.usable(id):
							out[id] = mini(int(out.get(id, 9)), t)
	_pools[nation] = out
	return out


## 這裡現在賣什麼：[{"id", "left" 剩幾件, "price"}]，照種類、便宜的在前。貨色照據點原本的國家
static func offers(w: WorldState, s: Dictionary) -> Array:
	if not has_shop(s):
		return []
	var size := WorldEco._size_of(s)
	var k := WorldEco._batch(w, s)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([s["id"], k, "shop"])
	var all := pool(s["nation"])
	var took := _took(w, s, k)
	var out: Array = []
	for g in KINDS:
		var ids := all.keys().filter(func(id): return kind(id) == g and all[id] <= int(TOP[size]))
		ids.sort()
		var span: Vector2i = VARIETY[size][g]
		for i in mini(roundi(rng.randi_range(span.x, span.y) * wealth(w, s)), ids.size()):
			var id: String = ids.pop_at(rng.randi() % ids.size())
			out.append({"id": id, "left": rng.randi_range(STOCK.x, STOCK.y) - int(took.get(id, 0)), "price": price(id)})
	out.sort_custom(func(a, b): return _rank(a) < _rank(b))
	return out


static func _rank(o: Dictionary) -> Array:
	return [KINDS.find(kind(o["id"])), o["price"], o["id"]]


static func _took(w: WorldState, s: Dictionary, k: int) -> Dictionary:
	var took: Dictionary = w.eco["bought"].get(s["id"], {})
	return took if int(took.get("k", -1)) == k else {"k": k}


## 買一件放進行李。回傳有沒有買成
static func buy(w: WorldState, s: Dictionary, id: String) -> bool:
	for o in offers(w, s):
		if o["id"] != id:
			continue
		if o["left"] <= 0 or int(w.eco["gold"]) < int(o["price"]):
			return false
		var took := _took(w, s, WorldEco._batch(w, s))
		took[id] = int(took.get(id, 0)) + 1
		w.eco["bought"][s["id"]] = took
		w.eco["gold"] -= int(o["price"])
		WorldLoot.add(w, {id: 1})
		return true
	return false


static func food_price(s: Dictionary) -> float:
	return WorldEco.food_price(s) * FOOD_SELL


## 賣 n 份糧，回傳拿到多少錢
static func sell_food(w: WorldState, s: Dictionary, n: int) -> int:
	n = clampi(n, 0, int(w.eco["food"]))
	var got := int(n * food_price(s))
	if got <= 0:
		return 0
	w.eco["food"] = snappedf(float(w.eco["food"]) - n, WorldState.GRAIN)
	w.eco["gold"] += got
	return got
