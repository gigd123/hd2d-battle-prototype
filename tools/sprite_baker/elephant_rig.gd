class_name ElephantRig
extends RefCounted
## 赤日綠洲的戰象（2026-12-24）：肩高約 2.8 公尺，象背木製塔座，駕象人騎在頸上、塔裡後方站一名長矛手；
## 前方的弓手是兵種本身（look o_elephant），坐在 Saddle 錨點上，跟騎兵用同一套合成。
##
## 關節名稱與動作名稱跟 MountRigs 的馬一樣（Body、Neck、HeadJ、LegFL、KneeFL…），烘圖與遊戲端不用另外處理；
## 多了象鼻 Trunk0～5、耳朵 EarL／EarR。單位公尺，臉朝 +Z。

const M := preload("res://tools/sprite_baker/mount_rigs.gd")
const C := preload("res://tools/art_sample/sample_rigs.gd")

const SKIN := Color(0.315, 0.290, 0.275)
const SKIN_D := Color(0.235, 0.215, 0.205)
const SKIN_L := Color(0.36, 0.305, 0.285)      # 耳緣、鼻端偏粉的皮膚
const IVORY := Color(0.62, 0.56, 0.44)
const WOOD := Color(0.30, 0.185, 0.10)

const BODY_Y := 1.98             # 身體中心離地
const HIP_Y := -0.40
const L_UP := 0.80
const L_LO := 0.80
const HZ := {"FL": 0.95, "FR": 0.95, "HL": -1.02, "HR": -1.02}
const TRUNK := 6                 # 象鼻節數
const TRUNK_L := 0.27


static func build() -> Node3D:
	var P := ProceduralRigs
	var root := Node3D.new()
	root.name = "ElephantO"
	var rig := P._joint(root, "Rig", Vector3.ZERO)
	var body := P._joint(rig, "Body", Vector3(0, BODY_Y, 0))
	var neck := P._joint(body, "Neck", Vector3(0, 0.22, 1.22))
	var head := P._joint(neck, "HeadJ", Vector3(0, 0.16, 0.42))
	var up: Node3D = head
	for i in TRUNK:
		up = P._joint(up, "Trunk%d" % i, Vector3(0, -0.32, 0.36) if i == 0 else Vector3(0, -TRUNK_L, 0))
	for s in [["EarL", 1.0], ["EarR", -1.0]]:
		P._joint(head, s[0], Vector3(0.36 * float(s[1]), 0.20, -0.08))
	P._joint(body, "Tail", Vector3(0, 0.30, -1.52))
	P._marker(body, "Saddle", Vector3(0, 1.22, 0.16))
	for ln: String in HZ:
		var hip := P._joint(body, "Leg" + ln, Vector3(0.36 if ln.ends_with("L") else -0.36, HIP_Y, HZ[ln]))
		P._joint(hip, "Knee" + ln, Vector3(0, -L_UP, 0))
	_body(root)
	_head(root)
	_gear(root)
	_crew(body, "o_scimitar_cav", Vector3(0, 0.92, 1.16), "Mahout", false)
	_crew(body, "o_spearman", Vector3(0, 1.26, -0.52), "Crew", true)
	# 表面花紋（hd_capture.gdshader 的 surface）：布褶、磨舊的皮、木頭
	for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		var nm := String(mi.name)
		if mi.has_meta("pattern") or nm.begins_with("Mahout") or nm.begins_with("Crew"):
			continue
		if nm.contains("Cloth") or nm.begins_with("Caparison") or nm.contains("Pennon"):
			mi.set_meta("pattern", 1)
		elif nm.begins_with("Metal"):
			mi.set_meta("pattern", 4)
		elif not (nm.begins_with("Eye") or nm.begins_with("Tusk") or nm.begins_with("Hoof")):
			mi.set_meta("pattern", 6)
	P._add_player(root, {
		"idle": [_idle, 1.6, true],
		"trot": [_walk.bind(0.55, 0.16, 0.62), 0.9, true],
		"gallop": [_walk.bind(0.74, 0.24, 0.50), 0.7, true],
		"death": [_death, 0.9, false],
		"graze": [_graze, 2.0, true],
	})
	return root


# ---------------------------------------------------------------------------
# 外觀
# ---------------------------------------------------------------------------
static func _body(root: Node3D) -> void:
	var body := M.j(root, "Body")
	# 亞洲象：背中央拱起、臀往下斜、肚子大
	M.tube(body, "Barrel", [[-1.62, 0.05, 0.10, 0.10], [-1.54, 0.34, 0.42, 0.04], [-1.28, 0.56, 0.68, -0.02], [-0.85, 0.65, 0.80, 0.01], [-0.25, 0.70, 0.86, 0.02],
		[0.35, 0.69, 0.84, 0.00], [0.90, 0.60, 0.76, 0.04], [1.25, 0.46, 0.60, 0.12], [1.50, 0.36, 0.46, 0.20], [1.60, 0.10, 0.16, 0.22]], SKIN)
	C.ball(body, "Withers", Vector3(0.70, 0.50, 0.80), Vector3(0, 0.58, 0.95), SKIN)
	var tail := M.j(root, "Tail")
	C.loft(tail, "TailMesh", [[0.02, 0.055, 0.055], [-0.45, 0.032, 0.032], [-0.95, 0.022, 0.022]], SKIN_D)
	C.ball(tail, "TailTuft", Vector3(0.09, 0.30, 0.09), Vector3(0, -1.05, 0), C.DARK)
	for ln: String in HZ:
		var hip := M.j(root, "Leg" + ln)
		var knee := M.j(root, "Knee" + ln)
		var f := ln.begins_with("F")
		C.ball(hip, "Haunch" + ln, Vector3(0.50, 1.00, 0.72) if f else Vector3(0.56, 1.10, 0.92), Vector3(0, 0.12, 0.0 if f else 0.06), SKIN)
		C.loft(hip, "UpperLeg" + ln, [[0.05, 0.245, 0.29], [-0.30, 0.215, 0.245], [-0.62, 0.180, 0.200], [-0.86, 0.172, 0.188]], SKIN)
		C.ball(knee, "KneeCap" + ln, Vector3(0.345, 0.30, 0.375), Vector3(0, 0, 0.01 if f else -0.02), SKIN)
		C.loft(knee, "Cannon" + ln, [[0.04, 0.172, 0.190], [-0.34, 0.158, 0.170], [-0.58, 0.178, 0.190], [-0.74, 0.205, 0.220], [-0.80, 0.200, 0.215]], SKIN_D)
		C.ball(knee, "Sole" + ln, Vector3(0.38, 0.05, 0.41), Vector3(0, -0.79, 0), SKIN_D.darkened(0.2))
		for t in 4:                                    # 腳趾甲
			var a := (t - 1.5) * 0.52
			C.ball(knee, "Hoof%s%d" % [ln, t], Vector3(0.095, 0.10, 0.05), Vector3(sin(a) * 0.195, -0.735, cos(a) * 0.210), IVORY.darkened(0.25), Vector3(0, rad_to_deg(a), 0))


static func _head(root: Node3D) -> void:
	var P := ProceduralRigs
	var neck := M.j(root, "Neck")
	C.ball(neck, "NeckMesh", Vector3(0.84, 1.02, 0.95), Vector3(0, 0.0, 0.05), SKIN)
	var head := M.j(root, "HeadJ")
	C.ball(head, "HeadMesh0", Vector3(0.80, 0.98, 0.86), Vector3(0, 0.02, 0.06), SKIN)
	for sx: float in [1.0, -1.0]:
		C.ball(head, "HeadMeshDome%d" % sx, Vector3(0.44, 0.44, 0.50), Vector3(0.15 * sx, 0.38, 0.0), SKIN)      # 頭頂兩個隆起
		C.ball(head, "HeadMeshCheek%d" % sx, Vector3(0.30, 0.52, 0.46), Vector3(0.25 * sx, -0.20, 0.14), SKIN)
		C.ball(head, "HeadMeshBrow%d" % sx, Vector3(0.14, 0.12, 0.20), Vector3(0.335 * sx, 0.10, 0.24), SKIN_D)
		C.ball(head, "Eye%d" % sx, Vector3(0.05, 0.065, 0.085), Vector3(0.385 * sx, 0.035, 0.26), C.DARK)
		# 象牙：往前下方伸再往上翹，兩道銅箍、尖端包鐵
		var p := [Vector3(0.22, -0.30, 0.30), Vector3(0.28, -0.56, 0.58), Vector3(0.31, -0.66, 0.90), Vector3(0.27, -0.58, 1.20), Vector3(0.20, -0.42, 1.42)]
		var r := [0.082, 0.076, 0.066, 0.050, 0.018]
		var m := Vector3(sx, 1, 1)
		for i in 4:
			P._seg(head, "Tusk%d%d" % [sx, i], p[i] * m, p[i + 1] * m, r[i], r[i + 1], IVORY if i < 3 else TribeParts.IRON)
		for t: float in [0.35, 0.75]:
			P._seg(head, "TuskRing%d%d" % [sx, t * 100], (p[1] as Vector3).lerp(p[2], t - 0.1) * m, (p[1] as Vector3).lerp(p[2], t + 0.1) * m, 0.088, 0.086, TribeParts.BRASS)
		# 亞洲象的耳朵：下緣尖的扇形，往後外方張開
		var ear := M.j(root, "EarL" if sx > 0.0 else "EarR")
		var u := Vector3(0.62, 0.0, -0.78).normalized()
		var v := Vector3(0.10, 1.0, 0.0).normalized()
		var pts := [Vector2(-0.02, 0.22), Vector2(0.18, 0.32), Vector2(0.44, 0.26), Vector2(0.58, 0.04), Vector2(0.54, -0.24), Vector2(0.38, -0.50), Vector2(0.24, -0.66), Vector2(0.12, -0.52), Vector2(0.02, -0.30), Vector2(-0.04, 0.0)]
		var ctr := Vector2(0.24, -0.08)
		M._plate(ear, "EarRim", pts, Vector3(0.012, 0, -0.012), u, v, m, 0.035, SKIN_L)
		M._plate(ear, "EarMesh", pts.map(func(q: Vector2) -> Vector2: return ctr + (q - ctr) * 0.90), Vector3(0.012, 0, -0.012), u, v, m, 0.065, SKIN_D)
	# 象鼻：一節一節變細，隔節深一點看得出皺褶
	for i in TRUNK:
		var a := lerpf(0.185, 0.060, float(i) / TRUNK)
		var b := lerpf(0.185, 0.060, float(i + 1) / TRUNK)
		var tr := M.j(root, "Trunk%d" % i)
		C.loft(tr, "TrunkMesh%d" % i, [[0.09 if i == 0 else 0.02, a * 0.98, a], [-TRUNK_L * 0.5, (a + b) * 0.5, (a + b) * 0.5], [-TRUNK_L - 0.02, b, b]], SKIN)
		for w in 2:
			var y := -TRUNK_L * (0.28 + 0.5 * w)
			var q := lerpf(a, b, 0.28 + 0.5 * w) + 0.008
			C.loft(tr, "TrunkFold%d%d" % [i, w], [[y + 0.022, q - 0.012, q - 0.012], [y, q, q], [y - 0.022, q - 0.012, q - 0.012]], SKIN_D)
	C.ball(M.j(root, "Trunk0"), "TrunkRoot", Vector3(0.42, 0.40, 0.42), Vector3(0, 0.06, -0.06), SKIN)
	C.ball(M.j(root, "Trunk%d" % (TRUNK - 1)), "TrunkTip", Vector3(0.13, 0.09, 0.14), Vector3(0, -TRUNK_L, 0.01), SKIN_L)


## 戰具：鐵片額甲、赭紅大披布、皮鱗胸甲、木塔座與日紋盾
static func _gear(root: Node3D) -> void:
	var O := NationPartsO
	var body := M.j(root, "Body")
	var head := M.j(root, "HeadJ")
	# 額甲：由上到下幾排鐵片，中間一枚銅日輪
	for i in 5:
		var t := i / 4.0
		C.box(head, "MetalChanfron%d" % i, Vector3(lerpf(0.52, 0.30, t), 0.17, 0.05), Vector3(0, lerpf(0.47, -0.10, t), [0.30, 0.42, 0.475, 0.50, 0.505][i]),
			O.O_BLUE_IRON if i % 2 == 0 else O.O_BLUE_IRON_D, Vector3([-38, -18, -6, 0, 4][i], 0, 0))
	C.ball(head, "MetalChanfronSun", Vector3(0.24, 0.24, 0.10), Vector3(0, 0.20, 0.50), TribeParts.BRASS)
	for i in 8:
		var a := i * TAU / 8.0
		C.box(head, "MetalChanfronRay%d" % i, Vector3(0.035, 0.10, 0.04), Vector3(sin(a) * 0.155, 0.20 + cos(a) * 0.155, 0.495), TribeParts.BRASS, Vector3(0, 0, -rad_to_deg(a)))
	C.ball(head, "TeamHeadPlume", Vector3(0.12, 0.34, 0.20), Vector3(0, 0.70, 0.04), C.TEAM, Vector3(-28, 0, 0))
	# 大披布：赭紅底、沙色寬邊；上面再一條窄的陣營色鞍布
	var cl := [[-1.18, 0.60, 0.76, -0.20], [-0.80, 0.715, 0.86, -0.34], [-0.20, 0.755, 0.905, -0.40], [0.35, 0.745, 0.88, -0.36], [0.78, 0.68, 0.83, -0.22]]
	M.cloth(body, "Caparison", cl, O.RUST.darkened(0.18))
	M.cloth(body, "CaparisonHem", cl.map(func(q): return [q[0] * 1.012, q[1] + 0.018, q[2], q[3] - 0.03]), O.SAND, 0.0, 0.10)
	var tc := [[-0.50, 0.765, 0.910, 0.30], [-0.10, 0.785, 0.925, 0.26], [0.34, 0.768, 0.910, 0.30]]
	M.cloth(body, "TeamSaddleCloth", tc, C.TEAM)
	M.cloth(body, "SaddleClothHem", tc.map(func(q): return [q[0] * 1.03, q[1] + 0.012, q[2], q[3] - 0.03]), TribeParts.BRASS.darkened(0.15), 0.0, 0.10)
	# 布面兩側的銅色日紋與沙色直條，不讓整片是同一個紅
	for sx: float in [1.0, -1.0]:
		for z: float in [-0.92, 0.60]:
			C.ball(body, "ClothSun%d%d" % [sx, z * 100], Vector3(0.05, 0.22, 0.22), Vector3(0.742 * sx, -0.02, z), TribeParts.BRASS.darkened(0.1))
		for z: float in [-0.70, 0.44]:
			C.box(body, "ClothStripe%d%d" % [sx, z * 100], Vector3(0.03, 0.52, 0.05), Vector3(0.772 * sx, -0.06, z), O.SAND)
	for sx: float in [1.0, -1.0]:
		for i in 7:                                    # 布邊的穗子
			var z := lerpf(-1.02, 0.70, i / 6.0)
			C.ball(body, "Tassel%d%d" % [sx, i], Vector3(0.06, 0.18, 0.06), Vector3(0.80 * sx - 0.06 * sx * absf(i - 3.0) / 3.0, -0.42 + 0.05 * absf(i - 3.0), z), O.SAND_D)
	# 胸前：皮鱗甲三排
	for i in 3:
		C.loft(body, "MetalPeytral%d" % i, [[1.18 + 0.02 * i, 0.60 - 0.01 * i, 0.70 - 0.15 * i, 0.0], [1.02, 0.655, 0.80 - 0.15 * i, 0.0]], O.HIDE if i % 2 == 0 else O.HIDE_D, Vector2(-0.95, 0.95), 14, Vector3.ZERO, Vector3(90, 0, 0)).set_meta("pattern", 2)
	# 綁塔座的寬皮帶
	for z: float in [-0.52, 0.52]:
		M.tube(body, "Girth%d" % (z * 100), [[z - 0.06, 0.735, 0.885, 0.0], [z + 0.06, 0.735, 0.885, 0.0]], C.LEATHER_D)
	# 塔座：底盤、四面木板牆、角柱、掛在兩側的圓盾
	var y0 := 0.86
	C.box(body, "TowerBase", Vector3(1.18, 0.10, 1.72), Vector3(0, y0, -0.12), WOOD.darkened(0.2))
	for sx: float in [1.0, -1.0]:
		for i in 3:
			C.box(body, "TowerSide%d%d" % [sx, i], Vector3(0.05, 0.155, 1.66), Vector3(0.56 * sx, y0 + 0.14 + i * 0.165, -0.12), WOOD if i != 1 else O.RUST)
		C.box(body, "TowerRail%d" % sx, Vector3(0.09, 0.06, 1.76), Vector3(0.56 * sx, y0 + 0.58, -0.12), WOOD.lightened(0.12))
		for z: float in [-0.95, 0.71]:
			C.cyl(body, "TowerPost%d%d" % [sx, z * 10], 0.045, 0.050, 0.78, Vector3(0.56 * sx, y0 + 0.34, z), WOOD.darkened(0.1))
			C.ball(body, "TowerKnob%d%d" % [sx, z * 10], Vector3(0.12, 0.12, 0.12), Vector3(0.56 * sx, y0 + 0.76, z), TribeParts.BRASS)
		for z: float in [-0.52, 0.28]:
			var at := Vector3(0.615 * sx, y0 + 0.28, z)
			C.cyl(body, "TowerShieldRim%d%d" % [sx, z * 100], 0.31, 0.31, 0.045, at, TribeParts.BRASS.darkened(0.1), Vector3(0, 0, 90))
			C.cyl(body, "TowerShield%d%d" % [sx, z * 100], 0.27, 0.27, 0.06, at + Vector3(0.008 * sx, 0, 0), O.O_BLUE_IRON, Vector3(0, 0, 90))
			C.ball(body, "TowerBoss%d%d" % [sx, z * 100], Vector3(0.09, 0.20, 0.20), at + Vector3(0.03 * sx, 0, 0), TribeParts.BRASS)
	for z: float in [-0.95, 0.71]:
		for i in 3:
			C.box(body, "TowerEnd%d%d" % [z * 10, i], Vector3(1.10, 0.155, 0.05), Vector3(0, y0 + 0.14 + i * 0.165, z), WOOD if i != 1 else O.RUST)
		C.box(body, "TowerEndRail%d" % (z * 10), Vector3(1.16, 0.06, 0.09), Vector3(0, y0 + 0.58, z), WOOD.lightened(0.12))
	# 塔後的小旗（陣營色）
	C.cyl(body, "PennonPole", 0.018, 0.022, 1.75, Vector3(-0.50, y0 + 1.10, -0.95), WOOD.darkened(0.2))
	C.ball(body, "PennonTip", Vector3(0.06, 0.16, 0.06), Vector3(-0.50, y0 + 2.02, -0.95), TribeParts.BRASS)
	M._plate(body, "TeamPennon", [Vector2(0, 0), Vector2(0, 0.46), Vector2(0.85, 0.20)], Vector3(-0.50, y0 + 1.46, -0.97), Vector3(0.15, -0.10, -1).normalized(), Vector3.UP, Vector3.ONE, 0.025, C.TEAM)


## 象上的乘員：借步兵／騎兵外型擺成騎坐姿勢，跟著象一起烘（不會自己動）
static func _crew(body: Node3D, look: String, seat: Vector3, tag: String, spear: bool) -> void:
	var man := NationRigs.build(look)
	man.name = tag
	var ap := man.find_child("AnimationPlayer", true, false)
	man.remove_child(ap)
	ap.free()
	var pose := ProceduralRigs._knight_ride_idle(0.0)
	for jn: String in pose:
		var n := M.j(man, jn)
		if n == null:
			continue
		n.rotation_degrees = pose[jn][0]
		if (pose[jn] as Array).size() > 1:
			n.position = (n.get_meta("rest_pos", n.position) as Vector3) + pose[jn][1]
	if spear:
		M.j(man, "ShoulderR").rotation_degrees = Vector3(-48, 0, 14)
	for mi in man.find_children("*", "MeshInstance3D", true, false):
		var nm := String(mi.name)
		if nm.begins_with("Shield__") or nm.begins_with("Weapon__") or nm.begins_with("Spear__") and not spear:
			mi.get_parent().remove_child(mi)
			mi.free()
		else:
			mi.name = tag + nm
	body.add_child(man)
	var at := Vector3.ZERO
	var n := M.j(man, "Seat")
	while n != man:
		at = n.transform * at
		n = n.get_parent()
	man.position = seat - at


# ---------------------------------------------------------------------------
# 動作
# ---------------------------------------------------------------------------
## 讓腳底落在「腿根前方 dz、離地 lift」（同 MountRigs._leg，腿長不同；大象前後膝都只微彎）
static func _leg(out: Dictionary, ln: String, dz: float, lift: float, by: float) -> void:
	var ty := maxf(BODY_Y + by + HIP_Y - lift, 0.2)
	var r := clampf(sqrt(dz * dz + ty * ty), 0.6, L_UP + L_LO - 0.002)
	var aim := atan2(dz, ty)
	var b := acos(clampf(r / (L_UP + L_LO), -1.0, 1.0))
	var s := 1.0 if ln.begins_with("F") else -1.0
	out["Leg" + ln] = [Vector3(-rad_to_deg(aim + s * b), 0, 0)]
	out["Knee" + ln] = [Vector3(s * rad_to_deg(2.0 * b), 0, 0)]


## trunk = 每節的彎曲（度），最前面一節是根部；ear = 耳朵張開
static func _pose(by: float, roll: float, neck: float, head: float, trunk: Array, ear: float, tail: float) -> Dictionary:
	var p := {"Body": [Vector3(0, 0, roll), Vector3(0, by, 0)], "Neck": [Vector3(neck, 0, 0)], "HeadJ": [Vector3(head, 0, 0)],
		"EarL": [Vector3(0, -ear, 0)], "EarR": [Vector3(0, ear, 0)], "Tail": [Vector3(8, 0, tail)]}
	for i in TRUNK:
		p["Trunk%d" % i] = [Vector3(trunk[i], 0, 0)]
	return p


static func _idle(t: float) -> Dictionary:
	var b := sin(t * TAU)
	var by := -0.03 + 0.008 * b
	var p := _pose(by, 0.0, 1.0 * b, 0.0, [-14.0, 6.0, 6.0 + 2.0 * b, 0.0, -14.0, -24.0 + 6.0 * b], 10.0 + 12.0 * b, 6.0 * b)
	for ln in HZ:
		_leg(p, ln, {"FL": 0.10, "FR": -0.06, "HL": -0.12, "HR": 0.08}[ln], 0.0, by)
	return p


## 大象沒有騰空的步伐：快走也是同側後腳、前腳依序著地；reach 步幅的一半、height 抬腳、duty 著地比例
static func _walk(t: float, reach: float, height: float, duty: float) -> Dictionary:
	var by := -0.07 + 0.025 * cos(2.0 * t * TAU * 1.0)
	var fast := reach > 0.6
	var s := sin(t * TAU)
	var lift := -26.0 if fast else -12.0
	var p := _pose(by, 1.6 * s, -4.0 + 2.0 * cos(2.0 * t * TAU), 0.0, [lift, 8.0, 6.0 + 4.0 * s, 2.0, -16.0, -26.0 - 6.0 * s], (34.0 if fast else 16.0) + 10.0 * cos(2.0 * t * TAU), 14.0 * s)
	for e in [["HL", 0.0], ["FL", 0.22], ["HR", 0.5], ["FR", 0.72]]:
		var f := M._step(t - float(e[1]), duty, reach, height)
		_leg(p, e[0], f.x, f.y, by)
	return p


## 站著用鼻子捲地上的草
static func _graze(t: float) -> Dictionary:
	var b := sin(t * TAU)
	var p := _idle(0.0)
	p["Neck"] = [Vector3(10.0 + 2.0 * b, 0, 0)]
	for i in TRUNK:
		p["Trunk%d" % i] = [Vector3([-4.0, 0.0, 2.0, 4.0, 10.0, 34.0 + 20.0 * b][i], 0, 0)]
	return p


## 前膝先跪、後腿撐不住，再往側邊倒
static func _death(t: float) -> Dictionary:
	var k0 := _idle(0.0)
	var k1 := _pose(-0.42, 6.0, 14.0, 10.0, [-60.0, -20.0, -10.0, 0.0, 10.0, 20.0], 45.0, 0.0)
	k1["Body"] = [Vector3(13, 0, 5), Vector3(0, -0.42, 0)]
	for ln in ["FL", "FR"]:
		k1["Leg" + ln] = [Vector3(-62, 0, 0)]
		k1["Knee" + ln] = [Vector3(104, 0, 0)]
	for ln in ["HL", "HR"]:
		k1["Leg" + ln] = [Vector3(10, 0, 0)]
		k1["Knee" + ln] = [Vector3(-34, 0, 0)]
	var k2 := _pose(-0.95, 48.0, 10.0, 8.0, [-30.0, 0.0, 8.0, 8.0, 0.0, 0.0], 20.0, 0.0)
	k2["Body"] = [Vector3(5, 0, 48), Vector3(0, -0.95, 0)]
	var k3 := _pose(-1.28, 82.0, 6.0, 4.0, [-10.0, 10.0, 12.0, 8.0, -6.0, -10.0], 4.0, 10.0)
	k3["Body"] = [Vector3(0, 0, 82), Vector3(0, -1.28, 0)]
	var legs := {"FL": [-34, 44], "FR": [-14, 34], "HL": [18, -30], "HR": [2, -22]}
	for ln: String in legs:
		k2["Leg" + ln] = [Vector3(legs[ln][0] * 0.9, 0, 0)]
		k2["Knee" + ln] = [Vector3(legs[ln][1] * 1.4, 0, 0)]
		k3["Leg" + ln] = [Vector3(legs[ln][0], 0, 0)]
		k3["Knee" + ln] = [Vector3(legs[ln][1], 0, 0)]
	return ProceduralRigs._keyed([[0.0, k0], [0.35, k1], [0.7, k2], [1.0, k3]], t)
