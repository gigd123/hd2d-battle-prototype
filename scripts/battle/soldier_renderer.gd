class_name SoldierRenderer
extends Node3D
## 士兵的「視覺代理」介面：只讀 BattleManager 的資料陣列，決定每個士兵畫哪一幀。
## 實作可替換（Sprite3D／MultiMesh／之後的預渲染 3D），戰鬥邏輯完全不用改。
## 子類別實作 _create() 與 _draw_soldier()；共用的方向、動作幀、陰影、箭矢在這裡處理。

const TEAM_COLORS := [Color(0.40, 0.60, 1.0), Color(1.0, 0.38, 0.32)]

var _shadow_mm: MultiMesh
var _shadow_mmi: MultiMeshInstance3D
var _arrow_mm: MultiMesh
var _arrow_mmi: MultiMeshInstance3D
var _n := 0


## 每種武器配置的圖集（索引 = UnitDefs 編號；沒用到的配置是 null，不合成），依 GameConfig.art_mode 決定
var _arts: Array[SoldierArt] = []


func setup(bm: BattleManager) -> void:
	_n = bm.count
	_gone = PackedByteArray()
	_culled = PackedByteArray()
	_phase = PackedFloat32Array()
	_last_now = 0.0
	_arts.clear()
	_arts.resize(UnitDefs.count())
	for i in bm.count:
		var l := bm.lo[i]
		if _arts[l] == null:
			_arts[l] = SoldierArt.for_loadout(l)
	_create(bm)
	_setup_shadows(_n)
	_setup_arrows()
	_setup_shields(bm)


## 1 = 屍體已消失、已隱藏，之後每幀直接跳過
var _gone := PackedByteArray()
var _shadow_buf := PackedFloat32Array()
var _culled := PackedByteArray()        # 1 = 在鏡頭後方、已隱藏
var _phase := PackedFloat32Array()      # 每個士兵的走路步伐相位（秒）
var _last_now := 0.0


func _create(_bm: BattleManager) -> void:
	pass


## frame：列*8+欄；flash：受擊閃白 0..1；dark：倒地變暗 0..1
func _draw_soldier(_i: int, _p: Vector3, _frame: int, _flip: bool, _flash: float, _dark: float, _visible: bool) -> void:
	pass


func _end_frame() -> void:
	pass


func render(bm: BattleManager, cam: Camera3D, frac: float) -> void:
	if cam == null or bm.count != _n:
		return
	var cam_basis := cam.global_basis
	var dir_count := GameConfig.direction_count()
	var mirror := GameConfig.mirror_enabled()
	var now := bm.battle_time
	# 陰影緩衝區自己保留一份（讀 MultiMesh.buffer 會向繪圖伺服器要資料，很慢）
	var shadow_buf := _shadow_buf
	_shadow_buf = PackedFloat32Array()      # 暫時放掉成員的參照，寫入時才不會整塊複製
	if _gone.size() != _n:
		_gone.resize(_n)
		_gone.fill(0)
	# 人多時士兵分兩組輪流更新，各組的內插比例不同（見 BattleManager.interp_fraction）
	var fr0 := bm.interp_fraction(0)
	var fr1 := bm.interp_fraction(1)
	var two := bm.sim_div > 1
	var anim_dt := clampf(now - _last_now, 0.0, 0.1)
	_last_now = now
	if _phase.size() != _n:
		_phase.resize(_n)
		for k in _n:
			_phase[k] = k * 0.37
	# 鏡頭後方的士兵看不到：只在剛轉到後方時隱藏一次，之後跳過所有計算
	if _culled.size() != _n:
		_culled.resize(_n)
		_culled.fill(0)
	var cam_pos := cam.global_position
	var cam_fwd := -cam_basis.z
	for i in _n:
		if _gone[i] == 1:
			continue                   # 屍體已經消失：不用再算（以前每幀都會重算所有陣亡者）
		var st := bm.state[i]
		var ut := bm.utype[i]
		var p := bm.prev_pos[i].lerp(bm.pos[i], fr1 if (two and (i & 1) == 1) else fr0)
		var dead := st == BattleManager.State.DEAD
		var visible_now := not dead or (now - bm.dead_time[i]) < bm.corpse_time
		if not visible_now:
			_gone[i] = 1
			_draw_soldier(i, p, 0, false, 0.0, 1.0, false)
			shadow_buf[i * 12 + 7] = -10000.0
			continue
		if (p.x - cam_pos.x) * cam_fwd.x + (p.y - cam_pos.y) * cam_fwd.y + (p.z - cam_pos.z) * cam_fwd.z < -2.0:
			if _culled[i] == 0:
				_culled[i] = 1
				_draw_soldier(i, p, 0, false, 0.0, 0.0, false)
				shadow_buf[i * 12 + 7] = -10000.0
			continue
		_culled[i] = 0
		var dir := DirectionUtil.resolve_with(bm.facing[i], cam_basis, dir_count, mirror)
		var art: SoldierArt = _arts[bm.lo[i]]
		var anim := bm.atk_anim[i]
		var kind := SoldierArt.Kind.IDLE
		var t := now + i * 0.37
		var progress := 0.0
		var spd := 0.0
		if dead:
			kind = SoldierArt.Kind.DEAD
			t = now - bm.dead_time[i]
		elif anim > 0.0:
			# 一邊移動一邊出手：下半身（或馬）繼續走
			kind = SoldierArt.Kind.WALK_ATTACK if bm.vel[i].length() > 0.8 else SoldierArt.Kind.ATTACK
			progress = 1.0 - anim / (0.6 if ut == BattleManager.UnitType.ARCHER else 0.45)
		elif st == BattleManager.State.MOVE:
			spd = bm.vel[i].length()
			var run_at := 7.0 if ut == BattleManager.UnitType.CAVALRY else 3.6
			kind = SoldierArt.Kind.RUN if spd > run_at else SoldierArt.Kind.WALK
			# 步伐相位依實際速度累積（以前是「時間 × 速度倍率」，擠在人群裡速度忽快忽慢時動畫幀會亂跳，看起來像在急速踏步）
			_phase[i] += anim_dt * maxf(0.6, spd / (4.0 if kind == SoldierArt.Kind.RUN else 3.0))
			t = _phase[i]
		var row := art.row_for(kind, t, progress, spd)
		var flash := 1.0 if (bm.hit_flash[i] > 0.0 and not dead) else 0.0
		_draw_soldier(i, p, row * 8 + dir.x, dir.y == 1, flash, 1.0 if dead else 0.0, visible_now)
		# 腳下陰影（騎兵較大）
		var o := i * 12
		if visible_now and not dead:
			var sc := 2.2 if ut == BattleManager.UnitType.CAVALRY else 1.0
			shadow_buf[o] = sc
			shadow_buf[o + 10] = sc
			shadow_buf[o + 3] = p.x
			shadow_buf[o + 7] = p.y + 0.06
			shadow_buf[o + 11] = p.z
		else:
			shadow_buf[o + 7] = -10000.0
	_shadow_buf = shadow_buf
	if _shadow_mm and _n > 0:
		_shadow_mm.buffer = shadow_buf
	_render_arrows(bm)
	_render_shields(bm)
	_end_frame()


func _render_arrows(bm: BattleManager) -> void:
	if _arrow_mm == null or bm.arrow_state.size() != BattleManager.MAX_ARROWS:
		return
	var buf := PackedFloat32Array()
	buf.resize(BattleManager.MAX_ARROWS * 12)
	for k in BattleManager.MAX_ARROWS:
		var o := k * 12
		if bm.arrow_state[k] == 0:
			buf[o + 7] = -10000.0
			buf[o] = 1.0
			buf[o + 5] = 1.0
			buf[o + 10] = 1.0
			continue
		var v := bm.arrow_vel[k]
		var z := v.normalized() if v.length_squared() > 0.0001 else Vector3.FORWARD
		var x := Vector3.UP.cross(z)
		x = x.normalized() if x.length_squared() > 0.0001 else Vector3.RIGHT
		var y := z.cross(x)
		var p := bm.arrow_pos[k]
		# MultiMesh 緩衝區是 3x4 列主序：每列 = (basis 各軸的同一分量, origin 分量)
		buf[o] = x.x; buf[o + 1] = y.x; buf[o + 2] = z.x; buf[o + 3] = p.x
		buf[o + 4] = x.y; buf[o + 5] = y.y; buf[o + 6] = z.y; buf[o + 7] = p.y
		buf[o + 8] = x.z; buf[o + 9] = y.z; buf[o + 10] = z.z; buf[o + 11] = p.z
	_arrow_mm.buffer = buf


## 舉盾的佔位畫面：在舉盾的士兵身前畫一塊陣營色（較暗）的方板，朝舉盾方向。之後有舉盾姿勢圖再換掉。
## 只走訪 BattleManager.guard_list（正在舉盾的人），沒人舉盾時幾乎不花時間。
var _shield_mm: MultiMesh
var _shield_mmi: MultiMeshInstance3D
var _shield_buf := PackedFloat32Array()
var _shield_shown := 0
var _has_shield := PackedByteArray()
var _shield_cols: Array[Color] = []


func _setup_shields(bm: BattleManager) -> void:
	if _shield_mmi:
		_shield_mmi.queue_free()
	_has_shield.resize(UnitDefs.count())
	for k in UnitDefs.count():
		_has_shield[k] = 1 if UnitDefs.get_def(k)["shield"] else 0
	_shield_cols = [TEAM_COLORS[0].darkened(0.35), TEAM_COLORS[1].darkened(0.35)]
	var box := BoxMesh.new()
	box.size = Vector3(0.7, 0.8, 0.08)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box.material = mat
	_shield_mm = MultiMesh.new()
	_shield_mm.transform_format = MultiMesh.TRANSFORM_3D
	_shield_mm.use_colors = true
	_shield_mm.mesh = box
	_shield_mm.instance_count = maxi(bm.count, 1)
	_shield_mm.visible_instance_count = 0
	_shield_buf = PackedFloat32Array()
	_shield_buf.resize(maxi(bm.count, 1) * 16)
	_shield_shown = 0
	_shield_mmi = MultiMeshInstance3D.new()
	_shield_mmi.name = "RaisedShields"
	_shield_mmi.multimesh = _shield_mm
	_shield_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shield_mmi.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 150, 800))
	add_child(_shield_mmi)


func _render_shields(bm: BattleManager) -> void:
	if _shield_mm == null or bm.guard.size() != bm.count:
		return
	var fr0 := bm.interp_fraction(0)
	var fr1 := bm.interp_fraction(1)
	var two := bm.sim_div > 1
	var buf := _shield_buf
	_shield_buf = PackedFloat32Array()      # 暫時放掉成員的參照，寫入時才不會整塊複製
	var k := 0
	for i in bm.guard_list:
		var g := bm.guard[i]
		if g.y <= 0.0 or bm.state[i] == BattleManager.State.DEAD or bm.atk_anim[i] > 0.0 or _has_shield[bm.lo[i]] == 0:
			continue
		var z := Vector3(g.x, 0.0, g.z)
		if z.length_squared() < 0.01:
			continue
		z = z.normalized()
		var x := Vector3(z.z, 0.0, -z.x)        # UP × z
		var p := bm.prev_pos[i].lerp(bm.pos[i], fr1 if (two and (i & 1) == 1) else fr0)
		var cav := bm.utype[i] == BattleManager.UnitType.CAVALRY
		var c := p + z * (0.45 if cav else 0.32)
		c.y += 1.85 if cav else 1.05
		var o := k * 16
		buf[o] = x.x; buf[o + 1] = 0.0; buf[o + 2] = z.x; buf[o + 3] = c.x
		buf[o + 4] = 0.0; buf[o + 5] = 1.0; buf[o + 6] = 0.0; buf[o + 7] = c.y
		buf[o + 8] = x.z; buf[o + 9] = 0.0; buf[o + 10] = z.z; buf[o + 11] = c.z
		var col: Color = _shield_cols[bm.team[i]]
		buf[o + 12] = col.r; buf[o + 13] = col.g; buf[o + 14] = col.b; buf[o + 15] = 1.0
		k += 1
	_shield_buf = buf
	if k > 0:
		_shield_mm.buffer = buf
	if k != _shield_shown:
		_shield_mm.visible_instance_count = k
		_shield_shown = k


func _setup_arrows() -> void:
	if _arrow_mmi:
		_arrow_mmi.queue_free()
	var box := BoxMesh.new()
	box.size = Vector3(0.05, 0.05, 0.8)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.25, 0.15)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box.material = mat
	_arrow_mm = MultiMesh.new()
	_arrow_mm.transform_format = MultiMesh.TRANSFORM_3D
	_arrow_mm.mesh = box
	_arrow_mm.instance_count = BattleManager.MAX_ARROWS
	_arrow_mmi = MultiMeshInstance3D.new()
	_arrow_mmi.name = "Arrows"
	_arrow_mmi.multimesh = _arrow_mm
	_arrow_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arrow_mmi.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 150, 400))
	add_child(_arrow_mmi)


func _setup_shadows(n: int) -> void:
	if _shadow_mmi:
		_shadow_mmi.queue_free()
	var plane := PlaneMesh.new()
	plane.size = Vector2(0.95, 0.95)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = PlaceholderArt.blob_shadow()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	plane.material = mat
	_shadow_mm = MultiMesh.new()
	_shadow_mm.transform_format = MultiMesh.TRANSFORM_3D
	_shadow_mm.mesh = plane
	_shadow_mm.instance_count = n
	var buf := PackedFloat32Array()
	buf.resize(n * 12)
	for i in n:
		var o := i * 12
		buf[o] = 1.0
		buf[o + 5] = 1.0
		buf[o + 10] = 1.0
		buf[o + 7] = -10000.0
	_shadow_buf = buf
	if n > 0:
		_shadow_mm.buffer = buf
	_shadow_mmi = MultiMeshInstance3D.new()
	_shadow_mmi.name = "SoldierShadows"
	_shadow_mmi.multimesh = _shadow_mm
	_shadow_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow_mmi.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 100, 400))
	add_child(_shadow_mmi)
