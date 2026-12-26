class_name SiegeCatapult
extends Node3D
## 投石機（2026-12-25，Leo 12/24 同意的規格）：攻方的，固定在陣地上，自動一發一發砸；旁邊 4 名最低階士兵只是擺設（不算兵力），
## 守方殺光他們就停。落點先出現影子，影子裡的人（不分敵我）會被砸到，所以選落點時避開自己人。不會砸垮城牆。
##
## 每 GATE_EVERY 發有一發砸城門（約等於攻城槌撞 2 下），其他砸牆頂守軍最密的地方。
## 傷害走 BattleManager.apply_damage（跟玩家猛擊同一個入口），所以 C++ 不用另外寫一份；亂數自己一份，不影響別人的擲骰。

const SHOTS := 6
const EVERY := 25.0                # 兩發之間隔幾秒
const FIRST := 12.0                # 開打後第一發
const FLIGHT := 3.6                # 石頭飛多久（影子從發射就出現）
const GATE_EVERY := 3              # 每幾發有一發砸城門
const GATE_DMG := 200.0            # 攻城槌一下是 SiegeMap.RAM_HIT_DMG = 100
const HIT_R := 1.7                 # 砸到多大範圍的人
const DMG_IN := 170.0              # 正中央的傷害，往外遞減到 DMG_OUT
const DMG_OUT := 60.0
const KNOCK := 1.6
const SCATTER := 0.8               # 落點誤差（公尺）
const TRIES := 14                  # 每發看幾個守軍身邊擠不擠
const OWN_CLEAR := 3.2             # 落點這麼近有自己人就不砸
const CREW := 4
const CREW_REACH := 1.8            # 守軍走到這麼近就會砍倒旁邊的人手
const CREW_T := 0.8                # 每砍倒一個要多久
const ARM_UP := 1.15               # 拋臂放下、甩起的角度（弧度）
const ARM_DOWN := -0.35

var siege: SiegeMap
var shots_left := SHOTS
var every := EVERY
var crew: Array[Node3D] = []       # 還活著的人手（沒有圖的時候也照算）
var crew_pos: Array[Vector3] = []
var crew_alive: Array[bool] = []
## 給量測用：[發射幾發, 砸城門幾發, 砸倒幾人, 砸到幾人, 誤傷自己人]
var stats := [0, 0, 0, 0, 0]

var _shots := SHOTS
var _rng := RandomNumberGenerator.new()
var _t := FIRST
var _fly := -1.0                   # 石頭飛了多久；< 0 = 沒有石頭在飛
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _at_gate := false
var _melee_t := 0.0
var _dressed := false
var _arm: Node3D
var _stone: MeshInstance3D
var _shadow: MeshInstance3D
var _dust: Array[CPUParticles3D] = []


func build(p_siege: SiegeMap, at: Vector3, shots: int, p_every: float) -> void:
	siege = p_siege
	_shots = shots
	every = p_every
	position = at
	for k in CREW:
		crew_pos.append(at + [Vector3(-2.6, 0, -1.6), Vector3(-2.9, 0, 1.2), Vector3(0.4, 0, -2.2), Vector3(0.9, 0, 2.2)][k])
		crew_alive.append(true)
	_build_frame()


func reset() -> void:
	shots_left = _shots
	_rng.seed = GameConfig.battle_seed * 7919 + 17
	_t = FIRST
	_fly = -1.0
	stats = [0, 0, 0, 0, 0]
	crew_alive.fill(true)
	for f in crew:
		(f as TownFolk).fallen = -1.0


## 人手的樣子：攻方那一國最低階的士兵。沒有圖（舊美術）就不畫，規則照舊
func dress(nation: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for k in CREW:
		var f := TownFolk.new()
		f.terrain = siege.terrain
		add_child(f)
		f.top_level = true
		if not f.setup("guard", [crew_pos[k]] as Array[Vector3], Vector2(1.0, -0.3 if k % 2 == 0 else 0.3), rng, nation if TownFolk.LOOKS.has(nation) else "a", k):
			f.queue_free()
			return
		crew.append(f)


func crew_left() -> int:
	return crew_alive.count(true)


## 每個物理步（BattleManager._siege_step 呼叫）
func step(delta: float, bm: BattleManager) -> void:
	if not _dressed:
		_dressed = true
		dress(bm._side_nation(bm.siege_attacker))
	if _fly >= 0.0:
		_fly += delta
		if _fly >= FLIGHT:
			_fly = -1.0
			_land(bm)
	_step_crew(delta, bm)
	if not bm.siege_started or shots_left <= 0 or crew_left() == 0:
		return
	_t -= delta
	if _t <= 0.0:
		if _aim(bm):
			_t = every
			shots_left -= 1
			stats[0] += 1
			_fly = 0.0
			_from = position + Vector3(1.0, 5.4, 0)
		else:
			_t = 1.0              # 現在沒有能砸的目標，等一下再看


func _aim(bm: BattleManager) -> bool:
	_at_gate = false
	if not siege.gate_broken and stats[0] % GATE_EVERY == GATE_EVERY - 1:
		_at_gate = true
		_to = siege.gate_point() + Vector3(0, 2.4, 0)
		return true
	var foes := PackedInt32Array()
	for i in bm.count:
		if bm.team[i] != bm.siege_attacker and bm.state[i] != BattleManager.State.DEAD and bm.lvl[i] == 1 and absf(bm.pos[i].y - siege.wall_top()) < 0.4 and bm.pos[i].x < siege.lay.wall_x1:
			foes.append(i)
	if foes.is_empty():
		return false
	var best := 0
	for n in TRIES:
		var p := bm.pos[foes[_rng.randi() % foes.size()]]
		var c := 0
		for i in bm.count:
			if bm.state[i] == BattleManager.State.DEAD or bm.lvl[i] == 0:
				continue
			var d := Vector2(bm.pos[i].x - p.x, bm.pos[i].z - p.z).length()
			if bm.team[i] == bm.siege_attacker:
				if d < OWN_CLEAR:
					c = -1
					break
			elif d < HIT_R:
				c += 1
		if c > best:
			best = c
			_to = p
	if best == 0:
		return false
	_to += Vector3(_rng.randf_range(-0.4, 0.4), 0, _rng.randf_range(-SCATTER, SCATTER))
	_to.y = siege.wall_top()
	return true


func _land(bm: BattleManager) -> void:
	if _at_gate:
		stats[1] += 1
		if siege.hit_gate(GATE_DMG):
			bm.gate_struck.emit(_to, siege.gate_broken)
			if siege.gate_broken:
				bm._on_gate_broken()
	else:
		for i in bm.count:
			if bm.state[i] == BattleManager.State.DEAD or absf(bm.pos[i].y - _to.y) > 1.5:
				continue
			var off := Vector3(bm.pos[i].x - _to.x, 0, bm.pos[i].z - _to.z)
			var d := off.length()
			if d > HIT_R:
				continue
			stats[3] += 1
			if bm.team[i] == bm.siege_attacker:
				stats[4] += 1
			if bm.apply_damage(i, lerpf(DMG_IN, DMG_OUT, d / HIT_R), off.normalized() * KNOCK, BattleManager.Src.MELEE):
				stats[2] += 1
		if bm.player != null and not bm.player.dead and bm.player.global_position.distance_to(_to) < HIT_R + 0.3:
			bm.player.take_damage(DMG_OUT, _to, false)
		bm.stone_landed.emit(_to)
	for p in _dust:
		p.global_position = _to + Vector3(0, 0.3, 0)
		p.restart()
		p.emitting = true


## 人手：守軍走到身邊、玩家（守方）騎馬撞到、守方的箭射中，就倒一個
func _step_crew(delta: float, bm: BattleManager) -> void:
	if crew_left() == 0:
		return
	_melee_t = maxf(_melee_t - delta, 0.0)
	# 先挑出靠近投石機的守軍與箭（平常一個都沒有），再逐個人手比
	var foes: Array[Vector3] = []
	for i in bm.count:
		if bm.lvl[i] == 0 and bm.team[i] != bm.siege_attacker and bm.state[i] != BattleManager.State.DEAD and absf(bm.pos[i].x - position.x) < 6.0 and absf(bm.pos[i].z - position.z) < 6.0:
			foes.append(bm.pos[i])
	var arrows := PackedInt32Array()
	for a in BattleManager.MAX_ARROWS:
		if bm.arrow_state[a] == 1 and bm.arrow_team[a] != bm.siege_attacker and bm.arrow_pos[a].distance_squared_to(position) < 49.0:
			arrows.append(a)
	for k in CREW:
		if not crew_alive[k]:
			continue
		var c := crew_pos[k]
		if _melee_t <= 0.0:
			for f in foes:
				if absf(f.x - c.x) < CREW_REACH and absf(f.z - c.z) < CREW_REACH:
					_melee_t = CREW_T
					_fell(k, bm)
					break
		if not crew_alive[k]:
			continue
		var mid := c + Vector3(0, 1.0, 0)
		for a in arrows:
			if bm.arrow_state[a] == 1 and Geometry3D.get_closest_point_to_segment(mid, bm.arrow_pos[a] - bm.arrow_vel[a] * delta, bm.arrow_pos[a]).distance_to(mid) < 0.7:
				bm.arrow_state[a] = 0
				_fell(k, bm)
				break
		if crew_alive[k] and bm.player != null and bm.player.team != bm.siege_attacker and not bm.player.dead and bm.player.mounted \
				and bm.player.move_velocity().length() > 4.0 and bm.player.global_position.distance_to(c) < 1.6:
			_fell(k, bm)


## 玩家揮砍掃過（BattleManager.sweep_query 呼叫）
func swept(tip0: Vector3, base: Vector3, tip: Vector3, attacker_team: int, bm: BattleManager) -> void:
	if attacker_team == bm.siege_attacker:
		return
	for k in CREW:
		if crew_alive[k]:
			var mid := crew_pos[k] + Vector3(0, 1.0, 0)
			if Geometry3D.get_closest_point_to_segment(mid, base, tip).distance_to(mid) < 0.9 \
					or Geometry3D.get_closest_point_to_segment(mid, tip0, tip).distance_to(mid) < 0.9:
				_fell(k, bm)


func _fell(k: int, bm: BattleManager) -> void:
	crew_alive[k] = false
	if k < crew.size():
		(crew[k] as TownFolk).fall()
	bm.soldier_died.emit(crew_pos[k] + Vector3(0, 1.4, 0))
	if crew_left() == 0:
		bm.siege_event.emit("投石機的人手被殺光，停了")


# ---------------------------------------------------------------------------
# 畫面
func _process(delta: float) -> void:
	var up := ARM_DOWN
	if _fly >= 0.0:
		var k := clampf(_fly / FLIGHT, 0.0, 1.0)
		# 拋物線：中間比兩端連線高出一截
		_stone.global_position = _from.lerp(_to, k) + Vector3(0, 4.0 * k * (1.0 - k) * 9.0, 0)
		_stone.rotation += Vector3(3.1, 0.7, 5.0) * delta
		var s := lerpf(0.5, 1.0, k)
		_shadow.scale = Vector3(s, 1, s)
		(_shadow.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color.a = lerpf(0.35, 0.85, k)
		_shadow.global_position = _to + Vector3(0, 0.06, 0)
		up = lerpf(ARM_DOWN, ARM_UP, clampf(_fly / 0.25, 0.0, 1.0)) if _fly < 1.2 else lerpf(ARM_UP, ARM_DOWN, clampf((_fly - 1.2) / 2.2, 0.0, 1.0))
	_stone.visible = _fly >= 0.0
	_shadow.visible = _fly >= 0.0 and not _at_gate
	_arm.rotation.z = -up


## 節點原點在車身中央的地面，拋的方向是 +X。拋臂節點原點在橫軸，臂往 -X 那頭裝石頭
func _build_frame() -> void:
	var w := siege._wood
	var wd := siege._wood_dark
	for s: float in [-1.0, 1.0]:
		siege._box(Vector3(-2.0, 0.25, s * 1.0 - 0.16), Vector3(1.8, 0.6, s * 1.0 + 0.16), w, false, self)
		siege._box(Vector3(0.15, 0.6, s * 0.95 - 0.13), Vector3(0.45, 2.9, s * 0.95 + 0.13), w, false, self)
		# 斜撐
		var b := siege._box(Vector3(-0.1, -1.35, -0.09), Vector3(0.1, 1.35, 0.09), wd, false, self)
		b.position = Vector3(-0.55, 1.45, s * 0.95)
		b.rotation.z = -0.72
		for x: float in [-1.5, 1.3]:
			var wheel := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.42
			cyl.bottom_radius = 0.42
			cyl.height = 0.16
			cyl.radial_segments = 10
			wheel.mesh = cyl
			wheel.material_override = wd
			wheel.rotation.x = PI * 0.5
			wheel.position = Vector3(x, 0.42, s * 1.28)
			add_child(wheel)
	siege._box(Vector3(-2.0, 0.3, -1.0), Vector3(-1.7, 0.55, 1.0), wd, false, self)
	siege._box(Vector3(1.5, 0.3, -1.0), Vector3(1.8, 0.55, 1.0), wd, false, self)
	siege._box(Vector3(0.12, 2.75, -1.1), Vector3(0.48, 3.0, 1.1), wd, false, self)      # 上橫梁：甩到這裡停住
	_arm = Node3D.new()
	_arm.position = Vector3(0.3, 1.1, 0)
	add_child(_arm)
	siege._box(Vector3(-2.9, -0.12, -0.12), Vector3(0.2, 0.12, 0.12), w, false, _arm)
	siege._box(Vector3(-3.3, -0.05, -0.38), Vector3(-2.7, 0.08, 0.38), wd, false, _arm)
	siege._box(Vector3(-0.2, -0.2, -0.95), Vector3(0.2, 0.2, 0.95), wd, false, _arm)
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.44, 0.44, 0.47)
	stone_mat.roughness = 1.0
	for p: Vector3 in [Vector3(-3.4, 0.3, -2.2), Vector3(-3.9, 0.3, -1.8), Vector3(-3.7, 0.3, -2.7), Vector3(-3.7, 0.75, -2.2)]:
		add_child(_rock(stone_mat, 0.34, p))
	_stone = _rock(stone_mat, 0.5, Vector3.ZERO)
	_stone.top_level = true
	_stone.visible = false
	add_child(_stone)
	_shadow = MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = HIT_R + 0.2
	disc.bottom_radius = HIT_R + 0.2
	disc.height = 0.01
	disc.radial_segments = 20
	_shadow.mesh = disc
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.albedo_color = Color(0.05, 0.04, 0.06, 0.4)
	disc.material = sm
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow.top_level = true
	_shadow.visible = false
	add_child(_shadow)
	# 碎石與揚塵
	var bit := BoxMesh.new()
	bit.size = Vector3.ONE * 0.2
	bit.material = stone_mat
	var puff := QuadMesh.new()
	puff.size = Vector2(0.9, 0.9)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.vertex_color_use_as_albedo = true
	pm.albedo_texture = SkillFX.soft_dot_tex()
	puff.material = pm
	var fade := Gradient.new()
	fade.set_color(0, Color(0.78, 0.72, 0.62, 0.85))
	fade.set_color(1, Color(0.62, 0.57, 0.50, 0.0))
	_dust.append(_burst(bit, 26, 6.0, -11.0))
	_dust.append(_burst(puff, 20, 2.6, 0.4))
	_dust[1].color_ramp = fade
	# 擋玩家和馬
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.0, 3.0, 2.4)
	cs.shape = box
	cs.position = Vector3(0, 1.5, 0)
	body.add_child(cs)
	add_child(body)


func _burst(mesh: Mesh, n: int, speed: float, gravity: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.top_level = true
	p.emitting = false
	p.one_shot = true
	p.amount = n
	p.lifetime = 1.1
	p.explosiveness = 0.95
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.7
	p.direction = Vector3.UP
	p.spread = 65.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, gravity, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.7
	p.mesh = mesh
	add_child(p)
	return p


func _rock(mat: Material, r: float, at: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 1.8
	m.radial_segments = 7
	m.rings = 4
	mi.mesh = m
	mi.material_override = mat
	mi.position = at
	return mi
