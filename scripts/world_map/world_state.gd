class_name WorldState
extends RefCounted
## 大地圖的世界資料與時間推進。只有資料與規則，不碰畫面，所以可以存檔、也可以不開畫面直接跑測試。
## 時間以固定的 TICK 一步一步推進（跟畫面幀率無關）：同一份存檔、同樣的命令，結果永遠一樣。
##
## 軍隊 = {"id", "name", "nation", "pos", "go", "inside", "troops", "refill", "heal"}
##   go      要去哪：{"kind": "" 不動｜"point" 地點｜"town" 據點｜"party" 追軍隊, "at": Vector2, "id": String}
##           有烘焙地圖時多一個 "path"：繞路的轉折點，最後一點是終點
##   inside  所在據點 id（"" = 在野外）
##   troops  名冊，固定順序的列 [{"loadout", "unit", "cap" 編成人數, "n" 健康, "w" 傷兵}]。
##           loadout 跟 BattleSetup.armies、BattleResult 用同一個 id；順序固定，因為開戰名單的順序會影響勝負。
##           玩家的列多一個 "xp" 士兵經驗，見 WorldUpgrade
##   mates_pay／mates_eat  玩家才有：夥伴每天的薪水、吃幾份糧（WorldCompanions.sync 算好放著，沒有夥伴就沒有）
##   rest    休整到第幾個 tick 為止（戰敗後；這之前不補兵、領主不出城）
##   fight   正在跟哪支軍隊交戰（"" = 沒有；只有領主對領主，玩家的戰鬥在戰場打）
##   safe    到第幾個 tick 為止不會被追（玩家打完、撤離之後）
##   plan／since／skip／leg／stay  領主行動用：在做什麼、從何時開始追、到何時不追人、巡邏第幾段、在駐地待到何時
##   siege   正在圍哪座據點（"" = 沒有），見 WorldSiege
##   march   跟著大軍行軍時整隊的速度（0 = 照自己的速度）
##   sum     人數與速度的暫存，見 sums()；不存檔
##   refill／heal  補兵、療傷不到一人的零頭

const TICK := 0.05                         # 小時
const GRAIN := 0.000001                    # 零頭取到這個精度：JSON 讀回來會差最後一位
const VERSION := 3
const SAVE_PATH := "user://world_save.json"            # A、B 原型；其他地圖各有一份，見 save_path()

static var save_far := true                # 遠處省算；試走時選「全部看得到」會關掉
var ticks := 0
var asking := false                        # 有畫面在走、可以跳視窗問玩家要不要親自守城；沒有就照公式算。不存檔
var parties: Array = []
## 正在交戰的領主（WorldFight）
var fights: Array = []
## 這一步發生的事，畫面讀完自己清掉。不存檔：
##   {"kind": "arrive"｜"meet"｜"busy"｜"stop", "party": id, "id": 對象 id}；meet 的 party 不是玩家時 = 玩家被追上
##   {"kind": "news", "text": 發生什麼事}
##   {"kind": "eco", "party": 玩家, "text"}：缺糧、發不出軍餉（WorldEco）；{"kind": "gone", "id"}：強盜被打散（WorldBandits）
##   {"kind": "raid", "text" 消息｜"", "toast" 跳出來的提示｜""}：境外部落入侵的消息
##   {"kind": "pact", "nations": [兩國], "text"}：宣戰、停戰、訂和約
##   {"kind": "call", "nation", "text", "target"}：國王召集領主
##   {"kind": "siege", "party": 玩家, "id": 據點}：玩家圍的城準備好了
##   {"kind": "besieged"｜"defend", "party": 玩家, "id": 據點}：玩家待的據點被圍、敵軍要攻城了
##   {"kind": "expelled", "id": 據點, "to": 退到哪}：玩家待的據點被攻下
var events: Array = []
## 據點易主、守軍、圍城（WorldSiege）
var owners := {}
var guards := {}
var sieges: Array = []
## 國王召集（WorldCampaign）
var campaigns: Array = []
## 五國之間交戰、停戰、和平（WorldDiplomacy）；空的 = 沒有外交，都是敵人
var diplomacy := WorldDiplomacy.fresh()
var calls := {}
## 玩家的錢、糧、徵兵紀錄（WorldEco，只有五國地圖）
var eco := {}
## 境外部落入侵（WorldTribes）
var raids := WorldTribes.fresh()
## 好感、俘虜、稱王（WorldBonds）
var bonds := WorldBonds.fresh()
## 任務、旅店傭兵（WorldQuests、WorldInn）
var quests := WorldQuests.fresh()
## 夥伴（WorldCompanions）
var mates := WorldCompanions.fresh()


static func save_path() -> String:
	return SAVE_PATH if WorldDefs.map == WorldDefs.AB else "user://world_save_%s.json" % WorldDefs.map


static func new_game() -> WorldState:
	var w := WorldState.new()
	for d in WorldDefs.parties:
		w.parties.append(_new_party(d))
	if WorldEco.on():
		WorldEco.setup(w)
	WorldCompanions.sync(w)
	return w


static func _new_party(d: Dictionary) -> Dictionary:
	var troops: Array = []
	# 五國領主帶一成左右的第 1 階兵；玩家與境外部落照原本的編成
	var recruits := 0.0 if d["id"] == WorldDefs.PLAYER or WorldTribes.has(d["nation"]) else TroopTree.LORD_RECRUITS
	for r in TroopTree.army_rows(d.get("army", d["nation"]), int(d["size"]), recruits):
		troops.append({"loadout": r["loadout"], "unit": r["unit"], "cap": r["count"], "n": r["count"], "w": 0})
	return {"id": d["id"], "name": d["name"], "nation": d["nation"], "pos": d["at"],
		"go": _no_go(), "inside": d.get("inside", ""), "troops": troops, "refill": 0.0, "heal": 0.0, "rest": 0,
		"fight": "", "safe": 0, "plan": "", "since": 0, "skip": 0, "leg": 0, "stay": 0, "siege": "", "march": 0.0, "village": d.get("village", false)}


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


## 每一步都要用的人數（n、w、cap）、平原速度（speed）、兵力（str）：名冊沒變就不重算。
## 改了領主的名冊之後要呼叫 changed()，不然人數、速度會是舊的；玩家的名冊很多地方會改，所以不記，每次重算
static func sums(p: Dictionary) -> Dictionary:
	if p.has("sum"):
		return p["sum"]
	var s := {"n": count(p, "n"), "w": count(p, "w"), "cap": count(p, "cap"), "speed": _flat_speed(p), "str": WorldBattle.party_strength(p)}
	if p["id"] != WorldDefs.PLAYER:
		p["sum"] = s
	return s


static func changed(p: Dictionary) -> void:
	p.erase("sum")


## 健康的人裡，步兵、弓兵、騎兵各多少
static func by_unit(p: Dictionary) -> Array[int]:
	var out: Array[int] = [0, 0, 0]
	for r in p["troops"]:
		out[int(r["unit"])] += int(r["n"])
	return out


## 目前每小時走幾單位：人數（傷兵也要帶著走）、騎兵比例、腳下地形
static func speed(p: Dictionary) -> float:
	return _flat_speed(p) * float(WorldDefs.TERRAIN_SPEED[WorldDefs.terrain_at(p["pos"])])


static func _flat_speed(p: Dictionary) -> float:
	var n := count(p, "n") + count(p, "w")
	var cav := float(by_unit(p)[2]) / maxf(n, 1)
	return WorldDefs.BASE_SPEED * WorldDefs.pace * (1.0 - minf(n * WorldDefs.SIZE_SLOW, WorldDefs.SIZE_SLOW_MAX)) \
		* (1.0 + WorldDefs.CAV_FAST * cav) * float(p.get("slow", 1.0)) * (WorldSkills.speed_mult() if p["id"] == WorldDefs.PLAYER else 1.0)


## 看得到多遠：基本距離，玩家再乘斥侯
static func sight(p: Dictionary) -> float:
	return WorldDefs.SIGHT * WorldDefs.stretch * (WorldSkills.sight_mult() if p["id"] == WorldDefs.PLAYER else 1.0)


# ---------------------------------------------------------------------------
# 命令
# ---------------------------------------------------------------------------
## 三個都回傳走不走得到（只有烘焙的地圖會走不到）；走不到就維持原本的命令
func go_point(id: String, at: Vector2) -> bool:
	return _go(id, "point", WorldDefs.clamp_to_map(at), "")


func go_town(id: String, town: String) -> bool:
	return _go(id, "town", WorldDefs.settlement(town)["at"], town)


func go_party(id: String, target: String) -> bool:
	return _go(id, "party", party(target)["pos"], target)


func stop(id: String) -> void:
	party(id)["go"] = _no_go()


func _go(id: String, kind: String, at: Vector2, target: String) -> bool:
	var p := party(id)
	if kind == "town" and p["inside"] == target:
		return true
	var go := {"kind": kind, "at": at, "id": target}
	if WorldDefs.grid:
		# 據點走到門口；其他走到最近的、過得去的地方
		go["path"] = WorldDefs.grid.find_path(p["pos"], gate(WorldDefs.settlement(target)) if kind == "town" else at)
		if go["path"].is_empty():
			return false
		if kind == "point":
			go["at"] = go["path"][-1]
	p["inside"] = ""
	p["siege"] = ""
	p["march"] = 0.0
	p["go"] = go
	return true


## 照現在的路線走完還要幾小時（站著、在 A、B 原型地圖上是 0）
static func hours_left(p: Dictionary) -> float:
	return path_hours(p, p["go"]["path"]) if p["go"].has("path") else 0.0


static func path_hours(p: Dictionary, path: PackedVector2Array) -> float:
	return WorldDefs.grid.path_cost(p["pos"], path) / (speed(p) / float(WorldDefs.TERRAIN_SPEED[WorldDefs.terrain_at(p["pos"])]))


# ---------------------------------------------------------------------------
# 時間推進
# ---------------------------------------------------------------------------
## 離玩家遠的軍隊算得粗一點：判斷的間隔拉長、幾步併成一步。規則相同，結果只會有細微差別
func tick() -> void:
	ticks += 1
	var every := int(WorldDefs.LORD_THINK / TICK)
	var me: Vector2 = player()["pos"]
	var far_from := maxf(WorldDefs.FAR_FROM_PLAYER * WorldDefs.stretch, sight(player()) + WorldDefs.FAR_MARGIN * WorldDefs.stretch)
	for k in parties.size():
		var p: Dictionary = parties[k]
		var far: bool = save_far and WorldDefs.grid != null and me.distance_to(p["pos"]) > far_from
		var idle: bool = p["inside"] == "" and p["go"]["kind"] == ""      # 剛走到、站在野外的不能等太久
		if p["id"] != WorldDefs.PLAYER and (ticks + k) % (int(WorldDefs.FAR_THINK / TICK) if far and not idle else every) == 0:
			WorldLords.think(self, p)
		if not far:
			_move(p, 1)
			_recover(p, 1)
		elif (ticks + k) % WorldDefs.FAR_STEP == 0:
			_move(p, WorldDefs.FAR_STEP)
			_recover(p, WorldDefs.FAR_STEP)
	for f in fights.duplicate():
		if ticks >= int(f["until"]):
			var won := WorldFight.step(self, f)
			if won >= 0:
				_end_fight(f, won == 0)
	if WorldSiege.on():
		WorldDiplomacy.tick(self)              # 在圍城前面：剛停戰的那一步就不會再攻打
		WorldSiege.tick(self)
		WorldCampaign.tick(self)
		WorldTribes.tick(self)
		WorldBonds.tick(self)
	if WorldEco.on():
		WorldEco.tick(self)
		WorldQuests.tick(self)
		WorldCompanions.tick(self)


# ---------------------------------------------------------------------------
# 領主對領主：碰上後在原地打，隨時間消耗，分出勝負或一方撤退才結束（WorldClash）
# ---------------------------------------------------------------------------
func _begin_fight(a: Dictionary, b: Dictionary) -> void:
	var sa := WorldFight.team(self, a["id"], a["pos"])
	var sb := WorldFight.team(self, b["id"], a["pos"])
	for p in sa + sb:
		p["go"] = _no_go()
		p["fight"] = b["id"] if p in sa else a["id"]
	var ids := func(t: Array): return t.slice(1).map(func(p): return p["id"])
	fights.append({"a": a["id"], "b": b["id"], "al": ids.call(sa), "bl": ids.call(sb), "until": ticks + int(WorldDefs.CLASH_STEP / TICK), "clash": WorldClash.begin(hash([ticks, a["id"], b["id"]]))})
	events.append({"kind": "news", "text": "%s 與 %s 開戰" % [WorldFight.title(sa, _who), WorldFight.title(sb, _who)]})


func _end_fight(f: Dictionary, won: bool) -> void:
	WorldFight.clear(self, f)
	var a: Array = WorldFight.side(f, 0).map(party)
	var b: Array = WorldFight.side(f, 1).map(party)
	var win := a if won else b
	var lose := b if won else a
	if WorldBonds.on():
		var saved: Array = []                  # 敗方正在圍城：城裡的人被救了
		for id in lose.map(func(p): return p["siege"]):
			if id != "":
				saved = WorldSiege.defenders(self, id)
		WorldBonds.lords_fought(self, win, lose, saved)
	var t := {}
	for p in lose:
		var s := fall_back(p["id"], WorldDefs.REST_HOURS)
		t = s if t.is_empty() else t
	WorldDiplomacy.battle(self, win[0]["nation"], lose[0]["nation"])
	events.append({"kind": "news", "text": "%s 擊敗 %s，%s 退回%s" % [WorldFight.title(win, _who), WorldFight.title(lose, _who), lose[0]["name"], t["name"]]})


## 消息裡的稱呼：五國地圖領主很多，後面加國名
static func _who(p: Dictionary) -> String:
	return p["name"] + ("（%s）" % TroopTree.faction(p["nation"])["name"] if WorldDefs.grid else "")


func pass_hours(h: float) -> void:
	var was := asking
	asking = false                             # 玩家在休養或被關著，不能上場
	for i in int(h / TICK):
		tick()
	asking = was


## 最近的己方據點。有烘焙地圖時，直線最近的三座再比誰走過去比較快（隔著山或河的不算近）
func nearest_town(p: Dictionary) -> Dictionary:
	var own := WorldDefs.settlements.filter(func(s): return WorldSiege.nation(self, s) == p["nation"])
	if not sieges.is_empty():                  # 被圍的進不去，除非只剩那些
		var open := own.filter(func(s): return WorldSiege.at(self, s["id"]).is_empty())
		own = own if open.is_empty() else open
	own.sort_custom(func(a, b): return p["pos"].distance_to(a["at"]) < p["pos"].distance_to(b["at"]))
	if WorldDefs.grid == null:
		return own[0]
	var best := {}
	var cost := INF
	for s in own.slice(0, 3):
		if (p["pos"] as Vector2).distance_to(gate(s)) >= cost:
			break                              # 直線都比較遠，不用再找路
		var c := WorldDefs.grid.path_cost(p["pos"], WorldDefs.grid.find_path(p["pos"], gate(s)))
		if c < cost:
			cost = c
			best = s
	return best if not best.is_empty() else own[0]      # 站在走不出去的地方：直線最近的


## 領主的駐地；丟了就暫時以最近的己方據點為家，收復後自動回來
static func home(w: WorldState, p: Dictionary) -> Dictionary:
	if WorldTribes.has(p["nation"]):
		return WorldTribes.base(w, p)
	var s := WorldDefs.settlement(WorldDefs.party_def(p["id"]).get("seat", ""))
	if s.is_empty() or WorldSiege.nation(w, s) == p["nation"]:
		return s
	var town := WorldDefs.settlement(s.get("town", s["id"]))
	for r in WorldDefs.grid.roads(town["id"]):
		if WorldSiege.nation(w, WorldDefs.settlement(r[0])) == p["nation"]:
			return WorldDefs.settlement(r[0])
	return s


## 戰敗：直接回到最近的己方據點，休整 h 小時。回傳那個據點。沒有根據地的境外部落離開地圖
func fall_back(id: String, h: float) -> Dictionary:
	var p := party(id)
	if WorldBandits.is_one(p):                 # 強盜沒有據點：打輸就散了
		WorldBandits.remove(self, p)
		return {}
	if WorldTribes.homeless(self, p):
		return WorldTribes.leave(self, p)
	var s := nearest_town(p)
	p["go"] = _no_go()
	p["siege"] = ""
	p["march"] = 0.0
	WorldCampaign.leave(self, p)
	p["pos"] = gate(s)
	p["inside"] = s["id"]
	p["rest"] = ticks + int(h / TICK)
	return s


## 撤退：往最近的己方據點退一段
func step_back(id: String, dist: float) -> void:
	var p := party(id)
	var to := (p["pos"] as Vector2).move_toward(gate(nearest_town(p)), dist)
	if WorldDefs.grid:                         # 直線退會退到山裡或水裡：改成旁邊走得到的地方，沒有就不動
		var free := WorldDefs.grid.open_near(to)
		to = p["pos"] if free == Vector2.INF else free
	p["pos"] = to


## 據點的入口在南側：停在門口，出城時不會卡在城裡
static func gate(s: Dictionary) -> Vector2:
	return (s["at"] as Vector2) + Vector2(0, WorldDefs.reach(s))


## steps = 一次走幾步的量
func _move(p: Dictionary, steps: int) -> void:
	var go: Dictionary = p["go"]
	if go["kind"] == "" or p["fight"] != "":
		return
	if go["kind"] == "party":
		var q := party(go["id"])
		if q.is_empty() or q["inside"] != "" or (ticks < int(q["safe"]) and p["id"] != WorldDefs.PLAYER):
			# 目標不見了或躲進據點：停下來
			p["go"] = _no_go()
			events.append({"kind": "stop", "party": p["id"], "id": go["id"]})
			return
		go["at"] = q["pos"]
	var reach: float = WorldDefs.CONTACT if go["kind"] == "party" else (0.0 if go["kind"] == "point" else WorldDefs.reach(WorldDefs.settlement(go["id"])))
	var flat: float = sums(p)["speed"] if p["march"] == 0.0 else minf(sums(p)["speed"], p["march"])
	var step: float = flat * float(WorldDefs.TERRAIN_SPEED[WorldDefs.terrain_at(p["pos"])]) * TICK * steps
	if go.has("path"):
		if _follow_path(p, reach, step):
			return
	elif (p["pos"] as Vector2).distance_to(go["at"]) > reach + step:
		p["pos"] = (p["pos"] as Vector2).move_toward(go["at"], step)
		return
	p["go"] = _no_go()
	match go["kind"]:
		"point":
			p["pos"] = go["at"]
			events.append({"kind": "stop", "party": p["id"], "id": ""})
		"town":
			var s := WorldDefs.settlement(go["id"])
			var mine: bool = WorldSiege.nation(self, s) == p["nation"]
			if mine and (p["village"] or s["kind"] != "village") and WorldSiege.at(self, s["id"]).is_empty():
				p["pos"] = gate(s)              # 進城；敵方據點、被圍的、村莊就停在外面
				p["inside"] = go["id"]
			elif p["plan"] == "siege" and p["id"] != WorldDefs.PLAYER:
				WorldSiege.arrive(self, p, s)
			elif mine and p["id"] != WorldDefs.PLAYER and p["plan"] != "flee" and p["plan"] != "refill":
				WorldSiege.help(self, p, s["id"])
			events.append({"kind": "arrive", "party": p["id"], "id": go["id"]})
			if p["id"] == WorldDefs.PLAYER:
				WorldQuests.arrived(self, go["id"])
		"party":
			var q := party(go["id"])
			if p["id"] != WorldDefs.PLAYER and q["fight"] == "" and WorldSiege.help(self, p, q["siege"]):
				pass                           # 攻城打到一半，從城外殺過去
			elif p["id"] == WorldDefs.PLAYER and q["fight"] == "" and WorldSiege.storming(self, q) and WorldDiplomacy.foes(self, p, q):
				WorldSiege.halt(self, q["siege"])      # 停下攻城，回頭迎戰玩家
				events.append({"kind": "meet", "party": p["id"], "id": q["id"]})
			elif q["fight"] != "" or WorldSiege.storming(self, q):
				events.append({"kind": "busy", "party": p["id"], "id": q["id"]})
			elif p["id"] == WorldDefs.PLAYER or q["id"] == WorldDefs.PLAYER:
				events.append({"kind": "meet", "party": p["id"], "id": q["id"]})
			elif WorldDiplomacy.foes(self, p, q):
				_begin_fight(p, q)


## 沿繞路的轉折點走一步。回傳 false = 已經到了
func _follow_path(p: Dictionary, reach: float, step: float) -> bool:
	var go: Dictionary = p["go"]
	var path: PackedVector2Array = go["path"]
	# 目標離得遠時，走遠一點才重新找路：找路要幾毫秒，遠處差一點方向也不影響
	if go["kind"] == "party" and path[-1].distance_to(go["at"]) > maxf(WorldDefs.CONTACT * 0.5, (p["pos"] as Vector2).distance_to(go["at"]) * 0.1):
		var again := WorldDefs.grid.find_path(p["pos"], go["at"])      # 目標走遠了：重新找路
		if not again.is_empty():
			path = again
	if path.size() == 1 and (p["pos"] as Vector2).distance_to(path[0]) <= (reach if go["kind"] == "party" else 0.0) + step:
		return false
	var left := step
	while left > 0.0:
		var d: float = (p["pos"] as Vector2).distance_to(path[0])
		p["pos"] = (p["pos"] as Vector2).move_toward(path[0], left)
		left -= d
		if left <= 0.0 or path.size() == 1:
			break
		path.remove_at(0)
	go["path"] = path
	return true


## 傷兵恢復（到處都會，據點裡較快）與補兵（只有在己方據點裡）
func _recover(p: Dictionary, steps: int) -> void:
	var town: bool = p["inside"] != ""
	var s := sums(p)
	var w: int = s["w"]
	if w == 0 and p["heal"] == 0.0 and p["refill"] == 0.0 and (not town or s["n"] >= s["cap"]):
		return                                 # 大多數時候都沒事做
	if w > 0:
		p["heal"] += w * (WorldDefs.HEAL_TOWN if town else WorldDefs.HEAL_FIELD) * TICK * steps \
			* (WorldEco.HUNGRY_HEAL if p["id"] == WorldDefs.PLAYER and WorldEco.hungry(self) else 1.0) \
			* (WorldSkills.heal_mult() if p["id"] == WorldDefs.PLAYER else 1.0)
		p["heal"] = snappedf(p["heal"], GRAIN)
		while p["heal"] >= 1.0 and w > 0:
			p["heal"] = snappedf(p["heal"] - 1.0, GRAIN)      # 減完再取一次，存檔讀回來才會一模一樣
			w -= 1
			var r := _most(p, func(e): return int(e["w"]))
			r["w"] -= 1
			r["n"] += 1
			changed(p)
	else:
		p["heal"] = 0.0
	if town and missing(p) > 0 and ticks >= int(p["rest"]) and (sieges.is_empty() or WorldSiege.at(self, p["inside"]).is_empty()):
		p["refill"] += WorldDefs.REFILL_PER_HOUR * TICK * steps
		p["refill"] = snappedf(p["refill"], GRAIN)
		while p["refill"] >= 1.0 and missing(p) > 0:
			p["refill"] = snappedf(p["refill"] - 1.0, GRAIN)      # 減完再取一次，存檔讀回來才會一模一樣
			_most(p, func(e): return int(e["cap"]) - int(e["n"]) - int(e["w"]))["n"] += 1
			changed(p)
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
		d.erase("sum")
		d["pos"] = [p["pos"].x, p["pos"].y]
		d["go"]["at"] = [p["go"]["at"].x, p["go"]["at"].y]
		if d["go"].has("path"):
			d["go"]["path"] = Array(p["go"]["path"]).map(func(q): return [q.x, q.y])
		out.append(d)
	return {"version": VERSION, "map": WorldDefs.map, "size": [WorldDefs.size.x, WorldDefs.size.y], "ticks": ticks, "parties": out, "fights": fights.duplicate(true),
		"owners": owners.duplicate(true), "guards": guards.duplicate(), "sieges": sieges.duplicate(true),
		"campaigns": campaigns.duplicate(true), "calls": calls.duplicate(), "raids": raids.duplicate(true), "diplomacy": diplomacy.duplicate(true), "eco": eco.duplicate(true), "bonds": bonds.duplicate(true),
		"quests": quests.duplicate(true), "mates": WorldCompanions.write(mates)}


## 格式不對（壞檔、版本不同、別張地圖的、地圖大小變了、少了玩家）回傳 null
static func from_dict(d: Dictionary) -> WorldState:
	if int(d.get("version", 0)) != VERSION or not (d.get("parties") is Array) \
			or d.get("map", WorldDefs.AB) != WorldDefs.map:
		return null
	if WorldGrid.vec(d.get("size", [WorldDefs.AB_SIZE.x, WorldDefs.AB_SIZE.y])) != WorldDefs.size:
		return null                            # 地圖放大之前存的，位置都對不上
	var w := WorldState.new()
	w.ticks = int(d["ticks"])
	for s in d["parties"]:
		var p: Dictionary = s.duplicate(true)
		p["pos"] = Vector2(s["pos"][0], s["pos"][1])
		p["go"]["at"] = Vector2(s["go"]["at"][0], s["go"]["at"][1])
		if p["go"].has("path"):
			p["go"]["path"] = PackedVector2Array(s["go"]["path"].map(WorldGrid.vec))
		for k in ["rest", "safe", "since", "skip", "leg", "stay"]:
			p[k] = int(p.get(k, 0))
		p["village"] = bool(p.get("village", false))
		p["siege"] = str(p.get("siege", ""))
		p["march"] = float(p.get("march", 0.0))
		for k in ["heal", "refill"]:
			p[k] = snappedf(p[k], GRAIN)
		for r in p["troops"]:
			for k in ["unit", "cap", "n", "w"]:
				r[k] = int(r[k])          # JSON 的數字讀回來都是小數
			if r.has("xp"):
				r["xp"] = int(r["xp"])
		p["troops"] = _merge_replaced(p["troops"])
		w.parties.append(p)
	for f in d["fights"]:
		w.fights.append({"a": f["a"], "b": f["b"], "al": f.get("al", []), "bl": f.get("bl", []), "until": int(f["until"]),
			"clash": WorldClash.read(f["clash"]) if f.has("clash") else WorldClash.begin(hash([f["a"], f["b"]]))})
	for id in d.get("owners", {}):             # 據點改名、拿掉之後，舊的紀錄不要留著
		if not WorldDefs.settlement(id).is_empty():
			w.owners[id] = d["owners"][id].duplicate()
	for id in d.get("guards", {}):
		if not WorldDefs.settlement(id).is_empty():
			w.guards[id] = snappedf(d["guards"][id], 0.01)
	for g in d.get("sieges", []):
		if not WorldDefs.settlement(g["town"]).is_empty():
			w.sieges.append({"town": g["town"], "nation": g["nation"], "since": int(g["since"]), "until": int(g["until"]), "storm": bool(g["storm"])})
			if g.has("engine"):
				w.sieges[-1]["engine"] = str(g["engine"])
			if g["storm"]:
				w.sieges[-1]["clash"] = WorldClash.read(g["clash"]) if g.has("clash") else WorldClash.begin(hash(g["town"]))
				w.sieges[-1]["aid"] = g.get("aid", []).duplicate()
				w.sieges[-1]["hurt"] = float(g.get("hurt", 0.0))
	for c in d.get("campaigns", []):
		var e: Dictionary = c.duplicate(true)
		for k in ["since", "march"]:
			e[k] = int(e[k])
		if not WorldDefs.settlement(e["target"]).is_empty() and not WorldDefs.settlement(e["rally"]).is_empty() \
				and e["spots"].all(func(id): return not w.party(id).is_empty()):
			w.campaigns.append(e)
	for n in d.get("calls", {}):
		w.calls[n] = int(d["calls"][n])
	w.raids = WorldTribes.read(d.get("raids", {}), w.ticks)
	if w.player().is_empty():
		return null
	w.eco = WorldEco.load_eco(w, d.get("eco", {}))
	w.bonds = WorldBonds.read(d.get("bonds", {}))
	w.diplomacy = WorldDiplomacy.read(d.get("diplomacy", {}), w.ticks)
	w.quests = WorldQuests.read(d.get("quests", {}))
	w.mates = WorldCompanions.read(d.get("mates", {}))
	WorldCompanions.sync(w)
	for e in WorldDefs.parties:                # 存檔之後才加進地圖的領主
		if w.party(e["id"]).is_empty() and not e["id"] in w.bonds["exiled"]:
			w.parties.append(_new_party(e))
	for p in w.parties:                        # 據點被拿掉、改到別國：不要卡在不存在的地方
		if p["inside"] != "" and (WorldDefs.settlement(p["inside"]).is_empty() or WorldSiege.nation(w, WorldDefs.settlement(p["inside"])) != p["nation"]):
			w.fall_back(p["id"], 0.0)
		if p["go"]["kind"] == "town" and WorldDefs.settlement(p["go"]["id"]).is_empty():
			p["go"] = _no_go()
	if not d.has("diplomacy"):                 # 做外交之前存的檔：現在不交戰的停手
		WorldDiplomacy.settle(w)
	return w


## 舊存檔的名冊：已經拿掉的兵種換成接手的兵種，跟原本就有的那一列併在一起（戰後回寫用 loadout 對列，不能重複）
static func _merge_replaced(rows: Array) -> Array:
	var out: Array = []
	var at := {}
	for r in rows:
		var id := TroopTree.current_id(str(r["loadout"]))
		if at.has(id):
			for k in ["cap", "n", "w"]:
				out[at[id]][k] += r[k]
			if r.has("xp"):
				out[at[id]]["xp"] = int(out[at[id]].get("xp", 0)) + int(r["xp"])
			continue
		r["loadout"] = id
		at[id] = out.size()
		out.append(r)
	return out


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
