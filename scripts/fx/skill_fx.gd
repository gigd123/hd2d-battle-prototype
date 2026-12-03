class_name SkillFX
extends Node3D
## 指揮官技能的特效（戰吼、猛擊、重整號令）：全部是畫面／聲音，只接 BattleSkills.skill_fx 訊號。
## 拿掉這個節點，戰鬥結果完全不變（不改戰鬥狀態、不用戰鬥的亂數、不碰 Engine.time_scale）。
##
## 效能：地面效果都是 Decal（只投在地形那一層，士兵與玩家的 Sprite 在第 2 層不會被投到），
## 開戰時就建好固定數量的物件池，放技能時只是搬位置、改透明度；貼圖是程式產生的佔位圖，產生一次後共用。
##   戰吼：金色光圈從主將身上往外擴散到 15 m、腳下金色粒子往外噴、頭上「戰吼！」字樣、
##         受鼓舞的友軍小隊腳下亮金色圈、被震懾的敵軍小隊腳下亮暗紅色圈，約 1.6 秒淡掉。
##   猛擊：正前方扇形衝擊波往外推、地面裂痕（先發橘光再變暗，約 2 秒淡掉）、塵土噴起；
##         離玩家近時鏡頭重震一下。
##   重整號令（指揮型）：藍白色光圈擴散到 60 m，重新集結／被鼓舞的小隊腳下亮藍白色圈。
## 數值都 export，方便邊玩邊調。

@export var shout_time := 0.7           # 戰吼光圈擴散到最大要幾秒
@export var shout_fade := 1.0           # 擴散完再淡出幾秒
@export var marker_time := 1.6          # 小隊腳下標示停留幾秒
@export var strike_wave_time := 0.28    # 猛擊衝擊波推出去要幾秒
@export var crack_time := 2.0           # 裂痕停留幾秒
@export var near_shake_r := 18.0        # 離玩家這麼近才震鏡頭

const C_SHOUT := Color(1.0, 0.78, 0.25)
const C_FRIEND := Color(1.0, 0.82, 0.3)
const C_FOE := Color(0.85, 0.12, 0.1)
const C_CALL := Color(0.55, 0.8, 1.0)
const C_WAVE := Color(1.0, 0.9, 0.65)
const DECAL_H := 8.0                    # Decal 盒子高度（坡地也投得到）

var battle: BattleManager
var player: PlayerController
var cam_rig: OrbitFollowCamera

var _skills: BattleSkills = null
var _rings: Array[Decal] = []           # 戰吼／號令大光圈
var _markers: Array[Decal] = []         # 小隊腳下標示
var _waves: Array[Decal] = []           # 猛擊衝擊波
var _cracks: Array[Decal] = []          # 猛擊裂痕
var _dust: Array[CPUParticles3D] = []
var _gold: Array[CPUParticles3D] = []
var _labels: Array[Label3D] = []
var _audio3d: Array[AudioStreamPlayer3D] = []
var _ri := 0
var _mi := 0
var _wi := 0
var _ci := 0
var _di := 0
var _gi := 0
var _li := 0
var _ai := 0
var _live: Array = []                   # [節點, 已過秒數, 種類, 參數…]
var _rng := RandomNumberGenerator.new() # 自己的亂數，不動到全域亂數（戰鬥結果才不會因為有沒有特效而不同）

static var _tex: Dictionary = {}


func setup(p_battle: BattleManager, p_player: PlayerController, p_cam: OrbitFollowCamera) -> void:
	battle = p_battle
	player = p_player
	cam_rig = p_cam


func _ready() -> void:
	for i in 3:
		_rings.append(_make_decal(ring_tex(), true))
	for i in 28:
		_markers.append(_make_decal(marker_tex(), true))
	for i in 6:
		_waves.append(_make_decal(wave_tex(), true))
	for i in 6:
		var d := _make_decal(crack_tex(), false)
		d.texture_emission = glow_of(crack_tex())
		_cracks.append(d)
	for i in 4:
		_dust.append(_make_dust())
	for i in 2:
		_gold.append(_make_gold())
	for i in 3:
		var l := Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.fixed_size = true
		l.pixel_size = 0.0014
		l.font_size = 30
		l.outline_size = 10
		l.outline_modulate = Color(0.15, 0.05, 0.0)
		l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		l.visible = false
		add_child(l)
		_labels.append(l)
	for i in 4:
		var a := AudioStreamPlayer3D.new()
		a.unit_size = 14.0
		a.max_distance = 90.0
		a.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(a)
		_audio3d.append(a)


func _process(delta: float) -> void:
	# 技能物件在開戰時才建（重開一場會換新的），這裡跟著接上
	var sk: BattleSkills = battle.skills if battle != null else null
	if sk != _skills:
		if _skills != null and is_instance_valid(_skills) and _skills.skill_fx.is_connected(_on_skill_fx):
			_skills.skill_fx.disconnect(_on_skill_fx)
		_skills = sk
		if _skills != null:
			_skills.skill_fx.connect(_on_skill_fx)
	for i in range(_live.size() - 1, -1, -1):
		var e: Array = _live[i]
		e[1] += delta
		if not _animate(e):
			(e[0] as Node3D).visible = false
			_live.remove_at(i)


# ---------------------------------------------------------------------------
func _on_skill_fx(kind: StringName, team: int, pos: Vector3, dir: Vector3, radius: float, friends: PackedInt32Array, foes: PackedInt32Array, landed: bool) -> void:
	match kind:
		&"shout":
			_burst_ring(pos, radius, C_SHOUT)
			_squad_markers(friends, C_FRIEND)
			_squad_markers(foes, C_FOE)
			_gold_burst(pos)
			_label(pos + Vector3(0, 2.6, 0), "戰吼！", C_SHOUT)
			_play3d(pos, PlaceholderAudio.war_cry(), _rng.randf_range(0.95, 1.05), 2.0)
			_shake(pos, 0.18)
		&"call":
			_burst_ring(pos, radius, C_CALL)
			_squad_markers(friends, C_CALL)
			_label(pos + Vector3(0, 2.6, 0), "重整！", C_CALL)
			_play3d(pos, PlaceholderAudio.horn(), 1.0, 0.0)
		&"strike":
			_strike(pos, dir, radius, landed)


func _burst_ring(pos: Vector3, radius: float, c: Color) -> void:
	var d := _rings[_ri]
	_ri = (_ri + 1) % _rings.size()
	_start(d, pos, Basis.IDENTITY, [&"ring", radius, c])


func _squad_markers(squads: PackedInt32Array, c: Color) -> void:
	for s in squads:
		if s < 0 or s >= battle.squad_count or battle.squad_alive[s] <= 0:
			continue
		var d := _markers[_mi]
		_mi = (_mi + 1) % _markers.size()
		var r := clampf(battle.squad_spread[s] + 1.5, 2.5, 14.0)
		_start(d, battle.squad_center[s], Basis.IDENTITY, [&"marker", r, c, s])


func _strike(pos: Vector3, dir: Vector3, reach: float, landed: bool) -> void:
	var f := Vector3(dir.x, 0.0, dir.z)
	if f.length_squared() < 0.0001:
		f = Vector3.FORWARD
	f = f.normalized()
	var b := Basis.looking_at(f, Vector3.UP)   # Decal 貼圖上方（-Z）朝面向
	var w := _waves[_wi]
	_wi = (_wi + 1) % _waves.size()
	_start(w, pos, b, [&"wave", reach + 1.4])
	var c := _cracks[_ci]
	_ci = (_ci + 1) % _cracks.size()
	_start(c, pos + f * 0.7, b.rotated(Vector3.UP, _rng.randf_range(-0.15, 0.15)), [&"crack", reach * (1.35 if landed else 1.0)])
	var p := _dust[_di]
	_di = (_di + 1) % _dust.size()
	p.global_position = pos + f * (reach * 0.55) + Vector3(0, 0.15, 0)
	p.global_basis = b                          # 粒子往節點的 -Z（面向）噴
	p.restart()
	p.emitting = true
	_play3d(pos, PlaceholderAudio.ground_slam(), _rng.randf_range(0.92, 1.06), 0.0)
	_shake(pos, 0.45 if landed else 0.25)


func _gold_burst(pos: Vector3) -> void:
	var p := _gold[_gi]
	_gi = (_gi + 1) % _gold.size()
	p.global_position = pos + Vector3(0, 0.2, 0)
	p.restart()
	p.emitting = true


func _label(at: Vector3, text: String, c: Color) -> void:
	var l := _labels[_li]
	_li = (_li + 1) % _labels.size()
	l.text = text
	l.modulate = c
	_start(l, at, Basis.IDENTITY, [&"label", at])


## 把物件池裡的一個節點擺好、開始播（同一個節點還在播舊的就直接換成新的）
func _start(n: Node3D, pos: Vector3, b: Basis, args: Array) -> void:
	for i in range(_live.size() - 1, -1, -1):
		if _live[i][0] == n:
			_live.remove_at(i)
	n.global_position = pos
	if n is Decal:
		n.global_basis = b
	n.visible = true
	var e: Array = [n, 0.0]
	e.append_array(args)
	_live.append(e)
	_animate(e)


## 更新一個正在播的效果；播完回傳 false
func _animate(e: Array) -> bool:
	var t: float = e[1]
	match e[2]:
		&"ring":
			var d: Decal = e[0]
			var r: float = e[3]
			var k := clampf(t / shout_time, 0.0, 1.0)
			var grow := 1.0 - pow(1.0 - k, 3.0)              # 先快後慢
			var rr := lerpf(1.0, r, grow)
			d.size = Vector3(rr * 2.0, DECAL_H, rr * 2.0)
			var a := 1.0 if t < shout_time else 1.0 - (t - shout_time) / shout_fade
			var c: Color = e[4]
			d.modulate = Color(c.r, c.g, c.b, clampf(a, 0.0, 1.0) * 0.95)
			d.emission_energy = 1.2 * clampf(a, 0.0, 1.0)
			return t < shout_time + shout_fade
		&"marker":
			var d: Decal = e[0]
			var s: int = e[5]
			if s < battle.squad_count:
				d.global_position = battle.squad_center[s]   # 跟著小隊走
			var r: float = e[3]
			var k := clampf(t / marker_time, 0.0, 1.0)
			var pulse := 1.0 + 0.12 * sin(t * 14.0) * (1.0 - k)
			var rr := r * (0.85 + 0.15 * minf(t / 0.2, 1.0)) * pulse
			d.size = Vector3(rr * 2.0, DECAL_H, rr * 2.0)
			var a := minf(t / 0.12, 1.0) * (1.0 - k * k)
			var c: Color = e[4]
			d.modulate = Color(c.r, c.g, c.b, a * 0.8)
			d.emission_energy = 1.0 * a
			return t < marker_time
		&"wave":
			var d: Decal = e[0]
			var r: float = e[3]
			var k := clampf(t / strike_wave_time, 0.0, 1.0)
			var rr := lerpf(0.6, r, 1.0 - (1.0 - k) * (1.0 - k))
			d.size = Vector3(rr * 2.0, DECAL_H, rr * 2.0)
			var a := 1.0 - k
			d.modulate = Color(C_WAVE.r, C_WAVE.g, C_WAVE.b, a)
			d.emission_energy = 3.0 * a
			return t < strike_wave_time
		&"crack":
			var d: Decal = e[0]
			var r: float = e[3]
			var k := clampf(t / 0.08, 0.0, 1.0)                # 0.08 秒內裂開
			var rr := r * (0.5 + 0.5 * k)
			d.size = Vector3(rr * 2.0, DECAL_H, rr * 2.0)
			var a := 1.0 - clampf((t - crack_time * 0.6) / (crack_time * 0.4), 0.0, 1.0)
			d.modulate = Color(1, 1, 1, a)
			d.emission_energy = 4.0 * maxf(0.0, 1.0 - t / 0.45)   # 先發橘光，0.45 秒變暗
			return t < crack_time
		&"label":
			var l: Label3D = e[0]
			var at: Vector3 = e[3]
			l.global_position = at + Vector3(0, minf(t, 1.2) * 0.6, 0)
			var a := clampf((1.2 - t) / 0.4, 0.0, 1.0)
			l.modulate.a = a
			l.outline_modulate.a = a
			l.scale = Vector3.ONE * (1.0 + 0.5 * maxf(0.0, 1.0 - t / 0.15))
			return t < 1.2
	return false


func _shake(pos: Vector3, amount: float) -> void:
	if cam_rig == null or player == null or not is_instance_valid(player):
		return
	var d := pos.distance_to(player.global_position)
	if d < near_shake_r:
		cam_rig.add_shake(amount * (1.0 - d / near_shake_r * 0.6))


func _play3d(at: Vector3, stream: AudioStream, pitch: float, db: float) -> void:
	var a := _audio3d[_ai]
	_ai = (_ai + 1) % _audio3d.size()
	a.global_position = at
	a.stream = stream
	a.pitch_scale = pitch
	a.volume_db = db
	a.play()


# ---------------------------------------------------------------------------
func _make_decal(tex: Texture2D, glow: bool) -> Decal:
	var d := Decal.new()
	d.texture_albedo = tex
	if glow:
		d.texture_emission = glow_of(tex)
	d.cull_mask = 1                       # 只投在地形（Sprite 在第 2 層）
	d.upper_fade = 0.15
	d.lower_fade = 0.15
	d.size = Vector3(2, DECAL_H, 2)
	d.visible = false
	add_child(d)
	return d


func _make_dust() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.amount = 22
	p.lifetime = 0.9
	p.explosiveness = 0.95
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(1.1, 0.05, 0.6)
	p.direction = Vector3(0, 1, -0.6)   # 往上、往前（節點的 -Z 朝面向）
	p.spread = 35.0
	p.initial_velocity_min = 1.8
	p.initial_velocity_max = 4.2
	p.gravity = Vector3(0, -6.0, 0)
	p.damping_min = 1.5
	p.damping_max = 3.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.2
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.6))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1, 0.2))
	p.scale_amount_curve = curve
	var quad := QuadMesh.new()
	quad.size = Vector2(0.28, 0.28)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = soft_dot_tex()
	quad.material = mat
	p.mesh = quad
	var grad := Gradient.new()
	grad.set_color(0, Color(0.75, 0.62, 0.45, 0.9))
	grad.set_color(1, Color(0.55, 0.47, 0.38, 0.0))
	p.color_ramp = grad
	p.visible = true
	add_child(p)
	return p


func _make_gold() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.amount = 40
	p.lifetime = 0.8
	p.explosiveness = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = 0.8
	p.emission_ring_inner_radius = 0.6
	p.emission_ring_height = 0.1
	p.direction = Vector3(0, 1, 0)
	p.spread = 25.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 6.0
	p.radial_accel_min = 4.0
	p.radial_accel_max = 8.0
	p.gravity = Vector3(0, -5.0, 0)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.14, 0.14)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = soft_dot_tex()
	quad.material = mat
	p.mesh = quad
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.95, 0.6, 1.0))
	grad.set_color(1, Color(1.0, 0.55, 0.1, 0.0))
	p.color_ramp = grad
	add_child(p)
	return p


# ---------------------------------------------------------------------------
# 程式產生的佔位貼圖（白色＋透明度，顏色由 Decal 的 modulate 決定）
# ---------------------------------------------------------------------------
static func ring_tex() -> Texture2D:
	if not _tex.has("ring"):
		var n := 256
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var r := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
				var edge := exp(-pow((r - 0.95) / 0.025, 2.0))               # 外緣亮線
				var inner := smoothstep(0.6, 0.95, r) * 0.12 * float(r <= 0.97)  # 往外變亮的淡淡光暈
				img.set_pixel(x, y, Color(1, 1, 1, clampf(edge + inner, 0.0, 1.0)))
		_tex["ring"] = ImageTexture.create_from_image(img)
	return _tex["ring"]


static func marker_tex() -> Texture2D:
	if not _tex.has("marker"):
		var n := 128
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var r := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
				var edge := exp(-pow((r - 0.9) / 0.05, 2.0))
				var fill := 0.08 * float(r < 0.9)
				img.set_pixel(x, y, Color(1, 1, 1, clampf(edge + fill, 0.0, 1.0)))
		_tex["marker"] = ImageTexture.create_from_image(img)
	return _tex["marker"]


## 猛擊衝擊波：正前方（貼圖上方）140° 的弧形亮帶
static func wave_tex() -> Texture2D:
	if not _tex.has("wave"):
		var n := 128
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		var cos_half := cos(deg_to_rad(75.0))
		for y in n:
			for x in n:
				var v := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5) / (n * 0.5)
				var r := v.length()
				var fwd := -v.y / maxf(r, 0.001)                              # 上方＝前方
				var arc := maxf(smoothstep(cos_half - 0.15, cos_half + 0.1, fwd), 0.35)   # 後面也有淡淡一圈，被前排擋住時還看得到
				var band := exp(-pow((r - 0.88) / 0.08, 2.0)) + 0.25 * smoothstep(0.3, 0.88, r) * float(r < 0.88)
				img.set_pixel(x, y, Color(1, 1, 1, clampf(band * arc, 0.0, 1.0)))
		_tex["wave"] = ImageTexture.create_from_image(img)
	return _tex["wave"]


## 猛擊裂痕：從中心往前方扇形裂開的鋸齒線（暗褐色，發光貼圖同一張，顏色偏橘）
static func crack_tex() -> Texture2D:
	if not _tex.has("crack"):
		var n := 256
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		var rng := RandomNumberGenerator.new()
		rng.seed = 4242
		var c := Vector2(n * 0.5, n * 0.5)
		# 中央凹陷
		for y in n:
			for x in n:
				var r := (Vector2(x, y) - c).length() / (n * 0.5)
				if r < 0.22:
					var a := (1.0 - r / 0.22) * 0.55
					img.set_pixel(x, y, Color(0.35, 0.2, 0.1, a))
		for k in 9:
			var ang := deg_to_rad(rng.randf_range(-80.0, 80.0)) - PI * 0.5   # -PI/2 是上方（前方）
			_crack_line(img, rng, c, ang, n * rng.randf_range(0.3, 0.47), 5.0, 2)
		for k in 4:                                                          # 往後也有幾道短的
			var ang := deg_to_rad(rng.randf_range(100.0, 260.0)) - PI * 0.5
			_crack_line(img, rng, c, ang, n * rng.randf_range(0.1, 0.18), 3.5, 0)
		_tex["crack"] = ImageTexture.create_from_image(img)
	return _tex["crack"]


static func _crack_line(img: Image, rng: RandomNumberGenerator, from: Vector2, ang: float, length: float, width: float, branches: int) -> void:
	var p := from
	var step := 3.0
	var steps := int(length / step)
	for i in steps:
		ang += rng.randf_range(-0.35, 0.35)
		var q := p + Vector2(cos(ang), sin(ang)) * step
		var w := width * (1.0 - float(i) / steps * 0.75)
		_stroke(img, p, q, w)
		p = q
		if branches > 0 and i > 3 and rng.randf() < 0.12:
			_crack_line(img, rng, p, ang + rng.randf_range(-0.9, 0.9), length * rng.randf_range(0.2, 0.4), w * 0.7, branches - 1)
			branches -= 1


static func _stroke(img: Image, a: Vector2, b: Vector2, w: float) -> void:
	var n := img.get_width()
	var lo := Vector2i(floori(minf(a.x, b.x) - w - 1), floori(minf(a.y, b.y) - w - 1))
	var hi := Vector2i(ceili(maxf(a.x, b.x) + w + 1), ceili(maxf(a.y, b.y) + w + 1))
	for y in range(maxi(lo.y, 0), mini(hi.y, n)):
		for x in range(maxi(lo.x, 0), mini(hi.x, n)):
			var pt := Vector2(x + 0.5, y + 0.5)
			var ab := b - a
			var t := clampf((pt - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
			var d := pt.distance_to(a + ab * t)
			var al := clampf(w * 0.5 + 0.5 - d, 0.0, 1.0)
			if al <= 0.0:
				continue
			var old := img.get_pixel(x, y)
			# 中心亮橘（發光用），外圍暗褐；Decal 的 albedo 也吃這個顏色
			var col := Color(1.0, 0.5, 0.15) if d < w * 0.3 else Color(0.18, 0.1, 0.05)
			if old.a > al:
				continue
			img.set_pixel(x, y, Color(col.r, col.g, col.b, maxf(old.a, al)))


## 發光貼圖：顏色先乘上透明度（Decal 的發光不看透明度，透明的地方要是黑色才不會整片發亮）
static func glow_of(tex: Texture2D) -> Texture2D:
	var key := "glow_%d" % tex.get_instance_id()
	if not _tex.has(key):
		var img := tex.get_image()
		if img == null:                   # 無畫面模式（--headless）拿不到圖，直接用原圖
			return tex
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				img.set_pixel(x, y, Color(c.r * c.a, c.g * c.a, c.b * c.a, c.a))
		_tex[key] = ImageTexture.create_from_image(img)
	return _tex[key]


static func soft_dot_tex() -> Texture2D:
	if not _tex.has("dot"):
		var n := 32
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var r := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
				img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - r, 0.0, 1.0) ** 1.5))
		_tex["dot"] = ImageTexture.create_from_image(img)
	return _tex["dot"]
