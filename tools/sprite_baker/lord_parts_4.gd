class_name LordParts4
extends TribeParts
## 境外蠻族的 25 位領主（2026-12-25）：蒼原 7、赤日 7、黑林 5、裂海 6。18 個部落各一位首領，另外 7 位是首領底下的人。
## 莫拉戈（黑林鐵角部）是蠻族聯盟的盟主：頭盔是一圈往上收的鐵角，胸前掛四色結繩，一色代表一個文化群。
## 名字、造型、誰當盟主都是依 Leo 給的部落設定（代表色、圖騰、擅長）自訂的暫定設計；沒有參考圖，也沒有參考特定人物或作品。
## 各群的底線照兵種：蒼原短袍札甲、赤日長袍頭巾鱗甲、黑林札甲鐵護肩（毛皮只當點綴）、裂海貼身布衣短披肩。
## 武器大多借各群兵種的，頭、身體、盾是自己的。

const P := preload("res://tools/sprite_baker/lord_parts.gd")
const Q := preload("res://tools/sprite_baker/lord_parts_2.gd")
const R := preload("res://tools/sprite_baker/lord_parts_3.gd")
const N := preload("res://tools/sprite_baker/nation_parts_n.gd")
const O := preload("res://tools/sprite_baker/nation_parts_o.gd")
const F := preload("res://tools/sprite_baker/nation_parts_f.gd")
const V := preload("res://tools/sprite_baker/nation_parts_m.gd")

const SETS := {
	# 蒼原遊牧
	"x_n_talhan": ["armor_n_talhan", "head_n_talhan", "n_:quiver_hawk", "n_:weapon_saber_brass"],
	"x_n_sulana": ["body_female", "armor_n_sulana", "head_n_sulana", "n_:quiver_teal", "n_:weapon_saber"],
	"x_n_durgan": ["armor_n_durgan", "head_n_durgan", "shield_n_durgan", "n_:weapon_saber_brass", "lance_n_durgan"],
	"x_n_haruk": ["armor_n_haruk", "helm_n_haruk", "n_:quiver_black"],
	"x_n_okule": ["armor_n_okule", "head_n_okule", "shield_n_okule", "n_:weapon_saber", "n_:lance_steppe"],
	"x_n_sakai": ["armor_n_sakai", "head_n_sakai", "n_:quiver_bark", "n_:weapon_saber"],
	"x_n_shatun": ["armor_n_shatun", "head_n_shatun", "quiver_n_shatun"],
	# 赤日綠洲
	"x_o_fazan": ["armor_o_fazan", "helm_o_fazan", "shield_o_fazan", "o_:lance_sun"],
	"x_o_kasil": ["armor_o_kasil", "head_o_kasil", "shield_o_kasil", "o_:weapon_scimitar_fine"],
	"x_o_rasad": ["armor_o_rasad", "head_o_rasad", "shield_o_rasad", "o_:lance_sash"],
	"x_o_zahid": ["armor_o_zahid", "head_o_zahid", "shield_o_zahid", "o_:weapon_scimitar_fine"],
	"x_o_yasmin": ["body_female", "armor_o_yasmin", "head_o_yasmin", "shield_o_yasmin", "o_:weapon_scimitar"],
	"x_o_nadim": ["armor_o_nadim", "head_o_nadim", "shield_o_nadim", "o_:weapon_scimitar_fine"],
	"x_o_bahru": ["armor_o_bahru", "helm_o_bahru", "weapon_o_bahru"],
	# 黑林鐵騎
	"x_f_moragh": ["armor_f_moragh", "helm_f_moragh", "shield_f_moragh", "f_:weapon_horn_mace", "lance_f_moragh"],
	"x_f_ulmar": ["armor_f_ulmar", "helm_f_ulmar", "f_:shield_horn_wall", "f_:weapon_flanged_mace"],
	"x_f_borvik": ["armor_f_borvik", "helm_f_borvik", "f_:quiver_hide"],
	"x_f_selka": ["body_female", "armor_f_selka", "head_f_selka", "f_:weapon_twin_pike"],
	"x_f_dragan": ["armor_f_dragan", "helm_f_dragan", "shield_f_dragan", "f_:weapon_rider_axe", "f_:lance_hooked"],
	# 裂海山嶺
	"x_m_kiern": ["armor_m_kiern", "helm_m_kiern", "m_:shield_iron_goat", "m_:javelins_hip", "m_:weapon_mountain_sword"],
	"x_m_toran": ["armor_m_toran", "head_m_toran", "m_:shield_pass", "m_:weapon_spear_pass"],
	"x_m_maren": ["body_female", "armor_m_maren", "head_m_maren", "shield_m_wave", "m_:javelins_hip", "m_:weapon_mountain_sword"],
	"x_m_brannoc": ["armor_m_brannoc", "head_m_brannoc", "shield_m_wave", "m_:weapon_ice_axe"],
	"x_m_corvan": ["armor_m_corvan", "head_m_corvan", "m_:quiver_double", "m_:shield_falcon", "m_:weapon_xbow_falcon", "m_:weapon_falcon_knife"],
	"x_m_sythis": ["armor_m_sythis", "head_m_sythis", "m_:weapon_serpent_blades"],
}
const KEEP_PARTS := {"x_n_talhan": ["Bow_"], "x_n_sulana": ["Bow_"], "x_n_haruk": ["Bow_", "MaceHL_", "MaceHS_"], "x_n_sakai": ["Bow_"], "x_n_shatun": ["Bow_", "MaceHL_", "MaceHS_"],
	"x_o_fazan": ["MaceHL_", "MaceHS_"], "x_o_rasad": ["MaceHL_", "MaceHS_"], "x_o_yasmin": ["Xbow_"], "x_f_borvik": ["Bow_", "AxeHS_"]}

const SKY := Color(0.13, 0.27, 0.40)           # 蒼鷹部
const DUNE_GOLD := Color(0.52, 0.375, 0.155)   # 逐日部
const MANE := Color(0.075, 0.175, 0.120)       # 玄鬃部
const STRAW := Color(0.62, 0.54, 0.29)         # 風牙部
const BOWSTRING := Color(0.33, 0.065, 0.060)   # 赤弦部
const NAVY := Color(0.085, 0.105, 0.20)        # 金月部的底色
const MOON := Color(0.68, 0.45, 0.095)         # 金月部
const LION := Color(0.47, 0.075, 0.040)        # 赤獅部
const LION_MANE := Color(0.62, 0.33, 0.085)
const IVORY := Color(0.66, 0.62, 0.51)         # 白曜部
const LAPIS := Color(0.12, 0.22, 0.34)
const BLACK_SAND := Color(0.135, 0.100, 0.085) # 黑砂部
const BRONZE := Color(0.46, 0.285, 0.105)      # 銅日部
const BRONZE_D := Color(0.27, 0.165, 0.070)
const PATINA := Color(0.10, 0.22, 0.195)
const EBONY := Color(0.115, 0.078, 0.060)      # 烏木部
const FROST := Color(0.46, 0.53, 0.60)         # 霜刃部
const FROST_D := Color(0.27, 0.32, 0.38)
const HOOF := Color(0.34, 0.070, 0.055)        # 赤蹄部
const CLIFF := Color(0.27, 0.27, 0.26)         # 斷崖部
const TIDE := Color(0.075, 0.135, 0.27)        # 潮刃部
const FOAM := Color(0.62, 0.66, 0.65)
const VIPER := Color(0.215, 0.115, 0.190)      # 蛇影部
const VIPER_D := Color(0.120, 0.062, 0.108)
const SCALE_GREEN := Color(0.47, 0.51, 0.27)
const PACT := [Color(0.32, 0.43, 0.53), MOON, F.F_BONE, Color(0.20, 0.42, 0.40)]   # 盟約四色：蒼原天青、赤日金、黑林骨白、裂海海綠
const TAN := Color(0.60, 0.40, 0.255)          # 曬黑的膚色


## 胸前交領：左襟壓右襟，順著胸口的一條滾邊
static func _lapel(spine: Node3D, c: Color, z := 0.186) -> void:
	_box(spine, "Tabard", Vector3(0.055, 0.36, 0.02), Vector3(0.015, 0.30, z), c, Vector3(-6, 0, -26))


## 垂在胸前的長條鬍（兩撇）
static func _long_moustache(head: Node3D, c: Color, drop := 0.15) -> void:
	for s in [1.0, -1.0]:
		_ball(head, "Beard", Vector3(0.105, 0.040, 0.045), Vector3(0.050 * s, 0.075, 0.142), c, Vector3(0, 0, -20 * s))
		_ball(head, "Beard", Vector3(0.036, drop, 0.036), Vector3(0.098 * s, 0.062 - drop * 0.45, 0.124), c, Vector3(0, 0, 5 * s))


## 圓盤紋章：中間一顆、外圈 n 個小點（日輪、鉚釘環），不會排成十字
static func _disc(p: Node3D, at: Vector3, r: float, c: Color, inner: Color, n := 0) -> void:
	_cyl(p, "MetalDisc", r * 0.94, r, 0.028, at, c, Vector3(88, 0, 0))
	_cyl(p, "MetalDiscIn", r * 0.52, r * 0.56, 0.028, at + Vector3(0, 0, 0.016), inner, Vector3(88, 0, 0))
	for k in n:
		var a := TAU * (k + 0.5) / n
		_ball(p, "MetalDiscDot", Vector3(r * 0.36, r * 0.36, 0.028), at + Vector3(sin(a) * r * 1.02, cos(a) * r * 1.02, 0.004), c)


# ---------------------------------------------------------------------------
# 蒼原遊牧
# ---------------------------------------------------------------------------
## 塔勒罕（蒼鷹部首領，最好的遠射手）：天青短袍、骨白滾邊，肩上一圈收攏的長羽披肩
static func armor_n_talhan(root: Node3D) -> void:
	Q._coat(root, {"coat": SKY, "hem": D_BONE.darkened(0.12), "arm": SKY.darkened(0.12), "fore": BRASS, "fore_n": "MetalBracer", "vest": LEATHER, "low": -0.30, "w": 1.04, "thigh": N.FELT_D, "shin": LEATHER_D, "belt": LEATHER_D, "buckle": BRASS})
	var spine := _j(root, "Spine")
	_disc(spine, Vector3(0, 0.19, 0.208), 0.070, BRASS, STEEL_D)
	for row in 2:            # 兩排長羽：貼著身體往下垂，不張開
		var n := 15 - row * 2
		for k in n:
			var a := lerpf(-2.72, 2.72, k / (n - 1.0))
			if absf(a) < 0.48:
				continue
			var len := (0.20 if row == 0 else 0.13) * (1.0 + 0.55 * (1.0 - cos(a)) * 0.5)
			var rr := Vector2(0.372 - 0.050 * row, 0.232 - 0.026 * row)
			var y := 0.415 + 0.045 * row - len * 0.5
			var turn := Vector3(0, rad_to_deg(atan2(sin(a) / rr.x, cos(a) / rr.y)), 0)
			_box(spine, "Feather", Vector3(0.108, len, 0.020), Vector3(sin(a) * rr.x, y, cos(a) * rr.y), (D_BONE.darkened(0.08) if row == 0 else SKY.lightened(0.16)).darkened(0.10 * (k % 2)), turn)
			if row == 0:
				_box(spine, "FeatherTip", Vector3(0.100, 0.060, 0.022), Vector3(sin(a) * rr.x, y - len * 0.5 - 0.020, cos(a) * rr.y), N.PELT_B, turn)
	_loft(spine, "Cape", [[0.50, 0.190, 0.150], [0.455, 0.300, 0.195], [0.395, 0.368, 0.226]], SKY.darkened(0.15), Vector2(0.48, TAU - 0.48), 18)
	_loft(spine, "FurBase", [[0.54, 0.13, 0.12], [0.490, 0.205, 0.160], [0.440, 0.245, 0.180]], N.PELT_D)
	P._marks(root, 0.212)


## 灰白長辮、垂到胸口的灰鬚，毛邊尖頂皮帽、後面一根長鷹羽
static func head_n_talhan(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_GREY, 0, TAN)
	_long_moustache(head, P.HAIR_GREY, 0.19)
	_ball(head, "Beard", Vector3(0.060, 0.13, 0.05), Vector3(0, -0.030, 0.110), P.HAIR_GREY)
	P._hair(head, P.HAIR_GREY, -0.04, 1.15)
	_loft(head, "Pad", [[0.455, 0.010, 0.010], [0.390, 0.062, 0.065], [0.31, 0.120, 0.125], [0.22, 0.152, 0.157]], SKY)
	_loft(head, "CapFur", [[0.262, 0.156, 0.161], [0.225, 0.186, 0.191], [0.185, 0.160, 0.165]], N.PELT)
	_disc(head, Vector3(0, 0.232, 0.190), 0.036, BRASS, STEEL_D)
	_box(head, "Feather", Vector3(0.022, 0.30, 0.070), Vector3(0.095, 0.385, -0.125), D_BONE, Vector3(-40, 0, -10))
	_box(head, "FeatherTip", Vector3(0.024, 0.090, 0.068), Vector3(0.126, 0.522, -0.240), N.PELT_B, Vector3(-40, 0, -10))


## 蘇蘭娜（蒼鷹部的神射手，塔勒罕的女兒輩）：淺青短袍、白狐毛背心，輕裝
static func armor_n_sulana(root: Node3D) -> void:
	var pale := Color(0.27, 0.42, 0.50)
	Q._coat(root, {"coat": pale, "hem": D_BONE.darkened(0.10), "arm": pale.darkened(0.08), "fore": LEATHER, "low": -0.34, "wide": 0.95, "w": 1.0, "thigh": N.FELT_D, "shin": LEATHER, "belt": BOWSTRING.lightened(0.05), "buckle": BRASS})
	var spine := _j(root, "Spine")
	_loft(spine, "Pelt", [[0.47, 0.200, 0.155], [0.26, 0.224, 0.190], [0.06, 0.204, 0.176]], P.WHITE_FUR.darkened(0.12), Vector2(0.55, TAU - 0.55))
	_lapel(spine, SKY)
	_strap(spine, LEATHER_D, 40.0, 0.195)
	P._marks(root, 0.202)


## 毛邊圓帽、兩條編珠子的黑長辮
static func head_n_sulana(root: Node3D) -> void:
	var hair := Color(0.085, 0.070, 0.068)
	var head := P._face_w(root, hair)
	P._hair(head, hair, 0.00, 0.95)
	_loft(head, "Pad", [[0.385, 0.010, 0.010], [0.360, 0.070, 0.073], [0.300, 0.120, 0.124], [0.235, 0.138, 0.142]], SKY)
	_ball(head, "MetalKnob", Vector3(0.050, 0.055, 0.050), Vector3(0, 0.392, 0), BRASS)
	_loft(head, "CapFur", [[0.272, 0.140, 0.144], [0.240, 0.168, 0.172], [0.208, 0.144, 0.148]], P.WHITE_FUR.darkened(0.12))
	var spine := _j(root, "Spine")
	for s in [1.0, -1.0]:
		P._braid(spine, hair, Vector3(0.130 * s, 0.440, 0.165), Vector3(0.002 * s, -0.062, 0.010), 5, 0.066, BRASS)


## 杜爾干（逐日部首領，帶族人走最遠的路）：沙金長袍開衩、赭紅滾邊，胸前大日輪，斜背行軍毯
static func armor_n_durgan(root: Node3D) -> void:
	Q._coat(root, {"coat": DUNE_GOLD, "hem": Color(0.33, 0.13, 0.075), "arm": DUNE_GOLD.darkened(0.15), "fore": IRON_D, "fore_n": "MetalBracer", "vest": IRON, "vest_n": "MetalScale", "low": -0.32, "wide": 1.04, "w": 1.08, "thigh": N.KHAKI.darkened(0.25), "shin": LEATHER_D, "belt": Color(0.33, 0.13, 0.075), "buckle": BRASS})
	var spine := _j(root, "Spine")
	_disc(spine, Vector3(0, 0.225, 0.222), 0.086, MOON, Color(0.38, 0.13, 0.07), 9)
	_sleeves(root, "Pad", LEATHER, LEATHER_D, 2, 1.05)
	for k in 8:              # 捲起來斜背的毯子：左肩到右腰
		var t := k / 7.0
		_ball(spine, "Coat", Vector3(0.115, 0.115, 0.115), Vector3(lerpf(0.21, -0.24, t), lerpf(0.46, 0.07, t), -0.215 - 0.045 * sin(t * PI)), N.FELT if k % 2 else Color(0.33, 0.13, 0.075))
	_cloak(spine, -0.02, DUNE_GOLD.darkened(0.30), Color(0.33, 0.13, 0.075))
	P._marks(root, 0.226)


## 寬邊遮陽帽（扁錐形、赭紅帽帶），深褐短鬚、曬黑的臉
static func head_n_durgan(root: Node3D) -> void:
	var hair := Color(0.15, 0.10, 0.075)
	var head := P._face_m(root, hair, 1, TAN)
	P._hair(head, hair, 0.00, 1.1)
	_loft(head, "Pad", [[0.445, 0.010, 0.010], [0.400, 0.075, 0.077], [0.300, 0.142, 0.146], [0.262, 0.150, 0.154]], N.FELT.lightened(0.10))
	_loft(head, "PadBrim", [[0.285, 0.148, 0.152], [0.262, 0.262, 0.262], [0.240, 0.258, 0.258], [0.250, 0.150, 0.154]], N.FELT.lightened(0.04), Vector2(-PI, PI), 20)
	_loft(head, "TeamBand", [[0.318, 0.140, 0.144], [0.278, 0.154, 0.158]], TEAM)
	_ball(head, "MetalKnob", Vector3(0.055, 0.060, 0.055), Vector3(0, 0.455, 0), MOON)
	for s in [1.0, -1.0]:
		_box(head, "Cord", Vector3(0.016, 0.22, 0.016), Vector3(0.135 * s, 0.150, 0.050), LEATHER_D, Vector3(0, 0, -7 * s))


static func shield_n_durgan(root: Node3D) -> void:
	var mt := _round_shield(root, 0.31, IRON_D, DUNE_GOLD, MOON, true)
	for k in 9:
		var a := TAU * k / 9.0
		_ball(mt, "MetalRay", Vector3(0.024, 0.050, 0.050), Vector3(0.086, sin(a) * 0.150, cos(a) * 0.150), Color(0.38, 0.13, 0.07))


static func lance_n_durgan(root: Node3D) -> void:
	var w := _lance(root, LEATHER, BLADE)
	_cyl(w, "Lance__MetalSun", 0.070, 0.070, 0.022, Vector3(0, 1.52, 0), MOON, Vector3(90, 0, 0))
	_box(w, "Lance__Cloth", Vector3(0.08, 0.26, 0.014), Vector3(0.055, 1.33, 0), DUNE_GOLD, Vector3(0, 0, 14))


## 哈魯克（玄鬃部首領，重裝騎射）：墨綠邊的烏黑札甲、銅鏡，肩上搭著整束黑馬鬃
static func armor_n_haruk(root: Node3D) -> void:
	N.armor_darkmane(root)
	var spine := _j(root, "Spine")
	P._recolor(root, ["Coat"], MANE)
	_disc(spine, Vector3(0, 0.20, 0.224), 0.082, BRASS, MANE)
	for s in [1.0, -1.0]:
		for k in 5:
			_ball(spine, "Hair", Vector3(0.055, 0.30 - 0.02 * k, 0.050), Vector3((0.235 + 0.026 * k) * s, 0.300 - 0.012 * k, 0.135 - 0.050 * k), DARK if k % 2 else N.PELT_B, Vector3(0, 0, 7 * s))
	_box(_j(root, "Hips"), "Tabard", Vector3(0.18, 0.36, 0.03), Vector3(0, -0.12, 0.262), MANE, Vector3(-9, 0, 0))
	_box(_j(root, "Hips"), "TabardHem", Vector3(0.19, 0.045, 0.034), Vector3(0, -0.285, 0.288), BRASS, Vector3(-9, 0, 0))


## 尖頂鐵盔，馬鬃從額頭沿著盔頂立起來，一路披到背後；臉露出來，黑鬍
static func helm_n_haruk(root: Node3D) -> void:
	var head := P._face_m(root, Color(0.10, 0.085, 0.08), 1, TAN)
	_aventail(head, N.N_BLACK_L, 0.80)
	_loft(head, "MetalCone", [[0.42, 0.02, 0.02], [0.385, 0.080, 0.084], [0.31, 0.134, 0.140], [0.20, 0.158, 0.163]], N.N_BLACK_L)
	_loft(head, "MetalBrow", [[0.242, 0.162, 0.168], [0.196, 0.170, 0.176]], BRASS)
	for k in 10:
		var a := lerpf(-0.95, 2.05, k / 9.0)
		var r := 0.255 if k < 7 else 0.275
		_ball(head, "Hair", Vector3(0.055, 0.19 + 0.015 * k, 0.115), Vector3(0, 0.215 + cos(a) * r, -0.01 - sin(a) * r), DARK if k % 2 else Color(0.13, 0.125, 0.135), Vector3(-rad_to_deg(a), 0, 0))
	for k in 4:
		_ball(head, "Hair", Vector3(0.115, 0.20, 0.10), Vector3(0, 0.02 - 0.115 * k, -0.265 - 0.015 * k), DARK)
	_loft(head, "TeamBand", [[0.300, 0.143, 0.149], [0.262, 0.157, 0.163]], TEAM)


## 奧庫勒（玄鬃部的衝陣勇士）：身形粗壯，赤著一邊胳膊，皮甲外纏鐵鍊、黑毛披肩
static func armor_n_okule(root: Node3D) -> void:
	Q._coat(root, {"coat": MANE.lightened(0.05), "hem": N.PELT_B, "arm": TAN, "arm_n": "Face", "fore": LEATHER_D, "glove": TAN, "vest": LEATHER_D.lightened(0.06), "low": -0.27, "wide": 1.08, "w": 1.20, "thigh": N.FELT_D, "shin": N.PELT_B, "belt": LEATHER, "buckle": IRON})
	var spine := _j(root, "Spine")
	for k in 13:
		var t := k / 12.0
		_ball(spine, "MetalChain", Vector3(0.058, 0.046, 0.030), Vector3(lerpf(0.20, -0.20, t), lerpf(0.44, 0.06, t), 0.185 + 0.048 * sin(t * PI)), IRON.lightened(0.06 * (k % 2)))
	var sh := _j(root, "ShoulderL")
	_lames(sh, "MetalPauldron", [0.12, 0.13, 0.14], [-0.14, 0.170, 0.180], 3, N.N_BLACK_L, N.N_BLACK)
	_cloak(spine, 0.02, N.PELT_B, N.PELT_D)
	P._collar(root, N.PELT_B, DARK, Vector2(0.260, 0.190), 0.150, 0.475)
	P._marks(root, 0.232)
	R._stout(root)


## 光頭、頂上一束往後垂的黑長髮，兩撇粗鬍、一隻銅耳環
static func head_n_okule(root: Node3D) -> void:
	var hair := Color(0.095, 0.08, 0.075)
	var head := P._face_m(root, hair, 1, TAN)
	_ball(head, "Face", Vector3(0.250, 0.20, 0.260), Vector3(0, 0.205, -0.005), TAN)
	_long_moustache(head, hair, 0.12)
	_loft(head, "MetalTie", [[0.345, 0.032, 0.032, -0.055], [0.300, 0.040, 0.040, -0.050]], BRASS)
	for k in 6:
		_ball(head, "Hair", Vector3(0.085, 0.135, 0.085), Vector3(0, 0.355 - 0.012 * k * k, -0.085 - 0.040 * k), hair)
	_ball(head, "MetalRing", Vector3(0.022, 0.060, 0.050), Vector3(0.136, 0.055, 0.0), BRASS)
	_loft(head, "TeamBand", [[0.238, 0.131, 0.137, -0.002], [0.202, 0.133, 0.139, -0.002]], TEAM)


static func shield_n_okule(root: Node3D) -> void:
	var mt := _round_shield(root, 0.33, N.N_BLACK_L, MANE, IRON, true)
	_studs(mt, 11, 0.235, 0.082, IRON)
	for k in 4:
		_ball(mt, "Hair", Vector3(0.030, 0.050, 0.20), Vector3(0.075, -0.075 + 0.050 * k, -0.33), DARK)


## 薩凱（風牙部首領，年輕、跑得最快）：淡黃短衣、褐色皮背心，頸上一串獸牙
static func armor_n_sakai(root: Node3D) -> void:
	Q._coat(root, {"coat": STRAW, "hem": Color(0.30, 0.21, 0.11), "arm": STRAW.darkened(0.10), "fore": LEATHER, "vest": Color(0.33, 0.22, 0.12), "low": -0.20, "wide": 0.96, "w": 0.96, "thigh": N.FELT_D, "shin": LEATHER, "belt": LEATHER_D, "buckle": D_BONE})
	var spine := _j(root, "Spine")
	for k in 9:
		var a := lerpf(-1.0, 1.0, k / 8.0)
		_cyl(spine, "Bone", 0.018, 0.002, 0.085, Vector3(sin(a) * 0.180, 0.375 - 0.085 * cos(a), 0.205 - 0.050 * absf(a)), D_BONE, Vector3(0, 0, 14 * a))
	for k in 3:              # 背後三條淡黃飄帶，騎快馬時往後飛
		_box(spine, "Scarf", Vector3(0.075, 0.40 + 0.06 * k, 0.018), Vector3(-0.10 + 0.10 * k, 0.24 - 0.03 * k, -0.235 - 0.014 * k), STRAW.lightened(0.08 * (k % 2)), Vector3(11, 0, -8 + 8 * k))
	P._marks(root, 0.200)


## 兩支往後上方直伸的羚羊角（一節一節的環），窄皮帽，臉上兩道黃土彩紋，沒有鬍子
static func head_n_sakai(root: Node3D) -> void:
	var hair := Color(0.20, 0.13, 0.085)
	var head := P._face_m(root, hair, 0, TAN)
	P._hair(head, hair, -0.03, 1.02)
	_loft(head, "Pad", [[0.352, 0.010, 0.010], [0.330, 0.075, 0.078], [0.275, 0.128, 0.132], [0.215, 0.146, 0.150]], Color(0.33, 0.22, 0.12))
	_loft(head, "TeamBand", [[0.245, 0.143, 0.147], [0.208, 0.150, 0.154]], TEAM)
	for s in [1.0, -1.0]:
		var from := Vector3(0.062 * s, 0.315, -0.01)
		var dir := Vector3(0.24 * s, 0.86, -0.46).normalized()
		F._horn(head, "Horn", from, [dir, dir, (dir + Vector3(0.05 * s, 0.10, 0.10)).normalized(), (dir + Vector3(0.05 * s, 0.20, 0.25)).normalized()], 0.098, 0.030, Color(0.16, 0.12, 0.09), Color(0.30, 0.24, 0.18))
		for k in 4:
			_ball(head, "Horn", Vector3(0.062 - 0.008 * k, 0.018, 0.062 - 0.008 * k), from + dir * (0.045 + 0.058 * k), Color(0.27, 0.21, 0.15))
		for y in [0.092, 0.068]:
			_box(head, "Paint", Vector3(0.052, 0.012, 0.02), Vector3(0.078 * s, y, 0.108), STRAW.lightened(0.15), Vector3(0, 30 * s, 0))


## 沙圖恩（赤弦部首領，近距離連射）：暗紅皮袍、鐵甲片，胸前兩道弓弦粗繩斜背，背上多一張弓
static func armor_n_shatun(root: Node3D) -> void:
	Q._coat(root, {"coat": BOWSTRING, "hem": LEATHER_D, "arm": BOWSTRING.darkened(0.12), "fore": IRON_D, "fore_n": "MetalBracer", "low": -0.30, "wide": 1.02, "w": 1.08, "thigh": N.FELT_D, "shin": LEATHER_D, "belt": LEATHER_D, "buckle": D_BONE})
	var spine := _j(root, "Spine")
	_lames(spine, "MetalScale", [0.42, 0.222, 0.165], [0.06, 0.214, 0.186], 5, IRON, IRON_D)
	for z in [-0.020, 0.035]:        # 平行的兩道，不交叉
		_box(spine, "Rope", Vector3(0.012, 0.52, 0.018), Vector3(z * 1.4, 0.225, 0.212), D_BONE, Vector3(-3, 0, 40))
	_tassets(root, "MetalTasset", IRON_D, IRON, 3, -0.28)
	_sleeves(root, "MetalSleeve", IRON, IRON_D, 3, 1.04)
	var pts: Array[Vector3] = []      # 背上那張反曲弓：斜揹，兩端往外翹
	for k in 9:
		var t := lerpf(-1.0, 1.0, k / 8.0)
		var bow := 0.085 * (1.0 - t * t) - (0.05 if k in [0, 8] else 0.0)
		pts.append(Vector3(0.30 * t - bow * 0.8, 0.22 + 0.42 * t + bow * 0.6, -0.285))
	for k in 8:
		var d := pts[k + 1] - pts[k]
		_cyl(spine, "Bowback", 0.020, 0.020, d.length() * 1.12, (pts[k] + pts[k + 1]) * 0.5, D_BONE.darkened(0.15) if k in [0, 7] else Color(0.20, 0.10, 0.06), Vector3(0, 0, rad_to_deg(-atan2(d.x, d.y))))
	_loft(spine, "Scarf", [[0.52, 0.135, 0.125], [0.475, 0.205, 0.160], [0.430, 0.205, 0.158]], BOWSTRING.darkened(0.30))
	P._marks(root, 0.214)


## 高髻、暗紅抹額，一道疤穿過眉毛，短鬚
static func head_n_shatun(root: Node3D) -> void:
	var hair := Color(0.09, 0.075, 0.07)
	var head := P._face_m(root, hair, 0, TAN)
	_box(head, "Beard", Vector3(0.115, 0.022, 0.03), Vector3(0, 0.080, 0.136), hair)
	_ball(head, "Beard", Vector3(0.085, 0.090, 0.060), Vector3(0, -0.010, 0.108), hair)
	P._hair(head, hair, 0.02, 1.0)
	_ball(head, "Hair", Vector3(0.115, 0.125, 0.115), Vector3(0, 0.345, -0.035), hair)
	_loft(head, "MetalTie", [[0.318, 0.058, 0.058, -0.030], [0.295, 0.062, 0.062, -0.030]], BOWSTRING.lightened(0.10))
	_loft(head, "TeamBand", [[0.232, 0.139, 0.141, -0.006], [0.198, 0.141, 0.143, -0.006]], TEAM)
	_box(head, "Scar", Vector3(0.014, 0.090, 0.02), Vector3(-0.066, 0.160, 0.130), Color(0.44, 0.22, 0.17), Vector3(0, 0, 10))


static func quiver_n_shatun(root: Node3D) -> void:
	_quiver(root, BOWSTRING.darkened(0.2), 0.46, D_BONE)


# ---------------------------------------------------------------------------
# 赤日綠洲
# ---------------------------------------------------------------------------
## 共用的底：鱗甲上身、長袍下襬、腰帶。c 袍色、inner 裡布、plate 甲片、hem 滾邊、low 下襬（騎馬的只到大腿）
static func _oasis(root: Node3D, c: Color, inner: Color, plate: Color, hem: Color, low := -0.36, w := 1.08) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": c, "fore": hem, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": inner, "shin": plate.darkened(0.15), "shin_n": "MetalGreave", "boot": LEATHER_D, "w": w})
	_lames(spine, "MetalScale", [0.45, 0.200, 0.155], [0.0, 0.226, 0.190], 6, plate, plate.darkened(0.35))
	O._long_robe(hips, c, inner, low, hem)
	O._wrap_sash(hips, inner, 0.232, 0.26 if low > -0.45 else 0.36)


## 法贊恩（金月部首領，重騎兵統帥）：深藍長袍、金邊藍灰鱗甲，背後深藍長披風
static func armor_o_fazan(root: Node3D) -> void:
	_oasis(root, NAVY, NAVY.darkened(0.25), O.O_BLUE_IRON, MOON, -0.34, 1.14)
	var spine := _j(root, "Spine")
	_disc(spine, Vector3(0, 0.235, 0.212), 0.085, MOON, IVORY)
	for s in ["L", "R"]:
		var out := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_lames(sh, "MetalPauldron", [0.13, 0.13, 0.14], [-0.20, 0.172, 0.182], 3, O.O_BLUE_IRON, MOON.darkened(0.12))
		_ball(sh, "MetalBossS", Vector3(0.09, 0.09, 0.05), Vector3(0.10 * out, 0.02, 0.13), MOON)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.20, 0.16, 0.21), Vector3(0, 0.01, 0.03), MOON)
	_tassets(root, "MetalTasset", O.O_BLUE_IRON, O.O_BLUE_IRON_D, 4, -0.36)
	P._long_cape(root, NAVY, MOON, 1.06, 0.44, NAVY.lightened(0.08))
	P._marks(root, 0.250)


## 高尖金盔、深藍纏頭，盔前一輪滿月，黑色修齊的短鬍
static func helm_o_fazan(root: Node3D) -> void:
	var head := P._face_m(root, Color(0.085, 0.07, 0.065), 1, TAN)
	_aventail(head, O.O_BLUE_IRON, 0.86)
	_loft(head, "MetalDome", [[0.52, 0.010, 0.010], [0.46, 0.055, 0.058], [0.36, 0.128, 0.134], [0.24, 0.158, 0.163]], MOON)
	_cyl(head, "MetalSpike", 0.0, 0.022, 0.16, Vector3(0, 0.57, 0), O.O_BLUE_IRON)
	_loft(head, "Coat", [[0.205, 0.160, 0.164], [0.248, 0.200, 0.205], [0.300, 0.162, 0.166]], NAVY.lightened(0.04))
	_disc(head, Vector3(0, 0.292, 0.186), 0.060, IVORY, MOON)
	_plume(head, "TeamStreamer", TEAM, 0.48, 4)


static func shield_o_fazan(root: Node3D) -> void:
	var mt := _round_shield(root, 0.34, MOON.darkened(0.15), NAVY, MOON, true)
	_slab(mt, "MetalMoon", _oval(0.175, 0.175, -0.03), MOON, "shield", 0.083, 0.014)
	_slab(mt, "MetalMoonIn", _oval(0.135, 0.135, -0.03), IVORY.darkened(0.10), "shield", 0.092, 0.014)


## 卡西爾（金月部的年輕貴族）：金黃袍、深藍腰帶，甲比首領薄，只有短披肩
static func armor_o_kasil(root: Node3D) -> void:
	_oasis(root, MOON.darkened(0.12), NAVY, O.HIDE, NAVY.lightened(0.10), -0.36, 1.0)
	var spine := _j(root, "Spine")
	_strap(spine, LEATHER_D, 38.0, 0.200)
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "MetalPauldron", Vector3(0.24, 0.17, 0.26), Vector3(0.02 if s == "L" else -0.02, 0.05, 0), O.O_BLUE_IRON)
	_cloak(spine, 0.06, NAVY, MOON)
	P._marks(root, 0.250)


## 金色頭巾、正面一枚藍寶石別針與一根往上翹的羽毛，臉乾淨、細鬍
static func head_o_kasil(root: Node3D) -> void:
	var hair := Color(0.10, 0.075, 0.06)
	var head := P._face_m(root, hair, 0, TAN)
	_box(head, "Beard", Vector3(0.105, 0.018, 0.03), Vector3(0, 0.080, 0.136), hair)
	P._hair(head, hair, 0.00, 1.1)
	O._turban(head, MOON.darkened(0.05), IVORY.darkened(0.12), 0.385)
	_ball(head, "MetalGem", Vector3(0.050, 0.060, 0.035), Vector3(0, 0.290, 0.186), LAPIS.lightened(0.15))
	_box(head, "Feather", Vector3(0.050, 0.20, 0.020), Vector3(0, 0.420, 0.165), D_BONE, Vector3(-14, 0, 0))
	_box(head, "FeatherTip", Vector3(0.052, 0.055, 0.022), Vector3(0, 0.525, 0.138), NAVY.lightened(0.12), Vector3(-14, 0, 0))
	for k in 2:
		_box(head, "TeamTail", Vector3(0.10, 0.15, 0.03), Vector3(0.02, 0.22 - 0.14 * k, -0.200 - 0.022 * k), TEAM, Vector3(9, 0, 0))


static func shield_o_kasil(root: Node3D) -> void:
	_studs(_round_shield(root, 0.29, MOON.darkened(0.2), NAVY, MOON, true), 9, 0.17, 0.080, MOON)


## 拉薩德（赤獅部首領，正面衝鋒）：赤紅長袍、銅鱗甲，頸肩一大圈獅鬃
static func armor_o_rasad(root: Node3D) -> void:
	_oasis(root, LION, LION.darkened(0.35), BRONZE, BRASS, -0.34, 1.16)
	var spine := _j(root, "Spine")
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalPauldron", [0.12, 0.13, 0.14], [-0.18, 0.168, 0.178], 3, BRONZE, BRONZE_D)
	_tassets(root, "MetalTasset", BRONZE, BRONZE_D, 3, -0.34)
	P._long_cape(root, LION.darkened(0.12), BRASS, 1.08, 0.30)
	for row in 2:
		for k in 16:
			var a := TAU * (k + 0.5 * row) / 16.0
			var len := (0.21 if row == 0 else 0.15) + 0.03 * (k % 2)
			_ball(spine, "Pelt", Vector3(0.095, len, 0.085), Vector3(sin(a) * (0.285 - 0.055 * row), 0.395 + 0.055 * row, cos(a) * (0.200 - 0.030 * row)), LION_MANE.darkened(0.28) if (k + row) % 2 else LION_MANE.darkened(0.08), Vector3(-10 * cos(a), 0, 12 * sin(a)))
	P._marks(root, 0.250)


## 黃銅額冠、鬈曲的紅褐長髮往後披，濃密的紅褐鬍子
static func head_o_rasad(root: Node3D) -> void:
	var hair := Color(0.33, 0.15, 0.055)
	var head := P._face_m(root, hair, 2, TAN)
	P._hair(head, hair, 0.02, 1.0)
	for k in 13:             # 蓬起來的鬃髮
		var a := lerpf(1.05, TAU - 1.05, k / 12.0)
		_ball(head, "Hair", Vector3(0.115, 0.150, 0.105), Vector3(sin(a) * 0.150, 0.145 + 0.045 * (k % 2), cos(a) * 0.140 - 0.02), hair if k % 2 else hair.lightened(0.08))
		_ball(head, "Hair", Vector3(0.105, 0.110, 0.100), Vector3(sin(a) * 0.105, 0.285, cos(a) * 0.105 - 0.02), hair.lightened(0.05) if k % 2 else hair)
	_loft(head, "TeamBand", [[0.236, 0.142, 0.146, -0.004], [0.206, 0.144, 0.148, -0.004]], TEAM)
	_loft(head, "MetalCirclet", [[0.262, 0.138, 0.142, -0.004], [0.238, 0.144, 0.148, -0.004]], BRASS)
	_slab(head, "MetalFront", [[-0.050, 0.250], [0.050, 0.250], [0.030, 0.330], [0.0, 0.350], [-0.030, 0.330]], BRASS.lightened(0.08), "blade", 0.150, 0.022)


## 赤紅圓盾：一圈鬃毛形的銅片
static func shield_o_rasad(root: Node3D) -> void:
	var mt := _round_shield(root, 0.33, BRONZE_D, LION, BRASS, true)
	for k in 13:
		var a := TAU * k / 13.0
		_box(mt, "MetalMane", Vector3(0.022, 0.052, 0.090), Vector3(0.086, sin(a) * 0.145, cos(a) * 0.145), LION_MANE, Vector3(-rad_to_deg(a), 0, 0))


## 札希德（赤獅部的步戰冠軍）：半邊胸膛露在外面，赤紅寬腰帶，一邊獅爪銅護肩，寬褲
static func armor_o_zahid(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": TAN, "arm_n": "Face", "fore": BRONZE, "fore_n": "MetalBracer", "glove": TAN, "thigh": O.LINEN_D, "shin": LEATHER, "boot": LEATHER_D, "w": 1.18})
	_loft(spine, "FaceChest", [[0.49, 0.130, 0.115], [0.40, 0.215, 0.160], [0.24, 0.218, 0.186], [0.04, 0.186, 0.160]], TAN)
	for s in [1.0, -1.0]:
		_ball(spine, "FaceChest", Vector3(0.180, 0.120, 0.090), Vector3(0.090 * s, 0.315, 0.145), TAN.lightened(0.03))
	_loft(spine, "Tunic", [[0.47, 0.190, 0.150], [0.28, 0.228, 0.196], [0.02, 0.202, 0.176]], LION, Vector2(0.25, 3.0))
	_box(spine, "Strap", Vector3(0.065, 0.52, 0.40), Vector3(0, 0.20, 0.010), LEATHER_D, Vector3(0, 0, 34))
	for s in ["L", "R"]:     # 寬褲：褲管在膝上收口
		_loft(_j(root, "Leg" + s), "Thigh", [[0.02, 0.125, 0.125], [-0.24, 0.158, 0.160], [-0.40, 0.100, 0.105]], O.LINEN_D)
	_loft(hips, "Coat", [[0.18, 0.200, 0.172], [0.10, 0.224, 0.194], [0.00, 0.214, 0.186]], LION)
	_loft(hips, "MetalBelt", [[0.115, 0.227, 0.197], [0.070, 0.229, 0.199]], BRASS)
	_box(hips, "Tabard", Vector3(0.20, 0.42, 0.025), Vector3(0, -0.18, 0.210), LION, Vector3(-6, 0, 0))
	_box(hips, "TabardHem", Vector3(0.21, 0.045, 0.030), Vector3(0, -0.375, 0.230), BRASS, Vector3(-6, 0, 0))
	var sh := _j(root, "ShoulderL")
	_ball(sh, "MetalPauldron", Vector3(0.32, 0.24, 0.33), Vector3(0.03, 0.05, 0), BRONZE)
	for k in 4:
		_cyl(sh, "Bone", 0.024, 0.002, 0.115, Vector3(0.150, -0.045, -0.090 + 0.060 * k), D_BONE, Vector3(0, 0, 12))
	P._marks(root, 0.224)


## 赤紅小頭巾、一條長尾垂到胸側，翹起的黑鬍
static func head_o_zahid(root: Node3D) -> void:
	var hair := Color(0.085, 0.07, 0.065)
	var head := P._face_m(root, hair, 0, TAN)
	for s in [1.0, -1.0]:
		_ball(head, "Beard", Vector3(0.105, 0.042, 0.045), Vector3(0.050 * s, 0.082, 0.140), hair, Vector3(0, 0, 16 * s))
	_ball(head, "Beard", Vector3(0.070, 0.075, 0.050), Vector3(0, 0.000, 0.108), hair)
	P._hair(head, hair, 0.02, 1.1)
	O._turban(head, LION, LION.darkened(0.25), 0.350)
	for k in 4:
		_box(head, "Coat", Vector3(0.080, 0.110, 0.028), Vector3(-0.165 - 0.006 * k, 0.190 - 0.095 * k, 0.010), LION if k % 2 else LION.darkened(0.12), Vector3(0, 80, 0))
	for k in 2:
		_box(head, "TeamTail", Vector3(0.10, 0.15, 0.03), Vector3(0.02, 0.22 - 0.14 * k, -0.200 - 0.022 * k), TEAM, Vector3(9, 0, 0))


static func shield_o_zahid(root: Node3D) -> void:
	var mt := _round_shield(root, 0.30, BRASS.darkened(0.2), LION.darkened(0.1), BRASS, true)
	for k in 4:              # 四道斜的獅爪痕
		_box(mt, "MetalClaw", Vector3(0.022, 0.026, 0.27), Vector3(0.087, -0.095 + 0.063 * k, -0.02), LION_MANE, Vector3(-16, 0, 0))


## 雅絲敏（白曜部首領，守城的弩手統領）：象牙白長袍、青金石藍滾邊，胸前銀鱗甲
static func armor_o_yasmin(root: Node3D) -> void:
	_oasis(root, IVORY, LAPIS, Color(0.42, 0.44, 0.46), LAPIS.lightened(0.05), -0.58, 1.0)
	var spine := _j(root, "Spine")
	_loft(spine, "Coat", [[0.485, 0.150, 0.135], [0.425, 0.232, 0.178], [0.330, 0.242, 0.198]], IVORY.darkened(0.06))
	_loft(spine, "CoatHem", [[0.345, 0.243, 0.199], [0.318, 0.247, 0.203]], LAPIS)
	_disc(spine, Vector3(0, 0.330, 0.205), 0.045, BRASS, LAPIS.lightened(0.15))
	P._long_cape(root, IVORY.darkened(0.14), LAPIS, 0.98, 0.36)
	P._marks(root, 0.250)


## 青金石藍的髮帶壓著象牙白長頭紗，露出臉與黑髮
static func head_o_yasmin(root: Node3D) -> void:
	var hair := Color(0.075, 0.06, 0.06)
	var head := P._face_w(root, hair)
	P._hair(head, hair, 0.02, 0.88)
	_loft(head, "Coat", [[0.345, 0.010, 0.010, -0.02], [0.325, 0.080, 0.084, -0.02], [0.275, 0.135, 0.140, -0.016], [0.225, 0.149, 0.153, -0.012]], IVORY)
	_loft(head, "Coat", [[0.235, 0.149, 0.153, -0.012], [0.06, 0.162, 0.156, -0.030], [-0.10, 0.205, 0.170, -0.045], [-0.24, 0.215, 0.165, -0.070]], IVORY, Vector2(1.00, TAU - 1.00))
	_loft(head, "Headband", [[0.262, 0.146, 0.150, -0.012], [0.222, 0.154, 0.158, -0.012]], LAPIS)
	_ball(head, "MetalGem", Vector3(0.045, 0.055, 0.03), Vector3(0, 0.240, 0.146), BRASS)
	_box(head, "TeamTail", Vector3(0.12, 0.30, 0.03), Vector3(0, 0.02, -0.215), TEAM, Vector3(6, 0, 0))


## 立地方盾：象牙白面、上下兩道藍邊，中間銅日芒圍著藍圓心（不放直條，免得像十字）
static func shield_o_yasmin(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.29, 0.44], [0.29, 0.44], [0.31, 0.38], [0.31, -0.60], [0.29, -0.66], [-0.29, -0.66], [-0.31, -0.60], [-0.31, 0.38]]
	_slab(mt, "Back", _scaled(o, 0.96), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, LAPIS, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(o, 0.89), IVORY.darkened(0.12), "shield", 0.045, 0.05)
	for z in [-0.52, 0.12]:
		_box(mt, "Band", Vector3(0.02, 0.55, 0.060), Vector3(0.085, 0, z), LAPIS)
	_slab(mt, "MetalBoss", _oval(0.095, 0.095, -0.20), LAPIS.lightened(0.08), "shield", 0.095, 0.05)
	for k in 11:
		var a := TAU * k / 11.0
		_ball(mt, "MetalRay", Vector3(0.024, 0.052, 0.052), Vector3(0.090, sin(a) * 0.160, -0.20 + cos(a) * 0.160), BRASS)
	_box(mt, "TeamBand", Vector3(0.025, 0.50, 0.12), Vector3(0.088, 0, 0.28), TEAM)


## 納蒂姆（黑砂部首領，夜襲）：黑褐長袍、暗色皮甲，沒有任何發亮的邊，長圍巾拖在背後
static func armor_o_nadim(root: Node3D) -> void:
	_oasis(root, BLACK_SAND.lightened(0.03), O.SAND_D.darkened(0.2), Color(0.20, 0.155, 0.125), BLACK_SAND.darkened(0.2), -0.36, 1.02)
	var spine := _j(root, "Spine")
	_strap(spine, O.SAND_D.darkened(0.25), 38.0, 0.204)
	for k in 3:              # 胸前斜插三把飛刀（只是外觀）
		_cyl(spine, "Knife", 0.012, 0.012, 0.075, Vector3(0.075 - 0.075 * k, 0.300 - 0.062 * k, 0.214), LEATHER_D, Vector3(0, 0, 52))
		_box(spine, "MetalKnife", Vector3(0.022, 0.050, 0.012), Vector3(0.044 - 0.075 * k, 0.272 - 0.062 * k, 0.214), STEEL_D, Vector3(0, 0, 52))
	_cloak(spine, -0.10, BLACK_SAND, O.SAND_D.darkened(0.25))
	O._neck_wrap(spine, O.SAND_D, 1.12)
	for k in 5:
		_box(spine, "Scarf", Vector3(0.135 - 0.008 * k, 0.150, 0.024), Vector3(-0.13 - 0.012 * k, 0.380 - 0.130 * k, -0.260 - 0.040 * k), O.SAND_D.darkened(0.05 * (k % 2)), Vector3(12, 0, -5))
	P._marks(root, 0.250)


## 黑頭巾整個纏住臉，只露一條眼縫；額頭一片打薄的黑鐵
static func head_o_nadim(root: Node3D) -> void:
	var head := P._face_m(root, Color(0.08, 0.07, 0.065), 0, TAN)
	_loft(head, "Scarf", [[0.115, 0.138, 0.150], [0.04, 0.154, 0.166], [-0.09, 0.165, 0.158]], BLACK_SAND.lightened(0.06))
	_loft(head, "Lappet", [[0.21, 0.158, 0.162], [0.0, 0.176, 0.172], [-0.09, 0.20, 0.18]], BLACK_SAND, Vector2(1.0, TAU - 1.0))
	O._turban(head, BLACK_SAND.lightened(0.05), O.SAND_D.darkened(0.30), 0.390)
	_slab(head, "MetalFront", [[-0.070, 0.300], [0.070, 0.300], [0.040, 0.215], [0.0, 0.180], [-0.040, 0.215]], Color(0.16, 0.155, 0.16), "blade", 0.196, 0.018)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.10, 0.15, 0.03), Vector3(0.02, 0.22 - 0.14 * k, -0.200 - 0.022 * k), TEAM, Vector3(9, 0, 0))


## 黑面圓盾，一圈一圈的沙暴渦紋
static func shield_o_nadim(root: Node3D) -> void:
	var mt := _round_shield(root, 0.29, LEATHER_D, BLACK_SAND, Color(0.20, 0.155, 0.125))
	for k in 17:
		var t := k / 16.0
		var a := t * TAU * 1.6
		_ball(mt, "Swirl", Vector3(0.020, 0.046, 0.046), Vector3(0.086, sin(a) * lerpf(0.085, 0.215, t), cos(a) * lerpf(0.085, 0.215, t)), O.SAND_D.lightened(0.10))


## 巴赫魯（銅日部首領，重型護衛）：身形最厚，全身青銅札甲、銅綠色長袍，兩肩日輪
static func armor_o_bahru(root: Node3D) -> void:
	_oasis(root, PATINA, PATINA.darkened(0.3), BRONZE, BRASS, -0.56, 1.22)
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_disc(spine, Vector3(0, 0.225, 0.214), 0.100, BRASS, BRONZE_D, 10)
	for arc in [Vector2(0.28, PI - 0.2), Vector2(PI + 0.2, TAU - 0.28)]:
		_lames(hips, "MetalSkirt", [0.04, 0.224, 0.198], [-0.40, 0.294, 0.264], 5, BRONZE, BRONZE_D, arc)
	for s in ["L", "R"]:
		var out := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_lames(sh, "MetalSleeve", [0.02, 0.145, 0.155], [-0.23, 0.150, 0.160], 3, BRONZE_D, BRONZE)
		_ball(sh, "MetalPauldron", Vector3(0.36, 0.25, 0.37), Vector3(0.04 * out, 0.05, 0), BRONZE)
		_disc(sh, Vector3(0.050 * out, 0.055, 0.180), 0.062, BRASS, PATINA, 8)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.21, 0.17, 0.22), Vector3(0, 0.01, 0.03), BRASS)
	_loft(spine, "MetalGorget", [[0.56, 0.135, 0.130], [0.49, 0.205, 0.170], [0.43, 0.225, 0.180]], BRONZE)
	P._long_cape(root, PATINA.darkened(0.12), BRASS, 1.10, 0.42)
	P._marks(root, 0.262)
	R._stout(root)


## 青銅圓盔，額前一排往上散開的日芒片，鎖子面簾只露眼睛
static func helm_o_bahru(root: Node3D) -> void:
	var head := P._face_m(root, Color(0.10, 0.08, 0.07), 0, TAN)
	_aventail(head, BRONZE_D, 0.80)
	_loft(head, "Mail", [[0.105, 0.142, 0.158], [0.0, 0.156, 0.168], [-0.10, 0.20, 0.185]], BRONZE_D)
	_loft(head, "MetalDome", [[0.395, 0.012, 0.012], [0.370, 0.080, 0.083], [0.31, 0.135, 0.140], [0.20, 0.160, 0.165]], BRONZE)
	_loft(head, "MetalBrow", [[0.246, 0.163, 0.168], [0.200, 0.170, 0.175]], BRASS)
	for k in 7:
		var a := lerpf(-0.95, 0.95, k / 6.0)
		var h := 0.17 - 0.045 * absf(a)
		_box(head, "MetalRay", Vector3(0.042, h, 0.016), Vector3(sin(a) * 0.180, 0.235 + h * 0.5, cos(a) * 0.172), BRASS.lightened(0.05), Vector3(6, rad_to_deg(a), -22 * a))
	_plume(head, "TeamStreamer", TEAM, 0.40, 4)


## 長柄大刀：青銅護手做成日輪
static func weapon_o_bahru(root: Node3D) -> void:
	O.weapon_long_blade(root)
	var w := _j(root, "WeaponMount")
	_cyl(w, "MetalSun", 0.095, 0.095, 0.030, Vector3(0, 1.225, 0), BRASS, Vector3(90, 0, 0))
	_ball(w, "Tassel", Vector3(0.10, 0.22, 0.10), Vector3(0, 1.02, 0), PATINA)


# ---------------------------------------------------------------------------
# 黑林鐵騎
# ---------------------------------------------------------------------------
## 莫拉戈（鐵角部首領、蠻族聯盟盟主）：黑鐵重甲銅邊、及膝的炭黑長披風，胸前四色結繩＝四個文化群的盟約
static func armor_f_moragh(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F.F_IRON_D, "arm_n": "MetalUpper", "fore": F.F_IRON_L, "fore_n": "MetalBracer", "glove": F.F_IRON_D, "thigh": F.F_MAIL, "shin": F.F_IRON_L, "shin_n": "MetalGreave", "boot": F.F_IRON_D, "w": 1.20})
	_loft(spine, "MetalCuirass", [[0.50, 0.14, 0.13], [0.44, 0.252, 0.178], [0.27, 0.262, 0.228], [0.09, 0.214, 0.186], [0.0, 0.226, 0.194]], F.F_IRON)
	_lames(hips, "MetalScale", [0.10, 0.228, 0.196], [-0.26, 0.302, 0.270], 4, F.F_IRON, F.F_SCALE_D)
	_loft(hips, "MetalHem", [[-0.245, 0.306, 0.274], [-0.285, 0.314, 0.282]], F.F_COPPER)
	F._f_belt(root, 0.242, 0.210, F.F_COPPER)
	F._pauldrons(root, 1.32, 4, F.F_IRON_L, F.F_IRON_D, F.F_COPPER)
	P._long_cape(root, Color(0.105, 0.100, 0.105), F.F_COPPER, 1.12, 0.52)
	F._fur_collar(root, Vector2(0.280, 0.180), 0.475, 0.150, F.F_FUR_B, F.F_FUR_BL, false)
	# 四色結繩：從兩肩銅釦垂成一個弧，下面四條穗
	F._clasps(root, 0.200, F.F_COPPER)
	for k in 16:
		var t := k / 15.0
		_ball(spine, "Rope", Vector3(0.046, 0.046, 0.036), Vector3(lerpf(0.115, -0.115, t), 0.365 - 0.100 * sin(t * PI), 0.232 + 0.012 * sin(t * PI)), PACT[k % 4])
	for k in 4:
		var x := 0.075 - 0.050 * k
		_ball(spine, "MetalBead", Vector3(0.042, 0.042, 0.036), Vector3(x, 0.232, 0.250), F.F_COPPER)
		_box(spine, "Tassel", Vector3(0.038, 0.185, 0.022), Vector3(x, 0.125, 0.246), PACT[k], Vector3(3, 0, 0))
	P._marks(root, 0.232)


## 敞面黑鐵盔，一圈往上收攏的鐵角像一頂冠，兩側的最大；灰白長鬍編成一束
static func helm_f_moragh(root: Node3D) -> void:
	var grey := Color(0.40, 0.385, 0.36)
	var head := P._face_m(root, grey, 2, P.FACE.darkened(0.08))
	P._braid(head, grey, Vector3(0, -0.20, 0.135), Vector3(0, -0.052, 0.006), 3, 0.072, F.F_COPPER)
	F._f_aventail(head, 0.78, 1.04)
	F._dome(head, 0.20, 0.400, 0.158, 0.166, F.F_IRON)
	_loft(head, "MetalBrow", [[0.258, 0.160, 0.168], [0.204, 0.168, 0.177]], F.F_COPPER)
	_box(head, "MetalNasal", Vector3(0.036, 0.11, 0.03), Vector3(0, 0.175, 0.175), F.F_COPPER)
	for s in [1.0, -1.0]:
		_cyl(head, "MetalHornBase", 0.050, 0.060, 0.05, Vector3(0.158 * s, 0.275, -0.01), F.F_COPPER, Vector3(0, 0, -70 * s))
		F._horn(head, "MetalHorn", Vector3(0.165 * s, 0.280, -0.01), [Vector3(0.95 * s, 0.35, 0), Vector3(0.55 * s, 0.95, 0), Vector3(-0.05 * s, 1.0, 0.0), Vector3(-0.55 * s, 0.9, 0.05)], 0.098, 0.050, F.F_IRON_L, F.F_BONE)
		F._horn(head, "MetalHorn", Vector3(0.080 * s, 0.300, 0.130), [Vector3(0.15 * s, 1.0, 0.30), Vector3(0.0, 1.0, 0.0)], 0.080, 0.030, F.F_IRON_L, F.F_BONE)
		F._horn(head, "MetalHorn", Vector3(0.100 * s, 0.300, -0.120), [Vector3(0.2 * s, 1.0, -0.35), Vector3(0.0, 1.0, 0.0)], 0.080, 0.030, F.F_IRON_L, F.F_BONE)
	_loft(head, "TeamBand", [[0.300, 0.144, 0.152], [0.262, 0.156, 0.164]], TEAM)
	F._team_tail(head, 0.24, -0.19)


## 黑鐵圓盾：四段盾緣各塗一個文化群的顏色，中間銅角
static func shield_f_moragh(root: Node3D) -> void:
	F.shield_cav_horn(root)
	var mt := _j(root, "ShieldMount")
	for k in 24:
		var a := TAU * (k + 0.5) / 24.0
		_box(mt, "PactRim", Vector3(0.022, 0.094, 0.048), Vector3(0.084, sin(a) * 0.330, -0.03 + cos(a) * 0.330), PACT[int(k / 6.0)], Vector3(-rad_to_deg(a), 0, 0))


static func lance_f_moragh(root: Node3D) -> void:
	F.lance_ironhorn(root)
	var w := _j(root, "WeaponMount")
	for k in 4:
		_box(w, "Lance__PactCloth", Vector3(0.034, 0.24 - 0.02 * k, 0.012), Vector3(0.050 + 0.036 * k, 1.24 - 0.01 * k, 0), PACT[k], Vector3(0, 0, 8 + 5 * k))


## 烏爾瑪（鐵角部的重步兵頭領）：身形像一堵牆，疊片鐵甲、超大鐵護肩，皮戰裙，沒有披風
static func armor_f_ulmar(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F.F_MAIL, "arm_n": "MailUpper", "fore": F.F_IRON, "fore_n": "MetalBracer", "glove": F.F_LEATHER_D, "thigh": F.F_MAIL, "shin": F.F_IRON, "shin_n": "MetalGreave", "boot": F.F_LEATHER_D, "w": 1.22})
	_lames(spine, "MetalPlates", [0.45, 0.246, 0.180], [0.0, 0.234, 0.202], 4, F.F_IRON_L.darkened(0.08), F.F_IRON_D)
	for k in 9:
		var a := TAU * (k + 0.5) / 9.0
		_box(hips, "Skirt", Vector3(0.155, 0.36, 0.028), Vector3(sin(a) * 0.252, -0.12, cos(a) * 0.222), F.F_LEATHER if k % 2 else F.F_LEATHER_D, Vector3(-9 * cos(a), rad_to_deg(a), 9 * sin(a)))
		_ball(hips, "MetalStud", Vector3(0.050, 0.050, 0.030), Vector3(sin(a) * 0.286, -0.235, cos(a) * 0.256), F.F_IRON_L)
	F._f_belt(root, 0.250, 0.218, F.F_IRON_L)
	F._pauldrons(root, 1.46, 4, F.F_IRON_L, F.F_IRON_D)
	_loft(spine, "MetalGorget", [[0.60, 0.150, 0.150], [0.50, 0.205, 0.175], [0.43, 0.245, 0.185]], F.F_IRON)
	P._marks(root, 0.262)
	R._stout(root)


## 平頂桶盔，右邊一根粗角、左邊那根斷了只剩一截，盔下露出紅褐大鬍
static func helm_f_ulmar(root: Node3D) -> void:
	var head := F._head_face(root, F.F_BEARD, 1.5)
	_ball(head, "Beard", Vector3(0.24, 0.24, 0.12), Vector3(0, -0.055, 0.105), F.F_BEARD)
	F._f_aventail(head, 0.70, 1.08)
	_loft(head, "MetalHelm", [[0.375, 0.010, 0.010], [0.370, 0.115, 0.122], [0.345, 0.150, 0.158], [0.20, 0.162, 0.172]], F.F_IRON)
	_loft(head, "MetalGoggles", [[0.225, 0.160, 0.172], [0.105, 0.158, 0.176]], F.F_IRON_L, Vector2(-1.15, 1.15), 10)
	for s in [1.0, -1.0]:
		_ball(head, "Slit", Vector3(0.080, 0.052, 0.05), Vector3(0.060 * s, 0.165, 0.155), DARK)
		_cyl(head, "MetalHornBase", 0.056, 0.064, 0.06, Vector3(0.158 * s, 0.290, 0), F.F_IRON_D, Vector3(0, 0, -78 * s))
	F._horn(head, "Horn", Vector3(-0.175, 0.292, 0), [Vector3(-1.0, 0.05, 0), Vector3(-0.8, 0.55, 0.15), Vector3(-0.35, 1.0, 0.25), Vector3(0.0, 1.0, 0.3)], 0.092, 0.052, F.F_BONE.darkened(0.25), F.F_BONE)
	_cyl(head, "Horn", 0.040, 0.050, 0.075, Vector3(0.215, 0.296, 0), F.F_BONE.darkened(0.25), Vector3(0, 0, -84))
	_loft(head, "TeamBand", [[0.318, 0.152, 0.161], [0.272, 0.158, 0.167]], TEAM)
	F._team_tail(head, 0.25, -0.19)


## 博爾維（烏木部首領，森林伏擊的弓手）：烏木片編的甲、深棕及膝兜帽披風
static func armor_f_borvik(root: Node3D) -> void:
	Q._coat(root, {"coat": F.F_PINE_D.lightened(0.02), "hem": F.F_LEATHER, "arm": F.F_PINE_D, "fore": F.F_LEATHER, "low": -0.40, "w": 1.06, "thigh": F.F_LEATHER_D, "shin": F.F_LEATHER, "belt": F.F_LEATHER, "buckle": F.F_BONE})
	var spine := _j(root, "Spine")
	_lames(spine, "Pad", [0.43, 0.226, 0.170], [0.03, 0.216, 0.188], 5, EBONY.lightened(0.10), EBONY)
	for x in [-0.085, 0.0, 0.085]:      # 編甲片的淺色皮繩
		for k in 4:
			_box(spine, "Cord", Vector3(0.018, 0.045, 0.018), Vector3(x, 0.355 - 0.085 * k, 0.205 - 0.3 * absf(x) * 0.2), F.F_BONE.darkened(0.2), Vector3(0, 0, 18 if k % 2 else -18))
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "Pad", [0.11, 0.115, 0.125], [-0.13, 0.142, 0.152], 3, EBONY.lightened(0.10), EBONY)
	P._long_cape(root, EBONY.lightened(0.05), F.F_LEATHER_D, 1.04, 0.40)
	_loft(spine, "Cape", [[0.55, 0.130, 0.125], [0.485, 0.205, 0.165], [0.420, 0.250, 0.190]], EBONY.lightened(0.05))
	P._marks(root, 0.212)


## 兜帽底下戴著一張烏木刻的狼面具：長吻、立耳、淺色刻線
static func helm_f_borvik(root: Node3D) -> void:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.0), SKIN.darkened(0.10))
	V._cowl(head, EBONY.lightened(0.05), F.F_LEATHER_D, 0.92, 0.0)
	_loft(head, "Wood", [[0.265, 0.135, 0.150], [0.14, 0.142, 0.176], [0.03, 0.105, 0.160], [-0.04, 0.060, 0.120]], EBONY.lightened(0.20), Vector2(-1.15, 1.15), 10)
	_box(head, "Wood", Vector3(0.090, 0.075, 0.150), Vector3(0, 0.085, 0.215), EBONY.lightened(0.24), Vector3(12, 0, 0))
	_box(head, "Wood", Vector3(0.070, 0.028, 0.110), Vector3(0, 0.030, 0.205), EBONY.lightened(0.12), Vector3(12, 0, 0))
	_box(head, "Slit", Vector3(0.045, 0.030, 0.030), Vector3(0, 0.102, 0.290), DARK)
	for s in [1.0, -1.0]:
		_box(head, "Slit", Vector3(0.062, 0.030, 0.04), Vector3(0.066 * s, 0.168, 0.158), Color(0.62, 0.44, 0.12), Vector3(0, 18 * s, 22 * s))
		_box(head, "Mark", Vector3(0.080, 0.016, 0.03), Vector3(0.068 * s, 0.212, 0.156), F.F_BONE, Vector3(0, 18 * s, 24 * s))
		_box(head, "Mark", Vector3(0.012, 0.013, 0.105), Vector3(0.048 * s, 0.086, 0.215), F.F_BONE, Vector3(12, 0, 0))
		_slab(head, "Wood", [[0.050 * s, 0.345], [0.150 * s, 0.315], [0.125 * s, 0.475]], EBONY.lightened(0.18), "blade", 0.060, 0.035)
	_loft(head, "TeamBand", [[0.318, 0.145, 0.160, -0.02], [0.276, 0.162, 0.176, -0.012]], TEAM)
	F._team_tail(head, 0.22, -0.20)


## 瑟爾卡（霜刃部首領，長槍重步兵）：冷銀札甲、霜藍戰裙，肩上一圈灰藍短毛，背後短披風
static func armor_f_selka(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": FROST_D, "arm_n": "MetalUpper", "fore": FROST, "fore_n": "MetalBracer", "glove": F.F_IRON_D, "thigh": F.F_MAIL, "shin": FROST, "shin_n": "MetalGreave", "boot": F.F_IRON_D, "w": 1.08})
	_lames(spine, "MetalScale", [0.45, 0.226, 0.168], [0.0, 0.212, 0.184], 5, FROST, FROST_D)
	_lames(hips, "MetalScale", [0.10, 0.212, 0.184], [-0.36, 0.296, 0.262], 5, FROST, FROST_D)
	_box(hips, "SkirtFront", Vector3(0.17, 0.52, 0.03), Vector3(0, -0.20, 0.250), Color(0.15, 0.22, 0.30), Vector3(-11, 0, 0))
	for s in [1.0, -1.0]:                # 兩道並排的白刃紋
		_slab(_j(root, "Hips"), "SkirtMark", [[0.014 * s, -0.02], [0.046 * s, -0.02], [0.050 * s, -0.26], [0.026 * s, -0.36], [0.012 * s, -0.24]], F.F_BONE, "blade", 0.290, 0.016)
	F._f_belt(root, 0.226, 0.198, F.F_BONE)
	F._pauldrons(root, 1.12, 3, FROST, FROST_D)
	_cloak(spine, -0.16, Color(0.15, 0.22, 0.30), F.F_BONE)
	P._collar(root, Color(0.20, 0.27, 0.35), Color(0.15, 0.20, 0.27), Vector2(0.255, 0.170), 0.105, 0.420)
	P._marks(root, 0.240)


## 鐵額冠前面兩片並立的短刃，亞麻白的長髮編成一條粗辮垂在背後（搭在胸前縮小後會像鬍子）
static func head_f_selka(root: Node3D) -> void:
	var hair := Color(0.60, 0.545, 0.42)
	var head := P._face_w(root, hair)
	P._hair(head, hair, -0.02, 0.92)
	_loft(head, "MetalCirclet", [[0.262, 0.140, 0.143, -0.008], [0.216, 0.147, 0.150, -0.008]], FROST)
	for s in [1.0, -1.0]:
		_slab(head, "MetalBlade", [[0.008 * s, 0.230], [0.040 * s, 0.230], [0.046 * s, 0.330], [0.022 * s, 0.415], [0.010 * s, 0.340]], Color(0.70, 0.75, 0.80), "blade", 0.150, 0.016)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.10, 0.14, 0.03), Vector3(0.02 * k, 0.17 - 0.12 * k, -0.165 - 0.02 * k), TEAM, Vector3(10, 0, 6))
	P._braid(_j(root, "Spine"), hair, Vector3(0.0, 0.470, -0.215), Vector3(0.0, -0.066, -0.016), 7, 0.090, FROST)


## 德拉干（赤蹄部首領，高速重騎）：炭黑鱗甲、暗紅罩袍與長披風，靴口與腰側掛著馬蹄鐵
static func armor_f_dragan(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F.F_MAIL, "arm_n": "MailUpper", "fore": F.F_IRON_D, "fore_n": "MetalBracer", "glove": F.F_LEATHER_D, "thigh": HOOF.darkened(0.35), "shin": F.F_IRON_D, "shin_n": "MetalGreave", "boot": F.F_LEATHER_D, "w": 1.10})
	_lames(spine, "MetalScale", [0.45, 0.224, 0.168], [0.0, 0.218, 0.188], 6, F.F_IRON_D.lightened(0.05), F.F_IRON_D)
	_loft(spine, "Tabard", [[0.42, 0.236, 0.180], [0.24, 0.240, 0.208], [0.02, 0.224, 0.196]], HOOF, Vector2(-0.62, 0.62), 6)
	_loft(hips, "Tabard", [[0.06, 0.226, 0.198], [-0.26, 0.288, 0.254]], HOOF)
	_loft(hips, "CoatHem", [[-0.235, 0.290, 0.256], [-0.285, 0.298, 0.264]], F.F_IRON_D)
	F._f_belt(root, 0.236, 0.206, F.F_IRON_L)
	for q in [[spine, Vector3(0, 0.225, 0.226), 0.074], [hips, Vector3(-0.215, -0.07, 0.200), 0.052]]:
		for k in 9:                       # 馬蹄鐵：開口朝下的弧
			var a := lerpf(-2.35, 2.35, k / 8.0)
			_ball(q[0], "MetalShoe", Vector3(0.040, 0.040, 0.026), q[1] + Vector3(sin(a) * q[2] * 0.88, cos(a) * q[2], 0), F.F_BONE.darkened(0.12))
	F._pauldrons(root, 1.16, 3, F.F_IRON_D.lightened(0.05), F.F_IRON_D, HOOF.lightened(0.08))
	P._long_cape(root, HOOF, F.F_IRON_D, 1.06, 0.40, HOOF.darkened(0.25))
	P._marks(root, 0.232)


## 尖圓鐵盔、暗紅布面甲（釘滿鐵釘的紅布罩住下半張臉），盔後一束紅馬尾
static func helm_f_dragan(root: Node3D) -> void:
	var head := P._face_m(root, Color(0.10, 0.08, 0.075), 0)
	F._f_aventail(head, 0.55, 1.05)
	_loft(head, "Scarf", [[0.118, 0.142, 0.160], [0.02, 0.150, 0.180], [-0.09, 0.150, 0.178]], HOOF, Vector2(-1.35, 1.35), 10)
	for r in 3:
		for k in 5:
			var a := lerpf(-0.95, 0.95, k / 4.0)
			_ball(head, "MetalStud", Vector3(0.024, 0.024, 0.018), Vector3(sin(a) * 0.150, 0.078 - 0.060 * r, cos(a) * 0.178), F.F_IRON_L)
	_loft(head, "MetalSkull", [[0.470, 0.012, 0.012], [0.41, 0.080, 0.085], [0.32, 0.138, 0.146], [0.20, 0.161, 0.170]], F.F_IRON_D.lightened(0.04))
	_loft(head, "MetalBrow", [[0.246, 0.163, 0.172], [0.200, 0.170, 0.180]], F.F_IRON_L)
	_cyl(head, "MetalSocket", 0.026, 0.034, 0.07, Vector3(0, 0.48, 0), F.F_IRON_L)
	for k in 7:
		_ball(head, "Hair", Vector3(0.100, 0.155, 0.100), Vector3(0, 0.540 - 0.016 * k * k, -0.030 - 0.048 * k), HOOF.lightened(0.07 * (k % 2)))
	_loft(head, "TeamBand", [[0.305, 0.146, 0.154], [0.262, 0.158, 0.166]], TEAM)


static func shield_f_dragan(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.33, 0.33, -0.03), F.F_LEATHER_D, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.355, 0.355, -0.03), F.F_IRON_D, "shield", 0.03, 0.05)
	_slab(mt, "Face", _oval(0.315, 0.315, -0.03), HOOF, "shield", 0.045, 0.05)
	for k in 11:
		var a := lerpf(-2.35, 2.35, k / 10.0)
		_ball(mt, "MetalShoe", Vector3(0.028, 0.070, 0.070), Vector3(0.090, sin(a) * 0.150, -0.05 + cos(a) * 0.165), F.F_BONE.darkened(0.12))
	_box(mt, "TeamBand", Vector3(0.025, 0.40, 0.085), Vector3(0.094, 0, 0.205), TEAM)


# ---------------------------------------------------------------------------
# 裂海山嶺
# ---------------------------------------------------------------------------
## 共用的底：貼身布衣、短下襬、輕皮甲。o：c 衣色、cd 深色、vest 皮甲、w、low
static func _ridge(root: Node3D, c: Color, cd: Color, vest: Color, w := 1.0, low := -0.20) -> void:
	Q._coat(root, {"coat": c, "hem": cd, "arm": c.darkened(0.06), "fore": V.HIDE, "vest": vest, "low": low, "wide": 0.95, "w": w, "thigh": cd, "shin": cd.lightened(0.04), "belt": V.HIDE_D, "buckle": IRON})
	V._boots(root, V.HIDE, cd)


## 基恩塔（斷崖部首領，攀崖的老獵人）：岩灰短衣、山羊毛短披肩，斜背麻繩與鐵鉤
static func armor_m_kiern(root: Node3D) -> void:
	_ridge(root, CLIFF, V.STONE_D, V.HIDE, 1.08)
	var spine := _j(root, "Spine")
	V._rope_sling(spine, Vector2(0.232, 0.204))
	V._coil(root, 0.230)
	P._collar(root, V.GOAT, V.GOAT_D, Vector2(0.255, 0.180), 0.145, 0.445)
	for k in 3:              # 右腰一把岩釘
		_cyl(_j(root, "Hips"), "MetalPiton", 0.004, 0.018, 0.17, Vector3(-0.205 + 0.010 * k, -0.06, 0.130 - 0.050 * k), IRON, Vector3(180, 0, 8))
	for s in ["L", "R"]:
		_ball(_j(root, "Knee" + s), "Pad", Vector3(0.19, 0.16, 0.19), Vector3(0, 0.02, 0.03), V.HIDE_L)
	P._marks(root, 0.196)


## 皮盔兩側一對向後捲一圈的大山羊角，灰白短鬍
static func helm_m_kiern(root: Node3D) -> void:
	var head := P._face_m(root, V.GOAT.darkened(0.12), 1, TAN)
	_ball(head, "Beard", Vector3(0.12, 0.17, 0.08), Vector3(0, -0.080, 0.110), V.GOAT.darkened(0.12))
	_loft(head, "Pad", [[0.385, 0.010, 0.010], [0.360, 0.080, 0.083], [0.29, 0.140, 0.145], [0.20, 0.157, 0.162]], V.HIDE)
	_loft(head, "MetalBrow", [[0.250, 0.158, 0.163], [0.206, 0.166, 0.171]], IRON)
	_loft(head, "Lappet", [[0.21, 0.158, 0.162], [0.02, 0.160, 0.156]], V.HIDE_L, Vector2(1.15, TAU - 1.15))
	for s in [1.0, -1.0]:
		for k in 20:         # 往後、往下、再繞到臉旁
			var t := k / 19.0
			var a := lerpf(1.20, 6.10, t)
			var r := lerpf(0.130, 0.078, t)
			_ball(head, "Horn", Vector3.ONE * lerpf(0.108, 0.040, t), Vector3((0.150 + 0.060 * t) * s, 0.200 + sin(a) * r, -0.055 + cos(a) * r), V.GOAT_D if k % 3 else V.GOAT_D.lightened(0.16))
	_loft(head, "TeamBand", [[0.292, 0.140, 0.145], [0.256, 0.154, 0.159]], TEAM)


## 托蘭（斷崖部的隘口守將）：粗壯，灰石色羊毛短袍、鐵片胸甲，腰上纏三圈粗麻繩
static func armor_m_toran(root: Node3D) -> void:
	_ridge(root, V.STONE.darkened(0.10), V.STONE_D, V.HIDE_D, 1.18, -0.26)
	var spine := _j(root, "Spine")
	_lames(spine, "MetalPlates", [0.42, 0.216, 0.165], [0.10, 0.208, 0.182], 3, IRON, IRON_D, Vector2(-1.35, 1.35))
	for y in [0.10, 0.055, 0.010]:
		for k in 20:
			var a := TAU * k / 20.0
			_ball(_j(root, "Hips"), "Rope", Vector3(0.066, 0.044, 0.050), Vector3(sin(a) * 0.220, y, cos(a) * 0.194), V.ROPE if k % 3 else V.ROPE.darkened(0.3))
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalPauldron", [0.11, 0.115, 0.125], [-0.13, 0.150, 0.160], 3, IRON, IRON_D)
	V._capelet(spine, Vector2(0.262, 0.185), 0.385, CLIFF.darkened(0.15), V.STONE_D, true)
	P._marks(root, 0.222)
	R._stout(root)


## 剃短的頭、連到下巴的黑絡腮鬍，額頭一條鐵片護額
static func head_m_toran(root: Node3D) -> void:
	var hair := Color(0.13, 0.10, 0.085)
	var head := P._face_m(root, hair, 1)
	_loft(head, "Stubble", [[0.300, 0.001, 0.001, -0.01], [0.285, 0.075, 0.078, -0.01], [0.235, 0.127, 0.128, -0.012], [0.20, 0.132, 0.133, -0.012]], hair)
	_loft(head, "Beard", [[0.20, 0.133, 0.134, -0.010], [0.02, 0.138, 0.140, -0.004]], hair, Vector2(0.95, TAU - 0.95))
	_box(head, "MetalFront", Vector3(0.150, 0.055, 0.022), Vector3(0, 0.236, 0.146), IRON.lightened(0.10))
	V._team_band(head, 0.236, 0.134, 0.136)


## 瑪芮恩（潮刃部首領，海岸突襲）：深藍貼身衣、浪白鋸齒邊短披肩，胸前一片磨亮的貝殼
static func armor_m_maren(root: Node3D) -> void:
	_ridge(root, TIDE, TIDE.darkened(0.35), V.HIDE_D.lightened(0.04), 1.0, -0.22)
	var spine := _j(root, "Spine")
	_wave_cape(spine, Vector2(0.262, 0.190), 0.350)
	_ball(spine, "Shell", Vector3(0.085, 0.075, 0.035), Vector3(0, 0.265, 0.210), FOAM)
	_box(_j(root, "Hips"), "Tabard", Vector3(0.13, 0.32, 0.022), Vector3(-0.09, -0.12, 0.196), FOAM.darkened(0.12), Vector3(-8, -14, -4))
	P._marks(root, 0.196)


## 深藍短披肩，下緣一圈往同一邊倒的白色浪尖
static func _wave_cape(spine: Node3D, r: Vector2, low: float) -> void:
	_loft(spine, "Cape", [[0.53, 0.115, 0.115], [0.485, r.x * 0.72, r.y * 0.80], [0.43, r.x * 0.96, r.y * 0.96], [low, r.x * 1.05, r.y * 1.10]], TIDE.lightened(0.05), Vector2(-PI, PI), 18)
	_loft(spine, "CapeWave", [[low + 0.045, r.x * 1.050, r.y * 1.095], [low, r.x * 1.065, r.y * 1.115]], FOAM, Vector2(-PI, PI), 18)
	for k in 16:
		var a := TAU * (k + 0.5) / 16.0
		_box(spine, "CapeWave", Vector3(0.058, 0.080, 0.020), Vector3(sin(a) * r.x * 1.05, low - 0.022, cos(a) * r.y * 1.10), FOAM, Vector3(0, rad_to_deg(atan2(sin(a) / r.x, cos(a) / r.y)), 38))


## 被海風吹到一邊的深褐短髮、浪白抹額，右頰一道深藍彩紋
static func head_m_maren(root: Node3D) -> void:
	var hair := Color(0.20, 0.115, 0.075)
	var head := P._face_w(root, hair)
	P._hair(head, hair, 0.02, 0.88)
	for k in 5:
		_ball(head, "Hair", Vector3(0.105, 0.085, 0.130), Vector3(-0.055 - 0.028 * k, 0.290 - 0.036 * k, 0.050 - 0.030 * k), hair if k % 2 else hair.lightened(0.07), Vector3(0, 0, 30))
	_loft(head, "Headband", [[0.246, 0.140, 0.142, -0.008], [0.216, 0.143, 0.145, -0.008]], FOAM)
	_box(head, "Paint", Vector3(0.055, 0.015, 0.02), Vector3(-0.070, 0.090, 0.113), TIDE.lightened(0.15), Vector3(0, -28, 10))
	for k in 2:
		_box(head, "TeamTail", Vector3(0.10, 0.14, 0.03), Vector3(0.02 * k, 0.17 - 0.12 * k, -0.165 - 0.02 * k), TEAM, Vector3(10, 0, 6))


## 深藍圓盾，兩排鋸齒浪
static func shield_m_wave(root: Node3D) -> void:
	var mt := _round_shield(root, 0.30, IRON_D, TIDE, IRON, true)
	for q in [[0.075, 5], [-0.165, 4]]:
		for k in q[1]:
			var y: float = (k - (q[1] - 1) * 0.5) * 0.088
			_slab(mt, "Wave", [[y - 0.044, q[0] - 0.045], [y + 0.044, q[0] - 0.045], [y + 0.040, q[0] + 0.045]], FOAM, "shield", 0.084, 0.012)


## 布蘭諾（潮刃部的登岸先鋒）：高壯，赤膊套一件海豹皮背心，魚網斜披，鯊魚牙項鍊
static func armor_m_brannoc(root: Node3D) -> void:
	_ridge(root, TIDE.darkened(0.10), V.HIDE_D, Color(0.155, 0.165, 0.185), 1.20, -0.22)
	var spine := _j(root, "Spine")
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Face", [[0.05, 0.078, 0.078], [-0.02, 0.108, 0.108], [-0.30, 0.080, 0.080]], TAN)
		_loft(_j(root, "Shoulder" + s), "Paint", [[-0.09, 0.106, 0.106], [-0.125, 0.103, 0.103]], TIDE.lightened(0.10))
	for k in 7:
		var a := lerpf(-0.85, 0.85, k / 6.0)
		_cyl(spine, "Bone", 0.022, 0.002, 0.090, Vector3(sin(a) * 0.185, 0.370 - 0.085 * cos(a), 0.210 - 0.045 * absf(a)), FOAM, Vector3(0, 0, 14 * a))
	for k in 7:              # 背後披著一片魚網：兩個方向的麻繩交錯
		for m in [1.0, -1.0]:
			_box(spine, "Rope", Vector3(0.012, 0.40, 0.012), Vector3(-0.168 + 0.056 * k, 0.215, -0.226 if m > 0 else -0.236), V.ROPE if m > 0 else V.ROPE.darkened(0.15), Vector3(4, 0, 24 * m))
	for y in [0.415, 0.020]:
		_box(spine, "Rope", Vector3(0.40, 0.022, 0.022), Vector3(0, y, -0.222), V.ROPE)
	V._coil(root, 0.235)
	P._marks(root, 0.222)
	R._stout(root)


## 沙黃亂髮往後紮、濃密沙黃鬍，深藍頭巾
static func head_m_brannoc(root: Node3D) -> void:
	var hair := Color(0.47, 0.34, 0.16)
	var head := P._face_m(root, hair, 1, TAN.lightened(0.05))
	_ball(head, "Beard", Vector3(0.21, 0.19, 0.13), Vector3(0, -0.045, 0.095), hair)
	P._hair(head, hair, -0.08, 1.05)
	_loft(head, "Scarf", [[0.325, 0.010, 0.010, -0.01], [0.300, 0.095, 0.099, -0.01], [0.225, 0.143, 0.146, -0.008]], TIDE.lightened(0.04))
	_loft(head, "CapeWave", [[0.236, 0.143, 0.146, -0.008], [0.216, 0.146, 0.149, -0.008]], FOAM)
	V._team_band(head, 0.262, 0.138, 0.141)


## 柯爾凡（灰隼部首領，斥候與弩手）：淺灰羽片長披風，左肩停著一隻隼
static func armor_m_corvan(root: Node3D) -> void:
	_ridge(root, V.FEATHER_D.lightened(0.04), V.FEATHER_D.darkened(0.2), V.STONE_D.lightened(0.05), 1.0, -0.24)
	var spine := _j(root, "Spine")
	P._long_cape(root, V.FEATHER.darkened(0.10), V.FEATHER_D, 0.98, 0.30)
	for row in 3:
		for k in 9:
			var a := lerpf(1.95, TAU - 1.95, (k + 0.5 * (row % 2)) / 8.5)
			_ball(spine, "Feather", Vector3(0.105, 0.20, 0.030), Vector3(sin(a) * (0.285 + 0.014 * row), 0.36 - 0.135 * row, cos(a) * (0.215 + 0.030 * row) - 0.02 * row), V.FEATHER if (k + row) % 2 else V.FEATHER_D.lightened(0.10), Vector3(0, rad_to_deg(a), 0))
	_loft(spine, "Scarf", [[0.545, 0.125, 0.122], [0.485, 0.205, 0.165], [0.430, 0.225, 0.172]], V.STONE_D)
	# 左肩的隼：掛在脊椎上，手臂動的時候不會跟著翻
	var at := Vector3(0.285, 0.505, 0.00)
	_ball(spine, "Pad", Vector3(0.17, 0.06, 0.19), at + Vector3(0, -0.060, 0), V.HIDE)
	_ball(spine, "Bird", Vector3(0.115, 0.205, 0.125), at + Vector3(0, 0.060, -0.010), V.FEATHER_D.lightened(0.05), Vector3(14, 0, 0))
	_ball(spine, "BirdChest", Vector3(0.090, 0.140, 0.070), at + Vector3(0, 0.060, 0.034), P.WHITE_FUR)
	_ball(spine, "BirdHead", Vector3(0.090, 0.085, 0.095), at + Vector3(0, 0.180, 0.020), V.FEATHER_D)
	_cyl(spine, "BirdBeak", 0.002, 0.018, 0.045, at + Vector3(0, 0.172, 0.078), Color(0.62, 0.42, 0.10), Vector3(115, 0, 0))
	_box(spine, "BirdTail", Vector3(0.070, 0.16, 0.020), at + Vector3(0, -0.055, -0.100), V.FEATHER_D, Vector3(20, 0, 0))
	P._marks(root, 0.196)


## 灰白短髮往後梳，瘦臉、短山羊鬍，額前插一根隼羽的皮帶
static func head_m_corvan(root: Node3D) -> void:
	var hair := Color(0.37, 0.375, 0.38)
	var head := P._face_m(root, hair, 0)
	_ball(head, "Beard", Vector3(0.070, 0.095, 0.055), Vector3(0, -0.010, 0.110), hair)
	P._hair(head, hair, -0.03, 1.02)
	_loft(head, "Pad", [[0.226, 0.139, 0.141, -0.008], [0.198, 0.142, 0.144, -0.008]], V.HIDE_D)
	_box(head, "Feather", Vector3(0.018, 0.21, 0.055), Vector3(-0.130, 0.330, -0.060), V.FEATHER.lightened(0.15), Vector3(-30, 0, 14))
	_box(head, "FeatherTip", Vector3(0.020, 0.060, 0.055), Vector3(-0.160, 0.430, -0.122), V.FEATHER_D, Vector3(-30, 0, 14))
	V._team_band(head, 0.250, 0.131, 0.133)


## 西提司（蛇影部首領，滲透與刺殺）：暗紫貼身衣、破布下襬，兩條鱗綠皮繩像蛇一樣纏著手臂
static func armor_m_sythis(root: Node3D) -> void:
	_ridge(root, VIPER, VIPER_D, VIPER_D.lightened(0.03), 0.96, -0.12)
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		var h := 0.28 + 0.075 * (k * 7 % 4)
		_box(hips, "Skirt", Vector3(0.120, h, 0.02), Vector3(sin(a) * 0.215, 0.05 - h * 0.5, cos(a) * 0.190), VIPER if k % 2 else VIPER_D, Vector3(-9 * cos(a), rad_to_deg(a), 9 * sin(a)))
	for s in ["L", "R"]:
		for q in [["Shoulder", 0.082, -0.04, -0.28], ["Elbow", 0.076, -0.01, -0.21]]:
			for k in 26:
				var t := k / 25.0
				var a := t * TAU * 1.5
				_ball(_j(root, q[0] + s), "Coil", Vector3(0.040, 0.040, 0.040), Vector3(sin(a) * q[1], lerpf(q[2], q[3], t), cos(a) * q[1]), SCALE_GREEN.darkened(0.20 * (k % 2)))
	for k in 18:             # 胸前盤成一個 S 的蛇
		var t := k / 17.0
		_ball(spine, "Coil", Vector3(0.036, 0.040, 0.030), Vector3(0.062 * sin(t * TAU), 0.350 - 0.260 * t, 0.196), SCALE_GREEN.darkened(0.18 * (k % 2)))
	_ball(spine, "Coil", Vector3(0.062, 0.050, 0.040), Vector3(0.020, 0.372, 0.198), SCALE_GREEN)
	V._capelet(spine, Vector2(0.268, 0.188), 0.375, VIPER_D, VIPER, false)
	P._marks(root, 0.206)


## 深兜帽，下半臉是一片刻鱗紋的銅綠面甲，只露眼睛
static func head_m_sythis(root: Node3D) -> void:
	var head := P._face_m(root, Color(0.09, 0.07, 0.08), 0)
	V._cowl(head, VIPER, VIPER_D, 0.72, 0.026)
	_loft(head, "MetalScaleMask", [[0.112, 0.136, 0.154], [0.03, 0.134, 0.168], [-0.055, 0.095, 0.150]], SCALE_GREEN.darkened(0.15), Vector2(-1.2, 1.2), 10)
	for s in [1.0, -1.0]:
		_cyl(head, "Bone", 0.012, 0.001, 0.075, Vector3(0.036 * s, -0.015, 0.168), D_BONE)
	V._team_scarf(root)
