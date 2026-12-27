class_name WorldBandits
extends RefCounted
## 小股強盜（2026-12-27，最小版）：在五國境內隨機走動，讓人少的玩家有打得贏的對手。數值全部暫定。
## 只跟玩家打，領主不理他們、他們也不理領主。人數不看玩家（Leo：強度大約第 2 階兵，在地圖上隨機移動）。
## 就是 WorldState.parties 裡的軍隊，多了 {"bandit": true, "slow": 速度倍率, "land": 在哪一國}。打輸就散了，過幾天別處再出現一股。

const NATION := "bandit"
const MANY := {"a": 18, "b": 18, "c": 13, "d": 15, "e": 8}      # 各國境內幾股
const EVERY := 24.0                        # 每幾小時每國最多補一股
const MEN := Vector2(6, 30)
const FEW := 1.7                           # 越大，人少的越多：平均約 15 人
const SLOW := 0.85                         # 走得比同樣人數的軍隊慢，才追得上
const SIGHT := 36.0
const DARE := 1.0                          # 兵力是玩家幾倍以上才敢追
const FEAR := 0.6                          # 低於幾倍就逃
const ROAM := Vector2(40, 110)             # 一段路走多遠
## 名冊：[通用兵種, 佔多少]。之後各國換成自己的強盜
const ROSTER := [["inf_swordsman", 0.35], ["inf_spearman", 0.25], ["arc_archer", 0.25], ["inf_twohander", 0.15]]


static func is_one(p: Dictionary) -> bool:
	return p.get("bandit", false)


## 開局一次放滿
static func fill(w: WorldState) -> void:
	for land in MANY:
		for i in int(MANY[land]):
			_spawn(w, land, i)


static func tick(w: WorldState) -> void:
	if w.ticks % int(EVERY / WorldState.TICK) != 0:
		return
	for land in MANY:
		if w.parties.filter(func(p): return p.get("land", "") == land).size() < int(MANY[land]):
			_spawn(w, land, 0)


static func remove(w: WorldState, p: Dictionary) -> void:
	w.parties.erase(p)
	w.events.append({"kind": "gone", "party": p["id"], "id": p["id"]})


## 在這國境內隨機找一個玩家看不到、走得到的地方放一股。找不到就算了，下次再試
static func _spawn(w: WorldState, land: String, salt: int) -> void:
	var g := WorldDefs.grid
	var me := w.player()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([w.ticks, land, salt, NATION])
	var homes := WorldDefs.settlements.filter(func(s): return s["nation"] == land)
	for i in 12:
		var near: Dictionary = homes[rng.randi() % homes.size()]      # 從隨機一座據點往外找，才不會整片海都要試
		var at := g.open_near(WorldDefs.clamp_to_map(near["at"] + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(20.0, 80.0)))
		if at == Vector2.INF or g.nation_at(at) != land or at.distance_to(me["pos"]) < WorldState.sight(me) \
				or g.find_path(WorldState.gate(near), at).is_empty():
			continue
		var p := WorldState._new_party({"id": "bandit_%s_%d_%d" % [land, w.ticks, salt], "name": "強盜", "nation": NATION, "army": land, "size": 0, "at": at})
		p.merge({"bandit": true, "slow": SLOW, "land": land})
		var carry := [0.5]
		var men := roundi(lerpf(MEN.x, MEN.y, pow(rng.randf(), FEW)))
		for r in ROSTER:
			var n := WorldBattle._part(men, r[1], carry)
			if n > 0:
				WorldEco._add(p, TroopTree.config_id(TroopTree.GENERIC_ID, r[0]), n)
		w.parties.append(p)
		return


## 跟領主一樣隔一陣子判斷一次：打得贏玩家就追，太弱就逃，不然隨機走動
static func think(w: WorldState, p: Dictionary) -> void:
	var me := w.player()
	var chasing: bool = p["go"]["kind"] == "party"
	if me["inside"] == "" and w.ticks >= int(me["safe"]) and (p["pos"] as Vector2).distance_to(me["pos"]) < SIGHT and WorldDefs.grid.clear(p["pos"], me["pos"]):
		var k := WorldBattle.odds(p, me)
		if k >= DARE:
			p["plan"] = "chase"
			if not chasing:
				w.go_party(p["id"], WorldDefs.PLAYER)
			return
		if k < FEAR:
			p["plan"] = "flee"
			_walk(w, p, (me["pos"] as Vector2).direction_to(p["pos"]) * ROAM.x)
			return
	if chasing or p["plan"] != "" or p["go"]["kind"] == "":
		p["plan"] = ""
		var h := absi(hash([p["id"], w.ticks]))
		_walk(w, p, Vector2.from_angle(float(h % 628) / 100.0) * lerpf(ROAM.x, ROAM.y, float(h / 628 % 100) / 100.0))


## 不走出五國國境（長城外、北方雪山）；走不到就下次換一個方向
static func _walk(w: WorldState, p: Dictionary, by: Vector2) -> void:
	var at := WorldDefs.grid.open_near(WorldDefs.clamp_to_map(p["pos"] + by))
	if at == Vector2.INF or WorldDefs.grid.nation_at(at) == "" or not w.go_point(p["id"], at):
		w.stop(p["id"])
