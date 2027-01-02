class_name BattleSetup
extends RefCounted
## 一場野戰的全部設定：初始選單只負責填這份資料，戰場只負責讀它。
## 可以存成 JSON（user://last_setup.json 記住上次的選擇；啟動參數 --setup=檔案.json 直接開打），
## 之後 AI 對打批次測試也用同一份格式，不必改程式就能換測試條件。

const SIDE_NAMES := ["藍軍", "紅軍"]
const UNIT_NAMES := ["步兵", "弓兵", "騎兵"]
## 地圖尺寸檔位（公尺，正方形邊長）。0 = 依人數自動選
## 大的地圖開戰距離也跟著拉長（start_gap），留出推進、佈陣、繞側翼的空間
const MAP_SIZES := [0, 160, 240, 320, 480, 640]
const MAP_SIZE_NAMES := ["自動（依人數）", "小 160 m", "中 240 m", "大 320 m", "寬廣 480 m", "特大 640 m"]
## 自動尺寸：場上人數較多的一方幾人以內用多大（Leo 2027-01-02：300 人以上 480 m、600 人以上 640 m）
const AUTO_SIZES := [[50, 160], [120, 240], [300, 320], [600, 480]]
## 測過跑得順的總人數（Leo 本機 500 對 500）；超過只提醒、不阻擋
const TESTED_TOTAL := 1000
## 上場人數設定的選項（雙方合計，GameConfig.field_men）
const FIELD_OPTIONS := [200, 400, 600, 800, 1000, 1500, 2000]
const FIELD_LEAST := 20          # 人再少的一方也至少讓這麼多人上場
const WAVE_BATCH := 200          # 場外的人每幾人湊一組，每組各兵種照比例，不會先來的全是步兵

## 非玩家控制的一方怎麼打
enum AiMode { NORMAL, CHARGE, HOLD, STAND }
const AI_MODE_NAMES := ["一般（列隊推進，接近後衝鋒）", "開戰立即衝鋒", "守位（敵人逼近才迎戰）", "堅守（守住陣地，不衝出去）"]

## 玩家陣營：0 藍、1 紅、-1 觀戰（沒有玩家）
var terrain_type := 1
var map_size := 0
var seed_value := 12345
var random_seed := false
## 兩方的編成：每列 {"unit": 0..2, "loadout": 配置 id, "count": 人數}
var armies: Array = [[], []]
var ai_mode := [AiMode.NORMAL, AiMode.NORMAL]
var player_side := 0
var player_mounted := false
## 玩家攜帶的武器（WeaponDefs 的 id），Q／Z 在這幾把之間切換
var player_weapons: Array = ["sword", "spear", "bow"]
## 玩家是否算在己方人數裡（算的話從己方同類兵種扣 1 人）
var player_counts := false
## 玩家陣亡後：true = 4 秒後在後方重生；false = 改成觀戰直到分出勝負
var player_respawn := false
## 玩家以英雄「孤鴻」（HeroDefs，孤鴻斬）出戰；戰場中也可以按 J 切換
var player_hero := false
## 時間上限（秒），0 = 不限；時間到以剩餘人數判勝負
var time_limit := 0.0
## 士氣與潰散的總開關（Leo 2026-12-28：先隱藏、完全不啟用）。false 時所有戰鬥都打到最後一人，設定檔寫什麼都不管，
## 選單、畫面、按鍵說明、結算也都不出現相關文字；指揮官（主將、猛擊、人物成長）照常。要重新啟用就把 MORALE_SHIPPED 改成 true。
## 開發時加啟動參數 --morale 可以暫時整套打開（跟隱藏前相同）
const MORALE_SHIPPED := false
static var morale_on: bool = MORALE_SHIPPED or OS.get_cmdline_user_args().has("--morale")
## 士氣與潰散（scripts/battle/battle_morale.gd）：關掉就是打到最後一人。morale_on = false 時一律是關
var morale := morale_on
## 野戰的指揮官：主將、指揮官技能、英雄風格、主將成長。關掉只剩一般士兵（純兵種量測用，--no-commanders）
var commanders := true
## 陣型完整性（scripts/battle/battle_formation.gd）：盾牆、楔形的效果依實際排得好不好縮放；關掉就是改版前（盾牆永遠全額、楔形沒加成）
var formation := true
## 兩方指揮官的類型（BattleSkills.Type：0 一般＝現行、1 戰士型、2 指揮型，只剩士氣效果，沒開士氣時當一般）；要有 commanders 才有作用
var commander := [0, 0]
## 兩方主將的英雄戰鬥風格（HeroStyles 的 id："" 不用＝現行、charger 衝陣、guardian 護衛、skirmisher 游擊）；
## 只有電腦帶隊的那一方有主將，要有 commanders 才有作用
var hero_style := ["", ""]
## 兩方選的國家（TroopTree 的國家 id；"" = 自訂，不限國家）。選了國家時編成列的兵種下拉只列那國的兵種
var nation := ["", ""]
## 攻城戰（2026-12-13）：true = 開打時進攻城戰，armies[0] 是攻方（城外）、armies[1] 是守方（城內）；
## 攻城的 AI、地圖、規則照舊，只把原本固定的 400／200 人與預設兵種換成這裡的編成
var siege := false
## 攻城戰打哪一座城（SiegeLayout.of 的編號）
var siege_id := SiegeLayout.PROTO
## 分批進場：每方還在場外等的編成列，格式同 armies（BattleWaves，只在野戰）
var waves: Array = [[], []]
## 分批進場時兩方場上各最多幾人
var field_men := [BattleWaves.FIELD, BattleWaves.FIELD]
## 野戰地形的版型與地利（FieldLayout）："classic" = 固定的舊地形（沒寫的設定檔、批次測試），選單與大地圖用 "auto"
var layout := FieldLayout.CLASSIC
var ground := FieldLayout.AUTO
## 地形的形狀用哪個種子，-1 = 跟 seed_value 一樣；大地圖同一個地方用同一個
var ground_seed := -1
## 樹放幾成（千人測試場用，不存檔）
var tree_share := 1.0
var siege_engines := ""          # 額外的攻城器械（GameConfig.siege_engines）


static func make_default() -> BattleSetup:
	var s := BattleSetup.new()
	s.apply_preset(0, 50)
	s.apply_preset(1, 50)
	return s


## 快速範本：每方 n 人，沿用改版前的編成規則（以 10 人小隊計：約 60% 步兵、25% 弓兵、15% 騎兵）
func apply_preset(side: int, n: int) -> void:
	var squads := int(ceil(n / 10.0))
	var cav := roundi(squads * 0.15)
	var arc := roundi(squads * 0.25)
	if squads >= 4:
		cav = maxi(cav, 1)
	if squads >= 3:
		arc = maxi(arc, 1)
	var inf := maxi(squads - cav - arc, 1)
	arc = mini(arc, squads - inf)
	cav = squads - inf - arc
	var arc_n := arc * 10
	var cav_n := cav * 10
	var inf_n := maxi(n - arc_n - cav_n, 0)
	var rows: Array = []
	if inf_n > 0:
		rows.append({"unit": 0, "loadout": "spear_shield", "count": inf_n})
	if arc_n > 0:
		rows.append({"unit": 1, "loadout": "bow", "count": arc_n})
	if cav_n > 0:
		rows.append({"unit": 2, "loadout": "lance", "count": cav_n})
	armies[side] = rows


## 套用國家的預設混合軍團（2026-12-13）：依比例分 total 人；之後各列人數可以自己改（＝調比例）
func apply_nation(side: int, id: String, total: int) -> void:
	nation[side] = id.get_slice(":", 0)       # id 也可以是領主的編成，例如 "b:guhong"（TroopTree.lord_armies）
	if id == "":
		return
	var rows := TroopTree.army_rows(id, total)
	if not rows.is_empty():
		armies[side] = rows


func side_total(side: int) -> int:
	var n := 0
	for r in armies[side]:
		n += int(r["count"])
	return n


func total() -> int:
	return side_total(0) + side_total(1)


## 實際使用的地圖邊長
func resolved_map_size() -> int:
	if map_size > 0:
		return map_size
	var biggest := maxi(side_total(0), side_total(1))
	for e in AUTO_SIZES:
		if biggest <= e[0]:
			return e[1]
	return 640


## 開戰時兩軍陣線的距離 = 弓兵射程＋緩衝：480 m 約 120 m、640 m 約 180 m，開戰前有推進與調動的時間
static func start_gap(size: int) -> float:
	return BattleManager.ARCHER_RANGE + (20.0 if size <= 160 else (28.0 if size <= 240 else (38.0 if size <= 320 else (78.0 if size <= 480 else 138.0))))


# ---------------------------------------------------------------------------
# 上場人數（Leo 2027-01-02）：雙方合計有上限，依兵力比例分；多的人分批進場（BattleWaves）
# ---------------------------------------------------------------------------
## 兩方各 a、b 人，合計最多 cap 人在場上：各能上幾人
static func field_caps(a: int, b: int, cap: int) -> Array:
	if a + b <= cap:
		return [a, b]
	var x := roundi(float(cap) * a / (a + b))
	x = clampi(x, mini(a, FIELD_LEAST), cap - mini(b, FIELD_LEAST))
	return [x, cap - x]


## 編成列拆成 [先上場的 n 人, 其他]：各兵種照比例，領主一定先上
static func split_rows(rows: Array, n: int) -> Array:
	var out := [[], []]
	var rest: Array = []
	for r in rows:
		if LordDefs.is_lord(str(r["loadout"])) and int(r["count"]) <= n:
			out[0].append(r)
			n -= int(r["count"])
		elif int(r["count"]) > 0:
			rest.append(r)
	var all: int = rest.reduce(func(s, r): return s + int(r["count"]), 0)
	var up := WorldFight._split(mini(n, all), rest.map(func(r): return int(r["count"])))
	for i in rest.size():
		for e in [[0, up[i]], [1, int(rest[i]["count"]) - up[i]]]:
			if e[1] > 0:
				var r: Dictionary = rest[i].duplicate()
				r["count"] = e[1]
				out[e[0]].append(r)
	return out


## 場外的人分成一組一組，每組各兵種照比例
static func batches(rows: Array) -> Array:
	var out: Array = []
	while not rows.is_empty():
		var p := split_rows(rows, WAVE_BATCH)
		out.append_array(p[0])
		rows = p[1]
	return out


## 這份設定套上上場人數的上限；沒有超過就原樣回傳
func fielded(cap: int) -> BattleSetup:
	if siege or total() <= cap:
		return self
	var s := duplicate_setup()
	s.tree_share = tree_share
	s.field_men = field_caps(side_total(0), side_total(1), cap)
	for t in 2:
		var p := split_rows(armies[t], s.field_men[t])
		s.armies[t] = p[0]
		s.waves[t] = batches(p[1])
	return s


## 一方全部的編成列（場上＋場外），同兵種合成一列
func all_rows(side: int) -> Array:
	if waves[side].is_empty():
		return armies[side]
	var out: Array = []
	for r in armies[side] + waves[side]:
		WorldFight._add(out, r.duplicate(), ["count"])
	return out


## 玩家算進人數時，要從哪一列扣 1 人：騎馬→騎兵列，拿弓→弓兵列，其他→步兵列；找不到就扣人最多的一列
func player_slot_row() -> int:
	if player_side < 0 or not player_counts:
		return -1
	var want := 0
	if player_mounted:
		want = 2
	elif not player_weapons.is_empty() and player_weapons[0] == "bow":
		want = 1
	var rows: Array = armies[player_side]
	var best := -1
	for k in rows.size():
		if int(rows[k]["count"]) <= 0:
			continue
		if int(rows[k]["unit"]) == want:
			return k
		if best < 0 or int(rows[k]["count"]) > int(rows[best]["count"]):
			best = k
	return best


func duplicate_setup() -> BattleSetup:
	return BattleSetup.from_dict(to_dict())


func to_dict() -> Dictionary:
	var d := {
		"version": 1,
		"terrain": BattleTerrain.TYPE_KEYS[terrain_type],
		"map_size": map_size,
		"layout": layout,
		"ground": ground,
		"seed": seed_value,
		"random_seed": random_seed,
		"armies": armies.duplicate(true),
		"ai_mode": ai_mode.duplicate(),
		"player_side": player_side,
		"player_mounted": player_mounted,
		"player_weapons": player_weapons.duplicate(),
		"player_counts": player_counts,
		"player_respawn": player_respawn,
		"player_hero": player_hero,
		"time_limit": time_limit,
		"commanders": commanders,
		"formation": formation,
		"commander": commander.duplicate(),
		"hero_style": hero_style.duplicate(),
		"nation": nation.duplicate(),
		"siege": siege,
		"siege_id": siege_id,
		"siege_engines": siege_engines,
	}
	if waves != [[], []]:
		d["waves"] = waves.duplicate(true)
		d["field_men"] = field_men.duplicate()
	if ground_seed >= 0:
		d["ground_seed"] = ground_seed
	if morale_on:
		d["morale"] = morale      # 隱藏期間不寫，之後重新啟用時才不會留下「關」
	return d


static func from_dict(d: Dictionary) -> BattleSetup:
	var s := BattleSetup.make_default()
	var tk := BattleTerrain.type_from_key(str(d.get("terrain", "hills")))
	if tk >= 0:
		s.terrain_type = tk
	s.map_size = int(d.get("map_size", 0))
	if not MAP_SIZES.has(s.map_size):
		s.map_size = 0
	s.layout = str(d.get("layout", FieldLayout.CLASSIC))
	s.ground = str(d.get("ground", FieldLayout.AUTO))
	if not FieldLayout.GROUNDS.has(s.ground):
		s.ground = FieldLayout.AUTO
	s.ground_seed = int(d.get("ground_seed", -1))
	s.seed_value = int(d.get("seed", 12345))
	s.random_seed = bool(d.get("random_seed", false))
	var arm = d.get("armies", null)
	if arm is Array and (arm as Array).size() == 2:
		for side in 2:
			var rows: Array = []
			for r in arm[side]:
				if not (r is Dictionary):
					continue
				var u := clampi(int(r.get("unit", 0)), 0, 2)
				var lo := UnitDefs.resolve(str(r.get("loadout", "")), u)
				rows.append({"unit": u, "loadout": UnitDefs.get_def(lo)["id"], "count": clampi(int(r.get("count", 0)), 0, 2000)})
			s.armies[side] = rows
	var wv = d.get("waves", null)
	if wv is Array and (wv as Array).size() == 2:
		for side in 2:
			s.waves[side] = (wv[side] as Array).map(func(r): return {"unit": int(r["unit"]), "loadout": str(r["loadout"]), "count": int(r["count"])})
	var fm = d.get("field_men", null)
	if fm is Array and (fm as Array).size() == 2:
		s.field_men = [maxi(int(fm[0]), 1), maxi(int(fm[1]), 1)]
	s.siege = bool(d.get("siege", false))
	s.siege_id = str(d.get("siege_id", SiegeLayout.PROTO))
	s.siege_engines = str(d.get("siege_engines", ""))
	var na = d.get("nation", null)
	if na is Array and (na as Array).size() == 2:
		s.nation = [str(na[0]), str(na[1])]
	var am = d.get("ai_mode", null)
	if am is Array and (am as Array).size() == 2:
		s.ai_mode = [clampi(int(am[0]), 0, 3), clampi(int(am[1]), 0, 3)]
	s.player_side = clampi(int(d.get("player_side", 0)), -1, 1)
	s.player_mounted = bool(d.get("player_mounted", false))
	var pw = d.get("player_weapons", null)
	if pw is Array:
		var ws: Array = []
		for w in pw:
			if WeaponDefs.is_player(WeaponDefs.index_of(str(w))) and WeaponDefs.ALL[WeaponDefs.index_of(str(w))]["id"] == str(w) and not ws.has(str(w)):
				ws.append(str(w))
		if not ws.is_empty():
			s.player_weapons = ws
	s.player_counts = bool(d.get("player_counts", false))
	s.player_respawn = bool(d.get("player_respawn", false))
	s.player_hero = bool(d.get("player_hero", false))
	s.time_limit = maxf(0.0, float(d.get("time_limit", 0.0)))
	s.morale = morale_on and bool(d.get("morale", true))
	s.commanders = bool(d.get("commanders", true))
	s.formation = bool(d.get("formation", true))
	var cm = d.get("commander", null)
	if cm is Array and (cm as Array).size() == 2:
		var top := 2 if morale_on else 1      # 指揮型只有士氣效果
		s.commander = [int(cm[0]) if int(cm[0]) in range(top + 1) else 0, int(cm[1]) if int(cm[1]) in range(top + 1) else 0]
	var hs = d.get("hero_style", null)
	if hs is Array and (hs as Array).size() == 2:
		s.hero_style = [str(hs[0]) if HeroStyles.has(str(hs[0])) else "", str(hs[1]) if HeroStyles.has(str(hs[1])) else ""]
	return s


func save_json(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(to_dict(), "  "))
	return true


static func load_json(path: String) -> BattleSetup:
	if not FileAccess.file_exists(path):
		return null
	var txt := FileAccess.get_file_as_string(path)
	var d = JSON.parse_string(txt)
	if not (d is Dictionary):
		return null
	return BattleSetup.from_dict(d)


## 場地名稱，有版型的連版型一起寫
func field_name() -> String:
	var got := {} if siege else FieldLayout.pick(terrain_type, layout, ground, seed_value)
	return Lang.t(BattleTerrain.TYPE_NAMES[terrain_type]) if got.is_empty() else Lang.t("{0}・{1}", [BattleTerrain.TYPE_NAMES[terrain_type], FieldLayout.find(terrain_type, got["id"])["name"]])


## 一行摘要（結算畫面、複製結果用）
func summary() -> String:
	var parts: Array[String] = []
	for side in 2:
		var rows: Array[String] = []
		var men := 0
		for r in (armies[side] if siege else BattleElephants.cap_rows(all_rows(side))):
			men += int(r["count"])
			if int(r["count"]) <= 0:
				continue
			var lo := UnitDefs.resolve(str(r["loadout"]), int(r["unit"]))
			rows.append(Lang.t("{0}({1}){2}", [UNIT_NAMES[int(r["unit"])], UnitDefs.get_def(lo)["name"], int(r["count"])]))
		parts.append(Lang.t("{0} {1}：{2}", [SIDE_NAMES[side], men if not waves[side].is_empty() else side_total(side), Lang.list(rows)]))
	var who := "觀戰"
	if player_side >= 0:
		var ws: Array[String] = []
		for w in player_weapons:
			ws.append(str(WeaponDefs.get_def(WeaponDefs.index_of(str(w)))["name"]))
		if player_hero:
			ws = [str(HeroDefs.HERO["title"])]
		who = Lang.t("{0}・{1}・{2}{3}", [SIDE_NAMES[player_side], "騎馬" if player_mounted else "步行", Lang.list(ws, "／"), "（計入人數）" if player_counts else ""])
	return Lang.t("{0}　{1}　地圖 {2} m{3}　｜　{4}　｜　玩家：{5}", [field_name(), Lang.t("種子 {0}", [seed_value]), resolved_map_size(), ("" if morale or not morale_on else Lang.t("　不計士氣")) + ("" if formation else Lang.t("　不計陣型完整性")), "　".join(parts), who])
