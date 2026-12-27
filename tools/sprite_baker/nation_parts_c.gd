class_name NationPartsC
extends NationRigs
## C 伊斯卡爾王國的裝備零件（格式同 nation_parts_a.gd）：一個函式 = 一件裝備，SETS = 每個兵種穿哪幾件。
## 布料以沒染色的灰白羊毛為主，冰藍只點綴，才不會像 A 國；每一階都有毛皮，越高階毛越多、鐵甲越多。

const SETS := {
	# 步兵線
	"c_militia": ["armor_wool_coat", "helm_fur_hat", "shield_plank", "weapon_spear_leaf"],
	"c_infantry": ["armor_mail_mantle", "helm_fur_brim", "shield_halved", "weapon_short_sword", "weapon_spear_leaf"],
	"c_heavy_inf": ["armor_scale_fur", "helm_aventail", "shield_gable", "weapon_spear_silver"],
	"c_elite_guard": ["armor_guard_cape", "helm_cone_fur", "shield_snowflake", "weapon_silver_sword"],
	"c_bear": ["armor_bear_pelt", "helm_bear_head", "shield_claw"],
	# 弓箭線（斧頭用通用的短柄斧）
	"c_militia_archer": ["armor_sheepskin_vest", "helm_wool_hood", "quiver_hide", "weapon_knife"],
	"c_archer": ["armor_quilted_coat", "helm_ice_hood", "quiver_hide"],
	"c_strongbow": ["armor_leather_cuirass", "helm_tall_fur", "quiver_ice"],
	"c_royal_bow": ["armor_royal_archer", "helm_royal_hood", "quiver_white"],
	"c_ranger": ["armor_ranger", "helm_ranger_hood", "quiver_ice"],
	# 騎兵線
	"c_light_cav": ["armor_noble_coat", "helm_fur_hat", "shield_cav_ice", "weapon_short_sword", "lance_wood"],
	"c_cav": ["armor_mail_rider", "helm_fur_brim", "shield_cav_pale", "weapon_short_sword", "lance_wood"],
	"c_knight": ["armor_scale_rider", "helm_masked_cone", "shield_cav_peak", "weapon_silver_sword", "lance_fur"],
	"c_noble_knight": ["armor_noble_guard", "helm_silver_wing", "shield_cav_snow", "weapon_silver_sword", "lance_ice"],
	# 鹿騎線
	"c_reindeer_scout": ["armor_scout", "helm_wool_hood", "quiver_hide", "weapon_short_sword"],
	"c_snow_deer": ["armor_deer_rider", "helm_antler_hood", "quiver_white", "weapon_silver_sword"],
}

const WOOL := Color(0.47, 0.46, 0.44)        # 沒染色的灰白羊毛
const WOOL_D := Color(0.31, 0.31, 0.32)
const HARE := Color(0.40, 0.35, 0.30)        # 低階的灰褐毛皮
const HARE_D := Color(0.27, 0.235, 0.21)
const BEAR := Color(0.58, 0.58, 0.55)        # 白熊皮，偏黃一點
const BEAR_D := Color(0.41, 0.41, 0.40)
const ANTLER := Color(0.50, 0.40, 0.27)     # 頭盔上的鹿角
const C_PLATE := Color(0.33, 0.38, 0.46)     # 高階鐵甲：帶藍的亮鐵；冷銀大面積用在陽光下會整片發白，只留給邊飾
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


## 鎖子甲外披一圈毛皮短披肩，底下露灰外套與冰藍腰布（伊斯卡爾步兵）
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


## 銀灰札甲長甲裙、兩肩白毛護肩、毛邊靴（伊斯卡爾重步兵）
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


## 札甲、冰藍長外套、整圈白毛領、長披風（伊斯卡爾精銳衛士）
static func armor_guard_cape(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": C_IRON, "fore": C_PLATE, "fore_n": "MetalBracer", "glove": C_GREY, "thigh": C_GREY, "shin": C_PLATE, "shin_n": "MetalGreave", "boot": C_GREY, "w": 1.16})
	_loft(spine, "MetalCuirass", [[0.48, 0.14, 0.13], [0.42, 0.24, 0.175], [0.25, 0.262, 0.212], [0.08, 0.225, 0.188], [0.0, 0.232, 0.194]], C_PLATE)
	_box(spine, "MetalKeel", Vector3(0.05, 0.30, 0.04), Vector3(0, 0.20, 0.205), C_ICE_D, Vector3(-4, 0, 0))
	_loft(spine, "MetalBand", [[0.09, 0.232, 0.195], [0.05, 0.234, 0.197]], C_IRON)
	_loft(hips, "Coat", [[0.05, 0.185, 0.16], [-0.48, 0.29, 0.26]], C_ICE)
	_loft(hips, "CoatFur", [[-0.44, 0.29, 0.26], [-0.49, 0.318, 0.288], [-0.56, 0.285, 0.255]], C_FUR)
	_lames(hips, "MetalSkirt", [0.06, 0.225, 0.195], [-0.32, 0.30, 0.268], 5, C_IRON_D, C_PLATE)
	_loft(hips, "Belt", [[0.13, 0.238, 0.202], [0.04, 0.243, 0.207]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.09, 0.08, 0.03), Vector3(0, 0.085, 0.212), C_SILVER)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.14, 0.08, 0.08], [-0.18, 0.10, 0.10], [-0.24, 0.08, 0.08]], C_FUR)
		_loft(_j(root, "Knee" + s), "BootFur", [[-0.02, 0.09, 0.10], [-0.07, 0.125, 0.135], [-0.14, 0.10, 0.11]], C_FUR)
	# 寬厚的銀肩甲，比重步兵的毛護肩大一圈（Leo 2026-12-23：最高階要比重步兵厚重）
	for s in ["L", "R"]:
		var out := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalPauldron", Vector3(0.36, 0.28, 0.38), Vector3(0.05 * out, 0.03, 0), C_PLATE)
		_loft(sh, "MetalRim", [[-0.02, 0.172, 0.182], [-0.07, 0.176, 0.186]], C_SILVER)
		_lames(sh, "MetalSleeve", [-0.05, 0.145, 0.150], [-0.22, 0.135, 0.140], 2, C_IRON_D, C_PLATE)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.23, 0.18, 0.24), Vector3(0, 0.02, 0.03), C_SILVER)
	# 披風：從肩膀到腳踝，只蓋背後與側後
	var back := Vector2(1.85, TAU - 1.85)
	_loft(spine, "Cape", [[0.44, 0.24, 0.17], [0.20, 0.30, 0.25, -0.03], [-0.30, 0.34, 0.32, -0.07], [-0.74, 0.40, 0.38, -0.12]], C_ICE, back, 16)
	_loft(spine, "CapeHem", [[-0.70, 0.402, 0.382, -0.12], [-0.80, 0.415, 0.395, -0.13]], C_FUR, back, 16)
	# 毛領：整圈，內外兩層毛球讓輪廓凹凸
	_loft(spine, "FurBase", [[0.56, 0.13, 0.12], [0.50, 0.25, 0.20], [0.42, 0.27, 0.21], [0.37, 0.24, 0.18]], C_FUR_D)
	for k in 12:
		var a := TAU * k / 12.0
		_ball(spine, "Fur", Vector3(0.155, 0.14, 0.145), Vector3(sin(a) * 0.225, 0.475, cos(a) * 0.17), C_FUR)
	# 陣營色腰帶在披風外面，背後才看得到
	_box(spine, "TeamSash", Vector3(0.13, 0.40, 0.03), Vector3(0.0, -0.06, -0.345), TEAM, Vector3(7, 0, 0))


## 錐形盔襯毛帽、毛護耳（伊斯卡爾精銳衛士）
static func helm_cone_fur(root: Node3D) -> void:
	var head := _j(root, "Head")
	# 頭：毛帽襯在錐形盔底下
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_ball(head, "Beard", Vector3(0.17, 0.12, 0.09), Vector3(0, 0.01, 0.10), C_GREY)
	_loft(head, "CapFur", [[0.24, 0.16, 0.165], [0.19, 0.185, 0.19], [0.14, 0.165, 0.17]], C_FUR)
	_loft(head, "Lappet", [[0.18, 0.152, 0.155], [0.0, 0.165, 0.165], [-0.06, 0.16, 0.15]], C_FUR_D, Vector2(0.75, TAU - 0.75))
	_loft(head, "MetalCone", [[0.49, 0.008, 0.008], [0.40, 0.065, 0.068], [0.31, 0.125, 0.13], [0.23, 0.152, 0.157]], C_PLATE)
	_box(head, "MetalRidge", Vector3(0.035, 0.18, 0.035), Vector3(0, 0.31, 0.125), STEEL_D, Vector3(-30, 0, 0))
	# 盔頂後面垂下的識別布條
	for k in 4:
		_ball(head, "TeamStreamer", Vector3(0.10, 0.14, 0.08), Vector3(0, 0.45 - 0.09 * k, -0.06 - 0.05 * k), TEAM)


## 長橢圓盾：冷銀邊、冰藍底、白雪花（伊斯卡爾精銳衛士）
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


## 冷銀長劍（伊斯卡爾精銳衛士）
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


## 鐵圓盔、一圈厚毛邊、鐵護鼻（伊斯卡爾步兵）
static func helm_fur_brim(root: Node3D) -> void:
	var head := _face(root, C_GREY)
	_loft(head, "MetalDome", [[0.42, 0.02, 0.02], [0.385, 0.085, 0.09], [0.30, 0.142, 0.148], [0.22, 0.155, 0.16]], C_IRON)
	_box(head, "MetalRidge", Vector3(0.035, 0.16, 0.035), Vector3(0, 0.335, 0.098), C_GREY, Vector3(-44, 0, 0))
	_loft(head, "CapFur", [[0.265, 0.155, 0.16], [0.225, 0.19, 0.195], [0.17, 0.168, 0.173]], HARE)
	_loft(head, "Lappet", [[0.18, 0.155, 0.16], [0.02, 0.170, 0.165], [-0.05, 0.15, 0.14]], HARE_D, Vector2(0.95, TAU - 0.95))
	_ball(head, "TeamTassel", Vector3(0.09, 0.10, 0.09), Vector3(0, 0.44, -0.01), TEAM)
	_ball(head, "TeamTassel", Vector3(0.08, 0.14, 0.08), Vector3(0, 0.39, -0.10), TEAM)


## 尖頂護鼻盔、鎖子護頸圍到下巴、盔緣白毛（伊斯卡爾重步兵）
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


## 白熊頭罩：又寬又圓的頭、小圓耳分得很開、短而寬的吻部壓在額頭上（雪熊戰士；Leo 2026-12-23：第一版像狗或狐狸）
static func helm_bear_head(root: Node3D) -> void:
	var beard := D_BEARD.darkened(0.25)
	var head := _face(root, beard)
	_ball(head, "Beard", Vector3(0.20, 0.18, 0.12), Vector3(0, -0.04, 0.10), beard)
	_ball(head, "Pelt", Vector3(0.50, 0.34, 0.44), Vector3(0, 0.32, -0.04), BEAR)
	for m in [1.0, -1.0]:
		_ball(head, "Pelt", Vector3(0.20, 0.24, 0.26), Vector3(0.16 * m, 0.22, -0.02), BEAR)      # 圓胖的臉頰
		_ball(head, "Pelt", Vector3(0.14, 0.12, 0.08), Vector3(0.215 * m, 0.455, -0.06), BEAR_D)
		_ball(head, "Nose", Vector3(0.07, 0.06, 0.04), Vector3(0.215 * m, 0.450, -0.03), HARE_D)
		_box(head, "Eye", Vector3(0.032, 0.036, 0.04), Vector3(0.085 * m, 0.385, 0.165), DARK)
		_box(head, "Tooth", Vector3(0.030, 0.065, 0.025), Vector3(0.085 * m, 0.200, 0.215), D_BONE)
	_loft(head, "Pelt", [[0.30, 0.20, 0.19, -0.03], [0.10, 0.225, 0.20, -0.03], [-0.06, 0.25, 0.20, -0.04]], BEAR, Vector2(1.0, TAU - 1.0))
	# 吻部：寬、短、方
	_ball(head, "Pelt", Vector3(0.28, 0.17, 0.22), Vector3(0, 0.285, 0.155), BEAR_D)
	_box(head, "Nose", Vector3(0.12, 0.065, 0.05), Vector3(0, 0.325, 0.250), DARK)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.10, 0.14, 0.03), Vector3(0, 0.20 - 0.12 * k, -0.265 - 0.02 * k), TEAM, Vector3(10, 0, 0))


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


## 大圓盾：左右各半的灰白與深冰藍、鐵邊（伊斯卡爾步兵）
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


## 圓頂長盾：上圓下平、深灰底、兩道冰藍橫帶、白毛皮上緣（伊斯卡爾重步兵）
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


## 短直劍：木柄、寬劍身（伊斯卡爾步兵）
static func weapon_short_sword(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.16, Vector3(0, -0.02, 0), LEATHER)
	_box(w, "MetalGuard", Vector3(0.14, 0.04, 0.05), Vector3(0, 0.075, 0), STEEL_D)
	_ball(w, "MetalPommel", Vector3(0.08, 0.06, 0.05), Vector3(0, -0.12, 0), STEEL_D)
	_slab(w, "MetalBlade", [[-0.042, 0.09], [0.042, 0.09], [0.036, 0.70], [0.0, 0.80], [-0.036, 0.70]], BLADE, "blade", 0.0, 0.012)


# ---------------------------------------------------------------------------
# 弓箭線
# ---------------------------------------------------------------------------
## 背後的斗篷：從肩膀垂到 low（關節座標），下緣可加毛邊
static func _cloak(spine: Node3D, low: float, c: Color, hem: Color, n := "Cape") -> void:
	var back := Vector2(1.85, TAU - 1.85)
	_loft(spine, n, [[0.46, 0.23, 0.16], [0.20, 0.28, 0.235, -0.03], [low, 0.33, 0.31, -0.08]], c, back, 16)
	_loft(spine, n + "Hem", [[low + 0.03, 0.334, 0.314, -0.08], [low - 0.05, 0.345, 0.325, -0.09]], hem, back, 16)
	_box(spine, "TeamSash", Vector3(0.13, 0.30, 0.03), Vector3(0, 0.06, -0.31), TEAM, Vector3(9, 0, 0))


## 兜帽：蓋住頭頂與兩側，露出臉
static func _hood(head: Node3D, c: Color, edge: Color) -> void:
	_loft(head, "Hood", [[0.42, 0.03, 0.03, -0.05], [0.38, 0.105, 0.11, -0.025], [0.29, 0.155, 0.16, -0.01], [0.225, 0.165, 0.168]], c)
	_loft(head, "Hood", [[0.23, 0.165, 0.168], [0.08, 0.178, 0.172, -0.01], [-0.07, 0.20, 0.175, -0.02]], c, Vector2(0.80, TAU - 0.80))
	_loft(head, "HoodEdge", [[0.262, 0.160, 0.166], [0.222, 0.172, 0.180]], edge)


## 無袖羊皮背心套粗布衣（民兵弓箭手）
static func armor_sheepskin_vest(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": WOOL_D, "fore": LEATHER, "glove": SKIN, "thigh": WOOL_D, "shin": LEATHER, "shin_n": "Wrap", "boot": LEATHER_D, "w": 0.94})
	_loft(spine, "Pelt", [[0.47, 0.13, 0.12], [0.41, 0.20, 0.15], [0.22, 0.208, 0.175], [0.0, 0.19, 0.162]], HARE)
	_box(spine, "Tunic", Vector3(0.09, 0.40, 0.02), Vector3(0, 0.23, 0.176), WOOL_D, Vector3(-4, 0, 0))
	_loft(hips, "Tunic", [[0.02, 0.175, 0.15], [-0.36, 0.245, 0.215]], WOOL_D)
	_loft(hips, "Pelt", [[0.08, 0.19, 0.165], [-0.16, 0.235, 0.205]], HARE)
	_loft(hips, "Belt", [[0.12, 0.198, 0.17], [0.05, 0.203, 0.175]], LEATHER_D)
	_sash(root, 0.215)


## 灰白絎縫短襖、毛領、皮護臂（伊斯卡爾弓箭手）
static func armor_quilted_coat(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": WOOL, "fore": LEATHER, "glove": LEATHER_D, "thigh": C_GREY, "shin": WOOL_D, "shin_n": "Wrap", "boot": LEATHER_D, "w": 0.98})
	_loft(spine, "Coat", [[0.48, 0.12, 0.11], [0.40, 0.195, 0.148], [0.22, 0.202, 0.17], [0.0, 0.18, 0.156]], WOOL)
	for y in [0.32, 0.22, 0.12]:
		_box(spine, "Strap", Vector3(0.14, 0.028, 0.02), Vector3(0, y, 0.172), LEATHER_D)
	_box(spine, "Strap", Vector3(0.05, 0.56, 0.02), Vector3(0, 0.24, 0.182), LEATHER, Vector3(-3, 0, 38))
	_loft(hips, "Coat", [[0.06, 0.18, 0.156], [-0.36, 0.258, 0.228]], WOOL)
	_loft(hips, "CoatFur", [[-0.32, 0.256, 0.226], [-0.37, 0.28, 0.25], [-0.42, 0.256, 0.226]], C_FUR_D)
	_loft(hips, "Belt", [[0.12, 0.192, 0.166], [0.04, 0.197, 0.171]], C_ICE_D)
	_fur_ring(spine, 10, Vector2(0.19, 0.14), 0.47, 0.135, HARE, WOOL)
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[-0.02, 0.09, 0.10], [-0.07, 0.115, 0.125], [-0.13, 0.10, 0.11]], HARE)
	_sash(root, 0.20)


## 深灰長外套套硬皮胸甲、左肩皮甲片、厚毛領（強弓射手）
static func armor_leather_cuirass(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": C_GREY, "fore": LEATHER_D, "glove": LEATHER_D, "thigh": C_GREY, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.04})
	_loft(spine, "Pad", [[0.46, 0.14, 0.125], [0.40, 0.205, 0.155], [0.22, 0.215, 0.18], [0.0, 0.195, 0.168]], LEATHER)
	for y in [0.30, 0.17, 0.05]:
		_loft(spine, "Strap", [[y, 0.218, 0.183], [y - 0.03, 0.216, 0.181]], LEATHER_D)
	_loft(hips, "Coat", [[0.06, 0.185, 0.16], [-0.48, 0.275, 0.245]], C_GREY)
	_loft(hips, "CoatFur", [[-0.44, 0.272, 0.242], [-0.49, 0.295, 0.265], [-0.55, 0.27, 0.24]], C_FUR_D)
	for arc in [Vector2(0.45, PI - 0.4), Vector2(PI + 0.4, TAU - 0.45)]:
		_lames(hips, "Pad", [0.03, 0.21, 0.18], [-0.22, 0.25, 0.22], 3, LEATHER, LEATHER_D, arc)
	_loft(hips, "Belt", [[0.13, 0.208, 0.178], [0.04, 0.214, 0.184]], C_ICE_D)
	_box(hips, "MetalBuckle", Vector3(0.08, 0.07, 0.03), Vector3(0, 0.085, 0.188), C_SILVER)
	_fur_ring(spine, 11, Vector2(0.225, 0.165), 0.46, 0.165, C_FUR_D, WOOL)
	_lames(_j(root, "ShoulderL"), "Pad", [0.10, 0.11, 0.12], [-0.18, 0.13, 0.14], 3, LEATHER, LEATHER_D)
	_loft(_j(root, "ElbowR"), "Cuff", [[-0.14, 0.08, 0.08], [-0.18, 0.10, 0.10], [-0.24, 0.08, 0.08]], C_FUR_D)
	_sash(root, 0.225)


## 銀鱗背心、灰白長袍冰藍寬邊、白毛長斗篷（伊斯卡爾王室弓手）
static func armor_royal_archer(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": WOOL, "fore": C_PLATE, "fore_n": "MetalBracer", "glove": C_ICE_D, "thigh": C_GREY, "shin": C_GREY, "boot": LEATHER_D, "w": 1.02})
	_lames(spine, "MetalScale", [0.44, 0.185, 0.142], [0.02, 0.202, 0.168], 6, C_PLATE, C_IRON_D)
	_loft(hips, "Robe", [[0.06, 0.18, 0.156], [-0.46, 0.275, 0.245]], WOOL)
	_loft(hips, "RobeHem", [[-0.38, 0.263, 0.233], [-0.49, 0.284, 0.254]], C_ICE)
	_box(hips, "Tabard", Vector3(0.12, 0.44, 0.02), Vector3(0, -0.15, 0.225), C_ICE, Vector3(-11, 0, 0))
	_loft(hips, "Belt", [[0.13, 0.205, 0.175], [0.04, 0.211, 0.181]], C_ICE_D)
	_box(hips, "MetalBuckle", Vector3(0.10, 0.08, 0.03), Vector3(0, 0.085, 0.188), C_SILVER)
	_cloak(spine, -0.62, C_FUR_D, C_FUR)
	_loft(spine, "FurBase", [[0.56, 0.13, 0.12], [0.50, 0.23, 0.18], [0.41, 0.28, 0.21]], C_FUR_D)
	_fur_ring(spine, 12, Vector2(0.25, 0.185), 0.455, 0.165, C_FUR, C_FUR_D)
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[-0.02, 0.09, 0.10], [-0.07, 0.12, 0.13], [-0.14, 0.10, 0.11]], C_FUR)


## 灰白獵裝、交叉皮帶、破邊長斗篷（雪境射手）
static func armor_ranger(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": C_GREY, "fore": LEATHER, "glove": LEATHER_D, "thigh": WOOL_D, "shin": LEATHER_D, "shin_n": "Wrap", "boot": LEATHER_D, "w": 0.96})
	_loft(spine, "Tunic", [[0.48, 0.12, 0.11], [0.40, 0.192, 0.146], [0.22, 0.198, 0.167], [0.0, 0.176, 0.152]], C_GREY)
	for m in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.05, 0.54, 0.02), Vector3(0, 0.24, 0.17 + 0.006 * m), LEATHER, Vector3(-3, 0, 36 * m))
	_loft(hips, "Tunic", [[0.06, 0.176, 0.152], [-0.30, 0.24, 0.21]], C_GREY)
	_loft(hips, "Belt", [[0.12, 0.188, 0.162], [0.04, 0.193, 0.167]], LEATHER)
	_box(hips, "Pad", Vector3(0.10, 0.11, 0.07), Vector3(0.15, 0.01, 0.15), LEATHER)
	_cloak(spine, -0.52, WOOL, WOOL_D)
	# 下緣垂幾條破布
	for k in 5:
		var a := lerpf(2.1, TAU - 2.1, k / 4.0)
		_box(spine, "Cape", Vector3(0.09, 0.12 + 0.05 * (k % 2), 0.02), Vector3(sin(a) * 0.335, -0.61, cos(a) * 0.315 - 0.09), WOOL if k % 2 == 0 else WOOL_D, Vector3(0, rad_to_deg(a), 0))
	_fur_ring(spine, 11, Vector2(0.225, 0.165), 0.465, 0.155, C_FUR_D, WOOL)
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Cape", [[0.07, 0.10, 0.11], [-0.02, 0.125, 0.135], [-0.17, 0.135, 0.145]], WOOL)


## 灰褐羊毛風帽，帽尾垂在腦後（民兵弓箭手）
static func helm_wool_hood(root: Node3D) -> void:
	var head := _face(root)
	_hood(head, WOOL_D, HARE_D)
	_loft(head, "TeamBand", [[0.335, 0.140, 0.145], [0.295, 0.158, 0.163]], TEAM)


## 冰藍風帽、毛邊、灰鬍（伊斯卡爾弓箭手）
static func helm_ice_hood(root: Node3D) -> void:
	var head := _face(root, WOOL)
	_hood(head, C_ICE_D, HARE)
	_loft(head, "TeamBand", [[0.335, 0.140, 0.145], [0.295, 0.158, 0.163]], TEAM)


## 高筒毛帽、圍巾蒙住口鼻（強弓射手）
static func helm_tall_fur(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Scarf", [[0.10, 0.140, 0.150], [0.02, 0.155, 0.160], [-0.07, 0.16, 0.15]], C_ICE_D)
	_loft(head, "CapFur", [[0.43, 0.05, 0.05], [0.40, 0.14, 0.145], [0.31, 0.175, 0.18], [0.21, 0.170, 0.175]], HARE)
	_loft(head, "Lappet", [[0.21, 0.160, 0.165], [0.0, 0.172, 0.165]], HARE_D, Vector2(1.0, TAU - 1.0))
	_box(head, "MetalFront", Vector3(0.07, 0.09, 0.03), Vector3(0, 0.33, 0.178), C_SILVER)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.09, 0.15, 0.03), Vector3(0, 0.30 - 0.13 * k, -0.195), TEAM, Vector3(6, 0, 0))


## 白毛邊兜帽、銀額冠（伊斯卡爾王室弓手）
static func helm_royal_hood(root: Node3D) -> void:
	var head := _face(root)
	_hood(head, C_ICE, C_FUR)
	_loft(head, "MetalBrow", [[0.300, 0.158, 0.164], [0.262, 0.166, 0.172]], C_SILVER)
	_slab(head, "MetalFront", [[-0.035, 0.27], [0.035, 0.27], [0.03, 0.34], [0.0, 0.42], [-0.03, 0.34]], C_ICE, "blade", 0.172, 0.015)
	for k in 3:
		_ball(head, "TeamStreamer", Vector3(0.10, 0.13, 0.08), Vector3(0, 0.36 - 0.10 * k, -0.15 - 0.035 * k), TEAM)


## 灰白尖兜帽、深色面罩，只露眼睛（雪境射手）
static func helm_ranger_hood(root: Node3D) -> void:
	var head := _face(root)
	_hood(head, WOOL, WOOL_D)
	_ball(head, "Hood", Vector3(0.12, 0.16, 0.16), Vector3(0, 0.37, -0.10), WOOL, Vector3(-40, 0, 0))
	_loft(head, "Scarf", [[0.115, 0.135, 0.146], [0.03, 0.150, 0.158], [-0.07, 0.15, 0.15]], C_GREY)
	_loft(head, "TeamBand", [[0.345, 0.135, 0.140], [0.305, 0.156, 0.161]], TEAM)


static func quiver_hide(root: Node3D) -> void:
	_quiver(root, HARE_D, 0.44, WOOL)


static func quiver_ice(root: Node3D) -> void:
	_quiver(root, LEATHER_D, 0.46, C_ICE)


static func quiver_white(root: Node3D) -> void:
	_quiver(root, C_ICE_D, 0.48, C_FUR)


## 獵刀（民兵弓箭手）
static func weapon_knife(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.13, Vector3(0, -0.02, 0), D_BONE)
	_slab(w, "MetalBlade", [[-0.025, 0.05], [0.028, 0.05], [0.030, 0.28], [-0.022, 0.40]], BLADE, "blade", 0.0, 0.012)


# ---------------------------------------------------------------------------
# 騎兵線與鹿騎線：下襬都只到大腿，騎馬時不會插進馬背
# ---------------------------------------------------------------------------
## 灰白短襖滾冰藍邊、小毛領（輕騎兵：貴族子弟，布料比民兵好）
static func armor_noble_coat(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": WOOL, "fore": LEATHER, "glove": LEATHER_D, "thigh": C_ICE_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 0.98})
	_loft(spine, "Coat", [[0.48, 0.12, 0.11], [0.40, 0.195, 0.148], [0.22, 0.202, 0.17], [0.0, 0.18, 0.156]], WOOL)
	_box(spine, "Tabard", Vector3(0.075, 0.42, 0.02), Vector3(0, 0.23, 0.172), C_ICE, Vector3(-4, 0, 0))
	_loft(hips, "Coat", [[0.06, 0.18, 0.156], [-0.22, 0.245, 0.215]], WOOL)
	_loft(hips, "CoatHem", [[-0.18, 0.243, 0.213], [-0.25, 0.255, 0.225]], C_ICE)
	_loft(hips, "Belt", [[0.12, 0.192, 0.166], [0.04, 0.197, 0.171]], LEATHER)
	_fur_ring(spine, 10, Vector2(0.18, 0.135), 0.48, 0.135, C_FUR_D, WOOL)
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[0.02, 0.09, 0.10], [-0.03, 0.115, 0.125], [-0.09, 0.10, 0.11]], HARE)
	_sash(root, 0.20)


## 鎖子甲、毛皮短披肩、冰藍罩裙（伊斯卡爾騎兵）
static func armor_mail_rider(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": MAIL, "arm_n": "MailUpper", "fore": C_IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": C_GREY, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.02})
	_loft(spine, "Tabard", [[0.46, 0.13, 0.12], [0.40, 0.205, 0.152], [0.22, 0.212, 0.176], [0.0, 0.192, 0.166]], C_ICE_D)
	_loft(hips, "Mail", [[0.04, 0.19, 0.165], [-0.27, 0.258, 0.228]], MAIL)
	_loft(hips, "Tabard", [[0.04, 0.198, 0.173], [-0.17, 0.243, 0.213]], C_ICE_D)
	_loft(hips, "Belt", [[0.12, 0.204, 0.176], [0.04, 0.210, 0.182]], LEATHER)
	_loft(spine, "FurBase", [[0.53, 0.12, 0.11], [0.46, 0.24, 0.18], [0.37, 0.27, 0.20]], HARE_D)
	_fur_ring(spine, 11, Vector2(0.23, 0.165), 0.41, 0.15, HARE, HARE_D)
	_sash(root, 0.215)


## 深色長甲片、鐵腿甲、白毛護肩、短披風（伊斯卡爾騎士）
static func armor_scale_rider(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": C_IRON, "fore": C_IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": C_IRON_D, "shin": C_IRON, "shin_n": "MetalGreave", "boot": LEATHER_D, "w": 1.06})
	_lames(spine, "MetalScale", [0.45, 0.19, 0.145], [0.0, 0.215, 0.178], 6, C_IRON, C_IRON_D)
	_loft(hips, "Coat", [[0.04, 0.185, 0.16], [-0.26, 0.26, 0.23]], C_ICE_D)
	for arc in [Vector2(0.42, PI - 0.36), Vector2(PI + 0.36, TAU - 0.42)]:
		_lames(hips, "MetalSkirt", [0.03, 0.21, 0.185], [-0.18, 0.258, 0.228], 3, C_IRON_D, C_IRON, arc)
	_loft(hips, "Belt", [[0.13, 0.222, 0.188], [0.03, 0.228, 0.194]], LEATHER)
	for s in ["L", "R"]:
		_lames(_j(root, "Leg" + s), "MetalTasset", [-0.04, 0.120, 0.140], [-0.34, 0.128, 0.152], 3, C_IRON, C_IRON_D)
		_ball(_j(root, "Shoulder" + s), "Fur", Vector3(0.27, 0.20, 0.29), Vector3(0, 0.05, 0), C_FUR_D)
	_cloak(spine, -0.10, C_ICE_D, C_FUR_D)
	_loft(_j(root, "Neck"), "FurScarf", [[0.10, 0.11, 0.11], [0.02, 0.19, 0.16], [-0.06, 0.21, 0.17]], C_FUR_D)


## 冷銀札甲、整圈白毛領、冰藍短披風、銀腿甲（伊斯卡爾貴族騎士）
static func armor_noble_guard(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": C_IRON, "fore": C_PLATE, "fore_n": "MetalBracer", "glove": C_GREY, "thigh": C_GREY, "shin": C_PLATE, "shin_n": "MetalGreave", "boot": C_GREY, "w": 1.08})
	_lames(spine, "MetalScale", [0.43, 0.195, 0.15], [0.0, 0.215, 0.178], 5, C_PLATE, C_IRON_D)
	_loft(hips, "Coat", [[0.04, 0.19, 0.165], [-0.22, 0.258, 0.228]], C_ICE)
	_loft(hips, "CoatFur", [[-0.18, 0.255, 0.225], [-0.23, 0.28, 0.25], [-0.29, 0.255, 0.225]], C_FUR)
	_loft(hips, "Belt", [[0.13, 0.224, 0.190], [0.03, 0.230, 0.196]], C_ICE_D)
	_box(hips, "MetalBuckle", Vector3(0.10, 0.08, 0.03), Vector3(0, 0.08, 0.20), C_SILVER)
	for s in ["L", "R"]:
		_lames(_j(root, "Leg" + s), "MetalTasset", [-0.04, 0.122, 0.142], [-0.38, 0.132, 0.158], 4, C_PLATE, C_IRON_D)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.20, 0.16, 0.22), Vector3(0, 0.01, 0.03), C_SILVER)
	_cloak(spine, -0.10, C_ICE, C_FUR)
	_loft(spine, "FurBase", [[0.56, 0.13, 0.12], [0.50, 0.25, 0.20], [0.40, 0.30, 0.23], [0.34, 0.26, 0.20]], C_FUR_D)
	_fur_ring(spine, 12, Vector2(0.27, 0.20), 0.455, 0.175, C_FUR, C_FUR)


## 皮背心、交叉皮帶、毛領，沒有斗篷（馴鹿偵查兵）
static func armor_scout(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": WOOL_D, "fore": LEATHER, "glove": LEATHER_D, "thigh": HARE_D, "shin": LEATHER, "shin_n": "Wrap", "boot": LEATHER_D, "w": 0.96})
	_loft(spine, "Pad", [[0.47, 0.13, 0.12], [0.41, 0.195, 0.147], [0.24, 0.200, 0.168], [0.0, 0.178, 0.153]], LEATHER)
	_box(spine, "Strap", Vector3(0.05, 0.54, 0.02), Vector3(0, 0.24, 0.172), LEATHER_D, Vector3(-3, 0, 36))
	_loft(hips, "Tunic", [[0.06, 0.176, 0.152], [-0.24, 0.242, 0.212]], WOOL_D)
	_loft(hips, "CoatFur", [[-0.20, 0.238, 0.208], [-0.24, 0.26, 0.23], [-0.29, 0.24, 0.21]], HARE)
	_loft(hips, "Belt", [[0.12, 0.188, 0.162], [0.04, 0.193, 0.167]], LEATHER_D)
	_fur_ring(spine, 10, Vector2(0.20, 0.15), 0.47, 0.15, HARE, HARE_D)
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[0.0, 0.09, 0.10], [-0.05, 0.118, 0.128], [-0.12, 0.10, 0.11]], HARE)
	_sash(root, 0.20)


## 灰白戰袍、皮護甲、大毛領、冰藍白邊披風（雪鹿游騎兵；照第 1 張概念圖）
static func armor_deer_rider(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": C_GREY, "fore": C_IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": WOOL_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.0})
	_loft(spine, "Coat", [[0.47, 0.13, 0.12], [0.41, 0.20, 0.15], [0.24, 0.205, 0.172], [0.0, 0.185, 0.158]], C_ICE_D)
	_box(spine, "Strap", Vector3(0.055, 0.54, 0.02), Vector3(0, 0.24, 0.178), LEATHER, Vector3(-3, 0, 36))
	_loft(hips, "Coat", [[0.06, 0.18, 0.156], [-0.20, 0.245, 0.215]], WOOL)
	_loft(hips, "CoatFur", [[-0.16, 0.242, 0.212], [-0.21, 0.27, 0.24], [-0.27, 0.245, 0.215]], C_FUR)
	_loft(hips, "Belt", [[0.13, 0.198, 0.17], [0.03, 0.204, 0.176]], LEATHER)
	_cyl(hips, "MetalBuckle", 0.045, 0.05, 0.03, Vector3(0, 0.08, 0.182), C_SILVER, Vector3(90, 0, 0))
	_cloak(spine, -0.12, C_ICE_D, C_FUR)
	_loft(spine, "FurBase", [[0.55, 0.13, 0.12], [0.49, 0.23, 0.18], [0.41, 0.28, 0.21]], C_FUR_D)
	_fur_ring(spine, 12, Vector2(0.245, 0.18), 0.455, 0.165, C_FUR, C_FUR_D)
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[0.04, 0.09, 0.10], [-0.02, 0.125, 0.135], [-0.10, 0.10, 0.11]], C_FUR)


## 白毛邊尖盔、銀面甲護住口鼻（伊斯卡爾騎士）
static func helm_masked_cone(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Mail", [[0.20, 0.155, 0.16], [0.02, 0.175, 0.172], [-0.07, 0.215, 0.195]], C_IRON, Vector2(0.80, TAU - 0.80))
	_loft(head, "MetalMask", [[0.085, 0.140, 0.158], [-0.03, 0.125, 0.150], [-0.07, 0.10, 0.12]], C_IRON)
	_loft(head, "MetalCone", [[0.47, 0.01, 0.01], [0.40, 0.07, 0.074], [0.31, 0.132, 0.138], [0.20, 0.158, 0.163]], C_IRON)
	_loft(head, "MetalBrow", [[0.240, 0.160, 0.166], [0.185, 0.168, 0.174]], C_SILVER)
	for k in 3:
		_ball(head, "TeamStreamer", Vector3(0.10, 0.13, 0.08), Vector3(0, 0.46 - 0.09 * k, -0.05 - 0.055 * k), TEAM)


## 圓頂高盔、兩側銀翼、毛護頸（伊斯卡爾貴族騎士）
static func helm_silver_wing(root: Node3D) -> void:
	var head := _face(root, C_GREY)
	_loft(head, "Lappet", [[0.18, 0.152, 0.155], [0.0, 0.170, 0.168], [-0.06, 0.16, 0.15]], C_FUR, Vector2(0.85, TAU - 0.85))
	_loft(head, "MetalDome", [[0.44, 0.02, 0.02], [0.40, 0.08, 0.084], [0.31, 0.138, 0.144], [0.20, 0.158, 0.163]], C_PLATE)
	_loft(head, "MetalBrow", [[0.265, 0.164, 0.170], [0.185, 0.174, 0.180]], C_SILVER)
	_box(head, "MetalNasal", Vector3(0.04, 0.14, 0.03), Vector3(0, 0.150, 0.172), C_SILVER)
	# 銀翼：每側三片羽毛往後扇開，前面最長
	for m in [1.0, -1.0]:
		for k in 3:
			var h: float = [0.36, 0.32, 0.25][k]
			var tilt: float = [12.0, 38.0, 64.0][k]
			var dir := Vector3(0.20 * m, cos(deg_to_rad(tilt)), -sin(deg_to_rad(tilt)))
			_box(head, "MetalWing", Vector3(0.045, h, 0.085), Vector3(0.175 * m, 0.25, 0.0) + dir * h * 0.5, C_SILVER if k != 1 else C_ICE, Vector3(-tilt, 0, -11 * m))
		_ball(head, "MetalBoss", Vector3(0.05, 0.10, 0.10), Vector3(0.18 * m, 0.24, 0.0), C_PLATE)
	for k in 3:
		_ball(head, "TeamStreamer", Vector3(0.10, 0.13, 0.08), Vector3(0, 0.42 - 0.09 * k, -0.12 - 0.05 * k), TEAM)


## 冰藍兜帽、銀額冠、一對往後彎的鹿角、面罩（雪鹿游騎兵）
static func helm_antler_hood(root: Node3D) -> void:
	var head := _face(root)
	_hood(head, C_ICE_D, C_FUR_D)
	_loft(head, "Scarf", [[0.115, 0.135, 0.146], [0.03, 0.150, 0.158], [-0.07, 0.15, 0.15]], C_GREY)
	_loft(head, "MetalBrow", [[0.305, 0.160, 0.166], [0.262, 0.170, 0.177]], C_SILVER)
	_loft(head, "TeamBand", [[0.355, 0.130, 0.135], [0.310, 0.156, 0.161]], TEAM)
	# 鹿角用深一點的骨色，才不會跟坐騎的白角混在一起
	for m in [1.0, -1.0]:
		_box(head, "Horn", Vector3(0.050, 0.24, 0.050), Vector3(0.205 * m, 0.42, -0.03), ANTLER, Vector3(-12, 0, -36 * m))
		_box(head, "Horn", Vector3(0.045, 0.22, 0.045), Vector3(0.290 * m, 0.60, -0.07), ANTLER, Vector3(-8, 0, 4 * m))
		_box(head, "Horn", Vector3(0.038, 0.15, 0.038), Vector3(0.185 * m, 0.55, 0.0), ANTLER, Vector3(14, 0, 14 * m))
		_box(head, "Horn", Vector3(0.036, 0.13, 0.036), Vector3(0.345 * m, 0.57, -0.05), ANTLER, Vector3(0, 0, -48 * m))


## 騎兵小圓盾：冰藍底、銀臍、白邊（輕騎兵）
static func shield_cav_ice(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.25, 0.25), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", _oval(0.27, 0.27), WOOL, "shield", 0.03, 0.03)
	_slab(mt, "Face", _oval(0.235, 0.235), C_ICE_D, "shield", 0.045, 0.03)
	_slab(mt, "MetalBoss", _oval(0.075, 0.075), C_SILVER, "shield", 0.080, 0.04)
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.08), Vector3(0.078, 0, 0.145), TEAM)


## 上寬下窄的長盾（圓角），圖樣由參數決定
static func _cav_shield(root: Node3D, rim: Color, face: Color, w: float, top: float, low: float) -> Node3D:
	var mt := _j(root, "ShieldMount")
	var o := [[-w, top * 0.72], [-w * 0.6, top], [w * 0.6, top], [w, top * 0.72], [w * 0.92, low * 0.35], [w * 0.55, low * 0.82], [0.0, low], [-w * 0.55, low * 0.82], [-w * 0.92, low * 0.35]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, rim, "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(o, 0.87), face, "shield", 0.045, 0.04)
	return mt


## 灰白長盾、中間一條冰藍直帶（伊斯卡爾騎兵）
static func shield_cav_pale(root: Node3D) -> void:
	var mt := _cav_shield(root, C_IRON, WOOL, 0.24, 0.34, -0.46)
	_box(mt, "Rib", Vector3(0.02, 0.11, 0.62), Vector3(0.082, 0, -0.04), C_ICE_D)
	_slab(mt, "MetalBoss", _oval(0.065, 0.065, -0.02), C_SILVER, "shield", 0.095, 0.03)
	_box(mt, "TeamBand", Vector3(0.025, 0.34, 0.09), Vector3(0.086, 0, 0.21), TEAM)


## 深灰大長盾、白色山形（伊斯卡爾騎士）
static func shield_cav_peak(root: Node3D) -> void:
	var mt := _cav_shield(root, C_SILVER, C_GREY, 0.27, 0.38, -0.54)
	for s in [1.0, -1.0]:
		_box(mt, "Peak", Vector3(0.02, 0.30, 0.09), Vector3(0.088, 0.095 * s, -0.10), C_FUR, Vector3(-46 * s, 0, 0))
	_box(mt, "TeamBand", Vector3(0.025, 0.40, 0.10), Vector3(0.086, 0, 0.22), TEAM)


## 冰藍大長盾、白色雪花、銀邊（伊斯卡爾貴族騎士）
static func shield_cav_snow(root: Node3D) -> void:
	var mt := _cav_shield(root, C_SILVER, C_ICE_D, 0.27, 0.40, -0.52)
	for r in [0.0, 60.0, -60.0]:
		_box(mt, "Flake", Vector3(0.02, 0.05, 0.36), Vector3(0.092, 0, -0.08), C_FUR, Vector3(r, 0, 0))
	_slab(mt, "MetalBoss", _oval(0.06, 0.06, -0.08), C_SILVER, "shield", 0.105, 0.04)
	_box(mt, "TeamBand", Vector3(0.025, 0.40, 0.10), Vector3(0.086, 0, 0.25), TEAM)


static func _lance(root: Node3D, shaft: Color, tip: Color) -> Node3D:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Lance__Haft", 0.024, 0.032, 2.1, Vector3(0, 0.55, 0), shaft)
	_cyl(w, "Lance__MetalHead", 0.0, 0.040, 0.26, Vector3(0, 1.73, 0), tip)
	return w


static func lance_wood(root: Node3D) -> void:
	_lance(root, WOOD, STEEL_D)


static func lance_fur(root: Node3D) -> void:
	_ball(_lance(root, C_GREY, BLADE), "Lance__Fur", Vector3(0.13, 0.16, 0.13), Vector3(0, 1.50, 0), C_FUR_D)


## 冰藍桿、銀箍、鐵護手盤、一小面燕尾旗（伊斯卡爾貴族騎士）
static func lance_ice(root: Node3D) -> void:
	var w := _lance(root, C_ICE_D, BLADE)
	_cyl(w, "Lance__MetalVamplate", 0.035, 0.105, 0.11, Vector3(0, 0.16, 0), C_SILVER)
	_box(w, "Lance__PennonCloth", Vector3(0.24, 0.10, 0.014), Vector3(0.14, 1.50, 0), C_FUR)
	_box(w, "Lance__PennonCloth", Vector3(0.18, 0.08, 0.014), Vector3(0.11, 1.41, 0), C_ICE)
