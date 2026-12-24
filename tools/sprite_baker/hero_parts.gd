class_name HeroParts
extends NationRigs
## 有名字的人物（領主、英雄）的裝備零件，格式同 nation_parts_a.gd：一個函式 = 一件裝備，SETS = 每套外型穿哪幾件。
##
## h_guhong      孤鴻（B 國第一大將、長城守軍統帥；規格：Leo 2026-12-24）戰場版，戴盔
## h_guhong_bare 同一套盔甲、不戴盔，城鎮裡用
## 設計：深灰黑鐵札甲、暗紅及膝披風；胸甲、肩甲鑲暗金與暗紅的邊（Leo 2026-12-24：要更像威嚴的將軍），不放獸面、龍紋、寶石。
## 遠看靠「鴻翼盔＋暗紅披風＋寬彎刀」認出是他。

const SETS := {
	"h_guhong": ["armor_guhong", "cape_guhong", "helm_guhong", "weapon_guhong_zhan"],
	"h_guhong_bare": ["armor_guhong", "cape_guhong", "head_guhong", "weapon_guhong_zhan"],
}

const IRON := Color(0.185, 0.19, 0.215)
const IRON_L := Color(0.275, 0.28, 0.31)
const CLOTH := Color(0.105, 0.10, 0.12)
const RED := Color(0.40, 0.055, 0.06)
const RED_D := Color(0.25, 0.04, 0.05)
const OLD_GOLD := Color(0.47, 0.34, 0.15)
const TRIM_GOLD := Color(0.60, 0.43, 0.17)   # 盔甲鑲邊：比扣件亮一點，縮成一兩個像素才看得到
const HAIR := Color(0.075, 0.06, 0.055)
const TAN := Color(0.78, 0.55, 0.39)
const SABRE := Color(0.33, 0.35, 0.40)       # 刀身：暗銀灰
const SABRE_EDGE := Color(0.70, 0.74, 0.80)  # 開鋒的刃口

## 披風下半截跟著動作擺：[起始角, 結束角, 擺動幅度]（度，正 = 往後揚）。沒寫的動作用 CAPE_REST
const CAPE_REST := [6.0, 6.0, 2.0]
const CAPE_SWING := {
	"walk": [14.0, 14.0, 5.0], "run": [38.0, 38.0, 7.0],
	"death": [6.0, 0.0, 0.0], "fall_getup": [0.0, 6.0, 0.0],
	"slam": [10.0, 24.0, 0.0], "heavy_a": [10.0, 20.0, 0.0], "heavy_b": [10.0, 20.0, 0.0],
}
const CAPE_RIDE := [62.0, 62.0, 3.0]         # 騎馬：披在馬臀上，不會插進馬背

## 單面刃的刀要轉手腕，刀刃才會朝著砍過去的方向：每個動作繞刀身轉幾度（動作名開頭，寫在前面的先比對；走路、騎馬版相同）。
## 0 = 刃朝左（右往左砍、猛擊）、180 = 刃朝右（左往右砍）、-90 = 刃朝下（突刺）。沒寫的（站、走、跑）刃朝右前方
const EDGE_ROLL := [["heavy_ready_a", 0.0], ["heavy_ready_b", 180.0], ["heavy_a", 0.0], ["heavy_b", 180.0], ["slam", 0.0], ["thrust", -90.0], ["parry", 180.0]]
const EDGE_REST := -135.0


## 重裝札甲：多層甲片胸甲、簡單的分層肩甲、皮腰帶，腿裙分左右兩片（騎馬時跟著腿）
static func armor_guhong(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": CLOTH, "fore": IRON_L, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": RED_D, "shin": IRON, "shin_n": "MetalGreave", "boot": LEATHER_D, "w": 1.13})
	_lames(spine, "MetalScale", [0.47, 0.20, 0.145], [0.02, 0.222, 0.182], 6, IRON_L, IRON)
	# 胸口護心甲：暗金寬邊、暗紅內框、中間素面鐵甲；左胸下方一片後來補上的甲片
	var plate := [[-0.150, 0.415], [0.150, 0.415], [0.165, 0.27], [0.0, 0.185], [-0.165, 0.27]]
	_slab(spine, "MetalPlateRim", plate, TRIM_GOLD, "blade", 0.168, 0.018)
	_slab(spine, "PlateLine", _scaled(plate, 0.80), RED, "blade", 0.176, 0.020)
	_slab(spine, "MetalPlate", _scaled(plate, 0.60), IRON_L, "blade", 0.184, 0.022)
	_box(spine, "MetalPatch", Vector3(0.075, 0.07, 0.02), Vector3(0.12, 0.12, 0.172), STEEL_D, Vector3(-4, 34, 7))
	_loft(spine, "MetalWaist", [[0.075, 0.226, 0.187], [0.045, 0.229, 0.190]], TRIM_GOLD)
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.05, 0.15, 0.03), Vector3(0.135 * s, 0.445, 0.128), LEATHER_D, Vector3(-34, 0, 0))
	_loft(hips, "Belt", [[0.13, 0.232, 0.194], [0.03, 0.238, 0.20]], LEATHER)
	_cyl(hips, "MetalBuckle", 0.058, 0.064, 0.03, Vector3(0, 0.08, 0.212), OLD_GOLD, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.19, 0.165], [-0.32, 0.27, 0.235]], RED_D)
	# 正中間一片護襠甲
	for k in 3:
		_box(hips, "MetalTasset", Vector3(0.15 - 0.012 * k, 0.095, 0.02), Vector3(0, -0.03 - 0.088 * k, 0.212 + 0.018 * k), IRON_L if k % 2 == 0 else IRON, Vector3(-10, 0, 0))
	for arc in [Vector2(0.42, PI - 0.36), Vector2(PI + 0.36, TAU - 0.42)]:
		_lames(hips, "MetalTasset", [0.03, 0.224, 0.19], [-0.16, 0.265, 0.232], 2, IRON_L, IRON, arc)
	for s in ["L", "R"]:
		var leg := _j(root, "Leg" + s)
		var knee := _j(root, "Knee" + s)
		_lames(leg, "MetalTasset", [-0.04, 0.126, 0.146], [-0.38, 0.136, 0.164], 4, IRON_L, IRON)
		_loft(leg, "TassetHem", [[-0.36, 0.150, 0.178], [-0.40, 0.153, 0.181]], RED)
		_loft(leg, "MetalTassetHem", [[-0.40, 0.154, 0.182], [-0.43, 0.156, 0.184]], TRIM_GOLD)
		_ball(knee, "MetalKnee", Vector3(0.17, 0.15, 0.10), Vector3(0, 0.0, 0.075), IRON_L)
		var sh := _j(root, "Shoulder" + s)
		# 肩甲：圓頂鑲一圈暗金，下面三排甲片，第二排暗紅，最下緣暗紅底、暗金邊
		_ball(sh, "MetalCap", Vector3(0.29, 0.21, 0.31), Vector3(0, 0.05, 0), IRON_L)
		_loft(sh, "MetalCapRim", [[0.055, 0.147, 0.157], [0.020, 0.153, 0.163]], TRIM_GOLD)
		_lames(sh, "MetalSleeve", [0.02, 0.140, 0.150], [-0.19, 0.155, 0.165], 3, IRON, RED)
		_loft(sh, "SleeveHem", [[-0.17, 0.163, 0.173], [-0.21, 0.166, 0.176]], RED_D)
		_loft(sh, "MetalSleeveHem", [[-0.21, 0.167, 0.177], [-0.245, 0.169, 0.179]], TRIM_GOLD)
		_loft(sh, "TeamBand", [[-0.245, 0.112, 0.118], [-0.30, 0.108, 0.114]], TEAM)
		_loft(_j(root, "Elbow" + s), "MetalCuff", [[-0.195, 0.076, 0.076], [-0.225, 0.074, 0.074]], OLD_GOLD)
	# 腰側垂下的陣營色布帶（背後有披風，放前面才看得到）
	_box(hips, "TeamSash", Vector3(0.075, 0.30, 0.025), Vector3(0.15, -0.10, 0.205), TEAM, Vector3(-9, 24, 3))


## 暗紅披風：肩到腰一段掛在上身，腰到膝一段自己的關節，走、跑、騎馬時往後揚
static func cape_guhong(root: Node3D) -> void:
	var spine := _j(root, "Spine")
	var back := Vector2(1.75, TAU - 1.75)
	_loft(_j(root, "Neck"), "Scarf", [[0.07, 0.115, 0.11], [0.02, 0.17, 0.14], [-0.04, 0.215, 0.155]], RED)
	_loft(spine, "Cape", [[0.49, 0.24, 0.16], [0.36, 0.30, 0.22, -0.01], [0.16, 0.31, 0.26, -0.03], [-0.02, 0.32, 0.275, -0.05]], RED, back, 18)
	var low := ProceduralRigs._joint(spine, "CapeLow", Vector3(0, 0.0, -0.30))
	low.rotation_degrees.x = CAPE_REST[0]
	_loft(low, "Cape", [[0.0, 0.325, 0.28, 0.20], [-0.24, 0.35, 0.29, 0.19], [-0.47, 0.375, 0.30, 0.18]], RED, back, 18)
	_loft(low, "CapeEdge", [[-0.44, 0.377, 0.303, 0.18], [-0.50, 0.38, 0.306, 0.18]], RED_D, back, 18)
	var ap := root.get_node("AnimationPlayer") as AnimationPlayer
	for an in ap.get_animation_list():
		var a := ap.get_animation(an)
		var w: Array = CAPE_RIDE if an.begins_with("ride_") else CAPE_SWING.get(an.trim_prefix("walk_"), CAPE_SWING["walk"] if an.begins_with("walk") else CAPE_REST)
		var ti := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(ti, NodePath(str(root.get_path_to(low))))
		for k in 13:
			var t := k / 12.0
			a.rotation_track_insert_key(ti, t * a.length, Quaternion(Vector3.RIGHT, deg_to_rad(lerpf(w[0], w[1], t) + w[2] * sin(t * TAU * 2.0))))


static func _face_guhong(root: Node3D) -> Node3D:
	# 國字臉：下顎寬、濃眉、短鬍渣，曬黑的膚色
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.255, 0.29, 0.25), Vector3(0, 0.13, 0.01), TAN)
	_box(head, "FaceJaw", Vector3(0.175, 0.10, 0.12), Vector3(0, 0.045, 0.055), TAN)
	_box(head, "Beard", Vector3(0.10, 0.035, 0.02), Vector3(0, 0.012, 0.115), HAIR.lerp(TAN, 0.25))
	_box(head, "Beard", Vector3(0.085, 0.018, 0.02), Vector3(0, 0.072, 0.128), HAIR.lerp(TAN, 0.15))
	for s in [1.0, -1.0]:
		_box(head, "Eye", Vector3(0.036, 0.028, 0.03), Vector3(0.056 * s, 0.135, 0.125), DARK)
		_box(head, "Hair", Vector3(0.068, 0.022, 0.03), Vector3(0.058 * s, 0.172, 0.126), HAIR, Vector3(0, 0, 5 * s))
	return head


## 戰場的頭盔「鴻翼盔」：高盔頂、眉前一隻展翅的飛鴻（兩翼往上往後張開）、護頰與暗紅鑲邊的大護頸，長纓垂到肩後
static func helm_guhong(root: Node3D) -> void:
	var head := _face_guhong(root)
	_lames(head, "MetalNape", [0.20, 0.164, 0.169], [-0.08, 0.240, 0.226], 4, IRON_L, IRON, Vector2(0.86, TAU - 0.86))
	_loft(head, "NapeHem", [[-0.07, 0.250, 0.236], [-0.105, 0.254, 0.240]], RED, Vector2(0.86, TAU - 0.86))
	_loft(head, "MetalNapeHem", [[-0.105, 0.255, 0.241], [-0.135, 0.257, 0.243]], TRIM_GOLD, Vector2(0.86, TAU - 0.86))
	for s in [1.0, -1.0]:
		_slab(_cheek(head, s), "MetalCheek", [[-0.045, 0.10], [0.045, 0.10], [0.035, -0.06], [0.0, -0.10], [-0.045, -0.05]], IRON_L, "blade", 0.0, 0.014)
	_loft(head, "MetalDome", [[0.46, 0.02, 0.02], [0.42, 0.075, 0.08], [0.31, 0.148, 0.154], [0.20, 0.166, 0.172]], IRON_L)
	for a in 6:
		var ang := TAU * (a + 0.5) / 6.0
		_box(head, "MetalRib", Vector3(0.022, 0.21, 0.022), Vector3(sin(ang) * 0.122, 0.34, cos(ang) * 0.127), OLD_GOLD, Vector3(-28, rad_to_deg(ang), 0))
	_loft(head, "BrowLine", [[0.262, 0.166, 0.172], [0.235, 0.172, 0.180]], RED)
	_loft(head, "MetalBrow", [[0.235, 0.172, 0.180], [0.185, 0.183, 0.193]], TRIM_GOLD)
	# 飛鴻：中間身體、頭朝上；每邊三根翎，外側最長
	_slab(head, "MetalGoose", [[-0.035, 0.22], [0.0, 0.185], [0.035, 0.22], [0.022, 0.33], [0.0, 0.40], [-0.022, 0.33]], TRIM_GOLD, "blade", 0.185, 0.024)
	for s in [1.0, -1.0]:
		for k in 3:
			var wing := ProceduralRigs._joint(head, "WingMount", Vector3(0.150 * s, 0.245 + 0.028 * k, 0.095 - 0.040 * k))
			wing.rotation_degrees = Vector3(-16, 22 * s, (-46 + 13 * k) * s)
			_slab(wing, "MetalWing", [[-0.026, 0.0], [0.026, 0.0], [0.032, 0.13], [0.0, 0.27 - 0.045 * k], [-0.026, 0.13]], TRIM_GOLD if k != 1 else OLD_GOLD, "blade", 0.0, 0.012)
	_cyl(head, "MetalSpike", 0.018, 0.040, 0.12, Vector3(0, 0.50, 0), TRIM_GOLD)
	for k in 9:
		_ball(head, "Tassel", Vector3(0.115 - 0.004 * k, 0.14, 0.12), Vector3(0, 0.57 + 0.018 * k - 0.0115 * k * k, -0.015 - 0.034 * k), RED)


static func _cheek(head: Node3D, s: float) -> Node3D:
	var j := ProceduralRigs._joint(head, "CheekMount", Vector3(0.135 * s, 0.09, 0.075))
	j.rotation_degrees.y = 62.0 * s
	return j


## 不戴盔：束髮、素面金屬髮冠、髮尾垂到後頸
static func head_guhong(root: Node3D) -> void:
	var head := _face_guhong(root)
	_loft(head, "Hair", [[0.325, 0.03, 0.03, -0.01], [0.30, 0.10, 0.105, -0.01], [0.24, 0.138, 0.140, -0.005], [0.205, 0.142, 0.142, -0.005]], HAIR)
	_loft(head, "Hair", [[0.21, 0.142, 0.142, -0.005], [0.08, 0.140, 0.142, -0.02], [0.0, 0.105, 0.115, -0.03]], HAIR, Vector2(1.25, TAU - 1.25))
	_ball(head, "Hair", Vector3(0.115, 0.12, 0.115), Vector3(0, 0.375, -0.035), HAIR)
	_cyl(head, "MetalCrown", 0.062, 0.066, 0.045, Vector3(0, 0.335, -0.035), OLD_GOLD)
	_box(head, "MetalPin", Vector3(0.20, 0.018, 0.018), Vector3(0, 0.345, -0.035), OLD_GOLD)
	for k in 3:
		_ball(head, "Hair", Vector3(0.12 - 0.02 * k, 0.15, 0.07), Vector3(0, 0.05 - 0.10 * k, -0.150 - 0.012 * k), HAIR)


## 孤鴻斬：雙手重型斬馬刀，全長約 1.55 公尺（刀身 1.15、柄 0.38）。刀背厚、刃往前越寬、整把往刀背方向彎，刀尖上挑。
## 刃在 +X（跟陌刀一樣）；比陌刀寬一倍而且有弧度，遠看才分得出來
static func weapon_guhong_zhan(root: Node3D) -> void:
	var w := ProceduralRigs._joint(_j(root, "WeaponMount"), "GripRoll", Vector3.ZERO)
	var ap := root.get_node("AnimationPlayer") as AnimationPlayer
	for an in ap.get_animation_list():
		var deg := EDGE_REST
		for e in EDGE_ROLL:
			if an.trim_prefix("walk_").trim_prefix("ride_").begins_with(e[0]):
				deg = e[1]
				break
		var a := ap.get_animation(an)
		var ti := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(ti, NodePath(str(root.get_path_to(w))))
		a.rotation_track_insert_key(ti, 0.0, Quaternion(Vector3.UP, deg_to_rad(deg)))
	_cyl(w, "Grip", 0.024, 0.026, 0.38, Vector3(0, -0.115, 0), Color(0.13, 0.085, 0.06))
	for k in 5:
		_cyl(w, "Wrap", 0.028, 0.028, 0.018, Vector3(0, -0.26 + 0.07 * k, 0), CLOTH)
	_cyl(w, "MetalButt", 0.034, 0.030, 0.055, Vector3(0, -0.325, 0), OLD_GOLD)
	_box(w, "MetalGuard", Vector3(0.17, 0.035, 0.075), Vector3(0.005, 0.09, 0), OLD_GOLD)
	# 每站 [高, 刀背 x, 刃線起點 x, 刃口 x]
	var st := [[0.11, -0.045, 0.030, 0.052], [0.35, -0.042, 0.042, 0.070], [0.62, -0.050, 0.046, 0.082], [0.86, -0.070, 0.038, 0.084],
		[1.04, -0.098, 0.012, 0.066], [1.16, -0.124, -0.030, 0.022], [1.26, -0.152, -0.142, -0.132]]
	_blade(w, "MetalBlade", st.map(func(q): return [q[0], q[1], q[2]]), SABRE, 0.017, 0.012)
	_blade(w, "MetalEdge", st.map(func(q): return [q[0], q[2], q[3]]), SABRE_EDGE, 0.012, 0.002)
	# 刀根一隻展翅的飛鴻：兩面各兩筆，低調的暗金
	for z in [0.018, -0.018]:
		for s in [1.0, -1.0]:
			_box(w, "MetalGoose", Vector3(0.036, 0.011, 0.004), Vector3(-0.004 + 0.015 * s, 0.19, z), OLD_GOLD, Vector3(0, 0, 28 * s))


## 彎刀身：每站 [高, 左 x, 右 x]，左右兩邊的半厚度各是 t0、t1；前後兩面加兩側
static func _blade(p: Node3D, n: String, st: Array, c: Color, t0: float, t1: float) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for i in st.size() - 1:
		var a: Array = st[i]
		var b: Array = st[i + 1]
		# 這一段的四個角，順序繞一圈；z = 半厚度
		var ring := [[a[1], a[0], t0], [a[2], a[0], t1], [b[2], b[0], t1], [b[1], b[0], t0]]
		var f := ring.map(func(q): return Vector3(q[0], q[1], q[2]))
		var g := ring.map(func(q): return Vector3(q[0], q[1], -q[2]))
		# Godot 的正面是順時針
		for q in [[f[0], f[3], f[2], f[1]], [g[0], g[1], g[2], g[3]], [g[0], g[3], f[3], f[0]], [f[1], f[2], g[2], g[1]]]:
			for v in [q[0], q[1], q[2], q[0], q[2], q[3]]:
				tool.add_vertex(v)
	tool.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = _n(n)
	mi.mesh = tool.commit()
	mi.mesh.surface_set_material(0, ProceduralRigs._mat(c))
	p.add_child(mi)
