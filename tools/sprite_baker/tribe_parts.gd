class_name TribeParts
extends NationRigs
## 蠻族四個文化群共用的零件積木（各群的裝備在 nation_parts_n／o／f／m.gd，一個函式 = 一件裝備）。

const IRON := Color(0.33, 0.34, 0.37)        # 一般鐵甲：陽光下會再亮一半
const IRON_D := Color(0.20, 0.205, 0.23)
const BRASS := Color(0.58, 0.42, 0.18)


static func _face(root: Node3D, beard := Color(0, 0, 0, 0)) -> Node3D:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	if beard.a > 0.0:
		_ball(head, "Beard", Vector3(0.16, 0.12, 0.09), Vector3(0, 0.0, 0.10), beard)
	return head


## 一圈毛球：毛領、毛邊的輪廓才會凹凸
static func _fur_ring(p: Node3D, n: int, r: Vector2, y: float, size: float, c1: Color, c2: Color) -> void:
	for k in n:
		var a := TAU * k / n
		_ball(p, "Fur", Vector3(size, size * 0.92, size * 0.95), Vector3(sin(a) * r.x, y, cos(a) * r.y), c1 if k % 2 == 0 else c2)


## 軀幹的衣服：領口到腰
static func _torso(spine: Node3D, n: String, c: Color, w := 1.0) -> void:
	_loft(spine, n, [[0.48, 0.12, 0.11], [0.40, 0.197 * w, 0.149 * w], [0.22, 0.204 * w, 0.171 * w], [0.0, 0.183 * w, 0.158 * w]], c)


## 腰帶以下的衣襬：low = 下緣，flare = 下緣寬；hem 有顏色就滾邊
static func _skirt(hips: Node3D, n: String, c: Color, low: float, flare := 0.25, hem := Color(0, 0, 0, 0)) -> void:
	_loft(hips, n, [[0.06, 0.182, 0.158], [low, flare, flare - 0.03]], c)
	if hem.a > 0.0:
		_loft(hips, n + "Hem", [[low + 0.06, flare - 0.003, flare - 0.033], [low - 0.02, flare + 0.012, flare - 0.018]], hem)


static func _belt(hips: Node3D, c: Color, r: float, buckle := Color(0, 0, 0, 0)) -> void:
	_loft(hips, "Belt", [[0.12, r, r * 0.86], [0.04, r + 0.006, r * 0.86 + 0.006]], c)
	if buckle.a > 0.0:
		_box(hips, "MetalBuckle", Vector3(0.09, 0.08, 0.03), Vector3(0, 0.08, r * 0.86 + 0.012), buckle)


## 斜背的皮帶
static func _strap(spine: Node3D, c: Color, tilt: float, z := 0.180, w := 0.05) -> void:
	_box(spine, "Strap", Vector3(w, 0.45, 0.02), Vector3(0, 0.215, z), c, Vector3(-3, 0, tilt))


## 靴筒、袖口的毛邊
static func _boot_fur(root: Node3D, c: Color, y := 0.0) -> void:
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[y, 0.09, 0.10], [y - 0.05, 0.118, 0.128], [y - 0.12, 0.10, 0.11]], c)


## 上臂的甲片袖
static func _sleeves(root: Node3D, n: String, c1: Color, c2: Color, count := 3, w := 1.0) -> void:
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), n, [0.09, 0.105 * w, 0.115 * w], [-0.20, 0.130 * w, 0.140 * w], count, c1, c2)


## 大腿的甲片（騎馬時跟著腿動）
static func _tassets(root: Node3D, n: String, c1: Color, c2: Color, count := 3, low := -0.32) -> void:
	for s in ["L", "R"]:
		_lames(_j(root, "Leg" + s), n, [-0.04, 0.118, 0.138], [low, 0.128, 0.152], count, c1, c2)


## 背後的披風：從肩膀垂到 low（關節座標）
static func _cloak(spine: Node3D, low: float, c: Color, hem: Color) -> void:
	var back := Vector2(1.85, TAU - 1.85)
	_loft(spine, "Cape", [[0.46, 0.23, 0.16], [0.20, 0.28, 0.235, -0.03], [low, 0.33, 0.31, -0.08]], c, back, 16)
	_loft(spine, "CapeHem", [[low + 0.03, 0.334, 0.314, -0.08], [low - 0.05, 0.345, 0.325, -0.09]], hem, back, 16)
	_box(spine, "TeamSash", Vector3(0.13, 0.30, 0.03), Vector3(0, 0.06, -0.31), TEAM, Vector3(9, 0, 0))


## 鎖子護頸：圍住臉的兩側與後頸
static func _aventail(head: Node3D, c: Color, open := 0.85) -> void:
	_loft(head, "Mail", [[0.20, 0.155, 0.160], [0.05, 0.174, 0.172], [-0.07, 0.215, 0.195]], c, Vector2(open, TAU - open))


## 尖頂盔：top = 盔頂高度，brow = 額圈顏色
static func _cone(head: Node3D, c: Color, brow: Color, top := 0.46) -> void:
	_loft(head, "MetalCone", [[top, 0.008, 0.008], [lerpf(0.31, top, 0.55), 0.072, 0.076], [0.31, 0.134, 0.140], [0.20, 0.158, 0.163]], c)
	_loft(head, "MetalBrow", [[0.240, 0.161, 0.167], [0.185, 0.169, 0.175]], brow)


## 盔頂往後垂的纓
static func _plume(head: Node3D, n: String, c: Color, y := 0.44, count := 3, back := 0.055) -> void:
	for k in count:
		_ball(head, n, Vector3(0.10, 0.13, 0.085), Vector3(0, y - 0.09 * k, -0.05 - back * k), c)


## 圓盾：木底、邊、盾面、鐵臍、陣營色識別帶
static func _round_shield(root: Node3D, r: float, rim: Color, face: Color, boss: Color, metal_rim := false) -> Node3D:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(r * 0.93, r * 0.93), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim" if metal_rim else "Rim", _oval(r, r), rim, "shield", 0.03, 0.035)
	_slab(mt, "Face", _oval(r * 0.87, r * 0.87), face, "shield", 0.045, 0.035)
	_slab(mt, "MetalBoss", _oval(r * 0.27, r * 0.27), boss, "shield", 0.085, 0.045)
	_box(mt, "TeamBand", Vector3(0.025, r * 1.04, 0.08), Vector3(0.082, 0, r * 0.55), TEAM)
	return mt


## 盾面上的一圈鉚釘
static func _studs(mt: Node3D, n: int, r: float, x: float, c: Color) -> void:
	for k in n:
		var a := TAU * k / n
		_ball(mt, "MetalStud", Vector3(0.03, 0.045, 0.045), Vector3(x, cos(a) * r, sin(a) * r), c)


## 長矛。名字用 Spear__，跟同一套的劍分成不同圖層
static func _spear(root: Node3D, haft: Color, collar: Color, wide: float, lug := false) -> Node3D:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Spear__Haft", 0.022, 0.024, 2.1, Vector3(0, 0.55, 0), haft)
	_cyl(w, "Spear__MetalCollar", 0.034, 0.034, 0.08, Vector3(0, 1.52, 0), collar)
	_slab(w, "Spear__MetalBlade", [[-0.02, 1.54], [0.02, 1.54], [wide, 1.63], [wide * 0.7, 1.75], [0.0, 1.90], [-wide * 0.7, 1.75], [-wide, 1.63]], BLADE, "blade", 0.0, 0.02)
	if lug:
		_box(w, "Spear__MetalLug", Vector3(0.17, 0.035, 0.03), Vector3(0, 1.50, 0), collar)
	return w


static func _lance(root: Node3D, shaft: Color, tip: Color) -> Node3D:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Lance__Haft", 0.024, 0.032, 2.1, Vector3(0, 0.55, 0), shaft)
	_cyl(w, "Lance__MetalHead", 0.0, 0.042, 0.28, Vector3(0, 1.74, 0), tip)
	return w


## 彎刀：bend = 刀尖往後彎多少，wide = 刀身寬
static func _saber(root: Node3D, grip: Color, metal: Color, length := 0.80, bend := 0.11, wide := 0.036) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.16, Vector3(0, -0.02, 0), grip)
	_box(w, "MetalGuard", Vector3(0.13, 0.035, 0.05), Vector3(0, 0.075, 0), metal)
	_ball(w, "MetalPommel", Vector3(0.07, 0.06, 0.05), Vector3(-0.015, -0.12, 0), metal)
	# 一段一段的直刀片接成弧線（_slab 只能畫凸的形狀）
	var n := 4
	for k in n:
		var t0 := float(k) / n
		var t1 := float(k + 1) / n
		var a := Vector2(-bend * t0 * t0, lerpf(0.09, length, t0))
		var b := Vector2(-bend * t1 * t1, lerpf(0.09, length, t1))
		var hw := wide * (1.0 + 0.25 * t1)
		_slab(w, "MetalBlade", [[a.x - wide, a.y], [a.x + wide, a.y], [b.x + (hw if k < n - 1 else -hw * 0.6), b.y], [b.x - hw, b.y + (0.0 if k < n - 1 else 0.05)]], BLADE, "blade", 0.0, 0.012)


## 直劍、短刀
static func _sword(root: Node3D, grip: Color, metal: Color, length := 0.80, wide := 0.040) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.16, Vector3(0, -0.02, 0), grip)
	_box(w, "MetalGuard", Vector3(wide * 3.6, 0.04, 0.05), Vector3(0, 0.075, 0), metal)
	_ball(w, "MetalPommel", Vector3(0.08, 0.06, 0.05), Vector3(0, -0.12, 0), metal)
	_slab(w, "MetalBlade", [[-wide, 0.09], [wide, 0.09], [wide * 0.86, length - 0.11], [0.0, length], [-wide * 0.86, length - 0.11]], BLADE, "blade", 0.0, 0.012)
