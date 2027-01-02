extends Node
## 開發用：AI 對打指標與穩定性檢查（只讀戰場資料，不改任何遊戲行為）。
## 用法：godot --headless --path . --fixed-fps 60 -- --side=spectate --per-side=100 --map-size=240 --seed=3 --metrics --print-results
## 分出勝負（或到 --metrics-cap 秒仍未結束）時印出一行「METRICS {json}」並結束。
##
## 量的東西：
##   first_contact     第一次士兵近戰出手或騎兵衝撞的秒數
##   main_contact      主力接敵：活著的士兵有 15% 以上身邊 2.5 m 內有敵人的第一個時間
##   drift             主力接敵那一刻，每方活著的士兵離開戰位置平均幾公尺、高度平均變化幾公尺（[距離, 高度]）
##   volleys_before    主力接敵前，每名弓兵平均射了幾箭（＝射擊輪數），雙方各一個
##   crowd_avg / peak  擠成一團的比例：身邊 1.0 m 內（中心距）有 3 個以上士兵（不分敵我）的人佔活著士兵的比例；
##                     橫隊間距 1.4 m 時是 0，人擠人才會算進去。avg 是主力接敵到結束的平均，peak 是最高
##   engaged_avg       交戰中比例（身邊 2.5 m 內有敵人）在主力接敵後的平均
##   out_of_map        有士兵跑出地圖邊界、位置變成 NaN、或離地面高度超過 6 m（攻城戰再加城牆與塔樓高度）的次數
##   max_idle_gap      雙方都還有人時，最久多少秒沒有人陣亡（太久代表僵住）
##   stuck             想走、附近沒敵人，卻 20 秒以上沒離開原地 1.5 m 的士兵（_sample_stuck）；--dump-at=秒 印出那一刻每個人的狀態
##   flank_share       側擊比例（雙方各一個＝「這一方打出去的」）：近身攻擊（3.5 m 內）裡從目標小隊側面／背後打的加權比例
##                     （正面 0、側面 0.5、背後 1，跟士氣的側擊算法相同），主力接敵到結束每 0.5 秒取樣平均
##   cav_contact / inf_contact  該方騎兵／步兵第一次有 25% 以上（活著的）身邊 2.5 m 內有敵人的秒數（-1 = 沒有）；
##                     騎兵比步兵早很多 = 騎兵單獨衝在前面

var bm: BattleManager = null
var cap := 600.0
var _t_sample := 0.0
var _tree_k := 0
var _tree := [0, 0, 0, 0, 0, 0]   # 步兵移動中樣本、步兵在樹幹裡、騎兵移動中、騎兵在樹幹裡、騎兵快速(>6)、快速騎兵在樹幹裡


## 衝鋒動能量測：每下衝撞的動能／速度／傷害、每次衝鋒撞幾人、蓄滿時間、離開上坡到撞上的時間與距離
var _hits := [[], []]               # 各隊每一下：[動能, 速度, 傷害]
var _first := [[], []]              # 每次衝鋒的第一下：[動能, 速度, 傷害]
var _opening := [[], []]            # 每個騎兵整場的第一下（開場衝鋒）：[動能, 速度, 傷害]
var _opened := {}
var _charges := [[], []]            # 各隊每次衝鋒撞幾下（同一騎兵 1.5 秒內的連續衝撞算同一次）
var _cur_charge := {}               # 騎兵 → [最後一下的時間, 已撞幾下]
var _low_t := {}                    # 騎兵 → 動能掉到 0.5 以下的時間
var _refill := [[], []]             # 動能從 < 0.5 回到 ≥ 0.95 花幾秒
var _up_t := {}                     # 騎兵 → [最後一次在上坡（坡度 > 0.15）奔馳的時間, 位置]
var _up_to_hit := [[], []]          # 離開上坡到撞上：[秒, 公尺]（20 秒內）
var _up_hit_mom := [[], []]         # 離開上坡 20 秒內撞上時的動能


func _mom_sample() -> void:
	var now: float = bm.battle_time
	for i in bm.count:
		if bm.utype[i] != BattleManager.UnitType.CAVALRY or bm.state[i] == BattleManager.State.DEAD:
			continue
		var m: float = bm.cmom[i]
		if m < 0.5:
			if not _low_t.has(i):
				_low_t[i] = now
		elif m >= 0.95 and _low_t.has(i):
			_refill[bm.team[i]].append(now - _low_t[i])
			_low_t.erase(i)
		var v: Vector3 = bm.vel[i]
		var hs := Vector2(v.x, v.z).length()
		if hs > 6.0:
			var p: Vector3 = bm.pos[i]
			var g: float = (bm.terrain.get_height(p.x + v.x / hs * 1.5, p.z + v.z / hs * 1.5) - bm.terrain.get_height(p.x, p.z)) / 1.5
			if g > 0.15:
				_up_t[i] = [now, p]
	for h in bm.dbg_hit_log:
		var a: int = h[1]
		if a < 0 or a >= bm.count:
			continue
		var t: int = bm.team[a]
		_hits[t].append([h[2], h[3], h[4]])
		if not _opened.has(a):
			_opened[a] = true
			_opening[t].append([h[2], h[3], h[4]])
		var c = _cur_charge.get(a)
		if c != null and h[0] - c[0] <= 1.5:
			c[0] = h[0]
			c[1] += 1
		else:
			if c != null:
				_charges[t].append(c[1])
			_cur_charge[a] = [h[0], 1]
			_first[t].append([h[2], h[3], h[4]])
		if _up_t.has(a) and h[0] - _up_t[a][0] <= 20.0:
			_up_to_hit[t].append([h[0] - _up_t[a][0], Vector2(bm.pos[a].x - _up_t[a][1].x, bm.pos[a].z - _up_t[a][1].z).length()])
			_up_hit_mom[t].append(h[2])
	bm.dbg_hit_log.clear()


func _mom_report() -> Dictionary:
	for a in _cur_charge:
		if a < bm.count:
			_charges[bm.team[a]].append(_cur_charge[a][1])
	_cur_charge.clear()
	var r := {}
	for t in 2:
		var n: int = _hits[t].size()
		var sm := [0.0, 0.0, 0.0]
		for h in _hits[t]:
			for k in 3:
				sm[k] += h[k]
		var ch := 0.0
		for c in _charges[t]:
			ch += c
		var rf := 0.0
		for x in _refill[t]:
			rf += x
		var ut := [0.0, 0.0]
		for x in _up_to_hit[t]:
			ut[0] += x[0]; ut[1] += x[1]
		var um := 0.0
		for x in _up_hit_mom[t]:
			um += x
		var nu: int = _up_to_hit[t].size()
		var fs := [0.0, 0.0, 0.0]
		for h in _first[t]:
			for k in 3:
				fs[k] += h[k]
		var nf: int = maxi(_first[t].size(), 1)
		var os := [0.0, 0.0, 0.0]
		for h in _opening[t]:
			for k in 3:
				os[k] += h[k]
		var no: int = maxi(_opening[t].size(), 1)
		r[str(t)] = {"hits": n, "mom": snappedf(sm[0] / maxf(n, 1), 0.01), "spd": snappedf(sm[1] / maxf(n, 1), 0.01),
			"dmg": snappedf(sm[2] / maxf(n, 1), 0.1), "dmg_sum": snappedf(sm[2], 1.0),
			"open_n": _opening[t].size(), "open_mom": snappedf(os[0] / no, 0.01), "open_spd": snappedf(os[1] / no, 0.01), "open_dmg": snappedf(os[2] / no, 0.1),
			"first_mom": snappedf(fs[0] / nf, 0.01), "first_spd": snappedf(fs[1] / nf, 0.01), "first_dmg": snappedf(fs[2] / nf, 0.1), "charges": _charges[t].size(), "per_charge": snappedf(ch / maxf(_charges[t].size(), 1), 0.01),
			"refill_n": _refill[t].size(), "refill_s": snappedf(rf / maxf(_refill[t].size(), 1), 0.01),
			"up_hits": nu, "up_s": snappedf(ut[0] / maxf(nu, 1), 0.01), "up_m": snappedf(ut[1] / maxf(nu, 1), 0.1), "up_mom": snappedf(um / maxf(nu, 1), 0.01)}
	return r


func _tree_sample() -> void:
	for i in bm.count:
		if bm.state[i] == BattleManager.State.DEAD:
			continue
		var sp: float = Vector2(bm.vel[i].x, bm.vel[i].z).length()
		if sp < 1.0:
			continue
		var cav: bool = bm.utype[i] == BattleManager.UnitType.CAVALRY
		var inside := false
		for ob in bm.terrain.obstacles_near(bm.pos[i].x, bm.pos[i].z):
			if Vector2(bm.pos[i].x - ob.x, bm.pos[i].z - ob.y).length() < ob.z:
				inside = true
				break
		var b := 2 if cav else 0
		_tree[b] += 1
		if inside:
			_tree[b + 1] += 1
		if cav and sp > 6.0:
			_tree[4] += 1
			if inside:
				_tree[5] += 1
var _first_contact := -1.0
var _main_contact := -1.0
var _start_pos := PackedVector3Array()   # 開戰時每個士兵的位置（算 drift 用）
var _drift := [[-1.0, 0.0], [-1.0, 0.0]] # 主力接敵時，每方活著的士兵離開戰位置平均幾公尺、高度平均變化幾公尺（守山脊有沒有衝下山）
var _fired_at_main := [0, 0]
var _fired_at_first := [0, 0]
var _archers := [0, 0]
var _crowd_sum := 0.0
var _crowd_peak := 0.0
var _eng_sum := 0.0
var _n_after := 0
var _bad_pos := 0
var _bad_first := ""
var _last_alive := -1
var _last_death_t := 0.0
var _max_gap := 0.0
var _done := false
var _engaged_ratio := 0.0
var _crowd_ratio := 0.0
var _timeline: Array = []
var _flank_w := [0.0, 0.0]
var _flank_n := [0, 0]
var _cav_contact := [-1.0, -1.0]
var _inf_contact := [-1.0, -1.0]


func _ready() -> void:
	process_physics_priority = 100           # 在 BattleManager 之後讀
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--metrics-cap="):
			cap = float(a.get_slice("=", 1))


var _arrows_peak := 0


func _physics_process(delta: float) -> void:
	if _done:
		return
	if bm != null:
		_arrows_peak = maxi(_arrows_peak, bm.arrows_in_flight)
	if bm == null:
		var sc := get_tree().current_scene
		if sc == null:
			return
		var b = sc.get("battle")
		if not (b is BattleManager) or b.count == 0:
			return
		bm = b
		bm.dbg_hit_log_on = true
		bm.soldier_struck.connect(_on_contact)
		bm.cavalry_impact.connect(func(_p, _s): _on_contact(Vector3.ZERO, true))
		bm.gate_struck.connect(func(_p, _b): _on_contact(Vector3.ZERO, true))
		bm.battle_finished.connect(_on_finished)
		for i in bm.count:
			if bm.utype[i] == BattleManager.UnitType.ARCHER:
				_archers[bm.team[i]] += 1
	if bm.winner != -1:
		return
	var alive: int = bm.alive_count[0] + bm.alive_count[1]
	if alive != _last_alive:
		_last_alive = alive
		_last_death_t = bm.battle_time
	_max_gap = maxf(_max_gap, bm.battle_time - _last_death_t)
	_t_sample -= delta
	if _t_sample <= 0.0:
		_t_sample = 0.5
		_sample()
	_tree_k += 1
	if _tree_k % 6 == 0:
		_tree_sample()
	_mom_sample()
	if bm.battle_time >= cap:
		_report("未結束（超過 %.0f 秒）" % cap)


func _on_contact(_p: Vector3, _landed: bool) -> void:
	if _first_contact < 0.0 and bm != null:
		_first_contact = bm.battle_time
		_fired_at_first = [bm.dbg_fired[0], bm.dbg_fired[1]]


func _sample() -> void:
	var half := bm.terrain.half_extent()
	if _start_pos.is_empty():
		_start_pos = bm.pos.duplicate()
	var cell := {}
	var ids := PackedInt32Array()
	var h_max := 6.0 + (bm.siege.lay.wall_h + bm.siege.lay.tower_h if bm.siege != null else 0.0)
	_sample_stuck()
	for i in bm.count:
		if bm.state[i] == BattleManager.State.DEAD:
			continue
		var p := bm.pos[i]
		if is_nan(p.x) or is_nan(p.z) or absf(p.x) > half + 0.5 or absf(p.z) > half + 0.5 \
				or absf(p.y - bm.terrain.get_height(p.x, p.z)) > h_max:
			_bad_pos += 1
			if _bad_first == "":
				_bad_first = "t=%.1f 士兵 %d 位置 %s" % [bm.battle_time, i, str(p)]
			continue
		ids.append(i)
		var k := Vector2i(floori(p.x / 2.5), floori(p.z / 2.5))
		if cell.has(k):
			cell[k].append(i)
		else:
			cell[k] = [i]
	var n := ids.size()
	if n == 0:
		return
	var crowd := 0
	var engaged := 0
	var tn := [[0, 0], [0, 0]]          # [陣營][0 步兵 1 騎兵] 活著人數
	var te := [[0, 0], [0, 0]]          # 交戰中人數
	for i in ids:
		var p := bm.pos[i]
		var cx := floori(p.x / 2.5)
		var cz := floori(p.z / 2.5)
		var close := 0
		var foe := false
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				var lst = cell.get(Vector2i(cx + dx, cz + dz))
				if lst == null:
					continue
				for j in lst:
					if j == i:
						continue
					var q := bm.pos[j]
					var d2 := (q.x - p.x) * (q.x - p.x) + (q.z - p.z) * (q.z - p.z)
					if d2 < 1.0:
						close += 1
					if not foe and d2 < 6.25 and bm.team[j] != bm.team[i]:
						foe = true
		if close >= 3:
			crowd += 1
		if foe:
			engaged += 1
		var ut: int = bm.utype[i]
		var k := 1 if ut == BattleManager.UnitType.CAVALRY else (0 if ut != BattleManager.UnitType.ARCHER else -1)
		if k >= 0:
			tn[bm.team[i]][k] += 1
			if foe:
				te[bm.team[i]][k] += 1
	for t in 2:
		if _inf_contact[t] < 0.0 and tn[t][0] > 0 and te[t][0] * 4 >= tn[t][0]:
			_inf_contact[t] = bm.battle_time
		if _cav_contact[t] < 0.0 and tn[t][1] > 0 and te[t][1] * 4 >= tn[t][1]:
			_cav_contact[t] = bm.battle_time
	_crowd_ratio = float(crowd) / n
	_engaged_ratio = float(engaged) / n
	if _main_contact < 0.0 and _engaged_ratio >= 0.15:
		_main_contact = bm.battle_time
		_calc_drift()
		_fired_at_main = [bm.dbg_fired[0], bm.dbg_fired[1]]
	if _main_contact >= 0.0:
		_sample_flank(ids)
		_crowd_sum += _crowd_ratio
		_eng_sum += _engaged_ratio
		_n_after += 1
		_crowd_peak = maxf(_crowd_peak, _crowd_ratio)
	if int(bm.battle_time * 2.0) % 20 == 0:
		_timeline.append([snappedf(bm.battle_time, 0.1), bm.alive_count[0], bm.alive_count[1], snappedf(_engaged_ratio, 0.01), snappedf(_crowd_ratio, 0.01)])


## 卡住：想走（state = MOVE）、身邊 3 m 沒有敵人，卻 20 秒以上沒離開原地 1.5 m。記最多同時幾人、發生在哪裡
var _stk_p := PackedVector3Array()
var _stk_t := PackedFloat32Array()
var _stk_max := [0, 0]
var _stk_sum := [0, 0]                  # 人·秒
var _stk_eg := []
var _stk_hist := {}


func _dump() -> void:
	for i in bm.count:
		if bm.state[i] == BattleManager.State.DEAD:
			continue
		var q := bm.pos[i]
		var tg: int = bm.target[i]
		var tq: Vector3 = bm.pos[tg] if tg >= 0 else Vector3.ZERO
		print("DUMP %.0f #%d t%d u%d lo=%s lvl%d st%d ord%d role%d lad%d p=(%.2f,%.2f,%.2f) v=%.2f cd=%.2f stun=%.2f tg=%d t%s tp=(%.2f,%.2f,%.2f) still=%.0f slot%d sq%d" % [bm.battle_time, i, bm.team[i], bm.utype[i], UnitDefs.get_def(bm.lo[i]).get("id", "?"), bm.lvl[i], bm.state[i], bm.squad_order[bm.squad[i]], bm.squad_role[bm.squad[i]], bm.squad_ladder[bm.squad[i]], q.x, q.y, q.z, bm.vel[i].length(), bm.atk_cooldown[i], bm.stun[i], tg, str(bm.lvl[tg]) if tg >= 0 else "-", tq.x, tq.y, tq.z, bm.battle_time - _stk_t[i], bm.slot[i], bm.squad[i]])


func _sample_stuck() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dump-at=") and absf(bm.battle_time - float(a.get_slice("=", 1))) < 0.26:
			_dump()
	if _stk_p.size() != bm.count:
		_stk_p = bm.pos.duplicate()
		_stk_t.resize(bm.count)
		_stk_t.fill(bm.battle_time)
	var n := [0, 0]
	var eg := []
	for i in bm.count:
		if bm.state[i] == BattleManager.State.DEAD:
			continue
		var tg: int = bm.target[i]
		if bm.state[i] != BattleManager.State.MOVE or bm.pos[i].distance_squared_to(_stk_p[i]) > 2.25 \
				or (tg >= 0 and bm.pos[tg].distance_squared_to(bm.pos[i]) < 9.0):
			_stk_p[i] = bm.pos[i]
			_stk_t[i] = bm.battle_time
		elif bm.battle_time - _stk_t[i] >= 20.0:
			n[bm.team[i]] += 1
			var q := bm.pos[i]
			eg.append([i, bm.squad_order[bm.squad[i]], bm.utype[i], bm.lvl[i], snappedf(q.x, 0.1), snappedf(q.y, 0.1), snappedf(q.z, 0.1)])
			var k := "%d,%d,%d" % [roundi(q.x / 4.0) * 4, roundi(q.y / 2.0) * 2, roundi(q.z / 4.0) * 4]
			_stk_hist[k] = _stk_hist.get(k, 0) + 1
	for t in 2:
		_stk_sum[t] += n[t] * 0.5
	if n[0] + n[1] > _stk_max[0] + _stk_max[1]:
		_stk_max = n
		_stk_eg = [snappedf(bm.battle_time, 0.1), eg.slice(0, 6)]


func _calc_drift() -> void:
	var sd := [0.0, 0.0]
	var sy := [0.0, 0.0]
	var nn := [0, 0]
	for i in mini(bm.count, _start_pos.size()):
		if bm.state[i] == BattleManager.State.DEAD:
			continue
		var t := bm.team[i]
		var a := _start_pos[i]
		var b := bm.pos[i]
		sd[t] += Vector2(b.x - a.x, b.z - a.z).length()
		sy[t] += b.y - a.y
		nn[t] += 1
	for t in 2:
		if nn[t] > 0:
			_drift[t] = [snappedf(sd[t] / nn[t], 0.1), snappedf(sy[t] / nn[t], 0.01)]


## 近身攻擊的方向：攻擊者在目標小隊中心的哪一邊（以小隊面向為正面），跟 BattleMorale 的側擊算法相同
func _sample_flank(ids: PackedInt32Array) -> void:
	for i in ids:
		var tg: int = bm.target[i]
		if tg < 0 or bm.state[tg] == BattleManager.State.DEAD:
			continue
		var dp := bm.pos[i] - bm.pos[tg]
		if dp.x * dp.x + dp.z * dp.z > 3.5 * 3.5:
			continue
		var vs: int = bm.squad[tg]
		var dir := bm.pos[i] - bm.squad_center[vs]
		dir.y = 0.0
		if dir.length_squared() < 0.0001:
			continue
		var t: int = bm.team[i]
		_flank_w[t] += clampf(0.5 - dir.normalized().dot(bm.squad_facing[vs]), 0.0, 1.0)
		_flank_n[t] += 1


func _per_side() -> Array:
	var c := [0, 0]
	for i in bm.count:
		c[bm.team[i]] += 1
	return c


func _on_finished(_w: int) -> void:
	_report("")


func _report(note: String) -> void:
	if _done:
		return
	_done = true
	var vb := [0.0, 0.0]
	var vf := [0.0, 0.0]
	for t in 2:
		if _archers[t] > 0:
			var fm: int = _fired_at_main[t] if _main_contact >= 0.0 else bm.dbg_fired[t]
			vb[t] = snappedf(float(fm) / _archers[t], 0.1)
			var ff: int = _fired_at_first[t] if _first_contact >= 0.0 else bm.dbg_fired[t]
			vf[t] = snappedf(float(ff) / _archers[t], 0.1)
	var ks: Array = []
	for k in bm.stat_kill_src.size():
		ks.append(bm.stat_kill_src[k])
	var r := {
		"trees": _tree,
		"mom": _mom_report(),
		"arrows_peak": _arrows_peak,                # 同時在飛的箭最多幾支（上限 BattleManager.MAX_ARROWS）
		"layout": bm.terrain.field.id if bm.terrain.field else "classic", "ground": bm.terrain.field.ground if bm.terrain.field else -1,
		"map": bm.terrain.size_m, "terrain": bm.terrain.terrain_type, "seed": GameConfig.battle_seed,
		"per_side": _per_side(),
		"time": snappedf(bm.battle_time, 0.1), "winner": bm.winner, "alive": [bm.alive_count[0], bm.alive_count[1]],
		"first_contact": snappedf(_first_contact, 0.1), "main_contact": snappedf(_main_contact, 0.1), "drift": _drift,
		"volleys_before_main": vb, "volleys_before_first": vf, "archers": _archers,
		"crowd_avg": snappedf(_crowd_sum / maxf(1, _n_after), 0.001), "crowd_peak": snappedf(_crowd_peak, 0.001),
		"engaged_avg": snappedf(_eng_sum / maxf(1, _n_after), 0.001),
		"out_of_map": _bad_pos, "out_first": _bad_first, "max_idle_gap": snappedf(_max_gap, 0.1),
		"stuck": {"max": _stk_max, "man_s": _stk_sum, "eg": _stk_eg, "at": _stk_hist},
		"kill_src": ks, "note": note, "timeline": _timeline,
		"flank_share": [snappedf(_flank_w[0] / maxf(1, _flank_n[0]), 0.001), snappedf(_flank_w[1] / maxf(1, _flank_n[1]), 0.001)],
		"crits": [bm.n_crits[0], bm.n_crits[1]],      # 穿隙爆擊次數
		"cav_contact": [snappedf(_cav_contact[0], 0.1), snappedf(_cav_contact[1], 0.1)],
		"inf_contact": [snappedf(_inf_contact[0], 0.1), snappedf(_inf_contact[1], 0.1)],
	}
	# 士氣（沒開是 null）：陣亡、逃離、潰散次數、重新集結次數、第一次潰散秒數、指揮官倒下秒數（-1 = 沒倒）
	var dead := [0, 0]
	for k in 8:
		dead[k / 4] += bm.stat_dead[k]
	r["dead"] = dead
	# 各兵種開場／陣亡 [藍步, 藍弓, 藍騎, 藍劍盾, 紅步, 紅弓, 紅騎, 紅劍盾]
	var sd: Array = []
	var ss: Array = []
	for k in bm.stat_dead.size():
		sd.append(bm.stat_dead[k])
		ss.append(bm.stat_start[k])
	r["stat_dead"] = sd
	r["stat_start"] = ss
	r["horses"] = bm.horse_metrics() if bm.has_method("horse_metrics") else null
	if bm.has_method("shield_metrics"):
		r["shield"] = bm.shield_metrics()
	if bm.has_method("couch_metrics"):
		r["couch"] = bm.couch_metrics()
		if bm._alt_any:
			r["lance_swap"] = bm.n_lance_swap.duplicate()   # 騎槍騎士換成近戰武器的次數（每方）
			r["lance_back"] = bm.n_lance_back.duplicate()   # 再換回騎槍的次數
	if bm.morale != null and bm.morale.on:
		var mo := bm.morale
		r["morale"] = {"fled": [mo.fled_total(0), mo.fled_total(1)], "routs": [mo.stat_routs[0], mo.stat_routs[1]],
			"rallies": [mo.stat_rallies[0], mo.stat_rallies[1]],
			"first_rout": [snappedf(mo.first_rout_at[0], 0.1), snappedf(mo.first_rout_at[1], 0.1)],
			"cmd_down": [snappedf(mo.cmd_down_at[0], 0.1), snappedf(mo.cmd_down_at[1], 0.1)]}
	else:
		r["morale"] = null
	# 陣型完整性（沒開是 null）：盾牆交戰中、楔形衝鋒中的平均強度（-1 = 沒取樣到）
	if bm.formation != null:
		var fo := bm.formation
		r["formation"] = {"wall_str": snappedf(fo.stat_wall_sum / fo.stat_wall_n, 0.01) if fo.stat_wall_n > 0 else -1.0,
			"wedge_str": snappedf(fo.stat_wedge_sum / fo.stat_wedge_n, 0.01) if fo.stat_wedge_n > 0 else -1.0}
	else:
		r["formation"] = null
	# 長槍迎擊：每方步兵刺中衝來的騎兵幾次、刺死幾騎
	r["reactions"] = {"guard_warn": [bm.n_guard_warn[0], bm.n_guard_warn[1]], "side_draw": [bm.n_side_draw[0], bm.n_side_draw[1]]}
	# 弓箭：每方射出幾支、射中人幾支
	r["arrows"] = {"fired": [bm.dbg_fired[0], bm.dbg_fired[1]], "hits": [bm.dbg_arrow_hits[0], bm.dbg_arrow_hits[1]]}
	r["charge"] = {"hits": [bm.dbg_charge_hits[0], bm.dbg_charge_hits[1]], "dmg": [roundi(bm.dbg_charge_dmg[0]), roundi(bm.dbg_charge_dmg[1])]}
	r["spear_set"] = {"hits": [bm.dbg_set_hits[0], bm.dbg_set_hits[1]], "kills": [bm.dbg_set_kills[0], bm.dbg_set_kills[1]], "player_hits": bm.dbg_set_pl_hits, "player_dmg": snappedf(bm.dbg_set_pl_dmg, 0.1)}
	var sk: BattleSkills = bm.skills
	if sk != null:
		r["skills"] = {"type": [sk.ctype[0], sk.ctype[1]], "hero_kills": [sk.stat_hero_kills[0], sk.stat_hero_kills[1]],
			"strikes": [sk.stat_strikes[0], sk.stat_strikes[1]], "active": [sk.stat_active[0], sk.stat_active[1]],
			"called": [sk.stat_called[0], sk.stat_called[1]]}
	if bm.hero_ai != null:
		r["hero_ai"] = bm.hero_ai.metrics()
	if bm.elephants != null:
		r["elephants"] = bm.elephants.metrics()
	if bm.weapon_sets != null:
		r["weapon_sets"] = bm.weapon_sets.metrics()
	print("METRICS " + JSON.stringify(r))
	get_tree().quit()
