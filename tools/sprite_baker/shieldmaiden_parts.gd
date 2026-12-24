class_name ShieldmaidenParts
extends NationRigs
## D 國盾女（2026-12-24）：希格麗德私兵裡的三階重裝步兵，三種外觀混著站。格式同 nation_parts_a.gd，外型名稱開頭 s_。
## 共同點：鎖子甲、皮件、垂到胸前的兩條辮子、鐵灰底配暗紅幾何紋的大圓盾；差別在頭、肩膀、盾紋與武器。
## 頭、辮子、盾面都做成可換顏色與紋樣的零件，D 國的女性領主可以直接拿去用。
## 設計依據：Leo 2026-12-25 的盾女設定與概念圖（只當參考），配色改用 D 國的鐵灰、暗紅、赭黃；盾紋是折帶、扇形、鋸齒三種基本幾何形。

const SETS := {
	"s_maiden_axe": ["body_female", "armor_maiden_mail", "helm_maiden_nasal", "shield_maiden_bands", "weapon_bearded_axe"],
	"s_maiden_sword": ["body_female", "armor_maiden_lamellar", "head_maiden_band", "shield_maiden_quarters", "weapon_viking_sword"],
	"s_maiden_mask": ["body_female", "armor_maiden_scarf", "helm_maiden_spectacle", "shield_maiden_teeth", "weapon_bearded_axe"],
}

const HAIR_DARK := Color(0.13, 0.085, 0.06)
const HAIR_GOLD := Color(0.55, 0.38, 0.17)
const HAIR_RED := Color(0.42, 0.17, 0.07)
const WOOL := Color(0.20, 0.19, 0.19)            # 炭灰羊毛：代替概念圖的藍布
const SHIELD_IRON := Color(0.34, 0.345, 0.365)    # 盾面的鐵灰漆：比鐵邊暗、比暗紅亮
const SHIELD_RED := Color(0.42, 0.075, 0.07)


# ---------------------------------------------------------------------------
# 共用
# ---------------------------------------------------------------------------
## 兩條辮子：從耳下垂到胸前。z = 胸甲多厚（辮子要浮在甲面上）
static func _long_braids(root: Node3D, hair: Color, z := 0.205, count := 4) -> void:
	var spine := _j(root, "Spine")
	for s in [1.0, -1.0]:
		_ball(_j(root, "Head"), "Hair", Vector3(0.08, 0.16, 0.09), Vector3(0.115 * s, 0.02, 0.05), hair)
		for k in count:
			_ball(spine, "Hair", Vector3(0.082, 0.115, 0.075), Vector3((0.120 - 0.006 * k) * s, 0.45 - 0.082 * k, z - 0.035 + 0.018 * mini(k, 2)), hair if k % 2 == 0 else hair.darkened(0.28))
		_ball(spine, "Wrap", Vector3(0.062, 0.05, 0.06), Vector3((0.120 - 0.006 * count) * s, 0.455 - 0.082 * count, z), D_OCHRE.darkened(0.2))


## 四肢：鎖子甲長袖、皮護臂加鐵條、綁腿、毛邊靴
static func _maiden_limbs(root: Node3D, w: float, fur: Color) -> void:
	_limbs(root, {"arm": WOOL, "fore": LEATHER, "glove": LEATHER_D, "thigh": NationPartsD.HEMP_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": w})
	NationPartsD._wraps(root, LEATHER)
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Sleeve", [[0.05, 0.078, 0.078], [0.0, 0.114, 0.114], [-0.24, 0.100, 0.100]], MAIL)
		_box(_j(root, "Elbow" + s), "MetalSplint", Vector3(0.05, 0.17, 0.03), Vector3(0, -0.12, 0.074), D_IRON)
		_loft(_j(root, "Knee" + s), "BootFur", [[-0.02, 0.100, 0.110], [-0.07, 0.132, 0.142], [-0.14, 0.104, 0.114]], fur)


## 鎖子甲長身，底下露出一截布裙
static func _maiden_mail(root: Node3D, cloth: Color, hem: Color) -> void:
	var hips := _j(root, "Hips")
	_loft(_j(root, "Spine"), "Mail", [[0.48, 0.12, 0.11], [0.41, 0.222, 0.155], [0.22, 0.228, 0.182], [0.0, 0.205, 0.172]], MAIL)
	_loft(hips, "Tunic", [[0.0, 0.19, 0.165], [-0.42, 0.288, 0.258]], cloth)
	_loft(hips, "TunicHem", [[-0.37, 0.284, 0.254], [-0.44, 0.298, 0.268]], hem)
	_loft(hips, "Mail", [[0.04, 0.210, 0.182], [-0.27, 0.270, 0.240]], MAIL)
	NationPartsD._belt(hips, Vector2(0.222, 0.192), LEATHER_D)


## 盾面底：鐵灰漆木面、粗鐵邊、八顆鉚釘、大鐵臍。先畫底，各盾再加紋樣
static func _maiden_shield(root: Node3D) -> Node3D:
	var mt := NationPartsD._round(root, 0.385, D_IRON, SHIELD_IRON)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		_ball(mt, "MetalStud", Vector3(0.035, 0.05, 0.05), Vector3(0.072, sin(a) * 0.355, cos(a) * 0.355 - 0.02), STEEL_D)
	_slab(mt, "MetalBossRim", _oval(0.125, 0.125, -0.02), NationPartsD.IRON_D, "shield", 0.088, 0.012)
	_slab(mt, "MetalBoss", _oval(0.095, 0.095, -0.02), STEEL_D, "shield", 0.096, 0.065)
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.085), Vector3(0.090, 0, 0.245), TEAM)
	return mt


# ---------------------------------------------------------------------------
# 身體
# ---------------------------------------------------------------------------
## 披肩、圍巾的領口都壓在下巴以下並露出脖子：貼著下巴的褐色或紅色，縮小後會像鬍子
## 鎖子甲、皮披肩、斜背帶、褐皮裙（持斧的盾女）
static func armor_maiden_mail(root: Node3D) -> void:
	var spine := _j(root, "Spine")
	_maiden_limbs(root, 1.08, D_PELT)
	_maiden_mail(root, LEATHER_D, LEATHER)
	_box(spine, "Strap", Vector3(0.06, 0.58, 0.385), Vector3(0, 0.20, 0), LEATHER, Vector3(0, 0, 33))
	_loft(spine, "PadMantle", [[0.475, 0.135, 0.120], [0.450, 0.205, 0.160], [0.385, 0.275, 0.200]], LEATHER_D)
	_loft(spine, "PadRim", [[0.405, 0.268, 0.196], [0.365, 0.288, 0.210]], LEATHER)
	_sash(root, 0.225)


## 鐵甲片胸甲、疊片護肩、獸皮披肩、暗紅裙（持劍的盾女：三人中最重）
static func armor_maiden_lamellar(root: Node3D) -> void:
	var spine := _j(root, "Spine")
	_maiden_limbs(root, 1.12, D_PELT_D)
	_maiden_mail(root, D_RED, NationPartsD.OCHRE.darkened(0.2))
	_lames(spine, "MetalScale", [0.42, 0.226, 0.162], [0.02, 0.222, 0.186], 5, D_IRON, NationPartsD.IRON_D)
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.03, 0.128, 0.134], [-0.18, 0.132, 0.138], 3, D_IRON, NationPartsD.IRON_D)
	NationPartsD._mantle(spine, Vector2(0.255, 0.165), 0.455, 0.150, D_PELT, D_PELT_D)
	for m in [1.0, -1.0]:
		_ball(spine, "MetalClasp", Vector3(0.085, 0.085, 0.05), Vector3(0.165 * m, 0.40, 0.205), D_IRON)
	_sash(root, 0.225)


## 鎖子甲、炭灰圍巾與腰布、交叉背帶、背後捲毯（戴眼罩盔的盾女）
static func armor_maiden_scarf(root: Node3D) -> void:
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_maiden_limbs(root, 1.08, NationPartsD.WOLF)
	_maiden_mail(root, WOOL, D_RED)
	for m in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.055, 0.58, 0.385), Vector3(0, 0.20, 0), LEATHER, Vector3(0, 0, 33 * m))
	_loft(spine, "Scarf", [[0.500, 0.120, 0.112], [0.475, 0.175, 0.150], [0.42, 0.210, 0.170]], WOOL.lightened(0.12))
	_loft(hips, "Scarf", [[0.175, 0.212, 0.184], [0.125, 0.220, 0.192]], D_RED)
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "Pad", Vector3(0.245, 0.17, 0.26), Vector3(0, 0.03, 0), LEATHER)
	_cyl(spine, "Tunic", 0.075, 0.075, 0.36, Vector3(0, 0.40, -0.245), NationPartsD.HEMP, Vector3(0, 0, 90))
	for x in [-0.10, 0.10]:
		_cyl(spine, "Strap", 0.081, 0.081, 0.035, Vector3(x, 0.40, -0.245), LEATHER_D, Vector3(0, 0, 90))
	_sash(root, 0.225)


# ---------------------------------------------------------------------------
# 頭
# ---------------------------------------------------------------------------
## 尖圓護鼻盔、鎖子護頸、深色辮子
static func helm_maiden_nasal(root: Node3D) -> void:
	var head := CivilParts._face_f(root, HAIR_DARK)
	_loft(head, "Mail", [[0.21, 0.150, 0.155, -0.005], [0.06, 0.168, 0.165, -0.02], [-0.08, 0.205, 0.180, -0.03]], NationPartsD.IRON_D, Vector2(1.0, TAU - 1.0))
	_loft(head, "MetalCone", [[0.445, 0.012, 0.012], [0.40, 0.070, 0.074], [0.31, 0.134, 0.139], [0.215, 0.154, 0.159]], D_IRON)
	_loft(head, "MetalBrow", [[0.250, 0.156, 0.162], [0.205, 0.164, 0.170]], NationPartsD.IRON_D)
	_box(head, "MetalNasal", Vector3(0.036, 0.13, 0.028), Vector3(0, 0.165, 0.160), NationPartsD.IRON_D)
	_box(head, "MetalRidge", Vector3(0.032, 0.20, 0.032), Vector3(0, 0.335, 0.106), NationPartsD.IRON_D, Vector3(-38, 0, 0))
	_team_tail(head)
	_long_braids(root, HAIR_DARK, 0.222)


## 眼罩圓盔、紅褐辮子
static func helm_maiden_spectacle(root: Node3D) -> void:
	var head := CivilParts._face_f(root, HAIR_RED)
	_loft(head, "Hair", [[0.10, 0.140, 0.145, -0.02], [-0.06, 0.150, 0.140, -0.04]], HAIR_RED, Vector2(1.2, TAU - 1.2))
	_loft(head, "MetalSkull", [[0.405, 0.02, 0.02], [0.375, 0.085, 0.09], [0.29, 0.145, 0.150], [0.200, 0.157, 0.162]], STEEL_D)
	_loft(head, "MetalBand", [[0.245, 0.160, 0.166], [0.195, 0.166, 0.172]], D_OCHRE.darkened(0.25))
	_box(head, "MetalSpectacle", Vector3(0.200, 0.075, 0.028), Vector3(0, 0.152, 0.138), D_IRON)
	for s in [1.0, -1.0]:
		_box(head, "EyeHole", Vector3(0.056, 0.040, 0.02), Vector3(0.051 * s, 0.150, 0.150), DARK)
	for k in 5:
		var a := lerpf(-0.95, 1.0, k / 4.0)
		_box(head, "MetalRidge", Vector3(0.038, 0.045, 0.09), Vector3(0, 0.245 + 0.160 * cos(a), -0.155 * sin(a)), D_OCHRE.darkened(0.25), Vector3(-rad_to_deg(a), 0, 0))
	_team_tail(head)
	_long_braids(root, HAIR_RED, 0.222)


## 不戴盔：皮額帶、往後梳的麥金色頭髮、兩條辮子
static func head_maiden_band(root: Node3D) -> void:
	var head := CivilParts._face_f(root, HAIR_GOLD)
	_loft(head, "Hair", [[0.337, 0.001, 0.001, -0.02], [0.315, 0.095, 0.10, -0.02], [0.24, 0.142, 0.143, -0.015]], HAIR_GOLD)
	_ball(head, "Hair", Vector3(0.20, 0.24, 0.13), Vector3(0, 0.10, -0.115), HAIR_GOLD.darkened(0.15))
	_loft(head, "Strap", [[0.268, 0.144, 0.146, -0.012], [0.228, 0.150, 0.152, -0.012]], LEATHER)
	for k in 3:
		_ball(head, "MetalStud", Vector3(0.03, 0.03, 0.02), Vector3(0.06 * (k - 1), 0.248, 0.136 - 0.012 * absi(k - 1)), D_OCHRE)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.09, 0.14, 0.03), Vector3(0.01 * k, 0.17 - 0.12 * k, -0.205 - 0.015 * k), TEAM, Vector3(10, 0, 5))
	_long_braids(root, HAIR_GOLD, 0.235)


## 盔後垂下的識別布條
static func _team_tail(head: Node3D) -> void:
	_loft(head, "TeamWrap", [[0.290, 0.146, 0.151], [0.250, 0.158, 0.163]], TEAM)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.09, 0.14, 0.03), Vector3(0.01 * k, 0.21 - 0.12 * k, -0.185 - 0.02 * k), TEAM, Vector3(12, 0, 5))


# ---------------------------------------------------------------------------
# 盾：同樣的鐵灰底、鐵邊、大盾臍，紋樣不同
# ---------------------------------------------------------------------------
## 折帶紋：左右各兩道往中間折的暗紅粗帶
static func shield_maiden_bands(root: Node3D) -> void:
	var mt := _maiden_shield(root)
	for m in [1.0, -1.0]:
		for y in [0.115, 0.235]:
			var l := 0.24 if y < 0.2 else 0.16
			for u in [1.0, -1.0]:
				_box(mt, "FaceMark", Vector3(0.018, 0.075, l), Vector3(0.076, (y + l * 0.22) * m, (l * 0.40) * u - 0.02), SHIELD_RED, Vector3(-30.0 * u * m, 0, 0))


## 扇形紋：四塊暗紅扇形，中間壓一道鐵十字箍
static func shield_maiden_quarters(root: Node3D) -> void:
	var mt := _maiden_shield(root)
	for k in 4:
		var a := PI * 0.5 * k + PI * 0.25
		_slab(mt, "FaceMark", NationPartsD._sector(0.315, a - 0.52, a + 0.52), SHIELD_RED, "shield", 0.070, 0.012)
	for r in [0.0, 90.0]:
		_box(mt, "MetalBar", Vector3(0.020, 0.050, 0.68), Vector3(0.080, 0, -0.02), D_IRON, Vector3(r, 0, 0))


## 鋸齒紋：沿著盾緣一圈暗紅齒，尖端朝盾臍（不做成放射狀的星形，免得像現實的星徽）
static func shield_maiden_teeth(root: Node3D) -> void:
	var mt := _maiden_shield(root)
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		var o := []
		for q in [[0.185, 0.0], [0.330, -0.27], [0.336, 0.0], [0.330, 0.27]]:
			o.append([cos(a + q[1]) * q[0], sin(a + q[1]) * q[0] - 0.02])
		_slab(mt, "FaceMark", o, SHIELD_RED, "shield", 0.070, 0.014)


# ---------------------------------------------------------------------------
# 兵器：跟 D 國重步兵同一套
# ---------------------------------------------------------------------------
static func weapon_bearded_axe(root: Node3D) -> void:
	NationPartsD.weapon_bearded_axe(root)


static func weapon_viking_sword(root: Node3D) -> void:
	NationPartsD.weapon_viking_sword(root)
