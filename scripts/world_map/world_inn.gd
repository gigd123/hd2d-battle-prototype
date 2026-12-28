class_name WorldInn
extends RefCounted
## 旅店的傭兵（2026-12-28，只有五國地圖的城鎮、首都）。數值都在最上面，全部暫定；視窗在 WorldQuestsUi.inn。
## 比徵兵貴，但一來就是第 2～4 階，還可能是別國的兵種。雇了就跟一般士兵一樣：日餉、升級、傷亡都照原本的規則，沒有合約期限。
## 每批有誰是算出來的，不用存；存檔只記雇走幾個：WorldState.quests["hired"] = {據點 id: {"k": 第幾批, "第幾隊": 人數}}。跟徵兵一起換批（WorldEco.RESTOCK_DAYS）

const BANDS := {"city": 1, "capital": 2}   # 最多幾隊
const HERE := 0.75                         # 每一隊有多少機會在
const MEN := Vector2i(4, 10)
const PRICE := 2.0                         # 同一種兵徵兵價的幾倍
const PRICE_NATION := {"e": 1.3}           # 艾森哈特的兵同階比較強
const LOCAL := 0.6                         # 有幾成是本地的兵種，其他來自別國
const TIERS := {"city": [0.0, 0.5, 0.42, 0.08], "capital": [0.0, 0.3, 0.5, 0.2]}      # 第 1～4 階
const NAMES := {"infantry": ["退伍老兵", "失業護衛", "碼頭打手"], "archer": ["山裡獵戶", "落魄弓手"], "cavalry": ["流浪騎手", "沒落騎士"]}


static func has(s: Dictionary) -> bool:
	return WorldEco.on() and s["kind"] == "city"


## 現在店裡的傭兵：[{"i" 第幾隊, "name", "loadout", "left", "price"}]
static func bands(w: WorldState, s: Dictionary) -> Array:
	if not has(s):
		return []
	var k := WorldEco._batch(w, s)
	var size := WorldEco._size_of(s)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([s["id"], k, "inn"])
	var took: Dictionary = w.quests["hired"].get(s["id"], {})
	var out: Array = []
	for i in int(BANDS[size]):
		var here := rng.randf() < HERE
		var nation: String = s["nation"]
		if rng.randf() >= LOCAL:
			var others: Array = WorldDefs.STANCE.keys().filter(func(n): return n != nation)
			nation = others[rng.randi() % others.size()]
		var t := WorldEco._draw(rng, TIERS[size]) + 1
		var line: String = WorldEco.LINE_SHARE.keys()[WorldEco._draw(rng, WorldEco.LINE_SHARE.values())]
		var ids := WorldEco._picks(nation, line, t)
		if ids.is_empty():
			line = "infantry"
			ids = WorldEco._picks(nation, line, t)
		var men := rng.randi_range(MEN.x, MEN.y)
		var name: String = NAMES[line][rng.randi() % NAMES[line].size()]
		if ids.is_empty() or not here:
			continue
		var id := TroopTree.config_id(nation, ids[rng.randi() % ids.size()])
		out.append({"i": i, "name": name, "loadout": id, "left": men - (int(took.get(str(i), 0)) if int(took.get("k", -1)) == k else 0),
			"price": roundi(WorldEco.hire_price(id) * PRICE * float(PRICE_NATION.get(nation, 1.0)))})
	return out


## 雇 n 個；錢、上限不夠就少雇。回傳實際雇了幾人
static func hire(w: WorldState, s: Dictionary, i: int, n: int) -> int:
	for b in bands(w, s):
		if b["i"] != i:
			continue
		n = mini(mini(n, b["left"]), mini(WorldEco.limit(w) - WorldEco.heads(w.player()), int(w.eco["gold"]) / int(b["price"])))
		if n <= 0:
			return 0
		var k := WorldEco._batch(w, s)
		var took: Dictionary = w.quests["hired"].get(s["id"], {})
		if int(took.get("k", -1)) != k:
			took = {"k": k}
		took[str(i)] = int(took.get(str(i), 0)) + n
		w.quests["hired"][s["id"]] = took
		w.eco["gold"] -= n * int(b["price"])
		WorldEco._add(w.player(), b["loadout"], n)
		return n
	return 0
