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
var _axes: ThrowingAxeRenderer
var _n := 0


## 每種武器配置的圖集（索引 = UnitDefs 編號；沒用到的配置是 null，不合成），依 GameConfig.art_mode 決定
var _arts: Array[SoldierArt] = []


func setup(bm: BattleManager) -> void:
	_n = bm.count
	_reset_frame_state()
	_arts.clear()
	_arts.resize(UnitDefs.count())
	var used := {}
	for i in bm.count:
		used[bm.lo[i]] = true
	for l: int in with_swaps(used.keys(), bm._shields_on):
		_arts[l] = SoldierArt.for_loadout(l)
	_create(bm)
	if _n > 0:                             # 開場先建一次空的畫面：那時放掉，預讀好的圖與上一場的圖就白讀了
		SoldierArt.release_unused(_arts)
	_setup_shadows(_n)
	_setup_arrows()


## 這些配置加上戰鬥中可能換成的配置，圖集都要先準備好（第一次換時才準備會卡一下）：騎槍 ⇄ 近戰武器、落馬（下馬）、彈藥用完、盾破。
## 換過的還會再換（例：換劍的騎士盾破後落馬），所以一路找到沒有新的為止
static func with_swaps(loadouts: Array, shields: bool) -> Array:
	var next: Array[String] = ["alt", "dismount", "spent"]
	if shields:
		next.append("broken")
	var out := loadouts.duplicate()
	var k := 0
	while k < out.size():
		var d := UnitDefs.get_def(out[k])
		k += 1
		for key in next:
			var to: int = d[key]
			if to >= 0 and not out.has(to):
				out.append(to)
	return out


func _reset_frame_state() -> void:
	_gone = PackedByteArray()
	_culled = PackedByteArray()
	_phase = PackedFloat32Array()
	_last_now = 0.0


## 有士兵中途換了武器配置（落馬、盾破、換武器）：重新分配圖集。預設整個重建；
## MultiMesh 版沿用網格與材質只重排，Sprite3D 版只換那幾個人的圖
func relayout(bm: BattleManager) -> void:
	setup(bm)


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
	var has_guard := bm.guard.size() == _n
	var skill_map: Dictionary = bm.skill_anim
	var has_skill := skill_overrides and not skill_map.is_empty()
	var couch_map: Dictionary = bm.couch_vis
	var has_couch := skill_overrides and not couch_map.is_empty()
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
		var art: SoldierArt = _arts[bm.lo[i]]
		var anim := bm.atk_anim[i]
		# 舉盾中（沒在出手）：畫士兵原本的盾舉在身前的姿勢，身體轉向舉盾方向（盾朝著箭／騎兵／盾牆正面）
		# 騎兵只舉盾、馬身不轉：不然馬會朝著射手、身體卻往別的方向跑（2026-12-30）
		var guarding := false
		var look := bm.facing[i]
		if has_guard and not dead and anim <= 0.0 and art.has_guard():
			var g := bm.guard[i]
			if g.y > 0.0 and g.x * g.x + g.z * g.z > 0.01:
				guarding = true
				if ut != BattleManager.UnitType.CAVALRY:
					look = Vector3(g.x, 0.0, g.z)
		var dir := DirectionUtil.resolve_with(look, cam_basis, dir_count, mirror)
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
			progress = 1.0 - anim / (art.atk_len if art.atk_len > 0.0 else (0.6 if ut == BattleManager.UnitType.ARCHER else 0.45))
		elif st == BattleManager.State.MOVE:
			spd = bm.vel[i].length()
			var run_at := 7.0 if ut == BattleManager.UnitType.CAVALRY else 3.6
			kind = SoldierArt.Kind.RUN if spd > run_at else SoldierArt.Kind.WALK
			# 步伐相位依實際速度累積（以前是「時間 × 速度倍率」，擠在人群裡速度忽快忽慢時動畫幀會亂跳，看起來像在急速踏步）
			_phase[i] += anim_dt * maxf(0.6, spd / (4.0 if kind == SoldierArt.Kind.RUN else 3.0))
			t = _phase[i]
			if guarding:
				kind = SoldierArt.Kind.GUARD_RUN if kind == SoldierArt.Kind.RUN else SoldierArt.Kind.GUARD_WALK
		elif guarding:
			kind = SoldierArt.Kind.GUARD
		var row: int
		if kind == SoldierArt.Kind.WALK_ATTACK and art.baked and int(art.legs[0]) > 0:
			spd = bm.vel[i].length()
			var fast := spd > 7.0
			_phase[i] += anim_dt * maxf(0.6, spd / (4.0 if fast else 3.0))
			row = art.ride_attack_row(progress, _phase[i], fast)
		else:
			row = art.row_for(kind, t, progress, spd)
		# 平舉騎槍衝刺中的騎兵：槍夾在腋下放平（身體朝著衝的方向）
		if has_couch and not dead and anim <= 0.0 and couch_map.has(i):
			var cr := art.couch_row(t)
			if cr >= 0:
				row = cr
				dir = DirectionUtil.resolve_with(bm.facing[i], cam_basis, dir_count, mirror)
		if has_skill and not dead and skill_map.has(i):
			var sr := _skill_row(bm, i, art, now)
			if sr >= 0:
				row = sr
				dir = DirectionUtil.resolve_with(bm.facing[i], cam_basis, dir_count, mirror)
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
	_axes.render(bm)
	_render_corpses(bm, cam)
	_render_loose(bm, cam)
	_end_frame()


# ---------------------------------------------------------------------------
# 指揮官技能動作（電腦主將放戰吼／猛擊）：只有畫面，那一個士兵改畫技能的圖
# ---------------------------------------------------------------------------
const SKILL_ANIM_LEN := {&"warcry": 1.2, &"slam": 0.6, &"fall": BattleManager.HORSE_KNOCKDOWN}
## false = 不畫技能動作（--sim=check 時 GDScript 版與 C++ 版的緩衝區要逐值相同）
var skill_overrides := true


## 士兵 i 這一幀的技能動作列；播完或沒有圖回傳 -1（播完會從清單移除）
func _skill_row(bm: BattleManager, i: int, art: SoldierArt, now: float) -> int:
	var e: Array = bm.skill_anim[i]
	var len: float = SKILL_ANIM_LEN.get(e[0], 0.0)
	var el := now - float(e[1])
	if el < 0.0 or el >= len or bm.state[i] == BattleManager.State.DEAD:
		bm.skill_anim.erase(i)
		return -1
	return art.skill_row(String(e[0]), bm.vel[i].length() > 0.8, el / len)


# ---------------------------------------------------------------------------
# 死掉的馬：騎兵的馬被打死（落馬）時留在原地，播倒地動作（前腳跪下、往側面翻倒），之後變暗當屍體，
# 跟士兵屍體一樣 corpse_time 秒後消失。只有畫面（預渲染圖才有；佔位圖不畫）。
# 2026-12-19：坐騎有不同造型（馬、馴鹿、雪鹿，TroopDefs.HORSES 的 art），每種造型一組 MultiMesh（各自的圖集），
# 馬屍與空馬記著自己是哪一組。
# ---------------------------------------------------------------------------
const MAX_HORSE_CORPSES := 256
const HORSE_FALL_TIME := 0.9            # 倒地動作長度（烘焙設定 horse death）
## 造型名 → MountGroup；不能畫的造型（沒有預渲染圖）存 null
var _mount_groups: Dictionary = {}
var _c_pos := PackedVector3Array()
var _c_face := PackedVector3Array()
var _c_team := PackedByteArray()
var _c_t := PackedFloat32Array()
var _c_art := PackedStringArray()       # 這具馬屍用哪一組造型
var _c_next := 0
var _c_last_now := 0.0


class MountGroup:
	var bs: BakedSpriteSet
	var corpse_mm: MultiMesh
	var corpse_mat: ShaderMaterial
	var corpse_buf := PackedFloat32Array()
	var loose_mm: MultiMesh
	var loose_buf := PackedFloat32Array()
	var has_graze := false


## horse_id：TroopDefs.HORSES 的 id（"" = 一般戰馬）
func add_horse_corpse(p: Vector3, face: Vector3, team_id: int, now: float, horse_id := "") -> void:
	var art := TroopDefs.mount_art(horse_id)
	if _mount_group(art) == null:
		art = "horse"
		if _mount_group(art) == null:
			return
	var k := _c_next
	_c_next = (_c_next + 1) % MAX_HORSE_CORPSES
	_c_pos[k] = p
	var f := Vector3(face.x, 0.0, face.z)
	_c_face[k] = f.normalized() if f.length_squared() > 0.0001 else Vector3.FORWARD
	_c_team[k] = team_id
	_c_t[k] = now
	_c_art[k] = art


static func _hidden_buf(n: int) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	buf.resize(n * 20)
	for k in n:
		var o := k * 20
		buf[o] = 1.0
		buf[o + 5] = 1.0
		buf[o + 10] = 1.0
		buf[o + 7] = -10000.0
	return buf


## 某種造型第一次用到時才建立（沒有那套預渲染圖或沒有倒地動作時回傳 null）
func _mount_group(art: String) -> MountGroup:
	if _mount_groups.has(art):
		return _mount_groups[art]
	var bs := GameConfig.baked_set(art)
	if bs == null or not bs.has_action("death"):
		_mount_groups[art] = null
		return null
	if _c_t.is_empty():
		_c_pos.resize(MAX_HORSE_CORPSES)
		_c_face.resize(MAX_HORSE_CORPSES)
		_c_team.resize(MAX_HORSE_CORPSES)
		_c_t.resize(MAX_HORSE_CORPSES)
		_c_t.fill(-1e9)
		_c_art.resize(MAX_HORSE_CORPSES)
	var g := MountGroup.new()
	g.bs = bs
	g.has_graze = bs.has_action("graze")
	if bs.hd:
		var hd_mat := bs.hd_atlas("horse").material("res://shaders/soldier_hd.gdshader")
		var hd_quad := QuadMesh.new()
		hd_quad.material = hd_mat
		_finish_mount_group(g, art, hd_quad, hd_mat)
		return g
	# 陣營色遮罩編在透明度（0.75 = 乘陣營色），跟士兵 MultiMesh 同一個著色器
	var img: Image = bs._image(bs.layers["horse"]["image"]).duplicate()
	var mask: Image = bs._image(bs.layers["horse"]["team_mask"]) if bs.layers["horse"].has("team_mask") else null
	if mask:
		var data := img.get_data()
		var md := mask.get_data()
		for i in md.size():
			if md[i] > 127 and data[i * 4 + 3] > 0:
				data[i * 4 + 3] = 191
		img = Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, data)
	var quad := QuadMesh.new()
	quad.size = Vector2(bs.frame_size) * bs.pixel_size
	var below := (bs.frame_size.y - bs.origin.y) * bs.pixel_size
	quad.center_offset = Vector3(0, quad.size.y * 0.5 - below, 0)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/soldier_billboard.gdshader")
	mat.set_shader_parameter("atlas", ImageTexture.create_from_image(img))
	mat.set_shader_parameter("grid", Vector2(8, bs.rows))
	mat.set_shader_parameter("alpha_team_mask", true)
	mat.set_shader_parameter("pitch_comp", GameConfig.pitch_compensation)
	quad.material = mat
	_finish_mount_group(g, art, quad, mat)
	return g


func _finish_mount_group(g: MountGroup, art: String, quad: QuadMesh, mat: ShaderMaterial) -> void:
	g.corpse_mat = mat
	# 一建立就先把「全部藏起來」的緩衝區送出去：沒送的話實例都在地圖正中央 (0,0,0)，
	# 著色器的看板只看位置不看縮放 → 空馬比馬屍先出現時，地圖中央會疊出一大團破圖（2026-12-07 修）
	g.corpse_buf = _hidden_buf(MAX_HORSE_CORPSES)
	g.corpse_mm = _make_mount_mm(quad, MAX_HORSE_CORPSES, g.corpse_buf, "HorseCorpses_" + art)
	# 空馬（騎士陣亡、馬還活著）：同一張圖集與材質，另一個 MultiMesh
	g.loose_buf = _hidden_buf(LooseHorses.MAX)
	g.loose_mm = _make_mount_mm(quad, LooseHorses.MAX, g.loose_buf, "LooseHorses_" + art)
	_mount_groups[art] = g


func _make_mount_mm(quad: QuadMesh, n: int, buf: PackedFloat32Array, node_name: String) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = n
	mm.buffer = buf
	var mi := MultiMeshInstance3D.new()
	mi.name = node_name
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if GameConfig.hd_units():
		HdAtlas.register_caster(mi)
	mi.layers = 1 << (LayeredActorVisual.SPRITE_LAYER - 1)
	mi.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 150, 800))
	add_child(mi)
	return mm


func _render_corpses(bm: BattleManager, cam: Camera3D) -> void:
	if _c_t.is_empty():
		return
	var now := bm.battle_time
	if now + 1.0 < _c_last_now:
		_c_t.fill(-1e9)            # 新的一場（時間歸零）：清掉上一場的馬屍
	_c_last_now = now
	var b := cam.global_basis
	var dc := GameConfig.direction_count()
	var mirror := GameConfig.mirror_enabled()
	for art in _mount_groups:
		var g: MountGroup = _mount_groups[art]
		if g == null:
			continue
		var buf := g.corpse_buf
		g.corpse_buf = PackedFloat32Array()
		var any := false
		for k in MAX_HORSE_CORPSES:
			var o := k * 20
			var el := now - _c_t[k]
			if el < 0.0 or el > bm.corpse_time or _c_art[k] != art:
				if buf[o + 7] > -9999.0:
					buf[o + 7] = -10000.0
					any = true
				continue
			any = true
			var p := _c_pos[k]
			var dir := DirectionUtil.resolve_with(_c_face[k], b, dc, mirror)
			var c: Color = TEAM_COLORS[clampi(_c_team[k], 0, 1)]
			buf[o + 3] = p.x
			buf[o + 7] = p.y
			buf[o + 11] = p.z
			buf[o + 12] = c.r
			buf[o + 13] = c.g
			buf[o + 14] = c.b
			buf[o + 15] = 1.0
			buf[o + 16] = float(g.bs.row_at_time("death", el) * 8 + dir.x)
			buf[o + 17] = 1.0 if dir.y == 1 else 0.0
			buf[o + 18] = 0.0
			buf[o + 19] = clampf((el - HORSE_FALL_TIME * 0.5) / HORSE_FALL_TIME, 0.0, 1.0)
		g.corpse_buf = buf
		if any:
			g.corpse_mm.buffer = buf
		g.corpse_mat.set_shader_parameter("full_billboard", GameConfig.use_full_billboard())


# ---------------------------------------------------------------------------
# 空馬（LooseHorses）：受驚狂奔、閒晃、低頭吃草。只有畫面（預渲染圖才有；佔位圖不畫）
# ---------------------------------------------------------------------------
var _loose_shown := false


func _render_loose(bm: BattleManager, cam: Camera3D) -> void:
	var lh := bm.loose
	if lh == null or (lh.active == 0 and not _loose_shown):
		return
	# 先確定場上每種坐騎的那組都建好了
	var arts := PackedStringArray()
	arts.resize(LooseHorses.MAX)
	for k in LooseHorses.MAX:
		if lh.mode[k] == LooseHorses.Mode.NONE:
			continue
		var art := TroopDefs.mount_art(lh.kind[k])
		if _mount_group(art) == null:
			art = "horse"
		arts[k] = art
	var b := cam.global_basis
	var dc := GameConfig.direction_count()
	var mirror := GameConfig.mirror_enabled()
	var fr := Engine.get_physics_interpolation_fraction()
	for art in _mount_groups:
		var g: MountGroup = _mount_groups[art]
		if g == null:
			continue
		var buf := g.loose_buf
		g.loose_buf = PackedFloat32Array()
		for k in LooseHorses.MAX:
			var o := k * 20
			if lh.mode[k] == LooseHorses.Mode.NONE or arts[k] != art:
				buf[o + 7] = -10000.0
				continue
			var p := lh.prev_pos[k].lerp(lh.pos[k], fr)
			var dir := DirectionUtil.resolve_with(lh.face[k], b, dc, mirror)
			var act := lh.anim_of(k)
			if act == "graze" and not g.has_graze:
				act = "idle"
			var row := g.bs.row_at_time(act, lh.phase[k]) if act != "idle" and act != "graze" else g.bs.row_at_time(act, bm.battle_time + k * 0.37)
			var c: Color = TEAM_COLORS[clampi(lh.team[k], 0, 1)]
			buf[o + 3] = p.x
			buf[o + 7] = p.y
			buf[o + 11] = p.z
			buf[o + 12] = c.r
			buf[o + 13] = c.g
			buf[o + 14] = c.b
			buf[o + 15] = 1.0
			buf[o + 16] = float(row * 8 + dir.x)
			buf[o + 17] = 1.0 if dir.y == 1 else 0.0
			buf[o + 18] = 0.0
			buf[o + 19] = 0.0
		g.loose_buf = buf
		g.loose_mm.buffer = buf
	_loose_shown = lh.active > 0


func _render_arrows(bm: BattleManager) -> void:
	if _arrow_mm == null or bm.arrow_state.size() != BattleManager.MAX_ARROWS:
		return
	var buf := PackedFloat32Array()
	buf.resize(BattleManager.MAX_ARROWS * 12)
	var sc := bm.arrow_scale()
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
		if not sc.is_empty():
			z *= sc[k * 2]          # 弩矢短粗、投矛長（C++ render_arrows 同一套）
			x *= sc[k * 2 + 1]
			y *= sc[k * 2 + 1]
		# MultiMesh 緩衝區是 3x4 列主序：每列 = (basis 各軸的同一分量, origin 分量)
		buf[o] = x.x; buf[o + 1] = y.x; buf[o + 2] = z.x; buf[o + 3] = p.x
		buf[o + 4] = x.y; buf[o + 5] = y.y; buf[o + 6] = z.y; buf[o + 7] = p.y
		buf[o + 8] = x.z; buf[o + 9] = y.z; buf[o + 10] = z.z; buf[o + 11] = p.z
	_arrow_mm.buffer = buf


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
	if _axes == null:
		_axes = ThrowingAxeRenderer.new()
		add_child(_axes)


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
	_shadow_buf = _blank_shadows(n)
	if n > 0:
		_shadow_mm.buffer = _shadow_buf
	_shadow_mmi = MultiMeshInstance3D.new()
	_shadow_mmi.name = "SoldierShadows"
	_shadow_mmi.multimesh = _shadow_mm
	_shadow_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shadow_mmi.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 100, 400))
	add_child(_shadow_mmi)


static func _blank_shadows(n: int) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	buf.resize(n * 12)
	for i in n:
		var o := i * 12
		buf[o] = 1.0
		buf[o + 5] = 1.0
		buf[o + 10] = 1.0
		buf[o + 7] = -10000.0
	return buf
