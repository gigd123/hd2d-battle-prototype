class_name BattleTownAI
extends RefCounted
## 沒有城牆的據點裡的戰鬥（村莊戰；之後城鎮的街道戰也用這個）：雙方怎麼佈陣、電腦怎麼指揮。
## 士兵本身的打法、士氣、陣型都跟野戰同一套；繞房子由 TownNav 負責，這裡只決定每一隊去哪裡、什麼時候衝。
##
## 格局檔（TownLayouts）的 "raid" 欄位，座標是平面圖的像素（跟格局其他欄位一樣）：
##   clear    Rect2（世界座標 x、z，公尺）：攻方集結的範圍，不自動種樹
##   lanes    攻方步兵、弓兵的進村路線，一條一份：{"from": 集結點, "to": [路上的點…]}；小隊依 lane_order 分到各條
##   lane_order 第 k 隊步兵走第幾條（輪流）
##   cav_lane 攻方騎兵的路線（同格式），等步兵接敵才出發
##   foot、arc、cav 守軍的位置：[點, 面向哪一點]；隊數多於位置就從頭再排，往後退一排
##   sortie   守方騎兵的出擊路線：[路上的點…]，走完就衝；繞到攻方側面，不從自己步兵中間擠過去
##   player   玩家的起點：[當攻方, 當守方]

const THINK := 0.5
const START := 2.0                # 攻方開戰幾秒後出發
const CHARGE_R := 20.0            # 攻方步兵離敵隊這麼近就衝
const ARC_R := 40.0               # 攻方弓兵離敵隊這麼近就散開找射擊位置
const CAV_WAIT := 50.0            # 步兵一直沒接敵，騎兵最多等這麼久
const HOLD_R := 8.0              # 守軍：敵隊這麼近、中間沒有房子就迎上去
const HELP_R := 28.0              # 守軍：旁邊的隊伍打起來了，敵隊在這個距離內就去支援
const HOME_R := 24.0              # 守軍：附近這個距離內沒有敵人就回原位
const PRESS_LOSS := 0.65          # 守軍：只挨射、剩不到這個比例就衝出去
const ALARM_R := 42.0             # 攻方步兵離守軍這麼近，守方騎兵就出發繞到側面（路上約 15 秒，剛好趕上接敵）
const COMMIT_FOOT := 4.0          # 守軍：第一隊接敵幾秒後，沒事做的步兵全部投入
const FRONT := 3                  # 守軍前幾隊步兵守正面；攻方逼近時，其他隊附近沒敵人就先靠過來
const CONTACT := 5.0
const ROW := 5.0
const WIDE := 9.0

var bm: BattleManager
var nav: TownNav
var _lay: Dictionary
var _raid: Dictionary
var _timer := 0.0
var _contact_t := -1.0            # 第一次接敵的時刻
var _alarm := false                # 攻方步兵逼近了
var _lane: Array = []             # 每隊的路線（世界座標；守軍是空的）
var _leg := PackedInt32Array()    # 走到第幾點
var _home := PackedVector3Array() # 守軍原位
var _home_f := PackedVector3Array()
var _size0 := PackedInt32Array()
var _nth := PackedInt32Array()    # 同一方、同兵種的第幾隊
var _moved := PackedByteArray()   # 守軍：已經從別的路口靠過來了


func _init(p_bm: BattleManager, lay: Dictionary, p_nav: TownNav) -> void:
	bm = p_bm
	nav = p_nav
	_lay = lay
	_raid = lay["raid"]


static func has_raid(id: String) -> bool:
	return TownLayouts.FILES.has(id) and TownLayouts.card(id)["fight"] == "raid"


func _at(p: Vector2) -> Vector3:
	return TownLayouts.at(_lay, p)


## 陣營 t、兵種 u（0 步兵、1 弓兵、2 騎兵）的第 k 隊放哪裡：[集結點, 面向]
func place(t: int, u: int, k: int) -> Array:
	if t == 1:
		var spots: Array = _raid[["foot", "arc", "cav"][u]]
		var s: Array = spots[k % spots.size()]
		var at := _at(s[0])
		var f := (_at(s[1]) - at).normalized()
		at -= f * (k / spots.size()) * ROW
		return [_free(at), f]
	var ln := _lane_of(u, k)
	var from := _at(ln["from"])
	var dir := (_at(ln["to"][0]) - from).normalized()
	var right := Vector3(-dir.z, 0, dir.x)
	# 同一條路上的第幾隊
	var j := k
	if u != 2:
		j = 0
		for q in k:
			if _lane_of(u, q) == ln:
				j += 1
	var side := [0.0, 1.0, -1.0]
	return [_free(from + right * side[j % 3] * WIDE - dir * ((j / 3) * ROW + [0.0, 11.0, 0.0][u])), dir]


func _lane_of(u: int, k: int) -> Dictionary:
	if u == 2:
		return _raid["cav_lane"]
	var o: Array = _raid["lane_order"]
	return _raid["lanes"][o[k % o.size()]]


func _free(p: Vector3) -> Vector3:
	var q := nav.snap(Vector2(p.x, p.z))
	return Vector3(q.x, 0, q.y)


func player_start(side: int) -> Vector3:
	return _free(_at(_raid["player"][side]))


## 佈好陣之後呼叫一次
func start() -> void:
	_lane.clear()
	_leg.clear()
	_home.clear()
	_home_f.clear()
	_size0.clear()
	_nth.clear()
	_moved.clear()
	_contact_t = -1.0
	_alarm = false
	_timer = 0.0
	nav.setup(bm.count, bm.squad_count)
	var idx := {}
	for s in bm.squad_count:
		var t := bm.squad_team[s]
		var u: int = [0, 1, 2, 0][bm.squad_type[s]]
		var k: int = idx.get(t * 4 + u, 0)
		idx[t * 4 + u] = k + 1
		_lane.append(((_lane_of(u, k)["to"] if t == 0 else (_raid["sortie"] if u == 2 else [])) as Array).map(_at))
		_leg.append(0)
		_home.append(bm.squad_anchor[s])
		_home_f.append(bm.squad_facing[s])
		_nth.append(k)
		_moved.append(0)
		_size0.append(bm.squad_alive[s])
	# 潰散後重新集結的小隊直接回去衝鋒（BattleMorale._rally 看這個）
	bm._ai_phase = [2, 2]


func tick(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer += THINK
	var near := PackedFloat32Array()       # 每隊到最近敵隊的距離
	var foe := PackedInt32Array()
	near.resize(bm.squad_count)
	foe.resize(bm.squad_count)
	for s in bm.squad_count:
		near[s] = 1e9
		foe[s] = -1
		if bm.squad_alive[s] <= 0:
			continue
		for e in bm.squad_count:
			if bm.squad_team[e] == bm.squad_team[s] or bm.squad_alive[e] <= 0 or bm.squad_order[e] == BattleManager.Order.ROUT:
				continue
			var d := bm._sq_gap(s, e)
			if d < near[s]:
				near[s] = d
				foe[s] = e
		if bm.player != null and bm.player.team != bm.squad_team[s] and bm.player.is_targetable():
			var pd := maxf(bm.squad_center[s].distance_to(bm.player.global_position) - bm.squad_spread[s], 0.0)
			if pd < near[s]:
				near[s] = pd
				foe[s] = -1
	if _contact_t < 0.0:
		for s in bm.squad_count:
			if bm.squad_team[s] == 0 and near[s] < CONTACT:
				_contact_t = bm.battle_time
	if not _alarm:
		for s in bm.squad_count:
			if bm.squad_team[s] == 0 and near[s] < ALARM_R and bm.squad_type[s] != BattleManager.UnitType.CAVALRY:
				_alarm = true
	for s in bm.squad_count:
		if bm.squad_alive[s] <= 0 or bm.squad_order[s] == BattleManager.Order.ROUT or not bm.ai_team[bm.squad_team[s]]:
			continue
		if bm.squad_team[s] == 0:
			_attack(s, near[s])
		else:
			_defend(s, near, foe[s])


func _charge(s: int) -> void:
	bm.squad_order[s] = BattleManager.Order.CHARGE


func _attack(s: int, near: float) -> void:
	if bm.squad_order[s] == BattleManager.Order.CHARGE or bm.battle_time < START:
		return
	var cav := bm.squad_type[s] == BattleManager.UnitType.CAVALRY
	if cav and _contact_t < 0.0 and bm.battle_time < CAV_WAIT and near > CHARGE_R:
		return
	if near < (ARC_R if bm.squad_type[s] == BattleManager.UnitType.ARCHER else CHARGE_R):
		_charge(s)
		return
	_follow(s)


## 沿自己的路線走下一段；走完還沒遇到人就自己去找
func _follow(s: int) -> void:
	var lane: Array = _lane[s]
	if bm.squad_order[s] == BattleManager.Order.MOVE:
		var to := bm.squad_anchor[s] - bm.squad_goal[s]
		if Vector2(to.x, to.z).length() > 3.0:
			return
	if _leg[s] >= lane.size():
		_charge(s)                         # 走完了
		return
	_go(s, lane[_leg[s]])
	_leg[s] += 1


func _go(s: int, goal: Vector3) -> void:
	var from := bm.squad_anchor[s]
	var g := _free(goal)
	var d := g - from
	d.y = 0.0
	if d.length() > 0.5:
		bm.squad_facing[s] = d.normalized()
	bm._start_move(s, from, g)


func _defend(s: int, near: PackedFloat32Array, foe: int) -> void:
	var arc := bm.squad_type[s] == BattleManager.UnitType.ARCHER
	var order := bm.squad_order[s]
	var d := near[s]
	# 攻方剩不到守方一半：全軍出擊收尾
	if bm.alive_count[0] * 2 < bm.alive_count[1]:
		if order != BattleManager.Order.CHARGE:
			_charge(s)
		return
	if order == BattleManager.Order.CHARGE:
		if d > HOME_R and not arc and _contact_t < 0.0:
			bm.squad_anchor[s] = bm.squad_center[s]
			_go(s, _home[s])
		return
	if arc:
		return                             # 弓兵守在原地放箭，被貼身自己會拔副武器
	var cav := bm.squad_type[s] == BattleManager.UnitType.CAVALRY
	var since := bm.battle_time - _contact_t if _contact_t >= 0.0 else -1.0
	if cav:
		if d < CHARGE_R:
			_charge(s)
		elif _alarm:
			_follow(s)                     # 繞到攻方側面
		return
	if since > COMMIT_FOOT:
		_charge(s)                         # 打起來一陣子了：守別處的步兵也過去，不要被一隊一隊吃掉
		return
	if order == BattleManager.Order.HOLD:
		bm.squad_facing[s] = _home_f[s]
		if _alarm and _nth[s] >= FRONT and d > ALARM_R and not _moved[s]:
			_moved[s] = 1
			var f: Array = place(1, 0, _nth[s] % FRONT)
			_go(s, f[0] - f[1] * ROW * 1.5)
			_home_f[s] = f[1]
			return
	if d < HOLD_R and (d < 6.0 or foe < 0 or _sees(s, foe)):
		_charge(s)
		return
	if d < HELP_R:
		for q in bm.squad_count:
			if q != s and bm.squad_team[q] == 1 and near[q] < CONTACT and bm.squad_alive[q] > 0 and bm._sq_gap(s, q) < HELP_R:
				_charge(s)
				return
	if d < ARC_R and bm.squad_alive[s] < _size0[s] * PRESS_LOSS:
		_charge(s)


func _sees(s: int, e: int) -> bool:
	var a := bm.squad_center[s]
	var b := bm.squad_center[e]
	return nav.clear(nav.solid, nav.snap(Vector2(a.x, a.z)), Vector2(b.x, b.z))
