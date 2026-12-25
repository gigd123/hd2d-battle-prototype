class_name WorldBattle
extends RefCounted
## 大地圖與戰場的接口（大地圖第 3 步）：把兩支軍隊的名冊轉成 BattleSetup，打完把 BattleResult 寫回名冊。
## 戰場進行中放在 GameConfig.world_battle（null = 這場不是從大地圖打的）；回到大地圖時用 report 顯示戰報。
## 玩家永遠是藍軍（陣營 0）、敵軍永遠是紅軍。數值在 WorldDefs。

## 怎麼收場（從玩家的角度）
enum End { WIN, LOSE, RETREAT, CAPTURED }

var world: WorldState
var enemy_id := ""
var setup: BattleSetup
var can_save := true
var end := -1                              # 怎麼收場（End），-1 = 還沒
var done := false                          # 已經寫回名冊（同一場不會寫兩次）
var report: Array[String] = []             # 戰報（第一行是標題）
## 兩方主將的能力：第一版領主不成長，每場都用全新的一份，不動測試平台藍、紅主將的成長存檔
var lord_stats: Array[CharacterStats] = [CharacterStats.from_profile("lord"), CharacterStats.from_profile("lord")]


static func create(w: WorldState, enemy: String) -> WorldBattle:
	var b := WorldBattle.new()
	b.world = w
	b.enemy_id = enemy
	b.setup = make_setup(w, enemy)
	return b


## 開戰設定：人數只算健康的，列的順序照名冊。玩家的武器、騎馬、英雄、指揮官類型沿用「戰鬥設定」上次的選擇
static func make_setup(w: WorldState, enemy: String) -> BattleSetup:
	var me := w.player()
	var foe := w.party(enemy)
	var s := base_setup()
	s.siege = false
	s.terrain_type = WorldDefs.terrain_at(me["pos"])
	s.map_size = 0
	s.random_seed = false
	s.seed_value = absi(hash([w.ticks, enemy])) % 100000
	s.armies = [_rows(me), _with_lord(foe, _rows(foe))]
	s.nation = [me["nation"], foe["nation"]]
	s.ai_mode = [BattleSetup.AiMode.NORMAL, BattleSetup.AiMode.NORMAL]
	s.player_side = 0
	s.player_counts = false
	s.player_respawn = false
	s.time_limit = 0.0
	s.morale = true
	s.formation = true
	s.commander[1] = 0
	s.hero_style = ["", ""]
	return s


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
	return float(row[terrain]) if not row.is_empty() else 1.0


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


## 領主對領主：算完直接寫回兩邊名冊，回傳 a 有沒有贏。敗方退回據點由 WorldState 處理
static func settle_lords(a: Dictionary, b: Dictionary, seed_value: int, terrain: int) -> bool:
	var sides := [fresh_rows(a), fresh_rows(b)]
	var win := resolve(sides, seed_value, edge(a["nation"], b["nation"], terrain), 1.0)
	_settle(a, sides[0], 1.0 if win == 0 else WorldDefs.LOSER_BACK, 1.0)
	_settle(b, sides[1], 1.0 if win == 1 else WorldDefs.LOSER_BACK, 1.0)
	return win == 0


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
	if res.winner == 0:
		_close(End.WIN, res)
	else:
		_close(End.CAPTURED if res.player_down and roll_capture(res) else End.LOSE, res)


## 玩家退出戰場後坐鎮指揮：從目前的戰況用公式打完
func command(res: BattleResult) -> void:
	if done:
		return
	res.winner = resolve(res.sides, setup.seed_value + 1, _edge())
	finish(res)


func _edge() -> float:
	return edge(setup.nation[0], setup.nation[1], setup.terrain_type)


func retreat(res: BattleResult) -> void:
	if not done:
		res.winner = 1
		_close(End.RETREAT, res)


## 兵力懸殊時退出：直接戰敗，擲骰決定逃走或被俘
func give_up(res: BattleResult) -> void:
	if done:
		return
	res.winner = 1
	_close(End.CAPTURED if roll_capture(res) else End.LOSE, res)


## 沒有開戰場，在地圖上直接算完
func auto_resolve() -> void:
	var res := BattleResult.new()
	res.player_side = 0
	res.sides = [fresh_rows(world.player()), fresh_rows(world.party(enemy_id))]
	res.winner = resolve(res.sides, setup.seed_value + 1, _edge())
	finish(res)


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
	var me := world.player()
	var foe := world.party(enemy_id)
	_fold_lord(foe, res.sides[1])
	me["go"] = WorldState._no_go()
	var title: String = {End.WIN: "勝利", End.LOSE: "戰敗", End.RETREAT: "撤退", End.CAPTURED: "戰敗被俘"}[end]
	report = ["%s：對 %s" % [title, foe["name"]]]
	match end:
		End.WIN:
			report.append(_settle(me, res.sides[0], 1.0, 1.0))
			report.append(_settle(foe, res.sides[1], WorldDefs.LOSER_BACK, WorldDefs.LOSER_BACK))
			var t := world.fall_back(enemy_id, WorldDefs.REST_HOURS)
			report.append("%s 退回%s休整" % [foe["name"], t["name"]])
		End.LOSE, End.CAPTURED:
			var caught := end == End.CAPTURED
			var back := WorldDefs.CAPTURED_BACK if caught else WorldDefs.LOSER_BACK
			report.append(_settle(me, res.sides[0], back, back))
			report.append(_settle(foe, res.sides[1], 1.0, 1.0))
			var h := WorldDefs.REST_HOURS
			if caught:
				for r in me["troops"]:
					r["w"] = 0                 # 傷兵帶不走
				h = 24.0 * (WorldDefs.CAPTURE_DAYS.x + setup.seed_value % (WorldDefs.CAPTURE_DAYS.y - WorldDefs.CAPTURE_DAYS.x + 1))
			var t := world.fall_back(WorldDefs.PLAYER, h)
			world.pass_hours(h)
			report.append(("部隊解散，傷兵全部失散。你被關了 %d 天後脫逃，回到%s" if caught else "你受傷休養了 %d 天，在%s") % [roundi(h / 24.0), t["name"]])
		End.RETREAT:
			report.append(_settle(me, res.sides[0], WorldDefs.LOSER_BACK, WorldDefs.RETREAT_BACK))
			report.append(_settle(foe, res.sides[1], 1.0, 1.0))
			world.step_back(WorldDefs.PLAYER, WorldDefs.RETREAT_DIST * WorldDefs.stretch)
			report.append("你帶著剩下的人脫離戰場")
	me["safe"] = world.ticks + int(WorldDefs.SAFE_HOURS / WorldState.TICK)
	if can_save:
		world.save_json(WorldState.save_path())


## 把一方的戰果寫回名冊。fled_back／alive_back：逃離的、還站著的有多少比例歸隊。
## 倒下的 WOUNDED_SHARE 變傷兵，其餘陣亡
static func _settle(p: Dictionary, rows: Array, fled_back: float, alive_back: float) -> String:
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
			var w := _part(e["dead"], WorldDefs.WOUNDED_SHARE, cw)
			var f := _part(e["fled"], fled_back, cf)
			var a := _part(e["alive"], alive_back, ca)
			r["n"] = int(r["n"]) - int(e["start"]) + f + a
			r["w"] += w
			dead += int(e["dead"]) - w
			hurt += w
			lost += int(e["fled"]) - f + int(e["alive"]) - a
			break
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
		w.step_back(WorldDefs.PLAYER, WorldDefs.RETREAT_DIST * WorldDefs.stretch)
	me["go"] = WorldState._no_go()
	me["safe"] = w.ticks + int(WorldDefs.SAFE_HOURS / WorldState.TICK)
	return lost
