class_name WorldState
extends RefCounted
## 大地圖的世界資料與時間推進。只有資料與規則，不碰畫面，所以可以存檔、也可以不開畫面直接跑測試。
## 時間以固定的 TICK 一步一步推進（跟畫面幀率無關）：同一份存檔、同樣的命令，結果永遠一樣。
##
## 軍隊 = {"id", "name", "nation", "pos", "go", "inside", "troops", "refill", "heal"}
##   go      要去哪：{"kind": "" 不動｜"point" 地點｜"town" 據點｜"party" 追軍隊, "at": Vector2, "id": String}
##   inside  所在據點 id（"" = 在野外）
##   troops  名冊，固定順序的列 [{"loadout", "unit", "cap" 編成人數, "n" 健康, "w" 傷兵}]。
##           loadout 跟 BattleSetup.armies、BattleResult 用同一個 id；順序固定，因為開戰名單的順序會影響勝負
##   rest    休整到第幾個 tick 為止（戰敗後；這之前不補兵、領主不出城）
##   refill／heal  補兵、療傷不到一人的零頭

const TICK := 0.05                         # 小時
const VERSION := 2
const SAVE_PATH := "user://world_save.json"

var ticks := 0
var parties: Array = []
## 這一步發生的事，畫面讀完自己清掉：[{"kind": "arrive"｜"meet"｜"stop", "party": id, "id": 對象 id}]。不存檔
var events: Array = []


static func new_game() -> WorldState:
	var w := WorldState.new()
	for d in WorldDefs.PARTIES:
		var troops: Array = []
		for r in TroopTree.army_rows(d["nation"], int(d["size"])):
			troops.append({"loadout": r["loadout"], "unit": r["unit"], "cap": r["count"], "n": r["count"], "w": 0})
		w.parties.append({"id": d["id"], "name": d["name"], "nation": d["nation"], "pos": d["at"],
			"go": _no_go(), "inside": "", "troops": troops, "refill": 0.0, "heal": 0.0, "rest": 0})
	return w


static func _no_go() -> Dictionary:
	return {"kind": "", "at": Vector2.ZERO, "id": ""}


# ---------------------------------------------------------------------------
# 查詢
# ---------------------------------------------------------------------------
func party(id: String) -> Dictionary:
	for p in parties:
		if p["id"] == id:
			return p
	return {}


func player() -> Dictionary:
	return party(WorldDefs.PLAYER)


func hours() -> float:
	return ticks * TICK


## 開局是第 1 天早上 6 點
func date_text() -> String:
	var h := hours() + 6.0
	return "第 %d 天　%02d:%02d" % [int(h / 24.0) + 1, int(h) % 24, int(h * 60.0) % 60]


static func count(p: Dictionary, key: String) -> int:
	var n := 0
	for r in p["troops"]:
		n += int(r[key])
	return n


## 健康的人裡，步兵、弓兵、騎兵各多少
static func by_unit(p: Dictionary) -> Array[int]:
	var out: Array[int] = [0, 0, 0]
	for r in p["troops"]:
		out[int(r["unit"])] += int(r["n"])
	return out


## 目前每小時走幾單位：人數（傷兵也要帶著走）、騎兵比例、腳下地形
static func speed(p: Dictionary) -> float:
	var n := count(p, "n") + count(p, "w")
	var cav := float(by_unit(p)[2]) / maxf(n, 1)
	return WorldDefs.BASE_SPEED * (1.0 - minf(n * WorldDefs.SIZE_SLOW, WorldDefs.SIZE_SLOW_MAX)) \
		* (1.0 + WorldDefs.CAV_FAST * cav) * float(WorldDefs.TERRAIN_SPEED[WorldDefs.terrain_at(p["pos"])])


# ---------------------------------------------------------------------------
# 命令
# ---------------------------------------------------------------------------
func go_point(id: String, at: Vector2) -> void:
	_go(id, "point", WorldDefs.clamp_to_map(at), "")


func go_town(id: String, town: String) -> void:
	_go(id, "town", WorldDefs.settlement(town)["at"], town)


func go_party(id: String, target: String) -> void:
	_go(id, "party", party(target)["pos"], target)


func stop(id: String) -> void:
	party(id)["go"] = _no_go()


func _go(id: String, kind: String, at: Vector2, target: String) -> void:
	var p := party(id)
	if kind == "town" and p["inside"] == target:
		return
	p["inside"] = ""
	p["go"] = {"kind": kind, "at": at, "id": target}


# ---------------------------------------------------------------------------
# 時間推進
# ---------------------------------------------------------------------------
func tick() -> void:
	ticks += 1
	for p in parties:
		_move(p)
		_recover(p)
		_back_to_post(p)


## 領主戰敗後在據點休整、補滿了就回開局的位置（第 4 步做領主行動時換掉）
func _back_to_post(p: Dictionary) -> void:
	if p["id"] == WorldDefs.PLAYER or p["inside"] == "" or ticks < int(p["rest"]) or missing(p) > 0 or count(p, "w") > 0:
		return
	for d in WorldDefs.PARTIES:
		if d["id"] == p["id"]:
			go_point(p["id"], d["at"])


func pass_hours(h: float) -> void:
	for i in int(h / TICK):
		tick()


func nearest_town(p: Dictionary) -> Dictionary:
	var best := {}
	for s in WorldDefs.SETTLEMENTS:
		if s["nation"] == p["nation"] and (best.is_empty() or p["pos"].distance_to(s["at"]) < p["pos"].distance_to(best["at"])):
			best = s
	return best


## 戰敗：直接回到最近的己方據點，休整 h 小時。回傳那個據點
func fall_back(id: String, h: float) -> Dictionary:
	var p := party(id)
	var s := nearest_town(p)
	p["go"] = _no_go()
	p["pos"] = gate(s)
	p["inside"] = s["id"]
	p["rest"] = ticks + int(h / TICK)
	return s


## 撤退：往最近的己方據點退一段
func step_back(id: String, dist: float) -> void:
	var p := party(id)
	p["pos"] = (p["pos"] as Vector2).move_toward(gate(nearest_town(p)), dist)


## 據點的入口在南側：停在門口，出城時不會卡在城裡
static func gate(s: Dictionary) -> Vector2:
	return (s["at"] as Vector2) + Vector2(0, WorldDefs.CONTACT)


func _move(p: Dictionary) -> void:
	var go: Dictionary = p["go"]
	if go["kind"] == "":
		return
	if go["kind"] == "party":
		var q := party(go["id"])
		if q.is_empty() or q["inside"] != "":
			# 目標不見了或躲進據點：停下來
			p["go"] = _no_go()
			events.append({"kind": "stop", "party": p["id"], "id": go["id"]})
			return
		go["at"] = q["pos"]
	var reach := 0.0 if go["kind"] == "point" else WorldDefs.CONTACT
	var step := speed(p) * TICK
	var d: float = (p["pos"] as Vector2).distance_to(go["at"])
	if d > reach + step:
		p["pos"] = (p["pos"] as Vector2).move_toward(go["at"], step)
		return
	p["go"] = _no_go()
	match go["kind"]:
		"point":
			p["pos"] = go["at"]
			events.append({"kind": "stop", "party": p["id"], "id": ""})
		"town":
			p["pos"] = gate(WorldDefs.settlement(go["id"]))
			if WorldDefs.settlement(go["id"])["nation"] == p["nation"]:
				p["inside"] = go["id"]
			events.append({"kind": "arrive", "party": p["id"], "id": go["id"]})
		"party":
			events.append({"kind": "meet", "party": p["id"], "id": go["id"]})


## 傷兵恢復（到處都會，據點裡較快）與補兵（只有在己方據點裡）
func _recover(p: Dictionary) -> void:
	var town: bool = p["inside"] != ""
	var w := count(p, "w")
	if w > 0:
		p["heal"] += w * (WorldDefs.HEAL_TOWN if town else WorldDefs.HEAL_FIELD) * TICK
		while p["heal"] >= 1.0 and w > 0:
			p["heal"] -= 1.0
			w -= 1
			var r := _most(p, func(e): return int(e["w"]))
			r["w"] -= 1
			r["n"] += 1
	else:
		p["heal"] = 0.0
	if town and missing(p) > 0 and ticks >= int(p["rest"]):
		p["refill"] += WorldDefs.REFILL_PER_HOUR * TICK
		while p["refill"] >= 1.0 and missing(p) > 0:
			p["refill"] -= 1.0
			_most(p, func(e): return int(e["cap"]) - int(e["n"]) - int(e["w"]))["n"] += 1
	else:
		p["refill"] = 0.0


## 離原本編成還缺幾人（傷兵會好，不算缺）
static func missing(p: Dictionary) -> int:
	return count(p, "cap") - count(p, "n") - count(p, "w")


## 名冊裡 f 最大的那一列（一樣大取前面的）
static func _most(p: Dictionary, f: Callable) -> Dictionary:
	var best: Dictionary = p["troops"][0]
	for r in p["troops"]:
		if f.call(r) > f.call(best):
			best = r
	return best


# ---------------------------------------------------------------------------
# 存檔：JSON。位置與零頭用完整精度，讀回來接著跑要跟沒存過完全一樣
# ---------------------------------------------------------------------------
func to_dict() -> Dictionary:
	var out: Array = []
	for p in parties:
		var d: Dictionary = p.duplicate(true)
		d["pos"] = [p["pos"].x, p["pos"].y]
		d["go"]["at"] = [p["go"]["at"].x, p["go"]["at"].y]
		out.append(d)
	return {"version": VERSION, "ticks": ticks, "parties": out}


## 格式不對（壞檔、版本不同、少了玩家）回傳 null
static func from_dict(d: Dictionary) -> WorldState:
	if int(d.get("version", 0)) != VERSION or not (d.get("parties") is Array):
		return null
	var w := WorldState.new()
	w.ticks = int(d["ticks"])
	for s in d["parties"]:
		var p: Dictionary = s.duplicate(true)
		p["pos"] = Vector2(s["pos"][0], s["pos"][1])
		p["go"]["at"] = Vector2(s["go"]["at"][0], s["go"]["at"][1])
		p["rest"] = int(p["rest"])
		for r in p["troops"]:
			for k in ["unit", "cap", "n", "w"]:
				r[k] = int(r[k])          # JSON 的數字讀回來都是小數
		w.parties.append(p)
	return null if w.player().is_empty() else w


func save_json(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(to_dict(), "\t", true, true))
	return true


static func load_json(path: String) -> WorldState:
	if not FileAccess.file_exists(path):
		return null
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	return from_dict(d) if d is Dictionary else null
