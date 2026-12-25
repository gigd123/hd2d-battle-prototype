class_name LordParts2
extends NationRigs
## 第二批領主（2026-12-25）：駐守第二批城鎮與城堡（A、B 各 7 位，C、D 各 5 位）。格式同 lord_parts.gd，共用零件直接借 LordParts。
## 全部是依各國風格與據點主題自訂的暫定設計，沒有參考圖，也沒有參考特定人物或作品。每人從駐地取一種顏色與一件物件。
## A、B 國沒有女性領主；C 國只有雪境部落可以有女性領主；D 國不限（Leo 2026-12-25）。

const P := preload("res://tools/sprite_baker/lord_parts.gd")

const SETS := {
	# A 騎士王國
	"v_a_marcel": ["armor_a_marcel", "head_a_marcel", "a_:quiver_bolts", "a_:weapon_sword"],
	"v_a_gerwin": ["armor_a_gerwin", "head_a_gerwin", "shield_a_gerwin", "weapon_a_gerwin", "a_:lance_plain"],
	"v_a_rupert": ["armor_a_rupert", "helm_a_rupert", "shield_a_rupert", "a_:weapon_sword"],
	"v_a_beaumont": ["armor_a_beaumont", "head_a_beaumont", "shield_a_beaumont", "a_:weapon_sword", "a_:lance_plain"],
	"v_a_deane": ["armor_a_deane", "helm_a_deane", "shield_a_deane", "a_:weapon_sword", "a_:lance_pennon"],
	"v_a_ashlin": ["armor_a_ashlin", "head_a_ashlin", "quiver_a_ashlin", "a_:weapon_sword"],
	"v_a_oswin": ["armor_a_oswin", "head_a_oswin", "shield_a_oswin", "weapon_a_oswin"],
	# B 東方帝國
	"v_b_suheng": ["armor_b_suheng", "head_b_suheng", "b_:quiver_hip", "b_:shield_lacquer", "b_:weapon_hengdao"],
	"v_b_fang": ["armor_b_fang", "head_b_fang", "b_:quiver_bolts", "b_:shield_lacquer", "b_:weapon_hengdao"],
	"v_b_hanlie": ["armor_b_hanlie", "helm_b_hanlie", "shield_b_hanlie", "weapon_b_hanlie"],
	"v_b_zhou": ["armor_b_zhou", "head_b_zhou", "shield_b_zhou", "b_:weapon_shoudao"],
	"v_b_huoyuan": ["armor_b_huoyuan", "head_b_huoyuan", "b_:shield_lacquer", "b_:weapon_hengdao_cav"],
	"v_b_pei": ["armor_b_pei", "helm_b_pei", "shield_b_pei", "b_:weapon_hengdao_cav", "b_:lance_shuo"],
	"v_b_xue": ["armor_b_xue", "helm_b_xue"],
	# C 雪國
	"v_c_usha": ["body_female", "armor_c_usha", "head_c_usha", "c_:quiver_hide"],
	"v_c_adalbert": ["armor_c_adalbert", "helm_c_adalbert", "shield_c_adalbert", "c_:weapon_silver_sword", "c_:lance_ice"],
	"v_c_torben": ["armor_c_torben", "head_c_torben", "shield_c_torben", "c_:weapon_silver_sword"],
	"v_c_naima": ["body_female", "armor_c_naima", "head_c_naima", "shield_c_naima", "weapon_c_naima"],
	"v_c_jorg": ["armor_c_jorg", "head_c_jorg", "c_:quiver_hide", "c_:weapon_short_sword"],
	# D 重步兵王國
	"v_d_halstein": ["armor_d_halstein", "head_d_halstein", "shield_d_halstein", "d_:weapon_bearded_axe"],
	"v_d_ingvi": ["body_female", "armor_d_ingvi", "head_d_ingvi", "shield_d_ingvi", "d_:weapon_viking_sword"],
	"v_d_eskil": ["armor_d_eskil", "helm_d_eskil", "weapon_d_eskil"],
	"v_d_gudmund": ["armor_d_gudmund", "head_d_gudmund", "shield_d_gudmund", "d_:weapon_viking_sword"],
	"v_d_runa": ["body_female", "armor_d_runa", "head_d_runa", "shield_d_runa", "d_:quiver_red", "d_:weapon_viking_sword"],
}
const KEEP_PARTS := {"v_a_marcel": ["Xbow_"], "v_a_ashlin": ["Bow_"], "v_b_suheng": ["Bow_"], "v_b_fang": ["Xbow_"], "v_b_xue": ["Modao_"], "v_c_usha": C_BOW_KEEP, "v_c_jorg": ["Bow_"], "v_d_runa": ["Bow_"]}

# 領主自己的顏色
const NAVY := Color(0.075, 0.12, 0.22)         # 馬塞爾（白帆港）
const SLATE := Color(0.20, 0.215, 0.235)       # 葛爾文（銀脈城）
const MOAT := Color(0.09, 0.19, 0.24)          # 魯珀特（環水堡）
const WINE := Color(0.29, 0.045, 0.13)         # 博蒙（葡藤堡）
const VINE := Color(0.16, 0.24, 0.09)
const ROAD := Color(0.47, 0.36, 0.22)          # 狄恩（四道堡）
const PINE := Color(0.085, 0.17, 0.12)         # 艾許林（懸瀑堡）
const STORM := Color(0.27, 0.31, 0.35)         # 奧斯溫（望潮堡）
const RICE := Color(0.22, 0.30, 0.14)          # 蘇衡（梯田）
const STRAW := Color(0.55, 0.43, 0.20)
const INDIGO := Color(0.09, 0.12, 0.25)        # 方仲和（運河）
const RIDGE := Color(0.12, 0.19, 0.16)         # 韓烈（山嶺）
const RIVER_T := Color(0.10, 0.21, 0.24)       # 周巨川（江島）
const DUNE := Color(0.48, 0.36, 0.20)          # 霍遠（沙漠）
const JADE_G := Color(0.06, 0.24, 0.16)        # 裴玄度（行宮）
const CLOUD := Color(0.38, 0.40, 0.43)         # 薛鎮（關鎖）
const SPRING := Color(0.42, 0.17, 0.07)        # 烏莎（暖泉鎮）
const FROST := Color(0.25, 0.32, 0.40)         # 阿達爾貝（霜島堡）
const CLIFF := Color(0.24, 0.25, 0.265)        # 托爾本（寒崖堡）
const SEAL := Color(0.205, 0.225, 0.245)       # 奈瑪（冰灣堡）
const OATH := Color(0.34, 0.31, 0.26)          # 哈爾斯坦（圓環寨）
const REEF := Color(0.16, 0.21, 0.25)          # 茵格薇（孤礁寨）
const EAGLE := Color(0.24, 0.15, 0.09)         # 艾斯基爾（鷹道堡）
const HALL := Color(0.24, 0.10, 0.07)          # 古德蒙（高岬王寨）
const MOSS := Color(0.21, 0.23, 0.12)          # 茹娜（急瀑寨）


# ---------------------------------------------------------------------------
# 共用
# ---------------------------------------------------------------------------
## 布袍或皮甲（不穿板甲的領主）。o：arm、coat、hem、vest 胸前罩的一層（不寫 = 沒有）、belt、low 衣襬、w 四肢粗細、wide 軀幹寬、fore、shin
static func _coat(root: Node3D, o: Dictionary) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var k: float = o.get("wide", 1.0)
	var low: float = o.get("low", -0.36)
	var c: Color = o["coat"]
	_limbs(root, {"arm": o.get("arm", c), "arm_n": o.get("arm_n", "Upper"), "fore": o.get("fore", LEATHER), "fore_n": o.get("fore_n", "Bracer"), "glove": o.get("glove", LEATHER_D),
		"thigh": o.get("thigh", LEATHER_D), "shin": o.get("shin", LEATHER_D), "shin_n": o.get("shin_n", "Shin"), "boot": LEATHER_D, "w": o.get("w", 1.04)})
	_loft(spine, "Coat", [[0.49, 0.13, 0.115], [0.41, 0.212 * k, 0.155 * k], [0.25, 0.220 * k, 0.186 * k], [0.05, 0.196 * k, 0.168 * k], [-0.03, 0.200 * k, 0.172 * k]], c)
	if o.has("vest"):
		_loft(spine, o.get("vest_n", "Vest"), [[0.45, 0.205 * k, 0.158 * k], [0.26, 0.234 * k, 0.200 * k], [0.02, 0.212 * k, 0.184 * k]], o["vest"])
	_loft(hips, "Coat", [[0.08, 0.200 * k, 0.172 * k], [low * 0.5, 0.248 * k, 0.216 * k], [low, 0.292 * k, 0.256 * k]], c)
	_loft(hips, "CoatHem", [[low + 0.03, 0.293 * k, 0.257 * k], [low - 0.03, 0.302 * k, 0.266 * k]], o["hem"])
	_loft(hips, "Belt", [[0.13, 0.216 * k, 0.186 * k], [0.05, 0.222 * k, 0.192 * k]], o.get("belt", LEATHER_D))
	_box(hips, "MetalBuckle", Vector3(0.08, 0.075, 0.03), Vector3(0, 0.09, 0.196 * k), o.get("buckle", P.OLD_GOLD))


## 寬簷鐵盔的盔體（上半圓），回傳頭
static func _dome(head: Node3D, c: Color, y := 0.0) -> void:
	_loft(head, "MetalDome", [[0.41 + y, 0.02, 0.02], [0.372 + y, 0.088, 0.092], [0.29, 0.148, 0.153], [0.205, 0.160, 0.165]], c)


# ---------------------------------------------------------------------------
# A 騎士王國
# ---------------------------------------------------------------------------
## 馬塞爾男爵（白帆港，靠船隊起家）：海軍藍長外衣、象牙白斜背帶，一側搭著短披肩，胸前一串銅幣
static func armor_a_marcel(root: Node3D) -> void:
	_coat(root, {"coat": NAVY, "hem": A_IVORY.darkened(0.20), "fore": LEATHER, "vest": A_PLATE_D, "vest_n": "MetalBrigandine", "low": -0.42, "wide": 1.04, "w": 1.05})
	var spine := _j(root, "Spine")
	for y in [0.36, 0.26, 0.16]:
		for x in [-0.13, -0.045, 0.045, 0.13]:
			_ball(spine, "MetalStud", Vector3(0.030, 0.030, 0.020), Vector3(x, y, 0.196 - absf(x) * 0.22), P.OLD_GOLD)
	_box(spine, "Strap", Vector3(0.075, 0.53, 0.40), Vector3(0, 0.20, 0), A_IVORY.darkened(0.20), Vector3(0, 0, 36))
	P._long_cape(root, NAVY.lightened(0.05), A_IVORY.darkened(0.20), 1.02, 0.30, A_IVORY.darkened(0.25))
	_cyl(spine, "MetalClasp", 0.050, 0.055, 0.03, Vector3(0.14, 0.415, 0.185), P.OLD_GOLD, Vector3(74, 18, 0))
	P._marks(root, 0.215)


## 軟呢寬帽往一邊斜、插兩根長白羽，修整過的黑色八字鬍與尖鬍
static func head_a_marcel(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BLACK, 0)
	P._hair(head, P.HAIR_BLACK, -0.02)
	for s in [1.0, -1.0]:
		_ball(head, "Beard", Vector3(0.080, 0.032, 0.035), Vector3(0.040 * s, 0.078, 0.140), P.HAIR_BLACK, Vector3(0, 0, 16 * s))
	_ball(head, "Beard", Vector3(0.060, 0.095, 0.050), Vector3(0, -0.005, 0.110), P.HAIR_BLACK)
	_loft(head, "Hat", [[0.345, 0.05, 0.05, -0.02], [0.330, 0.150, 0.150, -0.015], [0.260, 0.172, 0.172, -0.01], [0.225, 0.150, 0.152]], NAVY)
	_loft(head, "HatBrim", [[0.262, 0.152, 0.155], [0.238, 0.225, 0.225], [0.222, 0.222, 0.222]], NAVY.lightened(0.07))
	_loft(head, "MetalBand", [[0.280, 0.170, 0.172], [0.258, 0.172, 0.174]], P.OLD_GOLD)
	for q in [[0.0, 1.0], [0.035, 0.85]]:
		for k in 6:
			_ball(head, "Feather", Vector3(0.060, 0.075, 0.12), Vector3(-0.160 - q[0], 0.305 + 0.036 * k * q[1], 0.03 - 0.055 * k), A_IVORY.darkened(0.10))


## 葛爾文男爵（銀脈城，礦場主）：青灰板甲、灰布裙，肩上厚羊毛披肩，腰間一串鑰匙
static func armor_a_gerwin(root: Node3D) -> void:
	P._plate(root, {"c": A_PLATE, "cd": SLATE, "trim": STEEL, "cloth": SLATE, "hem": STEEL_D, "w": 1.16, "pad": 1.06, "skirt": -0.34})
	var hips := _j(root, "Hips")
	P._long_cape(root, SLATE.lightened(0.04), STEEL_D, 1.10, 0.40)
	P._collar(root, Color(0.42, 0.40, 0.36), Color(0.30, 0.285, 0.26), Vector2(0.265, 0.20), 0.175, 0.45)
	_cyl(hips, "MetalRing", 0.042, 0.042, 0.02, Vector3(-0.17, 0.00, 0.190), STEEL, Vector3(78, 0, 0))
	for k in 3:
		_box(hips, "MetalKey", Vector3(0.022, 0.12, 0.018), Vector3(-0.20 + 0.032 * k, -0.095, 0.212), STEEL if k % 2 == 0 else P.OLD_GOLD, Vector3(-9, 0, -8 + 8 * k))
	P._marks(root)


## 灰白短髮、方下巴的花白絡腮鬍，皮製礦工護帽、額前一盞小鐵燈
static func head_a_gerwin(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_GREY, 1)
	_ball(head, "Beard", Vector3(0.23, 0.17, 0.13), Vector3(0, -0.015, 0.080), P.HAIR_GREY)
	P._hair(head, P.HAIR_GREY, 0.03)
	_loft(head, "Cap", [[0.365, 0.02, 0.02], [0.345, 0.095, 0.100], [0.27, 0.148, 0.153], [0.215, 0.154, 0.159]], LEATHER)
	_loft(head, "MetalBand", [[0.240, 0.156, 0.161], [0.200, 0.160, 0.165]], STEEL_D)
	_box(head, "MetalLamp", Vector3(0.085, 0.085, 0.060), Vector3(0, 0.285, 0.180), STEEL_D)
	_ball(head, "Flame", Vector3(0.045, 0.055, 0.030), Vector3(0, 0.285, 0.212), Color(0.95, 0.62, 0.20))


## 青灰盾、三塊銀菱（礦石）
static func shield_a_gerwin(root: Node3D) -> void:
	var mt := P._heater(root, STEEL, SLATE)
	for q in [[-0.105, 0.05], [0.105, 0.05], [0.0, -0.16]]:
		_slab(mt, "MetalOre", [[q[0], q[1] + 0.10], [q[0] + 0.075, q[1]], [q[0], q[1] - 0.10], [q[0] - 0.075, q[1]]], STEEL.lightened(0.12), "shield", 0.080, 0.016)


## 短柄方頭錘
static func weapon_a_gerwin(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "MaceHS__Haft", 0.023, 0.026, 0.80, Vector3(0, 0.27, 0), WOOD.darkened(0.35))
	_box(w, "MaceHS__MetalHead", Vector3(0.25, 0.14, 0.14), Vector3(0, 0.68, 0), STEEL_D)
	for x in [-0.115, 0.115]:
		_box(w, "MaceHS__MetalFace", Vector3(0.045, 0.165, 0.165), Vector3(x, 0.68, 0), STEEL)
	_ball(w, "MaceHS__MetalPommel", Vector3(0.06, 0.05, 0.06), Vector3(0, -0.14, 0), STEEL)


## 魯珀特男爵（環水堡，善守）：全身厚板甲、深水藍罩袍，下緣一排城垛缺口，短披風
static func armor_a_rupert(root: Node3D) -> void:
	P._plate(root, {"c": A_PLATE, "cd": A_PLATE_D, "trim": STEEL_D, "cloth": MOAT, "hem": MOAT.darkened(0.3), "w": 1.18, "pad": 1.12, "skirt": -0.32})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_loft(spine, "Tabard", [[0.37, 0.228, 0.186], [0.24, 0.236, 0.208], [0.02, 0.206, 0.182]], MOAT, Vector2(-1.1, 1.1), 10)
	for k in 9:
		var a := TAU * k / 9.0
		_box(hips, "Merlon", Vector3(0.105, 0.085, 0.030), Vector3(sin(a) * 0.292, -0.385, cos(a) * 0.258), A_IVORY.darkened(0.22), Vector3(0, rad_to_deg(a), 0))
	for q in [[0.0, 0.30], [-0.075, 0.20], [0.075, 0.20]]:
		_box(spine, "Merlon", Vector3(0.060, 0.070, 0.02), Vector3(q[0], q[1], 0.214 - absf(q[0]) * 0.16), A_IVORY.darkened(0.15), Vector3(-4, 0, 0))
	P._long_cape(root, MOAT.lightened(0.04), A_IVORY.darkened(0.25), 1.10, 0.22)
	P._marks(root, 0.215)


## 桶形大盔、盔頂一圈城垛，正面一條橫縫、下方兩排氣孔
static func helm_a_rupert(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalSkull", [[0.360, 0.01, 0.01], [0.355, 0.140, 0.146], [0.22, 0.158, 0.166], [0.02, 0.156, 0.164], [-0.08, 0.140, 0.146]], A_PLATE)
	_loft(head, "MetalGorget", [[-0.03, 0.155, 0.155], [-0.10, 0.205, 0.172]], A_PLATE_D)
	_loft(head, "MetalBrow", [[0.235, 0.159, 0.167], [0.150, 0.164, 0.172]], STEEL_D)
	_box(head, "Slit", Vector3(0.22, 0.030, 0.05), Vector3(0, 0.190, 0.152), DARK)
	_box(head, "MetalRidge", Vector3(0.036, 0.28, 0.03), Vector3(0, 0.080, 0.162), STEEL_D)
	for s in [1.0, -1.0]:
		for y in [0.095, 0.045]:
			for x in [0.050, 0.100]:
				_box(head, "Breath", Vector3(0.026, 0.026, 0.03), Vector3(x * s, y, 0.158 - x * 0.20), DARK)
	for k in 7:
		var a := TAU * k / 7.0
		_box(head, "MetalMerlon", Vector3(0.075, 0.085, 0.030), Vector3(sin(a) * 0.132, 0.385, cos(a) * 0.137), STEEL, Vector3(0, rad_to_deg(a), 0))
	_box(head, "TeamTail", Vector3(0.10, 0.26, 0.03), Vector3(0, 0.17, -0.185), TEAM, Vector3(10, 0, 0))


## 大盾：深水藍，象牙白城樓立在兩道水線上
static func shield_a_rupert(root: Node3D) -> void:
	var mt := P._heater(root, STEEL_D, MOAT, 1.14)
	var c := A_IVORY.darkened(0.12)
	_box(mt, "Keep", Vector3(0.022, 0.22, 0.17), Vector3(0.090, 0, 0.02), c)
	for y in [-0.085, 0.0, 0.085]:
		_box(mt, "Keep", Vector3(0.022, 0.050, 0.055), Vector3(0.090, y, 0.13), c)
	_box(mt, "Gate", Vector3(0.022, 0.065, 0.095), Vector3(0.100, 0, -0.018), MOAT.darkened(0.4))
	for q in [[-0.125, 0.34], [-0.205, 0.24]]:
		_box(mt, "Water", Vector3(0.022, q[1], 0.034), Vector3(0.088, 0, q[0]), Color(0.36, 0.50, 0.56))


## 博蒙子爵（葡藤堡，富裕、圓胖的老貴族）：擦亮的板甲挺著肚子、酒紅罩袍，酒紅長披風，金葉滾邊
static func armor_a_beaumont(root: Node3D) -> void:
	P._plate(root, {"c": A_PLATE, "cd": A_PLATE_D, "trim": GOLD.darkened(0.15), "cloth": WINE, "hem": P.OLD_GOLD, "w": 1.12, "pad": 0.98, "skirt": -0.36})
	var spine := _j(root, "Spine")
	_ball(spine, "Tabard", Vector3(0.47, 0.42, 0.44), Vector3(0, 0.14, 0.030), WINE)
	_loft(_j(root, "Hips"), "Belt", [[0.13, 0.245, 0.225], [0.05, 0.250, 0.232]], LEATHER_D)
	_box(_j(root, "Hips"), "MetalBuckle", Vector3(0.10, 0.085, 0.03), Vector3(0, 0.09, 0.238), GOLD)
	# 胸前一串葡萄：兩片葉、六顆果
	for s in [1.0, -1.0]:
		_ball(spine, "Leaf", Vector3(0.095, 0.060, 0.03), Vector3(0.045 * s, 0.285, 0.218), VINE.lightened(0.12), Vector3(-12, 0, 24 * s))
	for q in [[-0.052, 0.225], [0.0, 0.225], [0.052, 0.225], [-0.027, 0.175], [0.027, 0.175], [0.0, 0.125]]:
		_ball(spine, "Grape", Vector3(0.056, 0.056, 0.04), Vector3(q[0], q[1], 0.248), Color(0.56, 0.24, 0.42))
	P._long_cape(root, WINE, P.OLD_GOLD, 1.12, 0.50, VINE)
	P._marks(root, 0.235)


## 圓臉、花白短鬍、紅鼻頭，酒紅色軟帽折成一邊垂下、金帽章
static func head_a_beaumont(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_GREY, 1, P.FACE.lerp(Color(0.80, 0.42, 0.34), 0.18))
	_ball(head, "FaceCheek", Vector3(0.275, 0.17, 0.22), Vector3(0, 0.060, 0.030), P.FACE.lerp(Color(0.80, 0.42, 0.34), 0.18))
	_ball(head, "Beard", Vector3(0.24, 0.11, 0.17), Vector3(0, -0.015, 0.060), P.HAIR_WHITE)
	P._hair(head, P.HAIR_GREY, 0.02)
	_loft(head, "HatBand", [[0.270, 0.156, 0.160], [0.205, 0.164, 0.168]], P.OLD_GOLD.darkened(0.12))
	_ball(head, "Hat", Vector3(0.36, 0.15, 0.35), Vector3(-0.030, 0.305, -0.01), WINE)
	for k in 4:
		_ball(head, "Hat", Vector3(0.17 - 0.022 * k, 0.14, 0.17 - 0.020 * k), Vector3(-0.170 - 0.016 * k, 0.275 - 0.088 * k, -0.02), WINE if k % 2 == 0 else WINE.darkened(0.15))
	_cyl(head, "MetalBadge", 0.036, 0.040, 0.025, Vector3(0.075, 0.262, 0.148), GOLD, Vector3(86, 22, 0))


## 藤綠、酒紅斜分的盾、一串金葡萄
static func shield_a_beaumont(root: Node3D) -> void:
	var mt := P._heater(root, P.OLD_GOLD, WINE)
	_slab(mt, "Bend", [[0.225, 0.19], [0.235, 0.05], [0.0, -0.40], [-0.155, -0.20]], VINE, "shield", 0.076, 0.010)
	for q in [[-0.065, 0.06], [0.0, 0.06], [0.065, 0.06], [-0.033, -0.005], [0.033, -0.005], [0.0, -0.07]]:
		_ball(mt, "MetalGrape", Vector3(0.045, 0.070, 0.070), Vector3(0.094, q[0], q[1]), GOLD)


## 狄恩男爵（四道堡，管道路與驛站）：板甲、沙褐與象牙白對半的罩袍，鎖鏈掛著通行令牌
static func armor_a_deane(root: Node3D) -> void:
	P._plate(root, {"c": A_PLATE, "cd": A_PLATE_D, "trim": P.OLD_GOLD, "cloth": ROAD, "hem": LEATHER_D, "w": 1.04, "pad": 1.0, "skirt": -0.38})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_loft(spine, "Tabard", [[0.38, 0.226, 0.184], [0.25, 0.234, 0.208], [0.02, 0.204, 0.180]], ROAD, Vector2(0.0, 1.15), 6)
	_loft(spine, "Tabard", [[0.38, 0.226, 0.184], [0.25, 0.234, 0.208], [0.02, 0.204, 0.180]], A_IVORY.darkened(0.16), Vector2(-1.15, 0.0), 6)
	_loft(hips, "Tabard", [[-0.02, 0.222, 0.196], [-0.36, 0.294, 0.262]], A_IVORY.darkened(0.16), Vector2(-1.15, 0.0), 6)
	for s in [1.0, -1.0]:
		for k in 4:
			_ball(spine, "MetalChain", Vector3(0.036, 0.040, 0.02), Vector3((0.135 - 0.034 * k) * s, 0.385 - 0.050 * k, 0.186 + 0.008 * k), P.OLD_GOLD)
	_cyl(spine, "MetalToken", 0.055, 0.060, 0.03, Vector3(0, 0.185, 0.220), P.OLD_GOLD, Vector3(86, 0, 0))
	P._long_cape(root, ROAD.darkened(0.22), A_IVORY.darkened(0.22), 1.02, 0.48, ROAD)
	P._marks(root)


## 圓頂露臉盔、短帽簷，盔頂一面小旗架似的棕馬尾，沙褐短鬍
static func helm_a_deane(root: Node3D) -> void:
	var hair := P.HAIR_BLOND.darkened(0.12)
	var head := P._face_m(root, hair, 1)
	_loft(head, "MetalCheek", [[0.215, 0.158, 0.162], [0.04, 0.156, 0.158], [-0.03, 0.180, 0.172]], A_PLATE_D, Vector2(0.92, TAU - 0.92))
	_dome(head, A_PLATE)
	_loft(head, "MetalPeak", [[0.232, 0.160, 0.166], [0.205, 0.172, 0.240], [0.196, 0.168, 0.236]], P.OLD_GOLD, Vector2(-0.95, 0.95), 8)
	_cyl(head, "MetalSocket", 0.026, 0.036, 0.10, Vector3(0, 0.44, -0.01), P.OLD_GOLD)
	for k in 7:
		_ball(head, "Horsetail", Vector3(0.095, 0.12, 0.10), Vector3(0, 0.50 + 0.012 * k - 0.016 * k * k, -0.03 - 0.042 * k), LEATHER if k % 2 == 0 else LEATHER_D)
	_loft(head, "TeamBand", [[0.300, 0.144, 0.149], [0.262, 0.156, 0.161]], TEAM)


## 沙褐盾，四個箭頭從中央往斜角指（四方的路，斜放避免看成十字）
static func shield_a_deane(root: Node3D) -> void:
	var mt := P._heater(root, P.OLD_GOLD, ROAD.darkened(0.15))
	for q in [[0.115, 0.085, -45.0], [-0.115, 0.085, 45.0], [0.085, -0.145, -135.0], [-0.085, -0.145, 135.0]]:
		var m := ProceduralRigs._joint(mt, "ArrowMount", Vector3(0.0, q[0], q[1]))
		m.rotation_degrees.x = -q[2]
		_slab(m, "Arrow", [[0.0, 0.085], [0.070, -0.035], [0.0, -0.005], [-0.070, -0.035]], A_IVORY.darkened(0.10), "shield", 0.080, 0.014)


## 艾許林男爵（懸瀑堡，山林獵手）：松綠皮甲外罩短斗篷，胸前兩道水白飾帶，皮綁腿
static func armor_a_ashlin(root: Node3D) -> void:
	_coat(root, {"coat": PINE, "hem": LEATHER_D, "arm": MAIL, "arm_n": "MailUpper", "fore": LEATHER, "vest": LEATHER_D, "low": -0.32, "wide": 0.98, "w": 1.0, "shin": LEATHER, "buckle": STEEL})
	var spine := _j(root, "Spine")
	for s in [1.0, -1.0]:
		_box(spine, "Lace", Vector3(0.022, 0.34, 0.02), Vector3(0.060 * s, 0.225, 0.192), Color(0.60, 0.68, 0.70), Vector3(-5, 0, 0))
		_ball(_j(root, "Shoulder" + ("L" if s > 0.0 else "R")), "MetalPauldron", Vector3(0.25, 0.17, 0.27), Vector3(0.02 * s, 0.05, 0), A_PLATE_D)
	P._long_cape(root, PINE.lightened(0.05), Color(0.44, 0.52, 0.54), 0.98, 0.44, PINE.darkened(0.15))
	_cyl(spine, "MetalClasp", 0.042, 0.046, 0.03, Vector3(0, 0.430, 0.172), STEEL, Vector3(72, 0, 0))
	P._marks(root, 0.200)


## 兜帽放在頸後，深棕中長髮、鬢角兩撮白，瘦臉短鬚
static func head_a_ashlin(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BROWN, 0)
	_ball(head, "Beard", Vector3(0.150, 0.075, 0.10), Vector3(0, 0.000, 0.085), P.HAIR_BROWN)
	P._hair(head, P.HAIR_BROWN, -0.10)
	for s in [1.0, -1.0]:
		_box(head, "Hair", Vector3(0.022, 0.11, 0.055), Vector3(0.131 * s, 0.205, 0.020), P.HAIR_WHITE)
	_loft(head, "Headband", [[0.248, 0.136, 0.137, -0.010], [0.222, 0.139, 0.140, -0.010]], LEATHER_D)
	_ball(_j(root, "Neck"), "Hood", Vector3(0.36, 0.17, 0.24), Vector3(0, -0.005, -0.150), PINE.darkened(0.15))


## 右腰箭袋、白羽箭
static func quiver_a_ashlin(root: Node3D) -> void:
	NationPartsA._quiver(root, LEATHER, 0.46, P.WHITE_FUR.lightened(0.1))


## 奧斯溫男爵（望潮堡，守海岸的老兵）：鎖甲外罩風暴灰長衣、鐵護胸，厚呢披風帶一圈浪白邊
static func armor_a_oswin(root: Node3D) -> void:
	_coat(root, {"coat": STORM, "hem": A_IVORY.darkened(0.22), "arm": MAIL, "arm_n": "MailUpper", "fore": A_PLATE_D, "fore_n": "MetalBracer", "vest": A_PLATE_D, "vest_n": "MetalCuirass", "shin": A_PLATE_D, "shin_n": "MetalGreave", "low": -0.40, "wide": 1.06, "w": 1.10, "buckle": STEEL})
	var spine := _j(root, "Spine")
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.05, 0.128, 0.138], [-0.17, 0.142, 0.150], 3, A_PLATE, A_PLATE_D)
	P._long_cape(root, STORM.darkened(0.25), A_IVORY.darkened(0.18), 1.08, 0.46, STORM.darkened(0.1))
	for k in 4:
		_ball(spine, "Shell", Vector3(0.050, 0.055, 0.03), Vector3(-0.105 + 0.070 * k, 0.375 - 0.020 * float(k in [1, 2]), 0.188), A_IVORY.darkened(0.06))
	P._marks(root, 0.220)


## 風霜的臉、白色落腮鬍，羊毛圓帽外扣一圈鐵箍，帽緣翻起
static func head_a_oswin(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_WHITE, 1, P.FACE.darkened(0.10))
	_ball(head, "Beard", Vector3(0.25, 0.23, 0.16), Vector3(0, -0.035, 0.070), P.HAIR_WHITE)
	P._hair(head, P.HAIR_WHITE, -0.05)
	_loft(head, "Cap", [[0.385, 0.02, 0.02], [0.360, 0.100, 0.104], [0.28, 0.150, 0.155], [0.23, 0.156, 0.161]], STORM.darkened(0.15))
	_loft(head, "CapFur", [[0.262, 0.160, 0.165], [0.235, 0.180, 0.185], [0.198, 0.164, 0.169]], P.WHITE_FUR_D)
	for a in [0.0, 90.0]:
		_loft(head, "MetalRidge", [[0.400, 0.020, 0.080], [0.360, 0.024, 0.112], [0.27, 0.026, 0.164]] if a == 0.0 else [[0.400, 0.080, 0.020], [0.360, 0.110, 0.024], [0.27, 0.160, 0.026]], STEEL_D)


## 圓盾：風暴灰，一道捲起的浪、上方一輪淡月
static func shield_a_oswin(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.32, STEEL_D, STORM, "MetalRim")
	for k in 6:
		var a := lerpf(-0.2, 3.4, k / 5.0)
		_ball(mt, "Wave", Vector3(0.030, 0.105 - 0.008 * k, 0.085 - 0.006 * k), Vector3(0.088, 0.02 - 0.115 * cos(a) * (1.0 - 0.10 * k), -0.055 + 0.10 * sin(a) * (1.0 - 0.08 * k)), A_IVORY.darkened(0.08))
	_box(mt, "Wave", Vector3(0.022, 0.40, 0.055), Vector3(0.086, 0, -0.155), A_IVORY.darkened(0.08))
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.07), Vector3(0.092, 0, 0.20), TEAM)


## 長槍：槍頭下兩根倒鉤（岸邊拉小船用的鉤槍）
static func weapon_a_oswin(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Spear__Haft", 0.022, 0.025, 2.1, Vector3(0, 0.55, 0), WOOD.darkened(0.25))
	_cyl(w, "Spear__MetalCollar", 0.034, 0.034, 0.11, Vector3(0, 1.54, 0), STEEL_D)
	_slab(w, "Spear__MetalBlade", [[-0.026, 1.58], [0.026, 1.58], [0.058, 1.68], [0.0, 1.88], [-0.058, 1.68]], BLADE, "blade", 0.0, 0.022)
	_slab(w, "Spear__MetalHook", [[0.025, 1.60], [0.135, 1.56], [0.115, 1.45], [0.085, 1.52], [0.025, 1.55]], STEEL, "blade", 0.0, 0.018)


# ---------------------------------------------------------------------------
# B 東方帝國
# ---------------------------------------------------------------------------
## 蘇衡（雲階城太守，管梯田與水渠）：稻綠官袍外罩輕皮甲，挽起的麻布袖口，斗笠背在身後
static func armor_b_suheng(root: Node3D) -> void:
	_coat(root, {"coat": RICE, "hem": STRAW.darkened(0.25), "arm": RICE.darkened(0.15), "fore": Color(0.52, 0.47, 0.36), "fore_n": "Sleeve", "vest": LEATHER_D, "belt": B_BLACK, "low": -0.44, "wide": 1.0, "w": 1.0, "shin": B_BLACK, "buckle": B_BRONZE})
	var spine := _j(root, "Spine")
	for s in [1.0, -1.0]:       # 交領
		_box(spine, "Scarf", Vector3(0.045, 0.23, 0.022), Vector3(0.052 * s, 0.375, 0.172), Color(0.52, 0.47, 0.36), Vector3(-16, 0, 24 * s))
	for y in [0.21, 0.13]:
		_box(spine, "Strap", Vector3(0.30, 0.024, 0.03), Vector3(0, y, 0.186), B_BRONZE.darkened(0.3))
	P._long_cape(root, RICE.darkened(0.30), STRAW.darkened(0.25), 0.98, 0.44)
	# 斗笠
	var m := ProceduralRigs._joint(spine, "HatMount", Vector3(0, 0.27, -0.315))
	m.rotation_degrees.x = -100
	_loft(m, "BambooHat", [[0.15, 0.01, 0.01], [0.07, 0.13, 0.13], [0.0, 0.245, 0.245]], STRAW)
	_loft(m, "BambooRim", [[0.022, 0.236, 0.236], [-0.012, 0.250, 0.250]], STRAW.darkened(0.35))
	P._marks(root, 0.205)


## 黑紗幞頭、兩條短帶垂在腦後，清瘦的臉、三縷長鬚
static func head_b_suheng(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BLACK, 0)
	_box(head, "Beard", Vector3(0.10, 0.022, 0.02), Vector3(0, 0.080, 0.138), P.HAIR_BLACK)
	for q in [[0.0, 0.22], [0.050, 0.13], [-0.050, 0.13]]:
		_ball(head, "Beard", Vector3(0.042, q[1], 0.038), Vector3(q[0], 0.03 - q[1] * 0.45, 0.118), P.HAIR_BLACK)
	_futou(head, B_BLACK)


## 幞頭：前低後高的黑紗帽、腦後兩條帶子
static func _futou(head: Node3D, c: Color) -> void:
	_loft(head, "Hair", [[0.20, 0.136, 0.138, -0.01], [0.03, 0.118, 0.122, -0.03]], P.HAIR_BLACK, Vector2(1.2, TAU - 1.2))
	_loft(head, "Hat", [[0.335, 0.03, 0.03], [0.320, 0.130, 0.130], [0.205, 0.147, 0.150]], c)
	for s in [1.0, -1.0]:
		_ball(head, "Hat", Vector3(0.13, 0.15, 0.13), Vector3(0.050 * s, 0.375, -0.070), c)
		_box(head, "Hat", Vector3(0.040, 0.24, 0.018), Vector3(0.050 * s, 0.13, -0.180), c, Vector3(9, 0, 8 * s))


## 方仲和（百橋城漕運使，管糧倉與船隊）：靛藍寬袍、暗金寬腰帶，圓肚，腰側掛算盤與印囊，短披風
static func armor_b_fang(root: Node3D) -> void:
	_coat(root, {"coat": INDIGO, "hem": P.OLD_GOLD.darkened(0.15), "fore": B_IRON, "fore_n": "MetalBracer", "belt": P.OLD_GOLD.darkened(0.25), "low": -0.46, "wide": 1.12, "w": 1.10, "shin": B_BLACK, "buckle": P.JADE.lightened(0.15)})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_ball(spine, "Coat", Vector3(0.46, 0.38, 0.42), Vector3(0, 0.11, 0.035), INDIGO)
	for s in [1.0, -1.0]:
		_box(spine, "Scarf", Vector3(0.050, 0.24, 0.022), Vector3(0.056 * s, 0.370, 0.190), P.OLD_GOLD.darkened(0.15), Vector3(-14, 0, 24 * s))
		_lames(_j(root, "Shoulder" + ("L" if s > 0.0 else "R")), "MetalSleeve", [0.05, 0.126, 0.136], [-0.14, 0.144, 0.152], 3, B_IRON_L, B_IRON)
	_box(hips, "Frame", Vector3(0.17, 0.12, 0.025), Vector3(-0.15, -0.06, 0.245), WOOD.darkened(0.35), Vector3(-10, -22, 0))
	for x in 4:
		_box(hips, "Bead", Vector3(0.026, 0.080 - 0.02 * (x % 2), 0.03), Vector3(-0.205 + 0.036 * x, -0.06, 0.240 + 0.010 * x), STRAW, Vector3(-10, -22, 0))
	_ball(hips, "Pouch", Vector3(0.11, 0.13, 0.08), Vector3(0.245, -0.03, 0.130), B_RED_D)
	P._long_cape(root, INDIGO.darkened(0.25), P.OLD_GOLD.darkened(0.15), 1.08, 0.28)
	P._marks(root, 0.242)


## 高方巾（正面一塊白玉）、圓臉短鬚
static func head_b_fang(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BLACK, 0)
	_ball(head, "FaceCheek", Vector3(0.265, 0.17, 0.22), Vector3(0, 0.060, 0.030), P.FACE)
	_box(head, "Beard", Vector3(0.12, 0.026, 0.03), Vector3(0, 0.080, 0.136), P.HAIR_BLACK)
	_ball(head, "Beard", Vector3(0.075, 0.10, 0.05), Vector3(0, -0.035, 0.115), P.HAIR_BLACK)
	_loft(head, "Hair", [[0.20, 0.136, 0.138, -0.01], [0.03, 0.118, 0.122, -0.03]], P.HAIR_BLACK, Vector2(1.2, TAU - 1.2))
	_loft(head, "Hat", [[0.450, 0.02, 0.02, -0.02], [0.445, 0.128, 0.098, -0.02], [0.205, 0.148, 0.151]], INDIGO.darkened(0.45))
	_loft(head, "HatBand", [[0.245, 0.150, 0.152], [0.205, 0.154, 0.157]], P.OLD_GOLD.darkened(0.15))
	_box(head, "Jade", Vector3(0.055, 0.070, 0.02), Vector3(0, 0.300, 0.142), Color(0.62, 0.68, 0.60), Vector3(-10, 0, 0))


## 韓烈（盤龍堡守將，守烽火台）：青灰山紋甲、墨綠戰袍，背上兩面烽火信號小旗
static func armor_b_hanlie(root: Node3D) -> void:
	P._lamellar(root, {"c": B_IRON_L, "cd": B_IRON, "trim": B_BRONZE.darkened(0.15), "robe": RIDGE, "belt": LEATHER_D, "w": 1.10, "mirror": true, "glass": B_IRON_L.lightened(0.15)})
	P._long_cape(root, RIDGE.darkened(0.15), B_BRONZE.darkened(0.3), 1.04, 0.44)
	var spine := _j(root, "Spine")
	_box(spine, "Strap", Vector3(0.24, 0.12, 0.05), Vector3(0, 0.30, -0.285), LEATHER_D)
	for s in [1.0, -1.0]:
		var m := ProceduralRigs._joint(spine, "FlagMount", Vector3(0.085 * s, 0.28, -0.305))
		m.rotation_degrees = Vector3(-6, 0, -17 * s)
		_cyl(m, "Haft", 0.012, 0.014, 0.78, Vector3(0, 0.36, 0), WOOD.darkened(0.3))
		_slab(m, "Signal", [[0.010 * s, 0.73], [0.225 * s, 0.63], [0.010 * s, 0.48]], P.EMBER, "blade", 0.0, 0.014)
		_cyl(m, "MetalTip", 0.0, 0.022, 0.07, Vector3(0, 0.78, 0), B_BRONZE)
	P._marks(root, 0.215)


## 鐵盔中央一道山脊似的高稜、兩側護耳外翻，短硬鬍、濃眉
static func helm_b_hanlie(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BLACK, 1)
	_ball(head, "Beard", Vector3(0.15, 0.10, 0.09), Vector3(0, -0.020, 0.095), P.HAIR_BLACK)
	_dome(head, B_IRON_L)
	for k in 5:
		var h: float = [0.10, 0.15, 0.19, 0.14, 0.09][k]
		_box(head, "MetalRidge", Vector3(0.036, h, 0.070), Vector3(0, 0.345 + h * 0.5 - 0.013 * (k - 2) * (k - 2), 0.115 - 0.060 * k), B_BRONZE.darkened(0.1) if k % 2 == 0 else B_IRON)
	_loft(head, "MetalBand", [[0.245, 0.162, 0.167], [0.205, 0.166, 0.172]], B_BRONZE.darkened(0.15))
	_loft(head, "MetalNape", [[0.21, 0.160, 0.165], [0.08, 0.180, 0.180], [-0.03, 0.215, 0.205]], B_IRON, Vector2(1.05, TAU - 1.05))
	for s in [1.0, -1.0]:
		_box(head, "MetalFlap", Vector3(0.022, 0.12, 0.10), Vector3(0.195 * s, 0.185, 0.055), B_IRON_L, Vector3(0, 0, -32 * s))


## 墨綠長盾、三重山形
static func shield_b_hanlie(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.25, 0.40], [0.25, 0.40], [0.27, 0.0], [0.25, -0.46], [-0.25, -0.46], [-0.27, 0.0]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, B_IRON_L, "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(o, 0.88), RIDGE, "shield", 0.045, 0.04)
	for k in 3:
		for s in [1.0, -1.0]:
			_box(mt, "MetalPeak", Vector3(0.020, 0.215, 0.036), Vector3(0.090, 0.082 * s, 0.05 - 0.145 * k), B_BRONZE if k == 0 else B_IRON_L, Vector3(-32 * s, 0, 0))
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.10), Vector3(0.090, 0, 0.27), TEAM)


## 長矛：三稜矛頭、青銅箍、短紅纓
static func weapon_b_hanlie(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Spear__Haft", 0.022, 0.025, 2.1, Vector3(0, 0.55, 0), B_BLACK)
	for y in [0.40, 1.54]:
		_cyl(w, "Spear__MetalCollar", 0.034, 0.034, 0.09, Vector3(0, y, 0), B_BRONZE)
	_ball(w, "Spear__Tassel", Vector3(0.13, 0.13, 0.13), Vector3(0, 1.46, 0), P.EMBER)
	_slab(w, "Spear__MetalBlade", [[-0.022, 1.58], [0.022, 1.58], [0.040, 1.70], [0.0, 1.92], [-0.040, 1.70]], BLADE, "blade", 0.0, 0.030)


## 周巨川（江心寨水軍都督）：深青魚鱗甲、右肩一片大鐵鱗，露出粗臂，粗麻繩腰帶、江青短披風
static func armor_b_zhou(root: Node3D) -> void:
	P._lamellar(root, {"c": RIVER_T.lightened(0.10), "cd": RIVER_T.darkened(0.15), "trim": STEEL_D, "robe": Color(0.13, 0.155, 0.17), "belt": STRAW.darkened(0.35), "w": 1.18})
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "FaceArm", [[0.05, 0.076, 0.076], [-0.10, 0.074, 0.074]], P.FACE.darkened(0.08))
	var hips := _j(root, "Hips")
	for k in 3:
		_loft(hips, "Rope", [[0.125 - 0.032 * k, 0.232, 0.196], [0.105 - 0.032 * k, 0.240, 0.204], [0.095 - 0.032 * k, 0.232, 0.196]], STRAW.darkened(0.20 + 0.10 * (k % 2)))
	_box(hips, "Rope", Vector3(0.036, 0.24, 0.03), Vector3(-0.13, -0.06, 0.212), STRAW.darkened(0.25), Vector3(-9, 0, -6))
	P._long_cape(root, RIVER_T.darkened(0.10), STEEL_D, 1.08, 0.22)
	P._marks(root, 0.222)


## 青布頭巾打在額側、曬黑的臉、兩撇往上翹的鬍子與濃密短鬚
static func head_b_zhou(root: Node3D) -> void:
	var skin := P.FACE.darkened(0.14)
	var head := P._face_m(root, P.HAIR_BLACK, 1, skin)
	for s in [1.0, -1.0]:
		_ball(head, "Beard", Vector3(0.10, 0.036, 0.036), Vector3(0.075 * s, 0.085, 0.128), P.HAIR_BLACK, Vector3(0, 0, 26 * s))
	_ball(head, "Beard", Vector3(0.19, 0.12, 0.12), Vector3(0, -0.02, 0.078), P.HAIR_BLACK)
	_loft(head, "Hair", [[0.20, 0.136, 0.138, -0.01], [0.02, 0.122, 0.126, -0.03]], P.HAIR_BLACK, Vector2(1.2, TAU - 1.2))
	_loft(head, "Wrapcloth", [[0.350, 0.02, 0.02], [0.325, 0.115, 0.118], [0.26, 0.150, 0.153], [0.200, 0.148, 0.151]], RIVER_T)
	_loft(head, "Wrapcloth", [[0.255, 0.154, 0.157], [0.205, 0.160, 0.163]], RIVER_T.darkened(0.30))
	_ball(head, "Wrapcloth", Vector3(0.085, 0.075, 0.07), Vector3(0.150, 0.230, 0.045), RIVER_T.darkened(0.30))
	_box(head, "Wrapcloth", Vector3(0.030, 0.17, 0.050), Vector3(0.185, 0.130, 0.040), RIVER_T, Vector3(0, 0, 14))


## 圓盾：江青底、三道往同一方向捲的水紋
static func shield_b_zhou(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.35, STEEL_D, RIVER_T, "MetalRim")
	for k in 3:
		var a0 := TAU * k / 3.0
		for i in 5:
			var a := a0 + 0.30 * i
			var r := 0.12 + 0.042 * i
			_ball(mt, "Wave", Vector3(0.028, 0.085 - 0.009 * i, 0.085 - 0.009 * i), Vector3(0.086, sin(a) * r, cos(a) * r - 0.02), Color(0.50, 0.58, 0.58))
	_box(mt, "TeamBand", Vector3(0.025, 0.32, 0.07), Vector3(0.100, 0, 0.245), TEAM)


## 霍遠（沙泉堡邊將，護商道）：沙褐皮札甲、駝色長披風，頸上厚圍巾，水囊斜背
static func armor_b_huoyuan(root: Node3D) -> void:
	P._lamellar(root, {"c": DUNE.darkened(0.35), "cd": LEATHER_D, "trim": B_BRONZE.darkened(0.2), "robe": DUNE.darkened(0.12), "belt": B_RED_D, "w": 1.02, "cap": LEATHER})
	var spine := _j(root, "Spine")
	P._long_cape(root, DUNE, B_RED_D, 1.02, 0.48)
	for q in [[0.52, 0.205, 0.175], [0.47, 0.235, 0.195]]:
		_loft(spine, "Scarf", [[q[0] + 0.05, q[1] - 0.045, q[2] - 0.035], [q[0], q[1], q[2]], [q[0] - 0.045, q[1] - 0.015, q[2] - 0.010]], B_RED_D.lightened(0.05))
	_box(spine, "Strap", Vector3(0.045, 0.52, 0.41), Vector3(0, 0.19, 0), LEATHER_D, Vector3(0, 0, -34))
	_ball(_j(root, "Hips"), "Pad", Vector3(0.15, 0.20, 0.11), Vector3(0.265, 0.00, 0.02), LEATHER)
	P._marks(root, 0.215)


## 翻簷氈帽、圍巾拉到下巴，瘦削曬黑的臉、短髭
static func head_b_huoyuan(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BLACK, 0, P.FACE.darkened(0.16))
	_box(head, "Beard", Vector3(0.11, 0.026, 0.03), Vector3(0, 0.080, 0.134), P.HAIR_BLACK)
	_loft(head, "Scarf", [[0.045, 0.142, 0.158], [-0.02, 0.162, 0.170], [-0.08, 0.150, 0.150]], B_RED_D.lightened(0.05))
	_loft(head, "Hair", [[0.20, 0.136, 0.138, -0.01], [0.02, 0.122, 0.126, -0.03]], P.HAIR_BLACK, Vector2(1.2, TAU - 1.2))
	_loft(head, "Hat", [[0.440, 0.02, 0.02], [0.420, 0.080, 0.080], [0.29, 0.142, 0.146], [0.225, 0.152, 0.156]], DUNE.lightened(0.08))
	_loft(head, "HatBrim", [[0.320, 0.215, 0.200], [0.245, 0.175, 0.178], [0.215, 0.156, 0.160]], DUNE.darkened(0.25))
	_ball(head, "MetalKnob", Vector3(0.05, 0.06, 0.05), Vector3(0, 0.455, 0), B_BRONZE)


## 裴玄度（翠微行宮禁軍統領）：黑漆甲片鑲金、兩面金圓護，翠綠長披風，肩上一對金色雲頭
static func armor_b_pei(root: Node3D) -> void:
	P._lamellar(root, {"c": Color(0.13, 0.125, 0.14), "cd": Color(0.085, 0.080, 0.095), "trim": P.OLD_GOLD, "robe": JADE_G.darkened(0.25), "belt": B_BLACK, "w": 1.06, "mirror": true, "glass": GOLD.darkened(0.15)})
	P._long_cape(root, JADE_G, P.OLD_GOLD, 1.04, 0.50)
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		for q in [[0.0, 0.12], [0.085, 0.085], [-0.085, 0.085]]:
			_ball(sh, "MetalCloud", Vector3(0.10, 0.075, q[1]), Vector3(0.085 * side, 0.115 - absf(q[0]) * 0.4, q[0]), P.OLD_GOLD, Vector3(0, 0, -24 * side))
	P._marks(root, 0.215)


## 黑漆圓盔壓金稜、額前金雲、盔後一束翠綠長纓，無鬍的年輕臉
static func helm_b_pei(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_BLACK, 0)
	_dome(head, Color(0.12, 0.115, 0.13))
	for a in [0.0, 60.0, 120.0]:
		_box(head, "MetalRidge", Vector3(0.022, 0.030, 0.250), Vector3(0, 0.372, 0), P.OLD_GOLD, Vector3(0, a, 0))
	_loft(head, "MetalBrow", [[0.250, 0.161, 0.166], [0.205, 0.167, 0.172]], P.OLD_GOLD)
	for q in [[0.0, 0.295, 0.095], [0.062, 0.265, 0.070], [-0.062, 0.265, 0.070]]:
		_ball(head, "MetalCloud", Vector3(q[2], q[2] * 0.95, 0.03), Vector3(q[0], q[1], 0.165 - absf(q[0]) * 0.2), GOLD.darkened(0.08))
	_loft(head, "MetalNape", [[0.21, 0.160, 0.165], [0.08, 0.172, 0.172], [-0.03, 0.198, 0.190]], Color(0.12, 0.115, 0.13), Vector2(1.0, TAU - 1.0))
	_cyl(head, "MetalSpike", 0.018, 0.034, 0.11, Vector3(0, 0.45, 0), P.OLD_GOLD)
	for k in 6:
		_ball(head, "Tassel", Vector3(0.085, 0.12, 0.09), Vector3(0, 0.485 - 0.012 * k * k, -0.03 - 0.042 * k), JADE_G.lightened(0.06) if k % 2 == 0 else JADE_G)


## 黑漆騎兵盾、金框、翠綠底一朵金雲
static func shield_b_pei(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.255, 0.355), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.275, 0.375), P.OLD_GOLD, "shield", 0.03, 0.035)
	_slab(mt, "Face", _oval(0.238, 0.335), Color(0.105, 0.10, 0.115), "shield", 0.045, 0.035)
	_slab(mt, "Field", _oval(0.170, 0.205, -0.06), JADE_G.darkened(0.12), "shield", 0.074, 0.012)
	for q in [[0.0, -0.015, 0.115], [0.070, -0.060, 0.095], [-0.070, -0.060, 0.095], [0.0, -0.100, 0.085]]:
		_ball(mt, "MetalCloud", Vector3(0.030, q[2], q[2]), Vector3(0.092, q[0], q[1]), GOLD.darkened(0.10))
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.08), Vector3(0.088, 0, 0.235), TEAM)


## 薛鎮（鎖雲關守將，巨漢）：加厚黑鐵札甲、灰白雲紋長披風，兩條粗鐵鍊交叉在胸前
static func armor_b_xue(root: Node3D) -> void:
	P._lamellar(root, {"c": Color(0.225, 0.23, 0.25), "cd": Color(0.14, 0.145, 0.16), "trim": STEEL_D, "robe": Color(0.17, 0.175, 0.19), "belt": LEATHER_D, "w": 1.24})
	var spine := _j(root, "Spine")
	for s in [1.0, -1.0]:
		for k in 7:
			_ball(spine, "MetalChain", Vector3(0.048, 0.056, 0.026), Vector3((0.150 - 0.050 * k) * s, 0.410 - 0.055 * k, 0.176 + 0.034 * sin(PI * k / 6.0)), STEEL if k % 2 == 0 else STEEL_D, Vector3(0, 0, 40 * s))
	_box(spine, "MetalLock", Vector3(0.115, 0.105, 0.045), Vector3(0, 0.235, 0.232), B_BRONZE.darkened(0.15))
	_box(spine, "Slit", Vector3(0.024, 0.045, 0.02), Vector3(0, 0.228, 0.256), DARK)
	P._long_cape(root, CLOUD, Color(0.17, 0.175, 0.19), 1.16, 0.46)
	var j := P._cape_low(root)
	for q in [[2.45, -0.12], [3.15, -0.24], [3.85, -0.10]]:
		for k in 3:
			var a: float = q[0] + 0.16 * (k - 1)
			_ball(j, "Cloud", Vector3(0.13, 0.075, 0.05), Vector3(sin(a) * 0.40, q[1] + 0.035 * float(k == 1), cos(a) * 0.32 + 0.185), CLOUD.lightened(0.28), Vector3(0, rad_to_deg(a), 0))
	P._marks(root, 0.225)


## 鐵面甲連盔、只露雙眼，盔頂短灰纓，頸甲層層外擴
static func helm_b_xue(root: Node3D) -> void:
	var iron := Color(0.225, 0.23, 0.25)
	var head := _j(root, "Head")
	_loft(head, "FaceSkin", [[0.24, 0.128, 0.130], [0.10, 0.128, 0.130]], P.FACE)
	for s in [1.0, -1.0]:
		_box(head, "Eye", Vector3(0.040, 0.030, 0.03), Vector3(0.056 * s, 0.165, 0.128), DARK)
	_dome(head, iron.lightened(0.05))
	_loft(head, "MetalBrow", [[0.250, 0.161, 0.168], [0.200, 0.168, 0.178]], STEEL_D)
	_loft(head, "MetalMask", [[0.130, 0.150, 0.166], [0.03, 0.148, 0.172], [-0.05, 0.130, 0.140]], iron.darkened(0.15))
	_box(head, "MetalNose", Vector3(0.042, 0.10, 0.05), Vector3(0, 0.115, 0.170), STEEL_D)
	for s in [1.0, -1.0]:
		_box(head, "Breath", Vector3(0.060, 0.016, 0.03), Vector3(0.060 * s, 0.050, 0.163), DARK, Vector3(0, 0, -12 * s))
	_lames(head, "MetalNape", [0.17, 0.165, 0.168], [-0.07, 0.235, 0.215], 3, iron, iron.darkened(0.35), Vector2(0.95, TAU - 0.95))
	_cyl(head, "MetalSpike", 0.020, 0.036, 0.08, Vector3(0, 0.435, 0), STEEL_D)
	for k in 3:
		_ball(head, "Tassel", Vector3(0.12 - 0.02 * k, 0.08, 0.12 - 0.02 * k), Vector3(0, 0.485 + 0.045 * k, 0), CLOUD)
	_box(head, "TeamTail", Vector3(0.10, 0.20, 0.03), Vector3(0, 0.10, -0.235), TEAM, Vector3(18, 0, 0))


# ---------------------------------------------------------------------------
# C 雪國
# ---------------------------------------------------------------------------
## 烏莎（暖泉鎮的雪境部落女領主，藥師與獵手）：厚麂皮長襖、赭紅圍巾，白兔毛披肩，腰間掛藥草束與小陶罐
static func armor_c_usha(root: Node3D) -> void:
	var hide := Color(0.36, 0.265, 0.18)
	_coat(root, {"coat": hide, "hem": P.WHITE_FUR_D, "arm": hide.darkened(0.12), "fore": LEATHER, "vest": SPRING.darkened(0.20), "low": -0.46, "wide": 0.98, "w": 1.0, "shin": LEATHER, "buckle": NationPartsC.ANTLER})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	P._long_pelt(root, P.WHITE_FUR, P.WHITE_FUR_D, 0.94, 0.30)
	P._collar(root, P.WHITE_FUR, P.WHITE_FUR_D, Vector2(0.250, 0.190), 0.130, 0.470)
	_loft(spine, "Scarf", [[0.485, 0.215, 0.185], [0.430, 0.262, 0.228], [0.380, 0.250, 0.222]], SPRING)      # 壓在下巴以下：貼著下巴的紅褐色縮小後像鬍子
	_box(spine, "Scarf", Vector3(0.085, 0.27, 0.03), Vector3(-0.070, 0.360, 0.262), SPRING, Vector3(-5, 0, 4))
	for k in 3:
		_ball(hips, "Herb", Vector3(0.055, 0.15, 0.055), Vector3(-0.205 + 0.050 * k, -0.045, 0.190 + 0.012 * k), Color(0.29, 0.36, 0.17) if k != 1 else Color(0.47, 0.42, 0.19))
		_box(hips, "Strap", Vector3(0.050, 0.022, 0.050), Vector3(-0.205 + 0.050 * k, 0.018, 0.190 + 0.012 * k), LEATHER_D)
	_ball(hips, "Jar", Vector3(0.095, 0.110, 0.090), Vector3(0.245, -0.02, 0.120), Color(0.40, 0.21, 0.13))
	_cyl(hips, "JarLid", 0.030, 0.036, 0.035, Vector3(0.245, 0.045, 0.120), P.WHITE_FUR_D)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.13, 0.076, 0.076], [-0.18, 0.105, 0.105], [-0.23, 0.076, 0.076]], P.WHITE_FUR_D)
		_loft(_j(root, "Knee" + s), "BootFur", [[0.0, 0.10, 0.11], [-0.06, 0.140, 0.150], [-0.15, 0.11, 0.12]], P.WHITE_FUR_D)
	P._marks(root, 0.215)


## 灰棕長髮盤成兩個側髻、骨簪，額頭一條織紋帶
static func head_c_usha(root: Node3D) -> void:
	var hair := Color(0.33, 0.27, 0.22)
	var head := P._face_w(root, hair)
	P._hair(head, hair, 0.0, 1.02)
	for s in [1.0, -1.0]:
		for k in 6:
			var a := TAU * k / 6.0
			_ball(head, "Hair", Vector3(0.065, 0.080, 0.080), Vector3(0.155 * s, 0.185 + 0.050 * cos(a), -0.045 + 0.050 * sin(a)), hair if k % 2 == 0 else hair.darkened(0.2))
	_cyl(head, "Bone", 0.007, 0.011, 0.36, Vector3(0, 0.275, -0.115), NationPartsC.ANTLER.lightened(0.15), Vector3(0, 0, 84))
	_loft(head, "Headband", [[0.246, 0.138, 0.139, -0.008], [0.202, 0.143, 0.144, -0.008]], SPRING)
	for k in 5:
		var a := lerpf(-0.95, 0.95, k / 4.0)
		_box(head, "Bone", Vector3(0.024, 0.024, 0.02), Vector3(sin(a) * 0.143, 0.224, cos(a) * 0.144 - 0.008), P.WHITE_FUR, Vector3(0, rad_to_deg(a), 45))


## 阿達爾貝伯爵（霜島堡，外來貴族騎士）：帶藍鋼板甲、霜灰戰裙，胸甲一片六角霜花，灰藍長披風
static func armor_c_adalbert(root: Node3D) -> void:
	P._plate(root, {"c": NationPartsC.C_PLATE.lightened(0.06), "cd": NationPartsC.C_IRON, "trim": C_SILVER, "cloth": FROST, "hem": P.WHITE_FUR_D, "w": 1.08, "pad": 1.08, "skirt": -0.36})
	_frost(_j(root, "Spine"), Vector3(0, 0.265, 0.206), 0.30, false)
	P._long_cape(root, FROST.darkened(0.12), P.WHITE_FUR_D, 1.06, 0.52)
	P._collar(root, FROST.lightened(0.14), FROST, Vector2(0.255, 0.195), 0.150, 0.455)
	P._marks(root)


## 六角霜花：三根長條交叉、六個尖端各一小菱。side = 掛在盾上（朝 X）
static func _frost(p: Node3D, at: Vector3, size: float, side: bool) -> void:
	for k in 3:
		var turn := Vector3(60.0 * k, 0, 0) if side else Vector3(0, 0, 60.0 * k)
		_box(p, "MetalFrost", Vector3(0.020, size, 0.030) if side else Vector3(0.030, size, 0.020), at, C_SILVER.lightened(0.18), turn)
	for k in 6:
		var a := TAU * k / 6.0
		var o := Vector3(0, cos(a), sin(a)) if side else Vector3(sin(a), cos(a), 0)
		_box(p, "MetalFrost", Vector3(0.022, 0.050, 0.050) if side else Vector3(0.050, 0.050, 0.022), at + o * size * 0.44, C_SILVER.lightened(0.18), Vector3(45 + rad_to_deg(a), 0, 0) if side else Vector3(0, 0, 45 - rad_to_deg(a)))


## 封閉騎士盔、盔頂一排由高到低的冰稜，面甲下緣收尖
static func helm_c_adalbert(root: Node3D) -> void:
	var head := _j(root, "Head")
	var c := NationPartsC.C_PLATE.lightened(0.06)
	_loft(head, "MetalSkull", [[0.400, 0.02, 0.02], [0.365, 0.090, 0.095], [0.27, 0.150, 0.157], [0.05, 0.152, 0.158], [-0.05, 0.132, 0.137]], c)
	_loft(head, "MetalVisor", [[0.235, 0.152, 0.178], [0.10, 0.150, 0.205], [-0.02, 0.120, 0.170]], C_SILVER, Vector2(-1.0, 1.0), 8)
	_loft(head, "MetalGorget", [[0.0, 0.142, 0.146], [-0.09, 0.195, 0.168]], NationPartsC.C_IRON)
	_box(head, "Slit", Vector3(0.20, 0.028, 0.05), Vector3(0, 0.215, 0.158), DARK)
	for s in [1.0, -1.0]:
		for y in [0.115, 0.070]:
			_box(head, "Breath", Vector3(0.045, 0.014, 0.03), Vector3(0.055 * s, y, 0.172), DARK)
	for k in 5:
		var h: float = [0.20, 0.29, 0.24, 0.18, 0.12][k]
		_cyl(head, "MetalIce", 0.0, 0.036, h, Vector3(0, 0.355 + h * 0.5 - 0.016 * k * k * 0.5, 0.075 - 0.055 * k), Color(0.50, 0.66, 0.77), Vector3(-9.0 * (k - 1), 0, 0))
	_box(head, "TeamTail", Vector3(0.10, 0.24, 0.03), Vector3(0, 0.14, -0.180), TEAM, Vector3(10, 0, 0))


## 霜灰盾、一片大霜花
static func shield_c_adalbert(root: Node3D) -> void:
	_frost(P._heater(root, C_SILVER, FROST.darkened(0.25)), Vector3(0.090, 0, -0.035), 0.32, true)


## 托爾本（寒崖堡的雪境部落領主，攀崖好手）：深灰皮甲綴鐵片、岩羊皮長披，腰間掛一捆登山繩與鐵爪
static func armor_c_torben(root: Node3D) -> void:
	var goat := Color(0.47, 0.42, 0.35)
	P._northern(root, {"body": NationPartsC.C_IRON.darkened(0.15), "body2": LEATHER_D, "tunic": CLIFF, "hem": goat.darkened(0.3), "trim": STEEL_D, "arm": CLIFF.darkened(0.15), "fore": LEATHER, "shin": LEATHER, "w": 1.12, "low": -0.34, "wide": 1.02})
	var spine := _j(root, "Spine")
	P._long_pelt(root, goat, goat.darkened(0.3), 1.0, 0.30)
	P._collar(root, goat.lightened(0.05), goat.darkened(0.22), Vector2(0.265, 0.20), 0.175, 0.45)
	for k in 16:         # 一捆繩圈掛在右胯
		var a := TAU * k / 16.0
		_ball(_j(root, "Hips"), "Rope", Vector3(0.058, 0.058, 0.075), Vector3(-0.215 + sin(a) * 0.082, -0.08 + cos(a) * 0.115, 0.185), STRAW.darkened(0.15 + 0.15 * (k % 2)))
	_box(spine, "Strap", Vector3(0.060, 0.56, 0.44), Vector3(0, 0.18, 0), LEATHER_D, Vector3(0, 0, 38))
	for s in [1.0, -1.0]:
		_cyl(_j(root, "Hips"), "MetalClaw", 0.003, 0.016, 0.14, Vector3(0.225 + 0.030 * s, -0.05, 0.150), STEEL, Vector3(160, 0, 34 * s))
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[0.0, 0.11, 0.12], [-0.06, 0.145, 0.155], [-0.15, 0.12, 0.13]], goat.darkened(0.15))
	P._marks(root, 0.23)


## 羊毛氈帽護耳、額前一對往後彎的短羊角片（骨片，不是整支角），亂鬍子結霜
static func head_c_torben(root: Node3D) -> void:
	var hair := Color(0.17, 0.15, 0.14)
	var head := P._face_m(root, hair, 1)
	_ball(head, "Beard", Vector3(0.23, 0.18, 0.14), Vector3(0, -0.025, 0.080), hair)
	for q in [[-0.055, -0.055], [0.045, -0.070], [0.0, -0.030]]:
		_ball(head, "Beard", Vector3(0.050, 0.060, 0.030), Vector3(q[0], q[1], 0.145), P.WHITE_FUR)
	P._hair(head, hair, -0.08)
	_loft(head, "Cap", [[0.380, 0.02, 0.02], [0.355, 0.098, 0.102], [0.28, 0.150, 0.155], [0.215, 0.156, 0.161]], CLIFF.lightened(0.05))
	_loft(head, "CapFur", [[0.270, 0.160, 0.165], [0.238, 0.186, 0.192], [0.200, 0.164, 0.169]], Color(0.47, 0.42, 0.35))
	for s in [1.0, -1.0]:
		_ball(head, "CapFur", Vector3(0.060, 0.18, 0.12), Vector3(0.150 * s, 0.130, -0.01), Color(0.40, 0.355, 0.30))
		for k in 4:
			_ball(head, "Bone", Vector3(0.050 - 0.008 * k, 0.050 - 0.006 * k, 0.085), Vector3((0.070 + 0.010 * k) * s, 0.325 + 0.040 * k - 0.012 * k * k, 0.120 - 0.060 * k), NationPartsC.ANTLER)


## 方肩木盾：岩灰，三道斜裂紋、四角鐵片
static func shield_c_torben(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.24, 0.34], [0.24, 0.34], [0.30, 0.10], [0.24, -0.42], [-0.24, -0.42], [-0.30, 0.10]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD.darkened(0.3), "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, NationPartsC.C_IRON, "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(o, 0.88), CLIFF, "shield", 0.045, 0.04)
	for q in [[-0.10, 0.02, 0.30, 24.0], [0.045, -0.09, 0.36, 24.0], [0.135, -0.22, 0.20, 24.0]]:
		_box(mt, "Crack", Vector3(0.018, 0.034, q[2]), Vector3(0.088, q[0], q[1]), P.WHITE_FUR_D, Vector3(q[3], 0, 0))
	_slab(mt, "MetalBoss", _oval(0.080, 0.080, -0.04), STEEL_D, "shield", 0.090, 0.055)
	_box(mt, "TeamBand", Vector3(0.025, 0.38, 0.09), Vector3(0.090, 0, 0.235), TEAM)


## 奈瑪（冰灣堡的雪境部落女領主，帶船獵海獸）：油亮的灰海豹皮連帽衣、骨釦，深藍防水圍裙
static func armor_c_naima(root: Node3D) -> void:
	_coat(root, {"coat": SEAL, "hem": P.WHITE_FUR_D, "arm": SEAL.lightened(0.05), "fore": Color(0.11, 0.17, 0.25), "vest": Color(0.11, 0.17, 0.25), "low": -0.36, "wide": 0.96, "w": 1.04, "shin": SEAL.darkened(0.2), "buckle": NationPartsC.ANTLER})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	for k in 4:
		_cyl(spine, "Bone", 0.014, 0.014, 0.11, Vector3(0, 0.10 + 0.085 * k, 0.206 - 0.008 * k), NationPartsC.ANTLER.lightened(0.15), Vector3(0, 0, 90))
	_loft(hips, "Apron", [[0.02, 0.216, 0.190], [-0.30, 0.292, 0.258]], Color(0.11, 0.17, 0.25), Vector2(-0.62, 0.62), 8)
	P._long_pelt(root, SEAL.darkened(0.15), SEAL.darkened(0.35), 0.94, 0.26)
	P._collar(root, P.WHITE_FUR, P.WHITE_FUR_D, Vector2(0.225, 0.175), 0.135, 0.455)
	for q in [[0.0, 1.0], [0.045, 0.85], [-0.045, 0.85]]:
		_cyl(spine, "Tusk", 0.004, 0.018, 0.12 * q[1], Vector3(q[0], 0.330, 0.232), NationPartsC.ANTLER.lightened(0.2), Vector3(180, 0, 0))
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.12, 0.078, 0.078], [-0.17, 0.108, 0.108], [-0.22, 0.078, 0.078]], P.WHITE_FUR_D)
		_loft(_j(root, "Knee" + s), "BootFur", [[0.02, 0.10, 0.11], [-0.04, 0.138, 0.148], [-0.12, 0.11, 0.12]], P.WHITE_FUR_D)
	P._marks(root, 0.222)


## 白毛滾邊的海豹皮兜帽、鬢邊兩條黑辮，臉頰兩點白色彩繪
static func head_c_naima(root: Node3D) -> void:
	var head := P._face_w(root, P.HAIR_BLACK)
	P._hair(head, P.HAIR_BLACK, 0.02, 0.95)
	_loft(head, "Hood", [[0.390, 0.03, 0.03, -0.03], [0.350, 0.120, 0.120, -0.03], [0.25, 0.165, 0.165, -0.03]], SEAL)
	_loft(head, "Hood", [[0.26, 0.165, 0.165, -0.03], [0.10, 0.172, 0.170, -0.03], [-0.05, 0.165, 0.150, -0.03]], SEAL, Vector2(0.85, TAU - 0.85))
	for k in 11:
		var a := lerpf(-2.25, 2.25, k / 10.0)
		_ball(head, "HatFur", Vector3(0.075, 0.075, 0.070), Vector3(sin(a) * 0.150, 0.155 + cos(a) * 0.155, 0.090), P.WHITE_FUR if k % 2 == 0 else P.WHITE_FUR_D)
	for s in [1.0, -1.0]:
		_box(head, "Paint", Vector3(0.022, 0.022, 0.02), Vector3(0.068 * s, 0.092, 0.116), P.WHITE_FUR.lightened(0.2))
		P._braid(_j(root, "Spine"), P.HAIR_BLACK, Vector3(0.100 * s, 0.500, 0.200), Vector3(0.0, -0.066, 0.012), 4, 0.075, NationPartsC.ANTLER)


## 小圓皮盾：海豹皮蒙面、骨白魚形
static func shield_c_naima(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.31, NationPartsC.ANTLER.darkened(0.25), SEAL.lightened(0.04), "Rim")
	_slab(mt, "Fish", [[-0.19, -0.02], [-0.08, 0.085], [0.06, 0.075], [0.135, 0.0], [0.215, 0.075], [0.200, -0.03], [0.215, -0.125], [0.135, -0.05], [0.06, -0.115], [-0.08, -0.115]], P.WHITE_FUR, "shield", 0.078, 0.014)
	_ball(mt, "Eye", Vector3(0.020, 0.032, 0.032), Vector3(0.096, -0.095, 0.010), DARK)
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.07), Vector3(0.092, 0, 0.19), TEAM)


## 魚叉：骨柄箍、單側兩道倒刺
static func weapon_c_naima(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Spear__Haft", 0.021, 0.024, 2.1, Vector3(0, 0.55, 0), WOOD.darkened(0.15))
	for y in [0.15, 1.05, 1.52]:
		_cyl(w, "Spear__Bone", 0.032, 0.032, 0.08, Vector3(0, y, 0), NationPartsC.ANTLER)
	_slab(w, "Spear__MetalBlade", [[-0.018, 1.56], [0.018, 1.56], [0.020, 1.64], [0.085, 1.61], [0.026, 1.72], [0.075, 1.70], [0.0, 1.90], [-0.026, 1.72]], BLADE, "blade", 0.0, 0.020)


## 尤爾格（雪環寨的雪境部落領主，養鹿人）：圓滾滾的雙層皮襖、鹿絨披肩，腰間套索與號角，騎馴鹿
static func armor_c_jorg(root: Node3D) -> void:
	var deer := Color(0.40, 0.32, 0.245)
	_coat(root, {"coat": deer, "hem": P.WHITE_FUR_D, "arm": deer.darkened(0.12), "fore": LEATHER_D, "vest": Color(0.22, 0.27, 0.31), "low": -0.38, "wide": 1.10, "w": 1.12, "shin": LEATHER, "buckle": NationPartsC.ANTLER})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	for y in [0.32, 0.22, 0.12]:
		_box(spine, "Weave", Vector3(0.26, 0.022, 0.02), Vector3(0, y, 0.214), Color(0.46, 0.16, 0.10) if y == 0.22 else P.WHITE_FUR_D, Vector3(-3, 0, 0))
	P._long_pelt(root, deer.lightened(0.10), deer.darkened(0.2), 1.06, 0.26)
	P._collar(root, deer.lightened(0.20), deer, Vector2(0.285, 0.21), 0.185, 0.43)
	for k in 3:
		_loft(hips, "Rope", [[0.030 - 0.030 * k, 0.248, 0.216], [0.012 - 0.030 * k, 0.258, 0.226], [0.000 - 0.030 * k, 0.248, 0.216]], STRAW.darkened(0.15 + 0.12 * (k % 2)))
	for k in 4:
		_ball(hips, "Bone", Vector3(0.085 - 0.016 * k, 0.075, 0.085 - 0.016 * k), Vector3(-0.255 - 0.010 * k * k, -0.03 - 0.055 * k, 0.110 + 0.020 * k), NationPartsC.ANTLER)
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[0.0, 0.11, 0.12], [-0.07, 0.155, 0.165], [-0.16, 0.12, 0.13]], P.WHITE_FUR_D)
	P._marks(root, 0.238)


## 尖頂氈帽、毛邊護耳、一圈紅織紋，圓臉、灰白大鬍
static func head_c_jorg(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_GREY, 1)
	_ball(head, "Beard", Vector3(0.25, 0.24, 0.16), Vector3(0, -0.045, 0.075), P.HAIR_WHITE)
	P._hair(head, P.HAIR_GREY, -0.04)
	_loft(head, "CapFur", [[0.275, 0.150, 0.155], [0.240, 0.182, 0.188], [0.200, 0.155, 0.160]], P.WHITE_FUR_D)
	var felt := Color(0.22, 0.27, 0.31)
	_loft(head, "Hat", [[0.470, 0.02, 0.02, -0.045], [0.430, 0.075, 0.075, -0.030], [0.350, 0.125, 0.128, -0.010], [0.265, 0.150, 0.154]], felt)
	_loft(head, "Weave", [[0.325, 0.137, 0.140, -0.006], [0.296, 0.145, 0.148, -0.004]], Color(0.46, 0.16, 0.10))
	for s in [1.0, -1.0]:
		_ball(head, "CapFur", Vector3(0.060, 0.20, 0.13), Vector3(0.150 * s, 0.120, -0.01), P.WHITE_FUR_D)
	_ball(head, "Tassel", Vector3(0.075, 0.075, 0.075), Vector3(0, 0.475, -0.050), P.WHITE_FUR)


# ---------------------------------------------------------------------------
# D 重步兵王國
# ---------------------------------------------------------------------------
## 哈爾斯坦（圓環寨酋長，主持集會、裁決糾紛）：鐵片甲外罩麻灰長袍，胸前大銅環，炭灰長披風
static func armor_d_halstein(root: Node3D) -> void:
	P._northern(root, {"body": D_IRON, "body2": NationPartsD.IRON_D, "tunic": OATH, "hem": NationPartsD.RED_D, "trim": P.OLD_GOLD, "arm": MAIL, "fore": D_IRON, "fore_n": "MetalBracer", "shin": LEATHER, "w": 1.14, "low": -0.48, "wide": 1.05})
	var spine := _j(root, "Spine")
	P._long_cape(root, Color(0.155, 0.155, 0.165), NationPartsD.RED_D, 1.08, 0.50)
	P._collar(root, Color(0.36, 0.345, 0.33), Color(0.24, 0.23, 0.22), Vector2(0.270, 0.20), 0.170, 0.45)
	for k in 14:         # 誓約環：一整圈扭銅
		var a := TAU * k / 14.0
		_ball(spine, "MetalOath", Vector3(0.046, 0.046, 0.034), Vector3(sin(a) * 0.092, 0.265 + cos(a) * 0.092, 0.222), P.OLD_GOLD if k % 2 == 0 else P.OLD_GOLD.darkened(0.3))
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.02, 0.132, 0.140], [-0.18, 0.136, 0.144], 3, D_IRON, NationPartsD.IRON_D)
	P._marks(root, 0.232)


## 禿頂、耳後灰長髮，灰鬍編成三股收進銅環，額上一圈細銅箍
static func head_d_halstein(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_GREY, 1)
	_ball(head, "FaceScalp", Vector3(0.262, 0.22, 0.268), Vector3(0, 0.205, -0.006), P.FACE)
	_ball(head, "Beard", Vector3(0.24, 0.20, 0.15), Vector3(0, -0.030, 0.078), P.HAIR_GREY)
	for k in 7:
		var a := lerpf(1.35, TAU - 1.35, k / 6.0)
		_ball(head, "Hair", Vector3(0.095, 0.26, 0.085), Vector3(sin(a) * 0.142, 0.04 - 0.02 * (k % 2), cos(a) * 0.130 - 0.03), P.HAIR_GREY if k % 2 == 0 else P.HAIR_GREY.darkened(0.18))
	for x in [-0.062, 0.0, 0.062]:
		P._braid(_j(root, "Spine"), P.HAIR_GREY, Vector3(x, 0.500, 0.255), Vector3(-x * 0.10, -0.060, 0.004), 3, 0.066, P.OLD_GOLD)
	_loft(head, "MetalCirclet", [[0.246, 0.139, 0.141, -0.006], [0.222, 0.142, 0.144, -0.006]], P.OLD_GOLD)


## 大圓盾：暗紅底、同心的兩圈骨白（圓寨的木牆），四個缺口斜著開
static func shield_d_halstein(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.38, D_IRON, NationPartsD.RED_D, "MetalRim")
	for q in [[0.285, 16], [0.175, 10]]:
		for k in int(q[1]):
			var a := TAU * (k + 0.5) / float(q[1])
			if absf(sin(2.0 * a)) > 0.93:
				continue
			_box(mt, "Palisade", Vector3(0.020, 0.080, 0.040), Vector3(0.084, sin(a) * q[0], cos(a) * q[0] - 0.02), D_BONE.darkened(0.12), Vector3(-rad_to_deg(a), 0, 0))
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.07), Vector3(0.100, 0, 0.245), TEAM)


## 茵格薇（孤礁寨女酋長，帶快船出海）：鎖甲短衣、海鴉灰短披肩，一邊護肩，腰纏漁網、掛鐵鉤
static func armor_d_ingvi(root: Node3D) -> void:
	P._northern(root, {"body": MAIL, "tunic": REEF, "hem": D_BONE.darkened(0.25), "trim": D_BONE, "arm": REEF.darkened(0.15), "arm_n": "Upper", "fore": LEATHER, "thigh": NationPartsD.HEMP_D, "shin": LEATHER, "w": 1.04, "low": -0.32, "wide": 0.95})
	NationPartsD._wraps(root, NationPartsD.HEMP)
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_loft(spine, "Vest", [[0.43, 0.210, 0.166], [0.27, 0.222, 0.192], [0.05, 0.200, 0.176]], LEATHER_D, Vector2(-1.9, 1.9), 14)
	P._long_cape(root, REEF.darkened(0.25), D_BONE.darkened(0.25), 0.96, 0.22, REEF.darkened(0.10))
	var sh := _j(root, "ShoulderL")
	_lames(sh, "MetalSleeve", [0.09, 0.120, 0.130], [-0.15, 0.140, 0.148], 3, D_IRON.lightened(0.05), NationPartsD.IRON_D)
	for k in 8:          # 漁網：斜掛在右胯
		_box(hips, "Net", Vector3(0.014, 0.24, 0.014), Vector3(-0.235 + 0.030 * (k % 4), -0.075, 0.170 + 0.022 * (k % 4)), STRAW.darkened(0.2), Vector3(-9, 0, 24 if k < 4 else -24))
	_cyl(hips, "MetalHook", 0.010, 0.010, 0.15, Vector3(0.250, -0.05, 0.130), STEEL_D)
	_ball(hips, "MetalHook", Vector3(0.075, 0.022, 0.022), Vector3(0.222, -0.125, 0.130), STEEL_D)
	P._marks(root, 0.215)


## 剃短的一側、另一側淡金長髮編成粗辮，鼻梁一道灰白彩繪，耳環
static func head_d_ingvi(root: Node3D) -> void:
	var hair := Color(0.50, 0.42, 0.29)
	var head := P._face_w(root, hair)
	_loft(head, "Stubble", [[0.30, 0.095, 0.098, -0.01], [0.22, 0.128, 0.130, -0.012], [0.05, 0.120, 0.124, -0.026]], hair.darkened(0.5), Vector2(1.05, TAU - 1.05))
	for q in [[0.045, 0.300, 0.030, 0.17], [0.085, 0.260, 0.075, 0.14], [0.115, 0.215, 0.010, 0.15], [0.060, 0.290, -0.060, 0.18], [0.115, 0.180, -0.070, 0.16], [0.020, 0.255, -0.110, 0.17], [0.125, 0.105, -0.055, 0.13]]:
		_ball(head, "Hair", Vector3(q[3], q[3] * 0.85, q[3]), Vector3(q[0], q[1], q[2]), hair)
	P._braid(_j(root, "Spine"), hair, Vector3(0.150, 0.560, 0.150), Vector3(-0.006, -0.075, 0.020), 6, 0.100, D_BONE)
	_box(head, "Paint", Vector3(0.185, 0.026, 0.02), Vector3(0, 0.105, 0.120), D_BONE)
	_ball(head, "MetalEarring", Vector3(0.032, 0.050, 0.032), Vector3(-0.135, 0.085, 0.01), STEEL)


## 圓盾：礁灰藍、兩片交錯的骨白鰭
static func shield_d_ingvi(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.34, NationPartsD.IRON_D, REEF, "MetalRim")
	_slab(mt, "Fin", [[-0.22, -0.10], [-0.02, 0.17], [0.03, -0.02], [0.02, -0.10]], D_BONE.darkened(0.10), "shield", 0.078, 0.014)
	_slab(mt, "Fin", [[0.03, -0.12], [0.13, 0.08], [0.16, -0.03], [0.22, -0.12]], D_BONE.darkened(0.10), "shield", 0.078, 0.014)
	_box(mt, "Water", Vector3(0.020, 0.46, 0.040), Vector3(0.086, 0, -0.165), D_BONE.darkened(0.25))
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.07), Vector3(0.096, 0, 0.225), TEAM)


## 艾斯基爾（鷹道堡酋長，山道突襲）：赤膊、交叉皮帶，整件披風縫滿棕白鷹羽，厚呢短裙
static func armor_d_eskil(root: Node3D) -> void:
	P._northern(root, {"body": P.FACE.darkened(0.06), "tunic": NationPartsD.OCHRE.darkened(0.30), "hem": D_PELT_D, "trim": P.OLD_GOLD, "arm": P.FACE.darkened(0.06), "arm_n": "FaceArm", "fore": LEATHER, "glove": P.FACE.darkened(0.06), "thigh": D_PELT_D, "shin": D_PELT, "w": 1.20, "low": -0.36, "wide": 1.04})
	var spine := _j(root, "Spine")
	for r in [34.0, -34.0]:
		_box(spine, "Strap", Vector3(0.060, 0.56, 0.42), Vector3(0, 0.20, 0), LEATHER_D, Vector3(0, 0, r))
	_cyl(spine, "MetalRing", 0.055, 0.055, 0.03, Vector3(0, 0.215, 0.218), D_IRON.lightened(0.15), Vector3(88, 0, 0))
	_box(_j(root, "Hips"), "MetalGirdle", Vector3(0.30, 0.10, 0.03), Vector3(0, 0.08, 0.208), D_IRON)
	_loft(_j(root, "Hips"), "Kilt", [[0.05, 0.262, 0.226], [-0.17, 0.318, 0.276], [-0.36, 0.352, 0.312]], NationPartsD.OCHRE.darkened(0.30))
	P._long_cape(root, EAGLE.darkened(0.15), D_BONE.darkened(0.15), 1.04, 0.30)
	P._feathers(root, EAGLE, D_BONE.darkened(0.12))
	for row in 3:        # 披風背面三排羽毛
		for k in 9:
			var a := lerpf(1.75, TAU - 1.75, (k + 0.5 * (row % 2)) / 8.5)
			var m := ProceduralRigs._joint(spine, "FeatherMount", Vector3(sin(a) * (0.335 + 0.012 * row), 0.36 - 0.125 * row, cos(a) * (0.290 + 0.034 * row) - 0.012 * row))
			m.rotation_degrees.y = rad_to_deg(a)
			m.rotate_object_local(Vector3.RIGHT, deg_to_rad(-14.0))
			_slab(m, "Feather", [[-0.040, 0.0], [0.040, 0.0], [0.046, -0.12], [0.0, -0.21], [-0.046, -0.12]], EAGLE.lightened(0.05) if (k + row) % 2 == 0 else EAGLE.darkened(0.25), "blade", 0.0, 0.016)
			_slab(m, "FeatherTip", [[-0.042, -0.135], [0.042, -0.135], [0.0, -0.215]], D_BONE.darkened(0.12), "blade", 0.0, 0.020)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "MetalArmring", [[0.10, 0.092, 0.092], [0.055, 0.090, 0.090]], P.OLD_GOLD)
		_loft(_j(root, "Knee" + s), "BootFur", [[0.0, 0.11, 0.12], [-0.06, 0.145, 0.155], [-0.15, 0.12, 0.13]], D_PELT)
	P._marks(root, 0.225)


## 鐵片拼的圓盔、眉心往下彎成鷹嘴的銅護鼻，栗色長髮與編起的短鬍
static func helm_d_eskil(root: Node3D) -> void:
	var hair := Color(0.27, 0.145, 0.07)
	var head := P._face_m(root, hair, 1)
	_ball(head, "Beard", Vector3(0.22, 0.16, 0.14), Vector3(0, -0.020, 0.080), hair)
	P._braid(head, hair, Vector3(0, -0.090, 0.130), Vector3(0, -0.055, 0.004), 2, 0.070, P.OLD_GOLD)
	P._hair(head, hair, -0.13, 1.0)
	_dome(head, D_IRON.darkened(0.15))
	_loft(head, "MetalBrow", [[0.245, 0.160, 0.166], [0.200, 0.166, 0.172]], P.OLD_GOLD.darkened(0.1))
	_box(head, "MetalRidge", Vector3(0.032, 0.035, 0.30), Vector3(0, 0.368, 0), P.OLD_GOLD.darkened(0.1))
	_box(head, "MetalBeak", Vector3(0.060, 0.085, 0.050), Vector3(0, 0.205, 0.182), P.OLD_GOLD, Vector3(-22, 0, 0))
	_box(head, "MetalBeak", Vector3(0.036, 0.075, 0.034), Vector3(0, 0.140, 0.186), P.OLD_GOLD, Vector3(14, 0, 0))


## 雙手長柄斧：半月形薄刃、柄上綁兩根鷹羽
static func weapon_d_eskil(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeTS__Haft", 0.027, 0.031, 1.30, Vector3(0, 0.27, 0), WOOD.darkened(0.1))
	for y in [-0.15, 0.25]:
		_cyl(w, "AxeTS__Wrap", 0.036, 0.036, 0.16, Vector3(0, y, 0), D_PELT_D)
	_box(w, "AxeTS__MetalCheek", Vector3(0.12, 0.15, 0.08), Vector3(0.01, 0.80, 0), D_IRON)
	_slab(w, "AxeTS__MetalBlade", [[0.05, 0.84], [0.17, 0.90], [0.245, 1.05], [0.345, 0.93], [0.375, 0.78], [0.335, 0.62], [0.235, 0.52], [0.17, 0.68], [0.05, 0.75]], BLADE, "blade", 0.0, 0.022)
	for s in [1.0, -1.0]:
		_slab(w, "AxeTS__Feather", [[-0.045, 0.70], [-0.020, 0.70], [-0.045 - 0.020 * s, 0.50], [-0.085 - 0.020 * s, 0.53]], D_BONE.darkened(0.08) if s > 0.0 else EAGLE, "blade", 0.02 * s, 0.012)


## 古德蒙（高岬王寨的老親王）：鎏金鐵片甲、深酒褐長袍，厚狼毛披肩、兩枚金扣，一條手鍊似的金環肩鍊
static func armor_d_gudmund(root: Node3D) -> void:
	var fur := Color(0.31, 0.29, 0.275)
	P._northern(root, {"body": P.OLD_GOLD.darkened(0.35), "body2": D_IRON, "tunic": HALL, "hem": P.OLD_GOLD.darkened(0.15), "trim": GOLD, "arm": HALL.darkened(0.1), "arm_n": "Upper", "fore": D_IRON, "fore_n": "MetalBracer", "shin": D_IRON, "shin_n": "MetalGreave", "w": 1.14, "low": -0.48, "wide": 1.08})
	var spine := _j(root, "Spine")
	P._long_cape(root, HALL.darkened(0.12), fur, 1.12, 0.52)
	P._collar(root, fur.lightened(0.10), fur.darkened(0.2), Vector2(0.290, 0.212), 0.195, 0.435)
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalClasp", 0.056, 0.060, 0.03, Vector3(0.125 * s, 0.355, 0.262), P.OLD_GOLD, Vector3(78, 12 * s, 0))
	for k in 6:
		_ball(spine, "MetalChain", Vector3(0.038, 0.034, 0.025), Vector3(-0.10 + 0.04 * k, 0.312 + 0.0055 * (k - 2.5) * (k - 2.5), 0.258), P.OLD_GOLD)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "MetalArmring", [[0.09, 0.090, 0.090], [0.040, 0.092, 0.092]], P.OLD_GOLD)
	P._scabbard(root, LEATHER_D, P.OLD_GOLD)
	P._marks(root, 0.250)


## 雪白長髮、修齊的白鬍，額上一條兩指寬的刻紋銀箍（比國王簡單）
static func head_d_gudmund(root: Node3D) -> void:
	var head := P._face_m(root, P.HAIR_WHITE, 1, P.FACE.darkened(0.05))
	_ball(head, "Beard", Vector3(0.23, 0.24, 0.15), Vector3(0, -0.050, 0.080), P.HAIR_WHITE)
	_cyl(head, "MetalTie", 0.040, 0.044, 0.04, Vector3(0, -0.150, 0.110), P.OLD_GOLD)
	P._hair(head, P.HAIR_WHITE, -0.14, 0.98)
	_loft(head, "MetalCirclet", [[0.258, 0.138, 0.140, -0.008], [0.206, 0.145, 0.147, -0.008]], STEEL_D)
	for k in 7:
		var a := lerpf(-1.1, 1.1, k / 6.0)
		_box(head, "MetalStud", Vector3(0.022, 0.030, 0.02), Vector3(sin(a) * 0.145, 0.232, cos(a) * 0.147 - 0.008), P.OLD_GOLD, Vector3(0, rad_to_deg(a), 0))


## 大圓盾：酒褐底、一艘側面的長船（弧形船身、方帆）
static func shield_d_gudmund(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.37, P.OLD_GOLD.darkened(0.2), HALL, "MetalRim")
	_slab(mt, "Ship", [[-0.27, 0.03], [-0.20, -0.09], [-0.10, -0.145], [0.10, -0.145], [0.20, -0.09], [0.27, 0.03], [0.225, 0.02], [0.17, -0.055], [-0.17, -0.055], [-0.225, 0.02]], D_BONE.darkened(0.08), "shield", 0.080, 0.014)
	_box(mt, "Mast", Vector3(0.018, 0.020, 0.23), Vector3(0.084, 0, 0.055), WOOD)
	_box(mt, "Sail", Vector3(0.022, 0.23, 0.115), Vector3(0.088, 0, 0.100), P.OLD_GOLD)
	_box(mt, "Sail", Vector3(0.024, 0.040, 0.115), Vector3(0.090, 0, 0.100), HALL.darkened(0.3))
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.07), Vector3(0.096, 0, 0.250), TEAM)


## 茹娜（急瀑寨女酋長，河谷獵手）：苔褐短衣、皮胸甲，水獺皮披肩，腰間掛一串銀魚與箭袋
static func armor_d_runa(root: Node3D) -> void:
	_coat(root, {"coat": MOSS, "hem": D_BONE.darkened(0.25), "arm": MOSS.darkened(0.12), "fore": LEATHER, "vest": LEATHER, "low": -0.34, "wide": 0.95, "w": 1.0, "thigh": NationPartsD.HEMP_D, "shin": LEATHER, "buckle": D_BONE.darkened(0.15)})
	NationPartsD._wraps(root, NationPartsD.HEMP_D)
	var otter := Color(0.20, 0.145, 0.11)
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	P._long_pelt(root, otter, otter.darkened(0.3), 0.94, 0.28)
	P._collar(root, otter.lightened(0.08), otter.darkened(0.2), Vector2(0.250, 0.19), 0.135, 0.385)
	for s in [1.0, -1.0]:
		_box(spine, "Lace", Vector3(0.018, 0.27, 0.02), Vector3(0.040 * s, 0.20, 0.190), D_BONE.darkened(0.2), Vector3(-5, 0, 13 * s))
	for k in 3:
		_ball(hips, "MetalFish", Vector3(0.036, 0.135, 0.050), Vector3(0.215 + 0.018 * k, -0.060 - 0.018 * k, 0.165 - 0.040 * k), STEEL)
	P._marks(root, 0.205)


## 紅褐長髮鬆鬆束在一側，草編髮帶插兩根翠鳥羽
static func head_d_runa(root: Node3D) -> void:
	var hair := Color(0.34, 0.155, 0.075)
	var head := P._face_w(root, hair)
	P._hair(head, hair, -0.02, 1.0)
	for k in 6:
		_ball(_j(root, "Spine"), "Hair", Vector3(0.105 - 0.010 * k, 0.095, 0.090), Vector3(-0.185 + 0.008 * k, 0.500 - 0.066 * k, 0.110 + 0.024 * k - 0.0015 * k * k), hair if k % 2 == 0 else hair.darkened(0.15))
	_loft(head, "Headband", [[0.244, 0.138, 0.139, -0.008], [0.212, 0.142, 0.143, -0.008]], STRAW.darkened(0.2))
	for k in 2:
		var m := ProceduralRigs._joint(head, "FeatherMount", Vector3(0.135, 0.225, -0.030 - 0.035 * k))
		m.rotation_degrees = Vector3(-28 - 14 * k, 90, 0)
		_slab(m, "Feather", [[-0.016, 0.0], [0.016, 0.0], [0.032, 0.14], [0.0, 0.23], [-0.032, 0.14]], Color(0.12, 0.36, 0.42) if k == 0 else D_BONE, "blade", 0.0, 0.014)


## 小圓盾：苔褐底、三道骨白的水瀑，底下一團水花
static func shield_d_runa(root: Node3D) -> void:
	var mt := NationPartsD._round(root, 0.29, NationPartsD.HEMP_D, MOSS, "Rim")
	for q in [[-0.085, 0.20], [0.0, 0.27], [0.085, 0.20]]:
		_box(mt, "Fall", Vector3(0.018, 0.040, q[1]), Vector3(0.084, q[0], 0.015), Color(0.52, 0.62, 0.64))
	for q in [[-0.120, -0.120], [-0.045, -0.145], [0.045, -0.145], [0.120, -0.120]]:
		_ball(mt, "Foam", Vector3(0.026, 0.090, 0.070), Vector3(0.088, q[0], q[1]), D_BONE)
	_box(mt, "TeamBand", Vector3(0.025, 0.26, 0.065), Vector3(0.092, 0, 0.180), TEAM)
