class_name SampleRigs
extends RefCounted
## 美術樣張用的精緻版角色模型（原創，程式生成）。沿用 ProceduralRigs 的骨架與動作，只換外觀。
## 材質名稱決定用途：Team = 陣營布料、Metal = 金屬（吃高光），其餘照顏色。

const STEEL := Color(0.56, 0.60, 0.67)
const STEEL_D := Color(0.40, 0.43, 0.50)
const MAIL := Color(0.42, 0.44, 0.50)
const TEAM := Color(0.90, 0.90, 0.90)
const TEAM_D := Color(0.66, 0.66, 0.68)
const CREAM := Color(0.90, 0.84, 0.70)
const GOLD := Color(0.90, 0.68, 0.26)
const LEATHER := Color(0.46, 0.28, 0.16)
const LEATHER_D := Color(0.27, 0.17, 0.12)
const PANTS := Color(0.36, 0.30, 0.27)
const SKIN := Color(0.92, 0.70, 0.54)
const WOOD := Color(0.58, 0.39, 0.22)
const DARK := Color(0.10, 0.09, 0.11)
const HAIR := Color(0.40, 0.24, 0.13)
const COAT := Color(0.45, 0.27, 0.16)
const COAT_D := Color(0.27, 0.16, 0.11)
const WHITE_COAT := Color(0.86, 0.84, 0.82)
const WHITE_COAT_D := Color(0.62, 0.60, 0.62)


## 一圈一圈疊起來的曲面：rings = [[y, 半寬x, 半深z, 中心z], ...]，arc = 角度範圍（0 = 正前方）
static func loft(parent: Node3D, n: String, rings: Array, c: Color, arc := Vector2(-PI, PI), segs := 14, pos := Vector3.ZERO, rot := Vector3.ZERO) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var p := func(i: int, k: int) -> Vector3:
		var r: Array = rings[i]
		var a := lerpf(arc.x, arc.y, float(k) / segs)
		return Vector3(sin(a) * r[1], r[0], cos(a) * r[2] + (r[3] if r.size() > 3 else 0.0))
	for i in rings.size() - 1:
		for k in segs:
			var a: Vector3 = p.call(i, k)
			var b: Vector3 = p.call(i, k + 1)
			var d: Vector3 = p.call(i + 1, k)
			var e: Vector3 = p.call(i + 1, k + 1)
			for v in ([a, b, d, b, e, d] if rings[i][0] > rings[i + 1][0] else [a, d, b, b, d, e]):
				st.add_vertex(v)
	st.index()
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = n
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, ProceduralRigs._mat(c))
	mi.position = pos
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi


static func ball(parent: Node3D, n: String, size: Vector3, pos: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 16
	m.rings = 8
	var mi := ProceduralRigs._mesh(parent, n, m, pos, c, rot)
	mi.scale = size
	return mi


static func box(p: Node3D, n: String, s: Vector3, pos: Vector3, c: Color, r := Vector3.ZERO) -> MeshInstance3D:
	return ProceduralRigs._box(p, n, s, pos, c, r)


static func cyl(p: Node3D, n: String, r0: float, r1: float, h: float, pos: Vector3, c: Color, r := Vector3.ZERO) -> MeshInstance3D:
	return ProceduralRigs._cyl(p, n, r0, r1, h, pos, c, r, 14)


static func j(root: Node3D, n: String) -> Node3D:
	return root.find_child(n, true, false) as Node3D


static func soldier(look: String) -> Node3D:
	var root := ProceduralRigs.build_knight()
	# 只留骨架與這個兵種要用的武器
	var keep: Dictionary = {"sword": ["Sword"], "spear": ["Spear"], "archer": ["Bow"], "banner": [], "knight": ["Spear"], "captain": ["Sword"]}
	for m in root.find_children("*", "MeshInstance3D", true, false):
		var ok := false
		for k in keep[look]:
			if String(m.name).begins_with(k + "_"):
				ok = true
		if not ok:
			m.get_parent().remove_child(m)
			m.free()
	var heavy := look in ["knight", "captain"]
	var hips := j(root, "Hips")
	var spine := j(root, "Spine")
	var head := j(root, "Head")
	var cloth_n := "Leather" if look == "archer" else "Team"
	var cloth: Color = LEATHER if look == "archer" else TEAM
	# 身體：鎖子甲打底＋外衣，下襬散開
	loft(spine, "MailTorso", [[0.50, 0.10, 0.09], [0.46, 0.22, 0.13], [0.25, 0.225, 0.155], [0.0, 0.18, 0.14]], MAIL)
	loft(spine, cloth_n + "Tabard", [[0.47, 0.17, 0.135], [0.30, 0.205, 0.172], [0.14, 0.20, 0.168], [-0.03, 0.188, 0.155]], cloth)
	loft(hips, cloth_n + "SkirtA", [[0.08, 0.19, 0.155], [-0.12, 0.235, 0.20], [-0.30, 0.275, 0.235]], cloth, Vector2(-1.35, 1.35), 12)
	loft(hips, cloth_n + "SkirtB", [[0.08, 0.19, 0.155], [-0.12, 0.235, 0.20], [-0.30, 0.275, 0.235]], cloth, Vector2(1.75, TAU - 1.75), 12)
	if look != "archer":
		loft(hips, "HemA", [[-0.29, 0.278, 0.238], [-0.345, 0.288, 0.248]], CREAM, Vector2(-1.35, 1.35), 12)
		loft(hips, "HemB", [[-0.29, 0.278, 0.238], [-0.345, 0.288, 0.248]], CREAM, Vector2(1.75, TAU - 1.75), 12)
		# 胸前的家徽：一條直帶加一條橫帶
		box(spine, "CrossV", Vector3(0.075, 0.34, 0.03), Vector3(0, 0.26, 0.168), CREAM, Vector3(-3, 0, 0))
		box(spine, "CrossH", Vector3(0.24, 0.07, 0.03), Vector3(0, 0.31, 0.164), CREAM)
	loft(hips, "MailSkirt", [[0.05, 0.17, 0.14], [-0.34, 0.24, 0.20]], MAIL)
	loft(hips, "Belt", [[0.10, 0.205, 0.172], [0.04, 0.208, 0.175]], LEATHER_D)
	box(hips, "MetalBuckle", Vector3(0.07, 0.06, 0.03), Vector3(0, 0.07, 0.178), GOLD)
	box(hips, "Pouch", Vector3(0.10, 0.12, 0.08), Vector3(-0.21, -0.02, 0.06), LEATHER)
	# 四肢
	for side in [1.0, -1.0]:
		var s := "L" if side > 0.0 else "R"
		var sh := j(root, "Shoulder" + s)
		var el := j(root, "Elbow" + s)
		var arm_c: Color = Color(0.55, 0.47, 0.34) if look == "archer" else MAIL
		loft(sh, "Upper" + s, [[0.04, 0.06, 0.06], [-0.02, 0.085, 0.085], [-0.30, 0.062, 0.062]], arm_c)
		loft(el, "Fore" + s, [[0.03, 0.062, 0.062], [-0.24, 0.05, 0.05]], arm_c)
		loft(el, "MetalBracer" + s if heavy else "Bracer" + s, [[-0.05, 0.074, 0.074], [-0.22, 0.060, 0.060]], STEEL if heavy else LEATHER)
		ball(j(root, "Hand" + s), "Glove" + s, Vector3(0.12, 0.13, 0.12), Vector3(0, -0.03, 0.01), STEEL_D if heavy else LEATHER_D)
		if look != "archer":
			ball(sh, "MetalPauldron" + s, Vector3(0.24, 0.20, 0.25), Vector3(0.01 * side, 0.02, 0), STEEL)
			if heavy:
				loft(sh, "MetalLame" + s, [[-0.02, 0.115, 0.12], [-0.13, 0.105, 0.11]], STEEL_D)
				loft(sh, "MetalTrim" + s, [[-0.02, 0.122, 0.127], [-0.05, 0.122, 0.127]], GOLD)
		var hip := j(root, "Leg" + s)
		var knee := j(root, "Knee" + s)
		loft(hip, "Thigh" + s, [[0.0, 0.10, 0.10], [-0.42, 0.075, 0.075]], MAIL if heavy else PANTS)
		loft(knee, "Shin" + s, [[0.04, 0.078, 0.08], [-0.15, 0.082, 0.088], [-0.38, 0.055, 0.06]], PANTS)
		if look != "archer":
			loft(knee, "MetalGreave" + s, [[0.03, 0.088, 0.095], [-0.14, 0.092, 0.10], [-0.32, 0.066, 0.072]], STEEL, Vector2(-2.0, 2.0))
			ball(knee, "MetalKnee" + s, Vector3(0.17, 0.15, 0.17), Vector3(0, 0.01, 0.03), STEEL_D)
		else:
			loft(knee, "BootTop" + s, [[-0.12, 0.095, 0.10], [-0.36, 0.07, 0.075]], LEATHER_D)
		ball(j(root, "Foot" + s), "Boot" + s, Vector3(0.15, 0.13, 0.30), Vector3(0, -0.03, 0.05), LEATHER_D)
	# 頭
	ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	match look:
		"archer":
			box(head, "EyeL", Vector3(0.035, 0.045, 0.03), Vector3(0.05, 0.14, 0.125), DARK)
			box(head, "EyeR", Vector3(0.035, 0.045, 0.03), Vector3(-0.05, 0.14, 0.125), DARK)
			loft(head, "Hair", [[0.27, 0.10, 0.10], [0.21, 0.135, 0.135, 0.0], [0.12, 0.135, 0.135, -0.02]], HAIR, Vector2(-1.0, 1.0))
			loft(head, "TeamHood", [[0.36, 0.01, 0.01, -0.06], [0.30, 0.10, 0.12, -0.03], [0.20, 0.155, 0.165, -0.02], [0.02, 0.15, 0.16, -0.02]], TEAM, Vector2(0.62, TAU - 0.62))
			loft(j(root, "Neck"), "TeamCowl", [[0.10, 0.13, 0.12], [0.0, 0.22, 0.18], [-0.12, 0.27, 0.21]], TEAM)
			var q := ProceduralRigs._joint(spine, "Quiver", Vector3(-0.10, 0.22, -0.20))
			q.rotation_degrees = Vector3(0, 0, 24)
			cyl(q, "QuiverBody", 0.075, 0.06, 0.50, Vector3.ZERO, LEATHER)
			cyl(q, "QuiverRim", 0.082, 0.082, 0.05, Vector3(0, 0.24, 0), GOLD)
			for k in 4:
				box(q, "Fletch%d" % k, Vector3(0.03, 0.15, 0.03), Vector3(0.035 * cos(k * 1.6), 0.33, 0.035 * sin(k * 1.6)), CREAM)
			box(spine, "Strap", Vector3(0.05, 0.60, 0.36), Vector3(0, 0.20, 0), LEATHER_D, Vector3(0, 0, 32))
		"sword", "banner":
			# 寬沿鐵帽＋鎖甲頭巾
			loft(head, "Coif", [[0.24, 0.13, 0.14], [0.10, 0.145, 0.15, -0.01], [-0.02, 0.15, 0.15], [-0.08, 0.20, 0.17]], MAIL, Vector2(0.6, TAU - 0.6))
			box(head, "EyeL", Vector3(0.035, 0.045, 0.03), Vector3(0.05, 0.13, 0.125), DARK)
			box(head, "EyeR", Vector3(0.035, 0.045, 0.03), Vector3(-0.05, 0.13, 0.125), DARK)
			loft(head, "MetalHat", [[0.38, 0.01, 0.01], [0.35, 0.08, 0.08], [0.28, 0.135, 0.14], [0.215, 0.145, 0.15]], STEEL)
			loft(head, "MetalBrim", [[0.225, 0.14, 0.145], [0.185, 0.235, 0.24]], STEEL_D)
			loft(head, "TeamBand", [[0.255, 0.147, 0.152], [0.215, 0.152, 0.157]], TEAM)
		"spear":
			# 圓盔、護鼻、鎖甲垂簾
			loft(head, "Aventail", [[0.16, 0.152, 0.155], [0.0, 0.165, 0.17], [-0.08, 0.215, 0.19]], MAIL, Vector2(0.55, TAU - 0.55))
			box(head, "EyeL", Vector3(0.035, 0.045, 0.03), Vector3(0.055, 0.13, 0.125), DARK)
			box(head, "EyeR", Vector3(0.035, 0.045, 0.03), Vector3(-0.055, 0.13, 0.125), DARK)
			loft(head, "MetalSkull", [[0.42, 0.01, 0.01], [0.36, 0.07, 0.075], [0.27, 0.14, 0.145], [0.18, 0.155, 0.16]], STEEL)
			loft(head, "MetalBand", [[0.21, 0.162, 0.167], [0.165, 0.162, 0.167]], GOLD)
			box(head, "MetalNasal", Vector3(0.04, 0.14, 0.035), Vector3(0, 0.12, 0.155), STEEL_D)
		"knight", "captain":
			# 全罩盔：平頂桶狀、十字窺孔、盔頂羽飾
			loft(head, "MetalHelm", [[0.37, 0.02, 0.02], [0.355, 0.12, 0.125], [0.20, 0.158, 0.168], [-0.02, 0.150, 0.165], [-0.05, 0.12, 0.13]], STEEL)
			box(head, "Slit", Vector3(0.24, 0.035, 0.06), Vector3(0, 0.19, 0.142), DARK)
			box(head, "MetalRidge", Vector3(0.04, 0.36, 0.04), Vector3(0, 0.16, 0.158), GOLD)
			loft(head, "MetalCrown", [[0.30, 0.150, 0.158], [0.25, 0.158, 0.166]], GOLD)
			for k in 5:
				var t := k / 4.0
				ball(head, "TeamPlume%d" % k, Vector3(0.11, 0.20 - 0.05 * t, 0.17), Vector3(0, 0.47 + 0.06 * sin(t * 2.4) - 0.26 * t * t, 0.03 - 0.29 * t), TEAM if k % 2 == 0 else CREAM)
	head.scale = Vector3.ONE * 1.18      # 頭放大一點，縮成像素後臉與盔形才看得清楚
	# 盾
	if look in ["sword", "spear", "knight"]:
		var mt := ProceduralRigs._joint(j(root, "ShieldMount"), "ShieldFront", Vector3(0.09, 0, 0))
		if look == "spear":
			cyl(mt, "TeamRound", 0.31, 0.31, 0.04, Vector3.ZERO, TEAM, Vector3(0, 0, 90))
			cyl(mt, "MetalRim", 0.34, 0.34, 0.03, Vector3(-0.012, 0, 0), STEEL_D, Vector3(0, 0, 90))
			box(mt, "ArmV", Vector3(0.05, 0.60, 0.09), Vector3(0.004, 0, 0), CREAM)
			ball(mt, "MetalBoss", Vector3(0.14, 0.17, 0.17), Vector3(0.03, 0, 0), STEEL)
		else:
			# 尖底盾：板子沿 Z 方向，-Z 是往下的尖端（舉盾時朝下）
			for layer in [["MetalRim", 1.0, 0.0, STEEL_D], ["TeamFace", 0.86, 0.02, TEAM]]:
				_heater(mt, layer[0], 0.29 * layer[1], 0.76 * layer[1], layer[2], layer[3])
			box(mt, "Pale", Vector3(0.02, 0.09, 0.56), Vector3(0.045, 0, 0.0), CREAM)
			box(mt, "Fess", Vector3(0.02, 0.44, 0.09), Vector3(0.045, 0, 0.12), CREAM)
	# 披風
	if look == "captain" or look == "banner":
		var L := 0.95 if look == "captain" else 0.7
		var cp := ProceduralRigs._joint(spine, "Cape", Vector3(0, 0.46, -0.02))
		loft(cp, "TeamCape", [[0.03, 0.17, 0.12], [-0.06, 0.27, 0.19], [-0.4, 0.33, 0.30, -0.06], [-L, 0.42, 0.40, -0.18]], TEAM, Vector2(1.75, TAU - 1.75), 16)
		loft(cp, "MetalCapeHem", [[-L, 0.42, 0.40, -0.18], [-L - 0.06, 0.43, 0.41, -0.19]], GOLD, Vector2(1.75, TAU - 1.75), 16)
		loft(cp, "FurCollar", [[0.07, 0.13, 0.12], [0.0, 0.24, 0.19], [-0.08, 0.26, 0.20]], CREAM)
	if look == "banner":
		var w := j(root, "WeaponMount")
		var b := ProceduralRigs._joint(w, "BannerPole", Vector3.ZERO)
		b.rotation_degrees.x = -40.0
		cyl(b, "Pole", 0.026, 0.026, 3.3, Vector3(0, 0.9, 0), WOOD)
		cyl(b, "MetalFinial", 0.0, 0.06, 0.22, Vector3(0, 2.64, 0), GOLD)
		# 旗面：波浪形、燕尾
		for part in [["TeamFlagA", 2.45, 2.12], ["FlagMid", 2.12, 1.86], ["TeamFlagB", 1.86, 1.52]]:
			_flag(b, part[0], part[1], part[2], TEAM if String(part[0]).begins_with("Team") else CREAM)
	if look == "knight":
		var w := j(root, "WeaponMount")
		cyl(w, "MetalVamplate", 0.03, 0.13, 0.16, Vector3(0, 0.16, 0), STEEL)
		_flag(w, "TeamPennon", 1.60, 1.34, TEAM, 0.55)
	return root


static func _heater(mt: Node3D, n: String, hw: float, h: float, x: float, c: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array[Vector2] = []
	for k in 9:
		var t := k / 8.0
		pts.append(Vector2(hw * sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, (t - 0.3) / 0.7), 2.0))), 0.36 * h - t * h))
	for k in 8:
		var a := pts[k]
		var b := pts[k + 1]
		for s in [1.0, -1.0]:
			# 盾面往外鼓：中線比邊緣高
			var v := [Vector3(x + 0.07, 0, a.y), Vector3(x, a.x * s, a.y), Vector3(x + 0.07, 0, b.y), Vector3(x + 0.07, 0, b.y), Vector3(x, a.x * s, a.y), Vector3(x, b.x * s, b.y)]
			if s > 0.0:
				v.reverse()
			for q in v:
				st.add_vertex(q - Vector3(0.05, 0, 0))
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = n
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, ProceduralRigs._mat(c))
	mt.add_child(mi)


static func _flag(b: Node3D, n: String, y0: float, y1: float, c: Color, length := 1.15) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var N := 12
	var f := func(k: int, y: float) -> Vector3:
		var t := float(k) / N
		return Vector3(0.02 + t * length, y - 0.10 * t * t, 0.10 * sin(t * 7.0) * t)
	for k in N:
		var a: Vector3 = f.call(k, y0)
		var e: Vector3 = f.call(k + 1, y0)
		var d: Vector3 = f.call(k, y1)
		var g: Vector3 = f.call(k + 1, y1)
		for v in [a, e, d, e, g, d]:
			st.add_vertex(v)
	st.index()
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = n
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, ProceduralRigs._mat(c))
	b.add_child(mi)


static func horse(white: bool) -> Node3D:
	var root := ProceduralRigs.build_horse()
	for m in root.find_children("*", "MeshInstance3D", true, false):
		m.get_parent().remove_child(m)
		m.free()
	var c := WHITE_COAT if white else COAT
	var cd := WHITE_COAT_D if white else COAT_D
	var body := j(root, "Body")
	ball(body, "Barrel", Vector3(0.60, 0.68, 1.65), Vector3(0, 0, -0.02), c)
	ball(body, "Rump", Vector3(0.60, 0.70, 0.78), Vector3(0, 0.02, -0.52), c)
	ball(body, "Chest", Vector3(0.56, 0.70, 0.70), Vector3(0, 0.02, 0.55), c)
	# 馬衣：一整片布從背上垂到膝蓋，下緣一圈鑲邊
	loft(body, "TeamCapTop", [[0.44, 0.02, 0.60, -0.05], [0.41, 0.22, 0.88, -0.03], [0.24, 0.39, 1.02, -0.03], [0.0, 0.42, 1.05, -0.03], [-0.20, 0.435, 1.07, -0.03]], TEAM, Vector2(-PI, PI), 24)
	loft(body, "CapHem", [[-0.19, 0.44, 1.075, -0.03], [-0.29, 0.45, 1.085, -0.03]], CREAM, Vector2(-PI, PI), 24)
	for sx in [1.0, -1.0]:
		box(body, "EmbV%d" % sx, Vector3(0.03, 0.32, 0.09), Vector3(0.425 * sx, 0.02, -0.52), CREAM)
		box(body, "EmbH%d" % sx, Vector3(0.03, 0.08, 0.24), Vector3(0.425 * sx, 0.07, -0.52), CREAM)
	box(body, "SaddleSeat", Vector3(0.40, 0.10, 0.52), Vector3(0, 0.42, 0.02), LEATHER)
	box(body, "MetalPommel", Vector3(0.24, 0.20, 0.07), Vector3(0, 0.50, 0.28), GOLD)
	box(body, "Cantle", Vector3(0.34, 0.22, 0.07), Vector3(0, 0.50, -0.25), LEATHER_D)
	j(root, "Saddle").position.y = 0.44
	var neck := j(root, "Neck")
	loft(neck, "NeckMesh", [[0.74, 0.11, 0.16], [0.35, 0.14, 0.23], [-0.05, 0.20, 0.34]], c)
	loft(neck, "TeamNeckCloth", [[0.56, 0.145, 0.215], [0.25, 0.18, 0.28], [-0.10, 0.25, 0.40]], TEAM)
	loft(neck, "NeckHem", [[0.60, 0.145, 0.21], [0.54, 0.152, 0.225]], CREAM)
	for k in 7:
		ball(neck, "Mane%d" % k, Vector3(0.09, 0.20, 0.15), Vector3(0, 0.05 + k * 0.115, -0.20 - 0.10 * (1.0 - k / 6.0)), DARK if not white else WHITE_COAT_D)
	var head := j(root, "HeadJ")
	ball(head, "HeadMesh", Vector3(0.25, 0.32, 0.46), Vector3(0, 0.0, 0.10), c)
	ball(head, "Muzzle", Vector3(0.19, 0.23, 0.40), Vector3(0, -0.03, 0.36), c)
	ball(head, "Nose", Vector3(0.18, 0.18, 0.16), Vector3(0, -0.05, 0.50), cd)
	loft(head, "MetalChanfron", [[0.17, 0.06, 0.05, 0.04], [0.15, 0.10, 0.18, 0.18], [0.08, 0.12, 0.26, 0.22]], STEEL)
	ball(head, "TeamHeadPlume", Vector3(0.09, 0.24, 0.14), Vector3(0, 0.28, 0.02), TEAM)
	for sx in [1.0, -1.0]:
		ball(head, "Eye%d" % sx, Vector3(0.04, 0.06, 0.06), Vector3(0.115 * sx, 0.05, 0.17), DARK)
		cyl(head, "Ear%d" % sx, 0.0, 0.04, 0.15, Vector3(0.07 * sx, 0.20, -0.04), cd, Vector3(-15, 0, -10 * sx))
	box(head, "Bridle", Vector3(0.215, 0.24, 0.035), Vector3(0, -0.02, 0.34), LEATHER_D)
	var tail := j(root, "Tail")
	for k in 5:
		ball(tail, "TailMesh%d" % k, Vector3(0.13 - 0.012 * k, 0.24, 0.15 - 0.015 * k), Vector3(0, 0.06 + k * 0.14, 0), DARK if not white else WHITE_COAT_D)
	for ln in ["FL", "FR", "HL", "HR"]:
		var hip := j(root, "Leg" + ln)
		var knee := j(root, "Knee" + ln)
		loft(hip, "UpperLeg" + ln, [[0.05, 0.12, 0.16], [-0.44, 0.065, 0.07]], c)
		loft(knee, "LowerLeg" + ln, [[0.03, 0.065, 0.07], [-0.30, 0.042, 0.045], [-0.44, 0.06, 0.065]], c)
		loft(knee, "Sock" + ln, [[-0.28, 0.05, 0.052], [-0.45, 0.072, 0.078]], CREAM if not white else cd)
		cyl(knee, "Hoof" + ln, 0.06, 0.08, 0.09, Vector3(0, -0.48, 0.01), DARK)
	return root
