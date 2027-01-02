class_name NationPartsD
extends NationRigs
## D 斯卡德海姆王國的裝備零件（格式同 nation_parts_a.gd）：一個函式 = 一件裝備，SETS = 每個兵種穿哪幾件。
## 維京風：暗紅、赭黃粗布，深褐獸皮，鐵灰鎖子甲，綁腿、圓盾、鬍鬚斧。低階幾乎沒有甲，高階鐵甲與獸皮一起加厚。
## 遠程兵的副武器每人不同（有的沒有盾），所以盾一定要掛在 ShieldMount，不能畫死在身上。

const SETS := {
	# 步兵線
	"d_tribal": ["armor_wool_tunic", "helm_headband", "shield_hide", "weapon_seax"],
	"d_sword_warrior": ["armor_mail_shirt", "helm_nasal", "shield_quartered", "weapon_viking_sword"],
	"d_heavy_sword": ["armor_heavy_pelt", "helm_spectacle", "shield_cross", "weapon_bearded_axe"],
	"d_elite_heavy": ["armor_lamellar_mantle", "helm_gilded", "shield_iron_round", "weapon_bearded_axe"],
	# 狂戰士（長柄錘、大劍與狂戰士的雙手斧用通用兵器）
	"d_berserker": ["armor_wolf_harness", "helm_wolf", "shield_wolf", "weapon_bearded_axe"],
	"d_elite_berserker": ["armor_fur_mantle", "helm_wolf_mask", "shield_wolf", "weapon_bearded_axe", "weapon_double_axe"],
	# 投射線
	"d_skirmisher": ["armor_linen_tunic", "helm_loose_hair", "shield_hide", "javelins_back", "weapon_seax"],
	"d_javelin": ["armor_padded_ochre", "helm_leather_cap", "shield_halves", "javelins_back", "weapon_seax"],
	"d_heavy_javelin": ["armor_mail_long", "helm_nasal", "shield_quartered", "javelins_back", "weapon_viking_sword"],
	"d_archer": ["armor_red_tunic", "helm_moss_hood", "shield_halves", "quiver_red", "weapon_seax"],
	"d_elite_archer": ["armor_mail_long", "helm_fur_hood", "shield_spiral", "quiver_red", "weapon_viking_sword"],
	# 騎兵線
	"d_tribal_rider": ["armor_hide_vest", "helm_topknot", "shield_hide", "weapon_seax"],
	"d_light_cav": ["armor_mail_rider", "helm_horsetail", "shield_spiral", "weapon_viking_sword"],
}

const OCHRE := Color(0.50, 0.34, 0.13)        # 大面積用的赭黃布，比旗面的赭黃暗
const RED_D := Color(0.29, 0.07, 0.07)
const HEMP := Color(0.40, 0.33, 0.24)         # 沒染色的粗麻布
const LINEN := Color(0.56, 0.49, 0.36)        # 部族投射兵的淺色麻布衣
const HEMP_D := Color(0.25, 0.20, 0.15)
const TAN := Color(0.70, 0.50, 0.37)          # 光著上身的膚色：大面積用一般膚色會被陽光照到發白
const IRON_D := Color(0.24, 0.245, 0.26)
const HOOD := Color(0.31, 0.30, 0.20)         # 苔綠灰粗布
const HAIR_B := Color(0.28, 0.17, 0.09)       # 褐髮
const HAIR_Y := Color(0.50, 0.34, 0.15)       # 麥色髮
const WOLF := Color(0.29, 0.29, 0.30)         # 狼皮：深灰，跟 C 國的白熊分開（盾女、領主用）
const WOLF_GREY := Color(0.50, 0.49, 0.46)    # 狂戰士的灰狼：淺灰，跟精銳的黑狼一眼分得開，也比 C 國的白熊暗
const WOLF_BLACK := Color(0.19, 0.185, 0.195)  # 精銳狂戰士的黑狼
const WOLF_D := Color(0.17, 0.17, 0.18)


# ---------------------------------------------------------------------------
# 共用
# ---------------------------------------------------------------------------
## 頭、眼睛、後腦與兩側的長髮、鬍子（size 0 = 沒鬍子，1 = 短鬍，2 = 長到胸口）
static func _face(root: Node3D, hair: Color, beard: int) -> Node3D:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "Hair", [[0.20, 0.145, 0.15, -0.01], [-0.06, 0.165, 0.155, -0.02]], hair, Vector2(1.0, TAU - 1.0))
	if beard > 0:
		_ball(head, "Beard", Vector3(0.20, 0.14, 0.12), Vector3(0, 0.01, 0.095), hair)
	if beard > 1:
		_ball(head, "Beard", Vector3(0.21, 0.22, 0.14), Vector3(0, -0.04, 0.10), hair)
		_ball(head, "BeardTip", Vector3(0.12, 0.18, 0.10), Vector3(0, -0.15, 0.13), hair)
	return head


## 綁腿：小腿上兩圈皮帶
static func _wraps(root: Node3D, c: Color) -> void:
	for s in ["L", "R"]:
		for y in [-0.08, -0.20]:
			_loft(_j(root, "Knee" + s), "Wrap", [[y, 0.098, 0.108], [y - 0.045, 0.094, 0.104]], c)


static func _belt(hips: Node3D, r: Vector2, c := LEATHER) -> void:
	_loft(hips, "Belt", [[0.13, r.x, r.y], [0.04, r.x + 0.006, r.y + 0.006]], c)
	_ball(hips, "MetalBuckle", Vector3(0.10, 0.10, 0.05), Vector3(0, 0.085, r.y + 0.002), D_OCHRE)


## 肩膀一圈獸皮：毛球大小不一，邊緣才會破碎
static func _mantle(spine: Node3D, r: Vector2, y: float, size: float, c1: Color, c2: Color) -> void:
	_loft(spine, "FurBase", [[y + 0.11, 0.13, 0.12], [y + 0.04, r.x * 0.92, r.y * 0.95], [y - 0.06, r.x, r.y]], c2)
	for k in 12:
		var a := TAU * k / 12.0
		var z := size * (1.0 + 0.16 * (k % 3 - 1))
		_ball(spine, "Pelt", Vector3(z, z * 1.05, z * 0.95), Vector3(sin(a) * r.x, y - 0.02 * (k % 3), cos(a) * r.y), c1 if k % 2 == 0 else c2)


## 背後的獸皮披風：下緣一排高低不齊的毛
static func _pelt_cape(spine: Node3D, low: float, c1: Color, c2: Color) -> void:
	var back := Vector2(1.80, TAU - 1.80)
	_loft(spine, "Pelt", [[0.46, 0.25, 0.18], [0.20, 0.30, 0.25, -0.03], [low, 0.35, 0.33, -0.09]], c1, back, 16)
	for k in 7:
		var a := lerpf(2.0, TAU - 2.0, k / 6.0)
		_ball(spine, "Pelt", Vector3(0.14, 0.24, 0.12), Vector3(sin(a) * 0.34, low - 0.02 - 0.05 * (k % 2), cos(a) * 0.32 - 0.09), c2 if k % 2 == 0 else c1)
	_box(spine, "TeamSash", Vector3(0.14, 0.34, 0.03), Vector3(0, 0.02, -0.34), TEAM, Vector3(9, 0, 0))


# ---------------------------------------------------------------------------
# 步兵線
# ---------------------------------------------------------------------------
## 粗麻短衣、赭黃長褲、皮腰帶，沒有甲（部族戰士）
static func armor_wool_tunic(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SKIN, "fore": LEATHER, "glove": SKIN, "thigh": OCHRE, "shin": OCHRE, "boot": LEATHER_D, "w": 1.0})
	_wraps(root, HEMP)
	_loft(spine, "Tunic", [[0.48, 0.12, 0.11], [0.41, 0.20, 0.145], [0.22, 0.205, 0.17], [0.0, 0.18, 0.155]], HEMP)
	_loft(spine, "TunicHem", [[0.50, 0.115, 0.105], [0.455, 0.155, 0.13]], RED_D)
	_loft(hips, "Tunic", [[0.06, 0.18, 0.155], [-0.26, 0.245, 0.215]], HEMP)
	_loft(hips, "TunicHem", [[-0.22, 0.243, 0.213], [-0.28, 0.253, 0.223]], RED_D)
	_belt(hips, Vector2(0.190, 0.164))
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Tunic", [[0.05, 0.07, 0.07], [0.0, 0.10, 0.10], [-0.12, 0.095, 0.095]], HEMP)
	_sash(root, 0.20)


## 短袖鎖子甲、暗紅長衣滾赭黃邊（劍盾戰士）
static func armor_mail_shirt(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": D_RED, "fore": LEATHER, "glove": LEATHER_D, "thigh": HEMP_D, "shin": HEMP, "boot": LEATHER_D, "w": 1.05})
	_wraps(root, LEATHER)
	_loft(spine, "Mail", [[0.48, 0.12, 0.11], [0.41, 0.215, 0.15], [0.22, 0.222, 0.178], [0.0, 0.20, 0.17]], MAIL)
	_loft(hips, "Tunic", [[0.04, 0.18, 0.155], [-0.38, 0.27, 0.24]], D_RED)
	_loft(hips, "TunicHem", [[-0.34, 0.268, 0.238], [-0.41, 0.282, 0.252]], OCHRE)
	_loft(hips, "Mail", [[0.03, 0.205, 0.176], [-0.18, 0.243, 0.213]], MAIL)
	_box(spine, "Strap", Vector3(0.06, 0.60, 0.37), Vector3(0, 0.21, 0), LEATHER, Vector3(0, 0, 32))
	_belt(hips, Vector2(0.215, 0.184))
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Sleeve", [[0.05, 0.075, 0.075], [0.0, 0.108, 0.108], [-0.16, 0.10, 0.10]], MAIL)
	_sash(root, 0.215)


## 鎖子甲加胸腹鐵片、單肩一大塊獸皮、光膀子（重裝劍盾兵）
static func armor_heavy_pelt(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SKIN, "fore": LEATHER, "glove": SKIN, "thigh": LEATHER_D, "shin": D_BONE, "boot": LEATHER_D, "w": 1.14})
	_loft(spine, "Mail", [[0.49, 0.11, 0.10], [0.43, 0.24, 0.15], [0.24, 0.25, 0.18], [0.0, 0.22, 0.175]], D_IRON)
	_lames(spine, "MetalPlates", [0.34, 0.235, 0.175], [0.06, 0.225, 0.18], 3, STEEL_D, D_IRON)
	# 斜背皮帶
	_box(spine, "Strap", Vector3(0.07, 0.62, 0.40), Vector3(0, 0.21, 0), LEATHER, Vector3(0, 0, 34))
	_loft(hips, "Belt", [[0.13, 0.235, 0.195], [0.02, 0.24, 0.20]], LEATHER)
	_ball(hips, "MetalBuckle", Vector3(0.12, 0.12, 0.05), Vector3(0, 0.075, 0.195), D_OCHRE)
	_loft(hips, "Tunic", [[0.04, 0.20, 0.17], [-0.40, 0.29, 0.255]], D_RED)
	_loft(hips, "TunicHem", [[-0.36, 0.285, 0.25], [-0.42, 0.298, 0.262]], D_OCHRE)
	_loft(hips, "MailSkirt", [[0.03, 0.222, 0.19], [-0.25, 0.27, 0.235]], D_IRON)
	for s in ["L", "R"]:
		# 綁腿
		for y in [-0.10, -0.22]:
			_loft(_j(root, "Knee" + s), "Wrap", [[y, 0.105, 0.115], [y - 0.045, 0.10, 0.11]], LEATHER)
		_loft(_j(root, "Shoulder" + s), "Sleeve", [[0.05, 0.08, 0.08], [0.0, 0.115, 0.115], [-0.13, 0.11, 0.11]], D_IRON)
	# 左右不對稱：右肩皮甲、左肩一大塊獸皮（垂到胸前與背後）
	var shr := _j(root, "ShoulderR")
	_ball(shr, "Pad", Vector3(0.27, 0.20, 0.28), Vector3(-0.01, 0.03, 0), LEATHER)
	_loft(shr, "MetalPadRim", [[-0.03, 0.138, 0.142], [-0.07, 0.138, 0.142]], D_OCHRE)
	for q in [[0.27, 0.45, 0.0, 0.30], [0.20, 0.50, 0.10, 0.22], [0.20, 0.50, -0.11, 0.24], [0.31, 0.36, 0.08, 0.20], [0.31, 0.35, -0.09, 0.22], [0.15, 0.40, 0.17, 0.17], [0.15, 0.36, -0.19, 0.24], [0.12, 0.22, -0.21, 0.22], [0.10, 0.09, -0.22, 0.17]]:
		_ball(spine, "Pelt", Vector3(q[3], q[3] * 0.85, q[3]), Vector3(q[0], q[1], q[2]), D_PELT if _k % 2 == 0 else D_PELT_D)
	_sash(root, 0.23)


## 眼罩圓盔、赭黃盔帶、大鬍子（重裝劍盾兵）
static func helm_spectacle(root: Node3D) -> void:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_loft(head, "Hair", [[0.18, 0.145, 0.15, -0.01], [-0.06, 0.17, 0.16, -0.02]], D_BEARD, Vector2(1.0, TAU - 1.0))
	_ball(head, "Beard", Vector3(0.24, 0.24, 0.16), Vector3(0, -0.02, 0.10), D_BEARD)
	_ball(head, "BeardTip", Vector3(0.13, 0.20, 0.11), Vector3(0, -0.13, 0.13), D_BEARD)
	_loft(head, "MetalSkull", [[0.40, 0.02, 0.02], [0.37, 0.085, 0.09], [0.28, 0.15, 0.155], [0.18, 0.163, 0.168]], STEEL_D)
	_loft(head, "MetalBand", [[0.23, 0.167, 0.172], [0.175, 0.17, 0.176]], D_OCHRE)
	_box(head, "MetalSpectacle", Vector3(0.23, 0.10, 0.03), Vector3(0, 0.135, 0.145), STEEL_D)
	for s in [1.0, -1.0]:
		_box(head, "EyeHole", Vector3(0.065, 0.045, 0.02), Vector3(0.058 * s, 0.135, 0.158), DARK)
	# 盔後綁的識別布條
	_loft(head, "TeamWrap", [[0.285, 0.153, 0.158], [0.235, 0.17, 0.175]], TEAM)
	for k in 3:
		_box(head, "TeamTail", Vector3(0.10, 0.13, 0.03), Vector3(0.02 * k, 0.20 - 0.11 * k, -0.19 - 0.025 * k), TEAM, Vector3(14, 0, 6))


## 大紅圓盾、骨白十字（重裝劍盾兵）
static func shield_cross(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _scaled(_oval(0.37, 0.37, -0.02), 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.37, 0.37, -0.02), D_IRON, "shield", 0.03, 0.04)
	_slab(mt, "Face", _oval(0.325, 0.325, -0.02), D_RED, "shield", 0.045, 0.04)
	for r in [45.0, -45.0]:
		_box(mt, "Cross", Vector3(0.02, 0.10, 0.60), Vector3(0.082, 0, -0.02), D_BONE, Vector3(r, 0, 0))
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.11), Vector3(0.088, 0, 0.20), TEAM)
	_slab(mt, "MetalBoss", _oval(0.09, 0.09, -0.02), STEEL_D, "shield", 0.095, 0.06)


## 鬍鬚斧：刃往下勾。名字用 AxeHL__，跟同一套的其他武器分成不同圖層
static func weapon_bearded_axe(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeHL__Haft", 0.022, 0.024, 0.98, Vector3(0, 0.38, 0), WOOD)
	_cyl(w, "AxeHL__Wrap", 0.03, 0.03, 0.14, Vector3(0, -0.02, 0), LEATHER_D)
	_box(w, "AxeHL__MetalCheek", Vector3(0.09, 0.10, 0.05), Vector3(0.02, 0.78, 0), D_IRON)
	_slab(w, "AxeHL__MetalBlade", [[0.02, 0.83], [0.12, 0.85], [0.22, 0.91], [0.25, 0.75], [0.21, 0.58], [0.13, 0.62], [0.09, 0.72], [0.02, 0.73]], BLADE, "blade", 0.0, 0.016)


## 整身鐵甲片、鐵腿甲、兩肩厚獸皮、暗紅披風（精銳重裝步兵：比重裝劍盾兵再寬一圈）
static func armor_lamellar_mantle(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": MAIL, "arm_n": "MailUpper", "fore": D_IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": HEMP_D, "shin": D_IRON, "shin_n": "MetalGreave", "boot": LEATHER_D, "w": 1.20})
	_lames(spine, "MetalScale", [0.45, 0.225, 0.165], [0.0, 0.250, 0.205], 6, D_IRON, IRON_D)
	_loft(hips, "Tunic", [[0.04, 0.20, 0.175], [-0.46, 0.30, 0.27]], D_RED)
	_loft(hips, "TunicHem", [[-0.42, 0.298, 0.268], [-0.49, 0.312, 0.282]], D_OCHRE.darkened(0.25))
	_lames(hips, "MetalSkirt", [0.05, 0.235, 0.205], [-0.32, 0.305, 0.275], 5, IRON_D, D_IRON)
	_belt(hips, Vector2(0.255, 0.218), LEATHER_D)
	for m in [1.0, -1.0]:
		_ball(spine, "MetalDisc", Vector3(0.11, 0.11, 0.04), Vector3(0.10 * m, 0.30, 0.200), D_OCHRE)
	for s in ["L", "R"]:
		var out := 1.0 if s == "L" else -1.0
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.23, 0.18, 0.24), Vector3(0, 0.02, 0.03), D_IRON)
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [-0.02, 0.150, 0.155], [-0.24, 0.130, 0.135], 3, D_IRON, IRON_D)
		_ball(_j(root, "Shoulder" + s), "Pelt", Vector3(0.36, 0.26, 0.38), Vector3(0.05 * out, 0.07, 0), D_PELT)
		_ball(_j(root, "Shoulder" + s), "Pelt", Vector3(0.24, 0.20, 0.28), Vector3(0.13 * out, -0.01, 0.02), D_PELT_D)
	var back := Vector2(1.85, TAU - 1.85)
	_loft(spine, "Cape", [[0.44, 0.25, 0.18], [0.20, 0.31, 0.26, -0.03], [-0.50, 0.37, 0.35, -0.10]], RED_D, back, 16)
	_loft(spine, "CapeEdge", [[-0.46, 0.372, 0.352, -0.10], [-0.54, 0.382, 0.362, -0.11]], D_OCHRE.darkened(0.3), back, 16)
	_mantle(spine, Vector2(0.27, 0.20), 0.44, 0.17, D_PELT, D_PELT_D)
	_box(spine, "TeamSash", Vector3(0.14, 0.40, 0.03), Vector3(0, -0.04, -0.36), TEAM, Vector3(7, 0, 0))


## 狼皮戰甲：硬皮甲片、皮袖，交叉皮帶扣一枚鐵環，鎖甲裙，狼皮披在背後（狂戰士）
static func armor_wolf_harness(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": LEATHER_D, "fore": LEATHER_D, "glove": TAN, "thigh": RED_D, "shin": HEMP_D, "boot": LEATHER_D, "w": 1.16})
	_wraps(root, LEATHER)
	# 一圈圈硬皮甲片蓋住胸腹，肩頭一截皮袖（Leo 2027-01-02：要看得出穿了皮甲）
	_loft(spine, "Chest", [[0.48, 0.12, 0.11], [0.41, 0.205, 0.14], [0.26, 0.21, 0.165], [0.0, 0.18, 0.15]], LEATHER_D)
	_lames(spine, "PadPlates", [0.43, 0.212, 0.156], [0.0, 0.206, 0.174], 5, LEATHER, LEATHER_D)
	for m in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.07, 0.60, 0.385), Vector3(0, 0.21, 0), LEATHER_D, Vector3(0, 0, 35 * m))
	_cyl(spine, "MetalRing", 0.07, 0.07, 0.04, Vector3(0, 0.21, 0.20), D_IRON, Vector3(90, 0, 0))
	_loft(hips, "Tunic", [[0.04, 0.18, 0.155], [-0.40, 0.275, 0.245]], D_RED)
	# 皮甲裙片，不穿鎖子甲；狼皮只蓋到肩胛，背後看得到皮甲（精銳才是長到膝後的黑狼皮加鎖子甲，Leo 2027-01-02：兩階要分得開）
	_loft(hips, "PadPlates", [[0.04, 0.205, 0.178], [-0.26, 0.262, 0.232]], LEATHER)
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		_box(hips, "Strap", Vector3(0.022, 0.27, 0.02), Vector3(sin(a) * 0.238, -0.12, cos(a) * 0.210), DARK, Vector3(-9, rad_to_deg(a), 0))
	_belt(hips, Vector2(0.215, 0.186), LEATHER_D)
	_loft(spine, "Pelt", [[0.46, 0.25, 0.18], [0.24, 0.27, 0.215, -0.02]], WOLF_GREY, Vector2(1.80, TAU - 1.80), 16)
	for k in 6:
		var a := lerpf(2.1, TAU - 2.1, k / 5.0)
		_ball(spine, "Pelt", Vector3(0.12, 0.17, 0.09), Vector3(sin(a) * 0.255, 0.21 - 0.05 * (k % 2), cos(a) * 0.205 - 0.02), WOLF_GREY.darkened(0.35) if k % 2 == 0 else WOLF_GREY)
	_box(spine, "TeamSash", Vector3(0.13, 0.30, 0.03), Vector3(0, 0.02, -0.215), TEAM)
	for q in [[0.24, 0.45, 0.03, 0.25], [0.17, 0.47, 0.11, 0.17], [0.22, 0.44, -0.12, 0.24]]:
		for m in [1.0, -1.0]:
			_ball(spine, "Pelt", Vector3(q[3], q[3] * 0.85, q[3]), Vector3(q[0] * m, q[1], q[2]), WOLF_GREY if q[2] > 0.0 else WOLF_GREY.darkened(0.35))
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Sleeve", [[0.05, 0.082, 0.082], [0.0, 0.116, 0.116], [-0.17, 0.108, 0.108]], LEATHER)
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.04, 0.08, 0.08], [-0.10, 0.108, 0.108], [-0.17, 0.08, 0.08]], WOLF_GREY.darkened(0.35))


## 鎖子甲、暗紅與赭黃破布條、黑狼皮大披肩拖到膝後、綁腿（精銳狂戰士；照概念圖）
static func armor_fur_mantle(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": D_RED, "fore": LEATHER, "glove": SKIN, "thigh": HEMP_D, "shin": HEMP_D, "boot": LEATHER_D, "w": 1.22})
	_wraps(root, LEATHER)
	_loft(spine, "Mail", [[0.48, 0.13, 0.12], [0.41, 0.235, 0.16], [0.22, 0.245, 0.19], [0.0, 0.215, 0.18]], MAIL)
	_box(spine, "Strap", Vector3(0.08, 0.60, 0.40), Vector3(0, 0.21, 0), LEATHER_D, Vector3(0, 0, 34))
	_loft(hips, "Tunic", [[0.04, 0.19, 0.165], [-0.36, 0.275, 0.245]], OCHRE)
	_loft(hips, "Mail", [[0.04, 0.22, 0.19], [-0.26, 0.272, 0.242]], MAIL)
	# 前後垂下的破布條，長短不一
	for q in [[-0.15, 0.40, D_RED], [-0.05, 0.50, RED_D], [0.06, 0.44, D_RED], [0.15, 0.36, OCHRE]]:
		_box(hips, "Skirt", Vector3(0.095, q[1], 0.02), Vector3(q[0], 0.02 - q[1] * 0.5, 0.245 - absf(q[0]) * 0.25), q[2], Vector3(-9, 0, q[0] * 30.0))
	_belt(hips, Vector2(0.230, 0.200), LEATHER_D)
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Sleeve", [[0.05, 0.08, 0.08], [0.0, 0.118, 0.118], [-0.17, 0.11, 0.11]], MAIL)
		_loft(_j(root, "Knee" + s), "BootFur", [[0.05, 0.10, 0.11], [-0.01, 0.135, 0.145], [-0.08, 0.10, 0.11]], WOLF_BLACK)
	_pelt_cape(spine, -0.46, WOLF_BLACK, WOLF_BLACK.darkened(0.35))
	_mantle(spine, Vector2(0.31, 0.22), 0.40, 0.21, WOLF_BLACK.lightened(0.06), WOLF_BLACK.darkened(0.3))


## 粗布頭帶、短鬍（部族戰士）
static func helm_headband(root: Node3D) -> void:
	var head := _face(root, HAIR_B, 1)
	_loft(head, "Hair", [[0.325, 0.02, 0.02, -0.01], [0.30, 0.09, 0.095, -0.01], [0.24, 0.138, 0.143, -0.01], [0.18, 0.146, 0.15, -0.01]], HAIR_B)
	_loft(head, "TeamBand", [[0.255, 0.142, 0.147], [0.205, 0.152, 0.158]], TEAM)


## 護鼻圓盔、鐵條十字箍、長髮長鬍（劍盾戰士、重裝投矛兵）
static func helm_nasal(root: Node3D) -> void:
	var head := _face(root, D_BEARD, 2)
	_loft(head, "MetalCone", [[0.44, 0.015, 0.015], [0.39, 0.075, 0.08], [0.30, 0.138, 0.144], [0.20, 0.158, 0.163]], D_IRON)
	_loft(head, "MetalBrow", [[0.235, 0.160, 0.166], [0.185, 0.168, 0.174]], IRON_D)
	_box(head, "MetalNasal", Vector3(0.045, 0.16, 0.03), Vector3(0, 0.145, 0.168), IRON_D)
	_box(head, "MetalRidge", Vector3(0.035, 0.20, 0.035), Vector3(0, 0.325, 0.110), IRON_D, Vector3(-38, 0, 0))
	_loft(head, "TeamWrap", [[0.285, 0.150, 0.155], [0.240, 0.163, 0.168]], TEAM)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.09, 0.14, 0.03), Vector3(0.01 * k, 0.20 - 0.12 * k, -0.185 - 0.02 * k), TEAM, Vector3(12, 0, 5))


## 赭黃飾帶的全罩眼罩盔：鎖子面簾遮住下半臉與脖子，盔頂前後一道赭黃脊、盔後垂布條（精銳重裝步兵）
static func helm_gilded(root: Node3D) -> void:
	var gold := D_OCHRE.darkened(0.12)
	var head := _face(root, D_BEARD, 0)
	_loft(head, "Mail", [[0.16, 0.160, 0.168], [0.02, 0.180, 0.182], [-0.10, 0.235, 0.215]], IRON_D)
	_loft(head, "MetalSkull", [[0.42, 0.02, 0.02], [0.385, 0.09, 0.095], [0.29, 0.156, 0.162], [0.17, 0.172, 0.178]], D_IRON)
	_loft(head, "MetalBand", [[0.235, 0.174, 0.180], [0.180, 0.180, 0.187]], gold)
	_box(head, "MetalSpectacle", Vector3(0.25, 0.11, 0.03), Vector3(0, 0.135, 0.170), D_IRON)
	_box(head, "MetalNasal", Vector3(0.05, 0.17, 0.03), Vector3(0, 0.115, 0.190), gold)
	for s in [1.0, -1.0]:
		_box(head, "EyeHole", Vector3(0.065, 0.045, 0.02), Vector3(0.063 * s, 0.135, 0.187), DARK)
	for k in 5:
		var a := lerpf(-0.9, 1.0, k / 4.0)
		_box(head, "MetalRidge", Vector3(0.045, 0.055, 0.10), Vector3(0, 0.25 + 0.175 * cos(a), -0.175 * sin(a)), gold, Vector3(-rad_to_deg(a), 0, 0))
	_loft(head, "TeamWrap", [[0.285, 0.160, 0.166], [0.238, 0.176, 0.182]], TEAM)
	for k in 3:
		_box(head, "TeamTail", Vector3(0.10, 0.13, 0.03), Vector3(0.02 * k, 0.20 - 0.11 * k, -0.205 - 0.025 * k), TEAM, Vector3(14, 0, 6))


## 狼頭：尖立的耳朵、往前伸的吻、露出的牙，後面的皮垂到肩膀。c = 毛色、cd = 深色、up、back = 整個墊高、往後挪多少，snout = 吻部長度倍率（底下有面盔時，臉才露得出來）
static func _wolf_head(head: Node3D, c: Color, cd: Color, up := 0.0, back := 0.0, snout := 1.0) -> void:
	var o := Vector3(0, up, -back)
	_ball(head, "Pelt", Vector3(0.40, 0.27, 0.42), Vector3(0, 0.30, -0.05) + o, c)
	_loft(head, "Pelt", [[0.28 + up, 0.175, 0.18, -0.02], [0.10, 0.20, 0.19, -0.03], [-0.06, 0.24, 0.20, -0.04]], cd, Vector2(1.0, TAU - 1.0))
	_ball(head, "Pelt", Vector3(0.20, 0.13, 0.34 * snout), Vector3(0, 0.285, 0.02 + 0.17 * snout) + o, c.lightened(0.22))
	_box(head, "Nose", Vector3(0.09, 0.06, 0.06), Vector3(0, 0.305, 0.02 + 0.33 * snout) + o, DARK)
	for m in [1.0, -1.0]:
		_cyl(head, "PeltEar", 0.006, 0.092, 0.18, Vector3(0.140 * m, 0.450, -0.05) + o, cd, Vector3(-10, 0, -20 * m))
		_cyl(head, "PeltEar", 0.004, 0.055, 0.12, Vector3(0.140 * m, 0.435, 0.005) + o, c.lightened(0.2), Vector3(-10, 0, -20 * m))
		_box(head, "Eye", Vector3(0.045, 0.030, 0.04), Vector3(0.080 * m, 0.355, 0.130) + o, D_OCHRE)
		_box(head, "Tooth", Vector3(0.024, 0.055, 0.024), Vector3(0.055 * m, 0.205, 0.02 + 0.265 * snout) + o, D_BONE)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.10, 0.14, 0.03), Vector3(0, 0.20 - 0.12 * k, -0.24 - 0.02 * k), TEAM, Vector3(10, 0, 0))


## 狼頭罩直接戴在頭上，露出臉與鬍子（狂戰士）
static func helm_wolf(root: Node3D) -> void:
	_wolf_head(_face(root, HAIR_B, 2), WOLF_GREY, WOLF_GREY.darkened(0.35))


## 黑狼頭、鐵護面：眼睛露出來，眼睛以下到脖子用一塊往前凸的亮鐵甲遮住；黑毛裡只有這塊是亮的，遠處也看得出來（精銳狂戰士；Leo 2026-12-23）
static func helm_wolf_mask(root: Node3D) -> void:
	var head := _j(root, "Head")
	# 眼睛比一般人高一點、大一點，狼吻壓到眉毛，臉只剩一條；膚色用曬黑的，才不會在黑毛裡白成一塊
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), TAN.darkened(0.12))
	for s in [1.0, -1.0]:
		_box(head, "Eye", Vector3(0.045, 0.045, 0.03), Vector3(0.060 * s, 0.168, 0.127), DARK)
	_loft(head, "MetalMask", [[0.145, 0.150, 0.160], [0.09, 0.158, 0.200], [0.0, 0.155, 0.225], [-0.10, 0.160, 0.215]], Color(0.47, 0.50, 0.57), Vector2(-1.5, 1.5))
	_loft(head, "MetalBrow", [[0.158, 0.150, 0.164], [0.126, 0.158, 0.192]], IRON_D, Vector2(-1.5, 1.5))
	_box(head, "MetalRidge", Vector3(0.045, 0.17, 0.03), Vector3(0, 0.030, 0.218), STEEL)
	for s in [1.0, -1.0]:
		for y in [0.055, -0.005]:
			_box(head, "Breath", Vector3(0.055, 0.022, 0.03), Vector3(0.075 * s, y, 0.196), DARK)
	_wolf_head(head, WOLF_BLACK, WOLF_BLACK.darkened(0.35), -0.03, 0.085, 0.48)


# ---------------------------------------------------------------------------
# 投射線
# ---------------------------------------------------------------------------
## 淺色粗麻布衣、赭黃滾邊、交叉皮帶、麻布綁手（部族投射兵；2027-01-02 Leo 從光著上身改成布衣，顏色比部族戰士的短衣淺）
static func armor_linen_tunic(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": LINEN, "fore": HEMP, "fore_n": "Wrap", "glove": TAN, "thigh": HEMP_D, "shin": HEMP_D, "boot": LEATHER_D, "w": 0.98})
	_wraps(root, HEMP)
	_loft(spine, "Tunic", [[0.48, 0.12, 0.11], [0.41, 0.20, 0.145], [0.24, 0.205, 0.168], [0.0, 0.178, 0.152]], LINEN)
	_loft(spine, "TunicHem", [[0.50, 0.115, 0.105], [0.455, 0.155, 0.13]], OCHRE)
	for m in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.055, 0.56, 0.355), Vector3(0, 0.21, 0), LEATHER, Vector3(0, 0, 33 * m))
	_loft(hips, "Tunic", [[0.06, 0.178, 0.153], [-0.24, 0.245, 0.215]], LINEN)
	_loft(hips, "TunicHem", [[-0.20, 0.240, 0.210], [-0.27, 0.252, 0.222]], OCHRE)
	_belt(hips, Vector2(0.190, 0.164))
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Tunic", [[0.05, 0.07, 0.07], [0.0, 0.10, 0.10], [-0.18, 0.09, 0.09]], LINEN)
	_sash(root, 0.20)


## 赭黃襯墊短衣、皮護肩（投矛兵）
static func armor_padded_ochre(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": OCHRE, "fore": LEATHER, "glove": LEATHER_D, "thigh": HEMP_D, "shin": HEMP_D, "boot": LEATHER_D, "w": 1.02})
	_wraps(root, LEATHER)
	_loft(spine, "Coat", [[0.48, 0.12, 0.11], [0.41, 0.205, 0.15], [0.22, 0.212, 0.175], [0.0, 0.19, 0.162]], OCHRE)
	for y in [0.12, 0.25, 0.37]:
		_loft(spine, "Seam", [[y, 0.216, 0.180], [y - 0.022, 0.216, 0.180]], OCHRE.darkened(0.35))
	_loft(hips, "Coat", [[0.05, 0.188, 0.162], [-0.27, 0.255, 0.225]], OCHRE)
	_loft(hips, "TunicHem", [[-0.23, 0.253, 0.223], [-0.30, 0.265, 0.235]], RED_D)
	_box(spine, "Strap", Vector3(0.06, 0.58, 0.375), Vector3(0, 0.21, 0), LEATHER_D, Vector3(0, 0, -33))
	_belt(hips, Vector2(0.200, 0.172))
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "Pad", Vector3(0.22, 0.16, 0.24), Vector3(0, 0.03, 0), LEATHER)
	_sash(root, 0.21)


## 長鎖子甲、交叉皮帶、暗紅底襬、赭黃長褲（重裝投矛兵、精銳弓箭手；照五國遠程兵概念圖）
static func armor_mail_long(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": RED_D, "fore": LEATHER, "glove": LEATHER_D, "thigh": OCHRE, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.08})
	_wraps(root, HEMP)
	_loft(spine, "Mail", [[0.48, 0.12, 0.11], [0.41, 0.22, 0.155], [0.22, 0.228, 0.182], [0.0, 0.205, 0.172]], MAIL)
	for m in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.06, 0.60, 0.385), Vector3(0, 0.21, 0), LEATHER, Vector3(0, 0, 33 * m))
	_loft(hips, "Tunic", [[0.0, 0.19, 0.165], [-0.40, 0.278, 0.248]], D_RED)
	_loft(hips, "Mail", [[0.04, 0.21, 0.182], [-0.31, 0.272, 0.242]], MAIL)
	_belt(hips, Vector2(0.220, 0.190))
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Sleeve", [[0.05, 0.078, 0.078], [0.0, 0.112, 0.112], [-0.20, 0.102, 0.102]], MAIL)
	_sash(root, 0.225)


## 暗紅短衣、皮背心（弓箭手）
static func armor_red_tunic(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": D_RED, "fore": LEATHER, "glove": LEATHER_D, "thigh": HEMP_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.0})
	_wraps(root, HEMP_D)
	_loft(spine, "Pad", [[0.47, 0.13, 0.12], [0.41, 0.198, 0.148], [0.22, 0.205, 0.172], [0.0, 0.182, 0.156]], LEATHER)
	_box(spine, "Strap", Vector3(0.05, 0.40, 0.02), Vector3(0, 0.22, 0.172), LEATHER_D, Vector3(-4, 0, 0))
	_loft(hips, "Tunic", [[0.05, 0.18, 0.156], [-0.30, 0.255, 0.225]], D_RED)
	_loft(hips, "TunicHem", [[-0.26, 0.252, 0.222], [-0.33, 0.265, 0.235]], OCHRE)
	_belt(hips, Vector2(0.193, 0.167), LEATHER_D)
	_loft(spine, "Scarf", [[0.56, 0.12, 0.12], [0.49, 0.21, 0.17], [0.38, 0.245, 0.19]], HOOD)
	_sash(root, 0.205)


## 鎖子甲外套鐵片背心、一圈獸皮披肩、暗紅長襬（2027-01-02 前的精銳弓箭手；現在只有舊存檔的毛皮射手甲用）
static func armor_fur_archer(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": D_RED, "fore": D_IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": HEMP_D, "shin": LEATHER, "boot": LEATHER_D, "w": 1.05})
	_wraps(root, LEATHER_D)
	_lames(spine, "MetalScale", [0.40, 0.200, 0.150], [0.0, 0.205, 0.172], 5, D_IRON, IRON_D)
	_loft(hips, "Tunic", [[0.05, 0.185, 0.16], [-0.42, 0.28, 0.25]], D_RED)
	_loft(hips, "TunicHem", [[-0.38, 0.278, 0.248], [-0.45, 0.29, 0.26]], OCHRE)
	_loft(hips, "Mail", [[0.04, 0.205, 0.178], [-0.16, 0.24, 0.21]], MAIL)
	_belt(hips, Vector2(0.217, 0.186))
	_mantle(spine, Vector2(0.24, 0.175), 0.43, 0.155, D_PELT, D_PELT_D)
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[0.04, 0.09, 0.10], [-0.02, 0.118, 0.128], [-0.08, 0.10, 0.11]], D_PELT)
	_sash(root, 0.22)


## 背後斜背一袋投矛（投射線共用）
static func javelins_back(root: Node3D) -> void:
	var q := ProceduralRigs._joint(_j(root, "Spine"), "JavelinCase", Vector3(-0.06, 0.20, -0.245))
	q.rotation_degrees = Vector3(0, 0, 24)
	_cyl(q, "Pad", 0.085, 0.070, 0.46, Vector3(0, -0.06, 0), LEATHER_D)
	_cyl(q, "PadRim", 0.092, 0.092, 0.05, Vector3(0, 0.15, 0), LEATHER)
	for k in 4:
		var at := Vector3(0.045 * cos(k * 1.6), 0.36 + 0.03 * (k % 2), 0.045 * sin(k * 1.6))
		_cyl(q, "Haft", 0.014, 0.014, 0.44, at, WOOD)
		_cyl(q, "MetalTip", 0.004, 0.026, 0.12, at + Vector3(0, 0.27, 0), D_IRON)


static func quiver_red(root: Node3D) -> void:
	_quiver(root, RED_D, 0.46, D_BONE)


## 披散的麥色長髮，額頭綁細布條，沒有盔（部族投射兵）
static func helm_loose_hair(root: Node3D) -> void:
	var head := _face(root, HAIR_Y, 1)
	_loft(head, "Hair", [[0.325, 0.02, 0.02, -0.01], [0.30, 0.09, 0.095, -0.01], [0.24, 0.140, 0.145, -0.01], [0.17, 0.150, 0.155, -0.01]], HAIR_Y)
	_ball(head, "Hair", Vector3(0.26, 0.30, 0.13), Vector3(0, 0.0, -0.13), HAIR_Y)
	_loft(head, "TeamBand", [[0.245, 0.146, 0.151], [0.210, 0.154, 0.159]], TEAM)


## 硬皮圓帽、鐵箍（投矛兵）
static func helm_leather_cap(root: Node3D) -> void:
	var head := _face(root, HAIR_B, 1)
	_loft(head, "Pad", [[0.385, 0.02, 0.02], [0.36, 0.085, 0.09], [0.28, 0.146, 0.151], [0.19, 0.158, 0.163]], LEATHER)
	_loft(head, "MetalBrow", [[0.225, 0.160, 0.166], [0.185, 0.166, 0.172]], D_IRON)
	_box(head, "MetalRidge", Vector3(0.035, 0.03, 0.27), Vector3(0, 0.375, 0), D_IRON)
	_loft(head, "TeamWrap", [[0.275, 0.149, 0.154], [0.235, 0.160, 0.165]], TEAM)


## 苔綠灰的粗布兜帽（弓箭手）
static func helm_moss_hood(root: Node3D) -> void:
	var head := _face(root, D_BEARD, 1)
	_loft(head, "Scarf", [[0.42, 0.03, 0.03, -0.06], [0.37, 0.105, 0.11, -0.03], [0.29, 0.155, 0.16, -0.01], [0.225, 0.165, 0.168]], HOOD)
	_loft(head, "Scarf", [[0.23, 0.165, 0.168], [0.08, 0.178, 0.172, -0.01], [-0.07, 0.20, 0.175, -0.02]], HOOD, Vector2(0.80, TAU - 0.80))
	_loft(head, "TeamBand", [[0.335, 0.138, 0.143], [0.295, 0.158, 0.163]], TEAM)


## 暗紅兜帽外面壓一頂鐵盔、毛邊（精銳弓箭手）
static func helm_fur_hood(root: Node3D) -> void:
	var head := _face(root, D_BEARD, 1)
	_loft(head, "Scarf", [[0.23, 0.165, 0.168], [0.08, 0.180, 0.174, -0.01], [-0.07, 0.205, 0.18, -0.02]], D_RED, Vector2(0.80, TAU - 0.80))
	_loft(head, "MetalCone", [[0.43, 0.015, 0.015], [0.385, 0.078, 0.082], [0.30, 0.142, 0.147], [0.22, 0.160, 0.165]], D_IRON)
	for k in 10:
		var a := TAU * k / 10.0
		_ball(head, "Fur", Vector3(0.085, 0.075, 0.08), Vector3(sin(a) * 0.162, 0.225, cos(a) * 0.167), D_PELT if k % 2 == 0 else D_PELT_D)
	for k in 3:
		_ball(head, "TeamStreamer", Vector3(0.10, 0.13, 0.08), Vector3(0, 0.40 - 0.09 * k, -0.08 - 0.055 * k), TEAM)


# ---------------------------------------------------------------------------
# 騎兵線：下襬只到大腿，騎馬時不會插進馬背
# ---------------------------------------------------------------------------
## 獸皮背心、光膀子、皮褲（部族騎手）
static func armor_hide_vest(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": TAN, "fore": LEATHER, "glove": TAN, "thigh": OCHRE, "shin": LEATHER_D, "boot": LEATHER_D, "w": 0.98})
	_loft(spine, "Pelt", [[0.48, 0.13, 0.12], [0.41, 0.21, 0.155], [0.22, 0.215, 0.18], [0.0, 0.19, 0.165]], D_PELT)
	_box(spine, "Chest", Vector3(0.10, 0.26, 0.03), Vector3(0, 0.32, 0.158), TAN, Vector3(-6, 0, 0))
	_loft(hips, "Tunic", [[0.06, 0.176, 0.152], [-0.20, 0.24, 0.21]], HEMP)
	_loft(hips, "Pelt", [[0.06, 0.186, 0.162], [-0.08, 0.222, 0.192]], D_PELT)
	_belt(hips, Vector2(0.200, 0.174))
	for m in [1.0, -1.0]:
		for k in 3:
			_ball(spine, "Pelt", Vector3(0.12, 0.13, 0.12), Vector3(0.205 * m, 0.45 - 0.015 * k, 0.09 - 0.09 * k), D_PELT_D if k % 2 == 0 else D_PELT)
	_sash(root, 0.20)


## 鎖子甲、暗紅短衣下襬、暗紅短斗篷與獸皮披肩（貴族騎兵；2027-01-02 Leo 從皮甲改成鎖子甲）
static func armor_mail_rider(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": MAIL, "fore": LEATHER, "glove": LEATHER_D, "thigh": HEMP_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.05})
	_loft(spine, "Mail", [[0.48, 0.12, 0.11], [0.41, 0.212, 0.152], [0.22, 0.218, 0.178], [0.0, 0.198, 0.168]], MAIL)
	_loft(hips, "Tunic", [[0.0, 0.185, 0.16], [-0.27, 0.268, 0.238]], D_RED)
	_loft(hips, "TunicHem", [[-0.23, 0.262, 0.232], [-0.30, 0.275, 0.245]], OCHRE)
	_loft(hips, "Mail", [[0.05, 0.202, 0.174], [-0.18, 0.258, 0.228]], MAIL)
	_belt(hips, Vector2(0.216, 0.186))
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Sleeve", [[0.05, 0.078, 0.078], [0.0, 0.110, 0.110], [-0.20, 0.100, 0.100]], MAIL)
	var back := Vector2(1.85, TAU - 1.85)
	_loft(spine, "Cape", [[0.46, 0.23, 0.16], [0.20, 0.28, 0.235, -0.03], [-0.10, 0.33, 0.31, -0.08]], RED_D, back, 16)
	_loft(spine, "CapeEdge", [[-0.07, 0.334, 0.314, -0.08], [-0.14, 0.345, 0.325, -0.09]], OCHRE, back, 16)
	_box(spine, "TeamSash", Vector3(0.13, 0.30, 0.03), Vector3(0, 0.06, -0.31), TEAM, Vector3(9, 0, 0))
	_mantle(spine, Vector2(0.215, 0.158), 0.45, 0.13, D_PELT, D_PELT_D)


## 皮甲片背心、暗紅短衣、單肩暗紅短斗篷（2027-01-02 前的騎兵；現在只有舊存檔的騎手皮甲用）
static func armor_leather_rider(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": D_RED, "fore": LEATHER, "glove": LEATHER_D, "thigh": HEMP_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.02})
	_lames(spine, "PadPlates", [0.43, 0.192, 0.146], [0.0, 0.200, 0.170], 5, LEATHER, LEATHER_D)
	_loft(hips, "Tunic", [[0.05, 0.182, 0.158], [-0.22, 0.25, 0.22]], D_RED)
	_loft(hips, "TunicHem", [[-0.18, 0.247, 0.217], [-0.25, 0.26, 0.23]], OCHRE)
	_belt(hips, Vector2(0.212, 0.182))
	var back := Vector2(1.85, TAU - 1.85)
	_loft(spine, "Cape", [[0.46, 0.23, 0.16], [0.20, 0.28, 0.235, -0.03], [-0.10, 0.33, 0.31, -0.08]], RED_D, back, 16)
	_loft(spine, "CapeEdge", [[-0.07, 0.334, 0.314, -0.08], [-0.14, 0.345, 0.325, -0.09]], OCHRE, back, 16)
	_box(spine, "TeamSash", Vector3(0.13, 0.30, 0.03), Vector3(0, 0.06, -0.31), TEAM, Vector3(9, 0, 0))
	_mantle(spine, Vector2(0.21, 0.155), 0.45, 0.13, D_PELT, D_PELT_D)


## 兩側剃短、頭頂束起的褐髮（部族騎手）
static func helm_topknot(root: Node3D) -> void:
	var head := _face(root, HAIR_B, 1)
	_loft(head, "Hair", [[0.295, 0.02, 0.02, -0.01], [0.275, 0.085, 0.09, -0.01], [0.23, 0.130, 0.135, -0.01], [0.18, 0.140, 0.145, -0.01]], HAIR_B)
	_loft(head, "TeamBand", [[0.250, 0.132, 0.137], [0.205, 0.146, 0.151]], TEAM)
	_ball(head, "Hair", Vector3(0.10, 0.10, 0.10), Vector3(0, 0.315, -0.08), HAIR_B)
	for k in 3:
		_ball(head, "Hair", Vector3(0.09, 0.14, 0.09), Vector3(0, 0.28 - 0.10 * k, -0.15 - 0.03 * k), HAIR_B)


## 尖圓盔、護頰、盔頂一束馬尾（部族輕騎兵）
static func helm_horsetail(root: Node3D) -> void:
	var head := _face(root, HAIR_Y, 1)
	_loft(head, "MetalCone", [[0.44, 0.015, 0.015], [0.39, 0.075, 0.08], [0.30, 0.138, 0.144], [0.20, 0.158, 0.163]], D_IRON)
	_loft(head, "MetalBrow", [[0.235, 0.160, 0.166], [0.185, 0.168, 0.174]], D_OCHRE.darkened(0.25))
	for m in [1.0, -1.0]:
		_box(head, "Pad", Vector3(0.03, 0.17, 0.11), Vector3(0.150 * m, 0.09, 0.03), LEATHER)
	for k in 4:
		_ball(head, "TeamStreamer", Vector3(0.09, 0.13, 0.09), Vector3(0, 0.46 - 0.09 * k, -0.04 - 0.055 * k), TEAM)


# ---------------------------------------------------------------------------
# 盾：都是圓盾，靠大小、顏色與圖案分階
# ---------------------------------------------------------------------------
static func _round(root: Node3D, r: float, rim: Color, face: Color, rim_n := "MetalRim") -> Node3D:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(r * 0.94, r * 0.94, -0.02), WOOD, "shield", 0.015, 0.02)
	_slab(mt, rim_n, _oval(r, r, -0.02), rim, "shield", 0.03, 0.035)
	_slab(mt, "Face", _oval(r * 0.88, r * 0.88, -0.02), face, "shield", 0.045, 0.035)
	return mt


## 蒙獸皮的小圓盾、骨白盾臍（部族兵）
static func shield_hide(root: Node3D) -> void:
	var mt := _round(root, 0.28, LEATHER_D, HEMP, "Rim")
	for q in [[-0.10, 0.08, 0.13], [0.09, -0.12, 0.15], [0.05, 0.10, 0.09]]:
		_ball(mt, "Pelt", Vector3(0.02, q[2], q[2] * 1.3), Vector3(0.078, q[0], q[1]), D_PELT)
	_slab(mt, "Boss", _oval(0.065, 0.065, -0.02), D_BONE, "shield", 0.085, 0.05)
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.08), Vector3(0.082, 0, 0.15), TEAM)


static func _sector(r: float, a0: float, a1: float) -> Array:
	var o := [[0.0, -0.02]]
	for i in 7:
		var a := lerpf(a0, a1, i / 6.0)
		o.append([cos(a) * r, sin(a) * r - 0.02])
	return o


## 紅黃兩半的小圓盾（投矛兵、弓箭手）
static func shield_halves(root: Node3D) -> void:
	var mt := _round(root, 0.29, IRON_D, D_RED)
	_slab(mt, "Face", _sector(0.255, 0.0, PI), OCHRE, "shield", 0.070, 0.012)
	_slab(mt, "MetalBoss", _oval(0.07, 0.07, -0.02), D_IRON, "shield", 0.090, 0.05)
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.08), Vector3(0.092, 0, 0.15), TEAM)


## 紅黃四分的大圓盾、鐵邊鐵臍（劍盾戰士、重裝投矛兵；照概念圖）
static func shield_quartered(root: Node3D) -> void:
	var mt := _round(root, 0.35, IRON_D, D_RED)
	for a in [0.25 * PI, 1.25 * PI]:
		_slab(mt, "Face", _sector(0.308, a, a + PI * 0.5), OCHRE, "shield", 0.070, 0.012)
	_slab(mt, "MetalBoss", _oval(0.085, 0.085, -0.02), D_IRON, "shield", 0.092, 0.055)
	_box(mt, "TeamBand", Vector3(0.025, 0.34, 0.09), Vector3(0.094, 0, 0.20), TEAM)


## 旋臂紋的圓盾：暗紅底、骨白彎條（精銳弓箭手、輕騎兵）
static func shield_spiral(root: Node3D) -> void:
	var mt := _round(root, 0.30, D_IRON, RED_D)
	for k in 4:
		var a := TAU * k / 4.0
		_box(mt, "Arm", Vector3(0.02, 0.055, 0.15), Vector3(0.080, sin(a) * 0.12, cos(a) * 0.12 - 0.02), D_BONE, Vector3(-rad_to_deg(a) - 28.0, 0, 0))
	_slab(mt, "MetalBoss", _oval(0.07, 0.07, -0.02), D_IRON, "shield", 0.090, 0.05)
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.08), Vector3(0.092, 0, 0.17), TEAM)


## 狼皮蒙面、三道爪痕的小圓盾（狂戰士）
static func shield_wolf(root: Node3D) -> void:
	var mt := _round(root, 0.29, IRON_D, WOLF_D)
	for y in [-0.10, 0.0, 0.10]:
		_box(mt, "Claw", Vector3(0.02, 0.035, 0.28), Vector3(0.082, y, -0.04), D_RED.lightened(0.1), Vector3(22, 0, 0))
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.08), Vector3(0.082, 0, 0.17), TEAM)


## 最大的圓盾：黑紅底、放射狀鐵條、整圈鐵邊與鉚釘（精銳重裝步兵）
static func shield_iron_round(root: Node3D) -> void:
	var mt := _round(root, 0.41, D_IRON, RED_D)
	for k in 4:
		_box(mt, "MetalBar", Vector3(0.022, 0.055, 0.70), Vector3(0.082, 0, -0.02), D_IRON, Vector3(45.0 * k + 22.5, 0, 0))
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		_ball(mt, "MetalStud", Vector3(0.04, 0.06, 0.06), Vector3(0.075, sin(a) * 0.375, cos(a) * 0.375 - 0.02), D_OCHRE.darkened(0.15))
	_slab(mt, "MetalBoss", _oval(0.12, 0.12, -0.02), D_OCHRE.darkened(0.2), "shield", 0.094, 0.07)
	_box(mt, "TeamBand", Vector3(0.025, 0.40, 0.10), Vector3(0.098, 0, 0.24), TEAM)


# ---------------------------------------------------------------------------
# 兵器
# ---------------------------------------------------------------------------
## 單刃短刀：直背、斜切的刀尖（部族兵）
static func weapon_seax(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.022, 0.022, 0.17, Vector3(0, -0.02, 0), D_BONE)
	_box(w, "MetalGuard", Vector3(0.09, 0.03, 0.05), Vector3(0, 0.075, 0), D_IRON)
	_slab(w, "MetalBlade", [[-0.035, 0.09], [0.038, 0.09], [0.042, 0.58], [-0.035, 0.74]], BLADE, "blade", 0.0, 0.012)


## 寬刃直劍：三瓣劍首、赭黃護手（中高階）
static func weapon_viking_sword(root: Node3D) -> void:
	var gold := D_OCHRE.darkened(0.15)
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.15, Vector3(0, -0.02, 0), RED_D)
	_box(w, "MetalGuard", Vector3(0.15, 0.045, 0.055), Vector3(0, 0.07, 0), gold)
	for q in [[0.0, -0.13, 0.08], [0.045, -0.115, 0.05], [-0.045, -0.115, 0.05]]:
		_ball(w, "MetalPommel", Vector3(q[2], q[2], 0.05), Vector3(q[0], q[1], 0), gold)
	_slab(w, "MetalBlade", [[-0.05, 0.09], [0.05, 0.09], [0.042, 0.76], [0.0, 0.87], [-0.042, 0.76]], BLADE, "blade", 0.0, 0.012)


## 雙刃大斧（精銳狂戰士；照概念圖第 2 張）。名字用 AxeTS__，跟其他武器分成不同圖層；長度同通用的雙手斧
static func weapon_double_axe(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeTS__Haft", 0.026, 0.028, 1.26, Vector3(0, 0.27, 0), WOOD)
	for y in [-0.18, 0.10]:
		_cyl(w, "AxeTS__Wrap", 0.034, 0.034, 0.16, Vector3(0, y, 0), LEATHER_D)
	_box(w, "AxeTS__MetalCheek", Vector3(0.12, 0.13, 0.07), Vector3(0, 0.78, 0), D_IRON)
	for m in [1.0, -1.0]:
		_slab(w, "AxeTS__MetalBlade", [[0.04 * m, 0.83], [0.17 * m, 0.93], [0.27 * m, 1.01], [0.315 * m, 0.78], [0.27 * m, 0.55], [0.17 * m, 0.63], [0.04 * m, 0.73]], BLADE, "blade", 0.0, 0.020)
	_cyl(w, "AxeTS__MetalTip", 0.005, 0.03, 0.14, Vector3(0, 0.95, 0), D_IRON)
