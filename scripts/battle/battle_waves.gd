class_name BattleWaves
extends RefCounted
## 分批進場（只在野戰，Leo 2026-12-29）：一方超過 FIELD 人時，多的人先在場外等，場上空出位置就從自己那一側的地圖邊緣進場。
## 誰在場外看 BattleSetup.waves；大地圖上是排在後面的友軍領主（WorldBattle.make_setup）。
##
## 等待的人開戰時就生成好（陣列大小、亂數、士氣與主將都不用中途重算），但先當成不在場：state = DEAD、
## 不算進 squad_alive 與 alive_count、人放在地底下。戰果（BattleResult）把他們算成活著。

const FIELD := 500                 # 一方場上最多幾人：沒有寫在設定裡（BattleSetup.field_men）時用這個
const CHUNK := 100                 # 場上少了這麼多人才進場一批（剩下的不到一批就等空位夠）；上場人數少時是上限的五分之一
const FIRST := 20.0                # 開戰幾秒後才會有第一批
const EVERY := 15.0                # 兩批之間至少隔幾秒
const SAFE := 45.0                 # 進場的地方離敵軍小隊至少這麼遠，不夠就換旁邊
const DEPTH := -400.0              # 等待的人放在地底下多深（畫面看不到）

var bm: BattleManager
var queue: Array = [[], []]        # 每方還在場外的小隊，照進場順序
var cap := [FIELD, FIELD]          # 兩方場上最多幾人
var men := {}                      # 場外的小隊 → 士兵編號
var _next := [FIRST, FIRST]
var _keep_t := 0.0


static func any(st: BattleSetup) -> bool:
	return st.waves.any(func(rows): return not rows.is_empty())


## 生成場外的人。要在兩方場上的人都生成之後呼叫，這樣沒有援軍的戰鬥完全不變
func spawn(p_bm: BattleManager, st: BattleSetup) -> void:
	bm = p_bm
	for t in 2:
		cap[t] = int(st.field_men[t])
		var fwd := Vector3(1.0 if t == 0 else -1.0, 0, 0)
		for r in BattleElephants.cap_rows(st.waves[t]):
			var u := clampi(int(r["unit"]), 0, 2)
			var l := UnitDefs.resolve(str(r["loadout"]), u)
			var left := int(r["count"])
			while left > 0:
				var n := mini(left, bm.squad_size)
				left -= n
				var sq := bm._add_squad(t, Vector3(-fwd.x * (bm.terrain.half_extent() - 10.0), 0, 0), fwd, u, l)
				bm.squad_dep[sq] = BattleDeploy.role_of(l)
				var ids := PackedInt32Array()
				for m in n:
					ids.append(bm.count)
					bm._add_soldier(t, sq, m)
				queue[t].append(sq)
				men[sq] = ids
				bm.squad_alive[sq] = 0
				bm.alive_count[t] -= n
				for i in ids:
					bm.state[i] = BattleManager.State.DEAD


## 其他模組（士氣、戰象…）都設好之後：放到看不見的地方
func hide_all() -> void:
	for sq in men:
		for i in men[sq]:
			bm.pos[i].y = DEPTH
			bm.prev_pos[i].y = DEPTH


## 一批幾人
func chunk(t: int) -> int:
	return clampi(int(cap[t]) / 5, 20, CHUNK)


func waiting(t: int) -> int:
	return queue[t].reduce(func(n, sq): return n + men[sq].size(), 0)


## 這個士兵還在場外嗎
func waits(i: int) -> bool:
	return men.has(bm.squad[i])


func tick(delta: float) -> void:
	if men.is_empty():
		return
	_keep_t -= delta
	if _keep_t <= 0.0:                     # 畫面上陣亡太久的人會永久隱藏，等待的人不能被當成那種
		_keep_t = 1.0
		for sq in men:
			for i in men[sq]:
				bm.dead_time[i] = bm.battle_time
	for t in 2:
		if queue[t].is_empty() or bm.battle_time < _next[t]:
			continue
		var room: int = cap[t] - bm.alive_count[t]
		if room < mini(chunk(t), waiting(t)):
			continue
		var come: Array[int] = []
		var n := 0
		while not queue[t].is_empty() and room >= men[queue[t][0]].size() and n < chunk(t):
			room -= men[queue[t][0]].size()
			n += men[queue[t][0]].size()
			come.append(queue[t].pop_front())
		if not come.is_empty():
			_next[t] = bm.battle_time + EVERY
			_arrive(t, come)


## 場上沒有人了：不等時間，下一批直接進場
func rush(t: int) -> void:
	var come: Array[int] = []
	var n := 0
	while not queue[t].is_empty() and n < chunk(t):
		n += men[queue[t][0]].size()
		come.append(queue[t].pop_front())
	_next[t] = bm.battle_time + EVERY
	_arrive(t, come)


func _arrive(t: int, come: Array[int]) -> void:
	var fwd := Vector3(1.0 if t == 0 else -1.0, 0, 0)
	var lim := bm.terrain.half_extent() - 10.0
	var mine := bm._army_center(t) if bm.alive_count[t] > 0 else Vector3(-fwd.x * lim * 0.5, 0, 0)
	var at := _entry(t, -fwd.x * lim, clampf(mine.z, -lim * 0.8, lim * 0.8), lim)
	var ai: bool = bm.ai_team[t]
	var n := 0
	for sq in come:
		bm.squad_alive[sq] = men[sq].size()
	bm._arrange(come)
	var deep := 0.0
	for sq in come:
		deep = maxf(deep, bm.squad_off[sq].y)
	for sq in come:
		var off: Vector2 = bm.squad_off[sq]
		bm.squad_facing[sq] = fwd
		var spot := bm._place(at + fwd * deep, fwd, off)
		spot = Vector3(clampf(spot.x, -lim, lim), 0, clampf(spot.z, -lim, lim))
		bm.squad_anchor[sq] = spot
		bm.squad_center[sq] = spot
		var ids: PackedInt32Array = men[sq]
		men.erase(sq)
		for i in ids:
			var p := bm.terrain.clamp_to_map(bm.slot_position(sq, bm.slot[i]), 4.0)
			p.y = bm._floor_y(0, p)
			bm.pos[i] = p
			bm.prev_pos[i] = p
			bm.vel[i] = Vector3.ZERO
			bm.facing[i] = fwd
			bm.dead_time[i] = 0.0
			bm.state[i] = BattleManager.State.IDLE
		n += ids.size()
		_orders(t, sq, ai, spot, mine, fwd, off)
	bm.alive_count[t] += n
	if bm.morale != null:
		bm.morale.start_n[t] += n
	bm._ai_note(t, "援軍 %d 人進場，還有 %d 人在場外" % [n, waiting(t)])   # i18n:off 開發者紀錄
	bm.wave_arrived.emit(t, n, waiting(t))


## 剛進場要做什麼：同一類兵已經在衝鋒就跟著衝；不然走到自己軍隊後面排好，等命令
func _orders(t: int, sq: int, ai: bool, spot: Vector3, mine: Vector3, fwd: Vector3, off: Vector2) -> void:
	var charge: bool = bm.alive_count[t] <= 0 or (ai and bm._ai_phase[t] >= 2)
	if not ai and not charge:
		var same := 0
		var on := 0
		for s in bm.squad_count:
			if bm.squad_team[s] == t and s != sq and bm.squad_alive[s] > 0 and bm.command_type(s) == bm.command_type(sq):
				same += 1
				on += int(bm.squad_order[s] == BattleManager.Order.CHARGE)
		charge = same > 0 and on * 2 > same
	if charge:
		bm.squad_order[sq] = BattleManager.Order.CHARGE
	else:
		bm._start_move(sq, spot, bm.terrain.clamp_to_map(bm._place(mine - fwd * 18.0, fwd, off), 6.0))


## 進場的地方：自己那一側的地圖邊緣，先試正對自己軍隊的位置，敵軍太近就挑離敵軍最遠的
func _entry(t: int, x: float, z: float, lim: float) -> Vector3:
	var best := Vector3(x, 0, z)
	var most := -1.0
	for c in [z, 0.0, -lim * 0.6, lim * 0.6]:
		var p := Vector3(x, 0, c)
		var near := INF
		for s in bm.squad_count:
			if bm.squad_team[s] != t and bm.squad_alive[s] > 0:
				near = minf(near, Vector2(bm.squad_center[s].x - x, bm.squad_center[s].z - c).length())
		if near >= SAFE:
			return p
		if near > most:
			most = near
			best = p
	return best
