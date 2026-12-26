class_name TownNav
extends RefCounted
## 據點裡的士兵找路。直線走得到就照舊直走；被房子、圍籬擋住才查路（引擎內建的 A*，走街道比穿過田地便宜）。
##
## 只算「往哪裡走」，不管打誰、陣形、推擠：BattleManager 每一步決策完，steer() 把被擋住的人的前進方向改成下一個轉角。
## 因此 C++ 引擎與 GDScript 參考版共用同一份結果，沒有這張地圖的場地（野戰、現有的攻城）完全不經過這裡。

const PAD := 0.45                 # 障礙往外留多少（士兵的半徑）
const DEEP := 0.6                  # 水深超過這麼多公尺算深水
const TIGHT := 1.2                # 離障礙這麼近的格子比較貴：盡量走路中間
const COST_ROAD := 1.0
const COST_OPEN := 1.6
const COST_TIGHT := 1.0           # 太靠近障礙再加
const REFRESH := 18               # 每個士兵隔幾個物理步重看一次（錯開算）
const LOOK := 14.0                # 沿著路最遠先看多遠的轉角
const REACH := 0.7
const BUDGET := 6                 # 一個物理步最多查幾條路，超過的下次再查

var n := 0
var _half := 0.0
var solid := PackedByteArray()    # 1 = 走不過去
var roof := PackedByteArray()     # 1 = 箭會被房子擋住
var _astar := AStarGrid2D.new()
var _near_free := PackedInt32Array()     # 每一格最近的可走格（到得了的那一片）
var _cache := {}                  # [起點格, 終點格] → 路線
var _left := 0
var _step := 0

# 每個士兵：要去哪、路線、下一個轉角
var _on := PackedByteArray()
var _wp := PackedVector2Array()
var _goal := PackedVector2Array()
var _last := PackedByteArray()    # 1 = 下一個轉角就是終點
var _route: Array = []
var _sq_wp := PackedVector2Array()
var _sq_at := PackedInt32Array()
var post := PackedByteArray()     # 小隊 = 1：守位的時候射不到也不往前找位置，等敵人走出來（BattleTownAI 填）

# 統計（--perf）
var stat_paths := 0
var stat_us := 0
var stat_max := 0


## deep = true：水深超過 DEEP 的地方走不過去，只能走橋或繞岸邊（格局 raid 的 "deep"）
func build(t: TownTerrain, roofs: Array[Vector4], deep := false) -> void:
	n = t.size_m
	_half = t.half_extent()
	solid.resize(n * n)
	roof.resize(n * n)
	var tight := PackedByteArray()
	tight.resize(n * n)
	for ob in t.obstacles:
		_stamp(solid, ob.x, ob.y, ob.z + PAD)
		_stamp(tight, ob.x, ob.y, ob.z + TIGHT)
	for r in roofs:
		_stamp(roof, r.x, r.y, r.z - 1.0)
	if deep:
		for c in n * n:
			var p := _center(c)
			if t.get_height(p.x, p.y) < t.water_level - DEEP:
				solid[c] = 1
	# 地圖邊緣走不到
	for k in n:
		for c: int in [k * n, k * n + n - 1, k, (n - 1) * n + k]:
			solid[c] = 1
	_flood()
	_astar.region = Rect2i(0, 0, n, n)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.update()
	for z in n:
		for x in n:
			var c := z * n + x
			var id := Vector2i(x, z)
			if solid[c] != 0:
				_astar.set_point_solid(id)
				continue
			var w := COST_ROAD if t.on_road(x + 0.5 - _half, z + 0.5 - _half) else COST_OPEN
			_astar.set_point_weight_scale(id, w + (COST_TIGHT if tight[c] != 0 else 0.0))


func _stamp(a: PackedByteArray, x: float, z: float, r: float) -> void:
	for cz in range(maxi(int(z - r + _half), 0), mini(int(z + r + _half), n - 1) + 1):
		for cx in range(maxi(int(x - r + _half), 0), mini(int(x + r + _half), n - 1) + 1):
			if Vector2(cx + 0.5 - _half - x, cz + 0.5 - _half - z).length() < r:
				a[cz * n + cx] = 1


## 從地圖西側往內灌：圍死的地方當成走不到；再從可走的格子往外擴，得到每一格最近的可走格
func _flood() -> void:
	var start := -1
	for x in n:
		if solid[(n / 2) * n + x] == 0:
			start = (n / 2) * n + x
			break
	var seen := PackedByteArray()
	seen.resize(n * n)
	var q := PackedInt32Array([start])
	seen[start] = 1
	var h := 0
	while h < q.size():
		var c := q[h]
		h += 1
		for d: int in [1, -1, n, -n]:
			if seen[c + d] == 0 and solid[c + d] == 0:
				seen[c + d] = 1
				q.append(c + d)
	_near_free.resize(n * n)
	_near_free.fill(-1)
	for c in n * n:
		if seen[c] == 0:
			solid[c] = 1
	for c in q:
		_near_free[c] = c
	h = 0
	while h < q.size():
		var c := q[h]
		h += 1
		var cx := c % n
		for d: int in [1, -1, n, -n]:
			var e := c + d
			if e < 0 or e >= n * n or (d == 1 and cx == n - 1) or (d == -1 and cx == 0):
				continue
			if _near_free[e] < 0:
				_near_free[e] = _near_free[c]
				q.append(e)


func cell_of(x: float, z: float) -> int:
	return clampi(int(z + _half), 0, n - 1) * n + clampi(int(x + _half), 0, n - 1)


func _center(c: int) -> Vector2:
	return Vector2(c % n + 0.5 - _half, c / n + 0.5 - _half)


## 站得下人的位置：原本就走得到就不動，否則換成最近的可走格
func snap(p: Vector2) -> Vector2:
	var c := cell_of(p.x, p.y)
	return p if solid[c] == 0 else _center(_near_free[c])


## a 到 b 的直線有沒有碰到 grid 裡的東西。起點自己貼著牆不算（被擠到牆邊的人）
func clear(grid: PackedByteArray, a: Vector2, b: Vector2) -> bool:
	var d := a.distance_to(b)
	var m := int(d * 2.0) + 1
	var step := (b - a) / m
	var x := a.x + _half
	var z := a.y + _half
	var k0 := 0
	if grid[cell_of(a.x, a.y)] != 0:
		k0 = 3
	for k in range(k0, m + 1):
		var cx := clampi(int(x + step.x * k), 0, n - 1)
		var cz := clampi(int(z + step.y * k), 0, n - 1)
		if grid[cz * n + cx] != 0:
			return false
	return true


func _find(a: Vector2, b: Vector2) -> PackedVector2Array:
	var ca := _near_free[cell_of(a.x, a.y)]
	var cb := cell_of(b.x, b.y)
	var key := ca * 100000 + cb
	if _cache.has(key):
		return _cache[key]
	_left -= 1
	stat_paths += 1
	var ids := _astar.get_id_path(Vector2i(ca % n, ca / n), Vector2i(cb % n, cb / n))
	var out := PackedVector2Array()
	for k in range(0, ids.size(), 2):
		out.append(Vector2(ids[k].x + 0.5 - _half, ids[k].y + 0.5 - _half))
	out.append(b)
	if _cache.size() > 20000:
		_cache.clear()
	_cache[key] = out
	return out


## 路線上從 a 看得到的最遠一點；都看不到（被擠離路線）回傳 INF
func _ahead(route: PackedVector2Array, a: Vector2) -> Vector2:
	# 先找最靠近的一點，再往前看
	var near := 0
	var best := INF
	for k in route.size():
		var d := a.distance_squared_to(route[k])
		if d < best:
			best = d
			near = k
	var last := mini(near + int(LOOK / 2.0), route.size() - 1)
	for k in range(last, near, -1):
		if clear(solid, a, route[k]):
			return route[k]
	if a.distance_squared_to(route[near]) > 0.6 and clear(solid, a, route[near]):
		return route[near]
	return Vector2.INF


func setup(count: int, squads: int) -> void:
	_on.resize(count)
	_on.fill(0)
	_last.resize(count)
	_wp.resize(count)
	_goal.resize(count)
	_route.resize(count)
	for i in count:
		_route[i] = PackedVector2Array()
	_sq_wp.resize(squads)
	_sq_at.resize(squads)
	_sq_at.fill(-1000)
	post.resize(squads)
	post.fill(0)


func begin_step() -> void:
	_step += 1
	_left = BUDGET


## 小隊列隊行進時，集結點這一步該往哪裡走
func march(s: int, a: Vector2, g: Vector2) -> Vector2:
	if _step - _sq_at[s] >= REFRESH or a.distance_squared_to(_sq_wp[s]) < 0.25:
		_sq_at[s] = _step
		if clear(solid, a, g):
			_sq_wp[s] = g
		else:
			var w := _ahead(_find(a, g), a)
			_sq_wp[s] = w if w != Vector2.INF else g
	return _sq_wp[s]


## 決策之後、移動之前：被擋住的人改往下一個轉角走
func steer(bm: BattleManager) -> void:
	var t0 := Time.get_ticks_usec()
	var des := bm._mv_desired
	var face := bm._mv_face
	var pos := bm.pos
	for i in range(bm._sim_phase, bm.count, bm.sim_div):
		if bm.state[i] == BattleManager.State.DEAD:
			continue
		var p := Vector2(pos[i].x, pos[i].z)
		var d := Vector2(des[i].x, des[i].z)
		if (_step + i) % REFRESH < bm.sim_div or (_on[i] != 0 and _last[i] == 0 and p.distance_squared_to(_wp[i]) < REACH * REACH):
			_look(bm, i, p, d)
		if _on[i] == 0:
			continue
		var spd := d.length()
		if spd < 0.05 or d.dot(_goal[i] - p) < spd * p.distance_to(_goal[i]) * 0.9:
			continue                       # 站著打、後退、脫離：不插手
		var to := _wp[i] - p
		var l := to.length()
		if _last[i] != 0 and l < 0.5:
			des[i] = Vector3.ZERO          # 隊形位置在房子裡：走到最近的地方就站住
			continue
		var dir := Vector3(to.x / l, 0, to.y / l)
		des[i] = dir * spd
		face[i] = dir
	bm._mv_desired = des
	bm._mv_face = face
	var us := Time.get_ticks_usec() - t0
	stat_us += us
	stat_max = maxi(stat_max, us)


## 重看一個人的路：他現在想去哪、直線走不走得到、弓兵射不射得到
func _look(bm: BattleManager, i: int, p: Vector2, d: Vector2) -> void:
	var tg := bm.target[i]
	var tp := Vector2.INF
	if tg != BattleManager.NO_TARGET:
		var t3 := bm._target_pos(tg)
		tp = Vector2(t3.x, t3.z)
		if bm.utype[i] == BattleManager.UnitType.ARCHER or (bm._l_tags[bm.lo[i]] & BattleManager.Tag.HORSE_ARCHER) != 0:
			# 中間隔著房子：當成射不到，會自己往前走到看得見的地方
			bm.arc_blocked[i] = 0 if clear(roof, p, tp) else 255
	_on[i] = 0
	var spd := d.length()
	if spd < 0.05:
		return
	d /= spd
	var g := Vector2.INF
	if tp != Vector2.INF and d.dot((tp - p).normalized()) > 0.97:
		g = tp
		var q := bm.squad[i]
		if post[q] != 0 and bm.squad_order[q] == BattleManager.Order.HOLD:
			var h := bm.slot_position(q, bm.slot[i])
			_goal[i] = tp
			_wp[i] = snap(Vector2(h.x, h.z))
			_on[i] = 1
			_last[i] = 1                   # 站在自己的位置上，已經離開就走回去
			return
	else:
		var s := bm.squad[i]
		var o := bm.squad_order[s]
		var g3 := bm.squad_center[bm.squad_tsq[s]] if (o == BattleManager.Order.ATTACK and bm.squad_tsq[s] >= 0) else bm.slot_position(s, bm.slot[i])
		if d.dot((Vector2(g3.x, g3.z) - p).normalized()) < 0.97:
			return
		g = Vector2(g3.x, g3.z)
	_goal[i] = g
	var gf := snap(g)
	if clear(solid, p, gf):
		if gf != g:
			_on[i] = 1
			_last[i] = 1
			_wp[i] = gf
		return
	var route: PackedVector2Array = _route[i]
	if route.is_empty() or route[-1].distance_squared_to(gf) > 9.0:
		if _left <= 0 and not _cache.has(_near_free[cell_of(p.x, p.y)] * 100000 + cell_of(gf.x, gf.y)):
			return                         # 這一步查太多條了，下一輪再查
		route = _find(p, gf)
		_route[i] = route
	var w := _ahead(route, p)
	if w == Vector2.INF:
		# 被擠離原本的路線：從現在的位置重查
		if _left > 0:
			route = _find(p, gf)
			_route[i] = route
			w = _ahead(route, p)
		if w == Vector2.INF:
			w = route[mini(1, route.size() - 1)]
	_on[i] = 1
	_last[i] = 0
	_wp[i] = w
