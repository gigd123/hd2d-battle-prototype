class_name BattleElephants
extends RefCounted
## 戰象玩法（2026-12-24）：只在野戰、場上有戰象（TroopDefs.HORSES 有 "elephant": true 的坐騎）時才建立；
## 沒有戰象的戰鬥 battle_manager.elephants == null，結果跟以前逐值相同。
##
## 戰象仍是一個「騎兵＋騎射」士兵：放箭、被打、死亡照 C++ BattleSim 原本的規則。這裡只在三個地方插手（C++ 不用改，
## C++ 和 GDScript 參考版看到的是同一份輸入，--sim=check 照樣逐值比對）：
##   pre_decide   士兵決策之前：打在乘員身上的傷害轉給象、清掉硬直與擊退（象不會被打斷、推開）
##   post_decide  士兵決策之後、移動之前：覆寫象想走的方向（往敵陣踩、守位、受驚往回跑、被長槍擋住）
##   after_move   移動之後：踩踏、象牙橫掃、長槍擋下、同隊間距
##
## 規則：
## - 一條血：乘員坐在塔裡，不會單獨陣亡；打在乘員身上的傷害全算在象身上。象倒了弓手才摔下來，用副武器步戰。
## - 踩踏：移動中碰到前方的敵人（步兵、騎兵都算）→ 傷害＋往兩旁撞開，盾擋不住。同一人 TRAMPLE_CD 秒內只算一次。
## - 馬怕象：敵方騎兵在 FEAR_R 公尺內最高速度只剩 FEAR_SPEED（受驚的象也一樣；自己人的馬習慣了，不受影響）。
## - 象牙：前方近身有敵人就每 GORE_CD 秒橫掃一次（被圍住、被長槍擋住時也會）。
## - 長槍擋下：正面對著象的長槍類（會截停騎兵的武器）碰到象 → 刺一下，象停住 HALT_T 秒。擋得住幾秒看有幾個人輪流刺
##   （每人刺完 BattleManager.SET_RECOVER 秒才能再刺）。受驚的象擋不下來。
## - 受驚：象的血第一次低於 PANIC_AT 各門檻時，往自己後方跑 PANIC_T 秒，途中敵我都踩，也不放箭；之後恢復、回去作戰。
## - 士氣：象隊不會潰散（用受驚代替）。
## 不用亂數。

const RUN_MAX := 5.8             # 全速上限（m/s）：低於 CAV_CHARGE_SPEED，不會同時觸發騎兵那套衝撞與截停
const STEER := 1.6               # 避開同隊的象時轉向的力道
const GAP := 4.6                 # 兩頭象的中心最少離這麼遠（公尺）
const SLOT_GAP := 6.5            # 象隊排成一列時的間距
const FRONT_COS := 0.25          # 踩踏的前方範圍（左右約 75°）
const TRAMPLE_SPEED := 1.8       # 走得比這快才踩得到人
const TRAMPLE_REACH := 0.9       # 踩踏範圍：象的碰撞半徑 + 對方半徑 + 這個
const TRAMPLE_DMG := 24.0        # 踩踏傷害 = 這個 + 速度 × TRAMPLE_PER_SPEED（對方盔甲照減）
const TRAMPLE_PER_SPEED := 3.0
const TRAMPLE_KNOCK := 1.1       # 撞開幾公尺
const TRAMPLE_CD := 2.0          # 同一個人多久才會再被踩一次（太短的話，被踩的人一直硬直、完全還不了手）
const PIERCE := 0.5              # 踩踏與象牙：盔甲減傷只剩一半（幾噸重的象，鐵甲擋不住多少）
const GORE_CD := 1.6
const GORE_REACH := 3.0
const GORE_COS := 0.5            # 左右各 60°
const GORE_MAX := 3
const GORE_DMG := 26.0
# 馬怕象（2026-12-24 Leo）：敵方騎兵（含玩家的馬）在象附近跑不快，衝不起來。取代原本對騎兵的傷害加成
const FEAR_R := 9.0              # 幾公尺內
const FEAR_SPEED := 0.6          # 最高速度剩多少
const MEN_PER_ELEPHANT := 100    # 每這麼多人最多 1 頭（不到也可以有 1 頭；2026-12-24 Leo）
const HALT_T := 1.2
const PANIC_AT := [0.35, 0.15]
const PANIC_T := 9.0
const PANIC_FRIEND := 0.6        # 受驚時踩到自己人的傷害倍率
const ENGAGE_HOLD := 14.0        # 守位、跟隨時，敵人進到這麼近才出去踩
const SPEAR_DETOUR := 1.7        # 挑敵隊時長槍隊的距離當成這麼多倍（先踩別的）
const PASS_R := 3.0              # 走到敵隊中心這麼近就算踩過去了，換下一隊
const UPHILL_FROM := 0.15
const UPHILL_SLOW := 0.6
const WATER_FROM := 0.35
const WATER_SLOW := 0.5
const GROVE_SLOW := 0.6          # 樹林裡
const RIDER_POOL := 100000.0     # 乘員的血設成打不完的數字，每步量掉了多少轉給象

var bm: BattleManager
var list := PackedInt32Array()          # 戰象的士兵編號
var squads := {}                        # 象隊
var hp0 := {}
var _rider_hp := {}
var _vel := {}
var _halt := {}
var _gore_t := {}
var _panic_until := {}
var _panic_n := {}
var _panic_dir := {}
var _passed := {}                       # 剛踩過去的敵隊
var _pl_cd := 0.0
# 統計 [藍, 紅]
var st_n := PackedInt32Array([0, 0])
var st_dead := PackedInt32Array([0, 0])
var st_trample := PackedInt32Array([0, 0])
var st_gore := PackedInt32Array([0, 0])
var st_kills := PackedInt32Array([0, 0])
var st_friend := PackedInt32Array([0, 0])       # 受驚踩到自己人
var st_friend_kills := PackedInt32Array([0, 0])
var st_halt := PackedInt32Array([0, 0])
var st_panic := PackedInt32Array([0, 0])


func _init(p_bm: BattleManager) -> void:
	bm = p_bm


static func is_elephant_lo(l: int) -> bool:
	return bool(TroopDefs.HORSES.get(UnitDefs.get_def(l).get("horse", ""), {}).get("elephant", false))


## 場上有沒有戰象（沒有就不建立）
static func any(p_bm: BattleManager) -> bool:
	for i in p_bm.count:
		if p_bm.horse_hp[i] > 0.0 and is_elephant_lo(p_bm.lo[i]):
			return true
	return false


## 士兵都生成完、士氣與主將都設好之後呼叫
func start() -> void:
	for i in bm.count:
		if bm.horse_hp[i] <= 0.0 or not is_elephant_lo(bm.lo[i]):
			continue
		list.append(i)
		squads[bm.squad[i]] = true
		st_n[bm.team[i]] += 1
		hp0[i] = bm.horse_hp[i]
		_rider_hp[i] = bm.hp[i]
		bm.hp[i] = RIDER_POOL
		_vel[i] = Vector3.ZERO
		_halt[i] = 0.0
		_gore_t[i] = 0.0
		_panic_until[i] = -1.0
		_panic_n[i] = 0
		_passed[i] = -1
		var p := bm.terrain.clamp_to_map(slot(i), 4.0)
		p.y = bm.terrain.get_height(p.x, p.z)
		bm.pos[i] = p
		bm.prev_pos[i] = p


func is_elephant_squad(s: int) -> bool:
	return squads.has(s)


## 還活著的象（象倒了、弓手下來步戰的不算）
func up(i: int) -> bool:
	return bm.state[i] != BattleManager.State.DEAD and bm.horse_hp[i] > 0.0


func panicking(i: int) -> bool:
	return float(_panic_until.get(i, -1.0)) > bm.battle_time


## 象隊的隊形：橫著一字排開（一般隊形的間距擠不下）
func slot(i: int) -> Vector3:
	var s := bm.squad[i]
	var f := bm.squad_facing[s]
	var k := bm.slot[i]
	var side := ((k + 1) / 2) * (1.0 if k % 2 == 1 else -1.0)     # 0、+1、−1、+2、−2…
	return bm.squad_anchor[s] + Vector3(-f.z, 0, f.x) * (side * SLOT_GAP)


## 象倒下（BattleManager._dismount 呼叫）：弓手摔下來，血變回一般騎士的量
func on_down(i: int) -> void:
	if not _rider_hp.has(i):
		return
	st_dead[bm.team[i]] += 1
	if bm.state[i] != BattleManager.State.DEAD:
		bm.hp[i] = maxf(float(_rider_hp[i]) - BattleManager.HORSE_FALL_DMG, 1.0)
	_rider_hp.erase(i)
	if bm.morale != null:
		bm.morale._msg(bm.team[i], "一頭戰象倒下！")


# ---------------------------------------------------------------------------
# 士兵決策之前
# ---------------------------------------------------------------------------
func pre_decide(delta: float) -> void:
	_pl_cd = maxf(_pl_cd - delta, 0.0)
	for i in list:
		if not up(i):
			continue
		_transfer(i)
		if not up(i):
			continue
		# 不會被打斷、推開：硬直清掉、速度回到上一步移動後的值
		bm.stun[i] = 0.0
		bm.vel[i] = _vel[i]
		if bm.morale != null:
			bm.morale.morale[bm.squad[i]] = BattleMorale.START
		_check_panic(i)


## 打在乘員身上的傷害（已經乘過騎士倍率與盔甲）換算回來，改扣象的血
func _transfer(i: int) -> void:
	var lost := RIDER_POOL - bm.hp[i]
	if lost <= 0.0:
		return
	bm.hp[i] = RIDER_POOL
	var l := bm.lo[i]
	var raw := lost / maxf(BattleManager.MOUNTED_RIDER_MULT * bm._l_armor[l], 0.05)
	if raw * bm._l_horse_armor[l] < bm.horse_hp[i]:
		bm.horse_hp[i] -= raw * bm._l_horse_armor[l]
	else:
		bm.apply_damage(i, raw * 2.0, Vector3.ZERO, BattleManager.Src.MELEE, 1.0)     # 象倒下（換配置、馬屍、統計照落馬）


func _check_panic(i: int) -> void:
	var n: int = _panic_n[i]
	if n >= PANIC_AT.size() or bm.horse_hp[i] > float(hp0[i]) * float(PANIC_AT[n]):
		return
	while n < PANIC_AT.size() and bm.horse_hp[i] <= float(hp0[i]) * float(PANIC_AT[n]):
		n += 1
	_panic_n[i] = n
	_panic_until[i] = bm.battle_time + PANIC_T
	_halt[i] = 0.0
	# 往自己後方跑（背對最近的敵隊；沒有就背對小隊正面）
	var away := -bm.squad_facing[bm.squad[i]]
	var e := _pick_squad(i, false)
	if e >= 0:
		away = bm.pos[i] - bm.squad_center[e]
		away.y = 0.0
		var home := Vector3(bm.rear_x[bm.team[i]] - bm.pos[i].x, 0, 0)
		away = away.normalized() + (home.normalized() if home.length() > 1.0 else Vector3.ZERO)
	_panic_dir[i] = away.normalized() if away.length_squared() > 0.001 else -bm.facing[i]
	st_panic[bm.team[i]] += 1
	if bm.morale != null:
		bm.morale._msg(bm.team[i], "戰象受驚了，往回亂衝！")
	bm.horse_died.emit(bm.pos[i] + Vector3(0, 2.0, 0))       # 只有音效（嘶鳴）


# ---------------------------------------------------------------------------
# 士兵決策之後、移動之前：象往哪走
# ---------------------------------------------------------------------------
func post_decide() -> void:
	for i in list:
		if not up(i):
			continue
		bm.stun[i] = 0.0
		bm.vel[i] = _vel[i]
		var p := bm.pos[i]
		var s := bm.squad[i]
		var order := bm.squad_order[s]
		var run := minf(bm.U_RUN[BattleManager.UnitType.CAVALRY] * bm._l_spd[bm.lo[i]], RUN_MAX)
		var dir := Vector3.ZERO
		var spd := run
		if panicking(i):
			dir = _panic_dir[i]
			bm.atk_cooldown[i] = maxf(bm.atk_cooldown[i], 0.5)      # 顧不得放箭
		elif float(_halt[i]) > bm.battle_time:
			dir = Vector3.ZERO
		else:
			var goal := Vector3.INF
			if order == BattleManager.Order.CHARGE or order == BattleManager.Order.ATTACK:
				goal = _strike_goal(i, order == BattleManager.Order.ATTACK)
			elif order != BattleManager.Order.MOVE and order != BattleManager.Order.ROUT and bm.squad_keep[s] == 0:
				var e := _pick_squad(i, true)
				if e >= 0 and _gap(i, e) < ENGAGE_HOLD and bm.squad_center[e].distance_to(slot(i)) < ENGAGE_HOLD * 2.0:
					goal = bm.squad_center[e]
			if goal == Vector3.INF:
				goal = slot(i)
				var d := Vector2(goal.x - p.x, goal.z - p.z).length()
				spd = run if d > 10.0 else run * clampf(d / 6.0, 0.0, 0.6)
				if d < 0.8:
					spd = 0.0
			dir = goal - p
			dir.y = 0.0
			dir = dir.normalized() if dir.length_squared() > 0.0001 else Vector3.ZERO
			if spd <= 0.0:
				dir = Vector3.ZERO
		if dir != Vector3.ZERO:
			dir = _steer(i, dir)
			spd *= _ground(p, dir)
		bm._mv_desired[i] = dir * spd
		bm._mv_face[i] = dir if dir != Vector3.ZERO else (bm.squad_facing[s] if float(_halt[i]) <= bm.battle_time else bm.facing[i])
	_scare()


## 馬怕象：靠近敵方戰象的騎兵，想走的速度不能超過全速的 FEAR_SPEED
func _scare() -> void:
	for i in list:
		if not up(i):
			continue
		for j in _near(i, FEAR_R):
			if bm.team[j] == bm.team[i] or bm.utype[j] != BattleManager.UnitType.CAVALRY or bm.horse_hp[j] <= 0.0 or is_elephant_lo(bm.lo[j]):
				continue
			bm._mv_desired[j] = bm._mv_desired[j].limit_length(bm.U_RUN[BattleManager.UnitType.CAVALRY] * bm._l_spd[bm.lo[j]] * FEAR_SPEED)


## 玩家騎馬靠近敵方戰象時的速度倍率
func fear_mult(p: Vector3, side: int) -> float:
	for i in list:
		if bm.team[i] != side and up(i) and Vector2(bm.pos[i].x - p.x, bm.pos[i].z - p.z).length() < FEAR_R:
			return FEAR_SPEED
	return 1.0


## 編成 rows（BattleSetup.armies 的一邊）裡超過上限的戰象不上場：每 MEN_PER_ELEPHANT 人最多 1 頭。沒超過就原樣回傳
static func cap_rows(rows: Array) -> Array:
	var men := 0
	var have := 0
	for r in rows:
		men += int(r["count"])
		if is_elephant_lo(UnitDefs.resolve(str(r["loadout"]), clampi(int(r["unit"]), 0, 2))):
			have += int(r["count"])
	var left := maxi(1, men / MEN_PER_ELEPHANT)
	if have <= left:
		return rows
	var out: Array = []
	for r in rows:
		var q: Dictionary = r.duplicate()
		if is_elephant_lo(UnitDefs.resolve(str(r["loadout"]), clampi(int(r["unit"]), 0, 2))):
			q["count"] = mini(int(r["count"]), left)
			left -= int(q["count"])
		out.append(q)
	return out


## 衝鋒：往敵隊中心走過去踩，踩過了換下一隊
func _strike_goal(i: int, attack: bool) -> Vector3:
	var s := bm.squad[i]
	var e := -1
	if attack:
		e = bm.squad_tsq[s]
		if e < 0 or bm.squad_alive[e] <= 0:
			e = -1
	if e < 0:
		e = _pick_squad(i, true)
	if e < 0:
		return Vector3.INF
	var c := bm.squad_center[e]
	if Vector2(c.x - bm.pos[i].x, c.z - bm.pos[i].z).length() < PASS_R:
		_passed[i] = e
	return c


func _gap(i: int, e: int) -> float:
	return maxf(Vector2(bm.squad_center[e].x - bm.pos[i].x, bm.squad_center[e].z - bm.pos[i].z).length() - bm.squad_spread[e], 0.0)


## 最近的敵隊：長槍隊當成比較遠、剛踩過去的那隊最後才選、騎兵追不上所以也往後排
func _pick_squad(i: int, prefer: bool) -> int:
	var best := -1
	var best_d := INF
	for e in bm.squad_count:
		if bm.squad_team[e] == bm.team[i] or bm.squad_alive[e] <= 0:
			continue
		var d := Vector2(bm.squad_center[e].x - bm.pos[i].x, bm.squad_center[e].z - bm.pos[i].z).length()
		if prefer:
			if bm._is_spear_sq(e):
				d *= SPEAR_DETOUR
			if bm.squad_type[e] == BattleManager.UnitType.CAVALRY:
				d *= SPEAR_DETOUR
			if bm.squad_order[e] == BattleManager.Order.ROUT:
				d += 60.0
			if e == int(_passed[i]):
				d += 25.0
		if d < best_d:
			best_d = d
			best = e
	return best


## 避開靠太近的己方戰象
func _steer(i: int, dir: Vector3) -> Vector3:
	var out := dir
	for j in list:
		if j == i or bm.team[j] != bm.team[i] or not up(j):
			continue
		var d := bm.pos[i] - bm.pos[j]
		d.y = 0.0
		var l := d.length()
		if l < SLOT_GAP and l > 0.01:
			out += d / l * STEER * (1.0 - l / SLOT_GAP)
	return out.normalized() if out.length_squared() > 0.0001 else dir


## 地形：陡坡、涉水、樹林都很慢（BattleTerrain.move_factor 之外再乘）
func _ground(p: Vector3, dir: Vector3) -> float:
	var f := 1.0
	var g := (bm.terrain.get_height(p.x + dir.x * 2.0, p.z + dir.z * 2.0) - bm.terrain.get_height(p.x, p.z)) / 2.0
	if g > UPHILL_FROM:
		f *= UPHILL_SLOW
	if bm.terrain.water_depth(p.x, p.z) > WATER_FROM:
		f *= WATER_SLOW
	if bm.terrain.terrain_type == BattleTerrain.Type.FOREST and bm.terrain.grove_at(p.x, p.z) > 0.5:
		f *= GROVE_SLOW
	return f


# ---------------------------------------------------------------------------
# 移動之後
# ---------------------------------------------------------------------------
func after_move(delta: float) -> void:
	_separate(delta)
	for i in list:
		if not up(i):
			continue
		var v := bm.vel[i]
		var spd := Vector2(v.x, v.z).length()
		var f := bm.facing[i]
		if spd > 0.5:
			f = Vector3(v.x / spd, 0, v.z / spd)
		var panic := panicking(i)
		var near := _near(i, bm.rad[i] + 3.2)
		if not panic and _spears(i, near, f, spd):
			spd = 0.0
			bm.vel[i] = Vector3.ZERO
		if spd > TRAMPLE_SPEED:
			_trample(i, near, f, spd, panic)
		if not panic and float(_gore_t[i]) <= bm.battle_time:
			_gore(i, near)
		_vel[i] = bm.vel[i]


## r 公尺內活著的人（敵我都有，不含自己）
func _near(i: int, r: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	var p := bm.pos[i]
	var rc := int(ceil(r / bm.cell_size))
	var w := bm._grid_w
	var cx := clampi(int((p.x - bm._grid_origin) / bm.cell_size), 0, w - 1)
	var cz := clampi(int((p.z - bm._grid_origin) / bm.cell_size), 0, w - 1)
	for gz in range(maxi(cz - rc, 0), mini(cz + rc + 1, w)):
		for gx in range(maxi(cx - rc, 0), mini(cx + rc + 1, w)):
			var j := bm._cell_head[gz * w + gx]
			while j != -1:
				if j != i and bm.state[j] != BattleManager.State.DEAD:
					var dx := bm.pos[j].x - p.x
					var dz := bm.pos[j].z - p.z
					if dx * dx + dz * dz <= r * r:
						out.append(j)
				j = bm._cell_next[j]
	return out


## 長槍擋下：正面對著象、槍尖碰到象、沒在出手也沒在收槍的長槍兵刺一下，象停住。回傳有沒有被擋住
func _spears(i: int, near: PackedInt32Array, f: Vector3, spd: float) -> bool:
	if spd < TRAMPLE_SPEED:
		return float(_halt[i]) > bm.battle_time
	var p := bm.pos[i]
	for j in near:
		var l := bm.lo[j]
		if bm.team[j] == bm.team[i] or bm._l_set[l] <= 0.0 or bm.atk_anim[j] > 0.0 or bm.set_ready[j] > bm.battle_time or bm.stun[j] > 0.0:
			continue
		var d := Vector2(bm.pos[j].x - p.x, bm.pos[j].z - p.z)
		var dl := d.length()
		if dl < 0.001 or dl > bm._l_set_reach[l] + bm.rad[i]:
			continue
		d /= dl
		if d.x * f.x + d.y * f.z < BattleManager.SET_APPROACH_COS or -(bm.facing[j].x * d.x + bm.facing[j].z * d.y) < BattleManager.GUARD_COS:
			continue
		var dmg := (bm._l_set_base[l] + spd * BattleManager.SET_SPEAR_PER_SPEED) * bm._l_set[l]
		bm._set_busy(j)
		st_halt[bm.team[i]] += 1
		_halt[i] = bm.battle_time + HALT_T
		bm.apply_damage(i, dmg, Vector3.ZERO, BattleManager.Src.MELEE, 1.0)
		return true
	return false


func _trample(i: int, near: PackedInt32Array, f: Vector3, spd: float, panic: bool) -> void:
	var p := bm.pos[i]
	var t := bm.team[i]
	var base := TRAMPLE_DMG + spd * TRAMPLE_PER_SPEED
	for j in near:
		if bm.trample_cd[j] > 0.0 or (bm.team[j] == t and not panic) or _rider_hp.has(j) or bm.state[j] == BattleManager.State.DEAD:
			continue
		var d := bm.pos[j] - p
		d.y = 0.0
		var dl := d.length()
		if dl > bm.rad[i] + bm.rad[j] + TRAMPLE_REACH or (dl > 0.3 and d.dot(f) < FRONT_COS * dl):
			continue
		bm.trample_cd[j] = TRAMPLE_CD
		# 往象的兩旁撞開，讓出路來
		var side := Vector3(-f.z, 0, f.x)
		var knock := (side * (1.0 if d.dot(side) >= 0.0 else -1.0) + f * 0.35).normalized() * TRAMPLE_KNOCK
		var friend := bm.team[j] == t
		var pm := bm._armor_pierce_mult(PIERCE, j)
		var killed := bm.apply_damage(j, base * (PANIC_FRIEND if friend else 1.0) * pm, knock, BattleManager.Src.CHARGE, -1.0, pm)
		bm.cavalry_impact.emit(bm.pos[j] + Vector3(0, 0.8, 0), spd)
		if friend:
			st_friend[t] += 1
			st_friend_kills[t] += 1 if killed else 0
		else:
			st_trample[t] += 1
			st_kills[t] += 1 if killed else 0
	_trample_player(i, f, base, panic)


func _trample_player(i: int, f: Vector3, dmg: float, panic: bool) -> void:
	var pl := bm.player
	if pl == null or pl.dead or not pl.is_targetable() or _pl_cd > 0.0 or (pl.team == bm.team[i] and not panic):
		return
	var d := pl.global_position - bm.pos[i]
	d.y = 0.0
	var dl := d.length()
	if dl > bm.rad[i] + (1.3 if pl.mounted else 0.5) + TRAMPLE_REACH or (dl > 0.3 and d.dot(f) < FRONT_COS * dl):
		return
	_pl_cd = bm.trample_cooldown
	pl.take_damage(dmg * 0.7, bm.pos[i], false, BattleManager.HORSE_HIT_CHARGE, [], true)
	bm.cavalry_impact.emit(pl.global_position + Vector3(0, 1.0, 0), 6.0)


func _gore(i: int, near: PackedInt32Array) -> void:
	var p := bm.pos[i]
	var f := bm.facing[i]
	var t := bm.team[i]
	var cand: Array[Vector2] = []
	for j in near:
		if bm.team[j] == t or bm.state[j] == BattleManager.State.DEAD:
			continue
		var d := bm.pos[j] - p
		d.y = 0.0
		var dl := d.length()
		if dl <= GORE_REACH + bm.rad[j] and (dl < 0.3 or d.dot(f) >= GORE_COS * dl):
			cand.append(Vector2(dl, j))
	if cand.is_empty():
		return
	cand.sort()
	_gore_t[i] = bm.battle_time + GORE_CD
	for k in mini(cand.size(), GORE_MAX):
		var j := int(cand[k].y)
		var d := bm.pos[j] - p
		d.y = 0.0
		var pm := bm._armor_pierce_mult(PIERCE, j)
		var killed := bm.apply_damage(j, GORE_DMG * pm, d.normalized() * 0.6, BattleManager.Src.CHARGE, -1.0, pm)
		st_gore[t] += 1
		st_kills[t] += 1 if killed else 0
	bm.cavalry_impact.emit(p + f * 2.0 + Vector3(0, 1.0, 0), 4.0)


## 象跟象不能疊在一起（一般推擠只看身邊 1.6 m 的格子，看不到這麼大的身體）
func _separate(delta: float) -> void:
	for a in list.size():
		var i := list[a]
		if not up(i):
			continue
		for b in range(a + 1, list.size()):
			var j := list[b]
			if not up(j):
				continue
			var d := bm.pos[i] - bm.pos[j]
			d.y = 0.0
			var l := d.length()
			if l >= GAP:
				continue
			var n := d / l if l > 0.01 else Vector3(0, 0, 1)
			var m := minf((GAP - l) * 0.5, 2.5 * delta)
			_shift(i, n * m)
			_shift(j, -n * m)


func _shift(i: int, by: Vector3) -> void:
	var p := bm.terrain.clamp_to_map(bm.pos[i] + by, 4.0)
	p.y = bm.terrain.get_height(p.x, p.z)
	bm.pos[i] = p


func metrics() -> Dictionary:
	var left := [0.0, 0.0]
	for i in list:
		if up(i):
			left[bm.team[i]] += snappedf(bm.horse_hp[i] / float(hp0[i]), 0.01)
	return {"n": st_n, "dead": st_dead, "hp_left": left, "trample": st_trample, "gore": st_gore, "kills": st_kills,
		"friend_hit": st_friend, "friend_kill": st_friend_kills, "spear_halt": st_halt, "panic": st_panic}


## 戰後結算的一行（沒有戰象不會呼叫）
func summary_line(t: int) -> String:
	return Lang.t("{0} 頭（倒下 {1}），踩踏與象牙擊殺 {2}，被長槍擋下 {3} 次，受驚 {4} 次、踩死自己人 {5}", [st_n[t], st_dead[t], st_kills[t], st_halt[t], st_panic[t], st_friend_kills[t]])
