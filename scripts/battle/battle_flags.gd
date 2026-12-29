class_name BattleFlags
extends Node3D
## 敵我與部隊辨識（只有畫面，不影響戰鬥；Leo 2026-12-23）：
## 1. 小隊旗手：每隊最高階的人裡隨機一位，同階優先 騎兵 → 步兵 → 弓兵。旗插在背後不佔手；旗手倒下，過一會由下一位接手。
##    開戰時那一方 NO_FLAG_MAX 人以內不出旗手。
## 2. 電腦主將：比較大的旗。
##    旗面 = 國家底色（TroopTree 國家檔的 flag）＋領主家徽（crests.py）＋陣營色的邊。
## 3. 敵我標記（show_markers，Tab）：點一下＝一直開著／關掉（GameConfig.markers_on，下次開遊戲沿用），按住＝暫時顯示；
##    關著的時候不顯示、不計算。
## 亂數自己一份，不動戰鬥的亂數；沒有畫面（headless）時 BattleManager 不建立這個節點。

const NO_FLAG_MAX := 20
const TAKE_OVER := 2.0                  # 旗手倒下幾秒後換人
const CELL := Vector2i(48, 88)
const POLE_X := 4
const POLE_BASE := 1.0                  # 旗桿底離地（背後腰部）
const MOUNT_UP := 0.9                   # 騎馬的人再高多少
const BACK := 0.25                      # 旗在身體後方幾公尺
const WIND := Vector3(0.6, 0, 0.8)
const STRIDE := 20
const EDGE := [Color(0.20, 0.44, 0.95), Color(0.90, 0.16, 0.13)]
const MARK := [Color(0.16, 0.50, 1.0), Color(1.0, 0.14, 0.10)]
const GENERIC_FLAG := {"base": Color(0.50, 0.46, 0.38), "ink": Color(0.95, 0.92, 0.82)}
const CRESTS := "res://art/hd/crests.png"
const CREST_COUNT := 12

var bm: BattleManager
var _rng := RandomNumberGenerator.new()
var _bearer := PackedInt32Array()       # 每支旗現在由誰拿（-1 = 沒有人能接）；先是各小隊，最後兩支是主將
var _queue: Array[PackedInt32Array] = []   # 每支旗的接手順序
var _down_at := PackedFloat32Array()    # 旗手倒下的時間（-1 = 站著）
var _cell_of := PackedInt32Array()
var _buf := PackedFloat32Array()
var _mm: MultiMesh
var _mat: ShaderMaterial
var _mount := PackedFloat32Array()      # 配置編號 → 1 = 騎馬（戰象更高，HORSES 的 sit）
var _mark_mm: MultiMesh
var _mark_mmi: MultiMeshInstance3D
var _mark_mat: ShaderMaterial
var _mark_buf := PackedFloat32Array()
const TAP := 0.25                      # 按不到這麼久放開 = 點一下（秒，實際時間）
var _press_ms := -1
var _always := OS.get_cmdline_user_args().has("--markers")     # 開發用：一直顯示敵我標記（截圖）


func setup(p_bm: BattleManager) -> void:
	bm = p_bm
	name = "BattleFlags"
	_rng.seed = hash(GameConfig.battle_seed) ^ 0x666c6167
	for l in UnitDefs.count():
		_mount.append(float(TroopDefs.HORSES.get(UnitDefs.get_def(l)["horse"], {}).get("sit", 1.0)) if int(UnitDefs.get_def(l)["unit"]) == BattleManager.UnitType.CAVALRY else 0.0)
	_pick_bearers()
	_build_flags()


# ---------------------------------------------------------------------------
# 旗手
# ---------------------------------------------------------------------------
func _pick_bearers() -> void:
	var men := [0, 0]
	var members: Array[Array] = []
	for s in bm.squad_count:
		members.append([])
	for i in bm.count:
		men[bm.team[i]] += 1
		members[bm.squad[i]].append(i)
	var cells := {}
	for s in bm.squad_count:
		var t := bm.squad_team[s]
		if men[t] <= NO_FLAG_MAX or members[s].is_empty():
			continue
		if bm.parade != null and s > 0 and bm.parade.groups[s]["fac"] == bm.parade.groups[s - 1]["fac"]:
			continue                         # 閱兵場：一國一支旗就好，不擋住人
		var ranked: Array = []
		for i in members[s]:
			if i != _lord(t):
				ranked.append([_rank(bm.lo[i]), _rng.randf(), i])
		ranked.sort_custom(func(a, b): return a[0] > b[0] if a[0] != b[0] else a[1] < b[1])
		var q := PackedInt32Array()
		for r in ranked:
			q.append(r[2])
		if not q.is_empty():
			_add_flag(q, _cell(cells, t, bm.squad_lo[s], false))
	for t in 2:
		if _lord(t) >= 0:
			_add_flag(PackedInt32Array([_lord(t)]), _cell(cells, t, bm.lo[_lord(t)], true))
	_atlas_keys = cells.keys()


var _atlas_keys: Array = []


func _lord(t: int) -> int:
	return bm.morale.lord[t] if bm.morale != null else -1


## 階級優先；同階騎兵 > 步兵 > 弓兵
static func _rank(l: int) -> int:
	var d := UnitDefs.get_def(l)
	var kind := 2
	match int(d["unit"]):
		BattleManager.UnitType.CAVALRY:
			kind = 3
		BattleManager.UnitType.ARCHER:
			kind = 1
	return int(d["tier"]) * 10 + kind


func _add_flag(q: PackedInt32Array, cell: int) -> void:
	_queue.append(q)
	_bearer.append(q[0])
	_down_at.append(-1.0)
	_cell_of.append(cell)


func _cell(cells: Dictionary, t: int, l: int, big: bool) -> int:
	var key := [t, str(UnitDefs.get_def(l)["faction"]), big]
	if not cells.has(key):
		cells[key] = cells.size()
	return cells[key]


# ---------------------------------------------------------------------------
# 旗面圖
# ---------------------------------------------------------------------------
func _build_flags() -> void:
	if _bearer.is_empty():
		return
	var img := Image.create(CELL.x * _atlas_keys.size(), CELL.y, false, Image.FORMAT_RGBA8)
	var crests := (load(CRESTS) as Texture2D).get_image()
	if crests.is_compressed():
		crests.decompress()
	for k in _atlas_keys.size():
		_paint(img, k * CELL.x, _atlas_keys[k], crests)
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/battle_flag.gdshader")
	_mat.set_shader_parameter("atlas", ImageTexture.create_from_image(img))
	_mat.set_shader_parameter("cell", Vector2(CELL))
	_mat.set_shader_parameter("pole_x", float(POLE_X))
	_mat.set_shader_parameter("pitch_comp", GameConfig.pitch_compensation)
	_mat.set_shader_parameter("lit", GameConfig.hd_units())
	_mm = _make_mm(_mat, _bearer.size())
	add_child(_instance(_mm))
	_buf.resize(_bearer.size() * STRIDE)
	for f in _bearer.size():
		var o := f * STRIDE
		_blank(_buf, o)
		_buf[o + 16] = _cell_of[f]
		_buf[o + 18] = _rng.randf() * TAU


## 預設家徽：每個國家兩個，兩方各用一個（同國對打也分得出是誰的隊伍）。之後有領主資料時改讀領主的
## 國家檔的 flag 有寫 crests 就用它的（蠻族）
static func crest_for(faction_id: String, t: int) -> int:
	var own: Array = TroopTree.faction(faction_id).get("flag", {}).get("crests", [])
	if not own.is_empty():
		return own[t % own.size()]
	var idx := 0
	var all := TroopTree.factions()
	for k in all.size():
		if all[k]["id"] == faction_id:
			idx = k
	return (idx * 2 + t) % CREST_COUNT


static func _paint(img: Image, x0: int, key: Array, crests: Image) -> void:
	paint_flag(img, x0, key[1], EDGE[key[0]], crest_for(key[1], key[0]), key[2], crests)


## 畫一面旗到 img 的第 x0 欄起（大小 CELL）：國家底色＋家徽 crest＋edge 色的邊。大地圖的軍隊旗也用這個
static func paint_flag(img: Image, x0: int, faction_id: String, edge: Color, crest: int, big: bool, crests: Image) -> void:
	var fl: Dictionary = TroopTree.faction(faction_id).get("flag", {})
	if fl.is_empty():
		fl = TribeFlags.TRIBES.get(faction_id, GENERIC_FLAG)
	var n := 21 if big else 13
	var size := Vector2i(36, 31) if big else Vector2i(24, 21)
	var top := 4 if big else 24
	var wood := Color(0.36, 0.25, 0.15)
	var px := x0 + POLE_X
	img.fill_rect(Rect2i(px, top - 2, 2, CELL.y - top + 1), wood)
	img.fill_rect(Rect2i(px, top - 3, 2, 3), Color(0.86, 0.66, 0.26) if big else Color(0.62, 0.65, 0.70))
	var c0 := Vector2i(px + 2, top)
	var b := 3 if big else 2
	var shape := str(fl.get("shape", ""))
	var at := c0
	if shape == "":
		img.fill_rect(Rect2i(c0, size), edge)
		# 底色與邊之間隔一條暗線：紅底紅邊（B 國當紅軍）也看得出有邊
		img.fill_rect(Rect2i(c0 + Vector2i(0, b), size - Vector2i(b, b * 2)), Color(0.07, 0.06, 0.09))
		img.fill_rect(Rect2i(c0 + Vector2i(0, b + 1), size - Vector2i(b + 1, b * 2 + 2)), fl["base"])
		at += Vector2i((size.x - b - n) / 2, (size.y - n) / 2)
	else:
		at += _paint_shape(img, c0, shape, big, edge, fl["base"], b, n)
	var src := Vector2i(crest * 21, 13 if big else 0)
	for y in n:
		for x in n:
			if crests.get_pixel(src.x + x, src.y + y).a > 0.5:
				img.set_pixel(at.x + x, at.y + y, fl["ink"])
	# 外圍一圈深色線，跟人物的輪廓一致
	var solid := img.get_region(Rect2i(x0, 0, CELL.x, CELL.y))
	for y in CELL.y:
		for x in CELL.x:
			if solid.get_pixel(x, y).a > 0.5:
				continue
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q := Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < CELL.x and q.y < CELL.y and solid.get_pixelv(q).a > 0.5:
					img.set_pixel(x0 + x, y, Color(0.07, 0.06, 0.09))
					break


## 蠻族的旗形：旗面大小 [小隊旗, 主將大旗]。swallow 燕尾、triangle 三角、banner 直式長幡、long 窄長旗
const SHAPES := {"swallow": [Vector2i(34, 21), Vector2i(41, 31)], "triangle": [Vector2i(34, 25), Vector2i(41, 41)],
	"banner": [Vector2i(17, 38), Vector2i(27, 58)], "long": [Vector2i(38, 17), Vector2i(41, 25)]}


## 旗面裡的一點（p 從旗桿側左上角算）在不在旗上
static func _in_shape(shape: String, p: Vector2i, s: Vector2i) -> bool:
	if p.x < 0 or p.y < 0 or p.x >= s.x or p.y >= s.y:
		return false
	var mid := absf(p.y - (s.y - 1) * 0.5) / (s.y * 0.5)      # 0 = 中線、1 = 上下緣
	match shape:
		"swallow":
			return p.x < s.x * (0.68 + 0.32 * mid)
		"triangle":
			return p.x < s.x * (1.0 - mid) + 1.0
		"banner":
			return p.y < s.y - 1 - absf(p.x - (s.x - 1) * 0.5) * 0.7
		"long":
			return p.x < s.x * (1.0 - 0.18 * mid)
	return true


## 畫蠻族的旗面：陣營色的邊、一條暗線、底色；回傳家徽左上角離 c0 多遠
static func _paint_shape(img: Image, c0: Vector2i, shape: String, big: bool, edge: Color, base: Color, b: int, n: int) -> Vector2i:
	var s: Vector2i = SHAPES[shape][1 if big else 0]
	for y in s.y:
		for x in s.x:
			var p := Vector2i(x, y)
			if not _in_shape(shape, p, s):
				continue
			var inner := func(d: int) -> bool:
				for q: Vector2i in [Vector2i(d, 0), Vector2i(0, d), Vector2i(0, -d), Vector2i(d - 1, d - 1), Vector2i(d - 1, 1 - d)]:
					if not _in_shape(shape, p + q, s):
						return false
				return true
			img.set_pixelv(c0 + p, base if inner.call(b + 1) else (Color(0.07, 0.06, 0.09) if inner.call(b) else edge))
	match shape:
		"banner":
			return Vector2i((s.x - b - n) / 2 + 1, b + 2)
		"triangle":
			return Vector2i(1, (s.y - n) / 2)
	return Vector2i(3, (s.y - n) / 2)


static func _make_mm(mat: Material, n: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	var quad := QuadMesh.new()
	quad.material = mat
	mm.mesh = quad
	mm.instance_count = n
	return mm


static func _instance(mm: MultiMesh) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.layers = 1 << (LayeredActorVisual.SPRITE_LAYER - 1)
	mmi.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800))
	return mmi


static func _blank(buf: PackedFloat32Array, o: int) -> void:
	buf[o] = 1.0
	buf[o + 5] = 1.0
	buf[o + 10] = 1.0
	buf[o + 7] = -10000.0


# ---------------------------------------------------------------------------
# 每幀
# ---------------------------------------------------------------------------
func render(cam: Camera3D) -> void:
	if cam == null:
		return
	var fr := [bm.interp_fraction(0), bm.interp_fraction(1)]
	if _mm != null:
		_render_flags(cam, fr)
	if Input.is_action_just_pressed("show_markers"):
		_press_ms = Time.get_ticks_msec()
	elif _press_ms >= 0 and not Input.is_action_pressed("show_markers"):
		if Time.get_ticks_msec() - _press_ms < TAP * 1000.0:
			GameConfig.toggle_markers()
		_press_ms = -1
	var on := _always or GameConfig.markers_on or Input.is_action_pressed("show_markers")
	if on:
		_render_marks(fr)
	if _mark_mmi != null:
		_mark_mmi.visible = on


func _render_flags(cam: Camera3D, fr: Array) -> void:
	var now := bm.battle_time
	var left := 1.0 if cam.global_basis.x.dot(WIND) < 0.0 else 0.0
	for f in _bearer.size():
		var i := _bearer[f]
		if i < 0:
			continue
		var o := f * STRIDE
		if bm.state[i] == BattleManager.State.DEAD:
			_buf[o + 7] = -10000.0
			if bm.waves != null and bm.waves.waits(i):
				continue                       # 還沒進場，旗手不換人
			if _down_at[f] < 0.0:
				_down_at[f] = now
			elif now - _down_at[f] >= TAKE_OVER:
				_bearer[f] = _next_bearer(f)
				_down_at[f] = -1.0
			continue
		var p := bm.prev_pos[i].lerp(bm.pos[i], fr[i & 1])
		var face := bm.facing[i]
		_buf[o + 3] = p.x - face.x * BACK
		_buf[o + 7] = p.y
		_buf[o + 11] = p.z - face.z * BACK
		_buf[o + 17] = left
		_buf[o + 19] = POLE_BASE + MOUNT_UP * _mount[bm.lo[i]]
	_mm.buffer = _buf
	_mat.set_shader_parameter("full_billboard", GameConfig.use_full_billboard())


func _next_bearer(f: int) -> int:
	for i in _queue[f]:
		if bm.state[i] != BattleManager.State.DEAD:
			return i
	return -1


func _render_marks(fr: Array) -> void:
	if _mark_mm == null:
		_mark_mat = ShaderMaterial.new()
		_mark_mat.shader = load("res://shaders/team_marker.gdshader")
		_mark_mat.set_shader_parameter("pitch_comp", GameConfig.pitch_compensation)
		_mark_mm = _make_mm(_mark_mat, bm.count)
		_mark_mmi = _instance(_mark_mm)
		add_child(_mark_mmi)
		var mine: int = bm.player.team if bm.player != null else 0
		_mark_buf.resize(bm.count * STRIDE)
		for i in bm.count:
			var o := i * STRIDE
			_blank(_mark_buf, o)
			var c: Color = MARK[bm.team[i]]
			_mark_buf[o + 12] = c.r
			_mark_buf[o + 13] = c.g
			_mark_buf[o + 14] = c.b
			_mark_buf[o + 15] = 0.0 if bm.team[i] == mine else 1.0
	for i in bm.count:
		var o := i * STRIDE
		if bm.state[i] == BattleManager.State.DEAD:
			_mark_buf[o + 7] = -10000.0
			continue
		var p := bm.prev_pos[i].lerp(bm.pos[i], fr[i & 1])
		_mark_buf[o + 3] = p.x
		_mark_buf[o + 7] = p.y
		_mark_buf[o + 11] = p.z
		_mark_buf[o + 16] = 2.25 + MOUNT_UP * _mount[bm.lo[i]]
	_mark_mm.buffer = _mark_buf
	_mark_mat.set_shader_parameter("full_billboard", GameConfig.use_full_billboard())
