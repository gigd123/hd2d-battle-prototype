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
const RAM_CREW_FULL := 6       # 這麼多人推就是全速
const RAM_HIT_DMG := 100.0
const HEAVY_RAM_DMG := 400.0   # 強化攻城槌（2026-12-29）：撞一下抵四下，其他一樣
## 攻城槌頂棚（2026-12-22）：人字形屋頂，屋脊在車身中線、往兩側斜下到屋簷。箭飛的路徑由上往下穿過屋頂就插在上面（C++ 同一套）。
## 屋簷半寬由 GameConfig.ram_roof 決定（離中線幾公尺；推槌兵站在離中線 RAM_HALF_W + 0.8 = 1.6 公尺）
const RAM_ROOF_RIDGE := 2.9    # 屋脊高度（離地）
const RAM_ROOF_EAVE_Y := 2.1   # 屋簷高度（離地，比士兵 1.8 公尺高）
const RAM_ROOF_EAVE := 0.93    # 原本屋頂畫面的屋簷半寬
## 城垛擋近戰（2026-12-22 Leo 守城提案第三步）：梯口保留女兒牆下半段的矮牆（LADDER_SILL_H，跟其他地方的女兒牆下半段一樣高），
## 近戰出手從胸口（離地 STRIKE_H）到目標胸口的直線穿過女兒牆實心的部分就打不到（C++ 同一套）。GameConfig.crenel_block 關掉 = 舊版
const LADDER_SILL_H := 0.55
const STRIKE_H := 1.2

## 攻城塔（2026-12-25）：佔用一道雲梯的位置（SiegeLayout.engines 的 {"type": "belfry", "ladder": 第幾道}）。塔身是實心障礙，沿那道梯子的 z 直直往城牆推；
## 塔後面 BELFRY_CREW_R 內的攻方步兵算推塔的人，BELFRY_CREW_FULL 人是全速。靠上城牆後放下吊橋（BELFRY_BRIDGE_T 秒）就能上去：
## 走法跟雲梯同一套（所在層 2），差別是塔身擋箭、裡面的人不停下來打（一路衝上牆頂）、吊橋蓋過女兒牆、
## 梯頂有敵人照樣擠得上去、上得比雲梯快（C++ 同一套）
const BELFRY_HALF_W := 1.5
const BELFRY_GAP := 0.1            # 塔身前後各縮多少（長度 = 雲梯水平長度 − 兩倍）
const BELFRY_TOP := 2.4            # 塔頂比牆頂高多少
const BELFRY_SPEED := 0.8
const BELFRY_CREW_R := 4.0
const BELFRY_CREW_FULL := 8
const BELFRY_BRIDGE_T := 3.0
const BELFRY_FAST := 1.75           # 強化攻城塔：推進、放吊橋快幾倍（2026-12-29）
const BELFRY_CLIMB := 2.0          # 塔裡是樓梯，上得比雲梯快（水平 m/s）、可以跟得更近（公尺）
const BELFRY_MEN_GAP := 0.6
const BELFRY_FAST_CLIMB := 3.0     # 強化攻城塔的樓梯寬：上得更快、跟得更近
const BELFRY_FAST_GAP := 0.45
## 護城河（2026-12-25，簡化版；SiegeLayout.moat 有填才有）：城牆前一條南北向的水，地面的人過不去，只有兩種地方能過：
## 城門前的橋（一直都在），以及每道雲梯正前方要先填平的一段。MOAT_CREW_R 內有攻方步兵就會慢慢填滿（MOAT_CREW_FULL 人是全速，
## MOAT_FILL_T 秒），填好以後誰都能走。其他人走到河邊會沿著河岸繞到最近能過的地方（C++ 同一套）
const MOAT_FILL_HALF := 2.2        # 填平的那一段半寬
const MOAT_BRIDGE_MARGIN := 0.4    # 橋比城門洞每邊寬多少
const MOAT_FILL_T := 14.0
const MOAT_CREW_R := 5.5
const MOAT_CREW_FULL := 8
const MOAT_WAIT := 2.2             # 等填平的人站在離河岸多遠
const MOAT_LOOK := 2.0             # 離河岸這麼近、還要往河裡走的人改沿河岸走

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
var belfry: Array[bool] = []           # 這一道是不是攻城塔。攻城塔的 ladder_pos 是塔身中心
var moat_x := Vector2.ZERO             # 護城河的 x 範圍（兩個相等 = 沒有護城河）
var moat_fill: Array[float] = []       # 每道雲梯前面填了多少 0～1
var _moat_fill_nodes: Array[Node3D] = []
var _moat_blocks: Array[CollisionShape3D] = []
var catapults: Array[SiegeCatapult] = []
var belfry_fast: Array[bool] = []      # 這一座是不是強化攻城塔
var belfry_climb := BELFRY_CLIMB       # 有強化攻城塔的這一場，塔裡都用強化的數值（不會跟普通塔混用）
var belfry_men_gap := BELFRY_MEN_GAP
var ram_dmg := RAM_HIT_DMG             # 攻城槌一下撞多少；強化攻城槌 HEAVY_RAM_DMG
var rocks: SiegeRocks                  # 城門上方的落石
var _belfry_bridge := {}               # 第幾道 → 吊橋（繞著牆頂高度轉）
var _belfry_shell := {}                # 第幾道 → 塔身外殼（玩家走進塔裡時藏起來）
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
	belfry.resize(n)
	belfry_fast.resize(n)
	moat_fill.resize(n)
	moat_x = lay.moat.get("x", Vector2.ZERO)
	for k in n:
		belfry[k] = lay.belfry_slots().has(k)
		belfry_fast[k] = lay.engines.any(func(e): return e.get("type") == "belfry" and int(e.get("ladder", 0)) == k and e.get("fast", false))
	if belfry_fast.has(true):
		belfry_climb = BELFRY_FAST_CLIMB
		belfry_men_gap = BELFRY_FAST_GAP
	if lay.engines.any(func(e): return e.get("type") == "heavy_ram"):
		ram_dmg = HEAVY_RAM_DMG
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
	if has_moat():
		_build_moat()
	for e: Dictionary in lay.engines:
		if e.get("type") == "catapult":
			var c := SiegeCatapult.new()
			c.name = "Catapult%d" % catapults.size()
			add_child(c)
			var at: Vector2 = e.get("at", lay.default_catapult_at())
			c.build(self, Vector3(at.x, terrain.get_height(at.x, at.y), at.y), int(e.get("shots", SiegeCatapult.SHOTS)), float(e.get("every", SiegeCatapult.EVERY)))
			catapults.append(c)
			terrain.obstacles.append(Vector3(at.x, at.y, 2.1))
			terrain.call("_build_obstacle_grid")
	rocks = SiegeRocks.new()
	rocks.name = "GateRocks"
	add_child(rocks)
	rocks.build(self)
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
	gate_hp = lay.gate_hp * GameConfig.gate_hp_mult
	gate_broken = false
	ram_pos = Vector3(lay.ram_x, terrain.get_height(lay.ram_x, lay.gate_z), lay.gate_z)
	ram_hit_t = GameConfig.siege_ram_every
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
	for c in catapults:
		c.reset()
	rocks.reset()
	for k in lay.ladder_z.size():
		set_ladder(k, true, lay.ladder_z[k], Vector3(lay.ladder_foot_x(), 0, lay.ladder_z[k]))
		moat_fill[k] = 0.0
		_moat_look(k)


func has_moat() -> bool:
	return moat_x.y > moat_x.x


## 這道雲梯前面的護城河擋不擋路
func moat_closed(k: int) -> bool:
	return has_moat() and moat_fill[k] < 1.0


## 第 c 個能過河的地方（-1 = 橋，其他 = 第幾道雲梯前面）的半寬；還不能過回傳 0
func _moat_gap(c: int) -> float:
	if c < 0:
		return lay.gate_half + MOAT_BRIDGE_MARGIN
	return MOAT_FILL_HALF if moat_fill[c] >= 1.0 else 0.0


func _moat_gap_z(c: int) -> float:
	return lay.gate_z if c < 0 else lay.ladder_z[c]


## 離 z 最近、現在能過河的地方
func _moat_nearest(z: float) -> int:
	var best := -1
	for c in moat_fill.size():
		if _moat_gap(c) > 0.0 and absf(z - _moat_gap_z(c)) < absf(z - _moat_gap_z(best)):
			best = c
	return best


func moat_open(z: float) -> bool:
	var c := _moat_nearest(z)
	return absf(z - _moat_gap_z(c)) < _moat_gap(c)


func in_moat(p: Vector3) -> bool:
	return has_moat() and p.x > moat_x.x and p.x < moat_x.y


## 地面上的人想走的方向：再走就要掉進護城河 → 沿河岸走到最近能過的地方；在橋上（填平處）→ 別偏出去
func moat_steer(p: Vector3, desired: Vector3) -> Vector3:
	if not has_moat():
		return desired
	var d := Vector2(desired.x, desired.z).length()
	if d < 0.05:
		return desired
	var c := _moat_nearest(p.z)
	var cz := _moat_gap_z(c)
	var half := _moat_gap(c) - 0.6
	var z_in := clampf(p.z, cz - half, cz + half)
	var west := p.x <= moat_x.x and desired.x > 0.0 and p.x > moat_x.x - MOAT_LOOK
	var east := p.x >= moat_x.y and desired.x < 0.0 and p.x < moat_x.y + MOAT_LOOK
	if z_in == p.z or not (west or east or in_moat(p)):
		return desired
	if absf(p.z - cz) < _moat_gap(c):
		# 已經在橋上（或橋頭），只是太靠邊：照樣往前走，順便往中間靠（不能退回岸邊，會在橋頭來回晃）
		return Vector3(signf(desired.x), 0, signf(cz - p.z)).normalized() * d
	var to := Vector3((moat_x.x - 0.8 if west else moat_x.y + 0.8) - p.x, 0, z_in - p.z)
	return to.normalized() * d


## 填護城河（BattleManager 每步呼叫）。回傳 true = 這一步填好
func step_moat(k: int, delta: float, crew: int) -> bool:
	if not moat_closed(k) or crew < 2:
		return false
	moat_fill[k] = minf(moat_fill[k] + delta * minf(1.0, float(crew) / MOAT_CREW_FULL) / MOAT_FILL_T, 1.0)
	_moat_look(k)
	return moat_fill[k] >= 1.0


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
	ladder_pos[k] = Vector3(belfry_dock_x() if belfry[k] and up else at.x, 0, at.z)
	update_ladder_visual(k)


## 攻城塔靠上城牆時塔身中心的 x、塔身前後長度的一半
func belfry_dock_x() -> float:
	return lay.wall_x0 - lay.ladder_run * 0.5


func belfry_half_len() -> float:
	return lay.ladder_run * 0.5 - BELFRY_GAP


## 推塔的人站的地方（塔後面）
func belfry_back(k: int) -> Vector3:
	return Vector3(ladder_pos[k].x - belfry_half_len() - 1.0, 0, lay.ladder_z[k])


## 攻城塔每步更新（BattleManager 呼叫，crew = 塔後推塔的人數）。回傳 true = 這一步放好吊橋
func step_belfry(k: int, delta: float, crew: int) -> bool:
	if ladder_up[k]:
		return false
	ladder_carried[k] = crew >= 2
	var fast := BELFRY_FAST if belfry_fast[k] else 1.0
	if ladder_pos[k].x < belfry_dock_x() - 0.001:
		var stop := moat_x.x - belfry_half_len() - 0.3 if moat_closed(k) else belfry_dock_x()      # 河還沒填好就停在岸邊
		if crew >= 2:
			ladder_pos[k].x = minf(ladder_pos[k].x + BELFRY_SPEED * fast * minf(1.0, float(crew) / BELFRY_CREW_FULL) * delta, stop)
	else:
		ladder_raise[k] = minf(ladder_raise[k] + delta * fast / BELFRY_BRIDGE_T, 1.0)
		ladder_up[k] = ladder_raise[k] >= 1.0
	update_ladder_visual(k)
	return ladder_up[k]


## 玩家走進塔裡時把外殼藏起來，不然什麼都看不到
func belfry_look_inside(at: Vector3) -> void:
	for k: int in _belfry_shell:
		var n: Node3D = _ladder_nodes[k]
		(_belfry_shell[k] as Node3D).visible = not (absf(at.x - n.position.x) < belfry_half_len() + 0.2 and absf(at.z - n.position.z) < BELFRY_HALF_W)


## 雲梯的畫面與碰撞：架好＝原本的斜梯；架設中從平放轉到斜立；平放／扛著＝橫躺在 ladder_pos（扛著時舉到肩高）
func update_ladder_visual(k: int) -> void:
	if k >= _ladder_nodes.size():
		return
	var node := _ladder_nodes[k]
	if belfry[k]:
		node.position = Vector3(ladder_pos[k].x, terrain.get_height(ladder_pos[k].x, lay.ladder_z[k]), lay.ladder_z[k])
		(_belfry_bridge[k] as Node3D).rotation.z = PI * 0.5 * (1.0 - ladder_raise[k])
		return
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
	if in_moat(p) and moat_open(p.z):
		return base_y                  # 橋面、填平的地方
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
	if belfry[lk] and not ladder_up[lk]:
		# 攻城塔還沒靠上城牆：跟在塔後面推
		last_queue = true
		var back := belfry_back(lk)
		return Vector3(back.x, 0, lz + clampf(p.z - lz, -1.2, 1.2))
	if not ladder_up[lk]:
		# 雲梯還沒架好：沒人扛就先去撿；有人扛（或已經在架）就到梯腳前面等
		var lp := ladder_pos[lk]
		if not ladder_carried[lk] and ladder_raise[lk] <= 0.0 and Vector2(p.x - lp.x, p.z - lp.z).length() > LADDER_CARRY_R - 0.5:
			return Vector3(lp.x, 0, lp.z)
		if moat_closed(lk) and p.x < moat_x.y:
			return _moat_wait(p, lz)
		last_queue = true
		return Vector3(foot_x - 1.0, 0, lz + clampf(p.z - lz, -1.5, 1.5))
	if moat_closed(lk) and p.x < moat_x.y:
		return _moat_wait(p, lz)
	# 正對梯腳時直接往上爬；否則先走到梯腳前方
	if absf(p.z - lz) < LADDER_HALF - 0.25 and p.x > foot_x - 1.6:
		last_climb = 1
		return Vector3(lay.walk_x0 + 0.9, 0, lz)
	last_queue = true
	return Vector3(foot_x - 1.0, 0, lz + clampf(p.z - lz, -0.3, 0.3))


## 護城河還沒填好：在岸邊等（人在這裡就算在填）
func _moat_wait(p: Vector3, lz: float) -> Vector3:
	last_queue = true
	return Vector3(moat_x.x - MOAT_WAIT, 0, lz + clampf(p.z - lz, -1.8, 1.8))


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
	# 護城河：在橋上（填平處）不會掉下去，其他地方推回岸上
	if has_moat() and p.x > moat_x.x - r and p.x < moat_x.y + r and not moat_open(p.z):
		if in_moat(old):
			var mc := _moat_nearest(old.z)
			p.z = clampf(p.z, _moat_gap_z(mc) - _moat_gap(mc) + 0.02, _moat_gap_z(mc) + _moat_gap(mc) - 0.02)
		else:
			p.x = moat_x.x - r if old.x < (moat_x.x + moat_x.y) * 0.5 else moat_x.y + r
	# 攻城塔（實心障礙，只能從塔後的梯腳進去）
	for k in belfry.size():
		if not belfry[k]:
			continue
		var bx := p.x - ladder_pos[k].x
		var bz: float = p.z - lay.ladder_z[k]
		var bhx := belfry_half_len() + r
		var bhz := BELFRY_HALF_W + r
		if absf(bx) < bhx and absf(bz) < bhz:
			if bhx - absf(bx) < bhz - absf(bz):
				p.x = ladder_pos[k].x + signf(bx) * bhx
			else:
				p.z = lay.ladder_z[k] + signf(bz if absf(bz) > 0.001 else 1.0) * bhz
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


## 攻城塔的塔身擋箭（C++ DecideRun::belfry_blocks 同一套）
func belfry_blocks(p: Vector3) -> bool:
	for k in belfry.size():
		if belfry[k] and absf(p.x - ladder_pos[k].x) < belfry_half_len() and absf(p.z - lay.ladder_z[k]) < BELFRY_HALF_W \
				and p.y - base_y < lay.wall_h + BELFRY_TOP:
			return true
	return false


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
			if y < LADDER_SILL_H and not belfry[lk]:
				return true          # 攻城塔的吊橋蓋過矮牆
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
			ram_pos.x = minf(ram_pos.x + GameConfig.siege_ram_speed * minf(1.0, float(crew) / RAM_CREW_FULL) * delta, ram_stop_x())
			ram_pos.y = terrain.get_height(ram_pos.x, ram_pos.z)
		ram_at_gate = ram_pos.x >= ram_stop_x() - 0.01
	elif crew >= 2:
		ram_hit_t -= delta * minf(1.0, float(crew) / RAM_CREW_FULL)
		if ram_hit_t <= 0.0:
			ram_hit_t = GameConfig.siege_ram_every
			ram_swing = 1.0
			gate_hp -= ram_dmg
			hit = true
			if gate_hp <= 0.0:
				break_gate()
	return hit


## 投石機砸中城門。回傳 false = 城門早就破了
func hit_gate(dmg: float) -> bool:
	if gate_broken:
		return false
	gate_hp -= dmg
	if gate_hp <= 0.0:
		break_gate()
	return true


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
			if belfry[lay.ladder_z.find(lz)]:
				continue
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
		if belfry[_ladder_nodes.size()]:
			_build_belfry(_ladder_nodes.size())
			continue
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


## 護城河：城門前的木橋、每道雲梯前面會慢慢浮上來的柴束與土堤，以及擋玩家和馬的看不見的牆（水面與河床在地形裡）
func _build_moat() -> void:
	var mx := (moat_x.x + moat_x.y) * 0.5
	var w := moat_x.y - moat_x.x
	var bh := _moat_gap(-1)
	var gz := lay.gate_z
	# 木橋：橫板、兩側橋緣、橋墩
	var n := int(ceilf((w + 1.0) / 0.45))
	for i in n:
		var x := moat_x.x - 0.5 + (w + 1.0) * i / n
		_box(Vector3(x, base_y - 0.14, gz - bh), Vector3(x + (w + 1.0) / n - 0.04, base_y + 0.03, gz + bh), _wood if i % 2 == 0 else _wood_dark, false)
	for s: float in [-1.0, 1.0]:
		_box(Vector3(moat_x.x - 0.5, base_y - 0.1, gz + s * bh - 0.12), Vector3(moat_x.y + 0.5, base_y + 0.28, gz + s * bh + 0.12), _wood_dark, false)
		for t: float in [0.25, 0.75]:
			var px := lerpf(moat_x.x, moat_x.y, t)
			_box(Vector3(px - 0.2, base_y - 3.0, gz + s * (bh - 0.5) - 0.2), Vector3(px + 0.2, base_y - 0.1, gz + s * (bh - 0.5) + 0.2), _wood_dark, false)
	var deck := StaticBody3D.new()
	deck.name = "Moat"
	add_child(deck)
	_moat_shape(deck, Vector3(moat_x.x - 0.2, base_y - 1.0, gz - bh), Vector3(moat_x.y + 0.2, base_y + 0.02, gz + bh))
	# 填平的地方：一束一束的柴排成堤，填的時候從水底升上來
	var spans: Array[Vector2] = [Vector2(gz - bh, gz + bh)]
	for k in lay.ladder_z.size():
		var lz: float = lay.ladder_z[k]
		var fill := Node3D.new()
		add_child(fill)
		var m := int(w / 0.5)
		for i in m:
			var mi := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.34
			cyl.bottom_radius = 0.34
			cyl.height = MOAT_FILL_HALF * 2.0 + 0.3 * float(i % 3)
			cyl.radial_segments = 7
			mi.mesh = cyl
			mi.material_override = _wood_dark if i % 3 == 0 else _wood
			mi.rotation.x = PI * 0.5
			mi.position = Vector3(moat_x.x + (i + 0.5) * w / m, base_y - 0.30, lz)
			fill.add_child(mi)
		_moat_fill_nodes.append(fill)
		_moat_shape(deck, Vector3(moat_x.x - 0.2, base_y - 1.0, lz - MOAT_FILL_HALF), Vector3(moat_x.y + 0.2, base_y, lz + MOAT_FILL_HALF))
		_moat_blocks.append(_moat_shape(deck, Vector3(moat_x.x, base_y - 1.0, lz - MOAT_FILL_HALF), Vector3(moat_x.y, base_y + 4.0, lz + MOAT_FILL_HALF)))
		spans.append(Vector2(lz - MOAT_FILL_HALF, lz + MOAT_FILL_HALF))
	spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var z0 := -terrain.half_extent()
	for s in spans + [Vector2(terrain.half_extent(), 0)]:
		_moat_shape(deck, Vector3(moat_x.x, base_y - 1.0, z0), Vector3(moat_x.y, base_y + 4.0, s.x))
		z0 = s.y


func _moat_shape(body: StaticBody3D, lo: Vector3, hi: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = hi - lo
	cs.shape = b
	cs.position = (lo + hi) * 0.5
	body.add_child(cs)
	return cs


func _moat_look(k: int) -> void:
	if k < _moat_fill_nodes.size():
		_moat_fill_nodes[k].position.y = -1.6 * (1.0 - moat_fill[k])
		_moat_fill_nodes[k].visible = moat_fill[k] > 0.0
		_moat_blocks[k].set_deferred("disabled", moat_fill[k] >= 1.0)


## 攻城塔：節點原點在塔身中心的地面，會整座往前移。裡面一塊斜板（士兵走的路線、玩家的碰撞），外面四面木板、塔頂平台、前面的吊橋
func _build_belfry(k: int) -> void:
	var node := AnimatableBody3D.new()
	node.name = "Belfry%d" % k
	node.sync_to_physics = false
	add_child(node)
	var hl := belfry_half_len()
	var hw := BELFRY_HALF_W
	var h := lay.wall_h
	var run := lay.ladder_run * 0.5
	# 斜板（跟雲梯同樣的起點與坡度）：碰撞搬到塔身的節點上，才會一起移動
	var slab := _slab(Vector3(-run, 0, 0), Vector3(run, h + 0.05, 0), LADDER_HALF * 2.0, 0.12, _wood, true)
	var cs := slab.get_child(1) as CollisionShape3D
	var xf := slab.transform * cs.transform
	slab.remove_child(cs)
	remove_child(slab)
	node.add_child(cs)
	cs.transform = xf
	var tread := slab.get_child(0) as MeshInstance3D
	slab.remove_child(tread)
	tread.transform = slab.transform * tread.transform
	node.add_child(tread)
	slab.free()
	# 車底、四根角柱、輪子
	for s: float in [-1.0, 1.0]:
		_box(Vector3(-hl, 0.3, s * hw - 0.12), Vector3(hl, 0.62, s * hw + 0.12), _wood_dark, false, node)
		for xx: float in [-hl, hl - 0.24]:
			_box(Vector3(xx, 0.3, s * (hw - 0.12) - 0.12), Vector3(xx + 0.24, h + BELFRY_TOP, s * (hw - 0.12) + 0.12), _wood_dark, false, node)
		for xx: float in [-hl * 0.62, hl * 0.62]:
			var wheel := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.55
			cyl.bottom_radius = 0.55
			cyl.height = 0.2
			wheel.mesh = cyl
			wheel.material_override = _wood_dark
			wheel.rotation.x = PI * 0.5
			wheel.position = Vector3(xx, 0.55, s * (hw + 0.2))
			node.add_child(wheel)
		var side := CollisionShape3D.new()
		var sb := BoxShape3D.new()
		sb.size = Vector3(hl * 2.0, h + BELFRY_TOP, 0.2)
		side.shape = sb
		side.position = Vector3(0, (h + BELFRY_TOP) * 0.5, s * hw)
		node.add_child(side)
	# 外殼：兩側與前後的木板（後面下半段是入口，前面上半段是吊橋口）、屋頂
	var shell := Node3D.new()
	node.add_child(shell)
	_belfry_shell[k] = shell
	var y := 0.62
	var row := 0
	while y < h + BELFRY_TOP - 0.05:
		var y1 := minf(y + 0.72, h + BELFRY_TOP)
		var m := _wood if row % 2 == 0 else _wood_dark
		for s: float in [-1.0, 1.0]:
			_box(Vector3(-hl + 0.02, y, s * hw - 0.05), Vector3(hl - 0.02, y1 - 0.04, s * hw + 0.05), m, false, shell)
		if y1 <= h + 0.1:
			_box(Vector3(hl - 0.1, y, -hw), Vector3(hl, y1 - 0.04, hw), m, false, shell)
		if y >= 2.7:
			_box(Vector3(-hl, y, -hw), Vector3(-hl + 0.1, y1 - 0.04, hw), m, false, shell)
		y = y1
		row += 1
	_box(Vector3(-hl - 0.15, h + BELFRY_TOP, -hw - 0.15), Vector3(hl + 0.15, h + BELFRY_TOP + 0.16, hw + 0.15), _wood_dark, false, shell)
	for s: float in [-1.0, 1.0]:
		_box(Vector3(-hl - 0.15, h + BELFRY_TOP + 0.16, s * (hw + 0.05) - 0.1), Vector3(hl + 0.15, h + BELFRY_TOP + 0.75, s * (hw + 0.05) + 0.1), _wood, false, shell)
	# 吊橋：豎起來時擋在塔前面，放下來蓋過女兒牆
	var bridge := Node3D.new()
	bridge.position = Vector3(hl, h + 0.08, 0)
	node.add_child(bridge)
	_box(Vector3(0, -0.06, -hw + 0.2), Vector3(lay.walk_x0 - lay.wall_x0 + 0.5, 0.06, hw - 0.2), _wood, false, bridge)
	for zz: float in [-hw + 0.3, hw - 0.42]:
		_box(Vector3(0, 0.06, zz), Vector3(lay.walk_x0 - lay.wall_x0 + 0.5, 0.14, zz + 0.12), _wood_dark, false, bridge)
	_belfry_bridge[k] = bridge
	_ladder_nodes.append(node)
	_ladder_shapes.append(cs)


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
