class_name WorldBandits
extends RefCounted
## 小股強盜（2026-12-27，最小版）：讓人少的玩家有打得贏的對手，賺第一筆錢。數值全部暫定。
## 只跟玩家打，領主不理他們、他們也不理領主。只出現在玩家附近（看不到的地方），人數照玩家的兵力抽；玩家走遠就消失。
## 就是 WorldState.parties 裡的軍隊，多了 {"bandit": true, "slow": 速度倍率}。打輸就散了，不會退回據點。

const NATION := "bandit"
const START := 4                           # 開局先放幾股
const MOST := 6                            # 玩家附近最多幾股
const EVERY := 8.0                         # 每幾小時看要不要補一股
const NEAR := 1.15                         # 出現的距離：可見範圍的幾倍起
const OUT := 150.0                         # 到多遠
const GONE := 260.0                        # 離玩家多遠就消失
const SIZE := Vector2(0.35, 1.1)           # 人數是玩家健康人數的幾倍
const MEN := Vector2i(5, 40)
const SLOW := 0.85                         # 走得比同樣人數的軍隊慢，才追得上
const SIGHT := 36.0
const DARE := 1.0                          # 兵力是玩家幾倍以上才敢追
const FEAR := 0.6                          # 低於幾倍就逃
const ROAM := 40.0
## 名冊：[通用兵種, 佔多少]
const ROSTER := [["inf_recruit", 0.5], ["arc_recruit", 0.2], ["inf_twohander", 0.15], ["inf_swordsman", 0.15]]


static func is_one(p: Dictionary) -> bool:
	return p.get("bandit", false)


static func tick(w: WorldState) -> void:
	if w.ticks % int(EVERY / WorldState.TICK) != 0:
		return
	var me := w.player()
	for p in w.parties.filter(is_one):
		if (p["pos"] as Vector2).distance_to(me["pos"]) > GONE:
			remove(w, p)
	if w.parties.filter(is_one).size() < MOST:
		spawn(w, 0)


static func remove(w: WorldState, p: Dictionary) -> void:
	w.parties.erase(p)
	w.events.append({"kind": "gone", "party": p["id"], "id": p["id"]})


## 在玩家看不到、但走得到的地方放一股。找不到地方就算了，下次再試
static func spawn(w: WorldState, salt: int) -> void:
	var me := w.player()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([w.ticks, salt, "bandit"])
	for i in 8:
		var far := rng.randf_range(WorldState.sight(me) * NEAR, OUT)
		var at := WorldDefs.grid.open_near(WorldDefs.clamp_to_map(me["pos"] + Vector2.from_angle(rng.randf() * TAU) * far))
		if at == Vector2.INF or WorldDefs.grid.nation_at(at) == "" or at.distance_to(me["pos"]) < WorldState.sight(me) \
				or WorldDefs.settlements.any(func(s): return at.distance_to(s["at"]) < WorldDefs.reach(s) * 2.0) \
				or WorldDefs.grid.find_path(me["pos"], at).is_empty():
			continue
		var p := WorldState._new_party({"id": "bandit_%d_%d" % [w.ticks, salt], "name": "強盜", "nation": NATION, "army": "a", "size": 0, "at": at})
		p["bandit"] = true
		p["slow"] = SLOW
		var men := clampi(roundi(WorldState.count(me, "n") * rng.randf_range(SIZE.x, SIZE.y)), MEN.x, MEN.y)
		var carry := [0.5]
		for r in ROSTER:
			var n := WorldBattle._part(men, r[1], carry)
			if n > 0:
				WorldEco._add(p, TroopTree.config_id(TroopTree.GENERIC_ID, r[0]), n)
		w.parties.append(p)
		return


## 跟領主一樣隔一陣子判斷一次：打得贏玩家就追，太弱就逃，不然在附近晃
static func think(w: WorldState, p: Dictionary) -> void:
	var me := w.player()
	var chasing: bool = p["go"]["kind"] == "party"
	var d := (p["pos"] as Vector2).distance_to(me["pos"])
	if me["inside"] == "" and w.ticks >= int(me["safe"]) and d < SIGHT and WorldDefs.grid.clear(p["pos"], me["pos"]):
		var k := WorldBattle.odds(p, me)
		if k >= DARE:
			p["plan"] = "chase"
			if not chasing:
				w.go_party(p["id"], WorldDefs.PLAYER)
			return
		if k < FEAR:
			p["plan"] = "flee"
			_walk(w, p, (p["pos"] as Vector2) + (me["pos"] as Vector2).direction_to(p["pos"]) * ROAM)
			return
	if chasing or p["plan"] != "" or p["go"]["kind"] == "":
		p["plan"] = ""
		_walk(w, p, (p["pos"] as Vector2) + Vector2.from_angle(float(absi(hash([p["id"], w.ticks])) % 628) / 100.0) * ROAM)


static func _walk(w: WorldState, p: Dictionary, to: Vector2) -> void:
	var at := WorldDefs.grid.open_near(WorldDefs.clamp_to_map(to))
	if at == Vector2.INF or not w.go_point(p["id"], at):
		w.stop(p["id"])
