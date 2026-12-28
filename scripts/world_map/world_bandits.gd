class_name WorldBandits
extends RefCounted
## 小股強盜（2026-12-27，最小版）：在五國境內隨機走動，讓人少的玩家有打得贏的對手。數值全部暫定。
## 只跟玩家打，領主不理他們、他們也不理領主。人數不看玩家（Leo：強度大約第 2 階兵，在地圖上隨機移動）。
## 就是 WorldState.parties 裡的軍隊，多了 {"bandit": true, "slow": 速度倍率, "land": 在哪一國}。打輸就散了，過幾天別處再出現一股。

const NATION := "bandit"
## 每一種：名字、在各國出現幾股、人數範圍、名冊 [兵種, 佔多少]（全是第 2 階）。roam = 會跨國境走動，不然只在本國
## 艾森哈特沒有自己的強盜，只有流寇（Leo 2026-12-27）
const GANGS := {
	"any": {"name": "流寇", "many": {"a": 6, "b": 6, "c": 4, "d": 5, "e": 8}, "men": Vector2(6, 30), "roam": true,
		"roster": [["tt:generic:inf_swordsman", 0.35], ["tt:generic:inf_spearman", 0.25], ["tt:generic:arc_archer", 0.25], ["tt:generic:inf_twohander", 0.15]]},
	"a": {"name": "斷旗傭兵", "many": {"a": 12}, "men": Vector2(6, 28),
		"roster": [["tt:a:a_swordsman", 0.5], ["tt:a:a_crossbow", 0.3], ["tt:a:a_spearman", 0.2]]},
	"b": {"name": "私鹽販子", "many": {"b": 12}, "men": Vector2(8, 32),
		"roster": [["tt:b:b_dao_shield", 0.6], ["tt:b:b_strongbow", 0.4]]},
	"c": {"name": "雪徑盜獵隊", "many": {"c": 9}, "men": Vector2(6, 26),
		"roster": [["tt:c:c_archer", 0.6], ["tt:c:c_infantry", 0.25], ["tt:c:c_reindeer_scout", 0.15]]},
	"d": {"name": "被逐氏族", "many": {"d": 10}, "men": Vector2(6, 24),
		"roster": [["tt:d:d_sword_warrior", 0.6], ["tt:d:d_javelin", 0.4]]},
}
const EVERY := 24.0                        # 每幾小時、每種在每國最多補一股
const FEW := 1.7                           # 越大，人少的越多：平均約 15 人
const SLOW := 0.85                         # 走得比同樣人數的軍隊慢，才追得上
const SIGHT := 36.0
const DARE := 1.0                          # 兵力是玩家幾倍以上才敢追
const FEAR := 0.6                          # 低於幾倍就逃
const ROAM := Vector2(40, 110)             # 一段路走多遠


static func is_one(p: Dictionary) -> bool:
	return p.get("bandit", false)


## 開局一次放滿
static func fill(w: WorldState) -> void:
	for kind in GANGS:
		for land in GANGS[kind]["many"]:
			for i in int(GANGS[kind]["many"][land]):
				_spawn(w, kind, land, i)


static func tick(w: WorldState) -> void:
	if w.ticks % int(EVERY / WorldState.TICK) != 0:
		return
	for kind in GANGS:
		for land in GANGS[kind]["many"]:
			if w.parties.filter(func(p): return is_one(p) and p["gang"] == kind and p["land"] == land).size() < int(GANGS[kind]["many"][land]):
				_spawn(w, kind, land, 0)


static func remove(w: WorldState, p: Dictionary) -> void:
	w.parties.erase(p)
	w.events.append({"kind": "gone", "party": p["id"], "id": p["id"]})


## 在這國境內隨機找一個玩家看不到、走得到的地方放一股。找不到就算了，下次再試
static func _spawn(w: WorldState, kind: String, land: String, salt: int) -> void:
	var g := WorldDefs.grid
	var me := w.player()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([w.ticks, kind, land, salt, NATION])
	var homes := WorldDefs.settlements.filter(func(s): return s["nation"] == land)
	for i in 12:
		var near: Dictionary = homes[rng.randi() % homes.size()]      # 從隨機一座據點往外找，才不會整片海都要試
		var at := g.open_near(WorldDefs.clamp_to_map(near["at"] + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(20.0, 80.0)))
		if at == Vector2.INF or g.nation_at(at) != land or at.distance_to(me["pos"]) < WorldState.sight(me) \
				or g.find_path(WorldState.gate(near), at).is_empty():
			continue
		w.parties.append(make(kind, land, "%d_%d" % [w.ticks, salt], at, roundi(lerpf(GANGS[kind]["men"].x, GANGS[kind]["men"].y, pow(rng.randf(), FEW)))))
		return


## 做一股強盜（還沒放上地圖）
static func make(kind: String, land: String, tag: String, at: Vector2, men: int) -> Dictionary:
	var p := WorldState._new_party({"id": "bandit_%s_%s_%s" % [kind, land, tag], "name": GANGS[kind]["name"], "nation": NATION, "army": land, "size": 0, "at": at})
	p.merge({"bandit": true, "slow": SLOW, "gang": kind, "land": land})
	var carry := [0.5]
	for r in GANGS[kind]["roster"]:
		var n := WorldBattle._part(men, r[1], carry)
		if n > 0:
			WorldEco._add(p, r[0], n)
	return p


## 跟領主一樣隔一陣子判斷一次：打得贏玩家就追，太弱就逃，不然隨機走動
static func think(w: WorldState, p: Dictionary) -> void:
	var me := w.player()
	var chasing: bool = p["go"]["kind"] == "party"
	if me["inside"] == "" and w.ticks >= int(me["safe"]) and (p["pos"] as Vector2).distance_to(me["pos"]) < SIGHT and WorldDefs.grid.clear(p["pos"], me["pos"]):
		var k := WorldBattle.odds(p, me)
		if k >= DARE or p.has("hunt"):         # hunt = 埋伏玩家護送的商人（WorldQuests），再弱也會上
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


## 流寇不走出五國國境（長城外、北方雪山），其他的目的地都在本國（路上可能擦過邊境）；走不到就下次換一個方向
static func _walk(w: WorldState, p: Dictionary, by: Vector2) -> void:
	var at := WorldDefs.grid.open_near(WorldDefs.clamp_to_map(p["pos"] + by))
	var land := WorldDefs.grid.nation_at(at) if at != Vector2.INF else ""
	if land == "" or (not GANGS[p["gang"]].get("roam", false) and land != p["land"]) or not w.go_point(p["id"], at):
		w.stop(p["id"])
