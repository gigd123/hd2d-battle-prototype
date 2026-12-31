class_name LordParts5
extends NationRigs
## Leo 2026-12-31 指定的兩位領主：謝弗（A，代號 a_cheff）、泰特（C，代號 c_ttt1619），以及承胤的夥伴彭季楚（b_pengjichu）。格式同 lord_parts.gd，共用零件借 LordParts、LordParts3。
## 年紀、身形、性格、武器照 Leo 的文字；配色、徽記、頭髮鬍子是照兩國風格自訂的暫定設計，沒有參考圖，也沒有參考特定人物或作品。

const P := preload("res://tools/sprite_baker/lord_parts.gd")
const L3 := preload("res://tools/sprite_baker/lord_parts_3.gd")

const SETS := {
	"z_a_cheff": ["armor_a_cheff", "head_a_cheff", "shield_a_cheff", "a_:weapon_sword", "a_:lance_plain"],
	"z_c_ttt1619": ["armor_c_ttt1619", "head_c_ttt1619", "weapon_c_ttt1619", "w_:bow_b_xuzhong"],
	"z_b_pengjichu": ["armor_b_pengjichu", "head_b_pengjichu", "weapon_b_pengjichu"],
}
const KEEP_PARTS := {"z_a_cheff": ["GSword_"], "z_c_ttt1619": ["Xbow_"]}

const TIDE := Color(0.075, 0.235, 0.255)      # 謝弗：深青
const PEWTER := Color(0.43, 0.44, 0.45)       # 錫灰
const FELT := Color(0.30, 0.335, 0.37)        # 泰特：灰藍厚呢
const PELT := Color(0.40, 0.315, 0.235)       # 淺褐毛皮
const PELT_D := Color(0.285, 0.215, 0.155)
const MULBERRY := Color(0.27, 0.075, 0.125)   # 彭季楚：桑紫紅
const BRASS := Color(0.50, 0.34, 0.12)


## 拱心石：上寬下窄的梯形，謝弗的徽記（穩穩卡在正中間）
static func _keystone(s: float, y: float) -> Array:
	return [[-0.105 * s, y + 0.100 * s], [0.105 * s, y + 0.100 * s], [0.062 * s, y - 0.110 * s], [-0.062 * s, y - 0.110 * s]]


## 謝弗（將近四十、務實冷靜，指揮型）：沒有金飾的標準板甲、深青罩袍與及膝披風，胸前一塊象牙白拱心石，腰間插著指揮短杖與文書筒
static func armor_a_cheff(root: Node3D) -> void:
	P._plate(root, {"c": A_PLATE, "cd": A_PLATE_D, "trim": PEWTER, "cloth": TIDE, "hem": A_IVORY.darkened(0.25), "w": 1.05, "pad": 1.0, "skirt": -0.36})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_loft(spine, "Tabard", [[0.38, 0.224, 0.182], [0.25, 0.232, 0.206], [0.02, 0.202, 0.178]], TIDE, Vector2(-1.05, 1.05), 12)
	_loft(hips, "Tabard", [[-0.02, 0.222, 0.196], [-0.34, 0.294, 0.262]], TIDE, Vector2(-0.95, 0.95), 12)
	_slab(spine, "Keystone", _keystone(1.05, 0.225), A_IVORY.darkened(0.08), "blade", 0.212, 0.016)
	P._long_cape(root, TIDE, A_IVORY.darkened(0.25), 1.04, 0.45, TIDE.darkened(0.25))
	for s in [1.0, -1.0]:
		_box(spine, "MetalClasp", Vector3(0.055, 0.055, 0.03), Vector3(0.140 * s, 0.425, 0.172), PEWTER, Vector3(-14, 18 * s, 0))
	# 右腰：指揮短杖（兩頭包錫）、皮製文書筒
	var q := ProceduralRigs._joint(hips, "BatonMount", Vector3(-0.225, 0.02, 0.060))
	q.rotation_degrees = Vector3(18, 0, -10)
	_cyl(q, "Baton", 0.022, 0.022, 0.34, Vector3(0, 0.03, 0), WOOD.darkened(0.35))
	for y in [-0.14, 0.20]:
		_cyl(q, "MetalBatonCap", 0.030, 0.030, 0.05, Vector3(0, y, 0), A_IVORY.darkened(0.10))
	_cyl(q, "ScrollCase", 0.040, 0.040, 0.24, Vector3(-0.01, -0.06, -0.085), LEATHER)
	P._marks(root, 0.212)


## 深褐短髮、鬢角灰白，修得整齊的短鬍，眉毛平直；不戴頭盔，鎖甲頭巾推到頸後
static func head_a_cheff(root: Node3D) -> void:
	var hair := Color(0.165, 0.125, 0.095)
	var grey := Color(0.40, 0.385, 0.37)
	var head := P._face_m(root, hair, 0)
	P._hair(head, hair, 0.03, 1.02)
	for q in [[-0.055, 0.306, 0.055], [0.015, 0.318, 0.050], [0.075, 0.300, 0.040], [0.0, 0.322, -0.040]]:      # 往旁邊梳平
		_ball(head, "Hair", Vector3(0.125, 0.050, 0.130), Vector3(q[0], q[1], q[2]), hair.lightened(0.04), Vector3(-12, 0, -70.0 * q[0]))
	_loft(head, "Beard", [[0.082, 0.124, 0.134, 0.004], [0.015, 0.114, 0.130, 0.010], [-0.028, 0.066, 0.092, 0.022]], hair.lightened(0.05), Vector2(-1.35, 1.35), 12)
	_box(head, "Beard", Vector3(0.100, 0.022, 0.03), Vector3(0, 0.082, 0.132), hair)
	_box(head, "Mouth", Vector3(0.056, 0.014, 0.02), Vector3(0, 0.060, 0.143), Color(0.50, 0.29, 0.23))
	for s in [1.0, -1.0]:
		_ball(head, "HairGrey", Vector3(0.034, 0.105, 0.062), Vector3(0.119 * s, 0.160, 0.052), grey)
		_box(head, "HairBrow", Vector3(0.062, 0.020, 0.024), Vector3(0.056 * s, 0.184, 0.133), hair)
	_loft(head, "MailCoif", [[0.02, 0.150, 0.150, -0.02], [-0.05, 0.200, 0.172], [-0.10, 0.228, 0.186]], MAIL)


## 深青騎士盾、錫灰邊、正中一塊象牙白拱心石
static func shield_a_cheff(root: Node3D) -> void:
	var mt := P._heater(root, PEWTER, TIDE)
	_slab(mt, "Keystone", _keystone(1.45, -0.055), A_IVORY.darkened(0.08), "shield", 0.082, 0.016)


## 泰特（務實溫厚的貴族，胖大）：冷銀板甲包著圓肚子、灰藍厚呢罩袍；一般貴族披白毛，他披部落常見的褐色毛皮，腰帶上掛鹿角扣
static func armor_c_ttt1619(root: Node3D) -> void:
	var c: Color = NationPartsC.C_PLATE
	var cd: Color = NationPartsC.C_IRON
	P._plate(root, {"c": c, "cd": cd, "trim": C_SILVER, "cloth": FELT, "hem": PELT, "w": 1.24, "pad": 1.10, "skirt": -0.38})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	for k in 4:              # 肚子
		var y := 0.270 - 0.075 * k
		var r: float = [0.210, 0.234, 0.243, 0.234][k]
		_loft(spine, "MetalBelly", [[y, r, r * 0.91, 0.021], [y - 0.082, r + 0.010, (r + 0.010) * 0.91, 0.027]], c if k % 2 == 0 else cd)
	_loft(hips, "Belt", [[0.150, 0.244, 0.221, 0.020], [0.040, 0.252, 0.228, 0.020]], LEATHER)
	_cyl(hips, "MetalBuckle", 0.066, 0.072, 0.04, Vector3(0, 0.090, 0.258), C_SILVER, Vector3(88, 0, 0))
	for s in [1.0, -1.0]:              # 鹿角扣
		_cyl(hips, "Antler", 0.006, 0.018, 0.13, Vector3(0.095 * s, 0.125, 0.258), L3.OAT.lightened(0.35), Vector3(0, 0, -48 * s))
		_cyl(hips, "Antler", 0.005, 0.012, 0.06, Vector3(0.090 * s, 0.155, 0.258), L3.OAT.lightened(0.35), Vector3(0, 0, 8 * s))
	P._long_pelt(root, PELT, PELT_D, 1.08, 0.36)
	P._collar(root, PELT.lightened(0.12), PELT, Vector2(0.275, 0.205), 0.175, 0.450)
	P._marks(root, 0.262)
	L3._stout(root)


## 圓臉、笑彎的眼睛、麥色短鬍，戴一頂護耳往上翻的毛邊帽
static func head_c_ttt1619(root: Node3D) -> void:
	var hair := Color(0.42, 0.29, 0.155)
	var skin := P.FACE.lightened(0.03)
	var head := P._face_m(root, hair, 0, skin)
	_ball(head, "FaceCheek", Vector3(0.298, 0.215, 0.250), Vector3(0, 0.085, 0.010), skin)
	_loft(head, "Beard", [[0.070, 0.146, 0.132, 0.006], [0.000, 0.138, 0.140, 0.012], [-0.050, 0.080, 0.100, 0.026]], hair, Vector2(-1.45, 1.45), 12)
	for s in [1.0, -1.0]:
		_ball(head, "FaceCheek", Vector3(0.080, 0.066, 0.040), Vector3(0.082 * s, 0.108, 0.120), Color(0.64, 0.36, 0.28))
		_box(head, "Eye", Vector3(0.038, 0.022, 0.03), Vector3(0.056 * s, 0.144, 0.130), DARK, Vector3(0, 0, -10 * s))
		_box(head, "Beard", Vector3(0.060, 0.024, 0.03), Vector3(0.030 * s, 0.076, 0.144), hair.darkened(0.12), Vector3(0, 0, -10 * s))
	P._hair(head, hair, 0.02, 1.05)
	_loft(head, "Hat", [[0.385, 0.02, 0.02], [0.360, 0.110, 0.114], [0.290, 0.150, 0.154], [0.235, 0.154, 0.158]], FELT)
	for k in 11:
		var a := TAU * k / 11.0
		_ball(head, "FurBrim", Vector3(0.105, 0.088, 0.085), Vector3(sin(a) * 0.152, 0.240, cos(a) * 0.156), PELT.lightened(0.12) if k % 2 == 0 else PELT, Vector3(0, rad_to_deg(a), 0))
	_loft(head, "TeamBand", [[0.312, 0.146, 0.150], [0.280, 0.156, 0.160]], TEAM)


## 雙手斧：木柄纏冰藍皮條、冷銀單刃，刃面一道雪峰刻紋
static func weapon_c_ttt1619(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeTS__Haft", 0.029, 0.033, 1.38, Vector3(0, 0.29, 0), WOOD.darkened(0.10))
	for y in [-0.12, 0.32]:
		_cyl(w, "AxeTS__Wrap", 0.038, 0.038, 0.16, Vector3(0, y, 0), C_ICE_D)
	_box(w, "AxeTS__MetalCheek", Vector3(0.14, 0.18, 0.09), Vector3(0.0, 0.83, 0), C_SILVER)
	_slab(w, "AxeTS__MetalBlade", [[0.05, 0.92], [0.20, 0.96], [0.34, 1.08], [0.405, 0.95], [0.425, 0.82], [0.395, 0.68], [0.32, 0.55], [0.20, 0.69], [0.05, 0.75]], C_SILVER, "blade", 0.0, 0.028)
	_slab(w, "AxeTS__MetalEdge", [[0.34, 1.08], [0.405, 0.95], [0.425, 0.82], [0.395, 0.68], [0.32, 0.55], [0.345, 0.70], [0.360, 0.82], [0.350, 0.94]], BLADE, "blade", 0.0, 0.034)
	_slab(w, "AxeTS__MetalPeak", [[0.13, 0.75], [0.30, 0.75], [0.255, 0.86], [0.225, 0.81], [0.185, 0.89]], P.WHITE_FUR.lightened(0.12), "blade", 0.0, 0.036)
	_box(w, "AxeTS__MetalPoll", Vector3(0.08, 0.10, 0.09), Vector3(-0.100, 0.83, 0), NationPartsC.C_IRON)
	_cyl(w, "AxeTS__MetalButt", 0.026, 0.038, 0.09, Vector3(0, -0.42, 0), C_SILVER)


## 彭季楚（承胤富戶的么子，敦厚、愛錢，喜歡衝第一個）：料子好的桑紫紅袍、黑鐵札甲胸前一面黃銅護心鏡，短披風；腰帶上一串銅錢、一只鼓鼓的錢袋
static func armor_b_pengjichu(root: Node3D) -> void:
	P._lamellar(root, {"c": B_IRON_L, "cd": B_IRON, "trim": BRASS, "robe": MULBERRY, "belt": LEATHER_D, "w": 1.16})
	var spine := _j(root, "Spine")
	_cyl(spine, "MetalMirrorRim", 0.128, 0.138, 0.032, Vector3(0, 0.285, 0.176), BRASS.darkened(0.25), Vector3(86, 0, 0))
	_cyl(spine, "MetalMirror", 0.098, 0.106, 0.032, Vector3(0, 0.288, 0.192), BRASS, Vector3(86, 0, 0))
	P._long_cape(root, MULBERRY, BRASS, 1.04, 0.52, MULBERRY.darkened(0.25))
	var hips := _j(root, "Hips")
	_ball(hips, "Purse", Vector3(0.130, 0.150, 0.110), Vector3(0.190, -0.050, 0.150), LEATHER)
	_cyl(hips, "PurseTie", 0.030, 0.042, 0.045, Vector3(0.190, 0.030, 0.150), BRASS)
	for k in 5:
		_cyl(hips, "MetalCoin", 0.036, 0.036, 0.026, Vector3(-0.175, 0.030 - 0.042 * k, 0.185 + 0.006 * k), BRASS.lightened(0.22 if k % 2 == 0 else 0.05), Vector3(78, 0, 0))
	P._marks(root, 0.222)


## 寬臉、濃眉、下巴一圈短鬍渣，頭髮束成髻，套一個小銅冠；不戴頭盔
static func head_b_pengjichu(root: Node3D) -> void:
	var skin := P.FACE.darkened(0.04)
	var head := P._face_m(root, P.HAIR_BLACK, 0, skin)
	_ball(head, "FaceCheek", Vector3(0.272, 0.190, 0.236), Vector3(0, 0.085, 0.010), skin)
	P._hair(head, P.HAIR_BLACK, 0.04, 1.05)
	_loft(head, "Beard", [[0.045, 0.122, 0.124, 0.008], [0.000, 0.108, 0.122, 0.014], [-0.030, 0.066, 0.090, 0.024]], P.HAIR_BLACK.lightened(0.05), Vector2(-1.20, 1.20), 12)
	_box(head, "Mouth", Vector3(0.062, 0.014, 0.02), Vector3(0, 0.066, 0.138), Color(0.50, 0.27, 0.21))
	for s in [1.0, -1.0]:
		_box(head, "HairBrow", Vector3(0.070, 0.026, 0.024), Vector3(0.054 * s, 0.182, 0.120), P.HAIR_BLACK, Vector3(0, 0, 5 * s))
	_ball(head, "Hair", Vector3(0.115, 0.125, 0.115), Vector3(0, 0.355, -0.035), P.HAIR_BLACK)
	_cyl(head, "MetalCrown", 0.050, 0.064, 0.060, Vector3(0, 0.322, -0.035), BRASS.lightened(0.12))
	_box(head, "MetalPin", Vector3(0.230, 0.018, 0.018), Vector3(0, 0.352, -0.035), BRASS.lightened(0.20))
	_loft(head, "TeamBand", [[0.246, 0.141, 0.143, -0.008], [0.212, 0.144, 0.146, -0.008]], TEAM)


## 馬上一把戟（平舉衝鋒與掄砍畫成同一把，所以騎槍那層也放一份）；步戰用寬刃雙手劍，黃銅護手、桑紫纏柄
static func weapon_b_pengjichu(root: Node3D) -> void:
	NationPartsB.weapon_ji_hongyi(root)
	var w := _j(root, "WeaponMount")
	for m in w.get_children():
		var n := String(m.name)
		if not n.begins_with("Ji__"):
			continue
		if n.contains("Tassel"):
			NationPartsB._paint(m, MULBERRY.lightened(0.10))
		elif n.contains("Collar") or n.contains("Butt"):
			NationPartsB._paint(m, BRASS)
		var twin := m.duplicate()
		w.add_child(twin)
		twin.name = "Lance__" + n.substr(4)
	_cyl(w, "GSword__Grip", 0.023, 0.024, 0.36, Vector3(0, -0.09, 0), MULBERRY)
	_box(w, "GSword__MetalGuard", Vector3(0.22, 0.060, 0.07), Vector3(0, 0.110, 0), BRASS)
	_ball(w, "GSword__MetalPommel", Vector3(0.090, 0.075, 0.060), Vector3(0, -0.29, 0), BRASS)
	_slab(w, "GSword__MetalBlade", [[-0.062, 0.12], [0.062, 0.12], [0.058, 1.10], [0.0, 1.26], [-0.058, 1.10]], BLADE, "blade", 0.0, 0.022)
	_box(w, "GSword__MetalRidge", Vector3(0.018, 0.88, 0.034), Vector3(0, 0.58, 0), STEEL_D)
