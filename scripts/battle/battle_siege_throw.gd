class_name BattleSiegeThrow
extends RefCounted
## 攻城戰的投擲斧（2026-12-28 Leo：攻城方、守城方都能丟，到射程內才丟）。帶投擲武器（配置的 "throw"）的步兵：
##   守方在牆頂：身邊沒有敵人時，先丟正在爬梯的人，沒有才丟聚在牆腳的人
##   攻方在城外：丟射程內站在牆頂的守軍（扛雲梯、推攻城槌的人不丟）
##   雙方在同一層（城內、牆頂）：跟野戰一樣，衝向自己的目標途中丟
## 跟野戰是同一袋（engage_t 記丟了幾把），傷害、間隔、散布也同一份；騎兵下馬不丟。
## 每 TICK 秒算一次，只決定「誰什麼時候丟」，飛行與命中走原本的箭矢流程，所以 C++ 引擎不用改。投矛兵是遠程兵，不走這裡。

const TICK := 0.25
const FOOT_RANGE := 10.0        # 守方：離牆外側這麼近的才算聚在牆腳（一袋只有 5 把，不浪費在還沒靠近的人身上）
const SAFE := 4.0               # 同一層這個距離內有敵人就不丟，專心近戰

var bm: BattleManager
var _t := 0.0
var _men := PackedInt32Array()
var _seen := 0


static func any(m: BattleManager) -> bool:
	if m.siege == null:
		return false
	for i in m.count:
		if _is_thrower(m, i):
			return true
	return false


static func _is_thrower(m: BattleManager, i: int) -> bool:
	return m.utype[i] != BattleManager.UnitType.ARCHER and m.utype[i] != BattleManager.UnitType.CAVALRY and not m._lo_mount.has(i) \
			and (m._l_tags[m.lo[i]] & BattleManager.Tag.THROW) != 0


func _init(m: BattleManager) -> void:
	bm = m


func tick(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	_t = TICK
	while _seen < bm.count:
		if _is_thrower(bm, _seen):
			_men.append(_seen)
		_seen += 1
	var climbers := PackedInt32Array()       # 攻方：在梯上
	var foot := PackedInt32Array()           # 攻方：在牆腳
	var atk_wall := PackedInt32Array()       # 攻方：上了牆頂
	var def_wall := PackedInt32Array()       # 守方：在牆頂
	var x0: float = bm.siege.lay.wall_x0
	for j in bm.count:
		if bm.state[j] == BattleManager.State.DEAD:
			continue
		var l := bm.lvl[j]
		if bm.team[j] != bm.siege_attacker:
			if l == 1:
				def_wall.append(j)
		elif l == 2:
			climbers.append(j)
		elif l == 1:
			atk_wall.append(j)
		elif bm.pos[j].x < x0 and bm.pos[j].x > x0 - FOOT_RANGE:
			foot.append(j)
	var pl = bm.player
	if pl != null and pl.is_targetable():
		var pz := bm.siege.zone_of_point(pl.global_position)
		if pl.team != bm.siege_attacker:
			if pz == SiegeMap.Zone.WALL:
				def_wall.append(BattleManager.TARGET_PLAYER)
		elif pz == SiegeMap.Zone.LADDER:
			climbers.append(BattleManager.TARGET_PLAYER)
		elif pz == SiegeMap.Zone.WALL:
			atk_wall.append(BattleManager.TARGET_PLAYER)
		elif pz == SiegeMap.Zone.OUT and pl.global_position.x > x0 - FOOT_RANGE:
			foot.append(BattleManager.TARGET_PLAYER)
	for i in _men:
		var l := bm.lo[i]
		if bm.state[i] == BattleManager.State.DEAD or bm.lvl[i] == 2 or bm.stun[i] > 0.0 or bm.atk_cooldown[i] > 0.0 or bm.atk_hit_at[i] > 0.0 \
				or (bm._l_tags[l] & BattleManager.Tag.THROW) == 0 or bm.engage_t[i] >= float(bm._l_ammo[l]) or bm.squad_order[bm.squad[i]] == BattleManager.Order.ROUT:
			continue
		var p := bm.pos[i]
		var tg := BattleManager.NO_TARGET
		if bm.team[i] != bm.siege_attacker:
			if bm.lvl[i] == 1 and not bm.sortie:
				if _near(p, atk_wall):
					continue
				tg = _pick(i, p, climbers)
				if tg == BattleManager.NO_TARGET:
					tg = _pick(i, p, foot)
		elif bm.lvl[i] == 0 and p.x < x0:
			if bm._ladder_carrier(i) or bm.squad_role[bm.squad[i]] == BattleManager.Role.RAM or _melee_near(i, p):
				continue
			tg = _pick(i, p, def_wall)
		if tg == BattleManager.NO_TARGET:
			tg = _same_floor(i, p)
		if tg != BattleManager.NO_TARGET:
			_throw(i, p, tg, l)


func _throw(i: int, p: Vector3, tg: int, l: int) -> void:
	var to := bm._target_pos(tg) - p
	to.y = 0.0
	var d := to.length()
	if d > 0.01:
		bm.facing[i] = to / d
	bm.atk_anim[i] = bm._l_shot_anim[l]
	bm.atk_cooldown[i] = bm.rng.randf_range(bm._l_shot_min[l], bm._l_shot_max[l])
	bm._fire_arrow(i, p, tg, d)


## 自己的目標在同一層、中間沒隔著城牆、距離 THROW_MIN_RANGE～射程 → 照野戰丟
func _same_floor(i: int, p: Vector3) -> int:
	var tg := bm.target[i]
	if tg == BattleManager.NO_TARGET or (tg >= 0 and bm.state[tg] == BattleManager.State.DEAD) or bm.squad_role[bm.squad[i]] == BattleManager.Role.RAM:
		return BattleManager.NO_TARGET
	var q := bm._target_pos(tg)
	if absf(q.y - p.y) > BattleManager.SIDEARM_SIEGE_DY or (bm.lvl[i] == 0 and bm.siege.crosses_wall(p, q)):
		return BattleManager.NO_TARGET
	if bm.lvl[i] == 1 and bm.siege.tower_split(p, q):
		return BattleManager.NO_TARGET
	var d := Vector2(q.x - p.x, q.z - p.z).length()
	return tg if d >= BattleManager.THROW_MIN_RANGE and d <= bm._l_range[bm.lo[i]] else BattleManager.NO_TARGET


## 自己的目標已經貼到同一層的近戰距離（例如守軍出城）
func _melee_near(i: int, p: Vector3) -> bool:
	var tg := bm.target[i]
	if tg == BattleManager.NO_TARGET:
		return false
	var q := bm._target_pos(tg)
	return absf(q.y - p.y) < BattleManager.SIDEARM_SIEGE_DY and Vector2(q.x - p.x, q.z - p.z).length() < SAFE


func _near(p: Vector3, list: PackedInt32Array) -> bool:
	for j in list:
		if bm._target_pos(j).distance_squared_to(p) < SAFE * SAFE:
			return true
	return false


## 射程內最近的一個；中間隔著城門塔樓的丟不到（同牆頂弓兵的規則，上下都算）
func _pick(i: int, p: Vector3, list: PackedInt32Array) -> int:
	var best := BattleManager.NO_TARGET
	var bd := bm._l_range[bm.lo[i]] * bm._l_range[bm.lo[i]]
	var up := bm.lvl[i] == 0
	for j in list:
		var q := bm._target_pos(j)
		var d := (q.x - p.x) * (q.x - p.x) + (q.z - p.z) * (q.z - p.z)
		if d >= bd:
			continue
		var top := q if up else p
		if not bm.siege.in_tower_top(top) and bm.siege.bastion_shadow(top.z, p if up else q):
			continue
		bd = d
		best = j
	return best
