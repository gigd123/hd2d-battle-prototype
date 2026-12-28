class_name SiegeRocks
extends Node3D
## 城門上方的落石（2026-12-28 Leo）：守軍從城門正上方把大石頭推下去砸推槌兵。數量有限（城堡 3、城鎮 6，SiegeLayout.gate_rocks），丟完就沒了。
## 城門上方要有活著的守軍才丟得出來，所以攻方可以先用弓弩清掉那幾個人。
## 守方玩家站在石堆旁按互動鍵自己丟；玩家在旁邊時電腦不搶著丟。
##
## 落點先出現影子，影子裡的人不分敵我都會被砸到，盾擋不住。傷害走 BattleManager.apply_damage（跟投石機同一個入口），C++ 不用另外寫；
## 沒有亂數，不影響別人的擲骰。以後城鎮蓋防禦建設要加數量，改 gate_rocks 就好。

const EVERY := 10.0                # 兩顆之間至少隔幾秒
const FALL := 1.1                  # 落下多久（影子從推下去就出現）
const HIT_R := 2.2                 # 砸到多大範圍的人
const DMG_IN := 170.0              # 正中央的傷害，往外遞減到 DMG_OUT（同投石機）
const DMG_OUT := 120.0
const KNOCK := 1.6
const MIN_FOES := 3                # 電腦：砸得到這麼多人才丟
const REACH := 6.0                 # 只丟得到城門前這麼遠（公尺）
const HALF_W := 3.0                # 離城門中線多遠以內
const POST := 4.5                  # 離城門中線這麼近的牆頂守軍算站在城門上方
const USE_R := 2.4                 # 玩家離石堆多近可以丟
const PILE := [Vector3(0, 0.3, 0), Vector3(0.1, 0.3, 0.75), Vector3(0.05, 0.3, -0.75), Vector3(0.05, 0.8, 0.35), Vector3(0.05, 0.8, -0.4), Vector3(0.05, 1.25, 0)]

var siege: SiegeMap
var left := 0
## 給量測用：[丟了幾顆, 砸倒幾人, 砸到幾人]
var stats := [0, 0, 0]

var _bm: BattleManager
var _t := 0.0
var _fall := -1.0                  # 石頭落了多久；< 0 = 沒有石頭在空中
var _to := Vector3.ZERO
var _stone: SiegeStone
var _pile: Array[MeshInstance3D] = []


func build(p_siege: SiegeMap) -> void:
	siege = p_siege
	position = Vector3(siege.lay.walk_x0 + 0.5, siege.wall_top(), siege.lay.gate_z)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.44, 0.44, 0.47)
	mat.roughness = 1.0
	for p: Vector3 in PILE:
		var r := SiegeStone.rock(mat, 0.36, p)
		add_child(r)
		_pile.append(r)
	_stone = SiegeStone.new()
	add_child(_stone)
	_stone.setup(0.5, HIT_R, mat)
	add_to_group(Interaction.GROUP)


func reset() -> void:
	left = GameConfig.siege_gate_rocks if GameConfig.siege_gate_rocks >= 0 else siege.lay.gate_rocks
	_t = 0.0
	_fall = -1.0
	stats = [0, 0, 0]
	_look()


## 每個物理步（BattleManager._siege_step 呼叫）
func step(delta: float, bm: BattleManager) -> void:
	_bm = bm
	if _fall >= 0.0:
		_fall += delta
		if _fall >= FALL:
			_fall = -1.0
			_land(bm)
	_t = maxf(_t - delta, 0.0)
	if left <= 0 or _t > 0.0 or not bm.siege_started or not _manned(bm) or _player_here(bm):
		return
	if _aim(bm, MIN_FOES):
		_drop()
	else:
		_t = 0.5                   # 現在不值得丟，等一下再看


## 城門上方有沒有活著、沒被打暈的守軍
func _manned(bm: BattleManager) -> bool:
	for i in bm.count:
		if bm.lvl[i] == 1 and bm.team[i] != bm.siege_attacker and bm.state[i] != BattleManager.State.DEAD and bm.stun[i] <= 0.0 \
				and absf(bm.pos[i].z - siege.lay.gate_z) < POST and bm.pos[i].x < siege.lay.wall_x1:
			return true
	return false


func _player_here(bm: BattleManager) -> bool:
	return bm.player != null and not bm.player.dead and bm.player.team != bm.siege_attacker \
			and bm.player.global_position.distance_to(global_position) < USE_R


## 選落點：城門前哪個敵人身邊最擠。砸得到的人不到 least 個，或會砸到自己人 → false
func _aim(bm: BattleManager, least: int) -> bool:
	var foes: Array[Vector3] = []
	var own: Array[Vector3] = []
	for i in bm.count:
		if bm.state[i] == BattleManager.State.DEAD or bm.lvl[i] != 0 or not _in_reach(bm.pos[i]):
			continue
		(foes if bm.team[i] == bm.siege_attacker else own).append(bm.pos[i])
	if bm.player != null and not bm.player.dead and bm.player.global_position.y < siege.base_y + 2.0 and _in_reach(bm.player.global_position):
		(foes if bm.player.team == bm.siege_attacker else own).append(bm.player.global_position)
	var best := 0
	for c in foes:
		var n := 0
		for f in foes:
			n += int(Vector2(f.x - c.x, f.z - c.z).length() < HIT_R)
		for o in own:
			if Vector2(o.x - c.x, o.z - c.z).length() < HIT_R:
				n = 0
				break
		if n > best:
			best = n
			_to = c
	return best >= least


func _in_reach(p: Vector3) -> bool:
	return p.x < siege.lay.wall_x0 and p.x > siege.lay.wall_x0 - REACH and absf(p.z - siege.lay.gate_z) < HALF_W


func _drop() -> void:
	left -= 1
	stats[0] += 1
	_t = EVERY
	_fall = 0.0
	_to.y = siege.terrain.get_height(_to.x, _to.z)
	_look()


func _land(bm: BattleManager) -> void:
	for i in bm.count:
		if bm.state[i] == BattleManager.State.DEAD or absf(bm.pos[i].y - _to.y) > 1.5:
			continue
		var off := Vector3(bm.pos[i].x - _to.x, 0, bm.pos[i].z - _to.z)
		var d := off.length()
		if d > HIT_R:
			continue
		stats[2] += 1
		if bm.apply_damage(i, lerpf(DMG_IN, DMG_OUT, d / HIT_R), off.normalized() * KNOCK, BattleManager.Src.MELEE):
			stats[1] += 1
	if bm.player != null and not bm.player.dead and bm.player.global_position.distance_to(_to) < HIT_R + 0.3:
		bm.player.take_damage(DMG_OUT, _to, false)
	bm.stone_landed.emit(_to)
	_stone.burst(_to)


# ---------------------------------------------------------------------------
# 玩家自己丟（Interaction 群組）
func interact_text(pl) -> String:
	if _bm == null or left <= 0 or _t > 0.0 or not _bm.siege_started or pl.mounted or pl.team == _bm.siege_attacker:
		return ""
	return Lang.t("推下落石（剩 {0} 顆）", [left])


func interact_range() -> float:
	return USE_R


func interact(_pl) -> void:
	if not _aim(_bm, 1):
		_to = Vector3(siege.lay.wall_x0 - 1.8, 0, siege.lay.gate_z)      # 下面沒人：直直推下去
	_drop()


# ---------------------------------------------------------------------------
# 畫面
func _look() -> void:
	for k in _pile.size():
		_pile[k].visible = k < left


func _process(delta: float) -> void:
	if _fall < 0.0:
		_stone.rest()
		return
	var k := clampf(_fall / FALL, 0.0, 1.0)
	var from := Vector3(siege.lay.wall_x0 - 0.6, siege.wall_top() + 1.2, siege.lay.gate_z)
	var at := from.lerp(_to, k)
	at.y = lerpf(from.y, _to.y + 0.4, k * k)
	_stone.fly(at, k, _to, true, delta)
