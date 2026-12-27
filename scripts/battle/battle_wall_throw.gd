class_name BattleWallThrow
extends RefCounted
## 守城時從牆頂往下丟投擲斧（2026-12-27 Leo：斯卡德海姆所有步兵都帶投擲斧，守城也要能砸爬梯的人）。
## 站在牆頂、帶投擲武器（配置的 "throw"）、身邊沒有敵人的守方步兵：先丟正在爬梯的人，沒有才丟聚在牆腳的人。
## 跟野戰丟的是同一袋（engage_t 記丟了幾把），傷害、間隔、散布也同一份；攻方不丟，近戰出手照原本的規則。
## 每 TICK 秒算一次，只改「誰什麼時候丟」，飛行與命中走原本的箭矢流程，所以 C++ 引擎不用改。

const TICK := 0.25
const FOOT_RANGE := 10.0        # 離牆外側這麼近的才算聚在牆腳（一袋只有 5 把，不浪費在還沒靠近的人身上）
const SAFE := 4.0               # 牆頂這個距離內有敵人就不丟，專心近戰

var bm: BattleManager
var _t := 0.0
var _men := PackedInt32Array()
var _seen := 0
var n_thrown := 0


static func any(m: BattleManager) -> bool:
	if m.siege == null:
		return false
	for i in m.count:
		if _is_thrower(m, i):
			return true
	return false


static func _is_thrower(m: BattleManager, i: int) -> bool:
	return m.team[i] != m.siege_attacker and m.utype[i] != BattleManager.UnitType.ARCHER and m.utype[i] != BattleManager.UnitType.CAVALRY and not m._lo_mount.has(i) and (m._l_tags[m.lo[i]] & BattleManager.Tag.THROW) != 0


func _init(m: BattleManager) -> void:
	bm = m


func tick(delta: float) -> void:
	_t -= delta
	if _t > 0.0 or bm.sortie:
		return
	_t = TICK
	while _seen < bm.count:
		if _is_thrower(bm, _seen):
			_men.append(_seen)
		_seen += 1
	var climbers := PackedInt32Array()
	var foot := PackedInt32Array()
	var on_wall := PackedVector3Array()
	var x0: float = bm.siege.lay.wall_x0
	for j in bm.count:
		if bm.team[j] != bm.siege_attacker or bm.state[j] == BattleManager.State.DEAD:
			continue
		if bm.lvl[j] == 2:
			climbers.append(j)
		elif bm.lvl[j] == 1:
			on_wall.append(bm.pos[j])
		elif bm.pos[j].x < x0 and bm.pos[j].x > x0 - FOOT_RANGE:
			foot.append(j)
	var pl = bm.player
	if pl != null and pl.is_targetable() and pl.team == bm.siege_attacker:
		var pz := bm.siege.zone_of_point(pl.global_position)
		if pz == SiegeMap.Zone.LADDER:
			climbers.append(BattleManager.TARGET_PLAYER)
		elif pz == SiegeMap.Zone.WALL:
			on_wall.append(pl.global_position)
		elif pz == SiegeMap.Zone.OUT and pl.global_position.x > x0 - FOOT_RANGE:
			foot.append(BattleManager.TARGET_PLAYER)
	if climbers.is_empty() and foot.is_empty():
		return
	for i in _men:
		var l := bm.lo[i]
		if bm.state[i] == BattleManager.State.DEAD or bm.lvl[i] != 1 or bm.stun[i] > 0.0 or bm.atk_cooldown[i] > 0.0 or bm.atk_hit_at[i] > 0.0 \
				or (bm._l_tags[l] & BattleManager.Tag.THROW) == 0 or bm.engage_t[i] >= float(bm._l_ammo[l]) or bm.squad_order[bm.squad[i]] == BattleManager.Order.ROUT:
			continue
		var p := bm.pos[i]
		var busy := false
		for q in on_wall:
			if q.distance_squared_to(p) < SAFE * SAFE:
				busy = true
				break
		if busy:
			continue
		var tg := _pick(i, p, climbers)
		if tg == BattleManager.NO_TARGET:
			tg = _pick(i, p, foot)
		if tg == BattleManager.NO_TARGET:
			continue
		var to := bm._target_pos(tg) - p
		to.y = 0.0
		var d := to.length()
		if d > 0.01:
			bm.facing[i] = to / d
		bm.atk_anim[i] = bm._l_shot_anim[l]
		bm.atk_cooldown[i] = bm.rng.randf_range(bm._l_shot_min[l], bm._l_shot_max[l])
		bm._fire_arrow(i, p, tg, d)
		n_thrown += 1


## 射程內最近的一個；牆腳被城門塔樓擋住的丟不到（同牆頂弓兵的規則）
func _pick(i: int, p: Vector3, list: PackedInt32Array) -> int:
	var best := BattleManager.NO_TARGET
	var bd := bm._l_range[bm.lo[i]] * bm._l_range[bm.lo[i]]
	for j in list:
		var q := bm._target_pos(j)
		var d := (q.x - p.x) * (q.x - p.x) + (q.z - p.z) * (q.z - p.z)
		if d >= bd or (not bm.siege.in_tower_top(p) and bm.siege.bastion_shadow(p.z, q)):
			continue
		bd = d
		best = j
	return best
