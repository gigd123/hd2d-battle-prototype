class_name NationPartsA
extends NationRigs
## A 騎士王國的裝備零件（Leo 2026-12-23：每一階外貌裝備都不同，以後武器店、防具店賣的就是這些）。
## 一個函式 = 一件裝備：armor_ 身體盔甲、helm_ 頭盔、shield_ 盾、weapon_／lance_ 武器。SETS = 每個兵種穿哪幾件，
## 同一條線可以共用零件，也可以換成完全不同的。只管外觀，數值在兵種資料。
## 盔纓或布帶、盾上緣、腰後布帶名字帶 Team（可換色），其他是國家色。

const SETS := {
	# 騎士線
	"a_squire": ["armor_mail_surcoat", "helm_coif", "shield_heater_plain", "weapon_sword", "lance_plain"],
	"a_noble_cav": ["armor_mail_breastplate", "helm_nasal", "shield_heater_pale", "weapon_sword", "lance_pennon"],
	"a_knight": ["armor_plate_jupon", "helm_open_bascinet", "shield_heater_bend", "weapon_sword", "lance_blue"],
	"a_heavy_knight": ["armor_full_plate", "helm_great_plume", "shield_quartered", "weapon_sword", "lance_painted"],
	# 輕騎線
	"a_militia_rider": ["armor_linen_tunic", "helm_leather_cap", "shield_round_small", "weapon_sword"],
	"a_light_cav": ["armor_leather_jerkin", "helm_skullcap", "shield_heater_plain", "weapon_sword"],
	# 步兵線
	"a_militia": ["armor_linen_tunic", "helm_hood", "shield_round_small"],
	"a_spearman": ["armor_gambeson", "helm_skullcap", "shield_heater_plain"],
	"a_swordsman": ["armor_mail_surcoat", "helm_kettle", "shield_kite_chevron", "weapon_sword"],
	"a_heavy_inf": ["armor_plate_tabard", "helm_beaked", "shield_kite_cross", "weapon_sword"],
	# 弓兵線
	"a_militia_archer": ["armor_linen_tunic", "helm_straw_hat", "quiver_hip", "weapon_sword"],
	"a_crossbow": ["armor_brigandine", "helm_skullcap", "quiver_bolts", "weapon_sword"],
	"a_archer": ["armor_padded_jack", "helm_kettle", "weapon_sword"],
}


## 板甲＋深藍長罩袍（重裝步兵）
static func armor_plate_tabard(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": STEEL_D, "arm_n": "MetalUpper", "fore": STEEL, "fore_n": "MetalBracer", "glove": STEEL_D, "thigh": STEEL_D, "shin": STEEL, "shin_n": "MetalGreave", "boot": STEEL_D, "w": 0.96})
	_loft(spine, "Tabard", [[0.48, 0.13, 0.11], [0.40, 0.20, 0.155], [0.25, 0.205, 0.175], [0.06, 0.165, 0.145], [-0.03, 0.172, 0.15]], A_BLUE)
	# 罩袍長到小腿，前面開衩露出象牙白內裡，下緣金邊
	_loft(hips, "SkirtIn", [[0.05, 0.16, 0.14], [-0.44, 0.25, 0.22]], A_IVORY)
	_loft(hips, "Skirt", [[0.08, 0.178, 0.155], [-0.15, 0.225, 0.195], [-0.46, 0.30, 0.265]], A_BLUE, Vector2(0.38, TAU - 0.38), 18)
	_loft(hips, "SkirtHem", [[-0.44, 0.302, 0.267], [-0.51, 0.315, 0.278]], GOLD, Vector2(0.38, TAU - 0.38), 18)
	_loft(hips, "Belt", [[0.10, 0.182, 0.16], [0.03, 0.186, 0.164]], LEATHER)
	_box(hips, "MetalBuckle", Vector3(0.07, 0.07, 0.03), Vector3(0, 0.065, 0.165), GOLD)
	# 胸前國徽：金色菱形星
	_box(spine, "Star", Vector3(0.13, 0.13, 0.02), Vector3(0, 0.27, 0.172), GOLD, Vector3(-4, 0, 45))
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalPauldron", Vector3(0.22, 0.19, 0.24), Vector3(0, 0.02, 0), STEEL)
		_loft(sh, "MetalTrim", [[-0.03, 0.112, 0.118], [-0.075, 0.112, 0.118]], GOLD)
		_ball(_j(root, "Elbow" + s), "MetalElbow", Vector3(0.17, 0.13, 0.17), Vector3(0, 0.02, 0), STEEL)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.18, 0.15, 0.18), Vector3(0, 0.01, 0.03), STEEL)
	_sash(root, 0.17)


## 深藍棉甲＋鎖甲短袖、象牙白肩巾、腰側箭袋（弓箭手）
static func armor_padded_jack(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": A_BLUE, "fore": LEATHER, "glove": LEATHER_D, "thigh": Color(0.30, 0.26, 0.21), "shin": LEATHER, "boot": LEATHER_D, "w": 0.98})
	_loft(spine, "Tunic", [[0.48, 0.13, 0.11], [0.40, 0.20, 0.15], [0.25, 0.205, 0.172], [0.06, 0.178, 0.15], [-0.03, 0.182, 0.155]], A_BLUE)
	# 棉甲的直向車縫線與前襟
	for x in [-0.115, 0.115]:
		_box(spine, "Seam", Vector3(0.018, 0.34, 0.02), Vector3(x, 0.20, 0.143), A_BLUE.darkened(0.45), Vector3(-3, 0, 0))
	_box(spine, "Seam", Vector3(0.03, 0.38, 0.02), Vector3(0, 0.20, 0.168), A_BLUE.darkened(0.5), Vector3(-3, 0, 0))
	_loft(hips, "SkirtIn", [[0.05, 0.16, 0.14], [-0.30, 0.225, 0.20]], A_IVORY.darkened(0.15))
	_loft(hips, "Skirt", [[0.08, 0.185, 0.158], [-0.15, 0.23, 0.20], [-0.33, 0.275, 0.24]], A_BLUE, Vector2(0.24, TAU - 0.24), 18)
	_loft(hips, "SkirtHem", [[-0.32, 0.275, 0.24], [-0.365, 0.285, 0.25]], A_BLUE.darkened(0.45), Vector2(0.24, TAU - 0.24), 18)
	_loft(hips, "Belt", [[0.11, 0.192, 0.166], [0.04, 0.197, 0.17]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.07, 0.07, 0.03), Vector3(0, 0.075, 0.172), GOLD)
	for s in ["L", "R"]:
		# 棉甲底下露出的鎖甲短袖
		_loft(_j(root, "Shoulder" + s), "MailSleeve", [[0.06, 0.07, 0.07], [0.0, 0.11, 0.115], [-0.15, 0.10, 0.105]], MAIL)
		_loft(_j(root, "Knee" + s), "BootTop", [[0.0, 0.098, 0.105], [-0.07, 0.108, 0.115]], LEATHER_D)
	# 象牙白肩巾
	_loft(spine, "Scarf", [[0.58, 0.12, 0.115], [0.51, 0.185, 0.155], [0.45, 0.225, 0.18], [0.425, 0.22, 0.175]], A_IVORY.darkened(0.22))
	# 斜背皮帶與右腰箭袋（不擋背後的識別布帶）
	_box(spine, "Strap", Vector3(0.05, 0.52, 0.37), Vector3(0, 0.18, 0), LEATHER, Vector3(0, 0, 34))
	var q := ProceduralRigs._joint(hips, "QuiverA", Vector3(-0.27, -0.10, -0.06))
	q.rotation_degrees = Vector3(-22, 0, -12)
	_cyl(q, "Pad", 0.085, 0.06, 0.44, Vector3.ZERO, LEATHER)
	_cyl(q, "PadRim", 0.092, 0.092, 0.05, Vector3(0, 0.20, 0), LEATHER_D)
	for k in 5:
		_box(q, "Fletch", Vector3(0.032, 0.15, 0.032), Vector3(0.045 * cos(k * 1.3), 0.30, 0.045 * sin(k * 1.3)), A_IVORY if k % 2 == 0 else A_BLUE)
	_sash(root, 0.20)


## 磨亮的全身板甲、藍白短披風（重裝騎士）。騎馬與落馬同一套，所以裙甲與披風都短，不會插進馬背
static func armor_full_plate(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": A_PLATE_D, "arm_n": "MetalUpper", "fore": A_PLATE, "fore_n": "MetalBracer", "glove": A_PLATE_D, "thigh": A_PLATE_D, "shin": A_PLATE, "shin_n": "MetalGreave", "boot": A_PLATE_D, "w": 1.06})
	# 胸甲：中間起稜、收腰，下接三排裙甲
	_loft(spine, "MetalCuirass", [[0.50, 0.13, 0.12], [0.43, 0.215, 0.155], [0.27, 0.225, 0.20], [0.10, 0.18, 0.155], [-0.02, 0.195, 0.165]], A_PLATE)
	_box(spine, "MetalKeel", Vector3(0.035, 0.32, 0.04), Vector3(0, 0.25, 0.192), BLADE, Vector3(-6, 0, 0))
	_loft(spine, "MetalGilt", [[0.45, 0.212, 0.157], [0.41, 0.224, 0.170]], GOLD)
	_lames(hips, "MetalFauld", [0.10, 0.195, 0.168], [-0.17, 0.262, 0.23], 3, A_PLATE, A_PLATE_D)
	_loft(hips, "Skirt", [[0.0, 0.18, 0.155], [-0.27, 0.275, 0.243]], A_BLUE)
	_loft(hips, "SkirtHem", [[-0.25, 0.275, 0.243], [-0.30, 0.283, 0.25]], GOLD)
	_loft(hips, "Belt", [[0.12, 0.202, 0.172], [0.05, 0.207, 0.177]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.08, 0.08, 0.03), Vector3(0, 0.085, 0.182), GOLD)
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalPauldron", Vector3(0.29, 0.23, 0.31), Vector3(0.02 * side, 0.04, 0), A_PLATE)
		_loft(sh, "MetalTrim", [[0.0, 0.140, 0.148], [-0.045, 0.142, 0.150]], GOLD)
		_loft(sh, "MetalLame", [[-0.04, 0.122, 0.127], [-0.15, 0.108, 0.113]], A_PLATE_D)
		_ball(_j(root, "Elbow" + s), "MetalElbow", Vector3(0.19, 0.15, 0.19), Vector3(0, 0.02, 0), A_PLATE)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.21, 0.17, 0.21), Vector3(0, 0.01, 0.03), A_PLATE)
		_loft(_j(root, "Leg" + s), "MetalCuisse", [[-0.12, 0.115, 0.12], [-0.40, 0.096, 0.10]], A_PLATE)
	# 短披風：深藍、中間一道象牙白、下緣金邊；識別帶在披風外面
	var back := Vector2(1.9, TAU - 1.9)
	_loft(spine, "Cape", [[0.47, 0.22, 0.15], [0.24, 0.27, 0.24, -0.02], [-0.10, 0.32, 0.30, -0.06]], A_BLUE, back, 16)
	_loft(spine, "CapePale", [[0.45, 0.226, 0.158], [0.24, 0.276, 0.246, -0.02], [-0.09, 0.325, 0.305, -0.06]], A_IVORY, Vector2(PI - 0.62, PI + 0.62), 8)
	_loft(spine, "CapeEdge", [[-0.08, 0.325, 0.305, -0.06], [-0.14, 0.333, 0.313, -0.065]], GOLD, back, 16)
	_box(spine, "TeamSash", Vector3(0.14, 0.32, 0.03), Vector3(0, 0.12, -0.30), TEAM, Vector3(9, 0, 0))


## 後仰的尖嘴全罩盔（重裝步兵）
static func helm_beaked(root: Node3D) -> void:
	var head := _j(root, "Head")
	# 頭盔：後仰的尖頂、前面突出的尖嘴面罩
	_loft(head, "MetalSkull", [[0.44, 0.01, 0.01, -0.07], [0.36, 0.075, 0.085, -0.035], [0.24, 0.142, 0.15], [0.05, 0.145, 0.15], [-0.05, 0.12, 0.125]], STEEL)
	_loft(head, "MetalGorget", [[0.02, 0.135, 0.14], [-0.08, 0.17, 0.15]], STEEL_D)
	_cyl(head, "MetalSnout", 0.012, 0.115, 0.17, Vector3(0, 0.10, 0.185), STEEL, Vector3(98, 0, 0))
	_box(head, "Slit", Vector3(0.17, 0.035, 0.05), Vector3(0, 0.205, 0.135), DARK)
	_loft(head, "MetalBand", [[0.275, 0.137, 0.146], [0.235, 0.148, 0.156]], GOLD)
	for k in 6:
		var t := k / 5.0
		_ball(head, "TeamPlume", Vector3(0.10, 0.17 - 0.04 * t, 0.15), Vector3(0, 0.46 + 0.07 * sin(t * 2.6) - 0.34 * t * t, -0.07 - 0.24 * t), TEAM)


## 鎖甲頭巾＋寬沿鐵帽（弓箭手）
static func helm_kettle(root: Node3D) -> void:
	var head := _j(root, "Head")
	# 頭：鎖甲頭巾、寬沿鐵帽，帽身一圈陣營色布條
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "Mail", [[0.22, 0.135, 0.14], [0.06, 0.15, 0.15, -0.01], [-0.06, 0.16, 0.15]], MAIL, Vector2(0.75, TAU - 0.75))
	_loft(head, "MetalHat", [[0.40, 0.01, 0.01], [0.375, 0.08, 0.085], [0.29, 0.138, 0.145], [0.215, 0.15, 0.155]], STEEL)
	_loft(head, "MetalBrim", [[0.225, 0.15, 0.155], [0.175, 0.245, 0.25]], STEEL_D)
	_loft(head, "TeamBand", [[0.275, 0.150, 0.156], [0.215, 0.158, 0.163]], TEAM)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.09, 0.13, 0.03), Vector3(0.02 * k, 0.17 - 0.11 * k, -0.20 - 0.02 * k), TEAM, Vector3(12, 0, 6))


## 尖嘴全罩盔＋高大盔纓（重裝騎士）
static func helm_great_plume(root: Node3D) -> void:
	var head := _j(root, "Head")
	# 頭盔：尖頂、突出的尖嘴面罩、窺孔，高大的盔纓往後垂
	_loft(head, "MetalSkull", [[0.45, 0.01, 0.01, -0.05], [0.37, 0.085, 0.095, -0.025], [0.25, 0.148, 0.156], [0.05, 0.152, 0.158], [-0.05, 0.128, 0.133]], A_PLATE)
	_loft(head, "MetalGorget", [[0.03, 0.142, 0.147], [-0.05, 0.175, 0.16], [-0.10, 0.20, 0.17]], A_PLATE_D)
	_cyl(head, "MetalSnout", 0.02, 0.122, 0.15, Vector3(0, 0.09, 0.185), A_PLATE, Vector3(100, 0, 0))
	_box(head, "Slit", Vector3(0.19, 0.035, 0.05), Vector3(0, 0.205, 0.140), DARK)
	for y in [0.10, 0.05]:
		_box(head, "Breath", Vector3(0.10, 0.018, 0.03), Vector3(0, y, 0.225), DARK)
	_loft(head, "MetalBand", [[0.285, 0.140, 0.150], [0.240, 0.153, 0.162]], GOLD)
	for k in 7:
		var t := k / 6.0
		_ball(head, "TeamPlume", Vector3(0.13, 0.20 - 0.05 * t, 0.18), Vector3(0, 0.50 + 0.10 * sin(t * 2.6) - 0.42 * t * t, -0.05 - 0.30 * t), TEAM)


## 風箏盾：深藍底、象牙白十字、金星（重裝步兵）
static func shield_kite_cross(root: Node3D) -> void:
	# 風箏盾：深藍底、象牙白十字、上緣陣營色
	var mt := _j(root, "ShieldMount")
	var kite := [[-0.27, 0.32], [0.0, 0.37], [0.27, 0.32], [0.285, 0.10], [0.21, -0.20], [0.0, -0.56], [-0.21, -0.20], [-0.285, 0.10]]
	_slab(mt, "Back", _scaled(kite, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", kite, GOLD, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(kite, 0.86), A_BLUE, "shield", 0.045, 0.03)
	_box(mt, "Pale", Vector3(0.02, 0.10, 0.70), Vector3(0.075, 0, -0.08), A_IVORY)
	_box(mt, "Fess", Vector3(0.02, 0.42, 0.10), Vector3(0.072, 0, 0.02), A_IVORY)
	_box(mt, "Star", Vector3(0.02, 0.15, 0.15), Vector3(0.09, 0, 0.02), GOLD, Vector3(45, 0, 0))
	_box(mt, "TeamChief", Vector3(0.025, 0.46, 0.12), Vector3(0.078, 0, 0.25), TEAM)


## 騎士盾：藍白四分、金邊、中央金星（重裝騎士）
static func shield_quartered(root: Node3D) -> void:
	# 騎士盾：藍白四分、金邊、中央金星，上緣識別帶
	var mt := _j(root, "ShieldMount")
	var heater := [[-0.27, 0.32], [0.27, 0.32], [0.28, 0.06], [0.19, -0.24], [0.0, -0.48], [-0.19, -0.24], [-0.28, 0.06]]
	_slab(mt, "Back", _scaled(heater, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", heater, GOLD, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(heater, 0.86), A_BLUE, "shield", 0.045, 0.03)
	_box(mt, "Quarter", Vector3(0.02, 0.22, 0.22), Vector3(0.070, 0.115, 0.085), A_IVORY)
	_slab(mt, "Quarter", [[0.0, -0.03], [-0.225, -0.03], [-0.165, -0.20], [0.0, -0.40]], A_IVORY, "shield", 0.072, 0.006)
	_box(mt, "Star", Vector3(0.02, 0.15, 0.15), Vector3(0.088, 0, -0.03), GOLD, Vector3(45, 0, 0))
	_box(mt, "TeamChief", Vector3(0.025, 0.47, 0.11), Vector3(0.078, 0, 0.245), TEAM)


## 單手騎士劍
static func weapon_sword(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.16, Vector3(0, -0.02, 0), LEATHER)
	_box(w, "MetalGuard", Vector3(0.24, 0.035, 0.045), Vector3(0, 0.07, 0), GOLD)
	_ball(w, "MetalPommel", Vector3(0.07, 0.07, 0.05), Vector3(0, -0.12, 0), GOLD)
	_slab(w, "MetalBlade", [[-0.038, 0.08], [0.038, 0.08], [0.028, 0.80], [0.0, 0.92], [-0.028, 0.80]], BLADE, "blade", 0.0, 0.012)


## 騎槍：藍白螺旋彩繪、鐵護手盤（重裝騎士）。長度跟通用騎槍一樣
static func lance_painted(root: Node3D) -> void:
	# 騎槍：藍白螺旋彩繪、鐵護手盤、尖槍頭（長度跟通用騎槍一樣）
	var w := _j(root, "WeaponMount")
	for k in 12:
		var y := -0.50 + 0.175 * k
		var rr := lerpf(0.040, 0.026, k / 11.0)
		_cyl(w, "Lance__Haft", rr - 0.001, rr, 0.177, Vector3(0, y + 0.0875, 0), A_BLUE if k % 2 == 0 else A_IVORY)
	_cyl(w, "Lance__MetalVamplate", 0.035, 0.115, 0.13, Vector3(0, 0.16, 0), STEEL)
	_cyl(w, "Lance__MetalHead", 0.0, 0.042, 0.28, Vector3(0, 1.74, 0), BLADE)


## ---- 騎士線 1～3 階 ----

## 鎖甲＋藍布罩袍，沒有鐵甲片（貴族侍從）
static func armor_mail_surcoat(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": MAIL, "arm_n": "MailUpper", "fore": LEATHER, "glove": LEATHER_D, "thigh": Color(0.30, 0.26, 0.21), "shin": LEATHER_D, "boot": LEATHER_D, "w": 0.98})
	_loft(spine, "Mail", [[0.50, 0.12, 0.11], [0.43, 0.205, 0.145], [0.25, 0.20, 0.165], [0.0, 0.175, 0.15]], MAIL)
	_loft(spine, "Tabard", [[0.46, 0.155, 0.142], [0.25, 0.195, 0.175], [0.05, 0.180, 0.155], [-0.03, 0.182, 0.158]], A_BLUE)
	_loft(hips, "MailSkirt", [[0.05, 0.17, 0.145], [-0.24, 0.235, 0.205]], MAIL)
	_loft(hips, "Skirt", [[0.08, 0.188, 0.162], [-0.15, 0.24, 0.21], [-0.31, 0.28, 0.248]], A_BLUE, Vector2(0.30, TAU - 0.30), 18)
	_loft(hips, "SkirtHem", [[-0.29, 0.278, 0.246], [-0.335, 0.287, 0.254]], A_IVORY.darkened(0.15), Vector2(0.30, TAU - 0.30), 18)
	_loft(hips, "Belt", [[0.11, 0.194, 0.168], [0.04, 0.20, 0.173]], LEATHER)
	_box(hips, "MetalBuckle", Vector3(0.06, 0.06, 0.03), Vector3(0, 0.075, 0.176), STEEL_D)
	_sash(root, 0.20)


## 鎖甲＋胸甲、小圓肩甲、鐵護膝，藍布下襬（貴族騎兵）
static func armor_mail_breastplate(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": MAIL, "arm_n": "MailUpper", "fore": A_PLATE_D, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": MAIL, "shin": A_PLATE_D, "shin_n": "MetalGreave", "boot": LEATHER_D, "w": 1.0})
	_loft(spine, "Mail", [[0.50, 0.12, 0.11], [0.43, 0.205, 0.145], [0.0, 0.175, 0.15]], MAIL)
	_loft(spine, "MetalBreast", [[0.40, 0.175, 0.150], [0.26, 0.212, 0.190], [0.08, 0.182, 0.160], [0.02, 0.186, 0.163]], A_PLATE)
	for x in [-0.12, 0.12]:
		_box(spine, "Strap", Vector3(0.05, 0.16, 0.03), Vector3(x, 0.44, 0.120), LEATHER, Vector3(-34, 0, 0))
	_loft(hips, "MailSkirt", [[0.05, 0.18, 0.155], [-0.20, 0.25, 0.22]], MAIL)
	_loft(hips, "Skirt", [[-0.02, 0.185, 0.16], [-0.28, 0.272, 0.24]], A_BLUE)
	_loft(hips, "MailFringe", [[0.06, 0.20, 0.172], [-0.13, 0.245, 0.215]], MAIL)
	_loft(hips, "SkirtHem", [[-0.26, 0.270, 0.238], [-0.305, 0.279, 0.247]], A_IVORY.darkened(0.10))
	_loft(hips, "Belt", [[0.11, 0.200, 0.172], [0.04, 0.207, 0.178]], LEATHER)
	_box(hips, "MetalBuckle", Vector3(0.07, 0.07, 0.03), Vector3(0, 0.075, 0.182), GOLD)
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "MetalPauldron", Vector3(0.21, 0.16, 0.23), Vector3(0, 0.04, 0), A_PLATE)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.18, 0.15, 0.18), Vector3(0, 0.01, 0.03), A_PLATE)
	_sash(root, 0.21)


## 板甲＋藍白對半的短罩衣，沒有披風（騎士）
static func armor_plate_jupon(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": A_PLATE_D, "arm_n": "MetalUpper", "fore": A_PLATE, "fore_n": "MetalBracer", "glove": A_PLATE_D, "thigh": A_PLATE_D, "shin": A_PLATE, "shin_n": "MetalGreave", "boot": A_PLATE_D, "w": 1.03})
	_loft(spine, "MetalCuirass", [[0.50, 0.13, 0.12], [0.43, 0.212, 0.152], [0.25, 0.212, 0.180], [0.0, 0.185, 0.155]], A_PLATE)
	# 罩衣左藍右白，胸口金星
	for q in [[A_BLUE, Vector2(0.0, PI)], [A_IVORY, Vector2(-PI, 0.0)]]:
		_loft(spine, "Tabard", [[0.41, 0.195, 0.165], [0.25, 0.216, 0.192], [0.08, 0.188, 0.165], [-0.03, 0.194, 0.170]], q[0], q[1], 10)
		_loft(hips, "Skirt", [[0.08, 0.198, 0.172], [-0.12, 0.245, 0.215], [-0.28, 0.285, 0.252]], q[0], q[1], 10)
	_loft(hips, "SkirtHem", [[-0.26, 0.283, 0.250], [-0.31, 0.292, 0.258]], GOLD)
	_box(spine, "Star", Vector3(0.12, 0.12, 0.02), Vector3(0, 0.27, 0.192), GOLD, Vector3(-4, 0, 45))
	_loft(hips, "Belt", [[0.11, 0.206, 0.178], [0.04, 0.212, 0.183]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.08, 0.08, 0.03), Vector3(0, 0.075, 0.187), GOLD)
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalPauldron", Vector3(0.25, 0.20, 0.27), Vector3(0.01 * side, 0.03, 0), A_PLATE)
		_loft(sh, "MetalLame", [[-0.03, 0.112, 0.117], [-0.13, 0.102, 0.107]], A_PLATE_D)
		_ball(_j(root, "Elbow" + s), "MetalElbow", Vector3(0.17, 0.13, 0.17), Vector3(0, 0.02, 0), A_PLATE)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.19, 0.16, 0.19), Vector3(0, 0.01, 0.03), A_PLATE)
	_sash(root, 0.23)


## 鎖甲頭巾，額頭一圈陣營色布帶（貴族侍從）
static func helm_coif(root: Node3D) -> void:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "Mail", [[0.335, 0.02, 0.02, -0.01], [0.31, 0.09, 0.10, -0.01], [0.235, 0.137, 0.145], [0.18, 0.143, 0.150]], MAIL)
	_loft(head, "Mail", [[0.20, 0.143, 0.150], [0.04, 0.152, 0.155, -0.01], [-0.05, 0.20, 0.17], [-0.10, 0.23, 0.18]], MAIL, Vector2(0.62, TAU - 0.62))
	_loft(head, "TeamBand", [[0.255, 0.138, 0.146], [0.205, 0.150, 0.157]], TEAM)
	for k in 3:
		_box(head, "TeamTail", Vector3(0.09, 0.13, 0.03), Vector3(0.02 * k, 0.19 - 0.11 * k, -0.17 - 0.025 * k), TEAM, Vector3(12, 0, 6))


## 圓頂護鼻盔＋鎖甲垂簾，短盔纓（貴族騎兵）
static func helm_nasal(root: Node3D) -> void:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "Mail", [[0.18, 0.150, 0.155], [0.0, 0.165, 0.165], [-0.09, 0.225, 0.19]], MAIL, Vector2(0.58, TAU - 0.58))
	_loft(head, "MetalSkull", [[0.42, 0.01, 0.01], [0.375, 0.075, 0.08], [0.28, 0.143, 0.150], [0.18, 0.158, 0.165]], A_PLATE)
	_loft(head, "MetalBand", [[0.225, 0.160, 0.167], [0.170, 0.165, 0.172]], GOLD)
	_box(head, "MetalNasal", Vector3(0.045, 0.15, 0.035), Vector3(0, 0.125, 0.160), A_PLATE_D)
	for k in 4:
		_ball(head, "TeamPlume", Vector3(0.09, 0.13 - 0.01 * k, 0.11), Vector3(0, 0.455 - 0.018 * k * k, -0.01 - 0.065 * k), TEAM)


## 開面盔：露臉的尖頂盔、掀起的面罩、鐵頸甲，中等盔纓（騎士）
static func helm_open_bascinet(root: Node3D) -> void:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.23, 0.28, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "MetalSkull", [[0.44, 0.01, 0.01, -0.05], [0.37, 0.08, 0.09, -0.02], [0.27, 0.145, 0.152], [0.215, 0.152, 0.158]], A_PLATE)
	_loft(head, "MetalSides", [[0.225, 0.152, 0.158], [0.04, 0.155, 0.160], [-0.05, 0.135, 0.14]], A_PLATE, Vector2(0.60, TAU - 0.60))
	_loft(head, "MetalGorget", [[0.01, 0.140, 0.150], [-0.05, 0.172, 0.16], [-0.10, 0.20, 0.17]], A_PLATE_D)
	# 掀到額頭上的面罩
	_loft(head, "MetalVisor", [[0.36, 0.105, 0.125, 0.03], [0.29, 0.160, 0.185, 0.03], [0.235, 0.165, 0.180, 0.02]], A_PLATE_D, Vector2(-1.35, 1.35), 10)
	_loft(head, "MetalBand", [[0.245, 0.166, 0.184, 0.02], [0.215, 0.166, 0.184, 0.02]], GOLD, Vector2(-1.35, 1.35), 10)
	for k in 5:
		var t := k / 4.0
		_ball(head, "TeamPlume", Vector3(0.11, 0.17 - 0.04 * t, 0.15), Vector3(0, 0.48 + 0.07 * sin(t * 2.6) - 0.32 * t * t, -0.06 - 0.24 * t), TEAM)


## 小騎士盾：素藍底、木邊、一條象牙白橫帶（貴族侍從）
static func shield_heater_plain(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.23, 0.28], [0.23, 0.28], [0.24, 0.05], [0.16, -0.20], [0.0, -0.40], [-0.16, -0.20], [-0.24, 0.05]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", o, LEATHER_D, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(o, 0.86), A_BLUE, "shield", 0.045, 0.03)
	_box(mt, "Fess", Vector3(0.02, 0.38, 0.09), Vector3(0.072, 0, 0.02), A_IVORY)
	_box(mt, "TeamChief", Vector3(0.025, 0.39, 0.10), Vector3(0.078, 0, 0.20), TEAM)


## 騎士盾：深藍底、象牙白直帶、鐵邊（貴族騎兵）
static func shield_heater_pale(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.26, 0.32], [0.26, 0.32], [0.27, 0.06], [0.185, -0.24], [0.0, -0.48], [-0.185, -0.24], [-0.27, 0.06]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, A_PLATE, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(o, 0.86), A_BLUE, "shield", 0.045, 0.03)
	_box(mt, "Pale", Vector3(0.02, 0.13, 0.58), Vector3(0.074, 0, -0.08), A_IVORY)
	_box(mt, "TeamChief", Vector3(0.025, 0.45, 0.11), Vector3(0.078, 0, 0.235), TEAM)


## 騎士盾：象牙白底、深藍斜帶、金邊（騎士）
static func shield_heater_bend(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.27, 0.32], [0.27, 0.32], [0.28, 0.06], [0.19, -0.24], [0.0, -0.48], [-0.19, -0.24], [-0.28, 0.06]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, GOLD, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(o, 0.86), A_IVORY, "shield", 0.045, 0.03)
	_box(mt, "Bend", Vector3(0.02, 0.15, 0.50), Vector3(0.074, 0, -0.03), A_BLUE, Vector3(42, 0, 0))
	_box(mt, "TeamChief", Vector3(0.025, 0.47, 0.11), Vector3(0.078, 0, 0.245), TEAM)


static func _lance(root: Node3D, shaft: Color, head_c: Color) -> Node3D:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Lance__Haft", 0.024, 0.032, 2.1, Vector3(0, 0.55, 0), shaft)
	_cyl(w, "Lance__MetalHead", 0.0, 0.040, 0.26, Vector3(0, 1.73, 0), head_c)
	return w


## 素木騎槍（貴族侍從）
static func lance_plain(root: Node3D) -> void:
	_lance(root, WOOD, STEEL_D)


## 木騎槍＋藍白燕尾小槍旗（貴族騎兵）
static func lance_pennon(root: Node3D) -> void:
	var w := _lance(root, WOOD, BLADE)
	_box(w, "Lance__PennonCloth", Vector3(0.24, 0.10, 0.014), Vector3(0.14, 1.50, 0), A_BLUE)
	_box(w, "Lance__PennonCloth", Vector3(0.18, 0.08, 0.014), Vector3(0.11, 1.41, 0), A_IVORY)


## 深藍桿、金箍、鐵護手盤（騎士）
static func lance_blue(root: Node3D) -> void:
	var w := _lance(root, A_BLUE, BLADE)
	_cyl(w, "Lance__MetalVamplate", 0.035, 0.105, 0.11, Vector3(0, 0.16, 0), A_PLATE)
	for y in [0.55, 1.05, 1.55]:
		_cyl(w, "Lance__MetalRing", 0.036, 0.036, 0.06, Vector3(0, y, 0), GOLD)


## ---- 步兵線、弓兵線 1～2 階 ----

const LINEN := Color(0.50, 0.44, 0.33)       # 沒染色的粗布
const LINEN_D := Color(0.33, 0.28, 0.21)


## 粗布短衣，沒有盔甲，只有深藍的領口與下襬滾邊（民兵）
static func armor_linen_tunic(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": LINEN, "fore": LINEN_D, "glove": SKIN, "thigh": LINEN_D, "shin": Color(0.36, 0.31, 0.24), "boot": LEATHER_D, "w": 0.94})
	_loft(spine, "Tunic", [[0.48, 0.12, 0.11], [0.41, 0.19, 0.14], [0.25, 0.190, 0.160], [0.0, 0.170, 0.146]], LINEN)
	_loft(hips, "Skirt", [[0.08, 0.176, 0.152], [-0.12, 0.215, 0.188], [-0.26, 0.245, 0.215]], LINEN)
	_loft(hips, "SkirtHem", [[-0.23, 0.243, 0.213], [-0.29, 0.254, 0.224]], A_BLUE)
	_loft(spine, "Scarf", [[0.53, 0.13, 0.125], [0.47, 0.165, 0.145], [0.43, 0.19, 0.155]], A_BLUE)
	_loft(hips, "Belt", [[0.10, 0.182, 0.158], [0.05, 0.186, 0.162]], LEATHER_D)
	_box(hips, "Pad", Vector3(0.10, 0.12, 0.08), Vector3(0.19, -0.02, 0.07), LEATHER)
	for s in ["L", "R"]:
		for y in [-0.08, -0.20]:
			_loft(_j(root, "Knee" + s), "Wrap", [[y, 0.092, 0.100], [y - 0.04, 0.090, 0.097]], LINEN)
	_sash(root, 0.18)


## 象牙白厚棉甲、直向車縫、藍色下襬（長槍兵）
static func armor_gambeson(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var c := A_IVORY.darkened(0.34)
	_limbs(root, {"arm": c, "fore": LEATHER, "glove": LEATHER_D, "thigh": Color(0.30, 0.26, 0.21), "shin": LEATHER, "boot": LEATHER_D, "w": 1.02})
	_loft(spine, "Tunic", [[0.50, 0.14, 0.13], [0.42, 0.21, 0.155], [0.25, 0.212, 0.178], [0.0, 0.188, 0.160]], c)
	_loft(hips, "Skirt", [[0.08, 0.192, 0.165], [-0.12, 0.235, 0.205], [-0.28, 0.27, 0.238]], c)
	_loft(hips, "SkirtHem", [[-0.24, 0.265, 0.233], [-0.34, 0.284, 0.250]], A_BLUE)
	for x in [-0.13, -0.045, 0.045, 0.13]:
		_box(spine, "Seam", Vector3(0.018, 0.36, 0.02), Vector3(x, 0.20, 0.172 - 1.6 * x * x), c.darkened(0.42), Vector3(-3, 0, 0))
	_loft(hips, "Belt", [[0.11, 0.198, 0.171], [0.04, 0.204, 0.176]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.06, 0.06, 0.03), Vector3(0, 0.075, 0.180), STEEL_D)
	_loft(spine, "Scarf", [[0.57, 0.12, 0.115], [0.50, 0.175, 0.15], [0.45, 0.205, 0.165]], A_BLUE)
	_sash(root, 0.205)


## 深藍布面甲（裡面一排排鐵片，外面看得到鉚釘）、鎖甲袖（弩兵）
static func armor_brigandine(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": MAIL, "arm_n": "MailUpper", "fore": LEATHER, "glove": LEATHER_D, "thigh": Color(0.30, 0.26, 0.21), "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.0})
	_loft(spine, "Coat", [[0.49, 0.13, 0.12], [0.42, 0.208, 0.152], [0.25, 0.212, 0.180], [0.0, 0.188, 0.160]], A_BLUE)
	_loft(hips, "Skirt", [[0.08, 0.192, 0.165], [-0.20, 0.250, 0.220]], A_BLUE)
	for y in [0.36, 0.26, 0.16]:
		for x in [-0.14, -0.05, 0.05, 0.14]:
			_box(spine, "MetalRivet", Vector3(0.028, 0.028, 0.02), Vector3(x, y, 0.186 - 1.9 * x * x), GOLD)
	_loft(hips, "MailSkirt", [[-0.10, 0.215, 0.188], [-0.30, 0.262, 0.232]], MAIL)
	_loft(hips, "Belt", [[0.11, 0.198, 0.171], [0.04, 0.204, 0.176]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.06, 0.06, 0.03), Vector3(0, 0.075, 0.180), STEEL)
	_sash(root, 0.205)


## 布兜帽，額頭一圈陣營色布帶（民兵步兵）
static func helm_hood(root: Node3D) -> void:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "Cape", [[0.36, 0.01, 0.01, -0.06], [0.30, 0.10, 0.12, -0.03], [0.20, 0.150, 0.158, -0.02], [0.02, 0.150, 0.155, -0.02], [-0.07, 0.20, 0.17]], Color(0.36, 0.25, 0.17), Vector2(0.62, TAU - 0.62))
	_loft(head, "Hair", [[0.27, 0.10, 0.10], [0.20, 0.132, 0.134]], LEATHER_D, Vector2(-0.9, 0.9))
	_loft(head, "TeamBand", [[0.245, 0.143, 0.155, -0.015], [0.195, 0.155, 0.165, -0.015]], TEAM)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.09, 0.13, 0.03), Vector3(0.02 * k, 0.16 - 0.11 * k, -0.20 - 0.02 * k), TEAM, Vector3(12, 0, 6))


## 寬邊草帽，帽圈是陣營色（民兵弓箭手）
static func helm_straw_hat(root: Node3D) -> void:
	var head := _j(root, "Head")
	var straw := Color(0.60, 0.47, 0.24)
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "Hair", [[0.24, 0.138, 0.142], [0.08, 0.146, 0.146, -0.01], [0.02, 0.13, 0.125, -0.02]], LEATHER_D, Vector2(0.85, TAU - 0.85))
	_loft(head, "Hat", [[0.38, 0.03, 0.03], [0.36, 0.10, 0.105], [0.25, 0.142, 0.148]], straw)
	_loft(head, "Hat", [[0.250, 0.142, 0.148], [0.215, 0.255, 0.262]], straw.darkened(0.12))
	_loft(head, "TeamBand", [[0.295, 0.138, 0.143], [0.240, 0.152, 0.158]], TEAM)


## 鎖甲頭巾＋光滑的圓頂鐵盔，盔身一圈陣營色布帶（長槍兵、弩兵）
static func helm_skullcap(root: Node3D) -> void:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "Mail", [[0.20, 0.146, 0.152], [0.04, 0.153, 0.157, -0.01], [-0.06, 0.205, 0.175]], MAIL, Vector2(0.65, TAU - 0.65))
	_loft(head, "MetalSkull", [[0.385, 0.02, 0.02], [0.355, 0.085, 0.09], [0.28, 0.142, 0.149], [0.19, 0.157, 0.164]], A_PLATE)
	_loft(head, "TeamBand", [[0.250, 0.152, 0.159], [0.200, 0.162, 0.169]], TEAM)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.09, 0.13, 0.03), Vector3(0.02 * k, 0.17 - 0.11 * k, -0.19 - 0.02 * k), TEAM, Vector3(12, 0, 6))


## 小圓木盾：藍白對半、鐵盾臍（民兵步兵）
static func shield_round_small(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.26, 0.26)
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", o, LEATHER_D, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(o, 0.86), LINEN, "shield", 0.045, 0.03)
	_box(mt, "Pale", Vector3(0.02, 0.14, 0.42), Vector3(0.070, 0, 0), A_BLUE)
	_box(mt, "TeamBand", Vector3(0.025, 0.32, 0.09), Vector3(0.078, 0, 0.12), TEAM)
	_slab(mt, "MetalBoss", _oval(0.07, 0.07), STEEL_D, "shield", 0.085, 0.05)


## 長風箏盾：深藍底、象牙白人字紋、鐵邊（劍盾兵）
static func shield_kite_chevron(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.25, 0.32], [0.0, 0.37], [0.25, 0.32], [0.27, 0.10], [0.20, -0.20], [0.0, -0.55], [-0.20, -0.20], [-0.27, 0.10]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, STEEL_D, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(o, 0.86), A_BLUE, "shield", 0.045, 0.03)
	for s in [1.0, -1.0]:
		_box(mt, "Chevron", Vector3(0.02, 0.27, 0.09), Vector3(0.074, 0.085 * s, -0.06), A_IVORY, Vector3(-42 * s, 0, 0))
	_box(mt, "TeamChief", Vector3(0.025, 0.44, 0.11), Vector3(0.078, 0, 0.235), TEAM)


## 右腰箭袋（民兵弓箭手）
static func quiver_hip(root: Node3D) -> void:
	_quiver(root, LEATHER_D, 0.44, LINEN)


## 右腰短弩箭袋（弩兵）
static func quiver_bolts(root: Node3D) -> void:
	_quiver(root, LEATHER, 0.30, A_BLUE)


static func _quiver(root: Node3D, c: Color, h: float, fletch: Color) -> void:
	var q := ProceduralRigs._joint(_j(root, "Hips"), "QuiverA", Vector3(-0.27, -0.10, -0.06))
	q.rotation_degrees = Vector3(-22, 0, -12)
	_cyl(q, "Pad", 0.085, 0.06, h, Vector3.ZERO, c)
	_cyl(q, "PadRim", 0.092, 0.092, 0.05, Vector3(0, h * 0.45, 0), LEATHER_D)
	for k in 5:
		_box(q, "Fletch", Vector3(0.032, 0.15, 0.032), Vector3(0.045 * cos(k * 1.3), h * 0.5 + 0.08, 0.045 * sin(k * 1.3)), fletch)


## 皮背心套在深藍長袖衣外面、短披肩、高筒馬靴（輕騎兵）
static func armor_leather_jerkin(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": A_BLUE, "fore": LEATHER, "glove": LEATHER_D, "thigh": LINEN_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 0.97})
	_loft(spine, "Pad", [[0.47, 0.13, 0.12], [0.41, 0.195, 0.145], [0.25, 0.200, 0.170], [0.0, 0.178, 0.152]], LEATHER)
	_box(spine, "Seam", Vector3(0.03, 0.36, 0.02), Vector3(0, 0.20, 0.166), LEATHER_D, Vector3(-3, 0, 0))
	for y in [0.32, 0.22, 0.12]:
		_box(spine, "MetalRivet", Vector3(0.10, 0.022, 0.02), Vector3(0, y, 0.176), STEEL_D)
	_loft(hips, "Skirt", [[0.06, 0.172, 0.148], [-0.24, 0.245, 0.215]], A_BLUE)
	_loft(hips, "SkirtHem", [[-0.21, 0.240, 0.210], [-0.265, 0.252, 0.222]], A_IVORY.darkened(0.15))
	_loft(hips, "Pad", [[0.08, 0.186, 0.160], [-0.12, 0.225, 0.196]], LEATHER)
	_loft(hips, "Belt", [[0.11, 0.192, 0.166], [0.04, 0.198, 0.171]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.06, 0.06, 0.03), Vector3(0, 0.075, 0.174), STEEL_D)
	_loft(spine, "Scarf", [[0.56, 0.12, 0.115], [0.49, 0.18, 0.15], [0.41, 0.235, 0.185]], A_BLUE)
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootTop", [[0.05, 0.100, 0.107], [-0.03, 0.105, 0.112]], LEATHER)
	_sash(root, 0.20)


## 四片縫的皮帽，帽緣翻邊、兩側護耳，帽圈是陣營色（民兵騎手）
static func helm_leather_cap(root: Node3D) -> void:
	var head := _j(root, "Head")
	var hide := Color(0.33, 0.20, 0.11)
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "Hair", [[0.22, 0.138, 0.142], [0.09, 0.142, 0.142, -0.01], [0.04, 0.12, 0.12, -0.02]], LEATHER_D, Vector2(1.3, TAU - 1.3))
	_loft(head, "Hat", [[0.365, 0.03, 0.03], [0.345, 0.095, 0.10], [0.27, 0.142, 0.148], [0.21, 0.150, 0.156]], hide)
	_box(head, "HatSeam", Vector3(0.022, 0.03, 0.22), Vector3(0, 0.352, 0), hide.darkened(0.4))
	_loft(head, "TeamBand", [[0.235, 0.155, 0.162], [0.195, 0.160, 0.167]], TEAM)
	for s in [-1.0, 1.0]:
		_box(head, "HatEar", Vector3(0.03, 0.15, 0.10), Vector3(0.140 * s, 0.13, 0.0), hide.darkened(0.15), Vector3(0, 0, 6 * s))
