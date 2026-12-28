class_name MultiMeshSoldierRenderer
extends SoldierRenderer
## 實作 B：每種武器配置一個 MultiMesh（用到幾種就幾次 draw call），幀、翻轉、閃白、變暗放在每實例的自訂資料，
## 陣營色放在實例顏色，由 soldier_billboard.gdshader 在 GPU 上做 Billboard、切幀與調色盤交換。
## 所有士兵的實例資料放在同一塊 PackedFloat32Array（_all），每幀寫完後再切成各 MultiMesh 的緩衝區。
## （以前每種配置各一塊、放在 Array 裡，每寫一個士兵都會觸發整塊複製，人多時很慢。）

const STRIDE := 20      # 12（transform）+ 4（color）+ 4（custom）

var _mms: Array[MultiMesh] = []
var _all := PackedFloat32Array()        # 全部士兵的實例資料，依配置分段
var _range := PackedInt32Array()        # 配置 k 在 _all 的 [起點, 終點)：_range[2k], _range[2k+1]
var _off := PackedInt32Array()          # 士兵 i 在 _all 的起點
var _mats: Array[ShaderMaterial] = []
var _mmis: Array[MultiMeshInstance3D] = []
var _kind := PackedInt32Array()          # 士兵 i 屬於哪個 MultiMesh
var _slot := PackedInt32Array()         # 士兵 i 在該 MultiMesh 的實例編號


func _create(bm: BattleManager) -> void:
	for m in _mmis:
		m.queue_free()
	_mmis.clear()
	_mms.clear()
	_mats.clear()
	HdAtlas.load_pending()
	var counts := _assign_slots(bm)
	_fill_instances(bm, counts)
	var shader: Shader = load("res://shaders/soldier_billboard.gdshader")
	for ut in UnitDefs.count():
		var art: SoldierArt = _arts[ut]
		if art == null:
			# 沒用到的配置：放一個空的佔位，讓索引對齊
			_mms.append(null)
			_mats.append(null)
			continue
		var frame := art.frame
		var quad := QuadMesh.new()
		quad.size = Vector2(frame) * art.pixel_size
		# 原點（腳底）不一定在幀底部：預渲染圖腳下有留邊
		var below := (frame.y - art.origin.y) * art.pixel_size if art.origin.x >= 0.0 else 0.0
		quad.center_offset = Vector3(0, quad.size.y * 0.5 - below, 0)
		var mat: ShaderMaterial
		if art.hd:
			# 新美術：每格大小不同，由著色器查表決定紙片多大
			quad = QuadMesh.new()
			mat = art.hd.material("res://shaders/soldier_hd.gdshader")
		else:
			mat = ShaderMaterial.new()
			mat.shader = shader
			mat.set_shader_parameter("atlas", art.shader_atlas())
			mat.set_shader_parameter("grid", Vector2(8, art.rows))
			mat.set_shader_parameter("alpha_team_mask", art.baked)
			mat.set_shader_parameter("pitch_comp", GameConfig.pitch_compensation)
		_set_ladder_params(mat, bm)
		quad.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = quad
		mm.instance_count = counts[ut]
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Soldiers_%d" % ut
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if art.hd:
			HdAtlas.register_caster(mmi)
		mmi.layers = 1 << (LayeredActorVisual.SPRITE_LAYER - 1)
		# Billboard 在著色器中旋轉，引擎算不到真正範圍，直接給整個戰場大小避免被裁掉
		mmi.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 100, 400))
		add_child(mmi)
		_mms.append(mm)
		_mats.append(mat)
		_mmis.append(mmi)


## 每個士兵屬於哪個 MultiMesh、排第幾個；回傳各配置的人數
func _assign_slots(bm: BattleManager) -> PackedInt32Array:
	var counts := PackedInt32Array()
	counts.resize(UnitDefs.count())
	_kind.resize(bm.count)
	_slot.resize(bm.count)
	for i in bm.count:
		var l := bm.lo[i]
		_kind[i] = l
		_slot[i] = counts[l]
		counts[l] += 1
	return counts


## GDScript 版的實例資料（_all）依目前的分配重排；陣營色是固定的，這裡就寫進實例顏色
func _fill_instances(bm: BattleManager, counts: PackedInt32Array) -> void:
	_range.resize(counts.size() * 2)
	var start := 0
	for k in counts.size():
		_range[k * 2] = start * STRIDE
		start += counts[k]
		_range[k * 2 + 1] = start * STRIDE
	_all = PackedFloat32Array()
	_all.resize(start * STRIDE)
	_off.resize(bm.count)
	for i in bm.count:
		var o := _range[_kind[i] * 2] + _slot[i] * STRIDE
		_off[i] = o
		_all[o] = 1.0
		_all[o + 5] = 1.0
		_all[o + 10] = 1.0
		_all[o + 7] = -10000.0
		var c: Color = TEAM_COLORS[bm.team[i]]
		_all[o + 12] = c.r
		_all[o + 13] = c.g
		_all[o + 14] = c.b
		_all[o + 15] = 1.0


## 攻城戰：雲梯位置交給著色器，爬梯的人深度放在梯面靠鏡頭那側，梯子才不會蓋住人（見 soldier_billboard.gdshader）
static func _set_ladder_params(mat: ShaderMaterial, bm: BattleManager) -> void:
	var sg: SiegeMap = bm.siege
	mat.set_shader_parameter("ladder_on", sg != null)
	if sg == null:
		return
	var lz := Vector4(1e9, 1e9, 1e9, 1e9)
	for k in mini(sg.lay.ladder_z.size(), SiegeLayout.MAX_LADDERS):
		if not sg.belfry[k]:            # 攻城塔裡的人本來就該被塔身遮住
			lz[k] = sg.lay.ladder_z[k]
	mat.set_shader_parameter("ladder_z", lz)
	mat.set_shader_parameter("ladder_geo", Vector4(sg.lay.ladder_foot_x(), sg.lay.wall_x0, sg.base_y, sg.lay.wall_h))


func _draw_soldier(i: int, p: Vector3, frame: int, flip: bool, flash: float, dark: float, vis: bool) -> void:
	var o := _off[i]
	_all[o + 3] = p.x
	_all[o + 7] = p.y if vis else -10000.0
	_all[o + 11] = p.z
	_all[o + 16] = float(frame)
	_all[o + 17] = 1.0 if flip else 0.0
	_all[o + 18] = flash
	_all[o + 19] = dark


func _end_frame() -> void:
	for k in _mms.size():
		if _mms[k] == null:
			continue
		_mats[k].set_shader_parameter("full_billboard", GameConfig.use_full_billboard())
		if _mms[k].instance_count > 0:
			_mms[k].buffer = _all.slice(_range[k * 2], _range[k * 2 + 1])


# ---------------------------------------------------------------------------
# C++ 戰場運算引擎（BattleSim）：整個迴圈在 C++ 裡跑，直接把緩衝區交給繪圖伺服器。
# 算法與上面的 GDScript 版逐值相同；--sim=gd 走 GDScript 版，--sim=check 兩版都跑並比對。
# ---------------------------------------------------------------------------
var _native: Object = null
var _check_frames := 0
var _check_bad := 0
var _check_max := 0.0
var _rids: Array[RID] = []
var _anim := PackedFloat64Array()       # 各配置的動作表（SoldierArt.anim_table），圖集不變就不用重算


func setup(bm: BattleManager) -> void:
	super.setup(bm)
	_native = bm.native
	if _native == null:
		return
	_rids.clear()
	_anim = PackedFloat64Array()
	var empty := PackedFloat64Array()
	empty.resize(44)
	for k in UnitDefs.count():
		_rids.append(_mms[k].get_rid() if _mms[k] != null else RID())
		_anim.append_array(_arts[k].anim_table() if _arts[k] != null else empty)
	_native_setup(bm)


func _native_setup(bm: BattleManager) -> void:
	var consts := PackedInt32Array([BattleManager.State.MOVE, BattleManager.State.DEAD,
		BattleManager.UnitType.ARCHER, BattleManager.UnitType.CAVALRY,
		PlaceholderArt.ROW_IDLE, PlaceholderArt.ROW_WALK, PlaceholderArt.ROW_ATTACK, PlaceholderArt.ROW_DEAD])
	_native.call("render_setup", bm.lo, bm.team, PackedColorArray(TEAM_COLORS), _rids, _anim, consts,
		_shadow_mm.get_rid(), _arrow_mm.get_rid(), BattleManager.MAX_ARROWS)


## 有人盾破、落馬、換武器：只重新分配實例，網格、材質、節點都沿用。
## （以前整個重建，剛交戰時一秒發生幾十次、每次十幾毫秒，畫面會掉到 40～50 FPS，2026-12-22 修）
func relayout(bm: BattleManager) -> void:
	if bm.count != _n or _mms.size() != UnitDefs.count():
		setup(bm)
		return
	for l in bm.lo:
		if _mms[l] == null:
			setup(bm)                    # 換成開場沒準備圖集的配置：整個重建
			return
	_reset_frame_state()
	var counts := _assign_slots(bm)
	for k in _mms.size():
		if _mms[k] != null and _mms[k].instance_count != counts[k]:
			_mms[k].instance_count = counts[k]
	if _native == null or GameConfig.sim_backend == GameConfig.SimBackend.CHECK:
		_fill_instances(bm, counts)
		_shadow_buf = _blank_shadows(_n)
	if _native != null:
		_native_setup(bm)


func render(bm: BattleManager, cam: Camera3D, frac: float) -> void:
	if _native == null or cam == null or bm.count != _n:
		super.render(bm, cam, frac)
		return
	var check := GameConfig.sim_backend == GameConfig.SimBackend.CHECK
	skill_overrides = not check          # 比對模式不畫技能動作（只在 GDScript 版畫會被當成不一致）
	if check:
		super.render(bm, cam, frac)
	var b := cam.global_basis
	var cp := cam.global_position
	var params := PackedFloat64Array([bm.battle_time, bm.interp_fraction(0), bm.interp_fraction(1),
		1.0 if bm.sim_div > 1 else 0.0, bm.corpse_time, cp.x, cp.y, cp.z, b.x.x, b.x.y, b.x.z, b.z.x, b.z.y, b.z.z,
		float(GameConfig.direction_count()), 1.0 if GameConfig.mirror_enabled() else 0.0])
	# 一次呼叫處理全部士兵：陣列整塊傳進去（參照計數，不複製資料），C++ 填好緩衝區後直接交給繪圖伺服器
	_native.call("render_frame", bm.pos, bm.prev_pos, bm.facing, bm.vel, bm.state, bm.utype, bm.atk_anim,
		bm.hit_flash, bm.dead_time, bm.guard, params, not check)
	_native.call("render_arrows", bm.arrow_pos, bm.arrow_vel, bm.arrow_state, not check, bm.arrow_scale())
	if not check:
		_axes.render(bm)
	if check:
		_compare_native()
		return
	_fix.clear()
	_apply_skill_native(bm, cam)
	_apply_couch_native(bm, cam)
	_flush_fix()
	_render_corpses(bm, cam)
	_render_loose(bm, cam)
	var fb := GameConfig.use_full_billboard()
	for k in _mms.size():
		if _mms[k] != null:
			_mats[k].set_shader_parameter("full_billboard", fb)


## 要單獨改寫幀的士兵：配置編號 → [實例編號, 幀, 翻轉, 閃白, …]
var _fix := {}


func _fix_frame(i: int, frame: float, flip: float, flash: float) -> void:
	var k := _kind[i]
	if not _fix.has(k):
		_fix[k] = []
	(_fix[k] as Array).append_array([_slot[i], frame, flip, flash])


## 改好的整塊再送一次。不能用 multimesh_instance_set_custom_data：
## 它會先向顯示卡讀回整塊資料，每次重新分配後都要等顯示卡一次
func _flush_fix() -> void:
	for k: int in _fix:
		var buf: PackedFloat32Array = _native.call("get_render_buffer", k)
		var list: Array = _fix[k]
		for j in range(0, list.size(), 4):
			var o: int = list[j] * STRIDE + 16
			buf[o] = list[j + 1]
			buf[o + 1] = list[j + 2]
			buf[o + 2] = list[j + 3]
			buf[o + 3] = 0.0
		RenderingServer.multimesh_set_buffer(_rids[k], buf)


## C++ 已經把整塊緩衝區交給繪圖伺服器：正在放技能的電腦主將（通常只有 0～2 人）再單獨改寫那一個實例的幀
func _apply_skill_native(bm: BattleManager, cam: Camera3D) -> void:
	if bm.skill_anim.is_empty():
		return
	var b := cam.global_basis
	var now := bm.battle_time
	for i in bm.skill_anim.keys():
		if i >= _n or _mms[_kind[i]] == null:
			bm.skill_anim.erase(i)
			continue
		var row := _skill_row(bm, i, _arts[bm.lo[i]], now)
		if row < 0:
			continue
		var dir := DirectionUtil.resolve_with(bm.facing[i], b, GameConfig.direction_count(), GameConfig.mirror_enabled())
		var flash := 1.0 if bm.hit_flash[i] > 0.0 else 0.0
		_fix_frame(i, float(row * 8 + dir.x), 1.0 if dir.y == 1 else 0.0, flash)


var _couch_phase := {}               # 平舉中的騎兵 → 步伐相位
var _couch_last := 0.0


## 平舉騎槍衝刺中的騎兵（同時通常幾個到幾十個）：C++ 畫的是一般奔馳，這裡單獨改寫成平舉的幀
func _apply_couch_native(bm: BattleManager, cam: Camera3D) -> void:
	if bm.couch_vis.is_empty():
		return
	var b := cam.global_basis
	var dt := clampf(bm.battle_time - _couch_last, 0.0, 0.1)
	_couch_last = bm.battle_time
	for i in bm.couch_vis.keys():
		if i >= _n or _mms[_kind[i]] == null or bm.state[i] == BattleManager.State.DEAD or bm.atk_anim[i] > 0.0:
			continue
		# 步伐相位跟一般奔馳同一套（依速度累積），平舉時腳步才不會突然變慢
		var ph: float = _couch_phase.get(i, i * 0.37) + dt * maxf(0.6, bm.vel[i].length() / 4.0)
		_couch_phase[i] = ph
		var row: int = _arts[bm.lo[i]].couch_row(ph)
		if row < 0:
			continue
		var dir := DirectionUtil.resolve_with(bm.facing[i], b, GameConfig.direction_count(), GameConfig.mirror_enabled())
		var flash := 1.0 if bm.hit_flash[i] > 0.0 else 0.0
		_fix_frame(i, float(row * 8 + dir.x), 1.0 if dir.y == 1 else 0.0, flash)


## --sim=check：GDScript 版與 C++ 版的緩衝區逐值比對，每 60 幀印一次累計結果
func _compare_native() -> void:
	var bad := 0
	var mx := 0.0
	var pairs: Array = []
	for k in _mms.size():
		if _mms[k] != null and _mms[k].instance_count > 0:
			pairs.append([_all.slice(_range[k * 2], _range[k * 2 + 1]), _native.call("get_render_buffer", k)])
	pairs.append([_shadow_buf, _native.call("get_shadow_buffer")])
	var ab := _arrow_mm.buffer          # headless 模式讀不到繪圖伺服器的資料（空的），就不比箭矢
	if ab.size() > 0:
		pairs.append([ab, _native.call("get_arrow_buffer")])
	for pr in pairs:
		var a: PackedFloat32Array = pr[0]
		var c: PackedFloat32Array = pr[1]
		if a.size() != c.size():
			bad += maxi(a.size(), c.size())
			continue
		for j in a.size():
			var d := absf(a[j] - c[j])
			if d > 0.0:
				bad += 1
				mx = maxf(mx, d)
	_check_frames += 1
	_check_bad += bad
	_check_max = maxf(_check_max, mx)
	if _check_frames % 60 == 0:
		print("[sim-check] 已比對 %d 幀　不一致的數值 %d 個　最大差異 %s" % [_check_frames, _check_bad, str(_check_max)])
