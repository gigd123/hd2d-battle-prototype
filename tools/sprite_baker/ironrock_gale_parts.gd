class_name IronrockGaleParts
extends NationRigs
## A 瓦爾德馬克的兩支領主私兵與「鐵岩」克里斯（2026-12-27）。格式同 lord_parts.gd。愛德華本人的外型在 lord_parts_3.gd。
## 裝備種類、鐵岩鎧甲以灰色為主、克里斯的年紀照 Leo 的文字設定；其他外型是照 A 國板甲騎士自訂的，沒有參考圖，也沒有參考特定人物或作品。
## 疾風：愛德華的象牙白與琥珀色、往後掠的甲片與飄帶、盾上三道風紋。
## 鐵岩：岩灰與深灰、有稜有角的厚甲、盾上一道山脊，沒有金飾。

const P := preload("res://tools/sprite_baker/lord_parts.gd")
const L3 := preload("res://tools/sprite_baker/lord_parts_3.gd")

const SETS := {
	"k_a_gale": ["armor_gale", "helm_gale", "shield_gale", "a_:weapon_sword", "lance_gale"],
	"k_a_ironrock": ["armor_ironrock", "helm_ironrock", "shield_ironrock", "weapon_ironrock", "w_:bow_b_xuzhong"],
	"k_a_chris": ["armor_chris", "head_chris", "shield_chris", "weapon_ironrock", "w_:bow_b_xuzhong"],
}
const KEEP_PARTS := {"k_a_gale": ["GSword_"], "k_a_ironrock": ["Xbow_"], "k_a_chris": ["Xbow_"]}

const IVORY := Color(0.80, 0.765, 0.66)
const AMBER := Color(0.56, 0.29, 0.075)       # 同愛德華的披風
const GALE_STEEL := Color(0.50, 0.535, 0.60)
const ROCK := Color(0.335, 0.345, 0.365)      # 岩灰
const ROCK_L := Color(0.45, 0.46, 0.48)
const ROCK_D := Color(0.215, 0.225, 0.245)
const SLATE := Color(0.155, 0.165, 0.185)     # 深灰布
const ORE := Color(0.60, 0.62, 0.64)          # 銀礦色


# ---------------------------------------------------------------------------
# 疾風騎士
# ---------------------------------------------------------------------------
## 比重裝騎士輕一號的亮板甲、象牙白短罩袍、肩甲與肘甲往後掠出尖角，披風裁成三條飄帶
static func armor_gale(root: Node3D) -> void:
	P._plate(root, {"c": GALE_STEEL, "cd": A_PLATE_D, "trim": AMBER.lightened(0.12), "cloth": IVORY, "hem": AMBER, "w": 0.99, "pad": 0.92, "skirt": -0.28})
	var spine := _j(root, "Spine")
	_loft(spine, "Tabard", [[0.38, 0.224, 0.182], [0.25, 0.232, 0.206], [0.02, 0.202, 0.178]], IVORY, Vector2(-0.95, 0.95), 12)
	for k in 3:                        # 胸前三道斜的風紋
		_box(spine, "Gust", Vector3(0.20 - 0.045 * k, 0.026, 0.02), Vector3(-0.015 + 0.018 * k, 0.285 - 0.065 * k, 0.212 - 0.004 * k), AMBER, Vector3(-6, 0, 16))
	for s in [1.0, -1.0]:
		var n := "L" if s > 0.0 else "R"
		for k in 3:                    # 往後掠的肩翼
			_box(_j(root, "Shoulder" + n), "MetalFin", Vector3(0.026, 0.085 - 0.012 * k, 0.20), Vector3((0.10 + 0.022 * k) * s, 0.115 - 0.060 * k, -0.115), GALE_STEEL.lightened(0.08) if k % 2 == 0 else A_PLATE_D, Vector3(24, -10 * s, 0))
		_cyl(_j(root, "Elbow" + n), "MetalElbowTip", 0.004, 0.050, 0.13, Vector3(0.03 * s, 0.03, -0.11), GALE_STEEL, Vector3(-105, 0, 0))
	for q in [[-0.19, AMBER, -0.12], [0.0, IVORY.darkened(0.12), -0.20], [0.19, AMBER, -0.12]]:
		var a: float = PI + q[0] * 2.1
		_loft(spine, "Cape", [[0.46, 0.225, 0.155], [0.22, 0.275, 0.245, -0.02], [q[2], 0.335, 0.32, -0.075]], q[1], Vector2(a - 0.17, a + 0.17), 4)
	_loft(spine, "CapeCollar", [[0.50, 0.150, 0.130], [0.43, 0.228, 0.162]], AMBER, Vector2(1.9, TAU - 1.9), 12)
	P._marks(root, 0.205)


## 後掠的尖尾盔：兩側各一片鋼翼、水平眼縫、盔頂一束往後飄的長纓
static func helm_gale(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalSkull", [[0.42, 0.012, 0.012, -0.075], [0.35, 0.085, 0.100, -0.035], [0.24, 0.140, 0.152], [0.06, 0.142, 0.150], [-0.05, 0.118, 0.125]], GALE_STEEL)
	_loft(head, "MetalGorget", [[0.02, 0.135, 0.14], [-0.08, 0.17, 0.15]], A_PLATE_D)
	_cyl(head, "MetalSnout", 0.020, 0.108, 0.11, Vector3(0, 0.095, 0.165), GALE_STEEL.lightened(0.05), Vector3(98, 0, 0))
	_box(head, "Slit", Vector3(0.19, 0.030, 0.05), Vector3(0, 0.200, 0.135), DARK)
	_loft(head, "MetalBand", [[0.268, 0.139, 0.151], [0.236, 0.146, 0.158]], AMBER.lightened(0.12))
	for s in [1.0, -1.0]:
		for k in 3:
			_box(head, "MetalWing", Vector3(0.020, 0.048, 0.25 - 0.045 * k), Vector3((0.150 + 0.006 * k) * s, 0.285 - 0.058 * k, -0.085), IVORY.lightened(0.05) if k == 1 else GALE_STEEL.lightened(0.10), Vector3(22 - 5 * k, -9 * s, 0))
	for k in 7:
		var t := k / 6.0
		_ball(head, "TeamPlume", Vector3(0.085 - 0.025 * t, 0.115 - 0.045 * t, 0.15), Vector3(0, 0.435 - 0.115 * t * t, -0.07 - 0.36 * t), TEAM, Vector3(-14 * t, 0, 0))


## 象牙白騎士盾、鋼邊，三道往上捲的琥珀色風紋
static func shield_gale(root: Node3D) -> void:
	var mt := P._heater(root, GALE_STEEL, IVORY)
	for k in 3:
		var y0 := -0.185 + 0.055 * k
		var z0 := -0.215 + 0.125 * k
		var w := 0.20 + 0.055 * k
		_box(mt, "Gust", Vector3(0.020, w, 0.036), Vector3(0.084, y0 + w * 0.5 - 0.02, z0), AMBER)
		for m in 5:                    # 尾端往上捲
			var a := lerpf(0.0, 3.6, m / 4.0)
			_ball(mt, "Gust", Vector3(0.022, 0.040, 0.040), Vector3(0.084, y0 + w - 0.02 + 0.042 * sin(a), z0 + 0.042 - 0.042 * cos(a)), AMBER)


## 象牙白桿、琥珀色斜紋，槍頭下兩條細長的飄旗
static func lance_gale(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	for k in 12:
		var rr := lerpf(0.037, 0.024, k / 11.0)
		_cyl(w, "Lance__Haft", rr - 0.001, rr, 0.177, Vector3(0, -0.4125 + 0.175 * k, 0), AMBER if k % 4 == 3 else IVORY)
	_cyl(w, "Lance__MetalVamplate", 0.032, 0.105, 0.15, Vector3(0, 0.16, 0), GALE_STEEL)
	_cyl(w, "Lance__MetalHead", 0.0, 0.040, 0.30, Vector3(0, 1.75, 0), BLADE)
	_box(w, "Lance__PennonCloth", Vector3(0.34, 0.055, 0.014), Vector3(0.18, 1.54, 0), AMBER, Vector3(0, 0, -8))
	_box(w, "Lance__PennonCloth", Vector3(0.28, 0.050, 0.014), Vector3(0.15, 1.45, 0), IVORY, Vector3(0, 0, -14))


# ---------------------------------------------------------------------------
# 鐵岩騎士與「鐵岩」克里斯
# ---------------------------------------------------------------------------
## 一塊塊疊起來的方稜厚甲（軀幹、肩、膝），k = 甲片大小
static func _rock_plate(root: Node3D, k: float, trim: Color) -> void:
	P._plate(root, {"c": ROCK, "cd": ROCK_D, "trim": trim, "cloth": SLATE, "hem": ROCK_D, "w": 1.14, "pad": 1.02 * k, "skirt": -0.33})
	var spine := _j(root, "Spine")
	for q in [[0.0, 0.345, 0.205, 0.135, 0.150, 0.0], [0.098, 0.240, 0.190, 0.120, 0.120, 16.0], [-0.098, 0.240, 0.190, 0.120, 0.120, -16.0], [0.0, 0.150, 0.190, 0.165, 0.085, 0.0]]:
		_box(spine, "MetalSlab", Vector3(q[3], q[4], 0.050), Vector3(q[0], q[1], q[2] - 0.012), ROCK_L if q[0] == 0.0 else ROCK, Vector3(-6, q[5] * 1.6, 0))
	for s in [1.0, -1.0]:
		var n := "L" if s > 0.0 else "R"
		var sh := _j(root, "Shoulder" + n)
		_box(sh, "MetalBlock", Vector3(0.225, 0.105, 0.265) * k, Vector3(0.045 * s, 0.105, 0), ROCK_L, Vector3(0, 0, -20 * s))
		_box(sh, "MetalBlock", Vector3(0.195, 0.095, 0.235) * k, Vector3(0.090 * s, 0.020, 0), ROCK, Vector3(0, 0, -34 * s))
		_box(sh, "MetalBlock", Vector3(0.150, 0.080, 0.205) * k, Vector3(0.108 * s, -0.065, 0), ROCK_D, Vector3(0, 0, -50 * s))
		_box(_j(root, "Knee" + n), "MetalKneeBlock", Vector3(0.165, 0.150, 0.085), Vector3(0, 0.01, 0.105), ROCK_L, Vector3(0, 0, 45))
		_box(_j(root, "Elbow" + n), "MetalElbowBlock", Vector3(0.080, 0.120, 0.150), Vector3(0.070 * s, 0.02, 0), ROCK_L)


static func armor_ironrock(root: Node3D) -> void:
	_rock_plate(root, 1.0, ROCK_L)
	var hips := _j(root, "Hips")
	for s in [1.0, -1.0]:
		_box(hips, "MetalTassetBlock", Vector3(0.150, 0.190, 0.040), Vector3(0.135 * s, -0.115, 0.205), ROCK, Vector3(-14, 26 * s, 0))
	var spine := _j(root, "Spine")
	_loft(spine, "Cape", [[0.47, 0.225, 0.155], [0.24, 0.270, 0.240, -0.02], [-0.06, 0.315, 0.295, -0.06]], SLATE, Vector2(2.1, TAU - 2.1), 12)
	_loft(spine, "CapeEdge", [[-0.05, 0.320, 0.300, -0.06], [-0.10, 0.328, 0.308, -0.065]], ROCK_L, Vector2(2.1, TAU - 2.1), 12)
	_box(spine, "TeamSash", Vector3(0.14, 0.30, 0.03), Vector3(0, 0.12, -0.295), TEAM, Vector3(9, 0, 0))
	P._marks(root, 0.232)


## 平頂方盔：前面一道直稜、十字眼縫、盔頂一圈缺口像岩頂
static func helm_ironrock(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalSkull", [[0.385, 0.105, 0.110], [0.375, 0.138, 0.146], [0.20, 0.152, 0.162], [-0.02, 0.142, 0.158], [-0.07, 0.120, 0.130]], ROCK)
	_loft(head, "MetalGorget", [[0.0, 0.150, 0.155], [-0.09, 0.195, 0.175]], ROCK_D)
	_box(head, "MetalRidge", Vector3(0.042, 0.35, 0.045), Vector3(0, 0.165, 0.160), ROCK_L)
	_box(head, "MetalBrow", Vector3(0.270, 0.048, 0.040), Vector3(0, 0.252, 0.146), ROCK_L)
	for s in [1.0, -1.0]:
		_box(head, "Slit", Vector3(0.090, 0.028, 0.04), Vector3(0.068 * s, 0.208, 0.147), DARK)
		for y in [0.115, 0.065]:
			_box(head, "Slit", Vector3(0.028, 0.026, 0.03), Vector3(0.070 * s, y, 0.147), DARK)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		_box(head, "MetalCrag", Vector3(0.072, 0.050 + 0.028 * (k % 3), 0.045), Vector3(sin(a) * 0.115, 0.400, cos(a) * 0.121), ROCK_L if k % 2 == 0 else ROCK, Vector3(0, rad_to_deg(a), 0))
	_loft(head, "TeamBand", [[0.340, 0.148, 0.157], [0.292, 0.152, 0.161]], TEAM)


## 山脊：盾面下半一排高低不齊的岩峰
static func _ridge(mt: Node3D, c: Color, light: Color) -> void:
	_slab(mt, "Ridge", [[-0.225, -0.02], [-0.150, 0.075], [-0.095, 0.010], [0.0, 0.170], [0.070, 0.050], [0.120, 0.105], [0.225, -0.02], [0.165, -0.205], [0.0, -0.405], [-0.165, -0.205]], c, "shield", 0.080, 0.016)
	for q in [[0.0, 0.170, 0.075], [-0.150, 0.075, 0.050], [0.120, 0.105, 0.045]]:      # 峰頂受光的一面
		_slab(mt, "MetalPeak", [[q[0], q[1]], [q[0] + q[2] * 0.85, q[1] - q[2] * 1.45], [q[0] + q[2] * 0.15, q[1] - q[2] * 1.15]], light, "shield", 0.090, 0.012)


static func shield_ironrock(root: Node3D) -> void:
	var mt := P._heater(root, ROCK_L, SLATE)
	_ridge(mt, ROCK, ORE)
	for q in [[-0.225, 0.270], [0.225, 0.270], [-0.235, 0.05], [0.235, 0.05], [0.0, -0.420]]:
		_ball(mt, "MetalStud", Vector3(0.040, 0.050, 0.050), Vector3(0.066, q[0], q[1]), ROCK_D)


static func shield_chris(root: Node3D) -> void:
	var mt := P._heater(root, ORE, SLATE.lightened(0.06))
	_ridge(mt, ROCK_L, ORE.lightened(0.22))
	for s in [1.0, -1.0]:              # 山腳兩道銀色礦脈
		_box(mt, "MetalVein", Vector3(0.020, 0.150, 0.020), Vector3(0.092, 0.062 * s, -0.150 - 0.045 * s), ORE.lightened(0.15), Vector3(38, 0, 0))


## 鐵岩錘：一整塊方錘頭，四角削平，背面短鑿；柄纏黑皮
static func weapon_ironrock(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "MaceHL__Haft", 0.024, 0.026, 1.02, Vector3(0, 0.37, 0), WOOD.darkened(0.45))
	_cyl(w, "MaceHL__Wrap", 0.032, 0.032, 0.20, Vector3(0, -0.02, 0), LEATHER_D)
	_ball(w, "MaceHL__MetalPommel", Vector3(0.075, 0.065, 0.075), Vector3(0, -0.16, 0), ROCK_D)
	_box(w, "MaceHL__MetalHead", Vector3(0.200, 0.170, 0.150), Vector3(0.030, 0.84, 0), ROCK)
	_box(w, "MaceHL__MetalFace", Vector3(0.050, 0.195, 0.175), Vector3(0.145, 0.84, 0), ROCK_L)
	_slab(w, "MaceHL__MetalPick", [[-0.065, 0.905], [-0.190, 0.850], [-0.205, 0.815], [-0.065, 0.780]], ROCK_L, "blade", 0.0, 0.080)
	for y in [0.735, 0.945]:
		_box(w, "MaceHL__MetalBand", Vector3(0.080, 0.035, 0.080), Vector3(0, y, 0), ORE)


## 克里斯：同一套鐵岩鎧甲，肩甲小一號，深灰長披風、銀礦色鑲邊，領口一枚方形礦石扣
static func armor_chris(root: Node3D) -> void:
	_rock_plate(root, 0.90, ORE)
	P._long_cape(root, SLATE.lightened(0.03), ORE.darkened(0.25), 1.02, 0.44, ROCK_D)
	var spine := _j(root, "Spine")
	for s in [1.0, -1.0]:
		_box(spine, "MetalClasp", Vector3(0.062, 0.062, 0.030), Vector3(0.140 * s, 0.425, 0.172), ORE, Vector3(-14, 18 * s, 45))
	_box(spine, "MetalChain", Vector3(0.24, 0.018, 0.02), Vector3(0, 0.420, 0.196), ORE.darkened(0.15))
	P._marks(root, 0.232)


## 三十出頭、神情沉穩：深褐短髮、短鬍渣、眉毛平直，沒戴頭盔，鎖甲頭巾推到頸後
static func head_chris(root: Node3D) -> void:
	var hair := Color(0.145, 0.105, 0.080)
	var head := P._face_m(root, hair, 0)
	P._hair(head, hair, 0.035, 1.02)
	for q in [[-0.035, 0.322, 0.030, 14.0], [0.045, 0.308, 0.050, -20.0], [0.095, 0.272, 0.060, -48.0], [0.0, 0.318, -0.050, 0.0]]:      # 旁分
		_ball(head, "Hair", Vector3(0.120, 0.055, 0.130), Vector3(q[0], q[1], q[2]), hair.lightened(0.05), Vector3(-10, 0, q[3]))
	_loft(head, "Beard", [[0.085, 0.124, 0.134, 0.004], [0.020, 0.112, 0.126, 0.008], [-0.012, 0.070, 0.090, 0.018]], hair.lightened(0.16), Vector2(-1.35, 1.35), 12)
	_box(head, "Mouth", Vector3(0.062, 0.016, 0.02), Vector3(0, 0.066, 0.138), Color(0.50, 0.29, 0.23))
	for s in [1.0, -1.0]:
		_box(head, "HairBrow", Vector3(0.062, 0.020, 0.024), Vector3(0.056 * s, 0.186, 0.133), hair)
	_loft(head, "MailCoif", [[0.02, 0.150, 0.150, -0.02], [-0.05, 0.200, 0.172], [-0.10, 0.228, 0.186]], MAIL)
