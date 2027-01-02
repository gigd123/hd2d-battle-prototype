class_name NationPartsE
extends NationRigs
## E 艾森哈特王國的裝備零件（用法同 nation_parts_a.gd）：一個函式 = 一件裝備，SETS = 每個兵種穿哪幾件。只管外觀。
## 全國只用黑灰、鐵灰、冷銀，不用紫色也不用藍色（Leo 2026-12-23）。分階靠輪廓：棉甲 → 胸甲 → 肩甲加面甲 → 整身厚板甲，
## 冷銀鑲邊也是越高階越多。名字帶 Team 的零件可換色。

const SETS := {
	# 步兵線
	"e_levy": ["armor_quilted", "helm_iron_cap", "shield_grey_heater", "weapon_iron_sword"],
	"e_infantry": ["armor_breast_mail", "helm_steel_hat", "shield_steel_oblong", "weapon_iron_sword"],
	"e_heavy_inf": ["armor_half_plate", "helm_sallet", "shield_steel_wall", "weapon_steel_sword", "weapon_steel_axe"],
	"e_royal_guard": ["armor_guard_plate", "helm_bucket", "shield_tower", "weapon_broadsword"],
	# 弩兵線（沒有盾）
	"e_xbow": ["armor_quilted_vest", "helm_grey_coif", "quiver_bolts", "weapon_iron_sword"],
	"e_elite_xbow": ["armor_breast_jack", "helm_iron_cap", "quiver_bolts", "weapon_xbow_dark", "weapon_iron_sword"],
	"e_heavy_xbow": ["armor_xbow_plate", "helm_gorget_hat", "quiver_bolts", "weapon_xbow_steel", "weapon_iron_sword"],
	"e_royal_xbow": ["armor_xbow_royal", "helm_beak_sallet", "quiver_bolts", "weapon_xbow_royal", "weapon_steel_sword"],
	# 騎兵線（五階）
	"e_light_cav": ["armor_light_rider", "helm_iron_cap", "shield_cav_round", "weapon_iron_sword", "lance_ash"],
	"e_cav": ["armor_rider_breast", "helm_barbute", "shield_cav_heater", "weapon_iron_sword", "lance_grey"],
	"e_knight": ["armor_knight_plate", "helm_knight", "shield_cav_ridge", "weapon_steel_sword", "lance_iron"],
	"e_royal_knight": ["armor_royal_plate", "helm_royal_crest", "shield_cav_silver", "weapon_steel_sword", "lance_banded"],
	"e_grand_knight": ["armor_grand_plate", "helm_grand", "shield_grand", "weapon_master_sword", "lance_grand"],
}

const E_MAIL := Color(0.215, 0.235, 0.275)
const E_PAD := Color(0.265, 0.285, 0.325)       # 灰棉布：最低階用，比鐵甲亮，一眼看得出沒穿甲
const E_PAD_D := Color(0.155, 0.17, 0.20)
const E_HIDE := Color(0.105, 0.105, 0.115)      # 黑皮
const E_STEEL := Color(0.285, 0.32, 0.385)      # 中階的鐵灰甲：比黑甲亮
const E_STEEL_D := Color(0.18, 0.205, 0.255)


# ---------------------------------------------------------------------------
# 共用
# ---------------------------------------------------------------------------
static func _head_face(root: Node3D) -> Node3D:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN.darkened(0.12))
	_eyes(head)
	return head


## 肩甲、肘甲、膝甲。s = 大小，lames = 肩膀往下幾片甲片，rim = 鑲邊顏色（透明 = 不鑲）
static func _joints(root: Node3D, s: float, c: Color, cd: Color, lames: int, rim := Color(0, 0, 0, 0), elbow := true) -> void:
	for n in ["L", "R"]:
		var side := 1.0 if n == "L" else -1.0
		var sh := _j(root, "Shoulder" + n)
		for i in lames:
			var y := -0.04 - 0.055 * i
			_loft(sh, "MetalLame", [[y, (0.112 - 0.006 * i) * s, (0.118 - 0.006 * i) * s], [y - 0.07, (0.122 - 0.006 * i) * s, (0.128 - 0.006 * i) * s]], cd if i % 2 == 0 else c)
		_ball(sh, "MetalPauldron", Vector3(0.26, 0.20, 0.28) * s, Vector3(0.02 * side * s, 0.035, 0), c)
		if rim.a > 0.0:
			_loft(sh, "MetalPauldronRim", [[0.0, 0.130 * s, 0.138 * s], [-0.045, 0.133 * s, 0.141 * s]], rim)
		if elbow:
			_ball(_j(root, "Elbow" + n), "MetalElbow", Vector3(0.175, 0.14, 0.175) * minf(s, 1.15), Vector3(0, 0.02, 0), c)
		_ball(_j(root, "Knee" + n), "MetalKnee", Vector3(0.19, 0.16, 0.19) * minf(s, 1.15), Vector3(0, 0.01, 0.03), rim if rim.a > 0.0 else c)


## 腰帶與鐵扣
static func _belt(root: Node3D, w: float, d: float, c := E_HIDE) -> void:
	var hips := _j(root, "Hips")
	_loft(hips, "Belt", [[0.11, w, d], [0.04, w + 0.006, d + 0.005]], c)
	_box(hips, "MetalBuckle", Vector3(0.07, 0.07, 0.03), Vector3(0, 0.075, d + 0.008), E_SILVER)


## 破披風：下緣一條條長短不一。low = 最長垂到哪裡（脊椎關節座標）
static func _torn_cape(root: Node3D, low: float, c: Color, w := 1.0) -> void:
	var spine := _j(root, "Spine")
	var back := Vector2(1.85, TAU - 1.85)
	var mid := low + 0.16
	_loft(spine, "Cape", [[0.47, 0.24 * w, 0.17 * w], [0.22, 0.29 * w, 0.25, -0.03], [mid, 0.33 * w, 0.31, -0.07]], c, back, 16)
	var cuts := [0.05, 0.16, 0.0, 0.12, 0.03, 0.15, 0.07]
	for i in cuts.size():
		var a := lerpf(back.x, back.y, float(i) / cuts.size())
		var b := lerpf(back.x, back.y, float(i + 1) / cuts.size())
		_loft(spine, "Cape", [[mid + 0.01, 0.33 * w, 0.31, -0.07], [low + cuts[i] * 0.9, 0.345 * w, 0.335, -0.08]], c.darkened(0.25 if i % 2 == 0 else 0.05), Vector2(a, b), 3)


## 圓頂盔身：base = 下緣高度、top = 頂端高度，w／d = 下緣半寬與半深（一圈圈照圓弧收，才不會變成尖帽子）
static func _dome(head: Node3D, base: float, top: float, w: float, d: float, c: Color, back := 0.0) -> void:
	var rings := []
	for i in 6:
		var a := (5 - i) / 5.0 * PI * 0.5
		rings.append([base + (top - base) * sin(a), maxf(w * cos(a), 0.01), maxf(d * cos(a), 0.01), -back * sin(a)])
	_loft(head, "MetalSkull", rings, c)


static func _team_tail(head: Node3D, y: float, z: float) -> void:
	for k in 2:
		_box(head, "TeamTail", Vector3(0.09, 0.13, 0.03), Vector3(0.02 * k, y - 0.11 * k, z - 0.02 * k), TEAM, Vector3(12, 0, 6))


## 盔纓：count 團往後垂，s = 大小
static func _plume(head: Node3D, y: float, count: int, s: float) -> void:
	for k in count:
		var t := float(k) / (count - 1)
		_ball(head, "TeamPlume", Vector3(0.11, 0.18 - 0.05 * t, 0.16) * s, Vector3(0, y + 0.08 * s * sin(t * 2.6) - 0.36 * s * t * t, -0.05 - 0.27 * s * t), TEAM)


# ---------------------------------------------------------------------------
# 步兵線
# ---------------------------------------------------------------------------
## 灰棉甲、直向車縫，胸口綁一小塊鐵片（艾森哈特徵召兵）
static func armor_quilted(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_PAD, "fore": E_HIDE, "glove": E_HIDE, "thigh": E_PAD_D, "shin": E_HIDE, "boot": E_HIDE, "w": 0.99})
	_loft(spine, "Tunic", [[0.50, 0.14, 0.13], [0.42, 0.205, 0.152], [0.25, 0.208, 0.175], [0.0, 0.185, 0.158]], E_PAD)
	_loft(hips, "Skirt", [[0.08, 0.19, 0.163], [-0.12, 0.232, 0.202], [-0.31, 0.272, 0.240]], E_PAD)
	_loft(hips, "SkirtHem", [[-0.28, 0.270, 0.238], [-0.34, 0.281, 0.249]], E_PAD_D)
	for x in [-0.15, 0.15]:
		_box(spine, "Seam", Vector3(0.02, 0.36, 0.02), Vector3(x, 0.20, 0.130), E_PAD_D, Vector3(-3, 0, 0))
	_box(spine, "MetalPlate", Vector3(0.20, 0.20, 0.03), Vector3(0, 0.26, 0.172), E_STEEL, Vector3(-4, 0, 0))
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.035, 0.22, 0.03), Vector3(0.09 * s, 0.42, 0.115), E_HIDE, Vector3(-36, 0, 12 * s))
	_belt(root, 0.196, 0.169)
	_sash(root, 0.205)


## 鎖子甲外面一件鐵灰胸甲、鐵護腕與護膝，沒有肩甲（艾森哈特步兵）
static func armor_breast_mail(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_MAIL, "arm_n": "MailUpper", "fore": E_STEEL_D, "fore_n": "MetalBracer", "glove": E_HIDE, "thigh": E_PAD_D, "shin": E_STEEL_D, "shin_n": "MetalGreave", "boot": E_HIDE, "w": 1.03})
	_loft(spine, "Mail", [[0.50, 0.13, 0.12], [0.43, 0.21, 0.15], [0.0, 0.18, 0.155]], E_MAIL)
	_loft(spine, "MetalBreast", [[0.42, 0.175, 0.150], [0.27, 0.216, 0.198], [0.09, 0.190, 0.168], [0.02, 0.196, 0.172]], E_STEEL)
	_box(spine, "MetalKeel", Vector3(0.03, 0.30, 0.03), Vector3(0, 0.24, 0.190), E_SILVER, Vector3(-5, 0, 0))
	_loft(hips, "MailSkirt", [[0.06, 0.195, 0.168], [-0.30, 0.270, 0.238]], E_MAIL)
	_loft(hips, "Skirt", [[-0.24, 0.255, 0.224], [-0.40, 0.285, 0.252]], E_CLOTH)
	_belt(root, 0.205, 0.178)
	for s in ["L", "R"]:
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.19, 0.16, 0.19), Vector3(0, 0.01, 0.03), E_STEEL)
	_sash(root, 0.215)


## 上半身板甲、三片肩甲、兩大片護腿甲，腿後露鎖子甲（艾森哈特重步兵）
static func armor_half_plate(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_STEEL_D, "arm_n": "MetalUpper", "fore": E_STEEL, "fore_n": "MetalBracer", "glove": E_STEEL_D, "thigh": E_MAIL, "shin": E_STEEL, "shin_n": "MetalGreave", "boot": E_STEEL_D, "w": 1.12})
	_loft(spine, "MetalCuirass", [[0.50, 0.14, 0.13], [0.44, 0.230, 0.165], [0.27, 0.240, 0.208], [0.09, 0.198, 0.172], [0.0, 0.210, 0.180]], E_STEEL_D)
	_loft(spine, "MetalBelly", [[0.20, 0.212, 0.206], [0.06, 0.205, 0.188], [0.0, 0.214, 0.186]], E_STEEL, Vector2(-1.4, 1.4))
	_lames(hips, "MetalFauld", [0.10, 0.212, 0.182], [-0.12, 0.262, 0.232], 2, E_STEEL, E_STEEL_D)
	_loft(hips, "MailSkirt", [[0.0, 0.20, 0.17], [-0.36, 0.280, 0.248]], E_MAIL)
	for s in [1.0, -1.0]:
		_box(hips, "MetalTassetPlate", Vector3(0.20, 0.25, 0.035), Vector3(0.115 * s, -0.24, 0.235), E_STEEL, Vector3(-9, 14 * s, 0))
	_belt(root, 0.220, 0.190)
	_joints(root, 1.16, E_STEEL, E_STEEL_D, 3)
	_loft(spine, "MetalGorget", [[0.57, 0.12, 0.12], [0.50, 0.175, 0.150]], E_STEEL_D)
	_sash(root, 0.24)


## 黑灰厚板甲、超大肩甲加立領（艾森哈特王室衛士）
static func armor_guard_plate(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_IRON_D, "arm_n": "MetalUpper", "fore": E_IRON_L, "fore_n": "MetalBracer", "glove": E_IRON_D, "thigh": E_IRON, "shin": E_IRON_L, "shin_n": "MetalGreave", "boot": E_IRON_D, "w": 1.24})
	_loft(spine, "MetalCuirass", [[0.50, 0.14, 0.13], [0.44, 0.26, 0.18], [0.26, 0.275, 0.22], [0.08, 0.215, 0.18], [0.0, 0.23, 0.19]], E_IRON)
	_box(spine, "MetalKeel", Vector3(0.05, 0.34, 0.05), Vector3(0, 0.25, 0.21), E_SILVER, Vector3(-6, 0, 0))
	_lames(hips, "MetalFauld", [0.10, 0.225, 0.19], [-0.20, 0.30, 0.265], 3, E_IRON_L, E_IRON)
	_loft(hips, "Skirt", [[0.0, 0.20, 0.17], [-0.46, 0.30, 0.265]], E_CLOTH)
	_loft(hips, "SkirtHem", [[-0.42, 0.295, 0.26], [-0.48, 0.31, 0.275]], E_SILVER)
	_loft(hips, "Belt", [[0.12, 0.232, 0.195], [0.05, 0.237, 0.20]], E_IRON_D)
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalPauldron", Vector3(0.38, 0.30, 0.40), Vector3(0.06 * side, 0.05, 0), E_IRON_L)
		_loft(sh, "MetalPauldronRim", [[0.0, 0.178, 0.188], [-0.06, 0.182, 0.192]], E_SILVER)
		_loft(sh, "MetalLame", [[-0.05, 0.15, 0.155], [-0.17, 0.135, 0.14]], E_IRON)
		_box(sh, "MetalHaute", Vector3(0.04, 0.16, 0.24), Vector3(-0.03 * side, 0.21, 0), E_IRON, Vector3(0, 0, 12 * side))
		_ball(_j(root, "Elbow" + s), "MetalElbow", Vector3(0.22, 0.17, 0.22), Vector3(0, 0.02, 0), E_IRON_L)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.24, 0.19, 0.24), Vector3(0, 0.01, 0.03), E_SILVER)
	# 深灰圍巾
	_loft(spine, "Scarf", [[0.58, 0.15, 0.14], [0.50, 0.215, 0.19], [0.42, 0.20, 0.19]], E_CLOTH)
	_sash(root, 0.27)


## 圓鐵帽、灰布頭巾，帽圈是陣營色（艾森哈特徵召兵、精銳弩兵、輕騎兵）
static func helm_iron_cap(root: Node3D) -> void:
	var head := _head_face(root)
	_loft(head, "Scarf", [[0.20, 0.146, 0.152], [0.03, 0.152, 0.156, -0.01], [-0.07, 0.205, 0.175]], E_PAD_D, Vector2(0.65, TAU - 0.65))
	_loft(head, "MetalSkull", [[0.385, 0.02, 0.02], [0.355, 0.085, 0.09], [0.28, 0.142, 0.149], [0.19, 0.157, 0.164]], E_STEEL)
	_loft(head, "TeamBand", [[0.245, 0.153, 0.160], [0.195, 0.162, 0.169]], TEAM)
	_team_tail(head, 0.17, -0.19)


## 寬沿鋼盔：帽頂起稜、帽沿往下斜，露出半張臉，鎖甲護頸（艾森哈特步兵）
static func helm_steel_hat(root: Node3D) -> void:
	var head := _head_face(root)
	_loft(head, "Mail", [[0.20, 0.146, 0.152], [0.04, 0.155, 0.158, -0.01], [-0.08, 0.215, 0.18]], E_MAIL, Vector2(0.60, TAU - 0.60))
	_dome(head, 0.225, 0.375, 0.152, 0.160, E_STEEL)
	_box(head, "MetalComb", Vector3(0.022, 0.035, 0.20), Vector3(0, 0.365, 0), E_STEEL_D)
	_loft(head, "MetalBrim", [[0.235, 0.150, 0.157], [0.180, 0.235, 0.242]], E_STEEL_D)
	_loft(head, "MetalBrimRim", [[0.186, 0.232, 0.239], [0.168, 0.241, 0.248]], E_STEEL)
	_loft(head, "TeamBand", [[0.285, 0.148, 0.156], [0.232, 0.158, 0.166]], TEAM)


## 沙勒盔：後腦拖一片長尾，前面整塊面罩只有一條窺縫，短盔纓（艾森哈特重步兵）
static func helm_sallet(root: Node3D) -> void:
	var head := _j(root, "Head")
	_dome(head, 0.12, 0.405, 0.164, 0.174, E_STEEL, 0.02)
	_loft(head, "MetalBack", [[0.16, 0.160, 0.170], [0.03, 0.172, 0.215, -0.02], [-0.02, 0.180, 0.250, -0.03]], E_STEEL_D, Vector2(1.35, TAU - 1.35))
	_loft(head, "MetalFacePlate", [[0.20, 0.158, 0.172], [0.05, 0.158, 0.195], [-0.08, 0.165, 0.180]], E_STEEL_D, Vector2(-1.5, 1.5))
	_box(head, "Slit", Vector3(0.21, 0.040, 0.05), Vector3(0, 0.205, 0.155), DARK)
	_box(head, "MetalComb", Vector3(0.028, 0.045, 0.20), Vector3(0, 0.395, -0.02), E_SILVER)
	_loft(head, "MetalGorget", [[-0.02, 0.150, 0.155], [-0.09, 0.195, 0.175]], E_STEEL_D)
	_plume(head, 0.42, 4, 0.75)


## 桶狀大盔：平頂、十字鐵條、矮鬃（艾森哈特王室衛士）
static func helm_bucket(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalHelm", [[0.40, 0.02, 0.02], [0.395, 0.15, 0.155], [0.20, 0.172, 0.182], [-0.05, 0.165, 0.18]], E_IRON_L)
	_loft(head, "MetalRimTop", [[0.40, 0.158, 0.163], [0.35, 0.165, 0.171]], E_SILVER)
	_box(head, "MetalCrossV", Vector3(0.05, 0.42, 0.03), Vector3(0, 0.17, 0.178), E_SILVER)
	_box(head, "Slit", Vector3(0.21, 0.045, 0.04), Vector3(0, 0.215, 0.165), DARK)
	for y in [0.10, 0.03]:
		_box(head, "Breath", Vector3(0.15, 0.022, 0.03), Vector3(0, y, 0.172), DARK)
	# 盔頂矮鬃（陣營色）
	for k in 4:
		_box(head, "TeamCrest", Vector3(0.07, 0.10, 0.09), Vector3(0, 0.44 - 0.022 * k * k * 0.5, 0.09 - 0.085 * k), TEAM)


## 素灰小盾：木底、鐵邊、一條鐵橫帶（艾森哈特徵召兵）
static func shield_grey_heater(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.24, 0.30], [0.24, 0.30], [0.25, 0.05], [0.17, -0.22], [0.0, -0.42], [-0.17, -0.22], [-0.25, 0.05]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD.darkened(0.45), "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, E_STEEL_D, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(o, 0.86), E_PAD, "shield", 0.045, 0.03)
	_box(mt, "MetalFess", Vector3(0.02, 0.40, 0.08), Vector3(0.074, 0, 0.02), E_STEEL_D)
	_box(mt, "TeamChief", Vector3(0.025, 0.41, 0.10), Vector3(0.078, 0, 0.215), TEAM)


## 長方鋼盾：上下切角、中間一道直稜（艾森哈特步兵）
static func shield_steel_oblong(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.16, 0.38], [0.16, 0.38], [0.25, 0.29], [0.25, -0.34], [0.14, -0.46], [-0.14, -0.46], [-0.25, -0.34], [-0.25, 0.29]]
	_slab(mt, "Back", _scaled(o, 0.94), E_HIDE, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, E_STEEL_D, "shield", 0.03, 0.04)
	_slab(mt, "MetalFace", _scaled(o, 0.86), E_STEEL, "shield", 0.045, 0.045)
	_box(mt, "MetalPale", Vector3(0.03, 0.06, 0.68), Vector3(0.088, 0, -0.06), E_SILVER)
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.10), Vector3(0.100, 0, 0.21), TEAM)


## 高大鋼盾：頂端圓弧、兩道斜槓、四顆大鉚釘（艾森哈特重步兵）
static func shield_steel_wall(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.27, 0.34], [-0.16, 0.44], [0.0, 0.48], [0.16, 0.44], [0.27, 0.34], [0.28, -0.46], [0.0, -0.58], [-0.28, -0.46]]
	_slab(mt, "Back", _scaled(o, 0.94), E_HIDE, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, E_STEEL, "shield", 0.03, 0.05)
	_slab(mt, "MetalFace", _scaled(o, 0.87), E_IRON_L, "shield", 0.045, 0.05)
	for z in [0.02, -0.20]:
		_box(mt, "MetalBend", Vector3(0.022, 0.46, 0.075), Vector3(0.092, 0, z), E_STEEL, Vector3(26, 0, 0))
	for q in [[0.17, 0.10], [-0.17, 0.13], [0.17, -0.38], [-0.17, -0.38]]:
		_slab(mt, "MetalRivet", _oval(0.035, 0.035, q[1]).map(func(p): return [p[0] + q[0], p[1]]), E_SILVER, "shield", 0.080, 0.03)
	_box(mt, "TeamBand", Vector3(0.025, 0.46, 0.11), Vector3(0.090, 0, 0.27), TEAM)


## 方形重盾：黑鐵、斜角、冷銀鉚邊、鐵灰山形（艾森哈特王室衛士）
static func shield_tower(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var tower := [[-0.20, 0.46], [0.20, 0.46], [0.30, 0.36], [0.30, -0.50], [0.20, -0.60], [-0.20, -0.60], [-0.30, -0.50], [-0.30, 0.36]]
	_slab(mt, "Back", _scaled(tower, 0.94), E_IRON_D, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", tower, E_SILVER, "shield", 0.03, 0.05)
	_slab(mt, "MetalFace", _scaled(tower, 0.88), E_IRON, "shield", 0.045, 0.05)
	for s in [1.0, -1.0]:
		_box(mt, "MetalChevron", Vector3(0.02, 0.34, 0.12), Vector3(0.092, 0.11 * s, -0.12), E_IRON_L, Vector3(-40 * s, 0, 0))
		_box(mt, "ChevronB", Vector3(0.02, 0.34, 0.05), Vector3(0.094, 0.11 * s, -0.27), E_SILVER, Vector3(-40 * s, 0, 0))
	_box(mt, "TeamBand", Vector3(0.025, 0.48, 0.13), Vector3(0.09, 0, 0.26), TEAM)


## 鐵劍：黑皮柄、短護手（低階共用）
static func weapon_iron_sword(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.16, Vector3(0, -0.02, 0), E_HIDE)
	_box(w, "MetalGuard", Vector3(0.20, 0.035, 0.045), Vector3(0, 0.07, 0), E_STEEL_D)
	_ball(w, "MetalPommel", Vector3(0.07, 0.07, 0.05), Vector3(0, -0.12, 0), E_STEEL_D)
	_slab(w, "MetalBlade", [[-0.038, 0.08], [0.038, 0.08], [0.030, 0.78], [0.0, 0.90], [-0.030, 0.78]], BLADE.darkened(0.12), "blade", 0.0, 0.012)


## 鋼劍：護手兩端往上翹，劍身中間一道黑槽
static func weapon_steel_sword(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.021, 0.021, 0.17, Vector3(0, -0.02, 0), E_HIDE)
	for s in [1.0, -1.0]:
		_box(w, "MetalGuard", Vector3(0.15, 0.04, 0.05), Vector3(0.065 * s, 0.085, 0), E_SILVER, Vector3(0, 0, 16 * s))
	_ball(w, "MetalPommel", Vector3(0.085, 0.085, 0.055), Vector3(0, -0.125, 0), E_SILVER)
	_slab(w, "MetalBlade", [[-0.046, 0.09], [0.046, 0.09], [0.038, 0.80], [0.0, 0.93], [-0.038, 0.80]], BLADE, "blade", 0.0, 0.013)
	_box(w, "MetalFuller", Vector3(0.018, 0.46, 0.032), Vector3(0, 0.34, 0), E_STEEL_D)


## 鋼戰斧：整把鐵柄、寬刃，背後一根尖刺
static func weapon_steel_axe(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeHL__Haft", 0.022, 0.024, 0.94, Vector3(0, 0.36, 0), E_STEEL_D)
	_cyl(w, "AxeHL__Wrap", 0.030, 0.030, 0.18, Vector3(0, -0.02, 0), E_HIDE)
	_box(w, "AxeHL__MetalCheek", Vector3(0.10, 0.12, 0.055), Vector3(0.01, 0.74, 0), E_STEEL)
	_slab(w, "AxeHL__MetalBlade", [[0.03, 0.80], [0.20, 0.92], [0.25, 0.75], [0.20, 0.56], [0.03, 0.68]], BLADE, "blade", 0.0, 0.016)
	_slab(w, "AxeHL__MetalSpike", [[-0.03, 0.78], [-0.19, 0.735], [-0.03, 0.70]], BLADE, "blade", 0.0, 0.014)
	_slab(w, "AxeHL__MetalTip", [[-0.022, 0.80], [0.022, 0.80], [0.0, 0.93]], E_SILVER, "blade", 0.0, 0.014)


## 厚重闊劍（艾森哈特王室衛士）
static func weapon_broadsword(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.022, 0.022, 0.17, Vector3(0, -0.02, 0), E_CLOTH)
	_box(w, "MetalGuard", Vector3(0.26, 0.05, 0.06), Vector3(0, 0.075, 0), E_IRON_L)
	_ball(w, "MetalPommel", Vector3(0.09, 0.09, 0.06), Vector3(0, -0.13, 0), E_SILVER)
	_slab(w, "MetalBlade", [[-0.055, 0.10], [0.055, 0.10], [0.05, 0.80], [0.0, 0.92], [-0.05, 0.80]], BLADE, "blade", 0.0, 0.014)


# ---------------------------------------------------------------------------
# 弩兵線
# ---------------------------------------------------------------------------
## 灰布長衣外面一件黑棉背心，沒有鐵甲（弩兵）
static func armor_quilted_vest(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_PAD, "fore": E_HIDE, "glove": E_HIDE, "thigh": E_PAD_D, "shin": E_PAD, "shin_n": "Wrap", "boot": E_HIDE, "w": 0.96})
	_loft(spine, "Tunic", [[0.49, 0.13, 0.12], [0.41, 0.198, 0.146], [0.25, 0.202, 0.170], [0.0, 0.180, 0.154]], E_PAD_D)
	for y in [0.33, 0.23, 0.13]:
		_box(spine, "Seam", Vector3(0.28, 0.022, 0.02), Vector3(0, y, 0.166), E_PAD, Vector3(0, 0, 0))
	_loft(hips, "Skirt", [[0.08, 0.185, 0.158], [-0.12, 0.225, 0.196], [-0.27, 0.255, 0.224]], E_PAD)
	_loft(hips, "SkirtHem", [[-0.24, 0.253, 0.222], [-0.30, 0.264, 0.233]], E_PAD_D)
	_belt(root, 0.191, 0.164)
	_sash(root, 0.20)


## 灰棉衣外面一塊小胸甲，手臂和腿都沒有甲（精銳弩兵）
static func armor_breast_jack(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_PAD, "fore": E_HIDE, "glove": E_HIDE, "thigh": E_PAD_D, "shin": E_HIDE, "boot": E_HIDE, "w": 0.98})
	_loft(spine, "Tunic", [[0.50, 0.13, 0.12], [0.42, 0.202, 0.148], [0.25, 0.204, 0.172], [0.0, 0.180, 0.154]], E_PAD)
	_loft(spine, "MetalBreast", [[0.38, 0.150, 0.150], [0.27, 0.196, 0.192], [0.12, 0.180, 0.170], [0.08, 0.176, 0.166]], E_STEEL_D, Vector2(-1.3, 1.3))
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.04, 0.20, 0.03), Vector3(0.10 * s, 0.42, 0.118), E_HIDE, Vector3(-36, 0, 10 * s))
	_loft(hips, "Skirt", [[0.08, 0.186, 0.160], [-0.12, 0.226, 0.197], [-0.25, 0.252, 0.222]], E_PAD)
	_loft(hips, "SkirtHem", [[-0.22, 0.250, 0.220], [-0.28, 0.260, 0.230]], E_PAD_D)
	_belt(root, 0.193, 0.166)
	_sash(root, 0.205)


## 胸甲、三排裙甲、大肩甲，底下鎖子甲和一件長到小腿的黑外套；手肘以下只有皮護腕，方便上弦（重裝弩兵）
static func armor_xbow_plate(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_MAIL, "arm_n": "MailUpper", "fore": E_HIDE, "glove": E_HIDE, "thigh": E_MAIL, "shin": E_STEEL_D, "shin_n": "MetalGreave", "boot": E_HIDE, "w": 1.09})
	_loft(spine, "MetalCuirass", [[0.50, 0.135, 0.125], [0.43, 0.222, 0.160], [0.27, 0.232, 0.206], [0.09, 0.194, 0.168], [0.0, 0.204, 0.175]], E_STEEL)
	_box(spine, "MetalKeel", Vector3(0.03, 0.30, 0.03), Vector3(0, 0.25, 0.198), E_SILVER, Vector3(-5, 0, 0))
	_lames(hips, "MetalFauld", [0.10, 0.210, 0.180], [-0.15, 0.266, 0.236], 3, E_STEEL, E_STEEL_D)
	_loft(hips, "MailSkirt", [[0.0, 0.195, 0.168], [-0.28, 0.272, 0.240]], E_MAIL)
	_loft(hips, "Coat", [[-0.05, 0.20, 0.17], [-0.26, 0.262, 0.230], [-0.52, 0.312, 0.277]], E_CLOTH, Vector2(0.36, TAU - 0.36), 18)
	_loft(hips, "CoatEdge", [[-0.49, 0.312, 0.277], [-0.55, 0.322, 0.287]], E_PAD, Vector2(0.36, TAU - 0.36), 18)
	_belt(root, 0.217, 0.188)
	_joints(root, 1.12, E_STEEL, E_STEEL_D, 3, Color(0, 0, 0, 0), false)
	_sash(root, 0.24)


## 整身黑板甲、四片下垂的寬肩甲、冷銀鑲邊、短破披風（艾森哈特王室重弩兵）
static func armor_xbow_royal(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_IRON, "arm_n": "MetalUpper", "fore": E_IRON_L, "fore_n": "MetalBracer", "glove": E_IRON_D, "thigh": E_IRON, "shin": E_IRON_L, "shin_n": "MetalGreave", "boot": E_IRON_D, "w": 1.15})
	_loft(spine, "MetalCuirass", [[0.50, 0.14, 0.13], [0.44, 0.240, 0.170], [0.27, 0.250, 0.215], [0.09, 0.205, 0.175], [0.0, 0.215, 0.183]], E_IRON)
	for s in [1.0, -1.0]:
		_box(spine, "MetalGilt", Vector3(0.035, 0.24, 0.025), Vector3(0.085 * s, 0.19, 0.196), E_SILVER, Vector3(-3, 0, -38 * s))
	_lames(hips, "MetalFauld", [0.10, 0.215, 0.185], [-0.18, 0.280, 0.248], 3, E_IRON_L, E_IRON)
	_loft(hips, "MetalFauldRim", [[-0.165, 0.286, 0.254], [-0.205, 0.294, 0.262]], E_SILVER)
	_loft(hips, "MailSkirt", [[0.0, 0.20, 0.17], [-0.42, 0.295, 0.260]], E_MAIL)
	_belt(root, 0.224, 0.194)
	_joints(root, 1.24, E_IRON_L, E_IRON, 4, E_SILVER)
	_loft(spine, "MetalGorget", [[0.57, 0.12, 0.12], [0.50, 0.180, 0.155]], E_IRON_L)
	_torn_cape(root, -0.12, E_CLOTH, 0.92)
	_box(spine, "TeamSash", Vector3(0.13, 0.30, 0.03), Vector3(0, 0.16, -0.31), TEAM, Vector3(9, 0, 0))


## 鎖甲頭巾，額頭一圈陣營色布帶（弩兵）
static func helm_grey_coif(root: Node3D) -> void:
	var head := _head_face(root)
	_loft(head, "Mail", [[0.335, 0.02, 0.02, -0.01], [0.31, 0.09, 0.10, -0.01], [0.235, 0.137, 0.145], [0.18, 0.143, 0.150]], E_MAIL)
	_loft(head, "Mail", [[0.20, 0.143, 0.150], [0.04, 0.152, 0.155, -0.01], [-0.05, 0.20, 0.17], [-0.10, 0.23, 0.18]], E_MAIL, Vector2(0.62, TAU - 0.62))
	_loft(head, "TeamBand", [[0.255, 0.140, 0.148], [0.200, 0.152, 0.159]], TEAM)
	_team_tail(head, 0.19, -0.17)


## 寬沿鋼盔鑲冷銀邊，下巴和脖子包在鐵護喉裡，只露出眼睛一帶（重裝弩兵）
static func helm_gorget_hat(root: Node3D) -> void:
	helm_steel_hat(root)
	var head := _j(root, "Head")
	_loft(head, "MetalBrimRim", [[0.190, 0.234, 0.241], [0.164, 0.244, 0.251]], E_SILVER)
	_loft(head, "MetalGorget", [[0.085, 0.158, 0.172], [-0.02, 0.172, 0.180], [-0.10, 0.225, 0.200]], E_STEEL_D)
	_loft(head, "MetalGorgetRim", [[0.095, 0.160, 0.174], [0.070, 0.163, 0.177]], E_SILVER)


## 尖頭全罩盔：前面起稜、一條橫窺縫、冷銀邊（艾森哈特王室重弩兵）
static func helm_beak_sallet(root: Node3D) -> void:
	var head := _j(root, "Head")
	_dome(head, 0.16, 0.42, 0.162, 0.170, E_IRON_L, 0.03)
	_loft(head, "MetalFacePlate", [[0.24, 0.156, 0.166], [0.06, 0.160, 0.205], [-0.08, 0.150, 0.165]], E_IRON_L, Vector2(-1.7, 1.7))
	_loft(head, "MetalBack", [[0.18, 0.160, 0.168], [0.0, 0.170, 0.190, -0.02]], E_IRON, Vector2(1.5, TAU - 1.5))
	_box(head, "MetalRidge", Vector3(0.035, 0.20, 0.04), Vector3(0, 0.060, 0.195), E_SILVER, Vector3(-8, 0, 0))
	_box(head, "Slit", Vector3(0.23, 0.042, 0.05), Vector3(0, 0.205, 0.158), DARK)
	_loft(head, "MetalBrow", [[0.262, 0.153, 0.166], [0.232, 0.162, 0.175]], E_SILVER, Vector2(-1.6, 1.6))
	_loft(head, "MetalGorget", [[-0.04, 0.150, 0.160], [-0.10, 0.205, 0.180]], E_IRON)
	_plume(head, 0.45, 5, 0.85)


## 右腰的黑皮短箭袋（整條弩兵線共用）
static func quiver_bolts(root: Node3D) -> void:
	_quiver(root, E_HIDE.lightened(0.08), 0.32, E_SILVER)


## 弩：stock 弩身顏色、prod 弩臂顏色、span 單邊弩臂長、thick 弩臂粗細。握法與長度跟通用的弩一樣
static func _xbow(root: Node3D, stock: Color, prod: Color, span: float, thick: float) -> Node3D:
	var w := _j(root, "WeaponMount")
	_box(w, "Xbow__Stock", Vector3(0.065, 0.82, 0.075), Vector3(0, 0.2, 0), stock)
	_box(w, "Xbow__Butt", Vector3(0.075, 0.18, 0.11), Vector3(0, -0.16, -0.02), stock)
	for s in [1.0, -1.0]:
		_box(w, "Xbow__MetalProd", Vector3(span, thick, thick), Vector3(span * 0.49 * s, 0.57 - 0.13 * span, 0), prod, Vector3(0, 0, -15 * s))
	_box(w, "Xbow__String", Vector3(span * 1.86, 0.014, 0.014), Vector3(0, 0.57 - 0.28 * span, 0.02), Color(0.70, 0.70, 0.68))
	_box(w, "Xbow__MetalStirrup", Vector3(0.15, 0.03, 0.03), Vector3(0, 0.68, 0), prod)
	_cyl(w, "Xbow__Bolt", 0.011, 0.011, 0.34, Vector3(0, 0.42, 0.055), WOOD)
	_cyl(w, "Xbow__MetalHead", 0.0, 0.028, 0.07, Vector3(0, 0.62, 0.055), BLADE)
	return w


## 黑木弩、鐵弩臂（精銳弩兵）
static func weapon_xbow_dark(root: Node3D) -> void:
	_xbow(root, LEATHER_D, E_STEEL, 0.39, 0.042)


## 重弩：弩身包鐵、弩臂更粗（重裝弩兵）
static func weapon_xbow_steel(root: Node3D) -> void:
	var w := _xbow(root, LEATHER_D, E_STEEL, 0.43, 0.056)
	for y in [0.08, 0.36]:
		_box(w, "Xbow__MetalBand", Vector3(0.080, 0.05, 0.090), Vector3(0, y, 0), E_STEEL_D)


## 頂級鋼鐵重弩：整把鋼的，弩臂又寬又亮，後面有絞盤（艾森哈特王室重弩兵）
static func weapon_xbow_royal(root: Node3D) -> void:
	var w := _xbow(root, E_IRON_L, E_SILVER, 0.47, 0.070)
	for y in [0.08, 0.36]:
		_box(w, "Xbow__MetalBand", Vector3(0.085, 0.05, 0.095), Vector3(0, y, 0), E_SILVER)
	_cyl(w, "Xbow__MetalWinch", 0.05, 0.05, 0.17, Vector3(0, -0.06, 0.04), E_SILVER, Vector3(0, 0, 90))


## 輕騎兵：同一套鎖甲衣，戴毛線手套（顏色跟瓦爾德馬克的 WOOL_GLOVE 一樣）
static func armor_light_rider(root: Node3D) -> void:
	armor_rider_mail(root, Color(0.60, 0.55, 0.45))


# ---------------------------------------------------------------------------
# 騎兵線：下襬都只到大腿，騎馬時不會插進馬背
# ---------------------------------------------------------------------------
## 鎖子甲外面一件灰布短罩衫（輕騎兵）
static func armor_rider_mail(root: Node3D, glove := E_HIDE) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_MAIL, "arm_n": "MailUpper", "fore": E_HIDE, "glove": glove, "thigh": E_PAD_D, "shin": E_HIDE, "boot": E_HIDE, "w": 0.98})
	_loft(spine, "Mail", [[0.50, 0.12, 0.11], [0.43, 0.205, 0.145], [0.25, 0.20, 0.165], [0.0, 0.175, 0.15]], E_MAIL)
	_loft(spine, "Tabard", [[0.45, 0.150, 0.142], [0.25, 0.192, 0.175], [0.05, 0.180, 0.155], [-0.03, 0.182, 0.158]], E_PAD)
	_loft(hips, "MailSkirt", [[0.05, 0.17, 0.145], [-0.27, 0.245, 0.215]], E_MAIL)
	_loft(hips, "Skirt", [[0.08, 0.186, 0.160], [-0.21, 0.250, 0.220]], E_PAD, Vector2(0.30, TAU - 0.30), 18)
	_belt(root, 0.192, 0.166)
	_sash(root, 0.20)


## 鎖子甲、胸甲、小肩甲，黑布下襬（艾森哈特騎兵）
static func armor_rider_breast(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_MAIL, "arm_n": "MailUpper", "fore": E_STEEL_D, "fore_n": "MetalBracer", "glove": E_HIDE, "thigh": E_MAIL, "shin": E_STEEL_D, "shin_n": "MetalGreave", "boot": E_HIDE, "w": 1.02})
	_loft(spine, "Mail", [[0.50, 0.125, 0.115], [0.43, 0.208, 0.148], [0.0, 0.178, 0.153]], E_MAIL)
	_loft(spine, "MetalBreast", [[0.41, 0.178, 0.152], [0.27, 0.215, 0.195], [0.09, 0.188, 0.166], [0.02, 0.193, 0.170]], E_STEEL)
	_loft(hips, "MailSkirt", [[0.05, 0.185, 0.16], [-0.18, 0.248, 0.218]], E_MAIL)
	_loft(hips, "Skirt", [[-0.10, 0.215, 0.186], [-0.29, 0.274, 0.242]], E_CLOTH)
	_belt(root, 0.203, 0.176)
	_joints(root, 0.88, E_STEEL, E_STEEL_D, 1, Color(0, 0, 0, 0), false)
	_sash(root, 0.215)


## 鐵灰全身板甲、三排裙甲、高領（艾森哈特騎士）
static func armor_knight_plate(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_STEEL_D, "arm_n": "MetalUpper", "fore": E_STEEL, "fore_n": "MetalBracer", "glove": E_STEEL_D, "thigh": E_STEEL_D, "shin": E_STEEL, "shin_n": "MetalGreave", "boot": E_STEEL_D, "w": 1.07})
	_loft(spine, "MetalCuirass", [[0.50, 0.135, 0.125], [0.44, 0.222, 0.160], [0.27, 0.230, 0.204], [0.09, 0.188, 0.164], [0.0, 0.200, 0.172]], E_STEEL)
	_box(spine, "MetalKeel", Vector3(0.035, 0.32, 0.035), Vector3(0, 0.25, 0.196), E_SILVER, Vector3(-6, 0, 0))
	_lames(hips, "MetalFauld", [0.10, 0.204, 0.175], [-0.17, 0.266, 0.234], 3, E_STEEL_D, E_STEEL)
	_loft(hips, "Skirt", [[0.0, 0.19, 0.163], [-0.28, 0.276, 0.244]], E_CLOTH)
	_belt(root, 0.210, 0.181)
	_joints(root, 1.08, E_STEEL, E_STEEL_D, 2)
	_loft(spine, "MetalGorget", [[0.57, 0.12, 0.12], [0.50, 0.175, 0.150]], E_STEEL_D)
	_sash(root, 0.235)


## 黑板甲鑲冷銀邊、大肩甲、深灰短披風（艾森哈特重裝騎士）
static func armor_royal_plate(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_IRON, "arm_n": "MetalUpper", "fore": E_IRON_L, "fore_n": "MetalBracer", "glove": E_IRON_D, "thigh": E_IRON, "shin": E_IRON_L, "shin_n": "MetalGreave", "boot": E_IRON_D, "w": 1.13})
	_loft(spine, "MetalCuirass", [[0.50, 0.14, 0.13], [0.44, 0.236, 0.168], [0.27, 0.244, 0.212], [0.09, 0.198, 0.172], [0.0, 0.210, 0.180]], E_IRON_L)
	_loft(spine, "MetalGilt", [[0.455, 0.232, 0.166], [0.415, 0.245, 0.180]], E_SILVER)
	_box(spine, "MetalKeel", Vector3(0.04, 0.30, 0.035), Vector3(0, 0.24, 0.204), E_SILVER, Vector3(-6, 0, 0))
	_lames(hips, "MetalFauld", [0.10, 0.214, 0.184], [-0.20, 0.282, 0.250], 3, E_IRON, E_IRON_L)
	_loft(hips, "MetalFauldRim", [[-0.185, 0.288, 0.256], [-0.225, 0.295, 0.263]], E_SILVER)
	_loft(hips, "Skirt", [[0.0, 0.20, 0.17], [-0.29, 0.285, 0.252]], E_CLOTH)
	_belt(root, 0.222, 0.192)
	_joints(root, 1.22, E_IRON_L, E_IRON, 2, E_SILVER)
	_loft(spine, "MetalGorget", [[0.58, 0.125, 0.125], [0.50, 0.185, 0.158]], E_IRON)
	var back := Vector2(1.9, TAU - 1.9)
	_loft(spine, "Cape", [[0.47, 0.24, 0.165], [0.24, 0.29, 0.25, -0.02], [-0.10, 0.33, 0.31, -0.06]], E_CLOTH, back, 16)
	_loft(spine, "CapeEdge", [[-0.08, 0.333, 0.313, -0.06], [-0.14, 0.342, 0.322, -0.065]], E_SILVER, back, 16)
	_box(spine, "TeamSash", Vector3(0.14, 0.32, 0.03), Vector3(0, 0.12, -0.315), TEAM, Vector3(9, 0, 0))


## 層層疊起的純黑厚板甲、尖角巨肩甲、又長又破的黑披風（艾森哈特禁衛騎士）
static func armor_grand_plate(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": E_IRON_D, "arm_n": "MetalUpper", "fore": E_IRON, "fore_n": "MetalBracer", "glove": E_IRON_D, "thigh": E_IRON_D, "shin": E_IRON, "shin_n": "MetalGreave", "boot": E_IRON_D, "w": 1.24})
	_loft(spine, "MetalCuirass", [[0.50, 0.15, 0.14], [0.44, 0.262, 0.185], [0.27, 0.275, 0.235], [0.09, 0.220, 0.188], [0.0, 0.232, 0.196]], E_IRON)
	# 胸口兩道往上張開的銀稜，中間一道直的
	for s in [1.0, -1.0]:
		_box(spine, "MetalGilt", Vector3(0.035, 0.27, 0.03), Vector3(0.095 * s, 0.30, 0.205), E_SILVER, Vector3(-4, 0, -36 * s))
	_box(spine, "MetalKeel", Vector3(0.04, 0.24, 0.04), Vector3(0, 0.14, 0.215), E_SILVER, Vector3(4, 0, 0))
	_lames(hips, "MetalFauld", [0.11, 0.236, 0.200], [-0.24, 0.315, 0.280], 4, E_IRON_L, E_IRON)
	_loft(hips, "MetalFauldRim", [[-0.225, 0.322, 0.287], [-0.27, 0.332, 0.297]], E_SILVER)
	_belt(root, 0.246, 0.210, E_IRON_D)
	for n in ["L", "R"]:
		var side := 1.0 if n == "L" else -1.0
		var sh := _j(root, "Shoulder" + n)
		# 三層往外張的肩甲，最上面往斜上方挑一根角
		for i in 3:
			var y := 0.03 - 0.085 * i
			_loft(sh, "MetalLame", [[y + 0.04, 0.135 + 0.004 * i, 0.150, 0.0], [y - 0.05, 0.185 - 0.012 * i, 0.195 - 0.012 * i, 0.0]], E_IRON_L if i % 2 == 0 else E_IRON)
			_loft(sh, "MetalPauldronRim", [[y - 0.035, 0.182 - 0.012 * i, 0.192 - 0.012 * i], [y - 0.062, 0.191 - 0.012 * i, 0.201 - 0.012 * i]], E_SILVER if i == 2 else E_IRON_D)
		_ball(sh, "MetalPauldron", Vector3(0.32, 0.22, 0.34), Vector3(0.02 * side, 0.08, 0), E_IRON_L)
		_cyl(sh, "MetalHorn", 0.0, 0.055, 0.22, Vector3(0.13 * side, 0.22, 0), E_SILVER, Vector3(0, 0, -34 * side))
		_ball(_j(root, "Elbow" + n), "MetalElbow", Vector3(0.21, 0.17, 0.21), Vector3(0, 0.02, 0), E_IRON_L)
		_ball(_j(root, "Knee" + n), "MetalKnee", Vector3(0.23, 0.18, 0.24), Vector3(0, 0.01, 0.03), E_SILVER)
		_loft(_j(root, "Leg" + n), "MetalCuisse", [[-0.12, 0.138, 0.142], [-0.40, 0.112, 0.116]], E_IRON)
	_loft(spine, "MetalGorget", [[0.60, 0.135, 0.135], [0.50, 0.205, 0.175]], E_IRON_L)
	_torn_cape(root, -0.24, E_IRON_D.lerp(E_CLOTH, 0.5), 1.08)
	_box(spine, "TeamSash", Vector3(0.15, 0.32, 0.03), Vector3(0, 0.12, -0.33), TEAM, Vector3(9, 0, 0))


## 只在臉中間開一道 T 字口的鋼盔（艾森哈特騎兵）
static func helm_barbute(root: Node3D) -> void:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.23, 0.28, 0.24), Vector3(0, 0.13, 0.01), SKIN.darkened(0.12))
	_dome(head, 0.215, 0.410, 0.157, 0.164, E_STEEL)
	_loft(head, "MetalSides", [[0.225, 0.156, 0.163], [0.165, 0.158, 0.165]], E_STEEL, Vector2(0.95, TAU - 0.95))
	_loft(head, "MetalSides", [[0.170, 0.158, 0.165], [0.0, 0.162, 0.172], [-0.07, 0.165, 0.172]], E_STEEL, Vector2(0.24, TAU - 0.24))
	for s in [1.0, -1.0]:
		_box(head, "Eye", Vector3(0.045, 0.045, 0.03), Vector3(0.062 * s, 0.185, 0.122), DARK)
	_box(head, "MetalNasal", Vector3(0.035, 0.12, 0.035), Vector3(0, 0.190, 0.162), E_SILVER)
	_loft(head, "MetalGorget", [[-0.03, 0.155, 0.16], [-0.09, 0.200, 0.175]], E_STEEL_D)
	_loft(head, "TeamBand", [[0.300, 0.139, 0.147], [0.250, 0.153, 0.161]], TEAM)
	_team_tail(head, 0.22, -0.18)


## 圓頂全罩盔、面罩一排直縫，中等盔纓（艾森哈特騎士）
static func helm_knight(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalHelm", [[0.24, 0.158, 0.166], [0.05, 0.158, 0.166], [-0.06, 0.140, 0.145]], E_STEEL)
	_dome(head, 0.235, 0.415, 0.158, 0.166, E_STEEL, 0.02)
	_loft(head, "MetalVisor", [[0.26, 0.156, 0.172], [0.08, 0.166, 0.200], [-0.03, 0.150, 0.170]], E_STEEL_D, Vector2(-1.15, 1.15), 10)
	_box(head, "Slit", Vector3(0.20, 0.038, 0.05), Vector3(0, 0.210, 0.160), DARK)
	for x in [-0.075, 0.0, 0.075]:
		_box(head, "Breath", Vector3(0.026, 0.10, 0.03), Vector3(x, 0.075, 0.190 - 1.6 * x * x), DARK)
	_loft(head, "MetalGorget", [[-0.03, 0.150, 0.155], [-0.10, 0.200, 0.175]], E_STEEL_D)
	_plume(head, 0.45, 5, 0.9)


## 平頂大盔：冷銀十字窺縫、直立的大盔纓（艾森哈特重裝騎士）
static func helm_royal_crest(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalHelm", [[0.41, 0.03, 0.03], [0.395, 0.125, 0.135], [0.26, 0.160, 0.170], [0.05, 0.162, 0.176], [-0.07, 0.150, 0.165]], E_IRON_L)
	_loft(head, "MetalRimTop", [[0.400, 0.128, 0.138], [0.360, 0.142, 0.152]], E_SILVER)
	_box(head, "MetalCrossV", Vector3(0.045, 0.40, 0.03), Vector3(0, 0.155, 0.170), E_SILVER)
	_box(head, "MetalCrossH", Vector3(0.24, 0.09, 0.03), Vector3(0, 0.210, 0.160), E_SILVER)
	_box(head, "Slit", Vector3(0.21, 0.040, 0.04), Vector3(0, 0.210, 0.168), DARK)
	for s in [1.0, -1.0]:
		_box(head, "Breath", Vector3(0.06, 0.05, 0.03), Vector3(0.075 * s, 0.065, 0.160), DARK)
	_loft(head, "MetalGorget", [[-0.03, 0.155, 0.165], [-0.10, 0.210, 0.185]], E_IRON)
	_plume(head, 0.52, 7, 1.1)


## 尖頂全罩盔：額前一圈鐵刺冠、往前凸的尖嘴面罩、長盔纓（艾森哈特禁衛騎士）
static func helm_grand(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalHelm", [[0.28, 0.164, 0.176], [0.05, 0.165, 0.176], [-0.07, 0.150, 0.158]], E_IRON_L)
	_dome(head, 0.27, 0.455, 0.158, 0.170, E_IRON_L, 0.03)
	_loft(head, "MetalVisor", [[0.25, 0.162, 0.180], [0.09, 0.168, 0.230], [-0.06, 0.155, 0.175]], E_IRON, Vector2(-1.2, 1.2), 10)
	_box(head, "MetalRidge", Vector3(0.035, 0.26, 0.04), Vector3(0, 0.080, 0.222), E_SILVER)
	_box(head, "Slit", Vector3(0.22, 0.042, 0.05), Vector3(0, 0.205, 0.180), DARK)
	_loft(head, "MetalCrown", [[0.315, 0.148, 0.160], [0.262, 0.166, 0.180]], E_SILVER)
	for a in [-1.35, -0.68, 0.0, 0.68, 1.35, 2.5, -2.5]:
		_cyl(head, "MetalSpike", 0.0, 0.030, 0.13, Vector3(sin(a) * 0.155, 0.365, cos(a) * 0.168), E_SILVER, Vector3(12 * cos(a), 0, -12 * sin(a)))
	_loft(head, "MetalGorget", [[-0.03, 0.160, 0.170], [-0.11, 0.220, 0.195]], E_IRON)
	_plume(head, 0.53, 8, 1.2)


## 小圓鐵盾（輕騎兵）
static func shield_cav_round(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.26, 0.26)
	_slab(mt, "Back", _scaled(o, 0.94), E_HIDE, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, E_STEEL_D, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(o, 0.85), E_PAD, "shield", 0.045, 0.03)
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.09), Vector3(0.078, 0, 0.12), TEAM)
	_slab(mt, "MetalBoss", _oval(0.08, 0.08), E_STEEL_D, "shield", 0.080, 0.05)


static func _cav_shield(root: Node3D, face: Color, rim: Color, s := 1.0) -> Node3D:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.27, 0.32], [0.27, 0.32], [0.28, 0.06], [0.19, -0.24], [0.0, -0.48], [-0.19, -0.24], [-0.28, 0.06]].map(func(q): return [q[0] * s, q[1] * s])
	_slab(mt, "Back", _scaled(o, 0.94), E_HIDE, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, rim, "shield", 0.03, 0.04)
	_slab(mt, "MetalFace", _scaled(o, 0.86), face, "shield", 0.045, 0.04)
	return mt


## 騎士盾：黑灰對半（艾森哈特騎兵）
static func shield_cav_heater(root: Node3D) -> void:
	var mt := _cav_shield(root, E_STEEL, E_STEEL_D, 0.96)
	_slab(mt, "MetalHalf", [[0.0, 0.26], [-0.225, 0.26], [-0.23, 0.05], [-0.155, -0.20], [0.0, -0.39]], E_IRON, "shield", 0.080, 0.01)
	_box(mt, "TeamChief", Vector3(0.025, 0.45, 0.11), Vector3(0.090, 0, 0.225), TEAM)


## 騎士盾：鐵灰、中間直稜與兩道人字鐵條（艾森哈特騎士）
static func shield_cav_ridge(root: Node3D) -> void:
	var mt := _cav_shield(root, E_STEEL_D, E_STEEL, 1.04)
	_box(mt, "MetalPale", Vector3(0.03, 0.055, 0.62), Vector3(0.088, 0, -0.08), E_STEEL)
	for s in [1.0, -1.0]:
		_box(mt, "MetalChevron", Vector3(0.022, 0.24, 0.07), Vector3(0.086, 0.09 * s, -0.04), E_STEEL, Vector3(-38 * s, 0, 0))
	_box(mt, "TeamChief", Vector3(0.025, 0.48, 0.11), Vector3(0.090, 0, 0.25), TEAM)


## 騎士盾：黑鐵、冷銀寬邊與銀十字（艾森哈特重裝騎士）
static func shield_cav_silver(root: Node3D) -> void:
	var mt := _cav_shield(root, E_IRON, E_SILVER, 1.06)
	_box(mt, "MetalPale", Vector3(0.025, 0.075, 0.66), Vector3(0.088, 0, -0.08), E_SILVER)
	_box(mt, "MetalFess", Vector3(0.025, 0.42, 0.075), Vector3(0.088, 0, 0.03), E_SILVER)
	_box(mt, "TeamChief", Vector3(0.025, 0.49, 0.11), Vector3(0.090, 0, 0.255), TEAM)


## 大騎士盾：疊三層的黑鐵板、銀邊、中央鐵刺（艾森哈特禁衛騎士）
static func shield_grand(root: Node3D) -> void:
	var mt := _cav_shield(root, E_IRON_D, E_SILVER, 1.18)
	var o := [[-0.27, 0.32], [0.27, 0.32], [0.28, 0.06], [0.19, -0.24], [0.0, -0.48], [-0.19, -0.24], [-0.28, 0.06]]
	_slab(mt, "MetalLayer", _scaled(o, 0.80), E_IRON_L, "shield", 0.080, 0.02)
	_slab(mt, "MetalLayerB", _scaled(o, 0.66), E_IRON_D, "shield", 0.095, 0.02)
	for s in [1.0, -1.0]:
		_box(mt, "MetalSaltire", Vector3(0.022, 0.38, 0.05), Vector3(0.112, 0, -0.04), E_SILVER, Vector3(50 * s, 0, 0))
	_cyl(mt, "MetalBossSpike", 0.0, 0.065, 0.15, Vector3(0.18, 0, -0.04), E_SILVER, Vector3(0, 0, -90))
	_box(mt, "TeamChief", Vector3(0.025, 0.53, 0.11), Vector3(0.105, 0, 0.29), TEAM)


## 頂級鋼鐵長劍：又寬又長、尖齒護手（艾森哈特禁衛騎士）
static func weapon_master_sword(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.023, 0.023, 0.19, Vector3(0, -0.03, 0), E_IRON_D)
	for s in [1.0, -1.0]:
		_slab(w, "MetalGuard", [[0.0, 0.06], [0.0, 0.12], [0.17 * s, 0.17], [0.14 * s, 0.07]], E_SILVER, "blade", 0.0, 0.028)
	_ball(w, "MetalPommel", Vector3(0.10, 0.10, 0.06), Vector3(0, -0.145, 0), E_SILVER)
	_slab(w, "MetalBlade", [[-0.056, 0.10], [0.056, 0.10], [0.045, 0.86], [0.0, 1.02], [-0.045, 0.86]], BLADE, "blade", 0.0, 0.014)
	_box(w, "MetalFuller", Vector3(0.026, 0.56, 0.036), Vector3(0, 0.40, 0), E_IRON)


static func _lance(root: Node3D, shaft: Color, r: float) -> Node3D:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Lance__Haft", r * 0.75, r, 2.1, Vector3(0, 0.55, 0), shaft)
	_cyl(w, "Lance__MetalHead", 0.0, 0.040, 0.26, Vector3(0, 1.73, 0), BLADE)
	return w


## 灰木騎槍（輕騎兵）
static func lance_ash(root: Node3D) -> void:
	_lance(root, WOOD.darkened(0.25), 0.030)


## 灰漆騎槍、灰燕尾小槍旗（艾森哈特騎兵）
static func lance_grey(root: Node3D) -> void:
	var w := _lance(root, E_PAD, 0.032)
	_box(w, "Lance__PennonCloth", Vector3(0.24, 0.10, 0.014), Vector3(0.14, 1.50, 0), E_CLOTH)
	_box(w, "Lance__PennonCloth", Vector3(0.17, 0.08, 0.014), Vector3(0.105, 1.41, 0), E_PAD)


## 黑桿騎槍、鐵護手盤（艾森哈特騎士）
static func lance_iron(root: Node3D) -> void:
	var w := _lance(root, E_IRON_L, 0.036)
	_cyl(w, "Lance__MetalVamplate", 0.035, 0.105, 0.11, Vector3(0, 0.16, 0), E_STEEL)


## 黑桿銀箍騎槍（艾森哈特重裝騎士）
static func lance_banded(root: Node3D) -> void:
	var w := _lance(root, E_IRON, 0.038)
	_cyl(w, "Lance__MetalVamplate", 0.035, 0.115, 0.13, Vector3(0, 0.16, 0), E_SILVER)
	for y in [0.50, 0.85, 1.20, 1.55]:
		_cyl(w, "Lance__MetalRing", 0.040, 0.042, 0.06, Vector3(0, y, 0), E_SILVER)


## 重騎槍：越往後越粗的錐形黑鐵槍、大護手盤（艾森哈特禁衛騎士）。長度跟通用騎槍一樣
static func lance_grand(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	for k in 6:
		var y := 0.18 + 0.24 * k
		_cyl(w, "Lance__MetalHaft", lerpf(0.066, 0.026, (k + 1) / 6.0), lerpf(0.066, 0.026, k / 6.0), 0.245, Vector3(0, y + 0.12, 0), E_IRON_L if k % 2 == 0 else E_IRON_D)
	_cyl(w, "Lance__Haft", 0.030, 0.042, 0.70, Vector3(0, -0.16, 0), E_IRON_D)
	_cyl(w, "Lance__MetalVamplate", 0.055, 0.145, 0.15, Vector3(0, 0.16, 0), E_SILVER)
	_cyl(w, "Lance__MetalHead", 0.0, 0.040, 0.28, Vector3(0, 1.74, 0), BLADE)
