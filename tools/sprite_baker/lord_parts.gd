class_name LordParts
extends NationRigs
## 五國國王與有名字的領主（2026-12-24，名單在 scripts/battle/lord_defs.gd；孤鴻在 hero_parts.gd）。格式同 nation_parts_a.gd：一個函式 = 一件裝備。
## 「檔案:零件」（例如 "a_:lance_painted"）是直接借那一國的零件。
## 五位國王照 Leo 2026-12-24 的設定（個性、年紀、武器）與概念圖的方向重做；概念圖只當參考，徽章用自己的。
## 其他領主是依各國風格自訂的暫定設計，沒有參考特定人物。每人靠三樣東西跟士兵、跟彼此分開：
##   1. 士兵沒有的及膝長披風（或整張獸皮），用領主自己的顏色  2. 自己的頭（冠、露臉的髮型、特別的盔飾）  3. 國王另外有專屬的馬
## 披風下半截有自己的關節，走、跑、騎馬會往後揚（HeroParts._cape_swing）。

const SETS := {
	# A 瓦爾德馬克王國
	"l_a_king": ["armor_a_king", "head_a_king", "shield_a_king", "weapon_a_king", "a_:lance_painted"],
	"l_a_grant": ["armor_a_grant", "helm_a_grant", "shield_a_grant", "a_:weapon_sword", "lance_a_grant"],
	"l_a_marshal": ["armor_a_marshal", "head_a_marshal", "weapon_a_marshal"],
	"l_a_hesser": ["armor_a_hesser", "head_a_hesser", "shield_a_hesser", "weapon_a_hesser", "a_:lance_plain"],
	"l_a_reynard": ["armor_a_reynard", "helm_a_reynard", "shield_a_reynard", "a_:weapon_sword", "a_:lance_blue"],
	"l_a_edwin": ["armor_a_edwin", "helm_a_edwin", "shield_a_river", "a_:weapon_sword", "a_:lance_plain"],
	"l_a_corwin": ["armor_a_corwin", "helm_a_corwin", "shield_a_corwin", "weapon_a_corwin"],
	# B 承胤帝國
	"l_b_emperor": ["armor_b_emperor", "helm_b_emperor", "shield_b_emperor", "weapon_b_emperor", "b_:lance_shuo"],
	"l_b_heshuo": ["armor_b_heshuo", "helm_b_heshuo", "b_:shield_oval_black", "b_:weapon_hengdao_cav", "b_:lance_shuo"],
	"l_b_shenyue": ["armor_b_shenyue", "helm_b_shenyue", "b_:shield_hongyi_cav", "weapon_b_shenyue"],
	"l_b_cao": ["armor_b_cao", "head_b_cao", "shield_b_cao", "weapon_b_emperor"],
	"l_b_shi": ["armor_b_shi", "head_b_shi", "shield_b_shi", "weapon_b_shi"],
	"l_b_wei": ["armor_b_wei", "head_b_wei", "weapon_b_wei"],
	# C 伊斯卡爾王國
	"l_c_king": ["armor_c_king", "head_c_king", "c_:quiver_hide", "weapon_c_king"],
	"l_c_haakon": ["armor_c_haakon", "helm_c_haakon", "c_:shield_cav_peak", "c_:weapon_silver_sword", "c_:lance_fur"],
	"l_c_herold": ["armor_c_herold", "head_c_herold", "shield_c_herold", "weapon_c_herold"],
	"l_c_elin": ["body_female", "armor_c_elin", "head_c_elin", "c_:quiver_white", "c_:weapon_silver_sword"],
	"l_c_signe": ["body_female", "armor_c_signe", "head_c_signe", "c_:shield_snowflake", "c_:weapon_silver_sword"],
	"l_c_rodmar": ["armor_c_rodmar", "helm_c_rodmar", "shield_c_rodmar", "c_:weapon_silver_sword", "c_:lance_ice"],
	"l_c_ulfar": ["armor_c_ulfar", "head_c_ulfar", "weapon_c_ulfar"],
	# D 斯卡德海姆王國
	"l_d_chief": ["armor_d_chief", "head_d_chief", "throwing_d_chief", "weapon_d_chief"],
	"l_d_ragn": ["armor_d_ragn", "helm_d_ragn", "d_:shield_spiral", "d_:weapon_viking_sword"],
	"l_d_branka": ["body_female", "armor_d_branka", "head_d_branka", "d_:shield_wolf", "d_:weapon_bearded_axe"],
	"l_d_harvar": ["armor_d_harvar", "head_d_harvar", "shield_d_harvar", "d_:quiver_red", "d_:weapon_viking_sword"],
	"l_d_gorm": ["armor_d_gorm", "head_d_gorm", "d_:shield_iron_round", "d_:weapon_bearded_axe"],
	"l_d_sigrid": ["body_female", "armor_d_sigrid", "head_d_sigrid", "shield_d_sigrid", "d_:weapon_viking_sword"],
	"l_d_torkel": ["armor_d_torkel", "helm_d_torkel", "shield_d_torkel", "d_:javelins_back", "d_:weapon_bearded_axe"],
	# E 艾森哈特王國
	"l_e_king": ["armor_e_king", "head_e_king", "xbow_back", "shield_e_king", "e_:weapon_master_sword"],
	"l_e_matilda": ["body_female", "armor_e_matilda", "head_e_matilda", "shield_e_matilda", "e_:weapon_steel_sword", "e_:lance_banded"],
	"l_e_konrad": ["armor_e_konrad", "helm_e_konrad", "e_:shield_tower", "e_:weapon_broadsword"],
	# 留給之後的貴族女性（Leo 2026-12-25：A、B 國一般沒有女性領主，改成男性）：不在領主名單、沒有烘圖
	"l_a_isabel": ["body_female", "armor_a_isabel", "head_a_isabel", "shield_a_river", "a_:weapon_sword", "a_:lance_plain"],
	"l_b_shenlan": ["body_female", "armor_b_shenlan", "head_b_shenlan", "b_:shield_hongyi_cav", "b_:weapon_dao_hongyi_cav", "b_:lance_hongyi", "b_:bow_hongyi"],
}
const KEEP_PARTS := {"l_b_shenyue": ["MaceTS_", "MaceHS_"], "l_b_shenlan": ["Bow_"], "l_c_king": ["Bow_"], "l_c_elin": ["Bow_"], "l_d_harvar": ["Bow_"], "l_d_torkel": ["Jav_"]}

const FACE := Color(0.72, 0.52, 0.39)        # 沒戴盔的臉整片受光，用一般膚色會發白
const FACE_F := Color(0.76, 0.57, 0.45)
const OLD_GOLD := Color(0.62, 0.45, 0.17)
const WHITE_FUR := Color(0.66, 0.65, 0.60)
const WHITE_FUR_D := Color(0.50, 0.49, 0.46)
const HAIR_WHITE := Color(0.60, 0.59, 0.56)
const HAIR_GREY := Color(0.36, 0.35, 0.34)
const HAIR_BROWN := Color(0.24, 0.14, 0.08)
const HAIR_BLACK := Color(0.075, 0.06, 0.06)
const HAIR_BLOND := Color(0.55, 0.40, 0.19)
const HAIR_RED := Color(0.46, 0.17, 0.07)

# 領主自己的顏色
const CRIMSON := Color(0.42, 0.06, 0.09)      # 葛蘭特
const MUSTARD := Color(0.58, 0.40, 0.09)      # 海瑟
const FOX := Color(0.52, 0.23, 0.07)          # 雷納德
const RIVER := Color(0.07, 0.28, 0.30)         # 河灣鎮的河青
const COPPER := Color(0.42, 0.22, 0.12)        # 石崇山的赤銅
const EMBER := Color(0.55, 0.22, 0.06)
const SEA := Color(0.13, 0.20, 0.27)           # 哈爾瓦的油布藍
const RUST := Color(0.38, 0.13, 0.08)
const MARSHAL_BLUE := Color(0.12, 0.17, 0.30)  # 大元帥罩袍的深藍
const MARSHAL_RED := Color(0.30, 0.07, 0.08)   # 大元帥罩袍的深紅
const RAVEN := Color(0.085, 0.09, 0.12)       # 柯文、拉格恩
const IMPERIAL := Color(0.30, 0.045, 0.055)   # 皇帝的暗紅
const LEOPARD := Color(0.56, 0.39, 0.17)      # 賀朔
const MOON := Color(0.50, 0.53, 0.58)         # 沈嵐的月白
const EARTH := Color(0.33, 0.25, 0.16)         # 韓書的土褐
const PLUM := Color(0.25, 0.09, 0.24)         # 曹令則
const JADE := Color(0.07, 0.33, 0.31)         # 皇帝與曹令則的劍穗


# ---------------------------------------------------------------------------
# 共用
# ---------------------------------------------------------------------------
## 及膝長披風：肩到腰掛在上身、腰以下一段會擺。w = 寬度倍率，low = 下半截長度，lining = 披肩（肩上一圈）顏色，透明 = 不要
static func _long_cape(root: Node3D, c: Color, edge: Color, w := 1.0, low := 0.47, collar := Color(0, 0, 0, 0), n := "Cape") -> void:
	var spine := _j(root, "Spine")
	var back := Vector2(1.75, TAU - 1.75)
	if collar.a > 0.0:
		_loft(_j(root, "Neck"), "Scarf", [[0.07, 0.115, 0.11], [0.02, 0.17, 0.14], [-0.04, 0.215, 0.155]], collar)
	_loft(spine, n, [[0.49, 0.24 * w, 0.16], [0.36, 0.30 * w, 0.22, -0.01], [0.16, 0.31 * w, 0.26, -0.03], [-0.02, 0.32 * w, 0.275, -0.05]], c, back, 18)
	var j := ProceduralRigs._joint(spine, "CapeLow", Vector3(0, 0.0, -0.30))
	j.rotation_degrees.x = HeroParts.CAPE_REST[0]
	_loft(j, n, [[0.0, 0.325 * w, 0.28, 0.20], [-low * 0.5, 0.35 * w, 0.29, 0.19], [-low, 0.375 * w, 0.30, 0.18]], c, back, 18)
	_loft(j, "CapeEdge", [[-low + 0.05, 0.379 * w, 0.306, 0.18], [-low - 0.035, 0.385 * w, 0.311, 0.18]], edge, back, 18)
	HeroParts._cape_swing(root, j)


## 披風背面的圖樣掛在腰以下那段關節上
static func _cape_low(root: Node3D) -> Node3D:
	return _j(root, "CapeLow")


## 腰前側垂下的陣營色布帶、兩袖一圈：背後有長披風，放前面才看得到
static func _marks(root: Node3D, z := 0.205) -> void:
	_box(_j(root, "Hips"), "TeamSash", Vector3(0.075, 0.28, 0.025), Vector3(0.15, -0.09, z), TEAM, Vector3(-9, 24, 3))
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "TeamBand", [[-0.225, 0.104, 0.110], [-0.275, 0.100, 0.106]], TEAM)


## 全身板甲（A、E、C 的貴族）。o：c 鐵、cd 暗鐵、trim 鑲邊、cloth 裙布、hem 裙邊、skirt 裙長、w 四肢粗細、pad 肩甲倍率
static func _plate(root: Node3D, o: Dictionary) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var c: Color = o["c"]
	var cd: Color = o["cd"]
	var trim: Color = o["trim"]
	var w: float = o.get("w", 1.06)
	var low: float = o.get("skirt", -0.34)
	_limbs(root, {"arm": cd, "arm_n": "MetalUpper", "fore": c, "fore_n": "MetalBracer", "glove": cd, "thigh": cd, "shin": c, "shin_n": "MetalGreave", "boot": cd, "w": w})
	_loft(spine, "MetalCuirass", [[0.50, 0.13, 0.12], [0.43, 0.215, 0.155], [0.27, 0.225, 0.198], [0.10, 0.182, 0.158], [-0.02, 0.195, 0.168]], c)
	_loft(spine, "MetalGilt", [[0.45, 0.212, 0.157], [0.41, 0.224, 0.170]], trim)
	_loft(hips, "Skirt", [[0.02, 0.19, 0.165], [low * 0.5, 0.240, 0.210], [low, 0.283, 0.250]], o["cloth"])
	_loft(hips, "SkirtHem", [[low + 0.03, 0.284, 0.251], [low - 0.03, 0.293, 0.260]], o["hem"])
	_lames(hips, "MetalFauld", [0.10, 0.198, 0.172], [-0.10, 0.245, 0.215], 2, c, cd)
	_loft(hips, "Belt", [[0.12, 0.206, 0.178], [0.05, 0.211, 0.183]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.09, 0.08, 0.03), Vector3(0, 0.085, 0.190), trim)
	var pad: float = o.get("pad", 1.0)
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalPauldron", Vector3(0.28, 0.22, 0.30) * pad, Vector3(0.02 * side, 0.04, 0), c)
		_loft(sh, "MetalTrim", [[0.0, 0.136 * pad, 0.144 * pad], [-0.045, 0.139 * pad, 0.147 * pad]], trim)
		_loft(sh, "MetalLame", [[-0.04, 0.120 * pad, 0.125 * pad], [-0.15, 0.108, 0.113]], cd)
		_ball(_j(root, "Elbow" + s), "MetalElbow", Vector3(0.18, 0.145, 0.18), Vector3(0, 0.02, 0), c)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.205, 0.165, 0.205), Vector3(0, 0.01, 0.03), trim if o.get("knee", false) else c)


## 札甲戰袍（B 國）。o：c／cd 甲片、trim 鑲邊、robe 戰袍、edge 腿裙內緣、w、long = 腿裙下半（步行的用），mirror = 兩面圓護
static func _lamellar(root: Node3D, o: Dictionary) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var c: Color = o["c"]
	var cd: Color = o["cd"]
	var trim: Color = o["trim"]
	var robe: Color = o["robe"]
	_limbs(root, {"arm": robe.darkened(0.3), "fore": c, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": robe.darkened(0.35), "shin": cd, "shin_n": "MetalGreave", "boot": B_BLACK, "w": o.get("w", 1.06)})
	_lames(spine, "MetalScale", [0.47, 0.19, 0.14], [0.02, 0.215, 0.175], 6, c, cd)
	if o.get("mirror", false):
		for s in [1.0, -1.0]:
			_cyl(spine, "MetalMirrorRim", 0.104, 0.112, 0.03, Vector3(0.105 * s, 0.30, 0.174), trim, Vector3(84, 0, 0))
			_cyl(spine, "MetalMirror", 0.072, 0.080, 0.03, Vector3(0.105 * s, 0.305, 0.192), o.get("glass", STEEL), Vector3(84, 0, 0))
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.05, 0.18, 0.03), Vector3(0.115 * s, 0.445, 0.128), robe, Vector3(-34, 0, 0))
	_loft(hips, "Belt", [[0.13, 0.224, 0.186], [0.03, 0.232, 0.194]], o.get("belt", robe))
	_cyl(hips, "MetalBuckle", 0.064, 0.070, 0.035, Vector3(0, 0.085, 0.206), trim, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.188, 0.163], [-0.33, 0.272, 0.237]], robe)
	for arc in [Vector2(0.42, PI - 0.36), Vector2(PI + 0.36, TAU - 0.42)]:
		_lames(hips, "MetalTasset", [0.03, 0.218, 0.186], [-0.16, 0.260, 0.227], 2, c, cd, arc)
	for s in ["L", "R"]:
		var leg := _j(root, "Leg" + s)
		_lames(leg, "MetalTasset", [-0.04, 0.124, 0.144], [-0.38, 0.134, 0.162], 4, c, cd)
		_loft(leg, "MetalTassetHem", [[-0.37, 0.146, 0.174], [-0.42, 0.149, 0.177]], trim)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.17, 0.15, 0.10), Vector3(0, 0.0, 0.075), c)
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalCap", Vector3(0.28, 0.20, 0.30), Vector3(0, 0.05, 0), o.get("cap", c))
		_lames(sh, "MetalSleeve", [0.02, 0.128, 0.138], [-0.18, 0.142, 0.152], 3, c, cd)
		_loft(sh, "MetalSleeveHem", [[-0.175, 0.150, 0.160], [-0.215, 0.153, 0.163]], trim)


## 鎖甲或鱗甲、長衣、皮腰帶（C、D 國）。o：body／body2 甲片（同色 = 鎖甲）、tunic、hem、low 長衣下緣、shin、w、arm
static func _northern(root: Node3D, o: Dictionary) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var w: float = o.get("w", 1.1)
	var c: Color = o["body"]
	var low: float = o.get("low", -0.40)
	_limbs(root, {"arm": o.get("arm", MAIL), "arm_n": o.get("arm_n", "MailUpper"), "fore": o.get("fore", LEATHER_D), "fore_n": o.get("fore_n", "Bracer"), "glove": o.get("glove", LEATHER_D), "thigh": o.get("thigh", LEATHER_D), "shin": o.get("shin", LEATHER), "shin_n": o.get("shin_n", "Shin"), "boot": LEATHER_D, "w": w})
	var k: float = o.get("wide", 1.0)
	if o.has("body2"):
		_lames(spine, "MetalScale", [0.46, 0.205 * k, 0.155 * k], [0.0, 0.225 * k, 0.186 * k], 6, c, o["body2"])
		_lames(hips, "MetalSkirt", [0.05, 0.222 * k, 0.190 * k], [-0.26, 0.285 * k, 0.255 * k], 4, o["body2"], c)
	else:
		_loft(spine, "Mail", [[0.48, 0.13, 0.12], [0.41, 0.215 * k, 0.155 * k], [0.22, 0.225 * k, 0.182 * k], [0.0, 0.205 * k, 0.174 * k]], c)
		_loft(hips, "Mail", [[0.03, 0.212 * k, 0.182 * k], [-0.26, 0.268 * k, 0.238 * k]], c)
	_loft(hips, "Tunic", [[0.0, 0.18, 0.155], [low, 0.285 * k, 0.255 * k]], o["tunic"])
	_loft(hips, "TunicHem", [[low + 0.045, 0.284 * k, 0.254 * k], [low - 0.03, 0.297 * k, 0.267 * k]], o["hem"])
	_loft(hips, "Belt", [[0.13, 0.228 * k, 0.196 * k], [0.03, 0.235 * k, 0.203 * k]], LEATHER_D)
	_ball(hips, "MetalBuckle", Vector3(0.11, 0.11, 0.05), Vector3(0, 0.08, 0.204 * k), o.get("trim", D_OCHRE))


## 肩上一圈毛領
static func _collar(root: Node3D, c1: Color, c2: Color, r := Vector2(0.25, 0.19), size := 0.17, y := 0.455) -> void:
	NationPartsD._mantle(_j(root, "Spine"), r, y, size, c1, c2)


## 及膝的整張獸皮：代替布披風，下緣高低不齊
static func _long_pelt(root: Node3D, c: Color, cd: Color, w := 1.0, low := 0.42) -> void:
	_long_cape(root, c, cd, w, low, Color(0, 0, 0, 0), "Pelt")
	var j := _cape_low(root)
	for k in 9:
		var a := lerpf(1.95, TAU - 1.95, k / 8.0)
		_ball(j, "Pelt", Vector3(0.14, 0.23, 0.12), Vector3(sin(a) * 0.365 * w, -low - 0.05 * (k % 2), cos(a) * 0.29 + 0.18), cd if k % 2 == 0 else c)


## 男性的臉。beard：0 沒有、1 短、2 長到胸口；brow 眉毛
static func _face_m(root: Node3D, hair: Color, beard := 0, skin := FACE) -> Node3D:
	var head := _j(root, "Head")
	_cyl(_j(root, "Neck"), "FaceNeck", 0.070, 0.080, 0.12, Vector3(0, 0.05, 0), skin)
	_ball(head, "Face", Vector3(0.245, 0.29, 0.25), Vector3(0, 0.13, 0.01), skin)
	_box(head, "FaceJaw", Vector3(0.155, 0.09, 0.11), Vector3(0, 0.045, 0.055), skin)
	_box(head, "FaceNose", Vector3(0.036, 0.065, 0.035), Vector3(0, 0.110, 0.140), skin.darkened(0.12))
	for s in [1.0, -1.0]:
		_box(head, "Eye", Vector3(0.036, 0.032, 0.03), Vector3(0.056 * s, 0.142, 0.122), DARK)
		_box(head, "Hair", Vector3(0.066, 0.022, 0.03), Vector3(0.057 * s, 0.180, 0.124), hair, Vector3(0, 0, 4 * s))
	if beard > 0:
		_ball(head, "Beard", Vector3(0.21, 0.13, 0.14), Vector3(0, 0.015, 0.075), hair)
		_box(head, "Beard", Vector3(0.115, 0.030, 0.03), Vector3(0, 0.078, 0.128), hair)
	if beard > 1:
		_ball(head, "Beard", Vector3(0.20, 0.22, 0.13), Vector3(0, -0.06, 0.10), hair)
		_ball(head, "Beard", Vector3(0.12, 0.17, 0.09), Vector3(0, -0.17, 0.125), hair)
	return head


## 女性的臉，沒有頭髮
static func _face_w(root: Node3D, hair: Color) -> Node3D:
	var head := _j(root, "Head")
	_cyl(_j(root, "Neck"), "FaceNeck", 0.055, 0.065, 0.12, Vector3(0, 0.05, 0), FACE_F)
	_ball(head, "Face", Vector3(0.225, 0.26, 0.235), Vector3(0, 0.145, 0.01), FACE_F)
	_ball(head, "FaceChin", Vector3(0.12, 0.12, 0.12), Vector3(0, 0.055, 0.055), FACE_F)
	for s in [1.0, -1.0]:
		_box(head, "Eye", Vector3(0.036, 0.042, 0.03), Vector3(0.052 * s, 0.135, 0.115), DARK)
		_box(head, "Hair", Vector3(0.10, 0.045, 0.03), Vector3(0.050 * s, 0.232, 0.098), hair, Vector3(-28, 0, -24 * s))
	return head


## 頭髮：頭頂＋後腦，low = 後面垂到多低（0.03 = 短髮，-0.12 = 披到肩）
static func _hair(head: Node3D, c: Color, low := 0.03, open := 1.05) -> void:
	_loft(head, "Hair", [[0.318, 0.001, 0.001, -0.01], [0.290, 0.098, 0.102, -0.01], [0.225, 0.134, 0.133, -0.012]], c)
	if low < -0.06:                  # 長髮：下緣一圈髮束，才不會像一頂硬帽子
		for k in 7:
			var a := lerpf(1.35, TAU - 1.35, k / 6.0)
			_ball(head, "Hair", Vector3(0.105, 0.19, 0.10), Vector3(sin(a) * 0.145, low + 0.04 - 0.03 * (k % 2), cos(a) * 0.130 - 0.04), c if k % 2 == 0 else c.darkened(0.16))
	_loft(head, "Hair", [[0.235, 0.134, 0.135, -0.012], [0.12, 0.137, 0.139, -0.022], [low, 0.125 + maxf(0.0, -low) * 0.35, 0.125, -0.035]], c, Vector2(open, TAU - open))


## 髮辮：從 at 往下一節節，step = 每節的位移
static func _braid(p: Node3D, c: Color, at: Vector3, step: Vector3, count: int, size: float, tie: Color) -> void:
	for k in count:
		_ball(p, "Hair", Vector3(size, size * 1.15, size) * (1.0 - 0.05 * k), at + step * k, c)
	_ball(p, "MetalTie", Vector3(size, size * 0.6, size) * 0.9, at + step * (count - 0.4), tie)


## 冠：一圈帶子加 count 根尖。h = 尖的高度，前面那根高 front 倍
static func _crown(head: Node3D, y: float, r: Vector2, c: Color, count: int, h: float, front := 1.0, band := 0.05, wide := 0.045) -> void:
	_loft(head, "MetalCrown", [[y + band, r.x + 0.006, r.y + 0.006], [y, r.x, r.y]], c)
	for k in count:
		var a := TAU * k / count
		var hh := h * (front if k == 0 else 1.0)
		var m := ProceduralRigs._joint(head, "CrownMount", Vector3(sin(a) * (r.x + 0.004), y + band * 0.7, cos(a) * (r.y + 0.004)))
		m.rotation_degrees = Vector3(0, rad_to_deg(a), 0)
		m.rotate_object_local(Vector3.RIGHT, deg_to_rad(9.0))
		_slab(m, "MetalCrownTip", [[-wide, 0.0], [wide, 0.0], [wide * 0.55, hh * 0.55], [0.0, hh], [-wide * 0.55, hh * 0.55]], c, "blade", 0.0, 0.012)


## 騎士盾的盾面：rim 邊、face 底，回傳掛圖樣的關節
static func _heater(root: Node3D, rim: Color, face: Color, s := 1.0) -> Node3D:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.27, 0.32], [0.27, 0.32], [0.28, 0.06], [0.19, -0.24], [0.0, -0.48], [-0.19, -0.24], [-0.28, 0.06]].map(func(q): return [q[0] * s, q[1] * s])
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, rim, "shield", 0.03, 0.035)
	_slab(mt, "Face", _scaled(o, 0.86), face, "shield", 0.045, 0.035)
	_box(mt, "TeamChief", Vector3(0.025, 0.47 * s, 0.10), Vector3(0.084, 0, 0.245 * s), TEAM)
	return mt


# ---------------------------------------------------------------------------
# A 瓦爾德馬克王國
# ---------------------------------------------------------------------------
## 國王奧德里克（好戰、人高馬大）：五國最寬的層疊肩甲、灰白毛領、王室藍長披風、藍白戰裙
static func armor_a_king(root: Node3D) -> void:
	_plate(root, {"c": A_PLATE, "cd": A_PLATE_D, "trim": GOLD, "cloth": A_BLUE, "hem": GOLD, "skirt": -0.38, "w": 1.20, "pad": 1.22, "knee": true})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	# 白色直幅從胸口到裙襬，胸前一枚金框藍心的菱形（自訂的王室徽記；遠看不能像十字）
	_loft(spine, "Tabard", [[0.38, 0.226, 0.182], [0.26, 0.232, 0.206], [0.08, 0.196, 0.172], [0.0, 0.204, 0.178]], A_IVORY.darkened(0.16), Vector2(-0.52, 0.52), 8)
	_loft(hips, "Tabard", [[-0.08, 0.236, 0.206], [-0.40, 0.300, 0.268]], A_IVORY.darkened(0.16), Vector2(-0.40, 0.40), 8)
	_slab(spine, "MetalLozenge", [[0.0, 0.36], [0.085, 0.24], [0.0, 0.12], [-0.085, 0.24]], GOLD, "blade", 0.214, 0.014)
	_slab(spine, "Lozenge", [[0.0, 0.295], [0.040, 0.24], [0.0, 0.185], [-0.040, 0.24]], A_BLUE, "blade", 0.230, 0.010)
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalPauldronTop", Vector3(0.30, 0.17, 0.32), Vector3(0.045 * side, 0.115, 0), A_PLATE, Vector3(0, 0, -14 * side))
		_loft(sh, "MetalTrim", [[0.115, 0.158, 0.168], [0.075, 0.170, 0.180]], GOLD)
	_long_cape(root, A_BLUE, GOLD, 1.18, 0.55)
	_collar(root, WHITE_FUR, WHITE_FUR_D, Vector2(0.255, 0.19), 0.175, 0.475)
	_cyl(spine, "MetalClasp", 0.050, 0.055, 0.03, Vector3(0.15, 0.40, 0.205), GOLD, Vector3(76, 20, 0))
	_marks(root)


## 深棕短髮、修過的短鬍，一頂高金冠
static func head_a_king(root: Node3D) -> void:
	var head := _face_m(root, HAIR_BROWN, 1)
	_hair(head, HAIR_BROWN, -0.03, 0.98)
	_crown(head, 0.225, Vector2(0.150, 0.152), GOLD, 8, 0.175, 1.35, 0.07, 0.052)
	_ball(head, "CrownGem", Vector3(0.050, 0.050, 0.03), Vector3(0, 0.262, 0.164), A_BLUE.lightened(0.1))


## 藍白四分的大盾、中間一枚金框藍心的菱形
static func shield_a_king(root: Node3D) -> void:
	var mt := _heater(root, GOLD, A_BLUE, 1.08)
	for q in [[0.110, 0.075], [-0.105, -0.115]]:
		_box(mt, "Quarter", Vector3(0.020, 0.205, 0.185), Vector3(0.082, q[0], q[1]), A_IVORY.darkened(0.10))
	_slab(mt, "MetalBadge", [[0.0, 0.155], [0.125, -0.02], [0.0, -0.195], [-0.125, -0.02]], GOLD, "shield", 0.096, 0.014)
	_slab(mt, "BadgeIn", [[0.0, 0.070], [0.065, -0.02], [0.0, -0.110], [-0.065, -0.02]], A_BLUE, "shield", 0.112, 0.010)


## 王者之劍：比騎士劍寬長、金柄
static func weapon_a_king(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.021, 0.021, 0.18, Vector3(0, -0.02, 0), A_BLUE)
	_box(w, "MetalGuard", Vector3(0.29, 0.042, 0.05), Vector3(0, 0.08, 0), GOLD)
	_ball(w, "MetalPommel", Vector3(0.09, 0.09, 0.055), Vector3(0, -0.13, 0), GOLD)
	_slab(w, "MetalBlade", [[-0.050, 0.09], [0.050, 0.09], [0.038, 0.86], [0.0, 0.99], [-0.038, 0.86]], BLADE, "blade", 0.0, 0.013)
	_box(w, "MetalFuller", Vector3(0.022, 0.50, 0.032), Vector3(0, 0.38, 0), GOLD)


## 葛蘭特伯爵（機動部隊）：板甲、緋紅白對半罩衣、緋紅長披風
static func armor_a_grant(root: Node3D) -> void:
	_plate(root, {"c": A_PLATE, "cd": A_PLATE_D, "trim": A_IVORY.darkened(0.15), "cloth": CRIMSON, "hem": A_IVORY.darkened(0.15), "w": 1.08, "pad": 1.05})
	var spine := _j(root, "Spine")
	for q in [[CRIMSON, Vector2(0.0, 1.9)], [A_IVORY.darkened(0.12), Vector2(-1.9, 0.0)]]:
		_loft(spine, "Tabard", [[0.40, 0.205, 0.172], [0.26, 0.232, 0.206], [0.08, 0.192, 0.170], [0.0, 0.200, 0.176]], q[0], q[1], 8)
	_long_cape(root, CRIMSON, A_IVORY.darkened(0.15), 1.02, 0.45, CRIMSON)
	_marks(root)


## 平頂大盔，盔頂一面藍白扇形冠
static func helm_a_grant(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalSkull", [[0.355, 0.01, 0.01], [0.350, 0.115, 0.122], [0.22, 0.156, 0.164], [0.02, 0.152, 0.160], [-0.08, 0.132, 0.140]], A_PLATE)
	_loft(head, "MetalGorget", [[-0.04, 0.150, 0.150], [-0.10, 0.195, 0.165]], A_PLATE_D)
	_box(head, "Slit", Vector3(0.21, 0.034, 0.05), Vector3(0, 0.185, 0.146), DARK)
	_box(head, "MetalRidge", Vector3(0.040, 0.20, 0.03), Vector3(0, 0.060, 0.156), GOLD)
	_loft(head, "MetalBrow", [[0.255, 0.156, 0.164], [0.215, 0.163, 0.171]], GOLD)
	for s in [1.0, -1.0]:
		for y in [0.09, 0.045]:
			_box(head, "Breath", Vector3(0.05, 0.016, 0.03), Vector3(0.07 * s, y, 0.146), DARK)
	# 扇形冠：立在盔頂、左右展開，由七片藍白相間的木片組成
	for k in 7:
		var a := deg_to_rad(-72.0 + 24.0 * k)
		var m := ProceduralRigs._joint(head, "FanMount", Vector3(0, 0.325, -0.01))
		m.rotation.z = -a
		_slab(m, "FanCrest", [[-0.022, 0.04], [0.022, 0.04], [0.072, 0.30], [0.0, 0.35], [-0.072, 0.30]], CRIMSON if k % 2 == 0 else A_IVORY.darkened(0.08), "blade", 0.0, 0.022)
	_ball(head, "MetalBoss", Vector3(0.12, 0.10, 0.10), Vector3(0, 0.355, 0.0), GOLD)
	_box(head, "TeamTail", Vector3(0.10, 0.26, 0.03), Vector3(0, 0.20, -0.185), TEAM, Vector3(10, 0, 0))


static func shield_a_grant(root: Node3D) -> void:
	var mt := _heater(root, A_PLATE, CRIMSON)
	_slab(mt, "FaceHalf", [[0.0, 0.18], [-0.235, 0.18], [-0.235, 0.05], [-0.16, -0.20], [0.0, -0.40]], A_IVORY.darkened(0.05), "shield", 0.080, 0.006)


static func lance_a_grant(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	for k in 8:
		_cyl(w, "Lance__Haft", 0.028, 0.030, 0.265, Vector3(0, -0.37 + 0.2625 * k, 0), CRIMSON if k % 2 == 0 else A_IVORY)
	_cyl(w, "Lance__MetalVamplate", 0.035, 0.110, 0.12, Vector3(0, 0.16, 0), A_PLATE)
	_cyl(w, "Lance__MetalHead", 0.0, 0.042, 0.28, Vector3(0, 1.74, 0), BLADE)


## 大元帥（五十多歲、王國最高統帥）：鐵灰重板甲、深藍深紅對半的罩袍配白色人字紋，炭灰長披風、灰棕毛領，腰掛佩劍
static func armor_a_marshal(root: Node3D) -> void:
	var iron := A_PLATE.darkened(0.14)
	var char_c := Color(0.13, 0.13, 0.145)
	_plate(root, {"c": iron, "cd": A_PLATE_D.darkened(0.12), "trim": OLD_GOLD.darkened(0.25), "cloth": MARSHAL_BLUE, "hem": OLD_GOLD.darkened(0.35), "skirt": -0.36, "w": 1.14, "pad": 1.12})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	for q in [[MARSHAL_BLUE, Vector2(0.0, 1.25)], [MARSHAL_RED, Vector2(-1.25, 0.0)]]:
		_loft(spine, "Tabard", [[0.38, 0.226, 0.180], [0.26, 0.232, 0.206], [0.08, 0.194, 0.171], [0.0, 0.202, 0.177]], q[0], q[1], 8)
	_loft(hips, "Tabard", [[-0.08, 0.236, 0.206], [-0.34, 0.288, 0.255]], MARSHAL_RED, Vector2(-1.0, 0.0), 8)
	for s in [1.0, -1.0]:
		for y in [0.26, 0.17]:
			_box(spine, "Chevron", Vector3(0.125, 0.034, 0.02), Vector3(0.048 * s, y, 0.208), A_IVORY.darkened(0.12), Vector3(-4, 10 * s, -34 * s))
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.02, 0.150, 0.160], [-0.17, 0.130, 0.138], 3, iron, A_PLATE_D.darkened(0.12))
	_long_cape(root, char_c, char_c.darkened(0.35), 1.10, 0.54)
	_collar(root, Color(0.40, 0.35, 0.29), Color(0.27, 0.23, 0.19), Vector2(0.245, 0.185), 0.130, 0.415)
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalClasp", 0.045, 0.050, 0.03, Vector3(0.140 * s, 0.405, 0.190), STEEL, Vector3(74, 16 * s, 0))
	_scabbard(root, LEATHER, STEEL_D)
	_marks(root)


## 左腰斜掛的佩刀佩劍：直鞘，c 鞘、m 金屬件
static func _scabbard(root: Node3D, c: Color, m: Color) -> void:
	var q := ProceduralRigs._joint(_j(root, "Hips"), "Scabbard", Vector3(0.265, 0.06, 0.04))
	q.rotation_degrees = Vector3(38, 0, 8)
	_box(q, "Sheath", Vector3(0.032, 0.66, 0.062), Vector3(0, -0.33, 0), c)
	_box(q, "MetalSheathTip", Vector3(0.038, 0.07, 0.068), Vector3(0, -0.65, 0), m)
	_box(q, "MetalSheathGuard", Vector3(0.050, 0.030, 0.13), Vector3(0, 0.02, 0), m)
	_cyl(q, "SheathGrip", 0.020, 0.020, 0.16, Vector3(0, 0.11, 0), LEATHER_D)
	_ball(q, "MetalSheathPommel", Vector3(0.055, 0.050, 0.055), Vector3(0, 0.205, 0), m)


## 短灰髮、整齊的灰鬍，不戴盔；脖子有鋼頸甲
static func head_a_marshal(root: Node3D) -> void:
	var grey := Color(0.44, 0.43, 0.42)
	var head := _face_m(root, grey, 1)
	_hair(head, grey, 0.06, 1.20)
	_ball(head, "Hair", Vector3(0.21, 0.11, 0.20), Vector3(0.015, 0.292, 0.018), grey.lightened(0.05))
	_loft(_j(root, "Neck"), "MetalGorget", [[0.055, 0.098, 0.098], [-0.03, 0.150, 0.130]], A_PLATE.darkened(0.14))


## 大元帥的雙手長劍：樸素的鋼護手、圓盤劍首，寬刃
static func weapon_a_marshal(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "GSword__Grip", 0.022, 0.023, 0.36, Vector3(0, -0.09, 0), LEATHER_D)
	_box(w, "GSword__MetalGuard", Vector3(0.38, 0.044, 0.05), Vector3(0, 0.11, 0), STEEL_D)
	for s in [1.0, -1.0]:
		_ball(w, "GSword__MetalGuard", Vector3(0.06, 0.06, 0.055), Vector3(0.19 * s, 0.11, 0), STEEL_D)
	_cyl(w, "GSword__MetalPommel", 0.052, 0.052, 0.045, Vector3(0, -0.30, 0), STEEL_D, Vector3(90, 0, 0))
	_slab(w, "GSword__MetalBlade", [[-0.056, 0.12], [0.056, 0.12], [0.044, 1.14], [0.0, 1.30], [-0.044, 1.14]], BLADE, "blade", 0.0, 0.014)
	_box(w, "GSword__MetalFuller", Vector3(0.020, 0.62, 0.034), Vector3(0, 0.46, 0), STEEL_D)


## 海瑟男爵：魁梧，芥黃與黑的方格罩衣、短披風
static func armor_a_hesser(root: Node3D) -> void:
	_plate(root, {"c": A_PLATE, "cd": A_PLATE_D, "trim": DARK.lightened(0.08), "cloth": MUSTARD, "hem": DARK.lightened(0.05), "skirt": -0.38, "w": 1.20, "pad": 1.14})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_loft(spine, "Tabard", [[0.42, 0.215, 0.170], [0.26, 0.250, 0.232], [0.08, 0.232, 0.225], [-0.02, 0.225, 0.205]], MUSTARD, Vector2(-1.5, 1.5), 12)
	# 方格：2 公分的格子縮小後會糊掉，用四塊大方格
	for q in [[-0.5, 0.0, 0.32], [0.0, 0.5, 0.18], [-0.5, 0.0, 0.04], [0.0, 0.5, 0.46]]:
		_loft(spine, "Tabard", [[minf(q[2] - 0.005, 0.40), 0.246, 0.232], [q[2] - 0.135, 0.250, 0.240]], DARK.lightened(0.07), Vector2(q[0], q[1]), 6)
	_loft(hips, "Belt", [[0.13, 0.246, 0.224], [0.04, 0.252, 0.230]], LEATHER)
	_box(hips, "MetalBuckle", Vector3(0.12, 0.10, 0.03), Vector3(0, 0.085, 0.236), GOLD)
	_long_cape(root, DARK.lightened(0.07), MUSTARD, 1.10, 0.30, MUSTARD)
	_marks(root, 0.25)


## 光頭、灰色八字大鬍、鎖甲頭巾推到頸後
static func head_a_hesser(root: Node3D) -> void:
	var head := _face_m(root, HAIR_GREY, 0)
	_ball(head, "Face", Vector3(0.255, 0.20, 0.26), Vector3(0, 0.215, -0.005), FACE)
	for s in [1.0, -1.0]:
		_ball(head, "Beard", Vector3(0.105, 0.065, 0.06), Vector3(0.048 * s, 0.070, 0.128), HAIR_GREY, Vector3(0, 0, -18 * s))
		_ball(head, "Beard", Vector3(0.050, 0.13, 0.05), Vector3(0.100 * s, 0.015, 0.105), HAIR_GREY)
	_loft(head, "Hair", [[0.19, 0.130, 0.134, -0.01], [0.06, 0.132, 0.134, -0.02]], HAIR_GREY, Vector2(1.5, TAU - 1.5))
	_loft(head, "Mail", [[0.03, 0.150, 0.150, -0.02], [-0.05, 0.205, 0.175], [-0.10, 0.235, 0.19]], MAIL)


static func shield_a_hesser(root: Node3D) -> void:
	var mt := _heater(root, A_PLATE_D, MUSTARD)
	for q in [[0.115, 0.10], [-0.115, -0.06]]:
		_box(mt, "Check", Vector3(0.022, 0.21, 0.155), Vector3(0.080, q[0], q[1]), DARK.lightened(0.06))
	_slab(mt, "MetalBoss", _oval(0.06, 0.06, 0.02), A_PLATE, "shield", 0.092, 0.04)


## 翼錘：六片大鐵翼
static func weapon_a_hesser(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "MaceHS__Haft", 0.022, 0.024, 0.80, Vector3(0, 0.27, 0), LEATHER_D)
	_ball(w, "MaceHS__MetalPommel", Vector3(0.07, 0.06, 0.07), Vector3(0, -0.14, 0), OLD_GOLD)
	_cyl(w, "MaceHS__MetalCore", 0.045, 0.045, 0.20, Vector3(0, 0.70, 0), STEEL_D)
	for k in 3:
		_box(w, "MaceHS__MetalFlange", Vector3(0.24, 0.17, 0.022), Vector3(0, 0.70, 0), STEEL, Vector3(0, 60.0 * k, 0))
	_cyl(w, "MaceHS__MetalTip", 0.0, 0.035, 0.09, Vector3(0, 0.84, 0), OLD_GOLD)


## 雷納德男爵（北境）：鎖甲胸甲、狐狸紅長披風、狐毛領
static func armor_a_reynard(root: Node3D) -> void:
	NationPartsA.armor_mail_breastplate(root)
	_recolor(root, ["Skirt_"], FOX)
	_long_cape(root, FOX, WHITE_FUR_D, 1.02, 0.42)
	_collar(root, FOX.lightened(0.12), FOX.darkened(0.25), Vector2(0.23, 0.175), 0.155)
	# 胸前交疊的狐尾，尾尖白
	for k in 4:
		_ball(_j(root, "Spine"), "Pelt", Vector3(0.12, 0.13, 0.09) * (1.0 - 0.07 * k), Vector3(0.10 - 0.05 * k, 0.37 - 0.085 * k, 0.185), FOX.lightened(0.12) if k < 3 else WHITE_FUR)
	_marks(root)


## 尖頂露臉盔、盔後拖一條狐尾
static func helm_a_reynard(root: Node3D) -> void:
	var head := _face_m(root, HAIR_RED, 1)
	_loft(head, "MetalSkull", [[0.47, 0.01, 0.01, -0.03], [0.38, 0.075, 0.085, -0.02], [0.27, 0.142, 0.150], [0.215, 0.152, 0.158]], A_PLATE)
	_loft(head, "MetalSides", [[0.225, 0.152, 0.158], [0.04, 0.155, 0.160], [-0.05, 0.135, 0.14]], A_PLATE_D, Vector2(0.72, TAU - 0.72))
	_loft(head, "MetalBand", [[0.262, 0.150, 0.157], [0.212, 0.160, 0.166]], GOLD)
	for k in 6:
		_ball(head, "Pelt", Vector3(0.11, 0.13, 0.12) * (1.0 + 0.10 * sin(k * 0.6)), Vector3(0, 0.44 - 0.012 * k - 0.016 * k * k, -0.07 - 0.052 * k), FOX.lightened(0.10) if k < 5 else WHITE_FUR)


static func shield_a_reynard(root: Node3D) -> void:
	var mt := _heater(root, GOLD, A_IVORY.darkened(0.08))
	for s in [1.0, -1.0]:
		_box(mt, "Chevron", Vector3(0.022, 0.30, 0.10), Vector3(0.082, 0.098 * s, -0.05), FOX, Vector3(-42 * s, 0, 0))


## 柯文男爵（東境）：暗鐵板甲、黑羽短披肩與長披風
static func armor_a_corwin(root: Node3D) -> void:
	_plate(root, {"c": A_PLATE_D, "cd": A_PLATE_D.darkened(0.35), "trim": STEEL_D, "cloth": A_BLUE.darkened(0.45), "hem": RAVEN, "w": 1.0, "pad": 0.92})
	_long_cape(root, RAVEN, A_BLUE.darkened(0.3), 1.0, 0.50)
	_feathers(root, RAVEN.lightened(0.04), Color(0.13, 0.15, 0.22))
	_marks(root)


## 兩排往下疊的長羽披肩
static func _feathers(root: Node3D, c1: Color, c2: Color) -> void:
	var spine := _j(root, "Spine")
	_loft(spine, "Scarf", [[0.56, 0.12, 0.115], [0.49, 0.21, 0.165], [0.42, 0.245, 0.185]], c1)
	for row in 2:
		for k in 16:
			var a := lerpf(0.55, TAU - 0.55, (k + 0.5 * row) / 15.5)
			var r := Vector2(0.255 + 0.045 * row, 0.190 + 0.045 * row)
			var m := ProceduralRigs._joint(spine, "FeatherMount", Vector3(sin(a) * r.x, 0.46 - 0.075 * row, cos(a) * r.y))
			m.rotation_degrees.y = rad_to_deg(a)
			m.rotate_object_local(Vector3.RIGHT, deg_to_rad(-26.0))
			_slab(m, "Feather", [[-0.030, 0.0], [0.030, 0.0], [0.042, -0.13], [0.0, -0.215], [-0.042, -0.13]], c1 if (k + row) % 2 == 0 else c2, "blade", 0.0, 0.012)


## 鳥喙面罩盔，盔頂一排往後倒的黑羽
static func helm_a_corwin(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalSkull", [[0.42, 0.01, 0.01, -0.04], [0.36, 0.085, 0.095, -0.02], [0.25, 0.148, 0.156], [0.05, 0.150, 0.156], [-0.05, 0.128, 0.133]], A_PLATE_D)
	_loft(head, "MetalGorget", [[0.02, 0.140, 0.145], [-0.09, 0.190, 0.165]], A_PLATE_D.darkened(0.3))
	_cyl(head, "MetalBeak", 0.008, 0.115, 0.25, Vector3(0, 0.075, 0.215), STEEL_D, Vector3(112, 0, 0))
	_box(head, "Slit", Vector3(0.20, 0.036, 0.05), Vector3(0, 0.205, 0.140), DARK)
	for k in 6:
		var m := ProceduralRigs._joint(head, "CrestMount", Vector3(0, 0.385 - 0.018 * k * k * 0.35, 0.05 - 0.045 * k))
		m.rotation_degrees.x = -20.0 - 17.0 * k
		_slab(_turned(m), "Feather", [[-0.035, 0.0], [0.035, 0.0], [0.055, 0.17], [0.0, 0.29], [-0.045, 0.15]], RAVEN.lightened(0.05) if k % 2 == 0 else Color(0.13, 0.15, 0.22), "blade", 0.0, 0.018)
	_box(head, "TeamTail", Vector3(0.10, 0.22, 0.03), Vector3(0, 0.12, -0.175), TEAM, Vector3(10, 0, 0))


## 轉 90 度的小關節：片狀零件改成側面看得到
static func _turned(p: Node3D) -> Node3D:
	var j := ProceduralRigs._joint(p, "Turn", Vector3.ZERO)
	j.rotation_degrees.y = 90.0
	return j


static func shield_a_corwin(root: Node3D) -> void:
	var mt := _heater(root, STEEL_D, A_BLUE.darkened(0.45))
	# 展翅的黑鳥：身體＋兩片斜的翅膀，象牙白底襯
	_slab(mt, "Roundel", _oval(0.165, 0.165, 0.0), A_IVORY.darkened(0.10), "shield", 0.076, 0.010)
	_box(mt, "Bird", Vector3(0.022, 0.055, 0.20), Vector3(0.090, 0, -0.01), RAVEN)
	for s in [1.0, -1.0]:
		_box(mt, "Bird", Vector3(0.022, 0.15, 0.065), Vector3(0.090, 0.075 * s, 0.045), RAVEN, Vector3(28 * s, 0, 0))


static func weapon_a_corwin(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeHL__Haft", 0.022, 0.024, 0.98, Vector3(0, 0.38, 0), RAVEN.lightened(0.05))
	_box(w, "AxeHL__MetalCheek", Vector3(0.08, 0.12, 0.05), Vector3(0.01, 0.78, 0), STEEL_D)
	_slab(w, "AxeHL__MetalBlade", [[0.03, 0.84], [0.17, 0.93], [0.24, 0.78], [0.19, 0.60], [0.03, 0.72]], BLADE, "blade", 0.0, 0.016)
	_cyl(w, "AxeHL__MetalBeak", 0.0, 0.038, 0.20, Vector3(-0.12, 0.77, 0), STEEL_D, Vector3(0, 0, 100))
	_cyl(w, "AxeHL__MetalTip", 0.0, 0.028, 0.16, Vector3(0, 0.95, 0), BLADE)


## 把前面零件裡名字開頭符合的換顏色（借別人的盔甲時改布料）
static func _recolor(root: Node3D, names: Array, c: Color) -> void:
	for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if names.any(func(k: String) -> bool: return String(m.name).begins_with(k)):
			m.mesh.surface_set_material(0, ProceduralRigs._mat(c))


## 艾德溫子爵（河灣鎮，管橋與渡口）：亮鋼板甲、河青罩衣上三道白色水波，及膝河青披風
static func armor_a_edwin(root: Node3D) -> void:
	_river_plate(root, 1.08, 1.06, 1.08)


static func armor_a_isabel(root: Node3D) -> void:
	_river_plate(root, 0.98, 0.92, 1.0)


static func _river_plate(root: Node3D, w: float, pad: float, cape: float) -> void:
	_plate(root, {"c": A_PLATE, "cd": A_PLATE_D, "trim": STEEL, "cloth": RIVER, "hem": A_IVORY.darkened(0.14), "w": w, "pad": pad})
	var spine := _j(root, "Spine")
	_loft(spine, "Tabard", [[0.39, 0.215, 0.176], [0.26, 0.230, 0.206], [0.08, 0.190, 0.170], [0.0, 0.200, 0.176]], RIVER, Vector2(-1.3, 1.3), 10)
	for y in [0.30, 0.22, 0.14]:
		for k in 4:
			_box(spine, "Wave", Vector3(0.075, 0.026, 0.02), Vector3(-0.096 + 0.064 * k, y, 0.206 - 0.030 * absf(k - 1.5)), A_IVORY.darkened(0.08), Vector3(-4, 12 * (k - 1.5), 24 if k % 2 == 0 else -24))
	_long_cape(root, RIVER, A_IVORY.darkened(0.14), cape, 0.48, RIVER.lightened(0.05))
	_cyl(spine, "MetalClasp", 0.045, 0.050, 0.03, Vector3(0, 0.435, 0.170), STEEL, Vector3(72, 0, 0))
	_marks(root)


## 寬邊鐵帽、河青帽帶與一根白羽，棕色短鬍
static func helm_a_edwin(root: Node3D) -> void:
	var hair := HAIR_BROWN
	var head := _face_m(root, hair, 1)
	_ball(head, "Beard", Vector3(0.17, 0.13, 0.09), Vector3(0, 0.010, 0.085), hair)
	_loft(head, "MetalDome", [[0.42, 0.02, 0.02], [0.375, 0.085, 0.088], [0.30, 0.142, 0.146], [0.235, 0.156, 0.160]], A_PLATE)
	_loft(head, "HatBand", [[0.268, 0.158, 0.162], [0.228, 0.164, 0.168]], RIVER.lightened(0.06))
	_loft(head, "MetalBrim", [[0.236, 0.160, 0.164], [0.188, 0.238, 0.246], [0.172, 0.240, 0.248]], A_PLATE_D)
	for k in 5:
		_ball(head, "Feather", Vector3(0.055, 0.13, 0.095 - 0.008 * k), Vector3(0.150, 0.290 + 0.042 * k, -0.02 - 0.014 * k * k), A_IVORY.darkened(0.10))
	_loft(head, "Hair", [[0.21, 0.140, 0.142, -0.008], [0.03, 0.124, 0.128, -0.026]], hair, Vector2(1.15, TAU - 1.15))
	_loft(_j(root, "Neck"), "MetalGorget", [[0.05, 0.092, 0.092], [-0.03, 0.155, 0.135]], A_PLATE)


## 紅棕長髮在腦後盤成辮髻，細銀環
static func head_a_isabel(root: Node3D) -> void:
	var hair := Color(0.36, 0.17, 0.09)
	var head := _face_w(root, hair)
	_hair(head, hair, 0.02, 1.05)
	for k in 9:
		var a := TAU * k / 9.0
		_ball(head, "Hair", Vector3(0.085, 0.085, 0.075), Vector3(sin(a) * 0.075, 0.175 + cos(a) * 0.075, -0.165), hair if k % 2 == 0 else hair.darkened(0.22))
	_loft(head, "MetalCirclet", [[0.246, 0.140, 0.141, -0.008], [0.214, 0.145, 0.146, -0.008]], STEEL)
	_ball(head, "Gem", Vector3(0.04, 0.045, 0.025), Vector3(0, 0.230, 0.142), RIVER.lightened(0.15))
	_loft(_j(root, "Neck"), "MetalGorget", [[0.05, 0.088, 0.088], [-0.03, 0.145, 0.128]], A_PLATE)


## 河青盾、三道白色水波
static func shield_a_river(root: Node3D) -> void:
	var mt := _heater(root, STEEL, RIVER)
	for y in [0.09, -0.04, -0.17]:
		var n := 4 if y > 0.0 else (4 if y > -0.1 else 2)
		for k in n:
			_box(mt, "Wave", Vector3(0.016, 0.105, 0.040), Vector3(0.086, (k - (n - 1) * 0.5) * 0.094, y), A_IVORY.darkened(0.08), Vector3(24 if k % 2 == 0 else -24, 0, 0))


# ---------------------------------------------------------------------------
# B 承胤帝國
# ---------------------------------------------------------------------------
## 皇帝陸承衍（約五十歲、文人身形、多疑的指揮者）：黑鐵札甲外罩、黑底金紋長袍及踝，暗紅披風
static func armor_b_emperor(root: Node3D) -> void:
	var black := Color(0.12, 0.10, 0.105)
	var iron := Color(0.26, 0.23, 0.225)
	_lamellar(root, {"c": iron, "cd": iron.darkened(0.35), "trim": IMPERIAL.lightened(0.06), "robe": black, "belt": IMPERIAL, "cap": OLD_GOLD, "w": 0.94})
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_loft(hips, "Robe", [[-0.20, 0.226, 0.198], [-0.60, 0.282, 0.250]], black)
	_loft(hips, "RobeHem", [[-0.555, 0.279, 0.247], [-0.625, 0.291, 0.258]], OLD_GOLD)
	# 前幅：金邊的長蔽膝
	_slab(hips, "Panel", [[-0.075, 0.02], [0.075, 0.02], [0.095, -0.44], [0.0, -0.53], [-0.095, -0.44]], OLD_GOLD, "blade", 0.268, 0.010)
	_slab(hips, "PanelIn", [[-0.050, 0.02], [0.050, 0.02], [0.066, -0.42], [0.0, -0.48], [-0.066, -0.42]], black, "blade", 0.278, 0.010)
	_loft(hips, "MetalBelt", [[0.115, 0.236, 0.198], [0.055, 0.240, 0.202]], OLD_GOLD)
	_cyl(spine, "MetalMirror", 0.062, 0.070, 0.03, Vector3(0, 0.29, 0.180), GOLD, Vector3(84, 0, 0))
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Robe", [[0.05, 0.080, 0.080], [-0.07, 0.108, 0.112]], black)
		_loft(_j(root, "Elbow" + s), "MetalCuff", [[-0.10, 0.086, 0.086], [-0.20, 0.076, 0.076]], OLD_GOLD)
	_long_cape(root, IMPERIAL, OLD_GOLD, 1.0, 0.56, IMPERIAL)
	_marks(root, 0.29)


## 束髮、小金冠橫一支金簪，清瘦的臉、整齊的山羊鬍
static func helm_b_emperor(root: Node3D) -> void:
	var head := _face_m(root, HAIR_BLACK, 0)
	for s in [1.0, -1.0]:
		_box(head, "Beard", Vector3(0.055, 0.018, 0.02), Vector3(0.032 * s, 0.078, 0.138), HAIR_BLACK, Vector3(0, 0, -20 * s))
	_ball(head, "Beard", Vector3(0.070, 0.14, 0.05), Vector3(0, -0.010, 0.112), HAIR_BLACK)
	_hair(head, HAIR_BLACK, 0.04, 1.15)
	_ball(head, "Hair", Vector3(0.13, 0.12, 0.13), Vector3(0, 0.330, -0.01), HAIR_BLACK)
	_loft(head, "MetalCrown", [[0.410, 0.082, 0.074], [0.345, 0.078, 0.076]], GOLD)
	# 冠身：暗金底、亮金豎稜，往上略張
	_loft(head, "Crown", [[0.560, 0.088, 0.050], [0.400, 0.066, 0.062]], OLD_GOLD)
	for k in 4:
		_box(head, "MetalCrownRib", Vector3(0.018, 0.165, 0.118 - 0.012 * absf(k - 1.5)), Vector3(-0.060 + 0.040 * k, 0.480, 0.0), GOLD, Vector3(0, 0, -4.0 * (k - 1.5)))
	_ball(head, "CrownGem", Vector3(0.045, 0.055, 0.03), Vector3(0, 0.378, 0.080), B_RED.lightened(0.1))
	_cyl(head, "MetalPin", 0.010, 0.010, 0.25, Vector3(0, 0.365, -0.01), OLD_GOLD, Vector3(0, 0, 90))
	_box(head, "TeamStreamer", Vector3(0.06, 0.34, 0.02), Vector3(0, 0.15, -0.180), TEAM, Vector3(9, 0, 0))


## 圓盾：暗紅底、黑鐵十二釘邊、金色雲頭
static func shield_b_emperor(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.36, 0.36, -0.04)
	_slab(mt, "Back", _scaled(o, 0.94), B_BLACK, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, B_IRON, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(o, 0.84), IMPERIAL, "shield", 0.045, 0.05)
	for k in 12:
		var a := TAU * k / 12.0
		_ball(mt, "MetalStud", Vector3(0.03, 0.036, 0.036), Vector3(0.062, sin(a) * 0.325, cos(a) * 0.325 - 0.04), GOLD)
	for k in 4:
		var a := TAU * (k + 0.5) / 4.0
		_slab(mt, "MetalCloud", _oval(0.075, 0.055, 0.0).map(func(q): return [q[0] + sin(a) * 0.185, q[1] + cos(a) * 0.185 - 0.04]), OLD_GOLD, "shield", 0.092, 0.010)
	_slab(mt, "MetalBoss", _oval(0.095, 0.095, -0.04), GOLD, "shield", 0.092, 0.045)
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.075), Vector3(0.098, 0, 0.225), TEAM)


## 長劍：雙刃直劍、金劍格、青綠劍穗（皇帝的龍泉劍、曹令則）
static func weapon_b_emperor(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.019, 0.020, 0.19, Vector3(0, -0.02, 0), B_BLACK)
	_slab(w, "MetalGuard", [[-0.075, 0.06], [0.075, 0.06], [0.095, 0.115], [0.0, 0.085], [-0.095, 0.115]], GOLD, "blade", 0.0, 0.026)
	_ball(w, "MetalPommel", Vector3(0.075, 0.06, 0.045), Vector3(0, -0.13, 0), GOLD)
	for k in 3:
		_ball(w, "Tassel", Vector3(0.05, 0.08, 0.05), Vector3(0.02, -0.19 - 0.06 * k, 0), JADE.lightened(0.12))
	_slab(w, "MetalBlade", [[-0.032, 0.09], [0.032, 0.09], [0.026, 0.86], [0.0, 0.98], [-0.026, 0.86]], BLADE, "blade", 0.0, 0.012)


## 賀朔（機動騎將）：輕便短札甲、斜披一張豹皮、赭色長披風
static func armor_b_heshuo(root: Node3D) -> void:
	_lamellar(root, {"c": B_IRON_L, "cd": B_IRON, "trim": B_BRONZE, "robe": Color(0.34, 0.20, 0.11), "belt": LEATHER, "w": 1.04})
	var spine := _j(root, "Spine")
	_long_cape(root, LEOPARD.darkened(0.28), LEATHER_D, 0.98, 0.36, B_RED)
	# 豹皮：左肩到右腰一條寬帶，左肩一大塊，黑斑用大點
	_loft(_j(root, "ShoulderL"), "Pelt", [[0.15, 0.07, 0.07], [0.08, 0.155, 0.165], [-0.10, 0.175, 0.185], [-0.17, 0.160, 0.170]], LEOPARD)
	_box(spine, "Pelt", Vector3(0.17, 0.56, 0.40), Vector3(0.02, 0.22, 0), LEOPARD, Vector3(0, 0, -38))
	for q in [[0.10, 0.36, 0.215], [0.03, 0.25, 0.213], [-0.07, 0.17, 0.212], [0.13, 0.27, 0.205], [-0.10, 0.06, 0.212]]:
		_box(spine, "Spot", Vector3(0.045, 0.045, 0.02), Vector3(q[0], q[1], q[2]), DARK)
	for k in 9:
		var a := TAU * k / 9.0
		_box(_j(root, "ShoulderL"), "Spot", Vector3(0.045, 0.05, 0.02), Vector3(sin(a) * 0.172, 0.0 - 0.09 * (k % 2), cos(a) * 0.182), DARK, Vector3(0, rad_to_deg(a), 0))
	_marks(root, 0.215)


## 毛邊氈帽盔、額前銅牌、頂上一束白馬尾
static func helm_b_heshuo(root: Node3D) -> void:
	var head := _face_m(root, HAIR_BLACK, 1)
	_loft(head, "MetalDome", [[0.44, 0.02, 0.02], [0.38, 0.080, 0.085], [0.29, 0.142, 0.148], [0.22, 0.155, 0.160]], B_IRON_L)
	_loft(head, "CapFur", [[0.29, 0.155, 0.160], [0.245, 0.192, 0.198], [0.19, 0.170, 0.175]], LEOPARD)
	_loft(head, "Lappet", [[0.20, 0.155, 0.158], [0.02, 0.172, 0.168], [-0.05, 0.155, 0.148]], LEOPARD.darkened(0.25), Vector2(1.0, TAU - 1.0))
	_cyl(head, "MetalBadge", 0.042, 0.046, 0.03, Vector3(0, 0.245, 0.198), B_BRONZE, Vector3(90, 0, 0))
	_cyl(head, "MetalSpike", 0.022, 0.036, 0.09, Vector3(0, 0.45, 0), B_BRONZE)
	for k in 8:
		_ball(head, "Horsetail", Vector3(0.095, 0.13, 0.10), Vector3(0, 0.52 + 0.02 * k - 0.016 * k * k, -0.02 - 0.040 * k), WHITE_FUR)


## 韓書（長城派系，務實的衝鋒型領主）：厚重黑鐵札甲、暗紅戰裙、兩層大肩甲，土褐短披風方便掄錘，沒有多餘的裝飾
static func armor_b_shenyue(root: Node3D) -> void:
	var iron := Color(0.185, 0.19, 0.215)
	var red := Color(0.30, 0.05, 0.06)
	_lamellar(root, {"c": iron.lightened(0.08), "cd": iron, "trim": EARTH.lightened(0.15), "robe": red, "belt": LEATHER_D, "w": 1.15})
	_long_cape(root, EARTH, EARTH.darkened(0.35), 1.02, 0.24, EARTH)
	for q in [["ShoulderL", 1.0], ["ShoulderR", -1.0]]:
		var sh := _j(root, q[0])
		_loft(sh, "MetalPauldron", [[0.13, 0.060, 0.070], [0.07, 0.150, 0.165], [-0.02, 0.172, 0.188], [-0.05, 0.165, 0.182]], iron.lightened(0.13))
		_loft(sh, "MetalPauldron", [[-0.02, 0.150, 0.168], [-0.13, 0.160, 0.176], [-0.16, 0.152, 0.168]], iron.lightened(0.02))
	_marks(root, 0.215)


static func armor_b_shenlan(root: Node3D) -> void:
	_wall_lamellar(root, 0.98, 0.98)


static func _wall_lamellar(root: Node3D, w: float, cape: float) -> void:
	var iron := Color(0.185, 0.19, 0.215)
	_lamellar(root, {"c": iron.lightened(0.08), "cd": iron, "trim": MOON, "robe": Color(0.30, 0.05, 0.06), "belt": B_BLACK, "w": w})
	_long_cape(root, MOON, Color(0.30, 0.05, 0.06), cape, 0.50, MOON)
	_marks(root, 0.215)


## 圓頂黑鐵盔：寬眉簷、鼻樑護條、皮護頸，盔頂只有一個鐵鈕；短鬚
static func helm_b_shenyue(root: Node3D) -> void:
	var iron := Color(0.20, 0.205, 0.23)
	var head := _face_m(root, HAIR_BLACK, 1)
	_loft(head, "MetalDome", [[0.405, 0.030, 0.030], [0.375, 0.085, 0.090], [0.31, 0.140, 0.146], [0.215, 0.160, 0.165]], iron.lightened(0.10))
	_loft(head, "MetalBand", [[0.250, 0.163, 0.169], [0.205, 0.172, 0.184]], STEEL_D)
	for k in 4:
		var a := PI * 0.25 + PI * 0.5 * k
		_box(head, "MetalRib", Vector3(0.022, 0.20, 0.022), Vector3(sin(a) * 0.112, 0.325, cos(a) * 0.116), STEEL_D, Vector3(-38.0 * cos(a), 0, 38.0 * sin(a)))
	_ball(head, "MetalKnob", Vector3(0.060, 0.055, 0.060), Vector3(0, 0.415, 0), STEEL)
	_box(head, "MetalNasal", Vector3(0.030, 0.105, 0.022), Vector3(0, 0.175, 0.176), STEEL)
	_loft(head, "Lappet", [[0.215, 0.160, 0.164], [0.06, 0.180, 0.178], [-0.05, 0.196, 0.186]], LEATHER_D, Vector2(1.0, TAU - 1.0))
	_loft(head, "MetalLappetHem", [[-0.02, 0.194, 0.185], [-0.055, 0.200, 0.190]], iron.lightened(0.10), Vector2(1.0, TAU - 1.0))


## 巨錘：長柄、八角生鐵大錘頭，兩面加厚，三道鐵箍；另一把是同款的單手小錘
static func weapon_b_shenyue(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	var iron := Color(0.27, 0.275, 0.30)
	_cyl(w, "MaceTS__Haft", 0.031, 0.035, 1.30, Vector3(0, 0.24, 0), WOOD.darkened(0.4))
	for y in [-0.24, 0.06]:
		_cyl(w, "MaceTS__Wrap", 0.041, 0.041, 0.17, Vector3(0, y, 0), LEATHER_D)
	_ball(w, "MaceTS__MetalButt", Vector3(0.095, 0.085, 0.095), Vector3(0, -0.42, 0), iron)
	_cyl(w, "MaceTS__MetalSocket", 0.052, 0.060, 0.26, Vector3(0, 0.70, 0), STEEL_D)
	_cyl(w, "MaceTS__MetalHead", 0.150, 0.150, 0.34, Vector3(0, 0.92, 0), iron, Vector3(0, 0, 90))
	for x in [-0.19, 0.19]:
		_cyl(w, "MaceTS__MetalFace", 0.172, 0.172, 0.060, Vector3(x, 0.92, 0), iron.lightened(0.16), Vector3(0, 0, 90))
	_cyl(w, "MaceTS__MetalBand", 0.160, 0.160, 0.045, Vector3(0, 0.92, 0), OLD_GOLD.darkened(0.3), Vector3(0, 0, 90))
	_cyl(w, "MaceTS__MetalTop", 0.020, 0.045, 0.09, Vector3(0, 1.11, 0), STEEL_D)
	_cyl(w, "MaceHS__Haft", 0.023, 0.026, 0.80, Vector3(0, 0.27, 0), WOOD.darkened(0.4))
	_ball(w, "MaceHS__MetalPommel", Vector3(0.065, 0.055, 0.065), Vector3(0, -0.14, 0), iron)
	_cyl(w, "MaceHS__MetalHead", 0.078, 0.078, 0.18, Vector3(0, 0.68, 0), iron, Vector3(0, 0, 90))
	for x in [-0.10, 0.10]:
		_cyl(w, "MaceHS__MetalFace", 0.092, 0.092, 0.036, Vector3(x, 0.68, 0), iron.lightened(0.16), Vector3(0, 0, 90))


## 高馬尾、銀髮冠、暗紅額帶
static func head_b_shenlan(root: Node3D) -> void:
	var head := _face_w(root, HAIR_BLACK)
	_hair(head, HAIR_BLACK, 0.05)
	_loft(head, "Headband", [[0.232, 0.137, 0.137, -0.010], [0.200, 0.140, 0.140, -0.010]], B_RED)
	_cyl(head, "MetalCrown", 0.055, 0.062, 0.075, Vector3(0, 0.33, -0.06), STEEL)
	for s in [1.0, -1.0]:
		_box(head, "MetalPin", Vector3(0.10, 0.020, 0.020), Vector3(0.075 * s, 0.35, -0.06), STEEL, Vector3(0, 0, 16 * s))
	for k in 8:
		_ball(head, "Hair", Vector3(0.105, 0.13, 0.10) * (1.0 - 0.045 * k), Vector3(0, 0.38 + 0.03 * k - 0.0145 * k * k, -0.10 - 0.036 * k), HAIR_BLACK)
	for s in [1.0, -1.0]:
		_box(head, "Ribbon", Vector3(0.035, 0.26, 0.015), Vector3(0.045 * s, 0.14, -0.175), B_RED, Vector3(12, 0, 7 * s))


## 曹令則（皇帝親信、文臣帶兵）：梅紫圓領長袍、外罩黑漆護胸，寬袖
static func armor_b_cao(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": PLUM, "fore": PLUM.darkened(0.2), "glove": FACE, "thigh": PLUM.darkened(0.3), "shin": B_BLACK, "boot": B_BLACK, "w": 1.0})
	_loft(spine, "Robe", [[0.50, 0.12, 0.11], [0.43, 0.205, 0.150], [0.25, 0.212, 0.180], [0.0, 0.195, 0.168]], PLUM)
	_loft(spine, "MetalLacquer", [[0.37, 0.190, 0.165], [0.25, 0.222, 0.198], [0.10, 0.205, 0.184]], B_BLACK)
	_loft(spine, "MetalLacquerRim", [[0.385, 0.188, 0.160], [0.350, 0.200, 0.172]], GOLD)
	_loft(spine, "Collar", [[0.545, 0.095, 0.095], [0.475, 0.135, 0.120]], A_IVORY.darkened(0.25))
	_loft(hips, "Robe", [[0.08, 0.195, 0.168], [-0.20, 0.245, 0.215], [-0.52, 0.305, 0.270]], PLUM)
	_loft(hips, "RobeHem", [[-0.47, 0.300, 0.266], [-0.55, 0.314, 0.279]], GOLD.darkened(0.25))
	_loft(hips, "Belt", [[0.13, 0.208, 0.180], [0.05, 0.213, 0.186]], B_BLACK)
	for x in [-0.10, 0.0, 0.10]:
		_box(hips, "MetalPlaque", Vector3(0.060, 0.060, 0.025), Vector3(x, 0.09, 0.192 - 1.2 * x * x), GOLD)
	for s in ["L", "R"]:
		# 寬袖從手肘垂下
		_loft(_j(root, "Elbow" + s), "Robe", [[0.05, 0.085, 0.085], [-0.10, 0.115, 0.135, -0.02], [-0.20, 0.120, 0.165, -0.05]], PLUM)
		_loft(_j(root, "Elbow" + s), "RobeHem", [[-0.18, 0.122, 0.165, -0.05], [-0.225, 0.124, 0.170, -0.05]], GOLD.darkened(0.25))
	_long_cape(root, PLUM.darkened(0.35), GOLD.darkened(0.25), 0.96, 0.52)
	_marks(root, 0.215)


## 黑紗官帽、兩側往外伸的短翅、三縷長鬚
static func head_b_cao(root: Node3D) -> void:
	var head := _face_m(root, HAIR_BLACK, 0)
	_box(head, "Beard", Vector3(0.10, 0.022, 0.02), Vector3(0, 0.080, 0.138), HAIR_BLACK)
	for q in [[0.0, 0.26], [0.055, 0.17], [-0.055, 0.17]]:
		_ball(head, "Beard", Vector3(0.045, q[1], 0.04), Vector3(q[0], 0.03 - q[1] * 0.45, 0.120), HAIR_BLACK)
	_loft(head, "Hair", [[0.20, 0.136, 0.138, -0.01], [0.03, 0.118, 0.122, -0.03]], HAIR_BLACK, Vector2(1.2, TAU - 1.2))
	_loft(head, "Hat", [[0.330, 0.02, 0.02], [0.325, 0.135, 0.130], [0.20, 0.146, 0.150]], B_BLACK)
	_box(head, "Hat", Vector3(0.215, 0.17, 0.12), Vector3(0, 0.385, -0.065), B_BLACK)
	_box(head, "MetalBadge", Vector3(0.060, 0.060, 0.02), Vector3(0, 0.265, 0.146), GOLD)
	for s in [1.0, -1.0]:
		_box(head, "Hat", Vector3(0.27, 0.050, 0.022), Vector3(0.255 * s, 0.31, -0.11), B_BLACK, Vector3(0, 0, 9 * s))


static func shield_b_cao(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.25, 0.44], [0.25, 0.44], [0.27, 0.36], [0.27, -0.50], [0.0, -0.60], [-0.27, -0.50], [-0.27, 0.36]]
	_slab(mt, "Back", _scaled(o, 0.95), B_BLACK, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, GOLD.darkened(0.2), "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(o, 0.88), PLUM.darkened(0.15), "shield", 0.045, 0.04)
	for z in [0.12, -0.28]:
		_slab(mt, "MetalRing", _oval(0.115, 0.115, z), GOLD.darkened(0.2), "shield", 0.080, 0.012)
		_slab(mt, "RingIn", _oval(0.075, 0.075, z), B_BLACK, "shield", 0.096, 0.004)
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.10), Vector3(0.088, 0, 0.32), TEAM)


## 衛長風（湖堡守將，沙場老將）：深鐵灰札甲、暗紅戰袍與披風，深色皮腰帶，左腰一把橫刀；不鑲金
static func armor_b_wei(root: Node3D) -> void:
	var iron := Color(0.27, 0.27, 0.285)
	var red := Color(0.29, 0.075, 0.065)
	_lamellar(root, {"c": iron, "cd": iron.darkened(0.32), "trim": LEATHER, "robe": red, "belt": LEATHER_D, "cap": iron, "w": 1.12})
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_loft(spine, "Sash", [[0.03, 0.228, 0.190], [-0.03, 0.234, 0.196]], red)
	_lames(hips, "MetalTasset", [0.0, 0.232, 0.205], [-0.26, 0.262, 0.250], 4, iron, iron.darkened(0.32), Vector2(-0.34, 0.34))
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootCuff", [[-0.03, 0.105, 0.115], [-0.13, 0.118, 0.128]], LEATHER_D)
	_long_cape(root, red, red.darkened(0.35), 1.04, 0.50, red.lightened(0.04))
	_scabbard(root, B_RED_D, B_BRONZE)
	_marks(root, 0.265)


## 不戴盔：花白束髮、銅箍橫簪，短鬚
static func head_b_wei(root: Node3D) -> void:
	var hair := Color(0.16, 0.15, 0.15)
	var head := _face_m(root, hair, 1)
	_ball(head, "Beard", Vector3(0.10, 0.12, 0.07), Vector3(0, -0.030, 0.100), HAIR_GREY)
	_hair(head, hair, 0.03, 1.15)
	for s in [1.0, -1.0]:
		_box(head, "Hair", Vector3(0.024, 0.10, 0.09), Vector3(0.137 * s, 0.215, 0.025), HAIR_GREY)
	_ball(head, "Hair", Vector3(0.135, 0.145, 0.135), Vector3(0, 0.385, -0.02), hair)
	_cyl(head, "MetalTie", 0.056, 0.062, 0.045, Vector3(0, 0.325, -0.02), B_BRONZE)
	_cyl(head, "MetalPin", 0.010, 0.010, 0.27, Vector3(0, 0.345, -0.02), B_BRONZE, Vector3(0, 0, 90))


## 長柄大刀：深色木柄、銅吞口，單刃寬刀往後微彎、刀尖上挑（總長照通用陌刀）
static func weapon_b_wei(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Modao__Grip", 0.023, 0.025, 1.50, Vector3(0, 0.02, 0), WOOD.darkened(0.35))
	for y in [-0.30, 0.42]:
		_cyl(w, "Modao__Wrap", 0.030, 0.030, 0.24, Vector3(0, y, 0), B_RED_D)
	_cyl(w, "Modao__MetalButt", 0.034, 0.018, 0.14, Vector3(0, -0.76, 0), STEEL_D)
	_cyl(w, "Modao__MetalGuard", 0.074, 0.074, 0.035, Vector3(0, 0.82, 0), B_BRONZE)
	_box(w, "Modao__MetalThroat", Vector3(0.095, 0.13, 0.050), Vector3(0.008, 0.90, 0), B_BRONZE)
	_slab(w, "Modao__MetalBlade", [[-0.038, 0.95], [0.052, 0.95], [0.092, 1.35], [0.094, 1.62], [0.040, 1.82], [-0.060, 1.93], [-0.030, 1.70], [-0.026, 1.35]], BLADE, "blade", 0.0, 0.015)
	_slab(w, "Modao__MetalSpine", [[-0.040, 0.95], [-0.010, 0.95], [0.004, 1.35], [0.000, 1.66], [-0.034, 1.72], [-0.030, 1.35]], STEEL_D, "blade", 0.0, 0.020)


## 石崇山（鍛山城守將，工匠出身）：矮壯身形、赤銅與黑鐵相間的厚甲片、皮圍裙，炭黑長披風滾火橙邊
static func armor_b_shi(root: Node3D) -> void:
	_lamellar(root, {"c": COPPER, "cd": B_IRON, "trim": B_BRONZE, "robe": Color(0.17, 0.14, 0.135), "belt": LEATHER, "cap": COPPER, "w": 1.22})
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_loft(spine, "MetalChest", [[0.42, 0.205, 0.160], [0.28, 0.236, 0.208], [0.16, 0.232, 0.206]], B_IRON, Vector2(-1.1, 1.1), 10)
	for k in 6:
		_ball(spine, "MetalRivet", Vector3(0.034, 0.034, 0.025), Vector3(-0.125 + 0.125 * (k % 3), 0.36 - 0.16 * (k / 3), 0.196 + 0.012 * (k / 3) - 0.035 * absf(k % 3 - 1)), COPPER.lightened(0.15))
	_slab(hips, "Apron", [[-0.135, 0.04], [0.135, 0.04], [0.165, -0.46], [-0.165, -0.46]], LEATHER, "blade", 0.262, 0.014)
	_slab(hips, "ApronHem", [[-0.160, -0.40], [0.160, -0.40], [0.168, -0.48], [-0.168, -0.48]], LEATHER_D, "blade", 0.270, 0.014)
	# 腰側一把短鐵鎚
	var h := ProceduralRigs._joint(hips, "HipHammer", Vector3(-0.275, 0.0, 0.08))
	h.rotation_degrees = Vector3(-10, 90, 0)
	_cyl(h, "Haft", 0.017, 0.017, 0.32, Vector3(0, -0.08, 0), WOOD)
	_box(h, "MetalHammer", Vector3(0.15, 0.075, 0.075), Vector3(0, 0.08, 0), B_IRON_L)
	_long_cape(root, Color(0.15, 0.13, 0.13), EMBER, 1.08, 0.46, Color(0.17, 0.14, 0.135))
	_marks(root, 0.285)


## 炭黑包頭布、赤銅額箍、粗黑絡腮大鬍
static func head_b_shi(root: Node3D) -> void:
	var skin := FACE.darkened(0.10)
	var head := _face_m(root, HAIR_BLACK, 2, skin)
	var cloth := Color(0.15, 0.13, 0.13)
	_loft(head, "Cap", [[0.345, 0.01, 0.01, -0.01], [0.315, 0.100, 0.104, -0.01], [0.225, 0.138, 0.142, -0.010], [0.05, 0.132, 0.134, -0.030]], cloth, Vector2(1.05, TAU - 1.05))
	_loft(head, "Cap", [[0.345, 0.01, 0.01, -0.01], [0.315, 0.100, 0.104, -0.01], [0.225, 0.138, 0.142, -0.010]], cloth)
	_ball(head, "Cap", Vector3(0.09, 0.08, 0.07), Vector3(0, 0.215, -0.155), cloth)
	_ball(head, "Beard", Vector3(0.27, 0.19, 0.16), Vector3(0, -0.01, 0.075), HAIR_BLACK)
	for s in [1.0, -1.0]:
		_ball(head, "Beard", Vector3(0.06, 0.14, 0.10), Vector3(0.125 * s, 0.075, 0.025), HAIR_BLACK)
	_loft(head, "MetalCirclet", [[0.252, 0.138, 0.142, -0.006], [0.204, 0.143, 0.147, -0.006]], COPPER.lightened(0.08))
	_ball(head, "MetalBadge", Vector3(0.060, 0.060, 0.03), Vector3(0, 0.228, 0.142), B_BRONZE)


## 長方大鐵盾：黑鐵面、赤銅橫箍與鉚釘
static func shield_b_shi(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.22, 0.45], [0.22, 0.45], [0.28, 0.37], [0.28, -0.52], [0.22, -0.60], [-0.22, -0.60], [-0.28, -0.52], [-0.28, 0.37]]
	_slab(mt, "Back", _scaled(o, 0.94), B_BLACK, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, COPPER, "shield", 0.03, 0.045)
	_slab(mt, "MetalFace", _scaled(o, 0.86), B_IRON, "shield", 0.045, 0.045)
	for z in [0.13, -0.10, -0.33]:
		_box(mt, "MetalBand", Vector3(0.022, 0.48, 0.070), Vector3(0.090, 0, z), COPPER)
		for k in 4:
			_ball(mt, "MetalRivet", Vector3(0.030, 0.040, 0.040), Vector3(0.102, -0.18 + 0.12 * k, z), B_BRONZE)
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.10), Vector3(0.092, 0, 0.30), TEAM)


## 粗桿重矛：赤銅箍、寬厚矛頭（總長照通用長槍）
static func weapon_b_shi(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Spear__Haft", 0.024, 0.027, 2.1, Vector3(0, 0.55, 0), WOOD.darkened(0.45))
	for y in [0.30, 1.05, 1.54]:
		_cyl(w, "Spear__MetalCollar", 0.036, 0.036, 0.09, Vector3(0, y, 0), COPPER)
	for k in 2:
		_ball(w, "Spear__Tassel", Vector3(0.13 - 0.02 * k, 0.12, 0.13 - 0.02 * k), Vector3(0, 1.47 - 0.07 * k, 0), EMBER)
	_slab(w, "Spear__MetalBlade", [[-0.028, 1.58], [0.028, 1.58], [0.072, 1.67], [0.0, 1.88], [-0.072, 1.67]], BLADE, "blade", 0.0, 0.024)


# ---------------------------------------------------------------------------
# C 伊斯卡爾王國
# ---------------------------------------------------------------------------
## 國王（沉著的謀略家，外來騎士與雪境部落聯姻的王室）：銀板甲配厚毛大披肩、灰白長披風鑲毛邊，絎縫皮戰裙
static func armor_c_king(root: Node3D) -> void:
	var hide := Color(0.31, 0.225, 0.165)
	var wool := Color(0.44, 0.45, 0.46)
	_plate(root, {"c": NationPartsC.C_PLATE, "cd": NationPartsC.C_IRON, "trim": C_SILVER, "cloth": hide, "hem": WHITE_FUR, "skirt": -0.36, "w": 1.08, "pad": 1.04})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_loft(hips, "SkirtFur", [[-0.33, 0.283, 0.250], [-0.38, 0.310, 0.276], [-0.43, 0.290, 0.256]], WHITE_FUR)
	# 絎縫：皮裙上兩圈冰藍縫線
	for y in [-0.17, -0.27]:
		_loft(hips, "Stitch", [[y, 0.203 - y * 0.235, 0.176 - y * 0.220], [y - 0.022, 0.206 - y * 0.235, 0.179 - y * 0.220]], C_ICE_D)
	_box(spine, "Strap", Vector3(0.050, 0.52, 0.40), Vector3(0, 0.21, 0), LEATHER, Vector3(0, 0, 36))
	_long_cape(root, wool, WHITE_FUR, 1.10, 0.52)
	for k in 9:
		var a := lerpf(1.95, TAU - 1.95, k / 8.0)
		_ball(_cape_low(root), "Fur", Vector3(0.13, 0.11, 0.10), Vector3(sin(a) * 0.41, -0.54, cos(a) * 0.305 + 0.18), WHITE_FUR if k % 2 == 0 else WHITE_FUR_D)
	_collar(root, WHITE_FUR, WHITE_FUR_D, Vector2(0.285, 0.21), 0.215, 0.455)
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalClasp", 0.055, 0.060, 0.03, Vector3(0.115 * s, 0.375, 0.285), C_SILVER, Vector3(80, 10 * s, 0))
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[-0.02, 0.10, 0.11], [-0.07, 0.130, 0.140], [-0.14, 0.11, 0.12]], WHITE_FUR_D)
	_marks(root)


## 棕色長髮、短鬍，低矮的銀冠、額前一枚冰藍石
static func head_c_king(root: Node3D) -> void:
	var hair := Color(0.30, 0.20, 0.13)
	var head := _face_m(root, hair, 1)
	_hair(head, hair, -0.08, 0.98)
	_crown(head, 0.215, Vector2(0.148, 0.150), C_SILVER, 9, 0.075, 1.5, 0.045, 0.045)
	_ball(head, "CrownGem", Vector3(0.045, 0.055, 0.03), Vector3(0, 0.245, 0.160), C_ICE.lightened(0.2))


## 騎士雙手劍：寬護手往下彎、裹皮長柄
static func weapon_c_king(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "GSword__Grip", 0.022, 0.023, 0.36, Vector3(0, -0.10, 0), LEATHER)
	for s in [1.0, -1.0]:
		_box(w, "GSword__MetalGuard", Vector3(0.19, 0.040, 0.05), Vector3(0.085 * s, 0.105, 0), C_SILVER, Vector3(0, 0, 14 * s))
	_ball(w, "GSword__MetalPommel", Vector3(0.09, 0.10, 0.06), Vector3(0, -0.30, 0), C_SILVER)
	_slab(w, "GSword__MetalBlade", [[-0.054, 0.12], [0.054, 0.12], [0.042, 1.12], [0.0, 1.28], [-0.042, 1.12]], BLADE, "blade", 0.0, 0.014)
	_box(w, "GSword__MetalFuller", Vector3(0.022, 0.50, 0.034), Vector3(0, 0.42, 0), C_ICE_D)


## 哈康（重騎）：深鐵鱗甲、整張黑熊皮
static func armor_c_haakon(root: Node3D) -> void:
	var b := Color(0.13, 0.115, 0.11)
	_northern(root, {"body": NationPartsC.C_IRON, "body2": NationPartsC.C_IRON_D, "tunic": C_ICE_D, "hem": b, "trim": C_SILVER, "arm": NationPartsC.C_IRON_D, "fore": NationPartsC.C_IRON, "fore_n": "MetalBracer", "shin": NationPartsC.C_IRON, "shin_n": "MetalGreave", "w": 1.18, "low": -0.32, "wide": 1.05})
	_long_pelt(root, b, b.darkened(0.35), 1.08, 0.38)
	_collar(root, b.lightened(0.05), b.darkened(0.3), Vector2(0.285, 0.21), 0.21, 0.45)
	var spine := _j(root, "Spine")
	# 兩隻熊掌搭在胸前、銀爪
	for m in [1.0, -1.0]:
		_ball(spine, "Pelt", Vector3(0.14, 0.24, 0.10), Vector3(0.115 * m, 0.30, 0.205), b.lightened(0.05), Vector3(0, 0, 12 * m))
		for c in 3:
			_box(spine, "Claw", Vector3(0.024, 0.065, 0.03), Vector3(0.095 * m + (c - 1) * 0.042, 0.175, 0.235), C_SILVER.lightened(0.15))
	_marks(root, 0.23)


## 鐵盔壓眉、黑色大鬍編成兩股
static func helm_c_haakon(root: Node3D) -> void:
	var head := _face_m(root, HAIR_BLACK, 1)
	for s in [1.0, -1.0]:
		_braid(head, HAIR_BLACK, Vector3(0.050 * s, -0.03, 0.125), Vector3(0.004 * s, -0.070, 0.018), 4, 0.085, C_SILVER)
	_hair(head, HAIR_BLACK, -0.10)
	_loft(head, "MetalDome", [[0.41, 0.02, 0.02], [0.375, 0.090, 0.094], [0.28, 0.150, 0.156], [0.205, 0.162, 0.168]], NationPartsC.C_IRON)
	_loft(head, "MetalBrow", [[0.262, 0.163, 0.169], [0.200, 0.172, 0.178]], C_SILVER)
	_box(head, "MetalNasal", Vector3(0.045, 0.14, 0.03), Vector3(0, 0.165, 0.172), C_SILVER)
	for a in [0.0, 90.0]:
		_loft(head, "MetalRidge", [[0.43, 0.020, 0.095], [0.385, 0.024, 0.100], [0.27, 0.026, 0.165]] if a == 0.0 else [[0.43, 0.095, 0.020], [0.385, 0.100, 0.024], [0.27, 0.160, 0.026]], C_SILVER.darkened(0.2))
	_loft(head, "TeamBand", [[0.318, 0.132, 0.138], [0.282, 0.154, 0.160]], TEAM)


## 赫洛德（雪境部落領袖，守護族人的老戰士）：鐵片皮甲、交叉皮帶、左重右輕的厚毛披肩，深藍灰長衣鑲毛邊
static func armor_c_herold(root: Node3D) -> void:
	var fur := Color(0.45, 0.38, 0.30)
	var fur_d := Color(0.27, 0.205, 0.15)
	var iron := NationPartsC.C_IRON
	_northern(root, {"body": iron, "body2": LEATHER_D, "tunic": Color(0.19, 0.23, 0.29), "hem": WHITE_FUR_D, "trim": iron.lightened(0.1), "arm": MAIL, "fore": iron, "fore_n": "MetalBracer", "thigh": LEATHER_D, "shin": LEATHER, "w": 1.20, "low": -0.44, "wide": 1.10})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	for r in [36.0, -36.0]:
		_box(spine, "Strap", Vector3(0.055, 0.56, 0.44), Vector3(0, 0.20, 0), LEATHER, Vector3(0, 0, r))
	_cyl(spine, "MetalRing", 0.048, 0.048, 0.03, Vector3(0, 0.215, 0.226), iron.lightened(0.12), Vector3(88, 0, 0))
	_loft(hips, "BeltFur", [[0.17, 0.246, 0.212], [0.135, 0.272, 0.236], [0.10, 0.248, 0.214]], WHITE_FUR_D)
	_long_pelt(root, fur_d.lightened(0.05), fur_d.darkened(0.2), 1.06, 0.32)
	_collar(root, fur, fur_d, Vector2(0.310, 0.215), 0.21, 0.385)
	# 左肩的整張獸皮垂到胸前
	for q in [[0.20, 0.36, 0.20, 0.20], [0.17, 0.27, 0.225, 0.16], [0.14, 0.19, 0.232, 0.12]]:
		_ball(spine, "Pelt", Vector3(q[3], q[3] * 1.15, 0.10), Vector3(q[0], q[1], q[2]), fur if q[3] > 0.13 else WHITE_FUR_D)
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.02, 0.135, 0.145], [-0.16, 0.146, 0.156], 2, iron, LEATHER_D)
		_loft(_j(root, "Elbow" + s), "Cuff", [[0.03, 0.092, 0.092], [-0.02, 0.120, 0.120], [-0.07, 0.092, 0.092]], WHITE_FUR_D)
		_loft(_j(root, "Knee" + s), "BootFur", [[0.0, 0.11, 0.12], [-0.06, 0.150, 0.160], [-0.15, 0.12, 0.13]], WHITE_FUR_D)
	# 腰側一支獸牙、一把短刀
	_cyl(hips, "Tusk", 0.004, 0.020, 0.13, Vector3(0.13, -0.03, 0.235), NationPartsC.ANTLER.lightened(0.1), Vector3(170, 0, 14))
	_box(hips, "Sheath", Vector3(0.05, 0.25, 0.04), Vector3(0.235, -0.02, 0.14), LEATHER_D, Vector3(0, 40, 14))
	_marks(root, 0.255)


## 不戴盔：深棕長髮、鬢角兩條細辮，濃密整齊的鬍子
static func head_c_herold(root: Node3D) -> void:
	var hair := Color(0.20, 0.145, 0.105)
	var head := _face_m(root, hair, 1)
	_ball(head, "Beard", Vector3(0.22, 0.20, 0.15), Vector3(0, -0.030, 0.085), hair)
	_ball(head, "Beard", Vector3(0.09, 0.10, 0.05), Vector3(0, -0.075, 0.135), HAIR_GREY)
	_hair(head, hair, -0.14, 1.00)
	for s in [1.0, -1.0]:      # 細辮掛在上身，抬頭時才不會翹起來
		_braid(_j(root, "Spine"), hair.lightened(0.06), Vector3(0.118 * s, 0.515, 0.225), Vector3(0.0, -0.068, 0.018), 4, 0.074, NationPartsC.C_IRON.lightened(0.15))


## 單手長斧：纏皮長柄、往下勾的寬刃、背面短錘
static func weapon_c_herold(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeHL__Haft", 0.023, 0.026, 1.02, Vector3(0, 0.36, 0), WOOD.lightened(0.05))
	for y in [-0.04, 0.50]:
		_cyl(w, "AxeHL__Wrap", 0.032, 0.032, 0.15, Vector3(0, y, 0), LEATHER_D)
	_box(w, "AxeHL__MetalHammer", Vector3(0.15, 0.085, 0.075), Vector3(-0.030, 0.775, 0), NationPartsC.C_IRON)
	_slab(w, "AxeHL__MetalBlade", [[0.02, 0.83], [0.13, 0.87], [0.25, 0.96], [0.29, 0.76], [0.24, 0.52], [0.14, 0.64], [0.02, 0.72]], BLADE, "blade", 0.0, 0.018)


## 大圓盾：舊木板四分成深藍、灰白，兩格留原木色，粗鐵邊、大鐵臍
static func shield_c_herold(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.375, 0.375, -0.02), WOOD.darkened(0.2), "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.40, 0.40, -0.02), NationPartsC.C_IRON, "shield", 0.03, 0.04)
	_slab(mt, "Face", _oval(0.355, 0.355, -0.02), Color(0.33, 0.24, 0.16), "shield", 0.045, 0.04)
	_slab(mt, "Quarter", NationPartsD._sector(0.352, 0.0, PI * 0.5), Color(0.52, 0.51, 0.47), "shield", 0.070, 0.012)
	_slab(mt, "Quarter", NationPartsD._sector(0.352, PI, PI * 1.5), Color(0.13, 0.22, 0.36), "shield", 0.070, 0.012)
	for y in [-0.21, -0.07, 0.07, 0.21]:
		_box(mt, "Plank", Vector3(0.010, 0.012, 0.56), Vector3(0.086, y, -0.02), Color(0.16, 0.12, 0.09))
	for k in 6:
		var a := TAU * k / 6.0
		_ball(mt, "MetalStud", Vector3(0.035, 0.05, 0.05), Vector3(0.072, sin(a) * 0.378, cos(a) * 0.378 - 0.02), NationPartsC.C_IRON.lightened(0.15))
	_slab(mt, "MetalBossRing", _oval(0.130, 0.130, -0.02), NationPartsC.C_IRON.darkened(0.2), "shield", 0.090, 0.012)
	_slab(mt, "MetalBoss", _oval(0.095, 0.095, -0.02), STEEL_D, "shield", 0.100, 0.060)
	_box(mt, "TeamBand", Vector3(0.025, 0.38, 0.09), Vector3(0.096, 0, 0.255), TEAM)


## 西格妮（東堡女將）：銀鱗甲、冰藍短袍、灰狼皮長披
static func armor_c_signe(root: Node3D) -> void:
	_northern(root, {"body": NationPartsC.C_PLATE, "body2": NationPartsC.C_IRON_D, "tunic": C_ICE, "hem": WHITE_FUR_D, "trim": C_SILVER, "arm": C_ICE_D, "arm_n": "Upper", "fore": NationPartsC.C_PLATE, "fore_n": "MetalBracer", "shin": NationPartsC.C_PLATE, "shin_n": "MetalGreave", "w": 1.0, "low": -0.40, "wide": 0.92})
	var wolf := Color(0.33, 0.34, 0.36)
	_long_pelt(root, wolf, wolf.darkened(0.3), 0.96, 0.40)
	_collar(root, wolf.lightened(0.10), wolf.darkened(0.15), Vector2(0.235, 0.18), 0.155, 0.45)
	for s in ["L", "R"]:
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.18, 0.15, 0.19), Vector3(0, 0.01, 0.03), C_SILVER)
	_marks(root)


## 金髮長辮垂在胸前、銀額環與兩片小翼
static func head_c_signe(root: Node3D) -> void:
	var head := _face_w(root, HAIR_BLOND)
	_hair(head, HAIR_BLOND, 0.0)
	_loft(head, "MetalCirclet", [[0.250, 0.141, 0.142, -0.008], [0.205, 0.146, 0.147, -0.008]], C_SILVER)
	for s in [1.0, -1.0]:
		for k in 2:
			var m := ProceduralRigs._joint(head, "WingMount", Vector3(0.150 * s, 0.225, -0.01 - 0.04 * k))
			m.rotation_degrees = Vector3(-28 - 22 * k, 0, -10 * s)
			_box(m, "MetalWing", Vector3(0.022, 0.20 - 0.05 * k, 0.065), Vector3(0, 0.09, 0), C_SILVER.lightened(0.1))
	_braid(head, HAIR_BLOND, Vector3(0.120, 0.02, 0.05), Vector3(0.002, -0.085, 0.030), 6, 0.100, C_ICE)


## 艾琳（鹿原鎮的雪境女獵手，騎雪鹿）：白鹿皮短襖、冰藍圍巾、整張白狼皮長披
static func armor_c_elin(root: Node3D) -> void:
	var hide := Color(0.50, 0.46, 0.40)
	_limbs(root, {"arm": hide.darkened(0.08), "fore": C_ICE_D, "glove": LEATHER_D, "thigh": NationPartsC.WOOL_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 0.96})
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_loft(spine, "Coat", [[0.47, 0.12, 0.11], [0.41, 0.185, 0.140], [0.24, 0.192, 0.165], [0.0, 0.165, 0.145]], hide)
	_loft(hips, "Coat", [[0.06, 0.168, 0.148], [-0.22, 0.238, 0.210]], hide)
	_loft(hips, "CoatFur", [[-0.17, 0.236, 0.208], [-0.22, 0.265, 0.236], [-0.28, 0.240, 0.212]], WHITE_FUR)
	# 胸前與裙邊的冰藍折線繡紋
	for k in 5:
		_box(spine, "Stitch", Vector3(0.060, 0.020, 0.02), Vector3(-0.09 + 0.045 * k, 0.15, 0.172 - 0.012 * absf(k - 2)), C_ICE, Vector3(0, 0, 35 if k % 2 == 0 else -35))
	_box(spine, "Strap", Vector3(0.050, 0.50, 0.36), Vector3(0, 0.21, 0), LEATHER, Vector3(0, 0, 36))
	_loft(hips, "Belt", [[0.12, 0.182, 0.160], [0.03, 0.188, 0.166]], LEATHER)
	_ball(hips, "MetalBuckle", Vector3(0.085, 0.085, 0.04), Vector3(0, 0.075, 0.168), C_SILVER)
	_long_pelt(root, WHITE_FUR, WHITE_FUR_D, 0.94, 0.34)
	_collar(root, WHITE_FUR, WHITE_FUR_D, Vector2(0.225, 0.170), 0.150, 0.43)
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.105, 0.105], [0.03, 0.150, 0.135], [-0.04, 0.165, 0.145]], C_ICE)
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[0.04, 0.09, 0.10], [-0.02, 0.125, 0.135], [-0.10, 0.10, 0.11]], WHITE_FUR)
	_marks(root)


## 銀白長髮、兩條垂到胸前的細辮，冰藍頂的白毛圓帽、銀帽章
static func head_c_elin(root: Node3D) -> void:
	var hair := Color(0.56, 0.55, 0.52)
	var head := _face_w(root, hair.darkened(0.3))
	_hair(head, hair, -0.12, 1.02)
	_loft(head, "Hat", [[0.440, 0.01, 0.01, -0.01], [0.420, 0.085, 0.088, -0.01], [0.330, 0.142, 0.145, -0.01], [0.240, 0.150, 0.153, -0.01]], C_ICE_D)
	for k in 12:
		var a := TAU * k / 12.0
		_ball(head, "HatFur", Vector3(0.100, 0.115, 0.095), Vector3(sin(a) * 0.148, 0.262 + 0.012 * (k % 2), cos(a) * 0.150 - 0.01), WHITE_FUR if k % 2 == 0 else WHITE_FUR_D)
	_cyl(head, "MetalBadge", 0.036, 0.040, 0.025, Vector3(0, 0.345, 0.146), C_SILVER, Vector3(72, 0, 0))
	for s in [1.0, -1.0]:
		_ball(head, "HatFur", Vector3(0.060, 0.17, 0.11), Vector3(0.140 * s, 0.150, -0.02), WHITE_FUR_D)
	for s in [1.0, -1.0]:
		_braid(_j(root, "Spine"), hair, Vector3(0.095 * s, 0.500, 0.200), Vector3(0.0, -0.070, 0.012), 4, 0.080, C_ICE)


## 羅德馬伯爵（外來的貴族騎士）：雪白鋼板甲、深冰藍戰裙，白底黑尾的貂皮長披肩
static func armor_c_rodmar(root: Node3D) -> void:
	_plate(root, {"c": NationPartsC.C_PLATE, "cd": NationPartsC.C_IRON, "trim": C_SILVER, "cloth": C_ICE_D, "hem": C_SILVER, "skirt": -0.38, "w": 1.08, "pad": 1.04})
	var spine := _j(root, "Spine")
	_box(spine, "MetalKeel", Vector3(0.032, 0.32, 0.04), Vector3(0, 0.24, 0.194), C_SILVER, Vector3(-6, 0, 0))
	_long_cape(root, WHITE_FUR, WHITE_FUR_D, 1.08, 0.50)
	_collar(root, WHITE_FUR, WHITE_FUR_D, Vector2(0.255, 0.195), 0.165, 0.455)
	# 貂尾：披風上三排黑色短尾
	var j := _cape_low(root)
	for row in 3:
		for k in 5:
			var a := lerpf(2.15, TAU - 2.15, (k + 0.5 * (row % 2)) / 4.5)
			_box(j, "Tail", Vector3(0.030, 0.085, 0.030), Vector3(sin(a) * (0.345 + 0.020 * row), -0.05 - 0.16 * row, cos(a) * (0.29 + 0.020 * row) + 0.155), DARK)
	_marks(root)


## 尖頂盔、面甲往上掀在額前，灰棕短鬍
static func helm_c_rodmar(root: Node3D) -> void:
	var hair := Color(0.27, 0.21, 0.16)
	var head := _face_m(root, hair, 1)
	_loft(head, "MetalDome", [[0.47, 0.012, 0.012, -0.03], [0.40, 0.080, 0.086, -0.02], [0.30, 0.142, 0.148], [0.205, 0.158, 0.163]], NationPartsC.C_PLATE)
	_loft(head, "MetalNape", [[0.21, 0.158, 0.163], [0.05, 0.160, 0.162], [-0.04, 0.185, 0.178]], NationPartsC.C_PLATE, Vector2(0.95, TAU - 0.95))
	_loft(head, "MetalVisor", [[0.375, 0.120, 0.215], [0.300, 0.165, 0.235], [0.235, 0.172, 0.190]], C_SILVER, Vector2(-1.15, 1.15), 8)
	_box(head, "Slit", Vector3(0.11, 0.016, 0.02), Vector3(0, 0.312, 0.232), DARK)
	for s in [1.0, -1.0]:
		_cyl(head, "MetalPivot", 0.034, 0.034, 0.03, Vector3(0.165 * s, 0.250, 0.015), C_SILVER, Vector3(0, 0, 90))
	_loft(head, "TeamBand", [[0.230, 0.160, 0.165], [0.198, 0.164, 0.169]], TEAM)


## 冰藍盾、三座雪峰
static func shield_c_rodmar(root: Node3D) -> void:
	var mt := _heater(root, C_SILVER, C_ICE_D)
	for q in [[-0.115, 0.13, -0.05], [0.115, 0.13, -0.05], [0.0, 0.17, 0.05]]:
		_slab(mt, "Peak", [[q[0] - 0.085, q[2] - 0.13], [q[0] + 0.085, q[2] - 0.13], [q[0], q[2] + q[1] - 0.09]], WHITE_FUR.lightened(0.12), "shield", 0.080 if q[0] != 0.0 else 0.090, 0.014)


## 烏爾法（雪熊部落的戰士長）：鎖甲、赤膊粗臂，整張白熊皮，熊頭搭在左肩，獸牙項鍊
static func armor_c_ulfar(root: Node3D) -> void:
	var bear: Color = NationPartsC.BEAR
	var bear_d: Color = NationPartsC.BEAR_D
	_northern(root, {"body": MAIL, "tunic": Color(0.19, 0.23, 0.29), "hem": bear_d, "trim": NationPartsC.C_IRON.lightened(0.1), "arm": FACE, "arm_n": "FaceArm", "fore": LEATHER, "glove": FACE, "shin": LEATHER, "w": 1.24, "low": -0.40, "wide": 1.10})
	var spine := _j(root, "Spine")
	_long_pelt(root, bear, bear_d, 1.12, 0.40)
	_collar(root, bear, bear_d, Vector2(0.300, 0.215), 0.20, 0.44)
	# 熊頭：寬圓、短吻、分得很開的小圓耳
	var sh := Vector3(0.305, 0.46, 0.055)
	_ball(spine, "Pelt", Vector3(0.27, 0.22, 0.27), sh, bear)
	_ball(spine, "Pelt", Vector3(0.17, 0.12, 0.17), sh + Vector3(0.02, -0.025, 0.135), bear_d)
	_box(spine, "Nose", Vector3(0.07, 0.045, 0.04), sh + Vector3(0.02, 0.005, 0.215), DARK)
	for m in [1.0, -1.0]:
		_ball(spine, "Pelt", Vector3(0.085, 0.085, 0.05), sh + Vector3(0.105 * m, 0.105, -0.02), bear_d)
		_box(spine, "Eye", Vector3(0.028, 0.030, 0.03), sh + Vector3(0.062 * m, 0.040, 0.118), DARK)
	for k in 7:
		var a := lerpf(-0.75, 0.75, k / 6.0)
		_cyl(spine, "Tusk", 0.004, 0.017, 0.085, Vector3(sin(a) * 0.17, 0.345 - 0.05 * cos(a), 0.205), NationPartsC.ANTLER.lightened(0.15), Vector3(180, 0, 0))
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.05, 0.090, 0.090], [-0.11, 0.125, 0.125], [-0.19, 0.092, 0.092]], bear_d)
		_loft(_j(root, "Knee" + s), "BootFur", [[0.0, 0.11, 0.12], [-0.07, 0.152, 0.162], [-0.17, 0.12, 0.13]], bear_d)
	_marks(root, 0.25)


## 兩側剃短、頭頂麥稈色長髮往後束，冰藍戰紋橫過雙眼，長鬍
static func head_c_ulfar(root: Node3D) -> void:
	var hair := Color(0.42, 0.32, 0.17)
	var head := _face_m(root, hair, 2)
	for s in [1.0, -1.0]:
		_box(head, "Paint", Vector3(0.105, 0.040, 0.02), Vector3(0.070 * s, 0.150, 0.118), C_ICE)
		_box(head, "Eye", Vector3(0.036, 0.030, 0.03), Vector3(0.056 * s, 0.145, 0.124), DARK)
	_loft(head, "Stubble", [[0.30, 0.10, 0.10, -0.01], [0.22, 0.131, 0.133, -0.012], [0.05, 0.122, 0.126, -0.026]], hair.darkened(0.55), Vector2(1.05, TAU - 1.05))
	for k in 6:
		var a := lerpf(-0.5, 1.75, k / 5.0)
		_ball(head, "Hair", Vector3(0.135, 0.11, 0.13), Vector3(0, 0.165 + 0.150 * cos(a), -0.145 * sin(a)), hair if k % 2 == 0 else hair.darkened(0.12))
	for k in 4:
		_ball(head, "Hair", Vector3(0.10 - 0.012 * k, 0.13, 0.09), Vector3(0, 0.16 - 0.085 * k, -0.185 - 0.012 * k), hair)
	_cyl(head, "MetalTie", 0.050, 0.050, 0.045, Vector3(0, 0.205, -0.175), NationPartsC.C_IRON.lightened(0.15))


## 雙手大錘：鐵箍灰石錘頭、纏皮粗柄
static func weapon_c_ulfar(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "MaceTS__Haft", 0.030, 0.034, 1.20, Vector3(0, 0.22, 0), WOOD.darkened(0.3))
	for y in [-0.20, 0.08, 0.38]:
		_cyl(w, "MaceTS__Wrap", 0.040, 0.040, 0.14, Vector3(0, y, 0), LEATHER_D)
	_box(w, "MaceTS__Stone", Vector3(0.40, 0.21, 0.21), Vector3(0, 0.82, 0), Color(0.36, 0.38, 0.41))
	for x in [-0.165, 0.0, 0.165]:
		_box(w, "MaceTS__MetalBand", Vector3(0.045, 0.235, 0.235), Vector3(x, 0.82, 0), NationPartsC.C_IRON)
	_cyl(w, "MaceTS__MetalTop", 0.0, 0.035, 0.10, Vector3(0, 0.98, 0), NationPartsC.C_IRON)


# ---------------------------------------------------------------------------
# D 斯卡德海姆王國
# ---------------------------------------------------------------------------
## 國王烏洛克（三十出頭、最壯）：鉚釘鐵片皮甲、赤膊粗臂、灰褐毛肩、破邊的暗紅披風
static func armor_d_chief(root: Node3D) -> void:
	var fur := Color(0.29, 0.225, 0.165)
	_northern(root, {"body": NationPartsD.IRON_D.lightened(0.05), "body2": LEATHER_D, "tunic": LEATHER, "hem": fur, "trim": D_IRON, "arm": FACE, "arm_n": "FaceArm", "fore": LEATHER_D, "glove": FACE, "thigh": LEATHER_D, "shin": NationPartsD.IRON_D, "shin_n": "MetalGreave", "w": 1.32, "low": -0.42, "wide": 1.16})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_box(spine, "Strap", Vector3(0.065, 0.58, 0.46), Vector3(0, 0.20, 0), LEATHER, Vector3(0, 0, 36))
	_loft(hips, "BeltFur", [[0.16, 0.262, 0.226], [0.12, 0.285, 0.248], [0.08, 0.262, 0.226]], fur)
	for s in [1.0, -1.0]:
		_cyl(hips, "MetalRing", 0.042, 0.042, 0.02, Vector3(0.095 * s, 0.02, 0.256), D_IRON.lightened(0.1), Vector3(90, 0, 0))
	_long_cape(root, D_RED.darkened(0.28), fur, 1.14, 0.44)
	# 披風下緣破成長短不一的布條
	for k in 8:
		var a := lerpf(1.95, TAU - 1.95, k / 7.0)
		_box(_cape_low(root), "CapeTorn", Vector3(0.11, 0.10 + 0.05 * ((k * 5) % 3), 0.02), Vector3(sin(a) * 0.425, -0.52, cos(a) * 0.305 + 0.18), D_RED.darkened(0.34), Vector3(0, rad_to_deg(a), 0))
	_collar(root, fur.lightened(0.06), fur.darkened(0.25), Vector2(0.300, 0.215), 0.215, 0.455)
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.10, 0.130, 0.140], [-0.06, 0.168, 0.176], 3, D_IRON, NationPartsD.IRON_D)
		_cyl(spine, "MetalClasp", 0.055, 0.060, 0.03, Vector3(0.125 * side, 0.36, 0.300), D_IRON.lightened(0.08), Vector3(80, 10 * side, 0))
		var el := _j(root, "Elbow" + s)
		_loft(el, "Cuff", [[0.02, 0.092, 0.092], [-0.02, 0.118, 0.118], [-0.06, 0.092, 0.092]], fur)
		_loft(el, "MetalBracer", [[-0.07, 0.096, 0.096], [-0.20, 0.084, 0.084]], NationPartsD.IRON_D.lightened(0.05))
		_loft(_j(root, "Knee" + s), "BootFur", [[0.0, 0.11, 0.12], [-0.06, 0.150, 0.160], [-0.13, 0.12, 0.13]], fur)
	_box(hips, "TeamSash", Vector3(0.10, 0.30, 0.025), Vector3(0.0, -0.13, 0.272), TEAM, Vector3(-9, 0, 0))


## 往後梳的深棕長髮、濃鬍、一道斜過左眼的疤，額頭鑲鐵釘的寬皮箍
static func head_d_chief(root: Node3D) -> void:
	var hair := Color(0.17, 0.105, 0.07)
	var head := _face_m(root, hair, 1)
	_ball(head, "Beard", Vector3(0.23, 0.17, 0.15), Vector3(0, -0.005, 0.080), hair)
	_box(head, "Scar", Vector3(0.016, 0.14, 0.02), Vector3(0.066, 0.130, 0.134), D_RED, Vector3(0, 0, -18))
	_hair(head, hair, -0.12, 0.95)
	_ball(head, "Hair", Vector3(0.20, 0.14, 0.24), Vector3(0, 0.300, -0.04), hair)
	for s in [1.0, -1.0]:
		_braid(head, hair, Vector3(0.132 * s, 0.05, 0.035), Vector3(0.010 * s, -0.075, 0.024), 3, 0.070, D_IRON)
	_loft(head, "Strap", [[0.262, 0.143, 0.145, -0.006], [0.200, 0.149, 0.151, -0.006]], LEATHER_D)
	for k in 7:
		var a := lerpf(-1.3, 1.3, k / 6.0)
		_box(head, "MetalStud", Vector3(0.034, 0.040, 0.02), Vector3(sin(a) * 0.150, 0.231, cos(a) * 0.150 - 0.004), D_IRON.lightened(0.15), Vector3(0, rad_to_deg(a), 0))


## 背後斜插兩支短投矛、腰側兩把投擲斧（只是外觀；出手的投擲斧照武器表）
static func throwing_d_chief(root: Node3D) -> void:
	var q := ProceduralRigs._joint(_j(root, "Spine"), "JavelinCase", Vector3(-0.05, 0.16, -0.34))
	q.rotation_degrees = Vector3(0, 0, 38)
	for k in 2:
		_cyl(q, "Haft", 0.017, 0.017, 1.05, Vector3(0.055 * k, 0.12 + 0.06 * k, 0), WOOD)
		_cyl(q, "MetalTip", 0.004, 0.036, 0.19, Vector3(0.055 * k, 0.74 + 0.06 * k, 0), D_IRON.lightened(0.15))
	for s in [1.0, -1.0]:
		var h := ProceduralRigs._joint(_j(root, "Hips"), "HipAxe", Vector3(0.265 * s, 0.0, 0.10))
		h.rotation_degrees = Vector3(-14, 90, 0)
		_cyl(h, "Haft", 0.016, 0.016, 0.38, Vector3(0, -0.08, 0), WOOD)
		_slab(h, "MetalAxe", [[-0.01, 0.10], [0.10, 0.14], [0.13, 0.05], [0.10, -0.04], [-0.01, 0.02]], D_IRON.lightened(0.15), "blade", 0.0, 0.014)


## 雙手戰斧：一面寬大的下鉤斧刃、背面短鉤，粗柄纏皮
static func weapon_d_chief(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeTS__Haft", 0.030, 0.033, 1.30, Vector3(0, 0.27, 0), WOOD.darkened(0.2))
	for y in [-0.18, 0.10, 0.42]:
		_cyl(w, "AxeTS__Wrap", 0.039, 0.039, 0.15, Vector3(0, y, 0), LEATHER_D)
	_box(w, "AxeTS__MetalCheek", Vector3(0.14, 0.20, 0.09), Vector3(0.01, 0.79, 0), D_IRON)
	_slab(w, "AxeTS__MetalBlade", [[0.05, 0.87], [0.20, 0.96], [0.36, 1.08], [0.425, 0.80], [0.37, 0.44], [0.22, 0.60], [0.05, 0.71]], BLADE, "blade", 0.0, 0.026)
	_slab(w, "AxeTS__MetalBack", [[-0.05, 0.86], [-0.17, 0.93], [-0.25, 0.98], [-0.225, 0.80], [-0.24, 0.66], [-0.05, 0.72]], D_IRON.lightened(0.1), "blade", 0.0, 0.024)
	_cyl(w, "AxeTS__MetalButt", 0.040, 0.040, 0.06, Vector3(0, -0.39, 0), D_IRON)


## 拉格恩（機動騎隊）：鎖甲、赭黃長衣、黑羽披肩與黑長披風
static func armor_d_ragn(root: Node3D) -> void:
	_northern(root, {"body": MAIL, "tunic": NationPartsD.OCHRE, "hem": RAVEN, "fore": D_IRON, "fore_n": "MetalBracer", "shin": LEATHER, "w": 1.12, "low": -0.34, "wide": 1.0})
	_long_cape(root, RAVEN, D_RED, 1.02, 0.40)
	_feathers(root, RAVEN.lightened(0.04), Color(0.16, 0.13, 0.13))
	_marks(root, 0.22)


## 鎏金眼罩盔、盔頂前後一道高鬃、紅鬍
static func helm_d_ragn(root: Node3D) -> void:
	var head := NationPartsD._face(root, HAIR_RED, 2)
	_loft(head, "MetalDome", [[0.41, 0.02, 0.02], [0.375, 0.090, 0.094], [0.28, 0.150, 0.156], [0.205, 0.162, 0.168]], D_IRON)
	_loft(head, "MetalBrow", [[0.255, 0.163, 0.169], [0.200, 0.171, 0.177]], OLD_GOLD)
	for s in [1.0, -1.0]:
		_loft(head, "MetalSpectacle", [[0.205, 0.168, 0.176], [0.180, 0.168, 0.176]], OLD_GOLD, Vector2(minf(0.05 * s, 0.75 * s), maxf(0.05 * s, 0.75 * s)), 5)
		_loft(head, "MetalSpectacle", [[0.110, 0.158, 0.166], [0.085, 0.156, 0.164]], OLD_GOLD, Vector2(minf(0.05 * s, 0.75 * s), maxf(0.05 * s, 0.75 * s)), 5)
	_box(head, "MetalNasal", Vector3(0.040, 0.16, 0.03), Vector3(0, 0.140, 0.172), OLD_GOLD)
	# 黑色硬鬃：由前額到後頸
	for k in 9:
		var a := lerpf(-0.75, 2.05, k / 8.0)
		_ball(head, "Crest", Vector3(0.055, 0.15, 0.10), Vector3(0, 0.215 + 0.255 * cos(a), -0.245 * sin(a)), RAVEN.lightened(0.03) if k % 2 == 0 else D_RED, Vector3(-rad_to_deg(a), 0, 0))
	_loft(head, "TeamBand", [[0.300, 0.143, 0.149], [0.262, 0.160, 0.166]], TEAM)


## 布蘭卡（北堡女戰士）：皮帶鎖甲裙、露臂、單肩灰狼皮
static func armor_d_branka(root: Node3D) -> void:
	_northern(root, {"body": MAIL, "tunic": D_RED, "hem": D_OCHRE.darkened(0.25), "arm": FACE_F, "arm_n": "FaceArm", "fore": LEATHER, "glove": LEATHER_D, "thigh": NationPartsD.HEMP_D, "shin": LEATHER, "w": 1.06, "low": -0.36, "wide": 0.94})
	NationPartsD._wraps(root, NationPartsD.HEMP)
	var spine := _j(root, "Spine")
	_box(spine, "Strap", Vector3(0.06, 0.54, 0.37), Vector3(0, 0.21, 0), LEATHER, Vector3(0, 0, 34))
	_long_pelt(root, NationPartsD.WOLF, NationPartsD.WOLF_D, 0.96, 0.34)
	for q in [[0.23, 0.45, 0.0, 0.25], [0.15, 0.46, 0.11, 0.19], [0.18, 0.45, -0.13, 0.23], [0.30, 0.39, 0.03, 0.20], [-0.05, 0.46, -0.17, 0.20], [-0.19, 0.46, -0.07, 0.17]]:
		_ball(spine, "Pelt", Vector3(q[3], q[3] * 0.85, q[3]), Vector3(q[0], q[1], q[2]), NationPartsD.WOLF if q[2] > -0.05 else NationPartsD.WOLF_D)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "MetalArmring", [[0.10, 0.078, 0.078], [0.060, 0.076, 0.076]], OLD_GOLD)
	_box(_j(root, "Hips"), "TeamSash", Vector3(0.09, 0.28, 0.025), Vector3(0.15, -0.09, 0.215), TEAM, Vector3(-9, 24, 3))


## 紅色蓬亂長髮、臉上兩道暗紅戰紋、額頭皮帶
static func head_d_branka(root: Node3D) -> void:
	var head := _face_w(root, HAIR_RED)
	_hair(head, HAIR_RED, -0.05, 0.98)
	for q in [[0.13, 0.20, -0.02, 0.15], [-0.13, 0.20, -0.02, 0.15], [0.155, 0.06, -0.02, 0.16], [-0.155, 0.06, -0.02, 0.16], [0.15, -0.08, 0.02, 0.15], [-0.15, -0.08, 0.02, 0.15],
			[0.0, 0.30, -0.05, 0.21], [0.08, 0.12, -0.13, 0.19], [-0.08, 0.12, -0.13, 0.19], [0.0, -0.04, -0.16, 0.24], [0.09, -0.17, -0.17, 0.19], [-0.09, -0.17, -0.17, 0.19], [0.0, -0.27, -0.19, 0.17]]:
		_ball(head, "Hair", Vector3(q[3], q[3] * 1.15, q[3] * 0.9), Vector3(q[0], q[1], q[2]), HAIR_RED if q[0] >= 0.0 else HAIR_RED.darkened(0.15))
	_loft(head, "Strap", [[0.238, 0.138, 0.139, -0.008], [0.205, 0.142, 0.143, -0.008]], LEATHER_D, Vector2(-1.3, 1.3), 8)
	_box(head, "Warpaint", Vector3(0.20, 0.030, 0.02), Vector3(0, 0.100, 0.124), D_RED)


## 戈爾姆（西堡老將）：鎏金鐵甲片、赭黃長披風、厚重肩皮
static func armor_d_gorm(root: Node3D) -> void:
	_northern(root, {"body": OLD_GOLD.darkened(0.18), "body2": NationPartsD.IRON_D, "tunic": NationPartsD.RED_D, "hem": D_BONE.darkened(0.25), "fore": D_IRON, "fore_n": "MetalBracer", "shin": D_IRON, "shin_n": "MetalGreave", "w": 1.20, "low": -0.46, "wide": 1.10})
	_long_cape(root, NationPartsD.OCHRE, NationPartsD.RED_D, 1.14, 0.50)
	_collar(root, D_PELT, D_PELT_D, Vector2(0.275, 0.205), 0.18, 0.45)
	for s in ["L", "R"]:
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.23, 0.18, 0.24), Vector3(0, 0.02, 0.03), OLD_GOLD)
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.02, 0.140, 0.146], [-0.19, 0.134, 0.140], 3, OLD_GOLD.darkened(0.18), NationPartsD.IRON_D)
	_marks(root, 0.24)


## 白長鬍、獨眼皮眼罩、鐵箍圓盔不遮臉
static func head_d_gorm(root: Node3D) -> void:
	var head := _face_m(root, HAIR_WHITE, 2)
	_ball(head, "Beard", Vector3(0.16, 0.30, 0.11), Vector3(0, -0.22, 0.135), HAIR_WHITE)
	_cyl(head, "MetalTie", 0.052, 0.052, 0.04, Vector3(0, -0.24, 0.140), OLD_GOLD)
	_hair(head, HAIR_WHITE, -0.12, 0.95)
	_box(head, "Strap", Vector3(0.075, 0.065, 0.03), Vector3(0.056, 0.142, 0.130), DARK)
	_box(head, "Strap", Vector3(0.24, 0.022, 0.03), Vector3(0, 0.178, 0.120), DARK, Vector3(0, 0, 14))
	_loft(head, "MetalDome", [[0.385, 0.02, 0.02], [0.355, 0.090, 0.094], [0.28, 0.146, 0.151], [0.225, 0.155, 0.160]], D_IRON)
	_loft(head, "MetalBrow", [[0.262, 0.155, 0.160], [0.215, 0.163, 0.168]], OLD_GOLD)
	_cyl(head, "MetalSpike", 0.004, 0.036, 0.13, Vector3(0, 0.43, 0), OLD_GOLD)


## 希格麗德（有民望的女領主，親自帶兵）：鐵片札甲配鎖甲裙，深藍長衣、暗紅襯邊，厚棕毛披肩用兩枚銅扣別住
static func armor_d_sigrid(root: Node3D) -> void:
	var fur := Color(0.30, 0.225, 0.155)
	var blue := Color(0.12, 0.17, 0.27)
	_northern(root, {"body": D_IRON, "body2": NationPartsD.IRON_D, "tunic": blue, "hem": D_RED.darkened(0.25), "trim": OLD_GOLD, "arm": MAIL, "fore": D_IRON, "fore_n": "MetalBracer", "thigh": LEATHER_D, "shin": LEATHER, "w": 1.06, "low": -0.42, "wide": 0.97})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_loft(hips, "Mail", [[0.03, 0.222, 0.190], [-0.28, 0.284, 0.254]], MAIL)
	# 胸前一排皮扣
	for k in 4:
		_box(spine, "Toggle", Vector3(0.075, 0.022, 0.02), Vector3(0, 0.11 + 0.075 * k, 0.200 - 0.010 * k), LEATHER)
	_long_cape(root, D_RED.darkened(0.42), fur, 0.98, 0.44)
	_collar(root, fur.lightened(0.05), fur.darkened(0.28), Vector2(0.262, 0.19), 0.175, 0.400)
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalClasp", 0.052, 0.056, 0.03, Vector3(0.120 * s, 0.365, 0.245), OLD_GOLD, Vector3(78, 12 * s, 0))
	for k in 5:
		_ball(spine, "MetalChain", Vector3(0.030, 0.030, 0.025), Vector3(-0.08 + 0.04 * k, 0.335 + 0.006 * (k - 2) * (k - 2), 0.262), STEEL_D)
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.02, 0.112, 0.122], [-0.16, 0.124, 0.134], 2, D_IRON, NationPartsD.IRON_D)
		_loft(_j(root, "Elbow" + s), "Cuff", [[0.09, 0.086, 0.086], [0.02, 0.090, 0.090]], blue)
		_loft(_j(root, "Knee" + s), "BootFur", [[0.0, 0.10, 0.11], [-0.06, 0.135, 0.145], [-0.14, 0.11, 0.12]], fur)
	_scabbard(root, LEATHER, OLD_GOLD)
	_marks(root, 0.255)


## 圓盾：鐵灰、暗紅相間六格，三個方向各兩道往外的骨白折角，繞鐵臍一圈六角（自訂的幾何紋，三等分不會看成十字）
static func shield_d_sigrid(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.37, D_IRON, NationPartsD.IRON_D)
	for k in 3:
		var a := TAU * k / 3.0 + PI * 0.5
		_slab(mt, "Face", NationPartsD._sector(0.328, a - PI / 6.0, a + PI / 6.0), D_RED.darkened(0.15), "shield", 0.070, 0.012)
	var bone := NationPartsD.D_BONE.darkened(0.12)
	for k in 3:
		var m := ProceduralRigs._joint(mt, "RuneMount", Vector3(0, 0, -0.02))
		m.rotation_degrees = Vector3(120.0 * k + 90.0, 0, 0)
		for s in [1.0, -1.0]:
			for r in [0.265, 0.205]:
				_box(m, "Chevron", Vector3(0.016, 0.125, 0.030), Vector3(0.088, 0.042 * s, r), bone, Vector3(36 * s, 0, 0))
	for k in 6:
		var h := ProceduralRigs._joint(mt, "RingMount", Vector3(0, 0, -0.02))
		h.rotation_degrees = Vector3(60.0 * k, 0, 0)
		_box(h, "Ring", Vector3(0.016, 0.155, 0.024), Vector3(0.088, 0, 0.130), bone)
	_slab(mt, "MetalBoss", _oval(0.085, 0.085, -0.02), D_IRON.lightened(0.08), "shield", 0.094, 0.060)
	_box(mt, "TeamBand", Vector3(0.025, 0.24, 0.075), Vector3(0.098, 0, 0.165), TEAM)


## 不戴盔：金髮往後編、一條長辮垂到胸前，額上一圈刻紋皮箍
static func head_d_sigrid(root: Node3D) -> void:
	var gold := Color(0.56, 0.42, 0.22)
	var head := _face_w(root, gold)
	_hair(head, gold, -0.02, 1.02)
	# 頭頂一道隆起的編髮，接到腦後的髻
	for k in 6:
		_ball(head, "Hair", Vector3(0.105, 0.070, 0.085), Vector3(0, 0.300 - 0.0066 * k * k, 0.045 - 0.045 * k), gold if k % 2 == 0 else gold.darkened(0.18))
	_ball(head, "Hair", Vector3(0.15, 0.17, 0.12), Vector3(0, 0.12, -0.175), gold.darkened(0.1))
	_loft(head, "Strap", [[0.240, 0.140, 0.141, -0.008], [0.196, 0.145, 0.146, -0.008]], LEATHER_D)
	for k in 5:
		var a := lerpf(-0.9, 0.9, k / 4.0)
		_box(head, "MetalStud", Vector3(0.026, 0.022, 0.02), Vector3(sin(a) * 0.145, 0.220, cos(a) * 0.146 - 0.008), OLD_GOLD, Vector3(0, rad_to_deg(a), 45))
	# 長辮掛在上身：跟著頭的話，抬頭時會整條翹起來
	_braid(_j(root, "Spine"), gold, Vector3(0.105, 0.525, 0.215), Vector3(0.0, -0.075, 0.016), 6, 0.100, OLD_GOLD)


## 哈爾瓦（長灣港的老船長）：藍灰油布長大衣、海豹皮披肩、一捆纜繩斜背，深藍長披風
static func armor_d_harvar(root: Node3D) -> void:
	var seal := Color(0.25, 0.27, 0.30)
	_northern(root, {"body": NationPartsD.IRON_D.lightened(0.04), "tunic": SEA, "hem": D_BONE.darkened(0.35), "trim": OLD_GOLD, "arm": SEA.darkened(0.15), "arm_n": "Upper", "fore": LEATHER, "thigh": NationPartsD.HEMP_D, "shin": LEATHER_D, "w": 1.12, "low": -0.52, "wide": 1.02})
	var spine := _j(root, "Spine")
	# 敞開的大衣前襟
	for s in [1.0, -1.0]:
		_loft(spine, "Coat", [[0.46, 0.215, 0.165], [0.24, 0.240, 0.200], [0.0, 0.226, 0.194]], SEA, Vector2(minf(0.55 * s, 1.9 * s), maxf(0.55 * s, 1.9 * s)), 7)
	_long_cape(root, SEA.darkened(0.30), seal, 1.02, 0.42)
	_collar(root, seal.lightened(0.06), seal.darkened(0.2), Vector2(0.265, 0.195), 0.165, 0.41)
	# 纜繩：斜背一圈，左腰再垂一捆
	for k in 9:
		var t := k / 8.0
		_ball(spine, "Rope", Vector3(0.062, 0.062, 0.055), Vector3(lerpf(-0.16, 0.17, t), lerpf(0.40, 0.06, t), 0.215 + 0.022 * sin(PI * t)), NationPartsD.HEMP if k % 2 == 0 else NationPartsD.HEMP_D)
	for k in 10:
		var a := TAU * k / 10.0
		_ball(_j(root, "Hips"), "Rope", Vector3(0.055, 0.055, 0.055), Vector3(0.262, -0.06 + cos(a) * 0.095, 0.06 + sin(a) * 0.075), NationPartsD.HEMP if k % 2 == 0 else NationPartsD.HEMP_D)
	_marks(root, 0.235)


## 紅褐頭巾在腦後打結、灰金大鬍編成一股、金耳環
static func head_d_harvar(root: Node3D) -> void:
	var hair := Color(0.42, 0.35, 0.25)
	var head := _face_m(root, hair, 1, FACE.darkened(0.12))
	_ball(head, "Beard", Vector3(0.23, 0.19, 0.15), Vector3(0, -0.02, 0.085), hair)
	_braid(head, hair, Vector3(0, -0.11, 0.125), Vector3(0, -0.062, 0.010), 3, 0.090, OLD_GOLD)
	_hair(head, hair, -0.04, 1.10)
	_loft(head, "Bandana", [[0.330, 0.01, 0.01, -0.01], [0.300, 0.102, 0.106, -0.01], [0.215, 0.147, 0.148, -0.012], [0.190, 0.150, 0.151, -0.012]], RUST)
	_ball(head, "Bandana", Vector3(0.085, 0.075, 0.07), Vector3(0.02, 0.205, -0.165), RUST.darkened(0.15))
	for s in [1.0, -1.0]:
		_box(head, "Bandana", Vector3(0.050, 0.17, 0.018), Vector3(0.02 + 0.035 * s, 0.105, -0.185), RUST.darkened(0.15), Vector3(10, 0, 14 * s))
		_ball(head, "MetalRing", Vector3(0.030, 0.050, 0.035), Vector3(0.143 * s, 0.075, 0.015), GOLD)


## 小圓盾：海藍底、骨白船帆一面，外圈纜繩
static func shield_d_harvar(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.29, NationPartsD.HEMP_D, SEA, "Rim")
	_slab(mt, "Sail", [[-0.02, 0.10], [-0.02, -0.12], [-0.17, -0.10]], D_BONE.darkened(0.10), "shield", 0.078, 0.012)
	_slab(mt, "Sail", [[0.01, 0.13], [0.15, -0.12], [0.01, -0.12]], D_BONE.darkened(0.10), "shield", 0.078, 0.012)
	_box(mt, "Hull", Vector3(0.018, 0.30, 0.045), Vector3(0.084, 0, -0.165), WOOD)
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.07), Vector3(0.088, 0, 0.17), TEAM)


## 托克爾（專打山道突襲的年輕酋長）：鎖甲配皮甲、麻黃長衣，深褐野豬皮，投矛斜背
static func armor_d_torkel(root: Node3D) -> void:
	var boar := Color(0.20, 0.135, 0.095)
	_northern(root, {"body": MAIL, "tunic": NationPartsD.HEMP, "hem": NationPartsD.RED_D, "trim": D_BONE.darkened(0.15), "fore": LEATHER, "thigh": NationPartsD.HEMP_D, "shin": LEATHER, "w": 1.10, "low": -0.34, "wide": 1.0})
	NationPartsD._wraps(root, NationPartsD.HEMP_D)
	var spine := _j(root, "Spine")
	_loft(spine, "Vest", [[0.44, 0.218, 0.170], [0.27, 0.232, 0.196], [0.02, 0.212, 0.182]], LEATHER_D)
	for y in [0.34, 0.24, 0.14]:
		_box(spine, "MetalStud", Vector3(0.16, 0.022, 0.03), Vector3(0, y, 0.196), D_IRON)
	_long_pelt(root, boar, boar.darkened(0.3), 0.98, 0.30)
	_collar(root, boar.lightened(0.05), boar.darkened(0.25), Vector2(0.250, 0.190), 0.165, 0.45)
	for s in [1.0, -1.0]:
		_cyl(spine, "Tusk", 0.004, 0.022, 0.13, Vector3(0.060 * s, 0.415, 0.235), D_BONE, Vector3(0, 0, 68 * s))
	_marks(root, 0.22)


## 鐵盔頂上一排野豬硬鬃、兩側往上彎的獠牙，紅棕短鬍
static func helm_d_torkel(root: Node3D) -> void:
	var hair := Color(0.33, 0.17, 0.09)
	var head := _face_m(root, hair, 1)
	_hair(head, hair, -0.06)
	_loft(head, "MetalDome", [[0.40, 0.02, 0.02], [0.370, 0.086, 0.090], [0.28, 0.148, 0.153], [0.210, 0.160, 0.165]], D_IRON)
	_loft(head, "MetalBrow", [[0.255, 0.161, 0.167], [0.205, 0.169, 0.175]], NationPartsD.IRON_D)
	_box(head, "MetalNasal", Vector3(0.040, 0.13, 0.03), Vector3(0, 0.165, 0.170), NationPartsD.IRON_D)
	for k in 8:
		var a := lerpf(-0.80, 1.55, k / 7.0)
		_ball(head, "Bristle", Vector3(0.050, 0.13, 0.085), Vector3(0, 0.215 + 0.215 * cos(a), -0.200 * sin(a)), Color(0.20, 0.135, 0.095) if k % 2 == 0 else Color(0.31, 0.21, 0.14), Vector3(-rad_to_deg(a), 0, 0))
	for s in [1.0, -1.0]:
		for k in 3:
			_ball(head, "Tusk", Vector3(0.050 - 0.011 * k, 0.080, 0.050 - 0.011 * k), Vector3((0.150 + 0.020 * k) * s, 0.205 + 0.055 * k, 0.105 + 0.030 * k - 0.010 * k * k), D_BONE)
	_loft(head, "TeamBand", [[0.305, 0.140, 0.145], [0.265, 0.157, 0.162]], TEAM)


## 大圓盾：赭黃底、上下兩道暗紅，中間一對骨白獠牙
static func shield_d_torkel(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.36, D_IRON, NationPartsD.OCHRE.darkened(0.10), "MetalRim")
	for z in [0.16, -0.24]:
		_box(mt, "Stripe", Vector3(0.016, 0.50, 0.075), Vector3(0.080, 0, z), NationPartsD.RED_D)
	for m in [1.0, -1.0]:
		_slab(mt, "Tusk", [[0.045 * m, -0.13], [0.125 * m, -0.115], [0.195 * m, -0.02], [0.205 * m, 0.085], [0.140 * m, -0.015]], D_BONE, "shield", 0.090, 0.016)
	_box(mt, "TeamBand", Vector3(0.025, 0.34, 0.07), Vector3(0.096, 0, 0.245), TEAM)


# ---------------------------------------------------------------------------
# E 艾森哈特王國
# ---------------------------------------------------------------------------
## 國王奧托卡（仁厚的守護者）：線條乾淨的黑灰板甲、細銀邊，短披風到膝上，沒有毛領
static func armor_e_king(root: Node3D) -> void:
	_plate(root, {"c": E_IRON_L, "cd": E_IRON, "trim": E_SILVER, "cloth": E_CLOTH, "hem": E_SILVER, "skirt": -0.34, "w": 1.10, "pad": 1.06})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_box(spine, "MetalKeel", Vector3(0.030, 0.34, 0.04), Vector3(0, 0.24, 0.196), E_SILVER, Vector3(-6, 0, 0))
	_lames(hips, "MetalFauld", [0.10, 0.212, 0.184], [-0.20, 0.272, 0.240], 4, E_IRON_L, E_IRON)
	_loft(hips, "Belt", [[0.13, 0.220, 0.190], [0.05, 0.226, 0.196]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.09, 0.08, 0.03), Vector3(0, 0.09, 0.204), E_SILVER)
	_loft(spine, "MetalGorget", [[0.58, 0.125, 0.122], [0.48, 0.190, 0.158]], E_IRON)
	_loft(spine, "MetalGorgetRim", [[0.592, 0.129, 0.126], [0.560, 0.127, 0.124]], E_SILVER)
	_long_cape(root, Color(0.215, 0.22, 0.24), E_SILVER, 0.98, 0.28)
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalClasp", 0.042, 0.046, 0.03, Vector3(0.155 * s, 0.430, 0.150), E_SILVER, Vector3(70, 20 * s, 0))
	_marks(root)


## 背上的重弩：弩臂朝上橫在肩後，從背後和側面都看得到（只是外觀，這一版還不能射）
static func xbow_back(root: Node3D) -> void:
	var q := ProceduralRigs._joint(_j(root, "Spine"), "XbowBack", Vector3(0.0, 0.18, -0.335))
	q.rotation_degrees = Vector3(0, 0, -24)
	_box(q, "Stock", Vector3(0.075, 0.80, 0.075), Vector3(0, 0, 0), WOOD.darkened(0.15))
	for y in [-0.22, 0.10]:
		_box(q, "MetalBand", Vector3(0.090, 0.05, 0.090), Vector3(0, y, 0), E_SILVER)
	for s in [1.0, -1.0]:
		_box(q, "MetalProd", Vector3(0.36, 0.050, 0.050), Vector3(0.175 * s, 0.295, 0), NationPartsE.E_STEEL_D, Vector3(0, 0, -15 * s))
	_box(q, "String", Vector3(0.66, 0.016, 0.016), Vector3(0, 0.215, 0), Color(0.62, 0.62, 0.60))
	_box(q, "MetalStirrup", Vector3(0.16, 0.035, 0.035), Vector3(0, 0.44, 0), NationPartsE.E_STEEL_D)


## 黑鐵盾、銀邊銀城堡
static func shield_e_king(root: Node3D) -> void:
	var mt := _heater(root, E_SILVER, E_IRON_D, 1.04)
	for q in [[0.0, 0.085, 0.24, -0.075], [0.105, 0.070, 0.15, -0.120], [-0.105, 0.070, 0.15, -0.120]]:
		_box(mt, "MetalTower", Vector3(0.022, q[1], q[2]), Vector3(0.092, q[0], q[3]), E_SILVER)
		for k in [-1.0, 1.0]:
			_box(mt, "MetalTower", Vector3(0.022, 0.030, 0.042), Vector3(0.092, q[0] + 0.030 * k, q[3] + q[2] * 0.5 + 0.018), E_SILVER)
	_box(mt, "MetalTower", Vector3(0.022, 0.26, 0.075), Vector3(0.090, 0, -0.155), E_SILVER)
	_box(mt, "Gate", Vector3(0.022, 0.050, 0.075), Vector3(0.106, 0, -0.158), E_IRON_D)


## 深色短髮、短鬍（眼神平和，眉毛不壓低），一圈低矮的深鋼冠
static func head_e_king(root: Node3D) -> void:
	var hair := Color(0.15, 0.125, 0.115)
	var head := _face_m(root, hair, 1)
	_hair(head, hair, 0.0, 1.0)
	_crown(head, 0.215, Vector2(0.151, 0.153), E_SILVER, 6, 0.070, 1.6, 0.060, 0.058)
	_loft(head, "MetalCrownRim", [[0.235, 0.156, 0.158], [0.208, 0.156, 0.158]], E_IRON)


## 瑪蒂爾德女伯爵：修身黑鐵板甲、銀邊，淺銀灰長披風
static func armor_e_matilda(root: Node3D) -> void:
	_plate(root, {"c": E_IRON_L, "cd": E_IRON, "trim": E_SILVER, "cloth": E_CLOTH, "hem": E_SILVER, "skirt": -0.40, "w": 1.0, "pad": 0.98})
	var spine := _j(root, "Spine")
	_box(spine, "MetalKeel", Vector3(0.035, 0.32, 0.04), Vector3(0, 0.24, 0.192), E_SILVER, Vector3(-6, 0, 0))
	_loft(spine, "MetalGorget", [[0.60, 0.120, 0.118], [0.49, 0.185, 0.155]], E_IRON)
	_loft(spine, "MetalGorgetRim", [[0.615, 0.124, 0.122], [0.585, 0.122, 0.120]], E_SILVER)
	_long_cape(root, Color(0.36, 0.38, 0.42), E_IRON_D, 1.0, 0.52)
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalClasp", 0.040, 0.045, 0.03, Vector3(0.155 * s, 0.430, 0.142), E_SILVER, Vector3(70, 20 * s, 0))
	_marks(root)


## 灰金色盤髮、銀額冠，沒戴盔
static func head_e_matilda(root: Node3D) -> void:
	var hair := Color(0.42, 0.36, 0.28)
	var head := _face_w(root, hair)
	_hair(head, hair, 0.05)
	for k in 9:
		var a := TAU * k / 9.0
		_ball(head, "Hair", Vector3(0.085, 0.075, 0.085), Vector3(sin(a) * 0.105, 0.285, cos(a) * 0.105 - 0.03), hair if k % 2 == 0 else hair.darkened(0.2))
	_ball(head, "Hair", Vector3(0.14, 0.14, 0.12), Vector3(0, 0.17, -0.165), hair)
	_loft(head, "MetalCirclet", [[0.245, 0.140, 0.141, -0.008], [0.212, 0.144, 0.145, -0.008]], E_SILVER.lightened(0.15))
	_slab(head, "MetalCrownTip", [[-0.035, 0.23], [0.035, 0.23], [0.0, 0.36]], E_SILVER.lightened(0.15), "blade", 0.128, 0.014)


## 銀底黑城塔的騎兵盾
static func shield_e_matilda(root: Node3D) -> void:
	var mt := _heater(root, E_IRON_D, E_SILVER.darkened(0.12), 0.96)
	_box(mt, "Tower", Vector3(0.022, 0.13, 0.20), Vector3(0.088, 0, -0.10), E_IRON_D)
	for y in [-0.075, 0.0, 0.075]:
		_box(mt, "Tower", Vector3(0.022, 0.048, 0.065), Vector3(0.088, y, 0.025), E_IRON_D)


## 康拉德伯爵（國王的堂弟，王族裡少數好戰的）：五國最厚的步行板甲、層疊大肩甲，炭灰短披風，胸前一條粗鐵鍊
static func armor_e_konrad(root: Node3D) -> void:
	_plate(root, {"c": E_IRON_L, "cd": E_IRON_D, "trim": E_SILVER.darkened(0.18), "cloth": E_IRON_D, "hem": E_SILVER.darkened(0.25), "skirt": -0.36, "w": 1.20, "pad": 1.16, "knee": true})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_lames(hips, "MetalFauld", [0.10, 0.222, 0.194], [-0.26, 0.300, 0.266], 5, E_IRON_L, E_IRON)
	_loft(hips, "Belt", [[0.13, 0.230, 0.200], [0.05, 0.236, 0.206]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.11, 0.09, 0.03), Vector3(0, 0.09, 0.212), E_SILVER)
	_loft(spine, "MetalGorget", [[0.545, 0.135, 0.130], [0.47, 0.205, 0.170]], E_IRON)
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalLame", [0.02, 0.168, 0.176], [-0.20, 0.140, 0.146], 3, E_IRON_L, E_IRON)
	for k in 7:
		var a := lerpf(-0.95, 0.95, k / 6.0)
		_ball(spine, "MetalChain", Vector3(0.052, 0.040, 0.030), Vector3(sin(a) * 0.185, 0.37 - 0.075 * cos(a), 0.215 - 0.030 * absf(a)), E_SILVER, Vector3(0, 0, 30.0 * signf(a)))
	_long_cape(root, Color(0.135, 0.135, 0.145), E_SILVER.darkened(0.25), 1.10, 0.18)
	_marks(root, 0.225)


## 露臉的護頰鐵盔、一道高銀脊，深灰短鬍、左頰一道舊疤
static func helm_e_konrad(root: Node3D) -> void:
	var hair := Color(0.15, 0.14, 0.14)
	var head := _face_m(root, hair, 1)
	_box(head, "Scar", Vector3(0.012, 0.085, 0.02), Vector3(0.088, 0.100, 0.108), Color(0.50, 0.27, 0.21), Vector3(0, 20, 12))
	_loft(head, "MetalDome", [[0.405, 0.03, 0.03], [0.375, 0.095, 0.100], [0.29, 0.152, 0.158], [0.200, 0.166, 0.171]], E_IRON_L)
	_loft(head, "MetalBrow", [[0.245, 0.166, 0.172], [0.195, 0.174, 0.182]], E_SILVER.darkened(0.12))
	_loft(head, "MetalCheek", [[0.205, 0.168, 0.172], [0.02, 0.160, 0.160], [-0.02, 0.172, 0.166]], E_IRON, Vector2(0.92, TAU - 0.92))
	_loft(head, "MetalRidge", [[0.445, 0.014, 0.075], [0.395, 0.018, 0.115], [0.27, 0.020, 0.178]], E_SILVER.darkened(0.12))
	_loft(head, "TeamBand", [[0.300, 0.150, 0.156], [0.262, 0.162, 0.168]], TEAM)


