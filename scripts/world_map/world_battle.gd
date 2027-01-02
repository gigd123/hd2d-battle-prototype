class_name WorldBattle
extends RefCounted
## 大地圖與戰場的接口（大地圖第 3 步）：把兩支軍隊的名冊轉成 BattleSetup，打完把 BattleResult 寫回名冊。
## 戰場進行中放在 GameConfig.world_battle（null = 這場不是從大地圖打的）；回到大地圖時用 report 顯示戰報。
## 玩家永遠是藍軍（陣營 0）、敵軍永遠是紅軍。數值在 WorldDefs。

## 怎麼收場（從玩家的角度）
enum End { WIN, LOSE, RETREAT, CAPTURED }

var world: WorldState
var enemy_id := ""                         # 對面帶頭的領主
var friend_id := ""                        # 加入哪位領主的交戰（"" = 自己開打）
var town := ""                             # 攻打哪座據點（"" = 野戰）
var defend := false                       # 玩家是守城的那一邊
var us: Array = []                         # 我方的軍隊：玩家在最前面，後面是一起打的友軍
var them: Array = []                       # 對面的軍隊：帶頭的在最前面
var setup: BattleSetup
var _edge_at_start := 1.0                 # 兩邊的相剋與地形，開打時算好
var can_save := true
var end := -1                              # 怎麼收場（End），-1 = 還沒
var done := false                          # 已經寫回名冊（同一場不會寫兩次）
var relief := false                       # 這一仗是守城，或打跑圍城的敵軍
var saved_town := ""                      # 替哪座據點解圍、守城
var _broke := ""                           # 在停戰、和平時攻擊對方：戰報要加的一行
var _spoils := {}                          # 打贏時的戰利品（WorldEco.spoils）
var _drill := 0.0                          # 這一場每個士兵分到的經驗（WorldUpgrade.per_head）
var auto := false                          # 自動結算，沒有開戰場
var _mates: Array[String] = []             # 夥伴的經驗（WorldCompanions.after_battle）
var report: Array[String] = []             # 戰報（第一行是標題）
## 兩方主將的能力：第一版領主不成長，每場都用全新的一份，不動測試平台藍、紅主將的成長存檔
var lord_stats: Array[CharacterStats] = [CharacterStats.from_profile("lord"), CharacterStats.from_profile("lord")]


## friend = 走過去參戰時要幫的那位領主。附近的友軍會一起上，兩邊都是（WorldFight.team）
## caught = 對方追上來的，還手不算破壞停戰
static func create(w: WorldState, enemy: String, friend := "", caught := false) -> WorldBattle:
	var b := WorldBattle.new()
	var foe := w.party(enemy)
	var peace := not WorldDiplomacy.hostile(w, w.player()["nation"], foe["nation"])
	b.world = w
	b.enemy_id = enemy
	b.friend_id = friend
	b.us = our_side(w, friend, peace)
	b.them = WorldFight.team(w, enemy, w.player()["pos"], 0, WorldDefs.JOIN_ALL)
	b.setup = make_setup(w, b.us, b.them)
	b._edge_at_start = WorldFight.edge(b.us, b.them, b.setup.terrain_type)
	if peace and not caught:
		b._broke = WorldDiplomacy.violate(w, foe)
	return b


## 玩家攻城：我方是一起圍城的友軍，對面是守軍加城裡的領主。打完據點可能易主
static func create_siege(w: WorldState, id: String) -> WorldBattle:
	var b := WorldBattle.new()
	b.world = w
	b.town = id
	b.us = besieging(w, id)
	b.them = holding(w, id)
	b.enemy_id = b.them[0]["id"]
	b.setup = make_setup(w, b.us, b.them)
	b.setup.seed_value = absi(hash([w.ticks, id])) % 100000
	b.setup.armies = [WorldFight.rows(b.us, true) + WorldCompanions.rows(), WorldFight.rows(b.them, true)]
	b.setup.waves = [[], []]
	var s := WorldDefs.settlement(id)
	var tool := WorldSiege.built(w, id)
	b.setup.siege_engines = tool["kit"]
	b._edge_at_start = WorldSiege._edge(b.us[0]["nation"], s, b.them[0]["nation"]) * float(tool["edge"])
	return b


## 玩家守城：我方是玩家、守軍、城裡的領主，對面是圍城的軍隊
static func create_defense(w: WorldState, id: String) -> WorldBattle:
	var b := WorldBattle.new()
	b.world = w
	b.town = id
	b.defend = true
	b.us = holding(w, id)
	b.them = besieging(w, id)
	b.enemy_id = b.them[0]["id"]
	b.setup = make_setup(w, b.us, b.them)
	b.setup.seed_value = absi(hash([w.ticks, id])) % 100000
	b.setup.armies = [WorldFight.rows(b.us, true) + WorldCompanions.rows(), WorldFight.rows(b.them, true)]
	b.setup.waves = [[], []]
	b._edge_at_start = 1.0 / WorldSiege._edge(b.them[0]["nation"], WorldDefs.settlement(id), b.us[0]["nation"])
	return b


## 圍城的軍隊：玩家在的話排第一，其他兵多的先，總人數到 JOIN_MEN 為止
static func besieging(w: WorldState, id: String) -> Array:
	var by := WorldSiege.besiegers(w, id)
	var lead: Dictionary = w.player() if by.is_empty() or w.player() in by or w.player()["nation"] != WorldSiege.nation(w, WorldDefs.settlement(id)) else WorldSiege._lead(by)
	return _within([lead], by.filter(func(p): return p != lead))


## 守城的：玩家（在城裡的話）、守軍、城裡的領主
static func holding(w: WorldState, id: String) -> Array:
	var first: Array = [w.player()] if w.player()["inside"] == id else []
	return _within(first + [WorldSiege.garrison(w, WorldDefs.settlement(id))], WorldSiege.defenders(w, id))


static func _within(out: Array, more: Array) -> Array:
	var men := 0
	for p in out:
		men += WorldState.count(p, "n")
	more = more.duplicate()
	more.sort_custom(func(a, b): return WorldState.sums(a)["str"] > WorldState.sums(b)["str"])
	for p in more:
		if WorldState.count(p, "n") > 0 and men + WorldState.count(p, "n") <= WorldDefs.JOIN_MEN:
			men += WorldState.count(p, "n")
			out.append(p)
	return out


## 進哪一座實景打（SiegeLayout 的編號）
func siege_scene() -> String:
	return WorldDefs.settlement(town)["scene"]


## 兩段式的城鎮打到街道時，戰場只剩第二段的人：把城牆那一段的傷亡加回來，才是整場的戰果
func _whole(res: BattleResult) -> BattleResult:
	if town == "" or GameConfig.world_battle != self or GameConfig.street == null or GameConfig.street.wall == null or res.has_meta("whole"):
		return res
	res.set_meta("whole", true)
	for t in 2:
		var out: Array = GameConfig.street.wall.sides[t].duplicate(true)
		for e in out:
			e["alive"] = 0
			for r in res.sides[t]:
				if r["loadout"] == e["loadout"] or (WorldCompanions.id_of(e["loadout"]) != "" and WorldCompanions.id_of(e["loadout"]) == WorldCompanions.id_of(r["loadout"])):      # 夥伴落馬進街道，配置會換一個
					e["dead"] += int(r["dead"])
					e["fled"] += int(r["fled"])
					e["alive"] = int(r["alive"])
		res.sides[t] = out
	return res


## 玩家這一邊有誰。alone = 對方跟我國不在交戰：自己國家的領主不會跟著打
static func our_side(w: WorldState, friend := "", alone := false) -> Array:
	var me := w.player()
	if alone and friend == "":
		return [me]
	var n: int = WorldState.count(me, "n")
	return [me] + (WorldFight.mates(w, me, me["pos"], [], n, WorldDefs.JOIN_ALL) if friend == "" else WorldFight.team(w, friend, me["pos"], n, WorldDefs.JOIN_ALL))


## 開戰設定：人數只算健康的，列的順序照名冊。五國地圖玩家用自己身上的裝備（WorldGear）；英雄、指揮官類型（沒有經濟的地圖連武器、騎馬）沿用「戰鬥設定」上次的選擇
static func make_setup(w: WorldState, ours: Array, theirs: Array) -> BattleSetup:
	var me: Dictionary = ours[0]
	var foe: Dictionary = theirs[0]
	var s := base_setup()
	s.siege = false
	s.siege_engines = ""
	var own := WorldGear.weapons(w)            # 有經濟的地圖：帶自己身上的武器、騎自己的馬
	if not own.is_empty():
		s.player_weapons = own
		s.player_mounted = true
	s.terrain_type = WorldDefs.terrain_at(me["pos"])
	s.map_size = 0
	s.random_seed = false
	s.seed_value = absi(hash([w.ticks, foe["id"]])) % 100000
	s.field_men = WorldFight.field_caps(ours, theirs)
	var ranks := [WorldFight.split(ours, s.field_men[0]), WorldFight.split(theirs, s.field_men[1])]
	s.armies = [ranks[0][0] + WorldCompanions.rows(), ranks[1][0]]
	s.waves = [ranks[0][1], ranks[1][1]]
	var f := field_of(w, me["pos"], foe["id"])
	s.layout = f.get("id", FieldLayout.CLASSIC)
	s.ground = "even" if f.get("ground", FieldLayout.EVEN) == FieldLayout.EVEN else FieldLayout.GROUNDS[2 + f["ground"]]
	s.ground_seed = f.get("seed", -1)
	s.nation = [me["nation"], foe["nation"]]
	s.ai_mode = [BattleSetup.AiMode.NORMAL, BattleSetup.AiMode.NORMAL]
	s.player_side = 0
	s.player_counts = false
	s.player_respawn = false
	s.time_limit = 0.0
	s.morale = BattleSetup.morale_on
	s.commanders = true
	s.formation = true
	s.commander[1] = 0
	s.hero_style = ["", ""]
	return s


## 在這裡跟這位開打會是什麼地形：{"id": 版型, "ground": 地利, "seed": 形狀}，沒有版型的場地是空的。
## 同一個地方永遠是同一種地形；誰佔到好位置看跟誰打，同一天重新遭遇不會變
const FIELD_PLACE := 10.0                  # 每幾單位見方算同一個地方
static func field_of(w: WorldState, at: Vector2, foe: String) -> Dictionary:
	var type := WorldDefs.terrain_at(at)
	var here := Vector2i((at / (FIELD_PLACE * WorldDefs.stretch)).floor())
	var place := absi(hash([here.x, here.y, type])) % 1000000
	var opts := FieldLayout.options(type)
	if opts.is_empty():
		return {}
	var out := FieldLayout.pick(type, opts[place % opts.size()]["id"], FieldLayout.AUTO, hash([place, foe, int(w.ticks * WorldState.TICK / 24.0)]))
	out["seed"] = place
	return out


## 測試平台上次的「戰鬥設定」，沒有就用預設
static func base_setup() -> BattleSetup:
	var s := BattleSetup.load_json(GameConfig.LAST_SETUP_PATH) if DisplayServer.get_name() != "headless" else null
	if s == null:
		s = BattleSetup.make_default()
		s.player_mounted = true
	return s


## 這支軍隊上戰場會用到哪些配置（UnitDefs 編號）。照編成算，不管現在剩幾人；背景預讀圖用
static func battle_loadouts(p: Dictionary) -> Array:
	var ids: Array = p["troops"].map(func(r): return [r["loadout"], int(r["unit"])])
	var ld := lord_loadout(p) if p["id"] != WorldDefs.PLAYER else ""
	if ld != "":
		ids.append([ld, int(UnitDefs.get_def(UnitDefs.index_of(ld))["unit"])])
	if p["id"] == WorldDefs.PLAYER:
		ids.append_array(WorldCompanions.rows().map(func(r): return [r["loadout"], r["unit"]]))
	var out: Array = []
	for e in ids:
		var l := UnitDefs.resolve(e[0], e[1])
		var mix: PackedInt32Array = UnitDefs.get_def(l)["mix"]      # 每人隨機配武器的兵種：實際上場的是這幾種
		for k in ([l] if mix.is_empty() else Array(mix)):
			if not out.has(k):
				out.append(k)
	return out


static func _rows(p: Dictionary) -> Array:
	var out: Array = []
	for r in p["troops"]:
		if int(r["n"]) > 0:
			out.append({"unit": r["unit"], "loadout": r["loadout"], "count": r["n"]})
	return out


# ---------------------------------------------------------------------------
# 領主本人上戰場：從名冊借一個位置，總人數不變；打完併回那一列
# ---------------------------------------------------------------------------
## 這支軍隊的領主在戰場上的配置（LordDefs），沒有外型的 = ""
static func lord_loadout(p: Dictionary) -> String:
	var look: String = WorldDefs.party_def(p["id"]).get("look", "")
	return LordDefs.config_id(look) if look != "" else ""


## 領主佔名冊哪一列的位置：自己的底子兵種，沒有這種兵就最高階的一列。沒有人 = ""
static func _lord_seat(p: Dictionary) -> String:
	var own := _base(lord_loadout(p))
	var best := ""
	for r in p["troops"]:
		if int(r["n"]) <= 0:
			continue
		if r["loadout"] == own:
			return own
		if best == "" or _worth(r["loadout"]) > _worth(best):
			best = r["loadout"]
	return best


static func _with_lord(p: Dictionary, rows: Array) -> Array:
	var ld := lord_loadout(p)
	var seat := _lord_seat(p) if ld != "" else ""
	if seat == "":
		return rows
	for r in rows:
		if r["loadout"] == seat:
			r["count"] = int(r["count"]) - 1
	rows = rows.filter(func(r): return int(r["count"]) > 0)
	rows.push_front({"unit": int(UnitDefs.get_def(UnitDefs.index_of(ld))["unit"]), "loadout": ld, "count": 1})
	return rows


## 戰果裡領主那一列併回他佔的位置（名冊只有兵種）
static func _fold_lord(p: Dictionary, rows: Array) -> void:
	var ld := lord_loadout(p)
	for e in rows:
		if ld == "" or e["loadout"] != ld:
			continue
		var seat := _lord_seat(p)
		for o in rows:
			if o["loadout"] == seat:
				for k in ["start", "dead", "fled", "alive"]:
					o[k] = int(o[k]) + int(e[k])
				rows.erase(e)
				return
		e["loadout"] = seat                # 那一列只有他一個人
		return


## 領主的配置 → 底子兵種的配置；其他原樣
static func _base(loadout: String) -> String:
	if LordDefs.is_lord(loadout):
		for l in LordDefs.LORDS:
			if LordDefs.config_id(l["id"]) == loadout:
				return TroopTree.config_id(l["fac"], l["troop"])
	return loadout


# ---------------------------------------------------------------------------
# 兵力與自動結算
# ---------------------------------------------------------------------------
static var _worth_of := {}                 # 兵種 id → 一個人抵幾個第 1 階；領主一直在算兵力，記下來不重查


static func _worth(loadout: String) -> float:
	loadout = _base(loadout)
	if not _worth_of.has(loadout):
		var tier := int(UnitDefs.get_def(UnitDefs.index_of(loadout)).get("tier", 1))
		_worth_of[loadout] = WorldDefs.TIER_WORTH[clampi(tier, 1, WorldDefs.TIER_WORTH.size()) - 1] \
			* float(WorldDefs.NATION_WORTH.get(loadout.get_slice(":", 1), 1.0))
	return _worth_of[loadout]


## 兵力＝人數 × 兵種階級。rows 是 BattleResult.sides 的格式，算還在場上的人
static func strength(rows: Array) -> float:
	var s := 0.0
	for e in rows:
		s += int(e["alive"]) * _worth(e["loadout"])
	return s


static func party_strength(p: Dictionary) -> float:
	var s := 0.0
	for r in p["troops"]:
		s += int(r["n"]) * _worth(r["loadout"])
	return s


## 國家之間的相剋與地形：a 國的兵力要乘上多少再跟 b 國比（1 = 沒有差別）
static func edge(a: String, b: String, terrain: int) -> float:
	if a > b:
		return 1.0 / edge(b, a, terrain)
	var row: Array = WorldDefs.MATCHUP.get(a + b, [])
	return float(row[terrain]) if not row.is_empty() else float(WorldTribes.EDGE.get(a + b, 1.0))


## a 對 b 的兵力比，已經算進相剋與 a 腳下的地形
static func odds(a: Dictionary, b: Dictionary) -> float:
	return WorldState.sums(a)["str"] * edge(a["nation"], b["nation"], WorldDefs.terrain_at(a["pos"])) / maxf(WorldState.sums(b)["str"], 0.001)


## 名冊 → 還沒開打的戰果列（全員存活）
static func fresh_rows(p: Dictionary) -> Array:
	var out: Array = []
	for r in p["troops"]:
		if int(r["n"]) > 0:
			out.append({"loadout": r["loadout"], "unit": r["unit"], "name": "", "start": r["n"], "dead": 0, "fled": 0, "alive": r["n"]})
	return out


static func odds_text(ratio: float) -> String:
	for r in [[1.15, "優勢"], [0.93, "均勢"], [WorldDefs.ODDS_EVEN, "略居下風"], [WorldDefs.ODDS_HOPELESS, "劣勢"]]:
		if ratio >= float(r[0]):
			return r[1]
	return "慘敗"


## 用公式把場上剩下的人打完（直接改 sides 的 alive／dead／fled），回傳勝方。
## better = 第一方的相剋倍率（edge）。玩家那一方打 AUTO_PENALTY 折：坐鎮、自動結算要比親自打稍差。同一個 seed 結果相同（重讀存檔也不會變）
static func resolve(sides: Array, seed_value: int, better := 1.0, penalty := WorldDefs.AUTO_PENALTY) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var p := [strength(sides[0]) * better * penalty * rng.randf_range(1.0 - WorldDefs.AUTO_LUCK, 1.0 + WorldDefs.AUTO_LUCK),
		strength(sides[1]) * rng.randf_range(1.0 - WorldDefs.AUTO_LUCK, 1.0 + WorldDefs.AUTO_LUCK)]
	var win := 0 if p[0] >= p[1] else 1
	var k: float = p[1 - win] / maxf(p[win], 0.001)
	_lose_share(sides[win], WorldDefs.AUTO_WIN_LOSS * pow(k, WorldDefs.AUTO_WIN_POW), 0.0)
	_lose_share(sides[1 - win], WorldDefs.AUTO_LOSE_DEAD, 1.0 - WorldDefs.AUTO_LOSE_DEAD)
	return win


static func _lose_share(rows: Array, dead: float, fled: float) -> void:
	var cd := [0.5]
	var cf := [0.5]
	for e in rows:
		var n := int(e["alive"])
		var d := _part(n, dead, cd)
		var f := mini(_part(n, fled, cf), n - d)
		if dead + fled >= 1.0:
			f = n - d
		e["dead"] += d
		e["fled"] += f
		e["alive"] = n - d - f


## n 的 share 比例取整數；零頭帶到下一列，所以全軍合計會四捨五入到正確的比例，不會每列都捨掉
static func _part(n: int, share: float, carry: Array) -> int:
	carry[0] += n * share
	var k := clampi(int(floor(carry[0])), 0, n)
	carry[0] -= k
	return k


# ---------------------------------------------------------------------------
# 收場
# ---------------------------------------------------------------------------
## 戰場分出勝負。player_down：玩家倒著；打輸又倒著就可能被俘
func finish(res: BattleResult) -> void:
	if done:
		return
	_whole(res)
	if res.winner == 0:
		_close(End.WIN, res)
	else:
		_close(End.CAPTURED if res.player_down and roll_capture(res) else End.LOSE, res)


## 玩家退出戰場後坐鎮指揮：從目前的戰況用公式打完
func command(res: BattleResult) -> void:
	if done:
		return
	res.winner = resolve(_whole(res).sides, setup.seed_value + 1, _edge())
	finish(res)


func _edge() -> float:
	if town != "" and GameConfig.world_battle == self and GameConfig.street != null:      # 打進街道了，城牆不再幫守方
		var wall := float(WorldDefs.WALL[WorldDefs.settlement(town)["nation"]])
		return _edge_at_start / wall if defend else _edge_at_start * wall
	return _edge_at_start


func retreat(res: BattleResult) -> void:
	if not done:
		res.winner = 1
		_close(End.RETREAT, _whole(res))


## 兵力懸殊時退出：直接戰敗，擲骰決定逃走或被俘
func give_up(res: BattleResult) -> void:
	if done:
		return
	res.winner = 1
	_close(End.CAPTURED if roll_capture(res) else End.LOSE, _whole(res))


## 沒有開戰場，在地圖上直接算完
func auto_resolve() -> void:
	auto = true
	var res := BattleResult.new()
	res.player_side = 0
	res.sides = [WorldFight.fresh(us), WorldFight.fresh(them)]
	res.winner = resolve(res.sides, setup.seed_value + 1, _edge())
	var xp := WorldEco.lead_xp(self, res) if WorldEco.on() else ""
	finish(res)
	if xp != "":
		report.append(xp)


func ratio(res: BattleResult) -> float:
	return strength(res.sides[0]) * _edge() / maxf(strength(res.sides[1]), 0.001)


func capture_chance(res: BattleResult) -> float:
	var cav := 0
	var n := 0
	for e in res.sides[0]:
		n += int(e["alive"])
		cav += int(e["alive"]) if int(e["unit"]) == 2 else 0
	return clampf(WorldDefs.CAPTURE_BASE - (WorldDefs.CAPTURE_MOUNTED if setup.player_mounted else 0.0)
		- WorldDefs.CAPTURE_CAV * cav / maxf(n, 1), 0.05, 0.95)


func roll_capture(res: BattleResult) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = setup.seed_value + 2
	return rng.randf() < capture_chance(res)


func won() -> bool:
	return end == End.WIN


func _close(how: End, res: BattleResult) -> void:
	done = true
	end = how
	relief = defend or them.any(func(p): return p.get("siege", "") != "")
	saved_town = town if defend else ""
	for p in them:                             # 打輸的退走之後就不記得在圍哪裡了
		saved_town = p.get("siege", "") if saved_town == "" else saved_town
	if how == End.WIN and WorldEco.on():
		_spoils = WorldEco.spoils(self, res)
	if WorldEco.on():
		_drill = WorldUpgrade.per_head(res)
		_mates = WorldCompanions.after_battle(self, res)
	if defend:
		_close_defense(res)
		return
	if town != "":
		_close_siege(res)
		return
	var me := world.player()
	for id in [enemy_id, friend_id]:           # 走過去參戰：那一場就在這裡打完了
		var f := WorldFight.of(world, id)
		if not f.is_empty():
			WorldFight.clear(world, f)
	me["go"] = WorldState._no_go()
	var title: String = {End.WIN: "勝利", End.LOSE: "戰敗", End.RETREAT: "撤退", End.CAPTURED: "戰敗被俘"}[end]
	report = ["%s：%s對 %s" % [title, "與 %s 一起，" % "、".join(us.slice(1).map(func(p): return p["name"])) if us.size() > 1 else "", WorldFight.title(them)]]
	match end:
		End.WIN:
			report.append_array(_settle_all(us, res.sides[0], 1.0, 1.0))
			report.append_array(_settle_all(them, res.sides[1], WorldDefs.LOSER_BACK, WorldDefs.LOSER_BACK))
			_flee(them)
		End.LOSE, End.CAPTURED:
			var caught := end == End.CAPTURED
			var back := WorldDefs.CAPTURED_BACK if caught else WorldDefs.LOSER_BACK
			report.append_array(_settle_all(us, res.sides[0], back, back, WorldDefs.LOSER_BACK, WorldDefs.LOSER_BACK))
			report.append_array(_settle_all(them, res.sides[1], 1.0, 1.0))
			_flee(us.slice(1))
			_recuperate(caught)
		End.RETREAT:
			report.append_array(_settle_all(us, res.sides[0], WorldDefs.LOSER_BACK, WorldDefs.RETREAT_BACK))
			report.append_array(_settle_all(them, res.sides[1], 1.0, 1.0))
			_flee(us.slice(1))
			world.step_back(WorldDefs.PLAYER, WorldDefs.RETREAT_DIST * WorldDefs.stretch)
			me["siege"] = ""
			report.append("你帶著剩下的人脫離戰場")
	_after()


func _after() -> void:
	if end == End.WIN:
		WorldDiplomacy.battle(world, us[0]["nation"], them[0]["nation"])
	else:
		WorldDiplomacy.battle(world, them[0]["nation"], us[0]["nation"])
	if _broke != "":
		report.append(_broke)
	if WorldEco.on():
		if not _spoils.is_empty():
			report.append_array(WorldEco.take_spoils(world, _spoils))
		WorldEco.trim(world.player())
		var line := WorldUpgrade.drill(world.player(), _drill)
		if line != "":
			report.append(line)
		report.append_array(_mates)
		if WorldCompanions.hurt_line(world) != "":
			report.append(WorldCompanions.hurt_line(world))
	if WorldBonds.on():
		report.append_array(WorldBonds.after_battle(self))
	if WorldQuests.on():
		report.append_array(WorldQuests.after_battle(self, saved_town))
	world.player()["safe"] = world.ticks + int(WorldDefs.SAFE_HOURS / WorldState.TICK)
	if can_save:
		world.save_json(WorldState.save_path())


## 玩家打輸：回己方據點休養，或被關幾天才逃出來。這段時間世界照走
func _recuperate(caught: bool) -> void:
	var h := WorldDefs.REST_HOURS
	if caught:
		for r in world.player()["troops"]:
			r["w"] = 0                         # 傷兵帶不走
		if WorldEco.on():
			report.append(WorldEco.captured(world))
		h = 24.0 * (WorldDefs.CAPTURE_DAYS.x + setup.seed_value % (WorldDefs.CAPTURE_DAYS.y - WorldDefs.CAPTURE_DAYS.x + 1))
	var t := world.fall_back(WorldDefs.PLAYER, h)
	world.pass_hours(h)
	report.append(("部隊解散，傷兵全部失散。你被關了 %d 天後脫逃，回到%s" if caught else "你受傷休養了 %d 天，在%s") % [roundi(h / 24.0), t["name"]])


## 攻城收場。打贏：據點易主，兵最多的那位暫管並留人守城。沒打下來：你自己沒倒下就帶著剩下的人退下來，友軍各自退回據點
func _close_siege(res: BattleResult) -> void:
	var s := WorldDefs.settlement(town)
	var me := world.player()
	var win := end == End.WIN
	var title: String = {End.WIN: "攻下{0}", End.LOSE: "攻打{0}失敗", End.RETREAT: "從{0}撤退", End.CAPTURED: "攻打{0}失敗，你被俘了"}[end]
	report = [Lang.t(title, [s["name"]])]
	var caught := end == End.CAPTURED
	var back := WorldDefs.CAPTURED_BACK if caught else (WorldDefs.RETREAT_BACK if end == End.RETREAT else 1.0)
	report.append_array(_settle_all(us, res.sides[0], 1.0 if win else (back if caught else WorldDefs.LOSER_BACK), back, 1.0 if win else WorldDefs.LOSER_BACK, 1.0))
	var lines := _settle_all(them, res.sides[1], WorldDefs.LOSER_BACK if win else 1.0, WorldDefs.LOSER_BACK if win else 1.0)
	if win:
		lines[0] = lines[0].get_slice("，剩", 0)      # 城丟了，剩下的守軍散掉
	report.append_array(lines)
	me["go"] = WorldState._no_go()
	if win:
		var lead := WorldSiege._lead(us)
		WorldSiege.won(world, s, lead)
		report.append(Lang.t("{0}由 {1} 暫管，留下 {2} 人守城", [s["name"], lead["name"], WorldSiege.guard(world, s)]))
		_after()
		return
	WorldSiege._set_guard(world, s, WorldState.count(them[0], "n") + WorldState.count(them[0], "w"))
	for p in us:
		p["siege"] = ""
	_flee(us.slice(1))
	if caught or (end == End.LOSE and res.player_down):
		_recuperate(caught)
	else:
		world.step_back(WorldDefs.PLAYER, WorldDefs.RETREAT_DIST * WorldDefs.stretch)
		report.append("你帶著剩下的人退下來")
	_after()


## 守城收場。守住：圍城的軍隊各自退走。失守或突圍：據點歸攻方，你和友軍退到最近的己方據點
func _close_defense(res: BattleResult) -> void:
	var s := WorldDefs.settlement(town)
	var win := end == End.WIN
	var caught := end == End.CAPTURED
	var title: String = {End.WIN: "守住{0}", End.LOSE: "{0}失守", End.RETREAT: "{0}失守，你突圍離開", End.CAPTURED: "{0}失守，你被俘了"}[end]
	report = [Lang.t(title, [s["name"]])]
	var back := WorldDefs.CAPTURED_BACK if caught else (WorldDefs.RETREAT_BACK if end == End.RETREAT else 1.0)
	var lines := _settle_all(us, res.sides[0], 1.0 if win else (back if caught else WorldDefs.LOSER_BACK), back, 1.0 if win else WorldDefs.LOSER_BACK, 1.0)
	if not win:
		lines[1] = lines[1].get_slice("，剩", 0)      # 城丟了，剩下的守軍散掉
	report.append_array(lines)
	report.append_array(_settle_all(them, res.sides[1], WorldDefs.LOSER_BACK if win else 1.0, 1.0))
	if win:
		WorldSiege._set_guard(world, s, WorldState.count(us[1], "n") + WorldState.count(us[1], "w"))
		_flee(them)
		_after()
		return
	var lead := WorldSiege._lead(them)
	world.player()["inside"] = ""
	WorldSiege.won(world, s, lead)
	report.append(Lang.t("{0}由 {1} 暫管，留下 {2} 人守城", [s["name"], lead["name"], WorldSiege.guard(world, s)]))
	if caught or (end == End.LOSE and res.player_down):
		_recuperate(caught)
	else:
		report.append(Lang.t("你帶著剩下的人退到{0}", [world.fall_back(WorldDefs.PLAYER, 0.0)["name"]]))
	_after()


## 打輸的領主各自退回最近的據點
func _flee(lost: Array) -> void:
	if not lost.is_empty() and WorldBandits.is_one(lost[0]):
		for p in lost:
			world.fall_back(p["id"], 0.0)
		report.append("剩下的強盜一哄而散")
		return
	var to: Array = lost.map(func(p): return "%s 退回%s" % [p["name"], world.fall_back(p["id"], WorldDefs.REST_HOURS)["name"]])
	if not to.is_empty():
		report.append("，".join(to) + "休整")


## 一邊的戰果分給每支軍隊、寫回名冊，回傳每支一行戰報。mate_* = 後面幾支（友軍）的比例，不寫就跟第一支一樣
static func _settle_all(team: Array, rows: Array, fled_back: float, alive_back: float, mate_fled := -1.0, mate_alive := -1.0) -> Array[String]:
	var out: Array[String] = []
	var parts := WorldFight.share(team, rows)
	for k in team.size():
		var mate: bool = k > 0 and mate_fled >= 0.0
		out.append(_settle(team[k], parts[k], mate_fled if mate else fled_back, mate_alive if mate else alive_back))
	return out


## 把一支軍隊的戰果寫回名冊。fled_back／alive_back：逃離的、還站著的有多少比例歸隊。
## 倒下的 WOUNDED_SHARE 變傷兵（玩家的部隊再看醫術），其餘陣亡
static func _settle(p: Dictionary, rows: Array, fled_back: float, alive_back: float) -> String:
	var saved := WorldSkills.wounded_share() if p["id"] == WorldDefs.PLAYER else WorldDefs.WOUNDED_SHARE
	var cw := [0.5]
	var cf := [0.5]
	var ca := [0.5]
	var dead := 0
	var hurt := 0
	var lost := 0
	for e in rows:
		for r in p["troops"]:
			if r["loadout"] != e["loadout"]:
				continue
			var w := _part(e["dead"], saved, cw)
			var f := _part(e["fled"], fled_back, cf)
			var a := _part(e["alive"], alive_back, ca)
			r["n"] = int(r["n"]) - int(e["start"]) + f + a
			r["w"] += w
			dead += int(e["dead"]) - w
			hurt += w
			lost += int(e["fled"]) - f + int(e["alive"]) - a
			break
	if p["id"] == WorldDefs.PLAYER and WorldEco.on():
		for r in p["troops"]:                  # 陣亡、走散的人不帶走經驗：留給活下來的同袍（WorldEco.trim 看 cap 有沒有變少）
			r["cap"] = int(r["n"]) + int(r["w"])
	WorldState.changed(p)
	return "%s：陣亡 %d、受傷 %d%s，剩 %d 人" % [p["name"], dead, hurt, "、走散 %d" % lost if lost > 0 else "", WorldState.count(p, "n")]


## 被敵軍追上時不打、直接撤離：跑得比較快就全身而退，不然走散一些人。回傳走散幾人
static func withdraw(w: WorldState, enemy: String, caught: bool) -> int:
	var me := w.player()
	var lost := 0
	if caught and WorldState.speed(me) <= WorldState.speed(w.party(enemy)):
		var carry := [0.5]
		for r in me["troops"]:
			var k := _part(r["n"], WorldDefs.WITHDRAW_LOSS, carry)
			r["n"] -= k
			lost += k
	if caught:
		me["siege"] = ""
		w.step_back(WorldDefs.PLAYER, WorldDefs.RETREAT_DIST * WorldDefs.stretch)
	me["go"] = WorldState._no_go()
	me["safe"] = w.ticks + int(WorldDefs.SAFE_HOURS / WorldState.TICK)
	return lost
