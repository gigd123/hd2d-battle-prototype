class_name HdSiege
extends Node3D
## 攻城戰的新美術（風格同 HdField）。SiegeMap 的方塊、碰撞、尺寸都不動：
##   1. 既有零件換成像素貼圖材質（石牆、鋪石、木板、屋瓦、鐵件）
##   2. 另外加純裝飾（牆腳石、牆頂線腳、箭孔、城門拱、門釘、城旗、主堡屋頂），沒有碰撞，也不伸進人走的地方
## 據點的攻城配置有指定國家外觀（SiegeLayout.wall_style）時，石造的部分整個換成 SiegeFront 蓋的城牆，原本的方塊只藏起來、不拿掉。
## show_look(false) 隨時切回舊畫面。

const TEAM := [Color(0.18, 0.40, 0.84), Color(0.84, 0.20, 0.18)]      # 同士兵的陣營色

var map: SiegeMap
var _swap: Array = []                # [零件, 舊材質, 新材質]
var _studs: MeshInstance3D           # 門釘：掛在城門底下，門破了一起消失
var _hidden: Array[MeshInstance3D] = []      # 用國家外觀時藏起來的石造方塊
var _banner: ShaderMaterial
var _mats := {}


func setup(m: SiegeMap) -> void:
	map = m
	name = "HdSiege"
	var front := SiegeFront.has(m.lay.wall_style)
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		if front and mi.visible and mi.material_override in [m._stone, m._stone_dark]:
			_hidden.append(mi)
		else:
			_swap.append([mi, mi.material_override, _material_for(mi)])
	if front:
		var f := SiegeFront.build(m.lay)
		f.position.y = m.base_y
		add_child(f)
	else:
		_build_stone()
	_build_gate()
	_build_keep()
	_build_banners()


func show_look(on: bool) -> void:
	visible = on
	_studs.visible = on
	for mi in _hidden:
		mi.visible = not on
	for s: Array in _swap:
		(s[0] as MeshInstance3D).material_override = s[2] if on else s[1]


func _process(_dt: float) -> void:
	# 換邊後守方顏色會變
	_banner.set_shader_parameter("team", TEAM[0 if GameConfig.siege_side == 1 else 1])


# ---------------------------------------------------------------------------
func _mat(tex: String, tint := Color.WHITE, grain := -1, weather := false) -> ShaderMaterial:
	var key := [tex, tint, grain, weather]
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/hd_build.gdshader")
		m.set_shader_parameter("tex", HdField.texture(tex))
		m.set_shader_parameter("tint", tint)
		m.set_shader_parameter("local_space", grain >= 0)
		m.set_shader_parameter("grain", maxi(grain, 0))
		m.set_shader_parameter("weather", 1.0 if weather else 0.0)
		m.set_shader_parameter("base_y", map.base_y)
		_mats[key] = m
	return _mats[key]


func _wall_mat() -> ShaderMaterial:
	return _mat(map.lay.wall_tex, map.lay.wall_tint, -1, true)


func _trim_mat() -> ShaderMaterial:
	return _mat("siege/cobble", Color(1.06, 1.02, 0.96))


func _iron_mat() -> ShaderMaterial:
	return _mat("plains/rock", Color(0.62, 0.62, 0.68), 0)


## 依零件原本的材質決定換成哪一種；木頭的木紋沿最長的那一邊
func _material_for(mi: MeshInstance3D) -> ShaderMaterial:
	var old := mi.material_override
	if old == null:
		return null                # 材質放在網格上的（投石機落點的影子）：兩種美術都用原來的
	if old == map._stone:
		return _wall_mat()
	if old == map._stone_dark:
		return _mat("siege/cobble")
	var s := mi.mesh.get_aabb().size
	var grain := s.max_axis_index()
	var tint: Color = SiegeFront.DOOR.get(map.lay.wall_style, Color.WHITE) if map._gate_mesh.is_ancestor_of(mi) else Color.WHITE
	if old == map._wood:
		return _mat("plains/wood", tint, grain)
	if old == map._wood_dark:
		return _mat("plains/wood", Color(0.72, 0.68, 0.70) * tint, grain)
	var c := (old as StandardMaterial3D).albedo_color
	if c.b > c.r:
		return _iron_mat()
	return _mat("siege/roof", Color(0.92, 0.84, 0.76), 0)      # 攻城槌的頂棚


# ---------------------------------------------------------------------------
# 裝飾：同一種材質的方塊合成一個網格
# ---------------------------------------------------------------------------
static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _box(st: SurfaceTool, lo: Vector3, hi: Vector3) -> void:
	var c := (lo + hi) * 0.5
	var h := (hi - lo) * 0.5
	for ax in 3:
		for sg: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[ax] = sg
			var u := Vector3.ZERO
			u[(ax + 1) % 3] = h[(ax + 1) % 3]
			var v := Vector3.ZERO
			v[(ax + 2) % 3] = h[(ax + 2) % 3]
			var o := c + n * h[ax]
			var q := [o - u - v, o + u - v, o + u + v, o - u + v]
			for i: int in ([0, 2, 1, 0, 3, 2] if sg > 0.0 else [0, 1, 2, 0, 2, 3]):
				st.set_normal(n)
				st.add_vertex(q[i])


func _commit(st: SurfaceTool, mat: Material, parent: Node = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)
	return mi


## 這一段 z 是不是有雲梯或城門塔樓（外牆裝飾要讓開）
func _blocked(z: float, half: float) -> bool:
	if absf(z - map.lay.gate_z) < map.lay.bastion_z.y + half:
		return true
	for lz: float in map.lay.ladder_z:
		if absf(z - lz) < SiegeMap.LADDER_HALF + 0.35 + half:
			return true
	for zc in map.lay.end_towers:
		if absf(z - zc) < 3.0 + half:
			return true
	return false


func _build_stone() -> void:
	var b := map.base_y
	var top := map.wall_top()
	var x0 := map.lay.wall_x0
	var trim := _begin()
	var hole := _begin()
	# 外牆：牆腳石、牆頂線腳與托石，每 8 公尺一個箭孔
	var z_end := map.lay.wall_ends.y
	var z := map.lay.wall_ends.x
	while z < z_end:
		if not _blocked(z + 0.5, 0.5):
			_box(trim, Vector3(x0 - 0.22, b - 2.0, z), Vector3(x0, b + 0.55, z + 1.0))
			_box(trim, Vector3(x0 - 0.16, top - 0.22, z), Vector3(x0, top + 0.02, z + 1.0))
			_box(trim, Vector3(x0 - 0.14, top - 0.52, z + 0.36), Vector3(x0, top - 0.22, z + 0.64))
		if posmod(int(z - map.lay.wall_ends.x), 8) == 4 and not _blocked(z + 0.5, 0.4):
			_slit(trim, hole, Vector3(x0, b + 3.6, z + 0.5), -1.0)
		z += 1.0
	# 城門兩側塔樓：牆腳石、腰線、塔頂線腳、箭孔
	var fx := map.lay.bastion_x.x
	var tt := top + map.lay.tower_h
	for s: float in [-1.0, 1.0]:
		var za := map.lay.gate_z + minf(s * map.lay.bastion_z.x, s * map.lay.bastion_z.y)
		var zb := map.lay.gate_z + maxf(s * map.lay.bastion_z.x, s * map.lay.bastion_z.y)
		_box(trim, Vector3(fx - 0.20, b - 2.0, za), Vector3(fx, b + 0.7, zb))
		_box(trim, Vector3(fx - 0.10, b + 4.6, za), Vector3(fx, b + 4.85, zb))
		_box(trim, Vector3(fx - 0.16, tt - 0.25, za - 0.08), Vector3(fx, tt + 0.02, zb + 0.08))
		var k := za + 0.25
		while k + 0.3 < zb:
			_box(trim, Vector3(fx - 0.14, tt - 0.55, k), Vector3(fx, tt - 0.25, k + 0.3))
			k += 0.7
	# 角樓的城垛
	for zc in map.lay.end_towers:
		for i in 4:
			_box(trim, Vector3(x0 - 1.5, top + 2.4, zc - 3.0 + i * 1.6), Vector3(x0 - 1.0, top + 3.1, zc - 2.0 + i * 1.6 + 0.2))
		_slit(trim, hole, Vector3(x0 - 1.5, b + 5.0, zc), -1.0)
	_commit(trim, _trim_mat())
	_commit(hole, _mat("plains/rock", Color(0.16, 0.15, 0.20)))


## 箭孔：深色的直縫外面一圈石框。at = 牆面上的中心，side = 朝 x 的哪一邊
static func _slit(frame: SurfaceTool, hole: SurfaceTool, at: Vector3, side: float) -> void:
	var fr := func(st: SurfaceTool, y0: float, y1: float, z0: float, z1: float, d: float) -> void:
		_box(st, Vector3(minf(at.x, at.x + side * d), at.y + y0, at.z + z0), Vector3(maxf(at.x, at.x + side * d), at.y + y1, at.z + z1))
	fr.call(hole, -0.55, 0.55, -0.08, 0.08, 0.03)
	fr.call(hole, -0.08, 0.08, -0.24, 0.24, 0.03)
	fr.call(frame, 0.55, 0.75, -0.34, 0.34, 0.08)
	fr.call(frame, -0.75, -0.55, -0.34, 0.34, 0.08)


func _build_gate() -> void:
	var b := map.base_y
	var gh := map.lay.gate_half
	var y1 := b + map.lay.gate_tunnel_h
	var x0 := map.lay.wall_x0
	if not SiegeFront.has(map.lay.wall_style):
		_build_arch(b, gh, y1, x0)
	# 門釘（城門節點自己的座標）
	var st := _begin()
	for y: float in [0.0, 2.4]:
		for i in 9:
			var z := -2.2 + i * 0.55
			_box(st, Vector3(-0.38, y - 0.07, z - 0.07), Vector3(-0.30, y + 0.07, z + 0.07))
	_studs = _commit(st, _mat("plains/rock", Color(1.0, 0.92, 0.78), 0), map._gate_mesh)


## 門拱：門洞上緣兩個角用階梯狀石塊補成拱形（3.6 公尺以上，騎馬的人也碰不到）
func _build_arch(b: float, gh: float, y1: float, x0: float) -> void:
	var arch := _begin()
	for s: float in [-1.0, 1.0]:
		for i in 6:
			var w := gh * (1.0 - sqrt(1.0 - pow((i + 0.5) / 6.0, 2.0)))
			var ya := y1 - 1.3 + 1.3 * i / 6.0
			var z_in := s * (gh - w)
			_box(arch, Vector3(x0 - 0.12, ya, minf(z_in, s * gh)), Vector3(map.lay.wall_x1 + 0.06, ya + 1.3 / 6.0 + 0.01, maxf(z_in, s * gh)))
		# 門柱
		_box(arch, Vector3(x0 - 0.14, b - 1.0, minf(s * gh, s * (gh + 0.45))), Vector3(x0, y1, maxf(s * gh, s * (gh + 0.45))))
	_box(arch, Vector3(x0 - 0.18, y1, -gh - 0.45), Vector3(x0, y1 + 0.45, gh + 0.45))
	_box(arch, Vector3(x0 - 0.26, y1 - 0.12, -0.28), Vector3(x0, y1 + 0.6, 0.28))      # 拱心石
	_commit(arch, _trim_mat()).position.z = map.lay.gate_z


func _build_keep() -> void:
	if not map.lay.keep:
		return
	var b := map.terrain.get_height(54.0, 0.0)
	var trim := _begin()
	var hole := _begin()
	# 主堡：頂緣線腳、城垛、窗
	_box(trim, Vector3(47.8, b + 12.6, -9.2), Vector3(60.2, b + 13.1, 9.2))
	for i in 5:
		_box(trim, Vector3(47.8, b + 13.1, -6.2 + i * 2.6), Vector3(48.4, b + 14.0, -4.8 + i * 2.6))
	for y: float in [4.0, 8.5]:
		for zc: float in [-3.6, 0.0, 3.6]:
			_slit(trim, hole, Vector3(48.0, b + y, zc), -1.0)
	for zc: float in [-9.0, 9.0]:
		_box(trim, Vector3(46.3, b + 15.6, zc - 2.7), Vector3(51.7, b + 16.0, zc + 2.7))
		_slit(trim, hole, Vector3(46.5, b + 10.0, zc), -1.0)
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 4.1
		cone.height = 5.0
		cone.radial_segments = 4
		cone.rings = 1
		var mi := MeshInstance3D.new()
		mi.mesh = cone
		mi.material_override = _mat("siege/roof")
		mi.position = Vector3(49.0, b + 18.5, zc)
		mi.rotation.y = PI * 0.25
		add_child(mi)
	_commit(trim, _trim_mat())
	_commit(hole, _mat("plains/rock", Color(0.16, 0.15, 0.20)))


## 城門兩側塔樓正面各掛一面守方的旗
func _build_banners() -> void:
	_banner = ShaderMaterial.new()
	_banner.shader = load("res://shaders/hd_banner.gdshader")
	_banner.set_shader_parameter("tex", HdField.texture("siege/banner"))
	var q := QuadMesh.new()
	q.size = Vector2(1.5, 2.75)
	q.subdivide_depth = 8
	q.material = _banner
	for s: float in [-1.0, 1.0]:
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.position = Vector3(map.lay.bastion_x.x - SiegeFront.banner_out(map.lay.wall_style), map.wall_top() + 0.35, map.lay.gate_z + s * (map.lay.bastion_z.x + map.lay.bastion_z.y) * 0.5)
		mi.rotation.y = -PI * 0.5
		add_child(mi)
