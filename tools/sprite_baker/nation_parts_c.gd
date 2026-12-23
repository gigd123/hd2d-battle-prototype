class_name NationPartsC
extends NationRigs
## C 雪國的裝備零件（格式同 nation_parts_a.gd）：一個函式 = 一件裝備，SETS = 每個兵種穿哪幾件。
## 布料以沒染色的灰白羊毛為主，冰藍只點綴，才不會像 A 國；每一階都有毛皮，越高階毛越多、鐵甲越多。

const SETS := {
	# 步兵線
	"c_militia": ["armor_wool_coat", "helm_fur_hat", "shield_plank", "weapon_spear_leaf"],
	"c_infantry": ["armor_mail_mantle", "helm_fur_brim", "shield_halved", "weapon_short_sword", "weapon_spear_leaf"],
	"c_heavy_inf": ["armor_scale_fur", "helm_aventail", "shield_gable", "weapon_spear_silver"],
	"c_elite_guard": ["armor_guard_cape", "helm_cone_fur", "shield_snowflake", "weapon_silver_sword"],
	"c_bear": ["armor_bear_pelt", "helm_bear_head", "shield_claw"],
}

const WOOL := Color(0.47, 0.46, 0.44)        # 沒染色的灰白羊毛
const WOOL_D := Color(0.31, 0.31, 0.32)
const HARE := Color(0.40, 0.35, 0.30)        # 低階的灰褐毛皮
const HARE_D := Color(0.27, 0.235, 0.21)
const BEAR := Color(0.58, 0.58, 0.55)        # 白熊皮，偏黃一點
const BEAR_D := Color(0.41, 0.41, 0.40)
const C_IRON := Color(0.27, 0.30, 0.36)      # 中階鐵甲：比冷銀暗一截，跟精銳衛士分開
const C_IRON_D := Color(0.17, 0.19, 0.24)


static func _face(root: Node3D, beard := Color(0, 0, 0, 0)) -> Node3D:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	if beard.a > 0.0:
		_ball(head, "Beard", Vector3(0.17, 0.12, 0.09), Vector3(0, 0.01, 0.10), beard)
	return head


## 一圈毛球：毛領、毛邊的輪廓才會凹凸
static func _fur_ring(p: Node3D, n: int, r: Vector2, y: float, size: float, c1: Color, c2: Color) -> void:
	for k in n:
		var a := TAU * k / n
		_ball(p, "Fur", Vector3(size, size * 0.92, size * 0.95), Vector3(sin(a) * r.x, y, cos(a) * r.y), c1 if k % 2 == 0 else c2)


# ---------------------------------------------------------------------------
# 步兵線
# ---------------------------------------------------------------------------
## 羊毛厚外套：毛領、毛邊下襬、綁腿（民兵步兵）
static func armor_wool_coat(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": WOOL, "fore": WOOL_D, "fore_n": "Wrap", "glove": LEATHER, "thigh": WOOL_D, "shin": LEATHER, "shin_n": "Wrap", "boot": LEATHER_D, "w": 1.0})
	_loft(spine, "Coat", [[0.48, 0.12, 0.11], [0.40, 0.20, 0.15], [0.22, 0.205, 0.172], [0.0, 0.185, 0.16]], WOOL)
	_box(spine, "Strap", Vector3(0.05, 0.40, 0.02), Vector3(0, 0.22, 0.172), HARE_D, Vector3(-4, 0, 0))
	_loft(hips, "Coat", [[0.08, 0.185, 0.16], [-0.34, 0.255, 0.225]], WOOL)
	_loft(hips, "CoatFur", [[-0.30, 0.255, 0.225], [-0.35, 0.28, 0.25], [-0.41, 0.255, 0.225]], HARE)
	_loft(hips, "Belt", [[0.12, 0.195, 0.168], [0.04, 0.20, 0.174]], LEATHER)
	_fur_ring(spine, 9, Vector2(0.17, 0.125), 0.485, 0.13, HARE, HARE_D)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.17, 0.07, 0.07], [-0.20, 0.088, 0.088], [-0.25, 0.07, 0.07]], HARE)
	_sash(root, 0.20)


## 鎖子甲外披一圈毛皮短披肩，底下露灰外套與冰藍腰布（雪國步兵）
static func armor_mail_mantle(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": WOOL_D, "fore": LEATHER, "glove": LEATHER_D, "thigh": C_GREY, "shin": LEATHER_D, "shin_n": "Wrap", "boot": LEATHER_D, "w": 1.02})
	_loft(spine, "Mail", [[0.48, 0.12, 0.11], [0.40, 0.205, 0.15], [0.22, 0.212, 0.175], [0.0, 0.195, 0.168]], MAIL)
	_loft(hips, "Coat", [[0.05, 0.18, 0.155], [-0.42, 0.265, 0.235]], WOOL)
	_loft(hips, "CoatFur", [[-0.38, 0.262, 0.232], [-0.43, 0.285, 0.255], [-0.48, 0.262, 0.232]], HARE)
	_loft(hips, "Mail", [[0.03, 0.20, 0.174], [-0.22, 0.24, 0.21]], MAIL)
	_box(hips, "Tabard", Vector3(0.15, 0.34, 0.02), Vector3(0, -0.12, 0.222), C_ICE_D, Vector3(-11, 0, 0))
	_loft(hips, "Belt", [[0.12, 0.208, 0.18], [0.04, 0.214, 0.186]], LEATHER)
	# 短披肩：蓋住肩膀
	_loft(spine, "FurBase", [[0.53, 0.12, 0.11], [0.46, 0.24, 0.18], [0.36, 0.275, 0.205]], HARE_D)
	_fur_ring(spine, 11, Vector2(0.235, 0.17), 0.40, 0.155, HARE, HARE_D)
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "Fur", Vector3(0.22, 0.17, 0.23), Vector3(0, 0.03, 0), HARE)
		_loft(_j(root, "Knee" + s), "BootFur", [[-0.04, 0.09, 0.10], [-0.09, 0.115, 0.125], [-0.15, 0.10, 0.11]], HARE)
	_sash(root, 0.215)


## 銀灰札甲長甲裙、兩肩白毛護肩、毛邊靴（雪國重步兵）
static func armor_scale_fur(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": C_IRON, "arm_n": "MailUpper", "fore": C_IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": C_GREY, "shin": C_GREY, "boot": LEATHER_D, "w": 1.06})
	_lames(spine, "MetalScale", [0.45, 0.19, 0.145], [0.0, 0.215, 0.178], 6, C_IRON, C_IRON_D)
	_loft(hips, "Coat", [[0.04, 0.185, 0.16], [-0.50, 0.275, 0.245]], C_GREY)
	_loft(hips, "CoatFur", [[-0.46, 0.272, 0.242], [-0.51, 0.292, 0.262], [-0.56, 0.27, 0.24]], C_FUR_D)
	for arc in [Vector2(0.24, PI - 0.2), Vector2(PI + 0.2, TAU - 0.24)]:
		_lames(hips, "MetalSkirt", [0.03, 0.21, 0.185], [-0.36, 0.282, 0.252], 5, C_IRON_D, C_IRON, arc)
	_loft(hips, "Belt", [[0.13, 0.222, 0.188], [0.03, 0.228, 0.194]], LEATHER)
	_box(hips, "MetalBuckle", Vector3(0.10, 0.08, 0.03), Vector3(0, 0.08, 0.198), C_SILVER)
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		for q in [[0.02, 0.05, 0.27], [0.03, -0.06, 0.23]]:
			_ball(sh, "Fur", Vector3(q[2], q[2] * 0.72, q[2] * 1.08), Vector3(q[0] if s == "L" else -q[0], q[1], 0), C_FUR_D if q[1] > 0 else WOOL_D)
		_loft(_j(root, "Knee" + s), "BootFur", [[-0.02, 0.09, 0.10], [-0.07, 0.12, 0.13], [-0.14, 0.10, 0.11]], C_FUR_D)
	# 冰藍圍巾
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.11, 0.11], [0.02, 0.175, 0.15], [-0.05, 0.19, 0.16]], C_ICE_D)
	_sash(root, 0.23)


## 札甲、冰藍長外套、整圈白毛領、長披風（雪國精銳衛士）
static func armor_guard_cape(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": MAIL, "fore": C_GREY, "glove": C_GREY, "thigh": C_GREY, "shin": C_GREY, "boot": LEATHER_D, "w": 1.04})
	_lames(spine, "MetalScale", [0.42, 0.19, 0.145], [0.0, 0.20, 0.165], 5, C_SILVER, STEEL_D)
	_loft(hips, "Coat", [[0.05, 0.185, 0.16], [-0.44, 0.265, 0.235]], C_ICE)
	_loft(hips, "CoatFur", [[-0.40, 0.275, 0.245], [-0.44, 0.30, 0.27], [-0.51, 0.27, 0.24]], C_FUR)
	_lames(hips, "MetalSkirt", [0.03, 0.20, 0.175], [-0.24, 0.245, 0.215], 3, STEEL_D, C_SILVER)
	_loft(hips, "Belt", [[0.11, 0.21, 0.178], [0.03, 0.215, 0.182]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.09, 0.08, 0.03), Vector3(0, 0.07, 0.185), C_SILVER)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.14, 0.08, 0.08], [-0.18, 0.10, 0.10], [-0.24, 0.08, 0.08]], C_FUR)
		_loft(_j(root, "Knee" + s), "BootFur", [[-0.02, 0.09, 0.10], [-0.07, 0.125, 0.135], [-0.14, 0.10, 0.11]], C_FUR)
	# 披風：從肩膀到腳踝，只蓋背後與側後
	var back := Vector2(1.85, TAU - 1.85)
	_loft(spine, "Cape", [[0.44, 0.24, 0.17], [0.20, 0.30, 0.25, -0.03], [-0.30, 0.34, 0.32, -0.07], [-0.74, 0.40, 0.38, -0.12]], C_ICE, back, 16)
	_loft(spine, "CapeHem", [[-0.70, 0.402, 0.382, -0.12], [-0.80, 0.415, 0.395, -0.13]], C_FUR, back, 16)
	# 毛領：整圈，內外兩層毛球讓輪廓凹凸
	_loft(spine, "FurBase", [[0.56, 0.13, 0.12], [0.50, 0.25, 0.20], [0.40, 0.31, 0.24], [0.33, 0.27, 0.20]], C_FUR_D)
	for k in 12:
		var a := TAU * k / 12.0
		_ball(spine, "Fur", Vector3(0.18, 0.17, 0.17), Vector3(sin(a) * 0.27, 0.455, cos(a) * 0.20), C_FUR)
	# 陣營色腰帶在披風外面，背後才看得到
	_box(spine, "TeamSash", Vector3(0.13, 0.40, 0.03), Vector3(0.0, -0.06, -0.345), TEAM, Vector3(7, 0, 0))


## 錐形盔襯毛帽、毛護耳（雪國精銳衛士）
static func helm_cone_fur(root: Node3D) -> void:
	var head := _j(root, "Head")
	# 頭：毛帽襯在錐形盔底下
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_ball(head, "Beard", Vector3(0.17, 0.12, 0.09), Vector3(0, 0.01, 0.10), C_GREY)
	_loft(head, "CapFur", [[0.24, 0.16, 0.165], [0.19, 0.185, 0.19], [0.14, 0.165, 0.17]], C_FUR)
	_loft(head, "Lappet", [[0.18, 0.152, 0.155], [0.0, 0.165, 0.165], [-0.06, 0.16, 0.15]], C_FUR_D, Vector2(0.75, TAU - 0.75))
	_loft(head, "MetalCone", [[0.49, 0.008, 0.008], [0.40, 0.065, 0.068], [0.31, 0.125, 0.13], [0.23, 0.152, 0.157]], C_SILVER)
	_box(head, "MetalRidge", Vector3(0.035, 0.18, 0.035), Vector3(0, 0.31, 0.125), STEEL_D, Vector3(-30, 0, 0))
	# 盔頂後面垂下的識別布條
	for k in 4:
		_ball(head, "TeamStreamer", Vector3(0.10, 0.14, 0.08), Vector3(0, 0.45 - 0.09 * k, -0.06 - 0.05 * k), TEAM)


## 長橢圓盾：冷銀邊、冰藍底、白雪花（雪國精銳衛士）
static func shield_snowflake(root: Node3D) -> void:
	# 長橢圓盾：灰白木板、冷銀邊、冰藍雪花
	var mt := _j(root, "ShieldMount")
	var oval := _oval(0.27, 0.52, -0.06)
	_slab(mt, "Back", _scaled(oval, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", oval, C_SILVER, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(oval, 0.88), C_ICE_D, "shield", 0.045, 0.05)
	for r in [0.0, 60.0, -60.0]:
		_box(mt, "Flake", Vector3(0.02, 0.055, 0.42), Vector3(0.095, 0, -0.10), C_FUR, Vector3(r, 0, 0))
	_slab(mt, "MetalBoss", _oval(0.07, 0.07, -0.10), C_SILVER, "shield", 0.11, 0.04)
	_box(mt, "TeamBand", Vector3(0.025, 0.34, 0.13), Vector3(0.085, 0, 0.23), TEAM)


## 冷銀長劍（雪國精銳衛士）
static func weapon_silver_sword(root: Node3D) -> void:
	# 冷銀長劍：寬劍身、短護手
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.16, Vector3(0, -0.02, 0), C_ICE_D)
	_box(w, "MetalGuard", Vector3(0.17, 0.045, 0.05), Vector3(0, 0.075, 0), C_SILVER)
	_ball(w, "MetalPommel", Vector3(0.09, 0.06, 0.05), Vector3(0, -0.12, 0), C_SILVER)
	_slab(w, "MetalBlade", [[-0.045, 0.09], [0.045, 0.09], [0.038, 0.78], [0.0, 0.90], [-0.038, 0.78]], BLADE, "blade", 0.0, 0.012)


## 整張白熊皮披在鎖子甲外：熊皮蓋住兩肩和背後，胸前交叉兩隻熊掌（雪熊戰士）
static func armor_bear_pelt(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SKIN, "fore": LEATHER_D, "glove": SKIN, "thigh": LEATHER_D, "shin": LEATHER, "shin_n": "Wrap", "boot": LEATHER_D, "w": 1.16})
	_loft(spine, "Mail", [[0.48, 0.12, 0.11], [0.41, 0.23, 0.155], [0.22, 0.24, 0.185], [0.0, 0.215, 0.18]], MAIL)
	_loft(hips, "Mail", [[0.03, 0.215, 0.185], [-0.30, 0.275, 0.245]], MAIL)
	_loft(hips, "Tunic", [[0.0, 0.18, 0.155], [-0.40, 0.27, 0.24]], C_ICE_D)
	_loft(hips, "Belt", [[0.13, 0.228, 0.195], [0.02, 0.235, 0.20]], LEATHER)
	_ball(hips, "MetalBuckle", Vector3(0.12, 0.12, 0.05), Vector3(0, 0.075, 0.20), C_SILVER)
	# 熊皮：背後一整片到膝，下緣一圈毛球
	var back := Vector2(1.75, TAU - 1.75)
	_loft(spine, "Pelt", [[0.48, 0.25, 0.18], [0.24, 0.30, 0.25, -0.03], [-0.10, 0.31, 0.29, -0.06], [-0.46, 0.33, 0.31, -0.09]], BEAR, back, 16)
	for k in 7:
		var a := lerpf(2.0, TAU - 2.0, k / 6.0)
		_ball(spine, "Pelt", Vector3(0.15, 0.20, 0.13), Vector3(sin(a) * 0.32, -0.47 - 0.03 * (k % 2), cos(a) * 0.30 - 0.09), BEAR_D if k % 2 == 0 else BEAR)
	for q in [[0.25, 0.46, 0.02, 0.27], [0.18, 0.46, 0.12, 0.20], [0.22, 0.44, -0.12, 0.25], [0.06, 0.45, -0.19, 0.24]]:
		for m in [1.0, -1.0]:
			_ball(spine, "Pelt", Vector3(q[3], q[3] * 0.85, q[3]), Vector3(q[0] * m, q[1], q[2]), BEAR if q[2] > 0.0 else BEAR_D)
	# 兩隻熊掌垂在胸前，黑爪
	for m in [1.0, -1.0]:
		_ball(spine, "Pelt", Vector3(0.13, 0.26, 0.09), Vector3(0.12 * m, 0.31, 0.175), BEAR, Vector3(0, 0, 14 * m))
		_ball(spine, "Pelt", Vector3(0.14, 0.12, 0.09), Vector3(0.085 * m, 0.19, 0.195), BEAR_D)
		for c in 3:
			_box(spine, "Claw", Vector3(0.022, 0.06, 0.03), Vector3(0.085 * m + (c - 1) * 0.038, 0.12, 0.215), DARK)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.06, 0.08, 0.08], [-0.12, 0.112, 0.112], [-0.22, 0.082, 0.082]], BEAR_D)
		_loft(_j(root, "Knee" + s), "BootFur", [[0.0, 0.10, 0.11], [-0.07, 0.135, 0.145], [-0.17, 0.11, 0.12]], BEAR_D)
	_sash(root, 0.33)


## 灰褐毛帽：圓頂、兩側垂毛護耳（民兵步兵）
static func helm_fur_hat(root: Node3D) -> void:
	var head := _face(root, LEATHER)
	_loft(head, "Pad", [[0.42, 0.03, 0.03], [0.39, 0.10, 0.105], [0.30, 0.148, 0.153], [0.22, 0.15, 0.155]], WOOL_D)
	_loft(head, "CapFur", [[0.30, 0.150, 0.155], [0.255, 0.185, 0.19], [0.20, 0.165, 0.17]], HARE)
	_loft(head, "Lappet", [[0.21, 0.155, 0.16], [0.05, 0.172, 0.165], [-0.02, 0.15, 0.14]], HARE_D, Vector2(1.05, TAU - 1.05))
	_loft(head, "TeamBand", [[0.345, 0.128, 0.133], [0.305, 0.150, 0.155]], TEAM)


## 鐵圓盔、一圈厚毛邊、鐵護鼻（雪國步兵）
static func helm_fur_brim(root: Node3D) -> void:
	var head := _face(root, C_GREY)
	_loft(head, "MetalDome", [[0.42, 0.02, 0.02], [0.385, 0.085, 0.09], [0.30, 0.142, 0.148], [0.22, 0.155, 0.16]], C_IRON)
	_box(head, "MetalRidge", Vector3(0.035, 0.16, 0.035), Vector3(0, 0.335, 0.098), C_GREY, Vector3(-44, 0, 0))
	_loft(head, "CapFur", [[0.265, 0.155, 0.16], [0.225, 0.19, 0.195], [0.17, 0.168, 0.173]], HARE)
	_loft(head, "Lappet", [[0.18, 0.155, 0.16], [0.02, 0.170, 0.165], [-0.05, 0.15, 0.14]], HARE_D, Vector2(0.95, TAU - 0.95))
	_ball(head, "TeamTassel", Vector3(0.09, 0.10, 0.09), Vector3(0, 0.44, -0.01), TEAM)
	_ball(head, "TeamTassel", Vector3(0.08, 0.14, 0.08), Vector3(0, 0.39, -0.10), TEAM)


## 尖頂護鼻盔、鎖子護頸圍到下巴、盔緣白毛（雪國重步兵）
static func helm_aventail(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Mail", [[0.20, 0.155, 0.16], [0.06, 0.172, 0.172], [-0.06, 0.215, 0.195]], C_IRON, Vector2(0.85, TAU - 0.85))
	_loft(head, "Mail", [[0.0, 0.150, 0.158], [-0.08, 0.20, 0.185]], C_IRON)
	_loft(head, "MetalCone", [[0.47, 0.01, 0.01], [0.40, 0.07, 0.074], [0.31, 0.132, 0.138], [0.20, 0.158, 0.163]], C_IRON)
	_loft(head, "MetalBrow", [[0.235, 0.160, 0.166], [0.185, 0.168, 0.174]], C_SILVER)
	_box(head, "MetalNasal", Vector3(0.045, 0.16, 0.03), Vector3(0, 0.145, 0.165), C_SILVER)
	_fur_ring(head, 10, Vector2(0.155, 0.16), 0.255, 0.075, C_FUR_D, WOOL_D)
	for k in 3:
		_ball(head, "TeamStreamer", Vector3(0.10, 0.13, 0.08), Vector3(0, 0.44 - 0.09 * k, -0.06 - 0.055 * k), TEAM)


## 白熊頭罩：熊的上顎壓在額頭上，圓耳、黑鼻、牙（雪熊戰士）
static func helm_bear_head(root: Node3D) -> void:
	var head := _face(root, D_BEARD.darkened(0.25))
	_ball(head, "Beard", Vector3(0.20, 0.18, 0.12), Vector3(0, -0.04, 0.10), D_BEARD.darkened(0.25))
	_ball(head, "Pelt", Vector3(0.40, 0.33, 0.40), Vector3(0, 0.31, -0.03), BEAR)
	_loft(head, "Pelt", [[0.30, 0.18, 0.185, -0.02], [0.10, 0.205, 0.195, -0.03], [-0.06, 0.23, 0.19, -0.04]], BEAR, Vector2(1.0, TAU - 1.0))
	# 吻部往前伸、黑鼻、眼、一排牙
	_ball(head, "Pelt", Vector3(0.21, 0.14, 0.24), Vector3(0, 0.29, 0.17), BEAR)
	_ball(head, "Nose", Vector3(0.10, 0.075, 0.07), Vector3(0, 0.32, 0.285), DARK)
	for m in [1.0, -1.0]:
		_ball(head, "Pelt", Vector3(0.13, 0.13, 0.08), Vector3(0.15 * m, 0.465, -0.04), BEAR_D)
		_box(head, "Eye", Vector3(0.045, 0.045, 0.04), Vector3(0.085 * m, 0.375, 0.135), DARK)
		_box(head, "Tooth", Vector3(0.028, 0.065, 0.025), Vector3(0.065 * m, 0.205, 0.235), D_BONE)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.10, 0.14, 0.03), Vector3(0, 0.20 - 0.12 * k, -0.245 - 0.02 * k), TEAM, Vector3(10, 0, 0))


## 木板小圓盾：灰木、鐵臍、皮邊（民兵步兵）
static func shield_plank(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.26, 0.26), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", _oval(0.28, 0.28), HARE_D, "shield", 0.03, 0.03)
	_slab(mt, "Face", _oval(0.245, 0.245), Color(0.40, 0.35, 0.30), "shield", 0.045, 0.03)
	for y in [-0.12, 0.0, 0.12]:
		_box(mt, "Slit", Vector3(0.02, 0.014, 0.42 if y == 0.0 else 0.36), Vector3(0.075, y, 0), HARE_D)
	_slab(mt, "MetalBoss", _oval(0.07, 0.07), STEEL_D, "shield", 0.085, 0.05)
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.08), Vector3(0.080, 0, 0.15), TEAM)


## 大圓盾：左右各半的灰白與深冰藍、鐵邊（雪國步兵）
static func shield_halved(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var half := func(sgn: float) -> Array:
		var o := []
		for i in 11:
			var a := -PI / 2.0 + PI * i / 10.0
			o.append([cos(a) * 0.31 * sgn, sin(a) * 0.31 - 0.03])
		return o
	_slab(mt, "Back", _oval(0.33, 0.33, -0.03), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.35, 0.35, -0.03), STEEL_D, "shield", 0.03, 0.04)
	_slab(mt, "Face", half.call(1.0), WOOL, "shield", 0.06, 0.02)
	_slab(mt, "Face", half.call(-1.0), C_ICE_D, "shield", 0.06, 0.02)
	_slab(mt, "MetalBoss", _oval(0.085, 0.085, -0.03), C_SILVER, "shield", 0.085, 0.05)
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.09), Vector3(0.088, 0, 0.17), TEAM)


## 圓頂長盾：上圓下平、深灰底、兩道冰藍橫帶、白毛皮上緣（雪國重步兵）
static func shield_gable(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.26, 0.26], [-0.20, 0.38], [-0.10, 0.45], [0.0, 0.47], [0.10, 0.45], [0.20, 0.38], [0.26, 0.26], [0.26, -0.56], [-0.26, -0.56]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, C_SILVER, "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(o, 0.88), C_GREY, "shield", 0.045, 0.04)
	for z in [-0.02, -0.40]:
		_box(mt, "Rib", Vector3(0.02, 0.46, 0.09), Vector3(0.080, 0, z), C_ICE)
	_slab(mt, "MetalBoss", _oval(0.08, 0.08, -0.21), C_SILVER, "shield", 0.095, 0.05)
	_box(mt, "TeamBand", Vector3(0.025, 0.40, 0.10), Vector3(0.082, 0, 0.23), TEAM)


## 獸皮蒙面的小圓盾、三道爪痕（雪熊戰士）
static func shield_claw(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.27, 0.27), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.30, 0.30), STEEL_D, "shield", 0.03, 0.03)
	_slab(mt, "Face", _oval(0.265, 0.265), LEATHER, "shield", 0.045, 0.03)
	for y in [-0.10, 0.0, 0.10]:
		_box(mt, "Claw", Vector3(0.02, 0.035, 0.30), Vector3(0.082, y, -0.04), BEAR, Vector3(22, 0, 0))
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.08), Vector3(0.080, 0, 0.18), TEAM)


## 長矛：寬葉形矛頭。名字用 Spear__，跟同一套的劍分成不同圖層
static func _spear(root: Node3D, haft: Color, metal: Color, wide: float) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Spear__Haft", 0.022, 0.024, 2.1, Vector3(0, 0.55, 0), haft)
	_cyl(w, "Spear__MetalCollar", 0.034, 0.034, 0.08, Vector3(0, 1.54, 0), metal)
	_slab(w, "Spear__MetalBlade", [[-0.02, 1.56], [0.02, 1.56], [wide, 1.64], [wide * 0.7, 1.74], [0.0, 1.87], [-wide * 0.7, 1.74], [-wide, 1.64]], BLADE, "blade", 0.0, 0.02)


static func weapon_spear_leaf(root: Node3D) -> void:
	_spear(root, WOOD, STEEL_D, 0.045)


static func weapon_spear_silver(root: Node3D) -> void:
	_spear(root, C_GREY, C_SILVER, 0.060)
	_cyl(_j(root, "WeaponMount"), "Spear__Wrap", 0.034, 0.034, 0.16, Vector3(0, 1.40, 0), C_ICE_D)


## 短直劍：木柄、寬劍身（雪國步兵）
static func weapon_short_sword(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.16, Vector3(0, -0.02, 0), LEATHER)
	_box(w, "MetalGuard", Vector3(0.14, 0.04, 0.05), Vector3(0, 0.075, 0), STEEL_D)
	_ball(w, "MetalPommel", Vector3(0.08, 0.06, 0.05), Vector3(0, -0.12, 0), STEEL_D)
	_slab(w, "MetalBlade", [[-0.042, 0.09], [0.042, 0.09], [0.036, 0.70], [0.0, 0.80], [-0.036, 0.70]], BLADE, "blade", 0.0, 0.012)
