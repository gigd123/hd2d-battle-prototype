class_name LordParts3
extends NationRigs
## 補齊五國 77 位的領主（2026-12-25）：A 9、B 6、C 3、D 2、E 2。格式同 lord_parts.gd，共用零件借 LordParts、LordParts2。
## 愛德華、謝冬、許忠照 Leo 的描述做（檔案最後面），其他都是依各國風格自訂的暫定設計；沒有參考圖，也沒有參考特定人物或作品。
## 西蒙、羅鐵山、葉清河的位子讓給那三位：造型留著給之後的人用，沒有烘圖、不在領主名單。
## 只有村莊的小領主（A 5、B 2、C 3、D 2、E 1）穿得樸素：沒有及膝長披風、沒有金飾、沒有專屬坐騎，靠一件生活物件認人。
## A、B 國與 C 國貴族沒有女性領主（Leo 2026-12-25）。

const P := preload("res://tools/sprite_baker/lord_parts.gd")
const Q := preload("res://tools/sprite_baker/lord_parts_2.gd")

const SETS := {
	# A 瓦爾德馬克王國：四位有城
	"w_a_hobart": ["armor_a_hobart", "helm_a_hobart", "shield_a_hobart", "a_:weapon_sword", "a_:lance_plain"],
	"w_a_clement": ["armor_a_clement", "head_a_clement", "shield_a_clement", "a_:weapon_sword"],
	"w_a_durand": ["armor_a_durand", "head_a_durand", "shield_a_durand", "weapon_a_durand"],
	"w_a_simeon": ["armor_a_simeon", "head_a_simeon", "shield_a_simeon", "a_:weapon_sword", "a_:lance_plain"],
	# A：五位只有村莊
	"w_a_alban": ["armor_a_alban", "head_a_alban", "shield_a_alban", "a_:weapon_sword"],
	"w_a_tobin": ["armor_a_tobin", "head_a_tobin", "shield_a_tobin", "a_:weapon_sword", "a_:lance_plain"],
	"w_a_jerome": ["armor_a_jerome", "head_a_jerome", "shield_a_jerome", "a_:weapon_sword"],
	"w_a_wilbur": ["armor_a_wilbur", "head_a_wilbur", "shield_a_wilbur", "weapon_a_wilbur"],
	"w_a_glenn": ["armor_a_glenn", "head_a_glenn", "a_:quiver_bolts", "a_:weapon_sword"],
	# B 承胤帝國：四位有城、兩位只有村莊
	"w_b_gu": ["armor_b_gu", "head_b_gu", "shield_b_gu", "b_:weapon_hengdao"],
	"w_b_qin": ["armor_b_qin", "helm_b_qin", "shield_b_qin", "b_:weapon_hengdao_cav", "b_:lance_shuo"],
	"w_b_luo": ["armor_b_luo", "head_b_luo", "shield_b_luo", "b_:weapon_shoudao"],
	"w_b_ye": ["armor_b_ye", "helm_b_ye", "shield_b_ye", "weapon_b_ye"],
	"w_b_tian": ["armor_b_tian", "head_b_tian", "b_:shield_rattan", "weapon_b_tian"],
	"w_b_du": ["armor_b_du", "head_b_du", "b_:shield_lacquer", "b_:weapon_hengdao_cav"],
	# C 伊斯卡爾王國貴族：只有村莊
	"w_c_anselm": ["armor_c_anselm", "head_c_anselm", "shield_c_anselm", "c_:weapon_short_sword", "c_:lance_wood"],
	"w_c_tibor": ["armor_c_tibor", "helm_c_tibor", "shield_c_tibor", "c_:weapon_silver_sword", "c_:lance_wood"],
	"w_c_herbert": ["armor_c_herbert", "head_c_herbert", "shield_c_herbert", "c_:weapon_spear_leaf"],
	# D 斯卡德海姆王國：只有村莊
	"w_d_sven": ["armor_d_sven", "head_d_sven", "shield_d_sven", "d_:weapon_bearded_axe"],
	"w_d_oddny": ["body_female", "armor_d_oddny", "head_d_oddny", "shield_d_oddny", "d_:javelins_back", "d_:weapon_bearded_axe"],
	# E 艾森哈特王國：一位有城、一位只有村莊
	"w_e_rudolf": ["armor_e_rudolf", "helm_e_rudolf", "shield_e_rudolf", "e_:weapon_steel_sword"],
	# Leo 2026-12-25 指定的三位
	"w_a_edward": ["armor_a_edward", "head_a_edward", "shield_a_edward", "a_:weapon_sword", "a_:lance_plain"],
	"w_b_xiedong": ["armor_b_xiedong", "head_b_xiedong", "weapon_b_xiedong"],
	"w_b_xuzhong": ["armor_b_xuzhong", "head_b_xuzhong", "shield_b_xuzhong", "bow_b_xuzhong", "b_:weapon_dao_hongyi_cav"],
	"w_e_greta": ["body_female", "armor_e_greta", "head_e_greta", "e_:quiver_bolts", "e_:weapon_xbow_dark", "e_:weapon_iron_sword"],
}
const KEEP_PARTS := {"w_a_glenn": ["Xbow_"], "w_d_oddny": ["Jav_"]}

const COAL := Color(0.12, 0.12, 0.135)         # 霍巴特
const VERD := Color(0.13, 0.27, 0.225)         # 克萊門
const BRICK := Color(0.38, 0.135, 0.075)       # 杜蘭
const MIST := Color(0.27, 0.35, 0.42)          # 西蒙
const OAT := Color(0.40, 0.35, 0.26)           # 奧爾本
const CLOVER := Color(0.19, 0.29, 0.11)        # 托賓
const HORSEHIDE := Color(0.35, 0.215, 0.125)   # 傑洛姆
const WHEAT := Color(0.52, 0.40, 0.17)         # 威伯
const MOSS := Color(0.17, 0.215, 0.105)        # 葛倫
const CINNABAR := Color(0.40, 0.075, 0.055)    # 顧行遠
const STEEL_BLUE := Color(0.16, 0.225, 0.32)   # 秦牧野
const BEAR := Color(0.135, 0.105, 0.09)        # 羅鐵山
const PEAR := Color(0.55, 0.55, 0.51)          # 葉清河
const HEMP := Color(0.42, 0.36, 0.26)          # 田大成
const DUSK := Color(0.21, 0.19, 0.225)         # 杜九
const SUNRISE := Color(0.56, 0.29, 0.075)      # 愛德華
const EARTH := Color(0.25, 0.185, 0.115)       # 謝冬
const JADE_GREY := Color(0.165, 0.205, 0.175)  # 許忠


## 對半的兩色罩袍（右半 c1、左半 c2），接到裙襬 low
static func _halves(root: Node3D, c1: Color, c2: Color, low := -0.36) -> void:
	for q in [[c1, Vector2(-1.15, 0.0)], [c2, Vector2(0.0, 1.15)]]:
		_loft(_j(root, "Spine"), "Tabard", [[0.38, 0.226, 0.184], [0.25, 0.234, 0.208], [0.02, 0.204, 0.180]], q[0], q[1], 6)
		_loft(_j(root, "Hips"), "Tabard", [[-0.02, 0.222, 0.196], [low, 0.296, 0.264]], q[0], q[1], 6)


# ---------------------------------------------------------------------------
# A 瓦爾德馬克王國：有城
# ---------------------------------------------------------------------------
## 霍巴特子爵（老派騎士，固執守規矩）：板甲、煤黑與象牙白對半的罩袍，黑長披風白邊
static func armor_a_hobart(root: Node3D) -> void:
	P._plate(root, {"c": A_PLATE, "cd": A_PLATE_D, "trim": STEEL, "cloth": COAL, "hem": STEEL_D, "w": 1.08, "pad": 1.04, "skirt": -0.38})
	_halves(root, A_IVORY.darkened(0.20), COAL, -0.37)
	P._long_cape(root, COAL.lightened(0.03), A_IVORY.darkened(0.25), 1.04, 0.50, COAL)
	for s in [1.0, -1.0]:
		_cyl(_j(root, "Spine"), "MetalClasp", 0.042, 0.047, 0.03, Vector3(0.150 * s, 0.425, 0.160), STEEL, Vector3(72, 18 * s, 0))
	P._marks(root, 0.215)


## 露臉的尖頂盔、鎖甲護頸，盔頂兩片黑白對半的扇形盔飾，白色八字大鬍
static func helm_a_hobart(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_WHITE, 0)
	for s in [1.0, -1.0]:
		_ball(head, "Beard", Vector3(0.13, 0.055, 0.055), Vector3(0.062 * s, 0.070, 0.140), P.HAIR_WHITE, Vector3(0, 0, -22 * s))
		_ball(head, "Beard", Vector3(0.055, 0.11, 0.05), Vector3(0.125 * s, 0.015, 0.110), P.HAIR_WHITE)
	_loft(head, "MailCoif", [[0.22, 0.156, 0.160], [0.03, 0.158, 0.160], [-0.10, 0.225, 0.190]], MAIL, Vector2(0.86, TAU - 0.86))
	Q._dome(head, A_PLATE)
	_loft(head, "MetalBrow", [[0.245, 0.161, 0.166], [0.205, 0.168, 0.173]], STEEL_D)
	for q in [[1.0, COAL.lightened(0.06)], [-1.0, A_IVORY.darkened(0.12)]]:
		var m := ProceduralRigs._joint(head, "CrestMount", Vector3(0.024 * q[0], 0.38, -0.01))
		m.rotation_degrees = Vector3(0, 90, 0)
		_slab(m, "Crest", [[-0.05, 0.0], [0.05, 0.0], [0.16, 0.13], [0.11, 0.21], [0.0, 0.245], [-0.11, 0.21], [-0.16, 0.13]], q[1], "blade", 0.0, 0.030)
	_loft(head, "TeamBand", [[0.300, 0.144, 0.149], [0.262, 0.156, 0.161]], TEAM)


## 對半盾、三個互扣的圓環
static func shield_a_hobart(root: Node3D) -> void:
	var mt := P._heater(root, STEEL_D, COAL)
	_slab(mt, "Half", [[0.0, 0.19], [0.232, 0.19], [0.238, 0.05], [0.160, -0.20], [0.0, -0.40]], A_IVORY.darkened(0.20), "shield", 0.076, 0.010)
	for q in [[-0.085, 0.07], [0.085, 0.07], [0.0, -0.09]]:
		for k in 12:
			var a := TAU * k / 12.0
			_ball(mt, "MetalRing", Vector3(0.026, 0.040, 0.040), Vector3(0.092, q[0] + sin(a) * 0.078, q[1] + cos(a) * 0.078), P.OLD_GOLD)


## 克萊門子爵（掌管法庭與稅冊的文官貴族）：銅綠長袍蓋過鎖甲，寬皮帶掛著帳冊與墨水瓶，粗金鍊
static func armor_a_clement(root: Node3D) -> void:
	Q._coat(root, {"coat": VERD, "hem": P.OLD_GOLD.darkened(0.15), "arm": MAIL, "arm_n": "MailUpper", "fore": A_PLATE_D, "fore_n": "MetalBracer", "low": -0.52, "wide": 1.05, "w": 1.04, "buckle": P.OLD_GOLD})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_loft(spine, "Placket", [[0.40, 0.226, 0.170], [0.02, 0.216, 0.188]], VERD.darkened(0.35), Vector2(-0.24, 0.24), 4)
	_loft(hips, "Placket", [[0.02, 0.216, 0.188], [-0.50, 0.310, 0.272]], VERD.darkened(0.35), Vector2(-0.24, 0.24), 4)
	for k in 9:
		var a := lerpf(-1.05, 1.05, k / 8.0)
		_ball(spine, "MetalChain", Vector3(0.052, 0.046, 0.026), Vector3(sin(a) * 0.190, 0.390 - 0.135 * cos(a), 0.228 - 0.045 * absf(a)), GOLD.darkened(0.12))
	_box(hips, "Book", Vector3(0.12, 0.155, 0.055), Vector3(-0.215, -0.06, 0.185), BRICK, Vector3(-8, -32, 0))
	_box(hips, "Pages", Vector3(0.105, 0.140, 0.062), Vector3(-0.208, -0.066, 0.180), A_IVORY.darkened(0.15), Vector3(-8, -32, 0))
	_ball(hips, "Pouch", Vector3(0.075, 0.085, 0.065), Vector3(0.240, -0.02, 0.140), DARK)
	P._long_cape(root, VERD.darkened(0.25), P.OLD_GOLD.darkened(0.2), 1.02, 0.50, Color(0.30, 0.27, 0.24))
	P._marks(root, 0.236)


## 銅綠絨帽圈、帽尾垂到肩上，灰短髮與修齊的山羊鬍
static func head_a_clement(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_GREY, 0)
	_box(head, "Beard", Vector3(0.115, 0.024, 0.03), Vector3(0, 0.080, 0.134), P.HAIR_GREY)
	_ball(head, "Beard", Vector3(0.085, 0.12, 0.07), Vector3(0, -0.025, 0.110), P.HAIR_GREY)
	P._hair(head, P.HAIR_GREY, 0.02)
	for k in 12:
		var a := TAU * k / 12.0
		_ball(head, "Hat", Vector3(0.105, 0.085, 0.105), Vector3(sin(a) * 0.145, 0.265, cos(a) * 0.150 - 0.005), VERD if k % 2 == 0 else VERD.darkened(0.14))
	_ball(head, "Hat", Vector3(0.25, 0.10, 0.25), Vector3(0, 0.315, -0.01), VERD.darkened(0.2))
	for k in 5:
		_box(head, "Hat", Vector3(0.050, 0.095, 0.085), Vector3(0.170 + 0.008 * k, 0.225 - 0.080 * k, -0.030), VERD.darkened(0.08 + 0.08 * (k % 2)))


## 銅綠盾、一把金鑰匙立在中間
static func shield_a_clement(root: Node3D) -> void:
	var mt := P._heater(root, P.OLD_GOLD, VERD, 1.06)
	for k in 10:
		var a := TAU * k / 10.0
		_ball(mt, "MetalKey", Vector3(0.026, 0.042, 0.042), Vector3(0.092, sin(a) * 0.065, 0.075 + cos(a) * 0.065), GOLD.darkened(0.08))
	_box(mt, "MetalKey", Vector3(0.022, 0.036, 0.30), Vector3(0.092, 0, -0.14), GOLD.darkened(0.08))
	for z in [-0.20, -0.265]:
		_box(mt, "MetalKey", Vector3(0.022, 0.075, 0.032), Vector3(0.092, 0.045, z), GOLD.darkened(0.08))


## 杜蘭男爵（邊境打滾出身的粗人）：磨損的板甲、磚紅皮戰裙，一邊護肩特別大，狼灰短披肩
static func armor_a_durand(root: Node3D) -> void:
	P._plate(root, {"c": A_PLATE_D.lightened(0.05), "cd": A_PLATE_D, "trim": P.COPPER, "cloth": BRICK, "hem": LEATHER_D, "w": 1.20, "pad": 1.0, "skirt": -0.32})
	var spine := _j(root, "Spine")
	for r in [32.0, -32.0]:
		_box(spine, "Strap", Vector3(0.055, 0.50, 0.42), Vector3(0, 0.18, 0), BRICK.darkened(0.15), Vector3(0, 0, r))
	_cyl(spine, "MetalRing", 0.052, 0.056, 0.03, Vector3(0, 0.185, 0.222), P.COPPER.lightened(0.12), Vector3(88, 0, 0))
	var sh := _j(root, "ShoulderR")
	_ball(sh, "MetalPauldron", Vector3(0.36, 0.27, 0.37), Vector3(-0.03, 0.06, 0), A_PLATE)
	for k in 3:
		_cyl(sh, "MetalSpike", 0.0, 0.026, 0.10, Vector3(-0.09, 0.19 - 0.012 * absf(k - 1.0), -0.085 + 0.085 * k), STEEL, Vector3(0, 0, 24))
	P._long_cape(root, BRICK.darkened(0.2), LEATHER_D, 1.10, 0.26)
	P._collar(root, Color(0.33, 0.31, 0.29), Color(0.22, 0.205, 0.195), Vector2(0.265, 0.20), 0.150, 0.455)
	P._marks(root)


## 左眼黑眼罩、鼻梁一道疤，剃短的褐髮、滿臉鬍渣到短鬍
static func head_a_durand(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BROWN, 1, P.FACE.darkened(0.06))
	_loft(head, "Stubble", [[0.20, 0.131, 0.132, -0.012], [0.06, 0.124, 0.126, -0.030]], P.HAIR_BROWN, Vector2(1.0, TAU - 1.0))
	_loft(head, "Stubble", [[0.300, 0.001, 0.001, -0.01], [0.285, 0.075, 0.078, -0.01], [0.235, 0.126, 0.127, -0.012], [0.20, 0.131, 0.132, -0.012]], P.HAIR_BROWN)
	_ball(head, "Beard", Vector3(0.20, 0.13, 0.12), Vector3(0, -0.015, 0.080), P.HAIR_BROWN)
	_ball(head, "Patch", Vector3(0.080, 0.070, 0.035), Vector3(0.056, 0.145, 0.125), DARK)
	_box(head, "Patch", Vector3(0.20, 0.018, 0.018), Vector3(0, 0.196, 0.122), DARK, Vector3(0, 0, -13))
	_loft(head, "Patch", [[0.225, 0.135, 0.136, -0.010], [0.205, 0.137, 0.138, -0.010]], DARK, Vector2(1.0, TAU - 1.0))
	_box(head, "Scar", Vector3(0.080, 0.014, 0.02), Vector3(-0.030, 0.100, 0.146), Color(0.50, 0.27, 0.21), Vector3(0, 0, 24))


## 磚紅盾，銅色的公牛角
static func shield_a_durand(root: Node3D) -> void:
	var mt := P._heater(root, A_PLATE_D, BRICK)
	for s in [1.0, -1.0]:
		for k in 5:
			var a := lerpf(0.15, 1.75, k / 4.0)
			_ball(mt, "Horn", Vector3(0.028, 0.080 - 0.012 * k, 0.080 - 0.012 * k), Vector3(0.090, (0.030 + 0.135 * sin(a)) * s, -0.075 - 0.120 * cos(a) + 0.085), A_IVORY.darkened(0.15))
	_slab(mt, "Head", [[-0.060, -0.02], [0.060, -0.02], [0.038, -0.20], [-0.038, -0.20]], P.COPPER.lightened(0.10), "shield", 0.080, 0.018)


## 短柄寬刃斧、銅柄箍
static func weapon_a_durand(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeHL__Haft", 0.023, 0.026, 0.98, Vector3(0, 0.38, 0), WOOD.darkened(0.3))
	for y in [0.05, 0.62]:
		_cyl(w, "AxeHL__MetalBand", 0.034, 0.034, 0.05, Vector3(0, y, 0), P.COPPER.lightened(0.10))
	_box(w, "AxeHL__MetalCheek", Vector3(0.12, 0.13, 0.065), Vector3(-0.01, 0.78, 0), STEEL_D)
	_slab(w, "AxeHL__MetalBlade", [[0.04, 0.83], [0.17, 0.95], [0.245, 0.88], [0.270, 0.77], [0.245, 0.65], [0.17, 0.57], [0.04, 0.72]], BLADE, "blade", 0.0, 0.020)


## 西蒙男爵（愛放鷹的年輕貴族）：鎖甲外罩霧藍短衣、半身板甲，左肩站著一隻獵鷹
static func armor_a_simeon(root: Node3D) -> void:
	Q._coat(root, {"coat": MIST, "hem": A_IVORY.darkened(0.22), "arm": MAIL, "arm_n": "MailUpper", "fore": A_PLATE, "fore_n": "MetalBracer", "vest": A_PLATE, "vest_n": "MetalCuirass", "shin": A_PLATE, "shin_n": "MetalGreave", "low": -0.36, "wide": 0.98, "w": 1.02, "buckle": STEEL})
	P._long_cape(root, MIST.darkened(0.18), A_IVORY.darkened(0.22), 1.0, 0.46, MIST.darkened(0.05))
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "MetalPauldron", Vector3(0.26, 0.19, 0.28), Vector3(0.02 if s == "L" else -0.02, 0.05, 0), A_PLATE)
	# 獵鷹：站在左肩上，掛在脊椎才不會跟著揮手
	var m := ProceduralRigs._joint(_j(root, "Spine"), "FalconMount", Vector3(0.265, 0.520, -0.01))
	_ball(m, "Leather", Vector3(0.20, 0.06, 0.21), Vector3(0, 0.030, 0), LEATHER)
	_ball(m, "Falcon", Vector3(0.115, 0.225, 0.125), Vector3(0, 0.150, 0), Color(0.60, 0.55, 0.46), Vector3(-10, 0, 0))
	for s in [1.0, -1.0]:
		_ball(m, "FalconWing", Vector3(0.045, 0.215, 0.115), Vector3(0.056 * s, 0.140, -0.022), Color(0.21, 0.185, 0.17), Vector3(-12, 0, 5 * s))
	_box(m, "FalconWing", Vector3(0.065, 0.14, 0.03), Vector3(0, 0.020, -0.075), Color(0.21, 0.185, 0.17), Vector3(-20, 0, 0))
	_ball(m, "FalconHead", Vector3(0.090, 0.085, 0.095), Vector3(0, 0.290, 0.020), Color(0.21, 0.185, 0.17))
	_cyl(m, "Beak", 0.0, 0.018, 0.045, Vector3(0, 0.280, 0.078), P.OLD_GOLD, Vector3(110, 0, 0))
	P._marks(root, 0.212)


## 及耳的淺金髮、沒有鬍子，插一根鷹羽的小圓帽
static func head_a_simeon(root: Node3D) -> void:
	var hair := P.HAIR_BLOND
	var head := P._face_m(root, hair, 0, P.FACE.lightened(0.06))
	P._hair(head, hair, -0.02, 0.98)
	_loft(head, "Hat", [[0.360, 0.02, 0.02], [0.345, 0.105, 0.108], [0.255, 0.146, 0.150]], MIST.darkened(0.12))
	_loft(head, "HatBand", [[0.272, 0.146, 0.150], [0.232, 0.156, 0.160]], A_IVORY.darkened(0.25))
	var m := ProceduralRigs._joint(head, "FeatherMount", Vector3(-0.140, 0.270, 0.02))
	m.rotation_degrees = Vector3(-34, 90, 0)
	_slab(m, "Feather", [[-0.016, 0.0], [0.016, 0.0], [0.036, 0.17], [0.0, 0.27], [-0.036, 0.17]], Color(0.60, 0.55, 0.46), "blade", 0.0, 0.016)


## 霧藍盾、一片斜放的白翼
static func shield_a_simeon(root: Node3D) -> void:
	var mt := P._heater(root, STEEL, MIST.darkened(0.12))
	for k in 4:
		_slab(mt, "Wing", [[-0.150 + 0.045 * k, 0.125], [-0.095 + 0.045 * k, 0.125], [0.060 + 0.030 * k, -0.20 + 0.062 * k], [0.020 + 0.030 * k, -0.225 + 0.062 * k]], A_IVORY.darkened(0.08 + 0.12 * (k % 2)), "shield", 0.078 + 0.003 * k, 0.012)


# ---------------------------------------------------------------------------
# A 瓦爾德馬克王國：只有村莊
# ---------------------------------------------------------------------------
## 奧爾本騎士（窮老騎士）：補丁疊補丁的燕麥色罩袍、舊鎖甲，生鏽的護膝
static func armor_a_alban(root: Node3D) -> void:
	Q._coat(root, {"coat": OAT, "hem": OAT.darkened(0.35), "arm": MAIL.darkened(0.15), "arm_n": "MailUpper", "fore": MAIL.darkened(0.15), "fore_n": "MailBracer", "thigh": MAIL.darkened(0.2), "shin": LEATHER_D, "low": -0.42, "wide": 0.96, "w": 1.0, "buckle": STEEL_D})
	var spine := _j(root, "Spine")
	_loft(spine, "MailCollar", [[0.52, 0.125, 0.115], [0.44, 0.205, 0.160]], MAIL.darkened(0.1))
	for q in [[-0.085, 0.27, 0.10, BRICK.darkened(0.1)], [0.075, 0.13, 0.12, LEATHER], [0.060, 0.33, 0.07, OAT.darkened(0.3)]]:
		_box(spine, "Patch", Vector3(q[2], q[2] * 0.9, 0.02), Vector3(q[0], q[1], 0.194 - absf(q[0]) * 0.16), q[3], Vector3(-4, q[0] * 160.0, 8))
	_box(_j(root, "Hips"), "Patch", Vector3(0.11, 0.12, 0.02), Vector3(-0.12, -0.24, 0.222), CLOVER, Vector3(-10, -20, -6))
	for s in ["L", "R"]:
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.19, 0.15, 0.19), Vector3(0, 0.01, 0.03), P.COPPER.darkened(0.1))
	P._long_cape(root, OAT.darkened(0.42), OAT.darkened(0.55), 0.98, 0.16)
	P._marks(root, 0.205)


## 稀疏白髮、瘦長臉、下垂的白鬍，鎖甲兜帽褪到頸後
static func head_a_alban(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_WHITE, 0, P.FACE.darkened(0.04))
	_ball(head, "FaceScalp", Vector3(0.250, 0.20, 0.250), Vector3(0, 0.215, -0.008), P.FACE.darkened(0.04))
	for k in 7:
		var a := lerpf(1.35, TAU - 1.35, k / 6.0)
		_ball(head, "Hair", Vector3(0.080, 0.16, 0.070), Vector3(sin(a) * 0.130, 0.115 - 0.02 * (k % 2), cos(a) * 0.125 - 0.02), P.HAIR_WHITE)
	for s in [1.0, -1.0]:
		_ball(head, "Beard", Vector3(0.050, 0.15, 0.045), Vector3(0.056 * s, 0.020, 0.130), P.HAIR_WHITE, Vector3(0, 0, 10 * s))
	_box(head, "Beard", Vector3(0.12, 0.028, 0.03), Vector3(0, 0.085, 0.134), P.HAIR_WHITE)
	_ball(_j(root, "Neck"), "MailHood", Vector3(0.34, 0.16, 0.22), Vector3(0, -0.005, -0.140), MAIL.darkened(0.15))


## 缺了一角、釘著補片的舊盾，褪色的三道橫條
static func shield_a_alban(root: Node3D) -> void:
	var mt := P._heater(root, STEEL_D.darkened(0.2), OAT)
	for z in [0.08, -0.06, -0.20]:
		_box(mt, "Bar", Vector3(0.020, 0.40 - 0.45 * maxf(0.0, 0.08 - z), 0.052), Vector3(0.086, 0, z), BRICK.darkened(0.05))
	_box(mt, "MetalPatch", Vector3(0.026, 0.13, 0.12), Vector3(0.094, 0.115, -0.045), STEEL_D, Vector3(14, 0, 0))
	for q in [[0.075, -0.005], [0.155, -0.005], [0.075, -0.085], [0.155, -0.085]]:
		_ball(mt, "MetalRivet", Vector3(0.022, 0.022, 0.022), Vector3(0.110, q[0], q[1]), STEEL)


## 托賓騎士（剛受封一座村莊的年輕人）：簡單鎖甲、三葉草綠罩袍，嶄新的皮帶
static func armor_a_tobin(root: Node3D) -> void:
	Q._coat(root, {"coat": CLOVER, "hem": A_IVORY.darkened(0.28), "arm": MAIL, "arm_n": "MailUpper", "fore": MAIL, "fore_n": "MailBracer", "shin": LEATHER, "low": -0.38, "wide": 0.94, "w": 0.98, "belt": LEATHER, "buckle": STEEL})
	var spine := _j(root, "Spine")
	_loft(spine, "MailCollar", [[0.54, 0.120, 0.112], [0.44, 0.200, 0.158]], MAIL)
	for k in 3:              # 胸前三葉草
		var a := TAU * k / 3.0
		_ball(spine, "Clover", Vector3(0.095, 0.095, 0.025), Vector3(sin(a) * 0.052, 0.255 + cos(a) * 0.052, 0.196), A_IVORY.darkened(0.12))
	_box(spine, "Clover", Vector3(0.020, 0.11, 0.02), Vector3(0.012, 0.150, 0.194), A_IVORY.darkened(0.12), Vector3(0, 0, 10))
	P._long_cape(root, CLOVER.darkened(0.25), CLOVER.darkened(0.4), 0.96, 0.18)
	P._marks(root, 0.200)


## 亂翹的紅褐短髮、沒鬍子、額頭一條皮帶
static func head_a_tobin(root: Node3D) -> void:
	var hair := P.HAIR_RED.darkened(0.12)
	var head := P._face_m(root, hair, 0, P.FACE.lightened(0.05))
	P._hair(head, hair, 0.06, 1.0)
	for q in [[0.0, 0.315, 0.055], [0.075, 0.300, 0.030], [-0.080, 0.300, 0.035], [0.045, 0.325, -0.045], [-0.050, 0.320, -0.040], [0.110, 0.265, -0.030], [-0.115, 0.260, -0.030], [0.030, 0.285, 0.100], [-0.045, 0.280, 0.095]]:
		_ball(head, "Hair", Vector3(0.095, 0.075, 0.095), Vector3(q[0], q[1], q[2]), hair if q[0] > -0.02 else hair.darkened(0.15), Vector3(20.0 * q[2] / 0.05, 0, -120.0 * q[0]))


## 三葉草綠盾、一道白斜帶
static func shield_a_tobin(root: Node3D) -> void:
	var mt := P._heater(root, STEEL_D, CLOVER)
	_box(mt, "Bend", Vector3(0.020, 0.40, 0.085), Vector3(0.086, -0.01, -0.03), A_IVORY.darkened(0.12), Vector3(38, 0, 0))


## 傑洛姆騎士（養馬的）：馬皮長外衣、肩上一捲韁繩、腰後馬刷與蹄鐵
static func armor_a_jerome(root: Node3D) -> void:
	Q._coat(root, {"coat": HORSEHIDE, "hem": LEATHER_D, "arm": A_IVORY.darkened(0.35), "fore": LEATHER, "vest": HORSEHIDE.lightened(0.07), "thigh": OAT.darkened(0.25), "shin": LEATHER_D, "low": -0.30, "wide": 0.98, "w": 1.02, "buckle": STEEL_D})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	for k in 3:
		_box(spine, "Rein", Vector3(0.026, 0.52, 0.41 + 0.01 * k), Vector3(-0.035 + 0.035 * k, 0.19, 0), LEATHER_D if k % 2 == 0 else LEATHER, Vector3(0, 0, 36))
	for k in 9:              # 掛在腰帶上的蹄鐵，開口朝下
		var a := lerpf(-2.35, 2.35, k / 8.0)
		_box(hips, "MetalShoe", Vector3(0.036, 0.026, 0.020), Vector3(-0.170 + 0.050 * sin(a), -0.055 + 0.062 * cos(a), 0.222), STEEL, Vector3(-8, 0, -rad_to_deg(a)))
	P._long_cape(root, HORSEHIDE.darkened(0.3), LEATHER_D, 0.98, 0.14)
	P._marks(root, 0.216)


## 寬簷草編騎帽、曬紅的臉、褐色八字鬍
static func head_a_jerome(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BROWN, 0, P.FACE.lerp(Color(0.72, 0.40, 0.28), 0.25))
	P._hair(head, P.HAIR_BROWN, 0.0)
	for s in [1.0, -1.0]:
		_ball(head, "Beard", Vector3(0.085, 0.034, 0.036), Vector3(0.044 * s, 0.078, 0.138), P.HAIR_BROWN, Vector3(0, 0, -14 * s))
	_loft(head, "StrawHat", [[0.365, 0.02, 0.02], [0.350, 0.110, 0.112], [0.245, 0.142, 0.146]], WHEAT)
	_loft(head, "StrawBrim", [[0.262, 0.146, 0.150], [0.242, 0.245, 0.240], [0.226, 0.242, 0.237]], WHEAT.darkened(0.15))
	_loft(head, "HatBand", [[0.292, 0.136, 0.139], [0.255, 0.146, 0.150]], BRICK.darkened(0.1))


## 褐盾、白色馬蹄鐵
static func shield_a_jerome(root: Node3D) -> void:
	var mt := P._heater(root, STEEL_D, HORSEHIDE)
	for k in 11:
		var a := lerpf(-2.45, 2.45, k / 10.0)
		_box(mt, "MetalShoe", Vector3(0.022, 0.066, 0.056), Vector3(0.088, 0.118 * sin(a), -0.055 + 0.130 * cos(a)), STEEL.lightened(0.10), Vector3(-rad_to_deg(a), 0, 0))


## 威伯莊園主（磨坊起家）：麥色厚棉甲、圓肚，沾粉的亞麻圍裙，腰間一束麥穗
static func armor_a_wilbur(root: Node3D) -> void:
	Q._coat(root, {"coat": WHEAT.darkened(0.15), "hem": LEATHER, "arm": WHEAT.darkened(0.25), "fore": A_IVORY.darkened(0.30), "fore_n": "Sleeve", "low": -0.34, "wide": 1.12, "w": 1.12, "shin": LEATHER, "buckle": STEEL_D})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_ball(spine, "Coat", Vector3(0.48, 0.42, 0.45), Vector3(0, 0.12, 0.030), WHEAT.darkened(0.15))
	for x in [-0.13, 0.0, 0.13]:
		_box(spine, "Quilt", Vector3(0.012, 0.22, 0.02), Vector3(x, 0.345, 0.196 - absf(x) * 0.25), WHEAT.darkened(0.45), Vector3(-10, 0, 0))
	_loft(hips, "Apron", [[0.13, 0.250, 0.222], [-0.30, 0.330, 0.290]], A_IVORY.darkened(0.22), Vector2(-0.75, 0.75), 8)
	_ball(spine, "Apron", Vector3(0.34, 0.33, 0.20), Vector3(0, 0.115, 0.170), A_IVORY.darkened(0.22))
	_loft(hips, "Belt", [[0.13, 0.256, 0.232], [0.06, 0.262, 0.238]], LEATHER_D)
	for k in 5:
		_cyl(hips, "Straw", 0.008, 0.008, 0.18, Vector3(-0.230 + 0.016 * k, 0.05, 0.190 + 0.012 * k), WHEAT.lightened(0.1), Vector3(0, 0, 18 - 9 * k))
		_ball(hips, "Ear", Vector3(0.034, 0.090, 0.034), Vector3(-0.265 + 0.034 * k, 0.17, 0.190 + 0.012 * k), WHEAT.lightened(0.14), Vector3(0, 0, 18 - 9 * k))
	P._marks(root, 0.292)


## 白布圓帽、紅潤圓臉、灰褐短鬍，臉頰沾粉
static func head_a_wilbur(root: Node3D) -> void:
	var skin := P.FACE.lerp(Color(0.80, 0.42, 0.34), 0.14)
	var hair := P.HAIR_BROWN.lightened(0.12)
	var head := P._face_m(root, hair, 1, skin)
	_ball(head, "FaceCheek", Vector3(0.275, 0.17, 0.22), Vector3(0, 0.065, 0.030), skin)
	_ball(head, "Beard", Vector3(0.23, 0.12, 0.15), Vector3(0, -0.010, 0.062), hair)
	P._hair(head, hair, 0.05)
	_ball(head, "Cap", Vector3(0.33, 0.20, 0.33), Vector3(0, 0.300, -0.015), A_IVORY.darkened(0.18))
	_loft(head, "CapBand", [[0.262, 0.152, 0.156], [0.215, 0.156, 0.160]], A_IVORY.darkened(0.32))
	_box(head, "Flour", Vector3(0.055, 0.032, 0.02), Vector3(-0.090, 0.088, 0.122), A_IVORY, Vector3(0, -34, 10))


## 圓木盾：磨石的放射溝紋
static func shield_a_wilbur(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.31, LEATHER_D, Color(0.40, 0.39, 0.365), "Rim")
	for k in 7:
		var a := TAU * k / 7.0
		_box(mt, "Groove", Vector3(0.018, 0.024, 0.17), Vector3(0.084, sin(a) * 0.155, cos(a) * 0.155 - 0.02), Color(0.20, 0.195, 0.185), Vector3(-rad_to_deg(a) + 24, 0, 0))
	_slab(mt, "MetalBoss", _oval(0.070, 0.070, -0.02), STEEL_D, "shield", 0.080, 0.05)
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.07), Vector3(0.094, 0, 0.19), TEAM)


## 長矛：三齒的乾草叉改的，齒間綁鐵箍
static func weapon_a_wilbur(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Spear__Haft", 0.023, 0.026, 2.05, Vector3(0, 0.53, 0), WOOD)
	_cyl(w, "Spear__MetalCollar", 0.034, 0.034, 0.12, Vector3(0, 1.52, 0), STEEL_D)
	_box(w, "Spear__MetalBar", Vector3(0.20, 0.032, 0.03), Vector3(0, 1.60, 0), STEEL_D)
	for x in [-0.090, 0.0, 0.090]:
		_cyl(w, "Spear__MetalTine", 0.004, 0.018, 0.28 if x != 0.0 else 0.34, Vector3(x, 1.74 if x != 0.0 else 1.77, 0), BLADE)


## 葛倫莊園主（管森林與獵場）：苔綠短衣、皮背心、樹葉似的鋸齒披肩，腰掛號角
static func armor_a_glenn(root: Node3D) -> void:
	Q._coat(root, {"coat": MOSS, "hem": LEATHER_D, "arm": MOSS.darkened(0.12), "fore": LEATHER, "vest": LEATHER_D.lightened(0.05), "shin": LEATHER, "low": -0.30, "wide": 0.96, "w": 1.0, "buckle": STEEL_D})
	var spine := _j(root, "Spine")
	for row in 2:
		for k in 14:
			var a := TAU * (k + 0.5 * row) / 14.0
			var m := ProceduralRigs._joint(spine, "LeafMount", Vector3(sin(a) * (0.215 + 0.035 * row), 0.455 - 0.055 * row, cos(a) * (0.165 + 0.035 * row)))
			m.rotation_degrees.y = rad_to_deg(a)
			m.rotate_object_local(Vector3.RIGHT, deg_to_rad(-24.0))
			_slab(m, "Leaf", [[-0.045, 0.02], [0.045, 0.02], [0.050, -0.07], [0.0, -0.14], [-0.050, -0.07]], MOSS.lightened(0.05) if (k + row) % 2 == 0 else MOSS.darkened(0.25), "blade", 0.0, 0.016)
	var hips := _j(root, "Hips")
	for k in 5:
		_ball(hips, "Horn", Vector3(0.082 - 0.013 * k, 0.070, 0.082 - 0.013 * k), Vector3(-0.205 - 0.022 * k, -0.02 - 0.030 * k + 0.012 * k * k * 0.5, 0.165 - 0.010 * k), A_IVORY.darkened(0.30))
	P._marks(root, 0.206)


## 苔綠兜帽戴在頭上、帽尖後垂，褐色落腮鬍
static func head_a_glenn(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BROWN, 1)
	_ball(head, "Beard", Vector3(0.21, 0.14, 0.12), Vector3(0, -0.015, 0.078), P.HAIR_BROWN)
	_loft(head, "Hood", [[0.375, 0.02, 0.02, -0.03], [0.345, 0.105, 0.108, -0.02], [0.25, 0.158, 0.162, -0.012]], MOSS.darkened(0.08))
	_loft(head, "Hood", [[0.255, 0.158, 0.162, -0.012], [0.08, 0.162, 0.162, -0.02], [-0.06, 0.175, 0.160, -0.02]], MOSS.darkened(0.08), Vector2(0.80, TAU - 0.80))
	for k in 4:
		_ball(head, "Hood", Vector3(0.13 - 0.025 * k, 0.11 - 0.015 * k, 0.13), Vector3(0, 0.330 - 0.045 * k, -0.135 - 0.050 * k), MOSS.darkened(0.08))


# ---------------------------------------------------------------------------
# B 承胤帝國
# ---------------------------------------------------------------------------
## 顧行遠（文官出身的刺史）：硃砂紅官袍、黑漆胸甲、寬黑帶，胸前一塊方形暗金補子（簡單雲紋）
static func armor_b_gu(root: Node3D) -> void:
	Q._coat(root, {"coat": CINNABAR, "hem": B_BLACK, "arm": CINNABAR.darkened(0.12), "fore": B_IRON, "fore_n": "MetalBracer", "belt": B_BLACK, "low": -0.50, "wide": 1.02, "w": 1.04, "shin": B_BLACK, "buckle": P.OLD_GOLD})
	var spine := _j(root, "Spine")
	_loft(spine, "MetalLacquer", [[0.36, 0.226, 0.180], [0.24, 0.236, 0.206], [0.10, 0.222, 0.194]], Color(0.12, 0.11, 0.125))
	_box(spine, "Badge", Vector3(0.20, 0.18, 0.02), Vector3(0, 0.235, 0.204), P.OLD_GOLD.darkened(0.25), Vector3(-3, 0, 0))
	for q in [[0.0, 0.265, 0.075], [0.050, 0.225, 0.062], [-0.050, 0.225, 0.062]]:
		_ball(spine, "Cloud", Vector3(q[2], q[2] * 0.8, 0.025), Vector3(q[0], q[1], 0.216), CINNABAR.lightened(0.10))
	for s in [1.0, -1.0]:
		_box(spine, "Scarf", Vector3(0.045, 0.16, 0.022), Vector3(0.050 * s, 0.425, 0.160), A_IVORY.darkened(0.25), Vector3(-22, 0, 24 * s))
		_ball(_j(root, "Shoulder" + ("L" if s > 0.0 else "R")), "MetalCap", Vector3(0.27, 0.16, 0.28), Vector3(0.02 * s, 0.06, 0), Color(0.12, 0.11, 0.125))
	P._long_cape(root, CINNABAR.darkened(0.35), B_BLACK, 1.0, 0.48)
	P._marks(root, 0.226)


## 烏紗帽、兩側平伸的短翅，清臉細鬚
static func head_b_gu(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BLACK, 0)
	for s in [1.0, -1.0]:
		_box(head, "Beard", Vector3(0.050, 0.016, 0.02), Vector3(0.030 * s, 0.078, 0.138), P.HAIR_BLACK, Vector3(0, 0, -16 * s))
	_ball(head, "Beard", Vector3(0.044, 0.13, 0.036), Vector3(0, -0.045, 0.114), P.HAIR_BLACK)
	_loft(head, "Hair", [[0.20, 0.136, 0.138, -0.01], [0.03, 0.118, 0.122, -0.03]], P.HAIR_BLACK, Vector2(1.2, TAU - 1.2))
	_loft(head, "Hat", [[0.330, 0.03, 0.03], [0.318, 0.130, 0.130], [0.205, 0.147, 0.150]], B_BLACK.darkened(0.2))
	_ball(head, "Hat", Vector3(0.25, 0.19, 0.17), Vector3(0, 0.355, -0.060), B_BLACK.darkened(0.2))
	for s in [1.0, -1.0]:
		_ball(head, "Hat", Vector3(0.17, 0.070, 0.022), Vector3(0.215 * s, 0.275, -0.110), B_BLACK.darkened(0.1), Vector3(0, 0, 6 * s))
	_loft(head, "HatBand", [[0.232, 0.150, 0.153], [0.206, 0.152, 0.155]], P.OLD_GOLD.darkened(0.2))


## 黑漆圓盾、硃紅與金的同心圈
static func shield_b_gu(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.34, P.OLD_GOLD.darkened(0.1), Color(0.11, 0.10, 0.115), "MetalRim")
	_slab(mt, "Ring", _oval(0.215, 0.215, -0.02), CINNABAR.lightened(0.05), "shield", 0.074, 0.012)
	_slab(mt, "Ring", _oval(0.150, 0.150, -0.02), Color(0.11, 0.10, 0.115), "shield", 0.080, 0.012)
	_slab(mt, "MetalBoss", _oval(0.070, 0.070, -0.02), P.OLD_GOLD, "shield", 0.084, 0.045)
	_box(mt, "TeamBand", Vector3(0.025, 0.32, 0.07), Vector3(0.094, 0, 0.235), TEAM)


## 秦牧野（養馬守邊的騎兵將領）：鋼藍札甲、灰狼毛領與短獸皮披風，繫鞭子
static func armor_b_qin(root: Node3D) -> void:
	P._lamellar(root, {"c": STEEL_BLUE.lightened(0.10), "cd": STEEL_BLUE.darkened(0.2), "trim": STEEL_D, "robe": Color(0.17, 0.17, 0.185), "belt": LEATHER_D, "w": 1.08})
	var fur := Color(0.36, 0.35, 0.335)
	P._long_pelt(root, fur, fur.darkened(0.3), 1.04, 0.40)
	P._collar(root, fur.lightened(0.10), fur.darkened(0.15), Vector2(0.265, 0.20), 0.165, 0.455)
	for k in 9:
		var a := TAU * k / 9.0
		_ball(_j(root, "Hips"), "Whip", Vector3(0.040, 0.040, 0.045), Vector3(-0.205 + sin(a) * 0.055, -0.07 + cos(a) * 0.075, 0.205), LEATHER if k % 2 == 0 else LEATHER_D)
	P._marks(root, 0.222)


## 尖頂鐵盔、盔頂一束黑馬尾往後披，濃短鬍
static func helm_b_qin(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BLACK, 1, P.FACE.darkened(0.08))
	_ball(head, "Beard", Vector3(0.18, 0.11, 0.11), Vector3(0, -0.018, 0.082), P.HAIR_BLACK)
	Q._dome(head, STEEL_BLUE.lightened(0.10))
	_loft(head, "MetalBrow", [[0.250, 0.161, 0.166], [0.205, 0.168, 0.173]], STEEL_D)
	_loft(head, "HatFur", [[0.215, 0.168, 0.172], [0.12, 0.192, 0.190], [0.0, 0.180, 0.178]], Color(0.36, 0.35, 0.335), Vector2(0.98, TAU - 0.98))
	_cyl(head, "MetalSocket", 0.024, 0.040, 0.13, Vector3(0, 0.45, -0.01), STEEL_D)
	for k in 8:
		_ball(head, "Horsetail", Vector3(0.090, 0.12, 0.095), Vector3(0, 0.520 + 0.016 * k - 0.014 * k * k, -0.03 - 0.040 * k), P.HAIR_BLACK if k % 2 == 0 else B_BLACK)


## 鋼藍騎兵盾、一個白色馬頭側影（幾何塊）
static func shield_b_qin(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.255, 0.355), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.275, 0.375), STEEL_D, "shield", 0.03, 0.035)
	_slab(mt, "Face", _oval(0.238, 0.335), STEEL_BLUE, "shield", 0.045, 0.035)
	_slab(mt, "Horse", [[-0.02, 0.135], [0.030, 0.060], [0.130, -0.045], [0.105, -0.105], [0.045, -0.085], [0.045, -0.225], [-0.110, -0.225], [-0.085, -0.02]], A_IVORY.darkened(0.18), "shield", 0.076, 0.014)
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.08), Vector3(0.088, 0, 0.225), TEAM)


## 羅鐵山（礦工出身的步將，全國數一數二的力氣）：厚黑鐵札甲，兩肩黑熊皮，胸前護心大鐵鏡
static func armor_b_luo(root: Node3D) -> void:
	P._lamellar(root, {"c": B_IRON_L, "cd": B_IRON.darkened(0.1), "trim": P.COPPER, "robe": BEAR.lightened(0.05), "belt": P.COPPER.darkened(0.25), "w": 1.24})
	var spine := _j(root, "Spine")
	_cyl(spine, "MetalMirrorRim", 0.140, 0.150, 0.035, Vector3(0, 0.275, 0.182), P.COPPER, Vector3(86, 0, 0))
	_cyl(spine, "MetalMirror", 0.105, 0.112, 0.035, Vector3(0, 0.278, 0.200), B_IRON_L.lightened(0.18), Vector3(86, 0, 0))
	P._long_cape(root, BEAR, BEAR.darkened(0.35), 1.14, 0.34, Color(0, 0, 0, 0), "Pelt")
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		for k in 5:
			var a := TAU * k / 5.0
			_ball(_j(root, "Shoulder" + s), "Pelt", Vector3(0.21, 0.19, 0.21), Vector3(0.03 * side + 0.075 * cos(a), 0.085, 0.085 * sin(a)), BEAR.lightened(0.05) if k % 2 == 0 else BEAR.darkened(0.25))
	P._marks(root, 0.236)


## 光頭、燒傷的額角、濃密的黑色絡腮長鬍，粗銅耳環
static func head_b_luo(root: Node3D) -> void:
	var skin := P.FACE.darkened(0.10)
	var head := P._face_m(root, P.HAIR_BLACK, 2, skin)
	_ball(head, "FaceScalp", Vector3(0.265, 0.24, 0.270), Vector3(0, 0.205, -0.006), skin)
	_ball(head, "Beard", Vector3(0.26, 0.19, 0.17), Vector3(0, -0.005, 0.055), P.HAIR_BLACK)
	_box(head, "Scar", Vector3(0.065, 0.055, 0.02), Vector3(-0.078, 0.245, 0.104), Color(0.50, 0.27, 0.21), Vector3(-26, -30, 18))
	for s in [1.0, -1.0]:
		_ball(head, "MetalEarring", Vector3(0.034, 0.062, 0.050), Vector3(0.140 * s, 0.075, 0.0), P.COPPER.lightened(0.15))


## 厚鐵方盾：交錯兩把礦鎬、鉚釘邊
static func shield_b_luo(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.25, 0.38], [0.25, 0.38], [0.27, 0.0], [0.22, -0.40], [-0.22, -0.40], [-0.27, 0.0]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, P.COPPER, "shield", 0.03, 0.04)
	_slab(mt, "MetalFace", _scaled(o, 0.88), B_IRON, "shield", 0.045, 0.04)
	for s in [1.0, -1.0]:
		var m := ProceduralRigs._joint(mt, "PickMount", Vector3(0.090, 0.0, -0.08))
		m.rotation_degrees.x = 34 * s
		_box(m, "Haft", Vector3(0.020, 0.030, 0.36), Vector3.ZERO, WOOD)
		_slab(m, "MetalPick", [[-0.125, 0.115], [0.0, 0.180], [0.125, 0.115], [0.0, 0.140]], STEEL, "shield", 0.002, 0.020)
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.09), Vector3(0.092, 0, 0.26), TEAM)


## 葉清河（年輕的步軍將領）：梨白戰袍、亮銀札甲，淡青長披風，乾淨俐落
static func armor_b_ye(root: Node3D) -> void:
	P._lamellar(root, {"c": Color(0.48, 0.50, 0.53), "cd": Color(0.34, 0.36, 0.39), "trim": PEAR.darkened(0.1), "robe": PEAR.darkened(0.12), "belt": Color(0.20, 0.32, 0.33), "w": 1.02, "mirror": true, "glass": STEEL})
	P._long_cape(root, Color(0.19, 0.31, 0.32), PEAR.darkened(0.05), 1.02, 0.50, Color(0.19, 0.31, 0.32).darkened(0.12))
	P._marks(root, 0.215)


## 銀盔、兩側往後掠的短鐵片，盔頂一撮淡青短纓，年輕無鬚
static func helm_b_ye(root: Node3D) -> void:
	var iron := Color(0.48, 0.50, 0.53)
	var head := P._face_m(root, P.HAIR_BLACK, 0, P.FACE.lightened(0.05))
	Q._dome(head, iron)
	_loft(head, "MetalBrow", [[0.250, 0.161, 0.166], [0.205, 0.168, 0.173]], P.OLD_GOLD.darkened(0.05))
	_loft(head, "MetalNape", [[0.21, 0.160, 0.165], [0.08, 0.172, 0.172], [-0.03, 0.200, 0.190]], iron.darkened(0.25), Vector2(1.0, TAU - 1.0))
	_slab(head, "MetalPlate", [[-0.030, 0.23], [0.030, 0.23], [0.040, 0.31], [0.0, 0.365], [-0.040, 0.31]], P.OLD_GOLD.darkened(0.05), "blade", 0.160, 0.016)
	_cyl(head, "MetalSpike", 0.018, 0.034, 0.10, Vector3(0, 0.44, 0), iron)
	for k in 3:
		_ball(head, "Tassel", Vector3(0.115 - 0.022 * k, 0.09, 0.115 - 0.022 * k), Vector3(0, 0.500 + 0.050 * k, 0), Color(0.30, 0.48, 0.47))


## 白漆六角長盾、一枝斜斜的梨花
static func shield_b_ye(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[0.0, 0.46], [0.25, 0.32], [0.25, -0.34], [0.0, -0.48], [-0.25, -0.34], [-0.25, 0.32]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, Color(0.34, 0.36, 0.39), "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(o, 0.88), PEAR.darkened(0.12), "shield", 0.045, 0.04)
	_box(mt, "Branch", Vector3(0.020, 0.028, 0.46), Vector3(0.088, 0.0, -0.10), LEATHER_D, Vector3(28, 0, 0))
	for q in [[-0.095, 0.02], [0.020, -0.075], [0.100, -0.20], [-0.010, -0.235], [0.075, 0.03]]:
		_ball(mt, "Blossom", Vector3(0.030, 0.082, 0.082), Vector3(0.094, q[0], q[1]), Color(0.86, 0.84, 0.80))
		_ball(mt, "Blossom", Vector3(0.034, 0.030, 0.030), Vector3(0.100, q[0], q[1]), P.OLD_GOLD)
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.09), Vector3(0.092, 0, 0.23), TEAM)


## 借 B 國長槍：零件名改成 Spear__ 開頭，才會歸到長槍圖層
static func _b_spear(root: Node3D, piece: String) -> void:
	NationPartsB.new().call(piece, root)
	for m in _j(root, "WeaponMount").get_children():
		if m is MeshInstance3D and not String(m.name).contains("__"):
			m.name = "Spear__" + String(m.name)


static func weapon_b_ye(root: Node3D) -> void:
	_b_spear(root, "weapon_spear_tassel")


static func weapon_b_tian(root: Node3D) -> void:
	_b_spear(root, "weapon_spear_plain")


## 田大成（莊主，種田出身）：粗麻短褐、半身皮甲，褲腳紮起，腰後插一把鐮刀
static func armor_b_tian(root: Node3D) -> void:
	Q._coat(root, {"coat": HEMP, "hem": HEMP.darkened(0.35), "arm": HEMP.darkened(0.08), "fore": HEMP.darkened(0.30), "fore_n": "Wrap", "vest": LEATHER_D.lightened(0.06), "belt": HEMP.darkened(0.5), "thigh": HEMP.darkened(0.4), "shin": HEMP.darkened(0.2), "low": -0.28, "wide": 1.04, "w": 1.08, "buckle": B_BRONZE.darkened(0.3)})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	for s in [1.0, -1.0]:
		_box(spine, "Scarf", Vector3(0.042, 0.20, 0.022), Vector3(0.050 * s, 0.395, 0.178), HEMP.lightened(0.10), Vector3(-18, 0, 24 * s))
	for y in [0.24, 0.12]:
		_box(spine, "Lace", Vector3(0.32, 0.022, 0.03), Vector3(0, y, 0.196), HEMP.lightened(0.05))
	_cyl(hips, "Haft", 0.014, 0.016, 0.20, Vector3(0.235, -0.04, 0.130), WOOD, Vector3(0, 0, 8))
	for k in 5:
		var a := lerpf(0.0, 1.9, k / 4.0)
		_box(hips, "MetalSickle", Vector3(0.050, 0.026, 0.016), Vector3(0.310 - 0.085 * cos(a), 0.065 + 0.085 * sin(a), 0.135), STEEL, Vector3(0, 0, 90 - rad_to_deg(a)))
	P._marks(root, 0.214)


## 白布巾包頭、皺紋深的黑臉、花白短鬚
static func head_b_tian(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_GREY, 0, P.FACE.darkened(0.18))
	_box(head, "Beard", Vector3(0.11, 0.026, 0.03), Vector3(0, 0.080, 0.134), P.HAIR_GREY)
	_ball(head, "Beard", Vector3(0.090, 0.095, 0.06), Vector3(0, -0.015, 0.108), P.HAIR_GREY)
	_loft(head, "Hair", [[0.20, 0.136, 0.138, -0.01], [0.03, 0.122, 0.126, -0.03]], P.HAIR_GREY, Vector2(1.2, TAU - 1.2))
	_loft(head, "Wrapcloth", [[0.330, 0.02, 0.02], [0.310, 0.110, 0.112], [0.25, 0.148, 0.152], [0.200, 0.146, 0.150]], Color(0.55, 0.52, 0.45))
	_loft(head, "Wrapcloth", [[0.248, 0.152, 0.156], [0.208, 0.158, 0.162]], Color(0.42, 0.39, 0.33))
	for s in [1.0, -1.0]:
		_ball(head, "Wrapcloth", Vector3(0.10, 0.045, 0.04), Vector3(0.045 * s, 0.232, 0.168), Color(0.42, 0.39, 0.33), Vector3(0, 0, 30 * s))


## 杜九（寨主，走私馬幫投誠的）：暮紫灰舊衣、拼湊的皮甲，單邊鐵護肩、頸上紅巾，兩個錢袋
static func armor_b_du(root: Node3D) -> void:
	Q._coat(root, {"coat": DUSK, "hem": LEATHER_D, "arm": DUSK.darkened(0.12), "fore": LEATHER, "vest": LEATHER, "belt": B_RED_D, "shin": B_BLACK, "low": -0.32, "wide": 0.96, "w": 1.0, "buckle": B_BRONZE})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_lames(_j(root, "ShoulderR"), "MetalSleeve", [0.08, 0.130, 0.140], [-0.17, 0.146, 0.154], 3, B_IRON_L, B_IRON)
	_box(spine, "Strap", Vector3(0.050, 0.52, 0.40), Vector3(0, 0.19, 0), LEATHER_D, Vector3(0, 0, -36))
	for k in 3:
		_box(spine, "MetalKnife", Vector3(0.026, 0.10, 0.02), Vector3(0.070 - 0.070 * k, 0.285 - 0.095 * k, 0.206), STEEL, Vector3(0, 0, -36))
	_loft(spine, "Scarf", [[0.500, 0.165, 0.150], [0.450, 0.232, 0.200], [0.400, 0.215, 0.185]], B_RED.darkened(0.15))
	for s in [1.0, -1.0]:
		_ball(hips, "Pouch", Vector3(0.095, 0.115, 0.075), Vector3(0.225 * s, -0.03, 0.150), LEATHER_D.lightened(0.05))
	P._long_cape(root, DUSK.darkened(0.3), DUSK.darkened(0.5), 0.96, 0.16)
	P._marks(root, 0.208)


## 高馬尾、額上一條紅布帶，削瘦的臉、下巴一撮短鬚
static func head_b_du(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BLACK, 0, P.FACE.darkened(0.08))
	_ball(head, "Beard", Vector3(0.060, 0.070, 0.05), Vector3(0, -0.005, 0.112), P.HAIR_BLACK)
	_box(head, "Scar", Vector3(0.012, 0.090, 0.02), Vector3(-0.085, 0.120, 0.112), Color(0.50, 0.27, 0.21), Vector3(0, -20, -10))
	P._hair(head, P.HAIR_BLACK, 0.03)
	_loft(head, "Headband", [[0.246, 0.137, 0.139, -0.008], [0.206, 0.142, 0.143, -0.008]], B_RED.darkened(0.15))
	_ball(head, "MetalTie", Vector3(0.085, 0.060, 0.085), Vector3(0, 0.315, -0.095), B_BRONZE)
	for k in 6:
		_ball(head, "Hair", Vector3(0.105 - 0.008 * k, 0.12, 0.095), Vector3(0, 0.355 - 0.014 * k * k + 0.006 * k, -0.120 - 0.030 * k), P.HAIR_BLACK)


# ---------------------------------------------------------------------------
# C 伊斯卡爾王國貴族：只有村莊
# ---------------------------------------------------------------------------
## 安塞姆騎士（最年輕的貴族次子）：淡冰藍厚呢短外衣、鎖甲袖，白毛領與短斗篷
static func armor_c_anselm(root: Node3D) -> void:
	Q._coat(root, {"coat": C_ICE_D.lightened(0.05), "hem": P.WHITE_FUR_D, "arm": NationPartsC.C_IRON, "arm_n": "MailUpper", "fore": LEATHER_D, "low": -0.34, "wide": 0.95, "w": 1.0, "shin": LEATHER_D, "buckle": C_SILVER})
	var spine := _j(root, "Spine")
	for k in 4:
		for s in [1.0, -1.0]:
			_ball(spine, "MetalButton", Vector3(0.032, 0.032, 0.02), Vector3(0.050 * s, 0.355 - 0.080 * k, 0.176 + 0.010 * minf(k, 2)), C_SILVER)
	P._long_cape(root, C_ICE_D.darkened(0.15), P.WHITE_FUR_D, 0.98, 0.18)
	P._collar(root, P.WHITE_FUR, P.WHITE_FUR_D, Vector2(0.235, 0.18), 0.135, 0.450)
	P._marks(root, 0.200)


## 深藍毛邊圓帽、耳罩翻起，淺褐短髮、沒有鬍子、凍紅的鼻頭
static func head_c_anselm(root: Node3D) -> void:
	var hair := Color(0.36, 0.25, 0.15)
	var head := P._face_m(root, hair, 0, P.FACE.lightened(0.06))
	_ball(head, "FaceNoseTip", Vector3(0.042, 0.036, 0.03), Vector3(0, 0.092, 0.152), Color(0.72, 0.36, 0.30))
	P._hair(head, hair, 0.04)
	_loft(head, "Cap", [[0.370, 0.02, 0.02], [0.352, 0.105, 0.108], [0.25, 0.150, 0.154]], C_ICE_D.darkened(0.1))
	_loft(head, "CapFur", [[0.285, 0.156, 0.160], [0.245, 0.182, 0.186], [0.205, 0.160, 0.164]], P.WHITE_FUR)
	for s in [1.0, -1.0]:
		_ball(head, "CapFur", Vector3(0.055, 0.12, 0.13), Vector3(0.165 * s, 0.290, -0.01), P.WHITE_FUR_D)


## 冰藍小盾、兩道相疊的白屋簷（村莊的屋頂）
static func shield_c_anselm(root: Node3D) -> void:
	var mt := P._heater(root, NationPartsC.C_IRON, C_ICE_D, 0.94)
	for z in [0.03, -0.11]:
		for s in [1.0, -1.0]:
			_box(mt, "Roof", Vector3(0.020, 0.200, 0.048), Vector3(0.086, 0.078 * s, z), P.WHITE_FUR.lightened(0.1), Vector3(-34 * s, 0, 0))


## 提伯騎士（窮得只剩盔甲的巡雪騎士）：褪色的鱗甲、灰藍舊罩裙，狼皮短披肩
static func armor_c_tibor(root: Node3D) -> void:
	P._northern(root, {"body": NationPartsC.C_IRON, "body2": NationPartsC.C_IRON.darkened(0.2), "tunic": C_GREY, "hem": C_FUR_D.darkened(0.3), "trim": STEEL_D, "arm": MAIL.darkened(0.15), "fore": NationPartsC.C_IRON, "fore_n": "MetalBracer", "shin": LEATHER_D, "w": 1.08, "low": -0.36, "wide": 0.99})
	var wolf := Color(0.31, 0.32, 0.335)
	P._long_pelt(root, wolf, wolf.darkened(0.3), 1.0, 0.10)
	P._collar(root, wolf.lightened(0.10), wolf.darkened(0.15), Vector2(0.250, 0.19), 0.145, 0.455)
	_box(_j(root, "Spine"), "Strap", Vector3(0.050, 0.52, 0.41), Vector3(0, 0.18, 0), LEATHER, Vector3(0, 0, 34))
	P._marks(root, 0.215)


## 凹了一塊的圓頂護鼻盔、鎖甲護頸，黑鬍結霜
static func helm_c_tibor(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BLACK, 1)
	_ball(head, "Beard", Vector3(0.20, 0.15, 0.12), Vector3(0, -0.020, 0.080), P.HAIR_BLACK)
	for q in [[-0.05, -0.05], [0.045, -0.06], [0.0, -0.025]]:
		_ball(head, "Beard", Vector3(0.045, 0.050, 0.028), Vector3(q[0], q[1], 0.140), P.WHITE_FUR)
	_loft(head, "MailCoif", [[0.22, 0.156, 0.160], [0.03, 0.156, 0.158], [-0.09, 0.210, 0.182]], MAIL.darkened(0.15), Vector2(0.92, TAU - 0.92))
	Q._dome(head, NationPartsC.C_IRON.lightened(0.05))
	_ball(head, "Dent", Vector3(0.10, 0.09, 0.05), Vector3(0.078, 0.335, 0.100), NationPartsC.C_IRON.darkened(0.35), Vector3(-40, 30, 0))
	_loft(head, "MetalBrow", [[0.245, 0.161, 0.166], [0.203, 0.167, 0.172]], STEEL_D)
	_box(head, "MetalNasal", Vector3(0.036, 0.13, 0.03), Vector3(0, 0.155, 0.176), STEEL_D)
	_loft(head, "TeamBand", [[0.300, 0.144, 0.149], [0.262, 0.156, 0.161]], TEAM)


## 灰盾、一隻朝上的狼爪印
static func shield_c_tibor(root: Node3D) -> void:
	var mt := P._heater(root, NationPartsC.C_IRON.darkened(0.2), C_GREY)
	_ball(mt, "Paw", Vector3(0.028, 0.155, 0.125), Vector3(0.088, 0, -0.135), P.WHITE_FUR_D)
	for q in [[-0.105, -0.045], [-0.040, 0.010], [0.040, 0.010], [0.105, -0.045]]:
		_ball(mt, "Paw", Vector3(0.028, 0.058, 0.080), Vector3(0.088, q[0], q[1]), P.WHITE_FUR_D)


## 赫伯騎士（管鹽倉與雪橇隊的胖貴族）：深藍厚絨長襖、白毛滾邊大衣襟，圍巾塞在領口，一串鑰匙
static func armor_c_herbert(root: Node3D) -> void:
	var wool := Color(0.13, 0.18, 0.26)
	Q._coat(root, {"coat": wool, "hem": P.WHITE_FUR_D, "arm": wool.darkened(0.1), "fore": wool.darkened(0.25), "fore_n": "Sleeve", "low": -0.44, "wide": 1.14, "w": 1.14, "shin": LEATHER_D, "buckle": C_SILVER})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_ball(spine, "Coat", Vector3(0.49, 0.42, 0.45), Vector3(0, 0.12, 0.030), wool)
	for k in 5:
		_ball(spine, "FurTrim", Vector3(0.080, 0.105, 0.05), Vector3(0.055, 0.375 - 0.085 * k, 0.190 + 0.030 * sin(PI * k / 4.0)), P.WHITE_FUR if k % 2 == 0 else P.WHITE_FUR_D)
	for k in 5:
		_ball(hips, "FurTrim", Vector3(0.080, 0.105, 0.05), Vector3(0.058, -0.02 - 0.085 * k, 0.222 + 0.020 * k), P.WHITE_FUR_D if k % 2 == 0 else P.WHITE_FUR)
	for k in 3:
		_box(hips, "MetalKey", Vector3(0.022, 0.12, 0.018), Vector3(-0.215 + 0.034 * k, -0.02, 0.216 + 0.010 * k), STEEL if k != 1 else P.OLD_GOLD, Vector3(-9, 0, -10 + 10 * k))
	P._collar(root, P.WHITE_FUR, P.WHITE_FUR_D, Vector2(0.265, 0.20), 0.150, 0.450)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.13, 0.082, 0.082], [-0.18, 0.112, 0.112], [-0.23, 0.082, 0.082]], P.WHITE_FUR_D)
	P._marks(root, 0.262)


## 圓臉、沙褐色短鬍、深藍軟絨帽塌向一邊、銀帽章
static func head_c_herbert(root: Node3D) -> void:
	var hair := P.HAIR_BLOND.darkened(0.25)
	var head := P._face_m(root, hair, 1, P.FACE.lerp(Color(0.80, 0.42, 0.34), 0.15))
	_ball(head, "FaceCheek", Vector3(0.275, 0.17, 0.22), Vector3(0, 0.065, 0.030), P.FACE.lerp(Color(0.80, 0.42, 0.34), 0.15))
	_ball(head, "Beard", Vector3(0.24, 0.12, 0.16), Vector3(0, -0.012, 0.062), hair)
	P._hair(head, hair, 0.02)
	_loft(head, "CapFur", [[0.275, 0.152, 0.156], [0.240, 0.176, 0.180], [0.202, 0.156, 0.160]], P.WHITE_FUR_D)
	_ball(head, "Cap", Vector3(0.38, 0.13, 0.36), Vector3(0.040, 0.310, -0.01), Color(0.13, 0.18, 0.26), Vector3(0, 0, -12))
	_cyl(head, "MetalBadge", 0.034, 0.038, 0.025, Vector3(-0.070, 0.300, 0.150), C_SILVER.lightened(0.15), Vector3(80, -20, 0))


## 深藍長盾、三個疊起來的白鹽堆
static func shield_c_herbert(root: Node3D) -> void:
	var mt := P._heater(root, C_SILVER, Color(0.13, 0.18, 0.26), 1.10)
	for q in [[-0.105, -0.15], [0.105, -0.15], [0.0, 0.03]]:
		_slab(mt, "Salt", [[q[0], q[1] + 0.115], [q[0] + 0.092, q[1] - 0.045], [q[0] - 0.092, q[1] - 0.045]], P.WHITE_FUR.lightened(0.12), "shield", 0.080, 0.018)


# ---------------------------------------------------------------------------
# D 斯卡德海姆王國：只有村莊
# ---------------------------------------------------------------------------
## 斯文（頭人，農家大漢）：粗麻長衣、舊鎖甲背心，羊皮披肩、寬皮帶插著木匠錘
static func armor_d_sven(root: Node3D) -> void:
	var sheep := Color(0.45, 0.42, 0.36)
	P._northern(root, {"body": MAIL.darkened(0.2), "tunic": NationPartsD.HEMP, "hem": NationPartsD.RED_D, "trim": STEEL_D, "arm": NationPartsD.HEMP.darkened(0.1), "arm_n": "Upper", "fore": LEATHER, "thigh": NationPartsD.HEMP_D, "shin": NationPartsD.HEMP_D, "w": 1.18, "low": -0.40, "wide": 1.06})
	NationPartsD._wraps(root, NationPartsD.HEMP)
	P._long_pelt(root, sheep, sheep.darkened(0.28), 1.06, 0.08)
	P._collar(root, sheep.lightened(0.05), sheep.darkened(0.2), Vector2(0.275, 0.205), 0.155, 0.450)
	var hips := _j(root, "Hips")
	_cyl(hips, "Haft", 0.016, 0.018, 0.24, Vector3(-0.215, -0.06, 0.165), WOOD, Vector3(0, 0, -6))
	_box(hips, "MetalHammer", Vector3(0.13, 0.065, 0.060), Vector3(-0.205, 0.070, 0.180), STEEL_D)
	P._marks(root, 0.234)


## 亂蓬蓬的淺褐長髮、寬額，厚短鬍，頭上一條編繩
static func head_d_sven(root: Node3D) -> void:
	var hair := Color(0.40, 0.29, 0.17)
	var head := P._face_m(root, hair, 1)
	_ball(head, "Beard", Vector3(0.25, 0.18, 0.15), Vector3(0, -0.020, 0.070), hair)
	P._hair(head, hair, -0.12, 0.98)
	for q in [[0.06, 0.305, 0.045], [-0.07, 0.300, 0.03], [0.0, 0.325, -0.03], [0.10, 0.275, -0.04], [-0.10, 0.275, -0.05]]:
		_ball(head, "Hair", Vector3(0.12, 0.075, 0.12), Vector3(q[0], q[1], q[2]), hair if q[0] > 0.0 else hair.darkened(0.15))
	for k in 16:
		var a := TAU * k / 16.0
		_ball(head, "Rope", Vector3(0.056, 0.030, 0.040), Vector3(sin(a) * 0.142, 0.228, cos(a) * 0.143 - 0.008), NationPartsD.RED_D.lightened(0.05) if k % 2 == 0 else D_BONE.darkened(0.25))


## 木紋大圓盾：沒有上漆，三塊橫板、紅褐手印
static func shield_d_sven(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.36, LEATHER_D, WOOD.darkened(0.12), "Rim")
	for y in [-0.105, 0.105]:
		_box(mt, "Plank", Vector3(0.016, 0.016, 0.56), Vector3(0.082, y, -0.02), WOOD.darkened(0.5))
	_ball(mt, "Hand", Vector3(0.024, 0.125, 0.125), Vector3(0.086, 0.0, -0.140), NationPartsD.RED_D.lightened(0.08))
	for k in 4:
		var a := lerpf(-0.45, 0.45, k / 3.0)
		_ball(mt, "Hand", Vector3(0.022, 0.034, 0.110), Vector3(0.086, sin(a) * 0.115, -0.140 + cos(a) * 0.115), NationPartsD.RED_D.lightened(0.08), Vector3(-rad_to_deg(a), 0, 0))
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.07), Vector3(0.094, 0, 0.245), TEAM)


## 歐妮（女頭人，帶村民守望的投矛手）：赭黃厚呢衣、皮背心，灰羊毛披巾斜搭、骨釦
static func armor_d_oddny(root: Node3D) -> void:
	var ochre := NationPartsD.OCHRE.darkened(0.15)
	Q._coat(root, {"coat": ochre, "hem": NationPartsD.HEMP_D, "arm": ochre.darkened(0.12), "fore": LEATHER, "vest": LEATHER_D.lightened(0.05), "low": -0.40, "wide": 0.96, "w": 1.02, "thigh": NationPartsD.HEMP_D, "shin": LEATHER, "buckle": D_BONE.darkened(0.2)})
	NationPartsD._wraps(root, NationPartsD.HEMP)
	var spine := _j(root, "Spine")
	var shawl := Color(0.34, 0.335, 0.325)
	_loft(spine, "Shawl", [[0.475, 0.205, 0.170], [0.400, 0.262, 0.225], [0.330, 0.258, 0.226]], shawl)
	_loft(spine, "Shawl", [[0.345, 0.260, 0.227], [0.320, 0.266, 0.232]], NationPartsD.RED_D)
	_box(spine, "Shawl", Vector3(0.12, 0.30, 0.03), Vector3(0.085, 0.215, 0.226), shawl.darkened(0.12), Vector3(-4, 0, 14))
	_cyl(spine, "Bone", 0.014, 0.014, 0.13, Vector3(0.040, 0.385, 0.236), D_BONE, Vector3(0, 0, 62))
	P._marks(root, 0.208)


## 深褐髮盤成環辮繞在頭上，亞麻髮帶
static func head_d_oddny(root: Node3D) -> void:
	var hair := Color(0.235, 0.145, 0.085)
	var head := P._face_w(root, hair)
	P._hair(head, hair, 0.03, 1.02)
	for k in 12:
		var a := TAU * k / 12.0
		_ball(head, "Hair", Vector3(0.085, 0.070, 0.085), Vector3(sin(a) * 0.118, 0.272, cos(a) * 0.118 - 0.012), hair if k % 2 == 0 else hair.lightened(0.10))
	_loft(head, "Headband", [[0.240, 0.140, 0.141, -0.008], [0.214, 0.143, 0.144, -0.008]], NationPartsD.HEMP.lightened(0.15))


## 小圓盾：赭黃底、一座骨白烽火堆（三根木頭與火）
static func shield_d_oddny(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.30, NationPartsD.HEMP_D, NationPartsD.OCHRE.darkened(0.25), "Rim")
	for r in [-32.0, 0.0, 32.0]:
		_box(mt, "Log", Vector3(0.020, 0.034, 0.18), Vector3(0.085, r * 0.0013, -0.115), D_BONE.darkened(0.15), Vector3(r, 0, 0))
	_slab(mt, "Fire", [[-0.075, -0.04], [-0.050, 0.055], [-0.020, 0.010], [0.0, 0.110], [0.028, 0.015], [0.055, 0.060], [0.075, -0.04]], NationPartsD.RED_D.lightened(0.12), "shield", 0.080, 0.014)
	_box(mt, "TeamBand", Vector3(0.025, 0.26, 0.065), Vector3(0.092, 0, 0.185), TEAM)


# ---------------------------------------------------------------------------
# E 艾森哈特王國
# ---------------------------------------------------------------------------
## 魯道夫男爵（第二座城堡的守將，鐵匠世家）：深灰半身板甲、厚鍛造皮圍裙，灰羊毛領，胸前風箱似的橫稜
static func armor_e_rudolf(root: Node3D) -> void:
	P._plate(root, {"c": E_IRON_L, "cd": E_IRON, "trim": E_SILVER.darkened(0.25), "cloth": Color(0.12, 0.115, 0.115), "hem": E_IRON_D, "w": 1.12, "pad": 1.04, "skirt": -0.40})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	for k in 4:
		_loft(spine, "MetalRib", [[0.335 - 0.075 * k, 0.232 - 0.010 * k, 0.200 - 0.004 * k], [0.310 - 0.075 * k, 0.236 - 0.010 * k, 0.206 - 0.004 * k]], E_SILVER.darkened(0.30))
	_loft(hips, "Apron", [[0.05, 0.250, 0.222], [-0.44, 0.318, 0.282]], Color(0.17, 0.155, 0.15), Vector2(-0.70, 0.70), 8)
	for s in [1.0, -1.0]:
		_ball(hips, "MetalRivet", Vector3(0.036, 0.036, 0.02), Vector3(0.115 * s, 0.00, 0.222), E_SILVER)
	P._long_cape(root, Color(0.16, 0.165, 0.175), E_IRON_D, 1.06, 0.48)
	P._collar(root, Color(0.33, 0.335, 0.345), Color(0.22, 0.225, 0.235), Vector2(0.260, 0.20), 0.145, 0.455)
	P._marks(root, 0.258)


## 露臉平頂鐵盔、寬眉簷、盔頂三道銀稜，深灰方鬍
static func helm_e_rudolf(root: Node3D) -> void:
	var hair := Color(0.23, 0.225, 0.225)
	var head := P._face_m(root, hair, 1)
	_box(head, "Beard", Vector3(0.18, 0.14, 0.10), Vector3(0, -0.030, 0.080), hair)
	_loft(head, "MetalSkull", [[0.355, 0.01, 0.01], [0.350, 0.128, 0.132], [0.27, 0.152, 0.158], [0.200, 0.160, 0.166]], E_IRON_L)
	_loft(head, "MetalBrow", [[0.240, 0.162, 0.168], [0.212, 0.198, 0.206], [0.196, 0.194, 0.202]], E_IRON)
	_loft(head, "MetalNape", [[0.21, 0.162, 0.167], [0.06, 0.176, 0.176], [-0.03, 0.205, 0.192]], E_IRON, Vector2(1.0, TAU - 1.0))
	for x in [-0.055, 0.0, 0.055]:
		_box(head, "MetalRidge", Vector3(0.022, 0.030, 0.25 - absf(x) * 0.9), Vector3(x, 0.362, 0), E_SILVER.darkened(0.15))
	_loft(head, "TeamBand", [[0.300, 0.146, 0.151], [0.262, 0.156, 0.162]], TEAM)


## 深灰大方盾、銀色鐵砧
static func shield_e_rudolf(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.27, 0.38], [0.27, 0.38], [0.27, -0.30], [0.16, -0.44], [-0.16, -0.44], [-0.27, -0.30]]
	_slab(mt, "Back", _scaled(o, 0.94), LEATHER_D, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, E_SILVER.darkened(0.15), "shield", 0.03, 0.04)
	_slab(mt, "MetalFace", _scaled(o, 0.88), E_IRON, "shield", 0.045, 0.04)
	_slab(mt, "MetalAnvil", [[-0.17, 0.10], [0.13, 0.10], [0.20, 0.07], [0.13, 0.02], [0.065, 0.0], [0.050, -0.09], [0.115, -0.16], [-0.115, -0.16], [-0.050, -0.09], [-0.065, 0.0], [-0.13, 0.03]], E_SILVER, "shield", 0.082, 0.016)
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.09), Vector3(0.092, 0, 0.25), TEAM)


## 葛蕾塔騎士（只有一座村莊的女騎士，管林場與炭窯）：炭黑棉甲、鐵胸甲，灰短披肩、灰皮手套
static func armor_e_greta(root: Node3D) -> void:
	Q._coat(root, {"coat": Color(0.13, 0.13, 0.14), "hem": E_SILVER.darkened(0.35), "arm": E_CLOTH.darkened(0.1), "fore": E_IRON, "fore_n": "MetalBracer", "vest": E_IRON_L, "vest_n": "MetalCuirass", "belt": Color(0.20, 0.185, 0.175), "low": -0.36, "wide": 0.96, "w": 1.0, "thigh": Color(0.15, 0.15, 0.16), "shin": E_IRON, "shin_n": "MetalGreave", "buckle": E_SILVER})
	var spine := _j(root, "Spine")
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "MetalPauldron", Vector3(0.24, 0.16, 0.26), Vector3(0.02 if s == "L" else -0.02, 0.05, 0), E_IRON_L)
	_box(spine, "MetalKeel", Vector3(0.026, 0.28, 0.03), Vector3(0, 0.21, 0.200), E_SILVER.darkened(0.2), Vector3(-4, 0, 0))
	P._long_cape(root, Color(0.27, 0.275, 0.285), E_IRON_D, 0.96, 0.14)
	P._marks(root, 0.206)


## 黑色及肩直髮、額上一道窄鐵箍，臉頰一抹炭灰
static func head_e_greta(root: Node3D) -> void:
	var hair := Color(0.085, 0.08, 0.085)
	var head := P._face_w(root, hair)
	P._hair(head, hair, -0.05, 0.92)
	_loft(head, "MetalCirclet", [[0.244, 0.138, 0.139, -0.008], [0.216, 0.142, 0.143, -0.008]], E_SILVER.darkened(0.1))
	_box(head, "Coal", Vector3(0.050, 0.018, 0.02), Vector3(0.070, 0.092, 0.112), Color(0.27, 0.22, 0.20), Vector3(0, 28, -12))


# ---------------------------------------------------------------------------
# Leo 指定的三位（2026-12-25）：愛德華（A）、孤鴻的親信謝冬與許忠（B）。身形、武器、鬍子、性格照他的描述，配色與徽記是暫定
# ---------------------------------------------------------------------------
## 愛德華（年輕、正直、驍勇善戰，擅長快攻）：亮板甲、象牙白罩袍、胸前半輪旭日，及膝的琥珀色披風
static func armor_a_edward(root: Node3D) -> void:
	P._plate(root, {"c": A_PLATE.lightened(0.06), "cd": A_PLATE_D, "trim": P.OLD_GOLD, "cloth": A_IVORY.darkened(0.10), "hem": SUNRISE, "w": 1.03, "pad": 1.0, "skirt": -0.35})
	var spine := _j(root, "Spine")
	_loft(spine, "Tabard", [[0.38, 0.224, 0.182], [0.25, 0.232, 0.206], [0.02, 0.202, 0.178]], A_IVORY.darkened(0.10), Vector2(-1.15, 1.15), 12)
	_loft(_j(root, "Hips"), "Tabard", [[-0.02, 0.222, 0.196], [-0.34, 0.294, 0.262]], A_IVORY.darkened(0.10), Vector2(-1.0, 1.0), 12)
	_ball(spine, "Sun", Vector3(0.125, 0.125, 0.03), Vector3(0, 0.200, 0.204), SUNRISE.lightened(0.18), Vector3(-6, 0, 0))
	for k in 5:
		var a := lerpf(-1.25, 1.25, k / 4.0)
		_box(spine, "Sun", Vector3(0.022, 0.060, 0.02), Vector3(sin(a) * 0.105, 0.200 + cos(a) * 0.105, 0.200), SUNRISE.lightened(0.18), Vector3(-6, 0, -rad_to_deg(a)))
	_box(spine, "Horizon", Vector3(0.24, 0.075, 0.03), Vector3(0, 0.155, 0.206), A_BLUE.darkened(0.15))
	P._long_cape(root, SUNRISE, A_IVORY.darkened(0.2), 1.0, 0.36, SUNRISE.darkened(0.12))
	P._marks(root, 0.212)


## 不戴頭盔：往後梳的淺棕短髮、額上一圈細鋼箍，沒有鬍子
static func head_a_edward(root: Node3D) -> void:
	var hair := Color(0.34, 0.20, 0.10)
	var head := P._face_m(root, hair, 0, P.FACE.lightened(0.06))
	P._hair(head, hair, 0.02, 0.98)
	for q in [[-0.070, 0.296, 0.070], [0.0, 0.312, 0.062], [0.070, 0.300, 0.062], [0.040, 0.322, -0.02], [-0.045, 0.320, -0.02]]:
		_ball(head, "Hair", Vector3(0.095, 0.070, 0.125), Vector3(q[0], q[1], q[2]), hair.lightened(0.05) if q[0] >= 0.0 else hair, Vector3(-24, 0, -90.0 * q[0]))
	_loft(head, "MetalBrow", [[0.236, 0.139, 0.143, -0.008], [0.212, 0.141, 0.145, -0.008]], STEEL)


## 象牙白盾、下半天藍、一輪旭日從地平線升起
static func shield_a_edward(root: Node3D) -> void:
	var mt := P._heater(root, STEEL, A_IVORY.darkened(0.10))
	for k in 7:
		var a := lerpf(-1.35, 1.35, k / 6.0)
		_box(mt, "Sun", Vector3(0.018, 0.115, 0.026), Vector3(0.088, -0.07 + cos(a) * 0.150, sin(a) * 0.150), SUNRISE.lightened(0.10), Vector3(rad_to_deg(a), 0, 0))
	_slab(mt, "Sun", _oval(0.095, 0.095).map(func(q): return [q[0], q[1] - 0.07]), SUNRISE.lightened(0.18), "shield", 0.080, 0.016)
	_slab(mt, "Sea", [[-0.232, -0.07], [0.232, -0.07], [0.165, -0.205], [0.0, -0.405], [-0.165, -0.205]], A_BLUE.darkened(0.10), "shield", 0.088, 0.016)


## 謝冬的胖大體型：軀幹、下襬、四肢零件橫向放大，肩膀與腿跟著外移；關節不縮放，手上的武器才不會變形
static func _stout(root: Node3D) -> void:
	for jn in ["ShoulderL", "ShoulderR", "LegL", "LegR"]:
		_j(root, jn).position.x *= 1.16
	for q in [["Spine", Vector3(1.16, 1.0, 1.24)], ["Hips", Vector3(1.20, 1.0, 1.26)]]:
		for m in _j(root, q[0]).get_children():
			if m is MeshInstance3D:
				m.transform = Transform3D(Basis.from_scale(q[1]), Vector3.ZERO) * m.transform
	var cape := _j(root, "Spine").get_node_or_null("CapeLow") as Node3D
	if cape:
		for m in cape.get_children():
			if m is MeshInstance3D:
				m.transform = Transform3D(Basis.from_scale(Vector3(1.16, 1.0, 1.08)), Vector3.ZERO) * m.transform


## 謝冬（忠厚老實的猛將）：背嵬同款的黑鐵札甲與暗紅袍，甲片包著圓滾滾的肚子、繫一條寬紅腰帶，舊土色短披風
static func armor_b_xiedong(root: Node3D) -> void:
	var iron := NationPartsB.HY_IRON_L
	P._lamellar(root, {"c": iron, "cd": NationPartsB.HY_IRON, "trim": NationPartsB.HY_SILVER, "robe": NationPartsB.HY_RED, "belt": NationPartsB.HY_RED_D, "w": 1.24})
	var spine := _j(root, "Spine")
	for k in 4:              # 肚子：四圈往外鼓的甲片
		var y := 0.265 - 0.075 * k
		var r: float = [0.205, 0.228, 0.236, 0.226][k]
		_loft(spine, "MetalBelly", [[y, r, r * 0.90, 0.020], [y - 0.082, r + 0.010, (r + 0.010) * 0.90, 0.026]], iron if k % 2 == 0 else NationPartsB.HY_IRON)
	_loft(_j(root, "Hips"), "Sash", [[0.145, 0.238, 0.214, 0.020], [0.035, 0.246, 0.220, 0.020]], NationPartsB.HY_RED.darkened(0.1))
	for q in [[-0.055, -0.10, 9.0], [0.015, -0.13, -5.0]]:
		_box(_j(root, "Hips"), "Sash", Vector3(0.062, 0.24, 0.022), Vector3(q[0], q[1], 0.262), NationPartsB.HY_RED_D, Vector3(-9, 0, q[2]))
	P._long_cape(root, EARTH, EARTH.darkened(0.35), 1.08, 0.24, Color(0, 0, 0, 0))
	P._marks(root, 0.236)
	_stout(root)


## 圓臉、雙下巴、紅潤的臉頰、短短的絡腮鬍渣，只戴一頂沒有盔翼的樸素鐵盔
static func head_b_xiedong(root: Node3D) -> void:
	var skin := P.FACE.lightened(0.03)
	var iron := NationPartsB.HY_IRON_L
	var head := P._face_m(root, P.HAIR_BLACK, 0, skin)
	_ball(head, "FaceCheek", Vector3(0.295, 0.215, 0.250), Vector3(0, 0.085, 0.012), skin)
	_ball(head, "FaceChin", Vector3(0.250, 0.120, 0.200), Vector3(0, 0.005, 0.030), skin.darkened(0.06))
	for s in [1.0, -1.0]:
		_ball(head, "FaceCheek", Vector3(0.085, 0.070, 0.040), Vector3(0.080 * s, 0.092, 0.122), Color(0.62, 0.33, 0.25))
		_box(head, "Beard", Vector3(0.062, 0.022, 0.03), Vector3(0.030 * s, 0.070, 0.142), P.HAIR_BLACK, Vector3(0, 0, -14 * s))
		_box(head, "Eye", Vector3(0.036, 0.026, 0.03), Vector3(0.056 * s, 0.142, 0.130), DARK)
	Q._dome(head, iron)
	_loft(head, "MetalBrow", [[0.248, 0.164, 0.170], [0.203, 0.172, 0.178]], NationPartsB.HY_IRON)
	_loft(head, "MetalNape", [[0.21, 0.166, 0.170], [0.10, 0.185, 0.182], [0.0, 0.212, 0.198]], iron, Vector2(1.05, TAU - 1.05))
	_cyl(head, "MetalSpike", 0.016, 0.036, 0.07, Vector3(0, 0.43, 0), NationPartsB.HY_SILVER)
	for k in 5:
		var a := TAU * k / 5.0
		_ball(head, "Tassel", Vector3(0.080, 0.130, 0.080), Vector3(sin(a) * 0.036, 0.410, cos(a) * 0.036), NationPartsB.HY_RED)


## 梨花開山斧：寬大的半月斧面，斧面上一朵五瓣梨花，長柄、尾端鐵鐏
static func weapon_b_xiedong(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeTS__Haft", 0.030, 0.034, 1.44, Vector3(0, 0.32, 0), Color(0.20, 0.11, 0.075))
	for y in [-0.10, 0.36]:
		_cyl(w, "AxeTS__Wrap", 0.039, 0.039, 0.16, Vector3(0, y, 0), NationPartsB.HY_RED_D)
	_box(w, "AxeTS__MetalCheek", Vector3(0.15, 0.24, 0.10), Vector3(0.01, 0.86, 0), NationPartsB.HY_IRON_L)
	_slab(w, "AxeTS__MetalBlade", [[0.05, 0.95], [0.17, 1.02], [0.30, 1.20], [0.42, 1.10], [0.485, 0.95], [0.495, 0.82], [0.465, 0.68], [0.39, 0.53], [0.27, 0.45], [0.17, 0.68], [0.05, 0.77]], NationPartsB.HY_IRON_L.lightened(0.06), "blade", 0.0, 0.028)
	_slab(w, "AxeTS__MetalEdge", [[0.30, 1.20], [0.42, 1.10], [0.485, 0.95], [0.495, 0.82], [0.465, 0.68], [0.39, 0.53], [0.27, 0.45], [0.355, 0.60], [0.410, 0.72], [0.425, 0.83], [0.410, 0.94], [0.365, 1.06]], BLADE, "blade", 0.0, 0.034)
	_slab(w, "AxeTS__MetalBack", [[-0.05, 0.95], [-0.15, 0.93], [-0.19, 0.87], [-0.15, 0.80], [-0.05, 0.78]], NationPartsB.HY_IRON, "blade", 0.0, 0.050)
	_cyl(w, "AxeTS__MetalTip", 0.004, 0.030, 0.13, Vector3(0, 1.08, 0), NationPartsB.HY_SILVER)
	_cyl(w, "AxeTS__MetalButt", 0.026, 0.040, 0.10, Vector3(0, -0.42, 0), NationPartsB.HY_IRON_L)
	for z in [0.024, -0.024]:
		for k in 5:
			var a := TAU * k / 5.0
			_ball(w, "AxeTS__Blossom", Vector3(0.082, 0.082, 0.020), Vector3(0.265 + sin(a) * 0.056, 0.840 + cos(a) * 0.056, z), Color(0.88, 0.86, 0.82))
		_ball(w, "AxeTS__Blossom", Vector3(0.044, 0.044, 0.028), Vector3(0.265, 0.840, z), P.OLD_GOLD)


## 許忠（精瘦、精明多疑）：窄身的暗灰綠短甲、貼身束袖，斜披一件蓋住後背的短斗篷，弩裹在布裡背在身後
static func armor_b_xuzhong(root: Node3D) -> void:
	Q._coat(root, {"coat": JADE_GREY, "hem": NationPartsB.HY_RED_D, "arm": JADE_GREY.darkened(0.25), "fore": NationPartsB.HY_IRON_L, "fore_n": "MetalBracer", "vest": NationPartsB.HY_IRON_L, "vest_n": "MetalScale",
		"thigh": NationPartsB.HY_GREY, "shin": LEATHER_D, "low": -0.42, "wide": 0.86, "w": 0.90, "belt": NationPartsB.HY_RED_D, "buckle": NationPartsB.HY_SILVER})
	var spine := _j(root, "Spine")
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "MetalCap", Vector3(0.21, 0.15, 0.23), Vector3(0, 0.03, 0), NationPartsB.HY_IRON_L)
	_loft(spine, "Scarf", [[0.50, 0.135, 0.130], [0.44, 0.185, 0.155], [0.40, 0.205, 0.170]], NationPartsB.HY_RED_D)
	_box(spine, "Strap", Vector3(0.045, 0.56, 0.36), Vector3(0, 0.20, 0.0), LEATHER_D, Vector3(0, 0, 38))
	# 背後的弩囊：布裹到弩臂，只露出一小截鐵鐙與弩尾
	var q := ProceduralRigs._joint(spine, "XbowBack", Vector3(0.01, 0.20, -0.245))
	q.rotation_degrees = Vector3(4, 0, -32)
	_box(q, "Case", Vector3(0.115, 0.56, 0.100), Vector3(0, -0.02, 0), LEATHER_D.lightened(0.03))
	_box(q, "Case", Vector3(0.44, 0.125, 0.085), Vector3(0, 0.255, 0), LEATHER_D.lightened(0.03))
	for y in [-0.18, 0.08]:
		_box(q, "Strap", Vector3(0.125, 0.030, 0.110), Vector3(0, y, 0), NationPartsB.HY_RED_D)
	_box(q, "Stock", Vector3(0.055, 0.14, 0.065), Vector3(0, -0.36, 0), WOOD.darkened(0.2))
	_box(q, "MetalStirrup", Vector3(0.12, 0.030, 0.035), Vector3(0, 0.38, 0), NationPartsB.HY_IRON_L)
	# 腰側一筒弩矢
	var b := ProceduralRigs._joint(_j(root, "Hips"), "BoltMount", Vector3(-0.215, -0.06, -0.02))
	b.rotation_degrees = Vector3(12, 0, -8)
	_box(b, "Bolts", Vector3(0.075, 0.20, 0.12), Vector3.ZERO, LEATHER_D)
	for k in 3:
		_box(b, "Fletch", Vector3(0.020, 0.07, 0.022), Vector3(0, 0.125, -0.035 + 0.035 * k), JADE_GREY.lightened(0.35))
	P._marks(root, 0.196)


## 瘦長臉、瞇著的細眼、八字細鬚與下巴一小撮山羊鬍，黑布軟巾
static func head_b_xuzhong(root: Node3D) -> void:
	var skin := P.FACE.darkened(0.06)
	var head := P._face_m(root, P.HAIR_BLACK, 0, skin)
	for s in [1.0, -1.0]:
		_box(head, "Beard", Vector3(0.050, 0.014, 0.02), Vector3(0.036 * s, 0.076, 0.138), P.HAIR_BLACK, Vector3(0, 0, -24 * s))
		_ball(head, "FaceCheek", Vector3(0.045, 0.030, 0.025), Vector3(0.078 * s, 0.112, 0.118), skin.lightened(0.10))
	_ball(head, "Beard", Vector3(0.050, 0.085, 0.045), Vector3(0, -0.012, 0.118), P.HAIR_BLACK)
	P._hair(head, P.HAIR_BLACK, 0.06, 1.12)
	_loft(head, "Hat", [[0.350, 0.02, 0.02], [0.335, 0.095, 0.100], [0.265, 0.142, 0.146], [0.215, 0.146, 0.150]], NationPartsB.HY_GREY)
	_loft(head, "HatBand", [[0.238, 0.150, 0.154], [0.205, 0.152, 0.156]], NationPartsB.HY_RED_D)
	for s in [1.0, -1.0]:
		_box(head, "Hat", Vector3(0.036, 0.19, 0.016), Vector3(0.045 * s, 0.13, -0.165), NationPartsB.HY_GREY, Vector3(12, 0, 9 * s))


## 小圓盾：黑鐵面、一道彎彎的弦月
static func shield_b_xuzhong(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.235, 0.255), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.255, 0.275), NationPartsB.HY_IRON_L, "shield", 0.03, 0.035)
	_slab(mt, "Face", _oval(0.220, 0.240), JADE_GREY, "shield", 0.045, 0.035)
	_slab(mt, "Moon", [[-0.02, 0.150], [0.085, 0.120], [0.140, 0.020], [0.120, -0.085], [0.030, -0.150], [0.065, -0.070], [0.075, 0.010], [0.050, 0.090]], NationPartsB.HY_SILVER, "shield", 0.080, 0.014)
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.07), Vector3(0.088, 0, 0.170), TEAM)


## 手上的弩（圖層沿用弓：馬上射弩用騎射動作）：弩臂橫放在左手前方，弩托往後抵到右肩
static func bow_b_xuzhong(root: Node3D) -> void:
	var w := _j(root, "BowMount")
	var wood := Color(0.27, 0.155, 0.095)
	_box(w, "Bow__Stock", Vector3(0.070, 0.74, 0.080), Vector3(0, 0.26, 0), wood)
	_box(w, "Bow__Butt", Vector3(0.075, 0.13, 0.13), Vector3(0, 0.60, -0.025), wood)
	for y in [0.02, 0.36]:
		_box(w, "Bow__MetalBand", Vector3(0.082, 0.045, 0.092), Vector3(0, y, 0), NationPartsB.HY_IRON_L)
	for s in [1.0, -1.0]:
		_box(w, "Bow__Prod", Vector3(0.24, 0.058, 0.054), Vector3(0.115 * s, -0.100, 0), Color(0.44, 0.36, 0.25), Vector3(0, 0, 8 * s))
		_box(w, "Bow__Prod", Vector3(0.20, 0.046, 0.046), Vector3(0.310 * s, -0.045, 0), Color(0.44, 0.36, 0.25), Vector3(0, 0, 28 * s))
		_box(w, "Bow__String", Vector3(0.42, 0.014, 0.014), Vector3(0.200 * s, 0.050, 0.030), Color(0.70, 0.68, 0.60), Vector3(0, 0, -14 * s))
	_box(w, "Bow__MetalStirrup", Vector3(0.15, 0.030, 0.034), Vector3(0, -0.215, 0), NationPartsB.HY_IRON_L)
	for s in [1.0, -1.0]:
		_box(w, "Bow__MetalStirrup", Vector3(0.026, 0.10, 0.030), Vector3(0.062 * s, -0.165, 0), NationPartsB.HY_IRON_L)
	_cyl(w, "Bow__Bolt", 0.011, 0.011, 0.32, Vector3(0, 0.0, 0.058), WOOD)
	_cyl(w, "Bow__MetalHead", 0.0, 0.028, 0.07, Vector3(0, -0.19, 0.058), BLADE, Vector3(180, 0, 0))
