class_name SiegeMap
extends Node3D
## 攻城戰的城牆、城門、雲梯、內側坡道與攻城槌（全部佔位幾何）。
##
## 同一份配置有兩個用途（跟地形一樣）：
##   1. 方塊碰撞 → 給玩家與馬（CharacterBody3D）用：玩家可以走雲梯、坡道、牆頂
##   2. 純數學查詢 → 給戰場管理器的士兵用（士兵不進物理引擎）：
##      士兵多一個「所在層」lvl：0 地面、1 牆頂（含內側坡道）、2 雲梯上。
##      移動後由 resolve() 修正位置與層（牆擋住、從梯腳爬上去、從坡道走下來），
##      floor_y() 給高度，waypoint() 給跨層的導航點（往哪道梯子／坡道／城門走）。
##
## 城牆、城門、雲梯、坡道、塔樓、站位都讀 lay（SiegeLayout，一座城一份）；這裡的常數只剩不分城的規則。
## 座標：攻方在西（-X），城牆外側面在 x = lay.wall_x0，牆頂走道到 x = lay.wall_x1，城內在東。
## 城牆貫穿整張地圖（南北向），攻方只能爬梯或撞開城門。

const PARAPET_H := 1.15        # 女兒牆高度
const LADDER_HALF := 0.7       # 雲梯半寬
const LADDER_SPEED := 1.0
## 城門破了以後，離梯腳多近的攻方還繼續爬梯（z：梯子半寬外再多幾公尺；x：梯腳前幾公尺），其他人改走城門
const LADDER_NEAR_Z := 0.3
const LADDER_NEAR_X := 1.6      # 爬梯的水平速度（m/s）；約 3.4 秒爬上 6.5 公尺
## 塔樓頂（2026-12-16 Leo：城門兩側的城牆要有樓梯可以上塔樓）：塔頂比牆頂高 lay.tower_h，
## 可站範圍 x ∈ [tower_x0, tower_x1]、離城門中線 bastion_z（塔樓本體加上牆頂走道外側那一段）。
## 樓梯在牆頂走道外側（x ∈ [walk_x0, tower_x1]），從離城門中線 stair_z1 處往城門方向爬到塔頂；只能從樓梯口上下，
## 塔頂其他邊（城門那側、城內那側）都是牆。牆頂走道 x ∈ [tower_x1, wall_x1] 照樣可以通過。
## 雲梯由攻方扛去架設（2026-12-18 Leo）：開局雲梯平放在攻方步兵旁，梯子附近（LADDER_CARRY_R 內）有 LADDER_CARRY_MIN 個攻方步兵
## 就跟著他們走（位置 = 這些人的中心）；扛到梯腳（離梯腳 LADDER_AT_FOOT 內）、旁邊一直有人，花 LADDER_RAISE_T 秒架起來才能爬。
## 扛梯的人死光，梯子就倒在原地，要這道梯的攻方先回去撿。--no-ladder-carry：開局就架好（舊版）
const LADDER_CARRY_R := 2.5
const LADDER_CARRY_MIN := 2
const LADDER_AT_FOOT := 3.0
const LADDER_RAISE_T := 6.0
const LADDER_CARRY_SPEED := 0.6   # 扛梯的人走路／跑步速度倍率
## 攻城槌
const RAM_LEN := 4.4
const RAM_HALF_W := 0.8
const RAM_SPEED := 1.0         # 推槌人數足夠時的速度（m/s）
const RAM_CREW_FULL := 6       # 這麼多人推就是全速
const RAM_HIT_INTERVAL := 2.4
const RAM_HIT_DMG := 100.0
## 攻城槌頂棚（2026-12-22）：人字形屋頂，屋脊在車身中線、往兩側斜下到屋簷。箭飛的路徑由上往下穿過屋頂就插在上面（C++ 同一套）。
## 屋簷半寬由 GameConfig.ram_roof 決定（離中線幾公尺；推槌兵站在離中線 RAM_HALF_W + 0.8 = 1.6 公尺）
const RAM_ROOF_RIDGE := 2.9    # 屋脊高度（離地）
const RAM_ROOF_EAVE_Y := 2.1   # 屋簷高度（離地，比士兵 1.8 公尺高）
const RAM_ROOF_EAVE := 0.93    # 原本屋頂畫面的屋簷半寬
## 城垛擋近戰（2026-12-22 Leo 守城提案第三步）：梯口保留女兒牆下半段的矮牆（LADDER_SILL_H，跟其他地方的女兒牆下半段一樣高），
## 近戰出手從胸口（離地 STRIKE_H）到目標胸口的直線穿過女兒牆實心的部分就打不到（C++ 同一套）。GameConfig.crenel_block 關掉 = 舊版
const LADDER_SILL_H := 0.55
const STRIKE_H := 1.2

enum Zone { OUT, IN, WALL, LADDER }

var terrain: BattleTerrain
var lay: SiegeLayout           # 這座城的攻城配置
var base_y := 0.0              # 城牆附近的地面高度（地形在這一帶壓平）
var gate_hp := 0.0
var gate_broken := false
var ram_pos := Vector3.ZERO
var ram_crew := 0              # 目前在槌旁邊的人數（BattleManager 每步更新）
var ram_hit_t := 0.0
var ram_at_gate := false
var ram_swing := 0.0           # 撞擊動畫（1 → 0）

## 雲梯狀態（每道一格）：up 架好了、carried 有人扛著、pos 平放／扛著時的位置（地面）、raise 架設進度 0～1
var ladder_up: Array[bool] = []
var ladder_carried: Array[bool] = []
var ladder_pos: Array[Vector3] = []
var ladder_raise: Array[float] = []
var _ladder_nodes: Array[Node3D] = []
var _ladder_shapes: Array[CollisionShape3D] = []
var _ladder_len := 7.0
var _ladder_ang := 1.0

## waypoint() 的附帶結果：+1 = 想往上爬（梯／坡道），-1 = 想往下，0 = 不換層
var last_climb := 0
## waypoint 回傳的是梯腳前的排隊點（還輪不到爬，或梯子還沒架好）：走到附近就慢下來站著等，不要全速擠向同一點（會繞圈，2026-12-19）
var last_queue := false
## resolve() 的附帶結果：修正後的層
var last_level := 0

var _gate_body: StaticBody3D
var _gate_mesh: Node3D
var _gate_broken_mesh: Node3D
var _ram_node: Node3D
var _ram_log: Node3D
var _ram_body: AnimatableBody3D        # 攻城槌的碰撞（擋玩家與馬；士兵另由 _resolve_ground 擋）
var _stone: StandardMaterial3D
var _stone_dark: StandardMaterial3D
var _wood: StandardMaterial3D
var _wood_dark: StandardMaterial3D
var _hd: HdSiege = null


func build(p_terrain: BattleTerrain, p_lay: SiegeLayout) -> void:
	terrain = p_terrain
	lay = p_lay
	var n := lay.ladder_z.size()
	ladder_up.resize(n)
	ladder_carried.resize(n)
	ladder_pos.resize(n)
	ladder_raise.resize(n)
	base_y = terrain.get_height(lay.mid_x(), lay.gate_z)
	_stone = _mat(Color(0.62, 0.60, 0.55))
	_stone_dark = _mat(Color(0.48, 0.46, 0.43))
	_wood = _mat(Color(0.52, 0.36, 0.20))
	_wood_dark = _mat(Color(0.36, 0.25, 0.15))
	_build_walls()
	_build_gate()
	_build_ladders()
	_build_ramps()
	_build_keep()
	_build_ram()
	reset()


## 切換新美術的外觀。只換畫面，配置與碰撞都不變
func set_hd_look(on: bool) -> void:
	if on and _hd == null:
		_hd = HdSiege.new()
		add_child(_hd)
		_hd.setup(self)
	if _hd:
		_hd.show_look(on)


func reset() -> void:
	gate_hp = lay.gate_hp
	gate_broken = false
	ram_pos = Vector3(lay.ram_x, terrain.get_height(lay.ram_x, lay.gate_z), lay.gate_z)
	ram_hit_t = RAM_HIT_INTERVAL
	ram_at_gate = false
	ram_swing = 0.0
	ram_crew = 0
	if _gate_body:
		_gate_body.process_mode = Node.PROCESS_MODE_INHERIT
		(_gate_body.get_child(0) as CollisionShape3D).disabled = false
		_gate_mesh.visible = true
		_gate_broken_mesh.visible = false
	if _ram_body:
		(_ram_body.get_child(0) as CollisionShape3D).disabled = false
	for k in lay.ladder_z.size():
		set_ladder(k, true, lay.ladder_z[k], Vector3(lay.ladder_foot_x(), 0, lay.ladder_z[k]))


func wall_top() -> float:
	return base_y + lay.wall_h


## 攻城槌抵住城門時的位置（車身中心的 x）
func ram_stop_x() -> float:
	return lay.wall_x0 - 0.35 - RAM_LEN * 0.5


## 設定第 k 道雲梯：up = 架好（開局或 --no-ladder-carry）；否則平放在 at
func set_ladder(k: int, up: bool, _lz: float, at: Vector3) -> void:
	ladder_up[k] = up
	ladder_carried[k] = false
	ladder_raise[k] = 1.0 if up else 0.0
	ladder_pos[k] = Vector3(at.x, 0, at.z)
	update_ladder_visual(k)


## 雲梯的畫面與碰撞：架好＝原本的斜梯；架設中從平放轉到斜立；平放／扛著＝橫躺在 ladder_pos（扛著時舉到肩高）
func update_ladder_visual(k: int) -> void:
	if k >= _ladder_nodes.size():
		return
	var node := _ladder_nodes[k]
	var foot := Vector3(lay.ladder_foot_x(), terrain.get_height(lay.ladder_foot_x(), lay.ladder_z[k]), lay.ladder_z[k])
	if ladder_up[k]:
		node.position = foot
		node.rotation = Vector3.ZERO
	elif ladder_raise[k] > 0.0:
		node.position = foot
		node.rotation = Vector3(0, 0, -_ladder_ang * (1.0 - ladder_raise[k]))
	else:
		var lp := ladder_pos[k]
		var x0 := lp.x - _ladder_len * 0.5
		node.position = Vector3(x0, terrain.get_height(lp.x, lp.z) + (1.1 if ladder_carried[k] else 0.1), lp.z)
		node.rotation = Vector3(0, 0, -_ladder_ang)
	_ladder_shapes[k].set_deferred("disabled", not ladder_up[k])


## 牆頂上這一點是不是在塔頂（不含樓梯）
func in_tower_top(p: Vector3) -> bool:
	var az := absf(p.z - lay.gate_z)
	return az >= lay.bastion_z.x and az <= lay.bastion_z.y and p.x >= lay.tower_x0 and p.x <= lay.tower_x1


## 牆頂上這一點是不是在塔樓樓梯上
func in_stair(p: Vector3) -> bool:
	var az := absf(p.z - lay.gate_z)
	return az > lay.bastion_z.y and az <= lay.stair_z1 and p.x >= lay.walk_x0 and p.x <= lay.tower_x1


## 塔頂或樓梯（牆頂上「塔樓那一區」，只能從樓梯口進出）
func on_tower(p: Vector3) -> bool:
	return in_tower_top(p) or in_stair(p)


## 牆頂上兩點之間隔著塔樓的出入口（一個在塔樓上、一個不在，或在不同側的塔樓）：要走樓梯
func tower_split(a: Vector3, b: Vector3) -> bool:
	var ha := on_tower(a)
	var hb := on_tower(b)
	if ha != hb:
		return true
	return ha and signf(a.z - lay.gate_z) != signf(b.z - lay.gate_z)


# ---------------------------------------------------------------------------
# 士兵查詢
# ---------------------------------------------------------------------------
## 某層某點的地面高度
func floor_y(level: int, p: Vector3) -> float:
	match level:
		1:
			if p.x > lay.wall_x1:
				return base_y + lay.wall_h * clampf(1.0 - (p.x - lay.wall_x1) / lay.ramp_run, 0.0, 1.0)
			if in_tower_top(p):
				return base_y + lay.wall_h + lay.tower_h
			if in_stair(p):
				return base_y + lay.wall_h + lay.tower_h * clampf((lay.stair_z1 - absf(p.z - lay.gate_z)) / lay.stair_run, 0.0, 1.0)
			return base_y + lay.wall_h
		2:
			var t := clampf((p.x - lay.ladder_foot_x()) / lay.ladder_run, 0.0, 1.0)
			return lerpf(terrain.get_height(p.x, p.z), base_y + lay.wall_h, t)
	return terrain.get_height(p.x, p.z)


func zone_of(level: int, x: float) -> int:
	match level:
		1:
			return Zone.WALL
		2:
			return Zone.LADDER
	return Zone.OUT if x < lay.mid_x() else Zone.IN


## 玩家（物理角色）所在區域：用高度判斷是否在牆上
func zone_of_point(p: Vector3) -> int:
	var above := p.y - base_y
	if above > 2.2:
		if p.x < lay.walk_x0 - 0.1 and nearest_ladder(p.z) >= 0 and absf(p.z - lay.ladder_z[nearest_ladder(p.z)]) < LADDER_HALF + 0.3:
			return Zone.LADDER
		if p.x >= lay.wall_x0 - 0.2:
			return Zone.WALL
		return Zone.LADDER
	return Zone.OUT if p.x < lay.mid_x() else Zone.IN


func nearest_ladder(z: float) -> int:
	var best := 0
	for k in lay.ladder_z.size():
		if absf(z - lay.ladder_z[k]) < absf(z - lay.ladder_z[best]):
			best = k
	return best


func nearest_ramp(z: float, goal_z: float) -> int:
	var best := 0
	var best_c := INF
	for k in lay.ramp_z.size():
		var c := absf(z - lay.ramp_z[k]) + absf(goal_z - lay.ramp_z[k])
		if c < best_c:
			best_c = c
			best = k
	return best


## 跨層導航：從 (level, p) 要到 goal（所在區域 goal_zone），下一個要直走過去的點。
## ladder_pref：小隊指定的梯子（-1 = 自己挑最近的）。結果的 last_climb 表示是否要換層。
func waypoint(level: int, p: Vector3, goal: Vector3, goal_zone: int, ladder_pref := -1, no_ladder := false) -> Vector3:
	var w := _waypoint(level, p, goal, goal_zone, ladder_pref, no_ladder)
	return tower_detour(p, w) if level == 1 and last_climb == 0 else w


## 牆頂上從 p 直走到 goal 會不會撞上城門塔樓（含樓梯）。會的話先靠到城內那側的走道，再沿走道走過塔樓；人在塔樓上不管（tower_route 處理）
func tower_detour(p: Vector3, goal: Vector3) -> Vector3:
	if not lay.nav_fix or p.x > lay.wall_x1 or on_tower(p):
		return goal
	var zc := (lay.bastion_z.x + lay.stair_z1) * 0.5
	var half := (lay.stair_z1 - lay.bastion_z.x) * 0.5
	var lane := (lay.tower_x1 + lay.wall_x1) * 0.5
	for s: float in [-1.0, 1.0]:
		var c := lay.gate_z + s * zc
		if _segment_hits_box(p.x, p.z - c, goal.x, goal.z - c, lay.tower_x0 - 1.0, lay.tower_x1 + 0.4, half + 0.4):
			if p.x < lane - 0.3:
				return Vector3(lane, 0, p.z)
			return Vector3(lane, 0, c + signf(goal.z - p.z) * (half + 1.0))
	return goal


func _waypoint(level: int, p: Vector3, goal: Vector3, goal_zone: int, ladder_pref: int, no_ladder: bool) -> Vector3:
	last_climb = 0
	last_queue = false
	var z := zone_of(level, p.x)
	# no_ladder（騎兵）：不爬梯子。牆上要去城外 → 先走坡道下到城內，再從城門出去；城外要上牆 → 從城門進城走坡道
	if no_ladder:
		if z == Zone.WALL and (goal_zone == Zone.OUT or goal_zone == Zone.LADDER):
			goal_zone = Zone.IN
			goal = Vector3(lay.wall_x1 + lay.ramp_run + 3.0, 0, goal.z)
		elif z == Zone.OUT and (goal_zone == Zone.WALL or goal_zone == Zone.LADDER):
			return _through_gate(p, 1.0) if gate_broken else p
	if level == 0 and (goal_zone == Zone.OUT or goal_zone == Zone.IN) and crosses_wall(p, goal) and gate_broken:
		# 地面上要穿過城牆（目標在門洞裡或另一邊）：城門破了先走到門洞口；沒破就照下面爬梯／走坡道上牆
		var side := -1.0 if p.x < lay.mid_x() else 1.0
		return Vector3(lay.bastion_x.x - 1.0 if side < 0.0 else lay.wall_x1 + 2.0, 0, lay.gate_z)
	if level == 1 and (goal_zone != Zone.WALL and on_tower(p) or goal_zone == Zone.WALL and tower_split(p, goal)):
		return tower_route(p, goal, goal_zone == Zone.WALL)
	if z == goal_zone and z != Zone.LADDER:
		return ramp_detour(p, goal, 0.5) if level == 0 else goal
	match z:
		Zone.LADDER:
			var lz: float = lay.ladder_z[nearest_ladder(p.z)]
			if goal_zone == Zone.OUT:
				last_climb = -1
				return Vector3(lay.ladder_foot_x() - 1.5, 0, lz)
			last_climb = 1
			return Vector3(lay.walk_x0 + 0.9, 0, lz)
		Zone.OUT:
			if gate_broken:
				# 城門破了：除非人就站在梯腳正前方（下一個就要爬），否則從城門進城（再走坡道上牆），不去梯子排隊。
				# 2026-12-14：以前「梯腳旁 3 m 內」都算，上百人擠在梯腳等被堵住的梯頂，城門開了也沒人進城
				var lk0 := ladder_pref if ladder_pref >= 0 else _best_ladder(p.z, goal.z)
				var near_ladder := absf(p.z - lay.ladder_z[lk0]) < LADDER_HALF + LADDER_NEAR_Z and p.x > lay.ladder_foot_x() - LADDER_NEAR_X
				if goal_zone == Zone.IN or not near_ladder:
					return _through_gate(p, 1.0)
			return _to_ladder_up(p, goal, ladder_pref)
		Zone.IN:
			if goal_zone == Zone.OUT and gate_broken:
				return _through_gate(p, -1.0)
			# 往牆上（或要從梯子下去到城外）：先走坡道上牆
			var rk := nearest_ramp(p.z, goal.z)
			var rz: float = lay.ramp_z[rk]
			# 坡道口：在坡道寬度內就直接往上走（保持自己的那一線，不全部擠向正中央）；
			# 否則先到坡道口排隊（依自己的 z 分散在坡道寬度內），人在坡道側面時先繞到坡道口
			if absf(p.z - rz) < lay.ramp_half - 0.15 and p.x < lay.wall_x1 + lay.ramp_run + 2.5:
				last_climb = 1
				return Vector3(lay.wall_x1 - 1.0, 0, rz + clampf(p.z - rz, -(lay.ramp_half - 0.45), lay.ramp_half - 0.45))
			var bottom := Vector3(lay.wall_x1 + lay.ramp_run + 1.2, 0, rz + clampf(p.z - rz, -(lay.ramp_half - 0.5), lay.ramp_half - 0.5))
			return ramp_detour(p, bottom, 0.5)
		Zone.WALL:
			if goal_zone == Zone.IN:
				var rk2 := nearest_ramp(p.z, goal.z)
				var rz2: float = lay.ramp_z[rk2]
				if p.x > lay.wall_x1 - 0.6 or absf(p.z - rz2) < lay.ramp_half - 0.4:
					last_climb = -1
					return Vector3(lay.wall_x1 + lay.ramp_run + 2.0, 0, rz2)
				return Vector3(lay.wall_x1 - 1.0, 0, rz2)
			# 要去城外或梯子上：走到梯頂（goal_zone 是 LADDER 時停在梯頂等）
			var lk := ladder_pref if ladder_pref >= 0 else _best_ladder(p.z, goal.z)
			var lz2: float = lay.ladder_z[lk]
			if p.x > lay.wall_x1 + 0.1:
				return Vector3(lay.wall_x1 - 1.0, 0, p.z)
			if goal_zone == Zone.LADDER:
				return Vector3(lay.walk_x0 + 0.4, 0, lz2)
			if absf(p.z - lz2) < LADDER_HALF - 0.2 and p.x < lay.walk_x0 + 1.2:
				last_climb = -1
				return Vector3(lay.ladder_foot_x() - 1.5, 0, lz2)
			return Vector3(lay.walk_x0 + 0.6, 0, lz2)
	return goal


## 牆頂上往返塔樓：要上塔先走到樓梯口、再往上爬（last_climb = 1，_resolve_wall 才放行）；要下塔（或去別的地方）先走到樓梯口外。
## goal_on_wall：目標也在牆頂（false = 要去城內、城外、梯子，先下塔）。都在塔樓同一側就直走。
func tower_route(p: Vector3, goal: Vector3, goal_on_wall: bool) -> Vector3:
	last_climb = 0
	var ph := on_tower(p)
	var gh := goal_on_wall and on_tower(goal)
	if ph and gh and signf(p.z - lay.gate_z) == signf(goal.z - lay.gate_z):
		return goal
	var fx := (lay.walk_x0 + lay.tower_x1) * 0.5
	if ph:
		if p.x < lay.walk_x0 + 0.4:
			return Vector3(fx, 0, lay.gate_z + signf(p.z - lay.gate_z) * (lay.bastion_z.y - 0.4))  # 塔頂外側那一半：先走到樓梯頂（不然卡在樓梯旁的牆角）
		return Vector3(fx, 0, lay.gate_z + signf(p.z - lay.gate_z) * (lay.stair_z1 + 1.0))       # 先下樓梯
	var s := signf(goal.z - lay.gate_z)
	var foot := Vector3(fx, 0, lay.gate_z + s * (lay.stair_z1 + 0.6))
	if absf(p.z - lay.gate_z) >= lay.stair_z1 - 0.2 and signf(p.z - lay.gate_z) == s and Vector2(p.x - foot.x, p.z - foot.z).length() < 1.2:
		last_climb = 1
		return Vector3(fx, 0, lay.gate_z + s * (lay.bastion_z.y - 0.6))
	return foot


## 地面上從 p 直走到 goal 會不會撞上坡道側面（坡道是城內地面上的實心障礙，一端靠著城牆，只能從外端繞）。
## 會的話回傳繞行點（坡道外端、自己那一側的轉角），不會就回傳 goal。r：自身半徑。
func ramp_detour(p: Vector3, goal: Vector3, r: float) -> Vector3:
	var end_x := lay.wall_x1 + lay.ramp_run
	for rz in lay.ramp_z:
		var half: float = lay.ramp_half + r + 0.25
		if not _segment_hits_box(p.x, p.z - rz, goal.x, goal.z - rz, lay.wall_x1, end_x + r + 0.25, half):
			continue
		var side_p := signf(p.z - rz) if absf(p.z - rz) > 0.01 else 1.0
		var side_g := signf(goal.z - rz) if absf(goal.z - rz) > 0.01 else side_p
		var side := side_p if p.x <= end_x + r + 0.25 else side_g
		var corner := Vector3(end_x + r + 0.9, 0, rz + side * (lay.ramp_half + r + 0.9))
		if Vector2(p.x - corner.x, p.z - corner.z).length() < 0.6:
			# 已經在轉角：往坡道口正前方走（繞過轉角）
			return Vector3(end_x + r + 0.9, 0, rz + clampf(goal.z - rz, -(lay.ramp_half + r + 0.9), lay.ramp_half + r + 0.9))
		return corner
	return goal


## 線段 (ax,az)-(bx,bz) 是否穿過矩形 x∈[x0,x1]、|z|<half（Liang–Barsky 裁切）
static func _segment_hits_box(ax: float, az: float, bx: float, bz: float, x0: float, x1: float, half: float) -> bool:
	var t0 := 0.0
	var t1 := 1.0
	var dx := bx - ax
	var dz := bz - az
	for k in 4:
		var pp: float
		var qq: float
		match k:
			0:
				pp = -dx; qq = ax - x0
			1:
				pp = dx; qq = x1 - ax
			2:
				pp = -dz; qq = az + half
			_:
				pp = dz; qq = half - az
		if absf(pp) < 1e-6:
			if qq < 0.0:
				return false
			continue
		var t := qq / pp
		if pp < 0.0:
			t0 = maxf(t0, t)
		else:
			t1 = minf(t1, t)
		if t0 > t1:
			return false
	return t1 - t0 > 1e-4


## 地面上從 p 直走到 goal 會不會撞到城牆（已經在門洞通道裡就不算）
func crosses_wall(p: Vector3, goal: Vector3) -> bool:
	var in_corridor := absf(p.z - lay.gate_z) < lay.gate_half - 0.4 and p.x > lay.bastion_x.x - 1.5 and p.x < lay.wall_x1 + 2.5
	if in_corridor:
		return false
	var lo := lay.wall_x0 - 0.3
	var hi := lay.wall_x1 + 0.3
	var goal_in_band := goal.x > lo and goal.x < hi
	var other_side := (p.x < lo and goal.x > hi) or (p.x > hi and goal.x < lo)
	return goal_in_band or other_side


func _best_ladder(z: float, goal_z: float) -> int:
	var best := 0
	var best_c := INF
	for k in lay.ladder_z.size():
		var c := absf(z - lay.ladder_z[k]) + absf(goal_z - lay.ladder_z[k])
		if c < best_c:
			best_c = c
			best = k
	return best


func _to_ladder_up(p: Vector3, goal: Vector3, ladder_pref: int) -> Vector3:
	var lk := ladder_pref if ladder_pref >= 0 else _best_ladder(p.z, goal.z)
	var lz: float = lay.ladder_z[lk]
	var foot_x := lay.ladder_foot_x()
	if not ladder_up[lk]:
		# 雲梯還沒架好：沒人扛就先去撿；有人扛（或已經在架）就到梯腳前面等
		var lp := ladder_pos[lk]
		if not ladder_carried[lk] and ladder_raise[lk] <= 0.0 and Vector2(p.x - lp.x, p.z - lp.z).length() > LADDER_CARRY_R - 0.5:
			return Vector3(lp.x, 0, lp.z)
		last_queue = true
		return Vector3(foot_x - 1.0, 0, lz + clampf(p.z - lz, -1.5, 1.5))
	# 正對梯腳時直接往上爬；否則先走到梯腳前方
	if absf(p.z - lz) < LADDER_HALF - 0.25 and p.x > foot_x - 1.6:
		last_climb = 1
		return Vector3(lay.walk_x0 + 0.9, 0, lz)
	last_queue = true
	return Vector3(foot_x - 1.0, 0, lz + clampf(p.z - lz, -0.3, 0.3))


func _through_gate(p: Vector3, dir: float) -> Vector3:
	# 先對準門洞，再直穿
	if absf(p.z - lay.gate_z) < lay.gate_half - 0.6 or (p.x > lay.wall_x0 - 0.5 and p.x < lay.wall_x1 + 0.5):
		return Vector3(p.x + dir * 6.0, 0, lay.gate_z + clampf(p.z - lay.gate_z, -1.2, 1.2))
	var front := lay.wall_x0 - 3.5 if dir > 0.0 else lay.wall_x1 + 3.0
	return Vector3(front, 0, lay.gate_z)


## 移動後修正：old → new（只看 x、z），回傳修正後的位置，新層放在 last_level。
## climb：+1 想往上（梯腳或坡道底），-1 想往下（梯頂）。
func resolve(level: int, old: Vector3, p: Vector3, r: float, climb: int) -> Vector3:
	last_level = level
	match level:
		0:
			return _resolve_ground(old, p, r, climb)
		1:
			return _resolve_wall(old, p, r, climb)
		2:
			return _resolve_ladder(p, climb)
	return p


func _resolve_ground(old: Vector3, p: Vector3, r: float, climb: int) -> Vector3:
	# 梯腳：往上爬
	if climb > 0 and p.x < lay.wall_x0 and p.x > lay.ladder_foot_x() - 0.3:
		var lk := nearest_ladder(p.z)
		if absf(p.z - lay.ladder_z[lk]) < LADDER_HALF:
			last_level = 2
			p.x = maxf(p.x, lay.ladder_foot_x() + 0.05)
			p.z = lay.ladder_z[lk]
			return p
	# 城牆本體（城門破了以後門洞可以通過）
	if p.x > lay.wall_x0 - r and p.x < lay.wall_x1 + r:
		if gate_broken and absf(p.z - lay.gate_z) < lay.gate_half - r:
			pass
		elif gate_broken and absf(p.z - lay.gate_z) < lay.gate_half and p.x > lay.wall_x0 and p.x < lay.wall_x1:
			p.z = lay.gate_z + signf(p.z - lay.gate_z) * (lay.gate_half - r)
		else:
			p.x = lay.wall_x0 - r if old.x < lay.mid_x() else lay.wall_x1 + r
	# 城門兩側塔樓
	for s in [-1.0, 1.0]:
		var zc: float = lay.gate_z + s * (lay.bastion_z.x + lay.bastion_z.y) * 0.5
		var hz := (lay.bastion_z.y - lay.bastion_z.x) * 0.5 + r
		if p.x > lay.bastion_x.x - r and p.x < lay.bastion_x.y and absf(p.z - zc) < hz:
			var dx := p.x - (lay.bastion_x.x - r)
			var dz := hz - absf(p.z - zc)
			if dx < dz:
				p.x = lay.bastion_x.x - r
			else:
				p.z = zc + signf(p.z - zc) * hz
	# 坡道：從低的那端走上去；其他方向當成牆擋住
	for rz in lay.ramp_z:
		if p.x > lay.wall_x1 and p.x < lay.wall_x1 + lay.ramp_run + r and absf(p.z - rz) < lay.ramp_half + r:
			if climb > 0 and p.x > lay.wall_x1 + lay.ramp_run - 2.5 and absf(p.z - rz) < lay.ramp_half:
				last_level = 1
				return p
			var ex := lay.wall_x1 + lay.ramp_run + r - p.x
			var ez := lay.ramp_half + r - absf(p.z - rz)
			if ex < ez:
				p.x = lay.wall_x1 + lay.ramp_run + r
			else:
				p.z = rz + signf(p.z - rz if absf(p.z - rz) > 0.001 else 1.0) * (lay.ramp_half + r)
	# 攻城槌（實心障礙；城門破了以後不再擋路，免得堵住門口）
	if not gate_broken:
		var rx := p.x - ram_pos.x
		var hx := RAM_LEN * 0.5 + r
		var hz2 := RAM_HALF_W + r
		if absf(rx) < hx and absf(p.z - ram_pos.z) < hz2:
			var ex2 := hx - absf(rx)
			var ez2 := hz2 - absf(p.z - ram_pos.z)
			if ex2 < ez2:
				p.x = ram_pos.x + signf(rx) * hx
			else:
				p.z = ram_pos.z + signf(p.z - ram_pos.z if absf(p.z - ram_pos.z) > 0.001 else 1.0) * hz2
	return p


func _resolve_wall(old: Vector3, p: Vector3, r: float, climb: int) -> Vector3:
	# 塔樓（塔頂＋樓梯）：只能從樓梯口進出（2026-12-16）
	if on_tower(old):
		var s := signf(old.z - lay.gate_z)
		var az := absf(p.z - lay.gate_z)
		var a := Vector3(clampf(p.x, lay.tower_x0, lay.tower_x1 - r), p.y, lay.gate_z + s * clampf(az, lay.bastion_z.x + r, lay.bastion_z.y))
		var b := Vector3(clampf(p.x, lay.walk_x0 + r, lay.tower_x1 - r), p.y, lay.gate_z + s * maxf(az, lay.bastion_z.y))
		var q := a if Vector2(a.x - p.x, a.z - p.z).length_squared() <= Vector2(b.x - p.x, b.z - p.z).length_squared() else b
		if absf(q.z - lay.gate_z) <= lay.stair_z1:
			return q
		p = q                       # 從樓梯口走下來，回到一般牆頂
	elif on_tower(p):
		var entering := climb > 0 and absf(old.z - lay.gate_z) >= lay.stair_z1 - 0.3 and p.x >= lay.walk_x0 and p.x <= lay.tower_x1
		if entering:
			return p
		# 塔樓是障礙：推回城內那側（x）、城門那側（|z| < lay.bastion_z.x），或樓梯口外
		var s2 := signf(p.z - lay.gate_z)
		var best := Vector3(lay.tower_x1 + r, p.y, p.z)
		var bd := absf(best.x - p.x)
		if absf(p.z - lay.gate_z) < lay.bastion_z.y + 0.001:
			var d1 := absf(p.z - lay.gate_z) - (lay.bastion_z.x - r)
			if d1 < bd:
				bd = d1
				best = Vector3(p.x, p.y, lay.gate_z + s2 * (lay.bastion_z.x - r))
		var d2 := lay.stair_z1 + r - absf(p.z - lay.gate_z)
		if d2 < bd:
			best = Vector3(p.x, p.y, lay.gate_z + s2 * (lay.stair_z1 + r))
		p = best
	# 坡道上
	if p.x > lay.wall_x1 - 0.05:
		var on_ramp := -1
		for k in lay.ramp_z.size():
			if absf(p.z - lay.ramp_z[k]) < lay.ramp_half:
				on_ramp = k
		if on_ramp >= 0:
			var rz: float = lay.ramp_z[on_ramp]
			p.z = clampf(p.z, rz - lay.ramp_half + r, rz + lay.ramp_half - r)
			# 走下坡道：要走出「上坡道的觸發範圍」（坡道外端 + 半徑）才算回到地面。
			# 以前門檻在坡道外端內側 0.1 m，比上坡的觸發點（外端 + 半徑）還裡面：
			# 剛踏上坡道的人下一步就被判定成走下來、彈回地面，只有被人群用力推一把的人才上得去
			if p.x >= lay.wall_x1 + lay.ramp_run + r + 0.02:
				last_level = 0
				p.x = lay.wall_x1 + lay.ramp_run + r + 0.08
			return p
		p.x = lay.wall_x1 - 0.05
	# 梯頂往下
	if p.x < lay.walk_x0 + r:
		var lk := nearest_ladder(p.z)
		if climb < 0 and absf(p.z - lay.ladder_z[lk]) < LADDER_HALF:
			last_level = 2
			p.z = lay.ladder_z[lk]
			p.x = minf(p.x, lay.wall_x0 - 0.05)
			return p
		p.x = lay.walk_x0 + r
	return p


func _resolve_ladder(p: Vector3, climb: int) -> Vector3:
	var lk := nearest_ladder(p.z)
	p.z = lay.ladder_z[lk]
	var foot := lay.ladder_foot_x()
	if p.x >= lay.walk_x0 - 0.1:
		last_level = 1
		p.x = maxf(p.x, lay.walk_x0 + 0.4)
		return p
	if p.x <= foot:
		if climb < 0 or p.x < foot - 0.2:
			last_level = 0
			p.x = foot - 0.4
		else:
			p.x = foot
	return p


## 牆頂弓兵探出城垛（箭從 lay.wall_x0 − 0.2 出發）往城外地面射，水平路線會不會穿過城門兩側的塔樓（BASTION）。
## 塔樓比牆頂高（lay.wall_h + 2.6），站在塔樓後面的弓兵射不到城門口（例如推攻城槌的人），箭全插在塔樓上。
## 2026-12-16：以前守方弓兵還是把城門口的人當目標，箭幾乎全部插在塔樓上（量測 B 攻 D 66 支 0 中）。
func bastion_shadow(from_z: float, to: Vector3) -> bool:
	var x0 := lay.wall_x0 - 0.2
	var dx := to.x - x0
	var dz := to.z - from_z
	for sgn in [-1.0, 1.0]:
		var zlo: float = lay.gate_z + (lay.bastion_z.x if sgn > 0.0 else -lay.bastion_z.y)
		var zhi: float = lay.gate_z + (lay.bastion_z.y if sgn > 0.0 else -lay.bastion_z.x)
		# 線段 (x0, from_z) → (to.x, to.z) 與矩形 [lay.bastion_x.x, lay.bastion_x.y] × [zlo, zhi] 求交（Liang–Barsky）
		var t0 := 0.0
		var t1 := 1.0
		var ok := true
		for e in [[-dx, x0 - lay.bastion_x.x], [dx, lay.bastion_x.y - x0], [-dz, from_z - zlo], [dz, zhi - from_z]]:
			var pp: float = e[0]
			var qq: float = e[1]
			if absf(pp) < 1e-9:
				if qq < 0.0:
					ok = false
					break
			else:
				var r := qq / pp
				if pp < 0.0:
					t0 = maxf(t0, r)
				else:
					t1 = minf(t1, r)
				if t0 > t1:
					ok = false
					break
		if ok:
			return true
	return false


## 箭是否撞到城牆、女兒牆、塔樓、城門
## vx：箭的水平速度 x 分量。從牆頂往外射（vx < 0）的箭不會被自己的女兒牆擋住（守軍是探出城垛射的）
func blocks_arrow(p: Vector3, vx := 1.0) -> bool:
	var y := p.y - base_y
	if p.x > lay.wall_x0 and p.x < lay.wall_x1 and y < lay.wall_h:
		if absf(p.z - lay.gate_z) < lay.gate_half and y < lay.gate_tunnel_h and (gate_broken or p.x > lay.wall_x0 + 0.5):
			return false
		return true
	if vx > 0.0 and p.x > lay.wall_x0 and p.x < lay.walk_x0 - 0.1 and y < lay.wall_h + PARAPET_H:
		# 城垛：每 2 公尺有 0.8 公尺的缺口；梯頂整段缺口
		var lk := nearest_ladder(p.z)
		if absf(p.z - lay.ladder_z[lk]) < LADDER_HALF + 0.1:
			return false    # 梯口（2026-12-22 加的矮牆只擋近戰，不擋箭：試過連箭一起擋，B 攻 D 城門 7/10 → 10/10 被破，先一次只改一項）
		return y < lay.wall_h + 0.55 or fposmod(p.z, 2.0) > 0.8
	if p.x > lay.bastion_x.x and p.x < lay.tower_x1 and absf(p.z - lay.gate_z) > lay.bastion_z.x and absf(p.z - lay.gate_z) < lay.bastion_z.y and y < lay.wall_h + lay.tower_h:
		return true
	return false


## 攻城槌頂棚擋箭：p0 → p1 是箭這一步飛的路徑（C++ DecideRun::ram_roof_blocks 同一套）。
## 由上往下穿過屋頂面 → 擋下；飛進車身（車架以上、屋頂以下、車身寬度內）→ 擋下。
## 從側面低角度飛進屋簷底下的箭不擋（推槌兵站在那裡，照樣射得到）
func ram_roof_blocks(p0: Vector3, p1: Vector3) -> bool:
	var e := GameConfig.ram_roof
	if e <= 0.0:
		return false
	var dx := absf(p1.x - ram_pos.x)
	if dx > RAM_LEN * 0.5 + 0.15:
		return false
	var dz1 := absf(p1.z - ram_pos.z)
	if dz1 > maxf(e, RAM_HALF_W):
		return false
	var slope := (RAM_ROOF_RIDGE - RAM_ROOF_EAVE_Y) / e
	var y1 := p1.y - ram_pos.y
	if dz1 < RAM_HALF_W and dx < RAM_LEN * 0.5 and y1 > 0.35 and y1 < RAM_ROOF_RIDGE - dz1 * slope:
		return true
	if dz1 > e:
		return false
	var y0 := p0.y - ram_pos.y
	var dz0 := absf(p0.z - ram_pos.z)
	return y1 <= RAM_ROOF_RIDGE - dz1 * slope and y0 > RAM_ROOF_RIDGE - dz0 * slope


## 近戰出手被城垛擋住（C++ DecideRun::strike_blocked 同一套）：a 出手的人、b 目標（腳底位置）。
## 胸口到胸口的直線在女兒牆厚度（x 在 lay.wall_x0～lay.walk_x0−0.1）裡取 5 點，碰到牆身、女兒牆下半段、城垛或梯口矮牆就擋住
func strike_blocked(a: Vector3, b: Vector3) -> bool:
	if not GameConfig.crenel_block:
		return false
	var x0 := lay.wall_x0
	var x1 := lay.walk_x0 - 0.1
	if (a.x < x0 and b.x < x0) or (a.x > x1 and b.x > x1):
		return false
	var dx := b.x - a.x
	if absf(dx) < 0.001:
		return false
	var t0 := clampf((x0 - a.x) / dx, 0.0, 1.0)
	var t1 := clampf((x1 - a.x) / dx, 0.0, 1.0)
	if t0 > t1:
		var tt := t0
		t0 = t1
		t1 = tt
	for k in 5:
		var t := lerpf(t0, t1, (float(k) + 0.5) / 5.0)
		var p := a.lerp(b, t)
		var y := p.y + STRIKE_H - base_y - lay.wall_h
		if y < 0.0:
			return true
		var lk := nearest_ladder(p.z)
		if absf(p.z - lay.ladder_z[lk]) < LADDER_HALF + 0.1:
			if y < LADDER_SILL_H:
				return true
			continue
		if y < 0.55 or (y < PARAPET_H and fposmod(p.z, 2.0) > 0.8):
			return true
	return false


## 攻城槌每步更新（由 BattleManager 呼叫，crew = 槌旁活著的推槌兵人數）。回傳 true = 這一步撞了城門。
func step_ram(delta: float, crew: int, advancing: bool) -> bool:
	ram_crew = crew
	ram_swing = maxf(ram_swing - delta * 2.2, 0.0)
	if gate_broken:
		return false
	var hit := false
	if not ram_at_gate:
		if advancing and crew >= 2:
			ram_pos.x = minf(ram_pos.x + RAM_SPEED * minf(1.0, float(crew) / RAM_CREW_FULL) * delta, ram_stop_x())
			ram_pos.y = terrain.get_height(ram_pos.x, ram_pos.z)
		ram_at_gate = ram_pos.x >= ram_stop_x() - 0.01
	elif crew >= 2:
		ram_hit_t -= delta * minf(1.0, float(crew) / RAM_CREW_FULL)
		if ram_hit_t <= 0.0:
			ram_hit_t = RAM_HIT_INTERVAL
			ram_swing = 1.0
			gate_hp -= RAM_HIT_DMG
			hit = true
			if gate_hp <= 0.0:
				break_gate()
	return hit


func break_gate() -> void:
	gate_hp = 0.0
	gate_broken = true
	(_gate_body.get_child(0) as CollisionShape3D).set_deferred("disabled", true)
	_gate_mesh.visible = false
	_gate_broken_mesh.visible = true
	# 城門破了以後攻城槌不再擋路（和士兵的規則一樣），免得堵住門口
	if _ram_body:
		(_ram_body.get_child(0) as CollisionShape3D).set_deferred("disabled", true)


## 攻城槌旁第 k 個推槌兵的位置（兩側各一排）
func ram_slot(k: int) -> Vector3:
	var side := -1.0 if k % 2 == 0 else 1.0
	var along := float(k / 2)
	# 離車身 0.8 公尺：士兵畫面是朝向鏡頭的平板，靠太近會插進車頂和輪子裡（看起來像擠進槌車、站在車頂上）
	return Vector3(ram_pos.x + RAM_LEN * 0.5 - 0.6 - along * 0.85, 0, ram_pos.z + side * (RAM_HALF_W + 0.8))


func gate_point() -> Vector3:
	return Vector3(lay.wall_x0, base_y, lay.gate_z)


func _process(_delta: float) -> void:
	if _ram_node:
		_ram_node.position = ram_pos
		_ram_log.position.x = -0.8 * sin(ram_swing * PI)


func _physics_process(_delta: float) -> void:
	# 碰撞跟著攻城槌移動（物理步裡更新，玩家與馬的碰撞才會即時）
	if _ram_node:
		_ram_node.position = ram_pos


# ---------------------------------------------------------------------------
# 幾何（碰撞＋畫面）
# ---------------------------------------------------------------------------
func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	return m


## 方塊：lo / hi 是世界座標的兩個角；collide = 是否加碰撞
func _box(lo: Vector3, hi: Vector3, mat: Material, collide := true, parent: Node = self) -> Node3D:
	var size := hi - lo
	var center := (lo + hi) * 0.5
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	if not collide:
		mi.position = center
		parent.add_child(mi)
		return mi
	var body := StaticBody3D.new()
	body.position = center
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	body.add_child(cs)
	body.add_child(mi)
	parent.add_child(body)
	return body


## 斜放的板子：從 a 到 b（a、b 是板子上表面中線的兩端），寬 w、厚 t，沿 z 方向展開
func _slab(a: Vector3, b: Vector3, w: float, t: float, mat: Material, collide := true) -> Node3D:
	var d := b - a
	var length := d.length()
	var ang := atan2(d.y, d.x)
	var body: Node3D = StaticBody3D.new() if collide else Node3D.new()
	var up := Vector3(-sin(ang), cos(ang), 0)
	body.position = (a + b) * 0.5 - up * t * 0.5
	body.rotation.z = ang
	var mesh := BoxMesh.new()
	mesh.size = Vector3(length, t, w)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	body.add_child(mi)
	if collide:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = mesh.size
		cs.shape = sh
		body.add_child(cs)
	add_child(body)
	return body


## 沿 z 方向的斜板（_slab 的 z 版本）：a、b 是上表面中線兩端（x 相同），寬 w（x 方向）、厚 t
func _slab_z(a: Vector3, b: Vector3, w: float, t: float, mat: Material, collide := true) -> Node3D:
	var d := b - a
	var length := Vector2(d.z, d.y).length()
	var ang := atan2(d.y, d.z)
	var body: Node3D = StaticBody3D.new() if collide else Node3D.new()
	var up := Vector3(0, cos(ang), -sin(ang))
	body.position = (a + b) * 0.5 - up * t * 0.5
	body.rotation.x = -ang
	var mesh := BoxMesh.new()
	mesh.size = Vector3(w, t, length)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	body.add_child(mi)
	if collide:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = mesh.size
		cs.shape = sh
		body.add_child(cs)
	add_child(body)
	return body


func _build_walls() -> void:
	var b := base_y
	var top := b + lay.wall_h
	var zmin := lay.wall_ends.x
	var zmax := lay.wall_ends.y
	var gz := lay.gate_z
	# 牆身：門洞兩側
	for seg in [Vector2(zmin, gz - lay.gate_half), Vector2(gz + lay.gate_half, zmax)]:
		_box(Vector3(lay.wall_x0, b - 3.0, seg.x), Vector3(lay.wall_x1, top, seg.y), _stone)
	# 門洞上方
	_box(Vector3(lay.wall_x0, b + lay.gate_tunnel_h, gz - lay.gate_half), Vector3(lay.wall_x1, top, gz + lay.gate_half), _stone)
	# 牆頂走道顏色（薄片，只畫面）
	_box(Vector3(lay.wall_x0 + 0.02, top, zmin), Vector3(lay.wall_x1 - 0.02, top + 0.04, zmax), _stone_dark, false)
	# 女兒牆（梯頂留缺口）＋城垛
	var cuts: Array[float] = []
	for lz in lay.ladder_z:
		cuts.append(lz)
	cuts.sort()
	var z0 := zmin
	var edges: Array[Vector2] = []
	for lz in cuts:
		edges.append(Vector2(z0, lz - LADDER_HALF - 0.1))
		z0 = lz + LADDER_HALF + 0.1
	edges.append(Vector2(z0, zmax))
	if GameConfig.crenel_block:
		# 梯口的矮牆（2026-12-22）：只有畫面，沒有碰撞（玩家照樣爬得上來；士兵的移動不看碰撞）
		for lz in cuts:
			_box(Vector3(lay.wall_x0, top, lz - LADDER_HALF - 0.1), Vector3(lay.walk_x0 - 0.1, top + LADDER_SILL_H, lz + LADDER_HALF + 0.1), _stone, false)
	for e in edges:
		_box(Vector3(lay.wall_x0, top, e.x), Vector3(lay.walk_x0 - 0.1, top + 0.55, e.y), _stone)
		var z := ceilf(e.x / 2.0) * 2.0 + 0.8
		while z + 1.2 <= e.y:
			_box(Vector3(lay.wall_x0, top + 0.55, z), Vector3(lay.walk_x0 - 0.1, top + PARAPET_H, z + 1.2), _stone, false)
			z += 2.0
	# 城門兩側外凸塔樓
	for s in [-1.0, 1.0]:
		var zl: float = gz + (lay.bastion_z.x if s > 0 else -lay.bastion_z.y)
		var zh: float = gz + (lay.bastion_z.y if s > 0 else -lay.bastion_z.x)
		# 塔身一路蓋到牆頂走道中間（lay.tower_x1），塔頂可以站人（2026-12-16）
		_box(Vector3(lay.bastion_x.x, b - 2.0, zl), Vector3(lay.tower_x1, top + lay.tower_h, zh), _stone)
		_box(Vector3(lay.tower_x0, top + lay.tower_h, zl), Vector3(lay.tower_x1 - 0.02, top + lay.tower_h + 0.04, zh), _stone_dark, false)
		var zz := zl + 0.1
		while zz + 0.8 <= zh:
			_box(Vector3(lay.bastion_x.x, top + lay.tower_h, zz), Vector3(lay.bastion_x.x + 0.5, top + lay.tower_h + 0.7, zz + 0.8), _stone, false)
			zz += 1.4
		# 靠城門那一側的城垛（只畫面）
		var side_z: float = gz + s * lay.bastion_z.x
		var xx := lay.bastion_x.x + 0.7
		while xx + 0.8 <= lay.tower_x1:
			_box(Vector3(xx, top + lay.tower_h, minf(side_z, side_z + s * 0.3)), Vector3(xx + 0.8, top + lay.tower_h + 0.7, maxf(side_z, side_z + s * 0.3)), _stone, false)
			xx += 1.4
		# 樓梯：牆頂走道外側（x ∈ [lay.walk_x0, lay.tower_x1]），從離城門中線 stair_z1 處爬到塔頂。碰撞用一塊斜板（玩家走），畫面是一階一階的石塊
		var foot := Vector3((lay.walk_x0 + lay.tower_x1) * 0.5, top, gz + s * lay.stair_z1)
		var head := Vector3((lay.walk_x0 + lay.tower_x1) * 0.5, top + lay.tower_h, gz + s * lay.bastion_z.y)
		var slab := _slab_z(foot, head, lay.tower_x1 - lay.walk_x0, 0.12, _stone_dark)
		(slab.get_child(0) as MeshInstance3D).visible = false
		var n := 7
		for k in n:
			var z_a := lay.stair_z1 - lay.stair_run * float(k) / n
			var z_b := lay.stair_z1 - lay.stair_run * float(k + 1) / n
			var h := lay.tower_h * float(k + 1) / n
			_box(Vector3(lay.walk_x0, top, gz + minf(s * z_a, s * z_b)), Vector3(lay.tower_x1, top + h, gz + maxf(s * z_a, s * z_b)), _stone_dark if k % 2 == 0 else _stone, false)
	# 南北兩端的角樓（純佈景）
	for zc in lay.end_towers:
		_box(Vector3(lay.wall_x0 - 1.5, b - 2.0, zc - 3.0), Vector3(lay.wall_x0, top + 2.4, zc + 3.0), _stone)


func _build_gate() -> void:
	var b := base_y
	_gate_body = StaticBody3D.new()
	_gate_body.name = "Gate"
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.5, lay.gate_tunnel_h + 2.0, lay.gate_half * 2.0)
	cs.shape = sh
	_gate_body.add_child(cs)
	_gate_body.position = Vector3(lay.wall_x0 + 0.25, b + lay.gate_tunnel_h * 0.5 - 1.0, lay.gate_z)
	add_child(_gate_body)
	_gate_mesh = Node3D.new()
	_gate_body.add_child(_gate_mesh)
	# 木門板＋鐵條
	var plank_n := 5
	for k in plank_n:
		var zl := -lay.gate_half + k * (lay.gate_half * 2.0 / plank_n)
		var mi := _box(Vector3(-0.22, -lay.gate_tunnel_h * 0.5 + 1.0, zl + 0.03), Vector3(0.22, lay.gate_tunnel_h * 0.5 + 1.0, zl + lay.gate_half * 2.0 / plank_n - 0.03), _wood if k % 2 == 0 else _wood_dark, false, _gate_mesh)
		mi.name = "Plank%d" % k
	for y in [0.0, 2.4]:
		_box(Vector3(-0.3, y - 0.12, -lay.gate_half), Vector3(-0.2, y + 0.12, lay.gate_half), _mat(Color(0.25, 0.25, 0.27)), false, _gate_mesh)
	# 破門後：倒在地上的門板碎片
	_gate_broken_mesh = Node3D.new()
	_gate_broken_mesh.visible = false
	add_child(_gate_broken_mesh)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 6:
		var mi2 := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(rng.randf_range(1.2, 2.6), 0.18, rng.randf_range(0.5, 0.9))
		mi2.mesh = bm
		mi2.material_override = _wood if k % 2 == 0 else _wood_dark
		mi2.position = Vector3(lay.wall_x0 + rng.randf_range(0.3, 3.2), b + 0.12, lay.gate_z + rng.randf_range(-2.0, 2.0))
		mi2.rotation = Vector3(rng.randf_range(-0.15, 0.15), rng.randf() * TAU, rng.randf_range(-0.15, 0.15))
		_gate_broken_mesh.add_child(mi2)


func _build_ladders() -> void:
	var top := base_y + lay.wall_h
	_ladder_nodes.clear()
	_ladder_shapes.clear()
	for lz in lay.ladder_z:
		var foot_x := lay.ladder_foot_x()
		var a := Vector3(foot_x, terrain.get_height(foot_x, lz), lz)
		var b := Vector3(lay.wall_x0, top + 0.05, lz)
		# 每道梯子放在一個以梯腳為原點的節點底下（扛梯、架設時整個轉動）
		var lad := Node3D.new()
		lad.position = a
		add_child(lad)
		var parts: Array[Node3D] = []
		# 碰撞：一塊斜板（玩家走上去，見 Battlefield 對玩家坡度上限的設定）
		var slab := _slab(a, b, LADDER_HALF * 2.0, 0.12, _wood, true)
		(slab.get_child(0) as MeshInstance3D).visible = false
		parts.append(slab)
		_ladder_shapes.append(slab.get_child(1) as CollisionShape3D)
		# 畫面：兩根側桿＋橫檔
		var d := b - a
		_ladder_len = d.length() + 0.4
		_ladder_ang = atan2(d.y, d.x)
		var n := int(d.length() / 0.45)
		for s in [-1.0, 1.0]:
			parts.append(_slab(a + Vector3(0, 0, s * (LADDER_HALF - 0.08)), b + Vector3(0, 0.6, s * (LADDER_HALF - 0.08)) + d.normalized() * 0.4, 0.14, 0.14, _wood_dark, false))
		for k in range(1, n):
			var p := a + d * (float(k) / n)
			var mi := MeshInstance3D.new()
			var cm := BoxMesh.new()
			cm.size = Vector3(0.08, 0.08, LADDER_HALF * 2.0 - 0.1)
			mi.mesh = cm
			mi.material_override = _wood
			mi.position = p + Vector3(0, 0.03, 0)
			add_child(mi)
			parts.append(mi)
		for part in parts:
			remove_child(part)
			lad.add_child(part)
			part.position -= a
		_ladder_nodes.append(lad)


func _build_ramps() -> void:
	var top := base_y + lay.wall_h
	for rz in lay.ramp_z:
		var a := Vector3(lay.wall_x1 - 0.05, top, rz)
		var bx := lay.wall_x1 + lay.ramp_run
		var b := Vector3(bx, terrain.get_height(bx, rz), rz)
		_slab(a, b, lay.ramp_half * 2.0, 0.5, _stone_dark, true)
		# 底下的支撐牆（畫面）
		_box(Vector3(lay.wall_x1, base_y - 1.0, rz - lay.ramp_half + 0.2), Vector3(lay.wall_x1 + lay.ramp_run * 0.45, top - 3.4, rz + lay.ramp_half - 0.2), _stone, false)


func _build_keep() -> void:
	if not lay.keep:
		return
	# 城內主堡（佈景＋障礙），讓城內看起來不是空地
	var b := terrain.get_height(54.0, 0.0)
	_box(Vector3(48.0, b - 2.0, -9.0), Vector3(60.0, b + 13.0, 9.0), _stone)
	for zc in [-9.0, 9.0]:
		_box(Vector3(46.5, b - 2.0, zc - 2.5), Vector3(51.5, b + 16.0, zc + 2.5), _stone_dark)
	for zc in [-6.0, 0.0, 6.0]:
		terrain.obstacles.append(Vector3(54.0, zc, 6.8))
	terrain.call("_build_obstacle_grid")


func _build_ram() -> void:
	_ram_node = Node3D.new()
	_ram_node.name = "Ram"
	add_child(_ram_node)
	# 車架＋屋頂＋輪子＋撞木（全部佔位方塊）
	var frame := _box(Vector3(-RAM_LEN * 0.5, 0.35, -RAM_HALF_W), Vector3(RAM_LEN * 0.5, 0.55, RAM_HALF_W), _wood_dark, false, _ram_node)
	frame.name = "Frame"
	for s in [-1.0, 1.0]:
		for xx in [-RAM_LEN * 0.5 + 0.2, RAM_LEN * 0.5 - 0.35]:
			_box(Vector3(xx, 0.55, s * RAM_HALF_W - 0.08), Vector3(xx + 0.15, 2.2, s * RAM_HALF_W + 0.08), _wood_dark, false, _ram_node)
		# 屋頂（2026-12-22 改成人字形：以前兩片往中間斜下，是倒 V）。屋簷半寬跟擋箭判定一樣
		var e := GameConfig.ram_roof if GameConfig.ram_roof > 0.0 else RAM_ROOF_EAVE
		var drop := RAM_ROOF_RIDGE - RAM_ROOF_EAVE_Y
		var roof := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(RAM_LEN + 0.3, 0.12, sqrt(e * e + drop * drop))
		roof.mesh = rm
		roof.material_override = _mat(Color(0.42, 0.32, 0.22))
		roof.position = Vector3(0, RAM_ROOF_EAVE_Y + drop * 0.5, s * e * 0.5)
		roof.rotation.x = s * atan2(drop, e)
		_ram_node.add_child(roof)
		for xx in [-RAM_LEN * 0.32, RAM_LEN * 0.32]:
			var wheel := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.42
			cyl.bottom_radius = 0.42
			cyl.height = 0.16
			wheel.mesh = cyl
			wheel.material_override = _wood_dark
			wheel.rotation.x = PI * 0.5
			wheel.position = Vector3(xx, 0.42, s * (RAM_HALF_W + 0.1))
			_ram_node.add_child(wheel)
	# 碰撞：整台車一個方塊（車身寬、到屋頂高度）。以前只有畫面，玩家和馬可以直接穿過去
	_ram_body = AnimatableBody3D.new()
	_ram_body.name = "RamBody"
	_ram_body.sync_to_physics = false     # 位置由 _physics_process 直接設定（sync 開著時剛建立的位置會錯開）
	var rcs := CollisionShape3D.new()
	var rbox := BoxShape3D.new()
	rbox.size = Vector3(RAM_LEN, 2.4, RAM_HALF_W * 2.0)
	rcs.shape = rbox
	rcs.position = Vector3(0, 1.3, 0)
	_ram_body.add_child(rcs)
	_ram_node.add_child(_ram_body)
	_ram_log = Node3D.new()
	_ram_node.add_child(_ram_log)
	var log_mi := MeshInstance3D.new()
	var lm := CylinderMesh.new()
	lm.top_radius = 0.28
	lm.bottom_radius = 0.28
	lm.height = RAM_LEN + 0.4
	log_mi.mesh = lm
	log_mi.material_override = _wood
	log_mi.rotation.z = PI * 0.5
	log_mi.position = Vector3(0.2, 1.45, 0)
	_ram_log.add_child(log_mi)
	var head := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.top_radius = 0.34
	hm.bottom_radius = 0.34
	hm.height = 0.5
	head.mesh = hm
	head.material_override = _mat(Color(0.3, 0.3, 0.32))
	head.rotation.z = PI * 0.5
	head.position = Vector3(RAM_LEN * 0.5 + 0.35, 1.45, 0)
	_ram_log.add_child(head)
