class_name ThrowingAxeRenderer
extends Node3D
## 飛行中、插在地上的投擲斧（2026-12-28 Leo：不同階級的步兵帶不同的斧）。只管畫面，不影響戰鬥。
## 三種外型依武器的 axe_art（WeaponDefs）：1 = 1～2 階的木柄小鐵斧、2 = 3 階的長刃鬍鬚斧、3 = 4 階的鋼刃寬斧（黃銅箍）。
## 模型在程式裡用多邊形拼出來，沒有外部素材。位置直接讀 BattleManager 的箭；同一格原本畫箭的木棍縮成 0（arrow_scale）

const SPIN := 15.0              # 飛行時每秒轉幾弧度
const KINDS := 3
const WOOD := [Color(0.42, 0.29, 0.17), Color(0.33, 0.21, 0.12), Color(0.24, 0.14, 0.09)]
const IRON := [Color(0.42, 0.42, 0.43), Color(0.58, 0.60, 0.63), Color(0.72, 0.76, 0.82)]
const BRASS := Color(0.80, 0.62, 0.26)
const HANDLE := [0.46, 0.54, 0.60]     # 柄長（公尺；比實物略大，遠看才認得出來）
## 斧刃輪廓：(刃的方向 z, 沿著柄 y)，以柄頭為原點
const BLADES := [
	[Vector2(-0.05, 0.05), Vector2(0.06, 0.05), Vector2(0.17, 0.10), Vector2(0.19, 0.00), Vector2(0.17, -0.09), Vector2(0.06, -0.04), Vector2(-0.05, -0.04)],
	[Vector2(-0.06, 0.05), Vector2(0.07, 0.05), Vector2(0.21, 0.12), Vector2(0.24, -0.02), Vector2(0.20, -0.20), Vector2(0.13, -0.19), Vector2(0.09, -0.05), Vector2(-0.06, -0.05)],
	[Vector2(-0.12, 0.02), Vector2(-0.04, 0.06), Vector2(0.08, 0.06), Vector2(0.21, 0.20), Vector2(0.28, 0.08), Vector2(0.28, -0.08), Vector2(0.21, -0.20), Vector2(0.08, -0.06), Vector2(-0.04, -0.05)],
]

var _mm: Array[MultiMesh] = []
var _shown := [0, 0, 0]


func _init() -> void:
	name = "ThrowingAxes"
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for k in KINDS:
		var mesh := axe_mesh(k)
		mesh.surface_set_material(0, mat)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = BattleManager.MAX_ARROWS
		mm.visible_instance_count = 0
		_mm.append(mm)
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-200, -50, -200), Vector3(400, 150, 400))
		add_child(mi)


func render(bm: BattleManager) -> void:
	var n := [0, 0, 0]
	if bm.has_axes():
		for a in BattleManager.MAX_ARROWS:
			if bm.arrow_state[a] == 0:
				continue
			var kind := bm.arrow_axe(a) - 1
			if kind < 0:
				continue
			_mm[kind].set_instance_transform(n[kind], axe_transform(bm.arrow_pos[a], bm.arrow_vel[a],
				bm.battle_time * SPIN + a if bm.arrow_state[a] == 1 else 0.0))
			n[kind] += 1
	for k in KINDS:
		if _shown[k] != n[k]:
			_shown[k] = n[k]
			_mm[k].visible_instance_count = n[k]


## 斧刃朝飛行方向，柄在後；turn = 往前翻滾的角度
static func axe_transform(p: Vector3, v: Vector3, turn: float) -> Transform3D:
	var z := v.normalized() if v.length_squared() > 0.0001 else Vector3.FORWARD
	var x := Vector3.UP.cross(z)
	x = x.normalized() if x.length_squared() > 0.0001 else Vector3.RIGHT
	return Transform3D(Basis(x, z.cross(x), z).rotated(x, turn), p)


## 第 k 種斧頭：重心附近在原點，柄沿 y、刃朝 +z
static func axe_mesh(k: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var len_h: float = HANDLE[k]
	var top := len_h * 0.35
	_box(st, Vector3(0, top - len_h * 0.5 + 0.04, 0), Vector3(0.035, len_h, 0.04), WOOD[k])
	if k == 2:
		_box(st, Vector3(0, top - 0.09, 0), Vector3(0.05, 0.03, 0.055), BRASS)
		_box(st, Vector3(0, top - len_h + 0.06, 0), Vector3(0.05, 0.04, 0.055), BRASS)
	var pts := PackedVector2Array(BLADES[k])
	var tri := Geometry2D.triangulate_polygon(pts)
	for side: float in [-1.0, 1.0]:
		for i in tri:
			var q := pts[i]
			# 刃口薄而亮，靠柄處厚而暗；左右兩面差一點亮度，翻滾時看得出來
			var edge := clampf(q.x / 0.2, 0.0, 1.0)
			st.set_color(IRON[k].darkened(0.35 * (1.0 - edge)) * (1.0 if side > 0.0 else 0.85))
			st.add_vertex(Vector3(side * lerpf(0.035, 0.004, edge), top + q.y, q.x))
	return st.commit()


static func _box(st: SurfaceTool, c: Vector3, size: Vector3, col: Color) -> void:
	for axis in 3:
		for side: float in [-1.0, 1.0]:
			var u := Vector3.ZERO
			var w := Vector3.ZERO
			var n := Vector3.ZERO
			n[axis] = side * size[axis] * 0.5
			u[(axis + 1) % 3] = size[(axis + 1) % 3] * 0.5
			w[(axis + 2) % 3] = size[(axis + 2) % 3] * 0.5
			st.set_color(col.darkened([0.12, 0.0, 0.25][axis]))
			for q: Vector3 in [n - u - w, n + u - w, n + u + w, n - u - w, n + u + w, n - u + w]:
				st.add_vertex(c + q)
