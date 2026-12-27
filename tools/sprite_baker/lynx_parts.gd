class_name LynxParts
extends NationRigs
## D 斯卡德海姆「貓爪團」的五位領主與山貓騎士（2026-12-27）。格式同 lord_parts.gd。
## 性格、年紀、武器照 Leo 的文字設定；外型是照 D 國現有風格（鐵灰鎖甲、獸皮、圓盾）自訂的，沒有參考圖，也沒有參考特定人物或作品。
## 五人共用的記號：盾或帶扣上的貓掌印（一塊掌墊、四趾、趾尖有爪）。山貓只以毛皮出現，沒有帶著山貓打仗的造型。
## 每人靠一種動物的材質認人：本特 灰斑山貓皮、尤恩 棕熊皮、馬格努斯 長馬尾、福爾克 花牛皮、托爾瓦 雞冠盔與金羽毛領。

const P := preload("res://tools/sprite_baker/lord_parts.gd")
const D := preload("res://tools/sprite_baker/nation_parts_d.gd")
const L3 := preload("res://tools/sprite_baker/lord_parts_3.gd")

const SETS := {
	"y_d_lynx": ["armor_lynx", "helm_lynx", "shield_paw", "weapon_claw_axe"],
	"y_d_bengt": ["armor_bengt", "head_bengt", "shield_bengt", "d_:weapon_viking_sword", "w_:bow_b_xuzhong"],
	"y_d_jorn": ["armor_jorn", "head_jorn", "shield_jorn", "d_:javelins_back", "d_:weapon_bearded_axe"],
	"y_d_magnus": ["armor_magnus", "head_magnus", "weapon_magnus"],
	"y_d_folke": ["armor_folke", "head_folke", "weapon_folke"],
	"y_d_torvald": ["armor_torvald", "helm_torvald", "shield_torvald", "weapon_torvald"],
}
const KEEP_PARTS := {"y_d_jorn": ["Jav_"], "y_d_magnus": ["Bow_"]}

const LYNX := Color(0.44, 0.37, 0.28)         # 山貓毛：灰黃
const LYNX_D := Color(0.33, 0.27, 0.20)
const LYNX_SPOT := Color(0.13, 0.10, 0.085)
const LYNX_PALE := Color(0.62, 0.58, 0.50)    # 肚子與耳朵裡的淺毛
const SILVER_LYNX := Color(0.50, 0.49, 0.47)  # 本特的灰斑山貓皮
const SILVER_LYNX_D := Color(0.37, 0.36, 0.35)
const PINE := Color(0.12, 0.185, 0.16)        # 本特：冷杉綠
const HONEY := Color(0.46, 0.30, 0.10)        # 尤恩：蜜色厚呢
const BEAR := Color(0.27, 0.165, 0.095)
const BEAR_D := Color(0.18, 0.11, 0.065)
const FJORD := Color(0.12, 0.17, 0.25)        # 馬格努斯：深海灣藍
const OXHIDE := Color(0.20, 0.11, 0.07)       # 福爾克：花牛皮的深色與白色
const OXHIDE_W := Color(0.62, 0.58, 0.51)
const COMB := Color(0.50, 0.07, 0.05)         # 托爾瓦：雞冠紅、金羽毛
const PLUME := Color(0.60, 0.39, 0.10)
const PLUME_D := Color(0.42, 0.22, 0.06)


# ---------------------------------------------------------------------------
# 共用
# ---------------------------------------------------------------------------
## 貓掌印：盾面上一塊掌墊、四個腳趾，趾尖各一道爪。s = 大小（1 = 約 30 公分寬）
static func _paw(mt: Node3D, c: Color, claw: Color, s := 1.0, z := -0.02, x := 0.084) -> void:
	_slab(mt, "Paw", [[-0.105, -0.075], [-0.060, -0.125], [0.0, -0.105], [0.060, -0.125], [0.105, -0.075], [0.075, 0.005], [0.0, 0.045], [-0.075, 0.005]].map(func(q): return [q[0] * s, q[1] * s + z]), c, "shield", x, 0.014)
	_ball(mt, "Paw", Vector3(0.150, 0.175, 0.125) * Vector3(1, s, s), Vector3(x, 0, -0.040 * s + z), c)      # 鼓起來的掌墊同時是盾臍，蓋住握盾的手
	for q in [[-0.135, 0.035, 24.0], [-0.052, 0.105, 8.0], [0.052, 0.105, -8.0], [0.135, 0.035, -24.0]]:
		_ball(mt, "Paw", Vector3(0.030, 0.066, 0.088) * Vector3(1, s, s), Vector3(x + 0.004, q[0] * s, q[1] * s + z), c)
		_box(mt, "MetalClaw", Vector3(0.022, 0.026 * s, 0.070 * s), Vector3(x + 0.008, q[0] * 1.13 * s, (q[1] + 0.072) * s + z), claw, Vector3(-q[2] * 0.6, 0, 0))


## 有斑點的毛皮披肩：一圈毛領加深色斑
static func _spotted_mantle(root: Node3D, c: Color, cd: Color, r := Vector2(0.255, 0.195), size := 0.165) -> void:
	P._collar(root, c, cd, r, size, 0.45)
	var spine := _j(root, "Spine")
	for k in 11:
		var a := TAU * (k + 0.5) / 11.0
		_ball(spine, "PeltSpot", Vector3(0.050, 0.040, 0.050), Vector3(sin(a) * (r.x + size * 0.46), 0.445 - 0.035 * (k % 3), cos(a) * (r.y + size * 0.46)), LYNX_SPOT)


## 背後的斑點毛皮（披風下半截）
static func _spots_low(root: Node3D, w: float, low: float) -> void:
	var j := P._cape_low(root)
	for row in 3:
		for k in 4:
			var a := PI + (k - 1.5 + 0.5 * (row % 2)) * 0.42
			_ball(j, "PeltSpot", Vector3(0.080, 0.060, 0.040), Vector3(sin(a) * 0.365 * w, -0.07 - low * 0.30 * row, cos(a) * 0.300 + 0.185), LYNX_SPOT)


# ---------------------------------------------------------------------------
# 山貓騎士
# ---------------------------------------------------------------------------
## 鐵甲片長甲、鐵臂甲與腿甲、灰黃斑點毛皮的短披肩
static func armor_lynx(root: Node3D) -> void:
	P._northern(root, {"body": D_IRON, "body2": D.IRON_D, "tunic": D.RED_D, "hem": LYNX_D, "low": -0.36, "w": 1.12, "wide": 1.02, "fore": D_IRON, "fore_n": "MetalBracer", "shin": D_IRON, "shin_n": "MetalGreave", "thigh": D.HEMP_D})
	P._long_pelt(root, LYNX, LYNX_D, 0.96, 0.20)
	_spots_low(root, 0.96, 0.20)
	_spotted_mantle(root, LYNX, LYNX_D)
	for s in ["L", "R"]:
		var out := 1.0 if s == "L" else -1.0
		_ball(_j(root, "Shoulder" + s), "MetalPauldron", Vector3(0.27, 0.20, 0.29), Vector3(0.02 * out, 0.02, 0), D_IRON)
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [-0.03, 0.128, 0.134], [-0.18, 0.118, 0.124], 2, D.IRON_D, D_IRON)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.20, 0.16, 0.20), Vector3(0, 0.01, 0.03), D_IRON)
	P._marks(root, 0.225)


## 眼鏡盔外罩山貓頭皮：兩隻尖耳、耳尖一撮黑毛、兩頰垂下淺色的鬚毛
static func helm_lynx(root: Node3D) -> void:
	var head := D._face(root, D.HAIR_B, 1)
	_loft(head, "MetalDome", [[0.385, 0.02, 0.02], [0.355, 0.088, 0.092], [0.27, 0.146, 0.151], [0.195, 0.158, 0.163]], D_IRON)
	_loft(head, "MetalBrow", [[0.235, 0.163, 0.169], [0.190, 0.168, 0.174]], D.IRON_D)
	_box(head, "MetalNasal", Vector3(0.040, 0.13, 0.03), Vector3(0, 0.145, 0.170), D.IRON_D)
	for s in [1.0, -1.0]:
		_box(head, "MetalSpectacle", Vector3(0.082, 0.024, 0.03), Vector3(0.062 * s, 0.108, 0.162), D.IRON_D, Vector3(0, 18 * s, 0))
	_mail_nape(head)
	_lynx_hood(head, LYNX, LYNX_D)
	_loft(head, "TeamBand", [[0.268, 0.154, 0.160], [0.236, 0.166, 0.172]], TEAM)


static func _mail_nape(head: Node3D) -> void:
	_loft(head, "Mail", [[0.20, 0.158, 0.162], [0.08, 0.176, 0.170], [-0.05, 0.215, 0.190]], MAIL, Vector2(1.0, TAU - 1.0))


## 罩在頭頂與後腦的山貓皮，兩隻耳朵
static func _lynx_hood(head: Node3D, c: Color, cd: Color) -> void:
	_loft(head, "Pelt", [[0.415, 0.02, 0.02, -0.02], [0.385, 0.094, 0.098, -0.02], [0.30, 0.156, 0.160, -0.022], [0.17, 0.176, 0.174, -0.035], [-0.02, 0.200, 0.185, -0.055]], c, Vector2(1.25, TAU - 1.25))
	for s in [1.0, -1.0]:
		_cyl(head, "PeltEar", 0.006, 0.054, 0.16, Vector3(0.098 * s, 0.440, -0.010), c, Vector3(-6, 0, -16 * s))
		_cyl(head, "PeltEarIn", 0.004, 0.032, 0.115, Vector3(0.097 * s, 0.425, 0.016), LYNX_PALE, Vector3(-6, 0, -16 * s))
		_cyl(head, "PeltTuft", 0.003, 0.016, 0.085, Vector3(0.124 * s, 0.545, -0.016), LYNX_SPOT, Vector3(-6, 0, -16 * s))
		for k in 3:
			_ball(head, "PeltRuff", Vector3(0.050, 0.115, 0.070), Vector3((0.168 + 0.010 * k) * s, 0.085 - 0.055 * k, 0.045 - 0.030 * k), LYNX_PALE if k % 2 == 0 else cd)
	for q in [[0.0, 0.36, -0.115], [0.09, 0.31, -0.140], [-0.09, 0.31, -0.140], [0.05, 0.21, -0.195], [-0.06, 0.20, -0.195], [0.0, 0.08, -0.230]]:
		_ball(head, "PeltSpot", Vector3(0.048, 0.040, 0.048), Vector3(q[0], q[1], q[2]), LYNX_SPOT)


## 大圓盾：鐵邊、鐵灰面，一枚赭黃貓掌印
static func shield_paw(root: Node3D) -> void:
	var mt := D._round(root, 0.37, D_IRON, D.IRON_D.darkened(0.25))
	_paw(mt, D_OCHRE.darkened(0.12), D_BONE, 1.28, -0.045)
	for k in 8:
		var a := TAU * k / 8.0
		_ball(mt, "MetalStud", Vector3(0.034, 0.046, 0.046), Vector3(0.072, sin(a) * 0.348, cos(a) * 0.348 - 0.02), D_OCHRE.darkened(0.2))
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.075), Vector3(0.090, 0, 0.235), TEAM)


## 山貓爪斧：比一般單手斧長一截，斧刃像一枚往下勾的爪，背面一根短刺
static func weapon_claw_axe(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeHL__Haft", 0.021, 0.024, 1.16, Vector3(0, 0.44, 0), WOOD.darkened(0.25))
	_cyl(w, "AxeHL__Wrap", 0.029, 0.030, 0.16, Vector3(0, -0.02, 0), D.RED_D)
	_cyl(w, "AxeHL__Fur", 0.036, 0.040, 0.07, Vector3(0, 0.74, 0), LYNX_PALE)
	_box(w, "AxeHL__MetalCheek", Vector3(0.10, 0.13, 0.055), Vector3(0.015, 0.92, 0), D_IRON)
	_slab(w, "AxeHL__MetalBlade", [[0.03, 0.985], [0.13, 1.045], [0.24, 1.060], [0.315, 0.965], [0.320, 0.840], [0.275, 0.700], [0.205, 0.600], [0.225, 0.720], [0.200, 0.810], [0.130, 0.855], [0.03, 0.865]], BLADE, "blade", 0.0, 0.018)
	_slab(w, "AxeHL__MetalSpike", [[-0.03, 0.965], [-0.165, 0.905], [-0.03, 0.875]], D_IRON, "blade", 0.0, 0.026)


# ---------------------------------------------------------------------------
# 「山貓」本特：40 歲上下的老領隊，常被推為元帥
# ---------------------------------------------------------------------------
## 挺拔、樸素、質料好：鐵片甲外罩冷杉綠長衣與長披風，銀灰山貓皮領，背後的弩裹在皮套裡
static func armor_bengt(root: Node3D) -> void:
	P._northern(root, {"body": D_IRON.lightened(0.04), "body2": D_IRON.darkened(0.18), "tunic": PINE, "hem": D_OCHRE.darkened(0.25), "low": -0.44, "w": 1.06, "fore": D_IRON, "fore_n": "MetalBracer", "shin": LEATHER_D, "thigh": D.HEMP_D, "trim": P.OLD_GOLD})
	P._long_cape(root, PINE.lightened(0.02), D_OCHRE.darkened(0.30), 1.0, 0.46)
	_spotted_mantle(root, SILVER_LYNX, SILVER_LYNX_D, Vector2(0.250, 0.190), 0.170)
	var spine := _j(root, "Spine")
	for s in [1.0, -1.0]:              # 領口一對貓掌金扣，中間一條細鍊
		_cyl(spine, "MetalClasp", 0.042, 0.046, 0.03, Vector3(0.105 * s, 0.385, 0.232), P.OLD_GOLD, Vector3(80, 14 * s, 0))
	_box(spine, "MetalChain", Vector3(0.19, 0.018, 0.02), Vector3(0, 0.372, 0.246), P.OLD_GOLD)
	var q := ProceduralRigs._joint(spine, "XbowBack", Vector3(0.0, 0.14, -0.375))
	q.rotation_degrees = Vector3(4, 0, -30)
	_box(q, "Case", Vector3(0.105, 0.52, 0.085), Vector3(0, -0.02, 0), LEATHER)
	_box(q, "Case", Vector3(0.42, 0.115, 0.075), Vector3(0, 0.235, 0), LEATHER)
	for y in [-0.17, 0.08]:
		_box(q, "Strap", Vector3(0.115, 0.030, 0.095), Vector3(0, y, 0), LEATHER_D)
	P._marks(root, 0.222)


## 露臉：灰褐短髮、兩鬢已白、修得整齊的短鬍，額上一圈素鐵頭環
static func head_bengt(root: Node3D) -> void:
	var hair := Color(0.27, 0.225, 0.18)
	var head := P._face_m(root, hair, 1)
	P._hair(head, hair, 0.02)
	for s in [1.0, -1.0]:
		for k in 2:
			_ball(head, "HairGrey", Vector3(0.035, 0.080, 0.075), Vector3(0.130 * s, 0.170 - 0.055 * k, 0.040 - 0.030 * k), P.HAIR_WHITE)
	_ball(head, "BeardGrey", Vector3(0.090, 0.060, 0.050), Vector3(0, -0.015, 0.128), P.HAIR_GREY.lightened(0.18))
	_loft(head, "MetalCirclet", [[0.252, 0.142, 0.143], [0.222, 0.145, 0.146]], D_IRON.lightened(0.10))
	_ball(head, "MetalCircletGem", Vector3(0.045, 0.045, 0.03), Vector3(0, 0.238, 0.146), P.OLD_GOLD)
	_loft(head, "TeamBand", [[0.224, 0.1455, 0.1465], [0.205, 0.146, 0.147]], TEAM)


static func shield_bengt(root: Node3D) -> void:
	var mt := D._round(root, 0.36, P.OLD_GOLD.darkened(0.25), PINE)
	_paw(mt, SILVER_LYNX, D_BONE, 1.22, -0.045)
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.070), Vector3(0.090, 0, 0.225), TEAM)


# ---------------------------------------------------------------------------
# 「睡熊」尤恩：三十出頭、溫和，總是一副沒睡飽的樣子
# ---------------------------------------------------------------------------
## 厚實的身材：鎖甲外罩蜜色厚呢長衣，整張棕熊皮披在背上，腰間掛一個蜂蜜罐
static func armor_jorn(root: Node3D) -> void:
	P._northern(root, {"body": MAIL, "tunic": HONEY, "hem": BEAR_D, "low": -0.42, "w": 1.20, "wide": 1.10, "fore": LEATHER, "shin": BEAR, "shin_n": "BootFur", "thigh": D.HEMP_D, "trim": D_BONE.darkened(0.1)})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	_loft(spine, "Vest", [[0.44, 0.232, 0.176], [0.24, 0.254, 0.212], [0.02, 0.240, 0.206]], HONEY.darkened(0.12))
	for y in [0.33, 0.22, 0.11]:
		_ball(spine, "Toggle", Vector3(0.085, 0.030, 0.030), Vector3(0, y, 0.222), D_BONE)
	P._long_pelt(root, BEAR, BEAR_D, 1.08, 0.36)
	P._collar(root, BEAR.lightened(0.04), BEAR_D, Vector2(0.275, 0.205), 0.205, 0.45)
	_cyl(hips, "Pot", 0.052, 0.060, 0.12, Vector3(-0.255, -0.06, 0.07), Color(0.40, 0.22, 0.12))
	_cyl(hips, "PotLid", 0.050, 0.056, 0.03, Vector3(-0.255, 0.012, 0.07), D_BONE.darkened(0.1))
	P._marks(root, 0.245)


## 圓臉、半閉的眼、亂翹的淺褐髮與短鬍；熊皮帽推到腦後，兩隻圓耳
static func head_jorn(root: Node3D) -> void:
	var hair := Color(0.36, 0.23, 0.12)
	var head := P._face_m(root, hair, 1)
	_ball(head, "FaceCheek", Vector3(0.265, 0.170, 0.235), Vector3(0, 0.085, 0.012), P.FACE)
	for s in [1.0, -1.0]:              # 垂下來的眼皮
		_box(head, "FaceLid", Vector3(0.050, 0.022, 0.024), Vector3(0.056 * s, 0.156, 0.130), P.FACE.darkened(0.10), Vector3(0, 0, -7 * s))
	_ball(head, "Beard", Vector3(0.22, 0.13, 0.13), Vector3(0, 0.005, 0.080), hair)
	P._hair(head, hair, -0.03)
	for q in [[0.06, 0.262, 0.118, 24.0], [-0.03, 0.270, 0.125, -12.0], [-0.10, 0.245, 0.100, -34.0]]:
		_ball(head, "HairFringe", Vector3(0.050, 0.085, 0.045), Vector3(q[0], q[1], q[2]), hair.lightened(0.05), Vector3(0, 0, q[3]))
	_loft(head, "CapFur", [[0.395, 0.03, 0.03, -0.05], [0.365, 0.115, 0.110, -0.05], [0.28, 0.172, 0.160, -0.050], [0.14, 0.180, 0.165, -0.055]], BEAR, Vector2(1.05, TAU - 1.05))
	_ball(head, "CapFur", Vector3(0.300, 0.170, 0.270), Vector3(0, 0.325, -0.045), BEAR)
	for s in [1.0, -1.0]:
		_ball(head, "CapFurEar", Vector3(0.095, 0.095, 0.055), Vector3(0.118 * s, 0.395, -0.030), BEAR)
		_ball(head, "CapFurEarIn", Vector3(0.052, 0.052, 0.040), Vector3(0.118 * s, 0.392, -0.008), Color(0.42, 0.28, 0.18))
	_loft(head, "TeamBand", [[0.235, 0.1785, 0.166, -0.050], [0.195, 0.1815, 0.168, -0.050]], TEAM, Vector2(1.05, TAU - 1.05))


## 最大的圓盾：蜜色底，一彎月亮、趴著睡的熊
static func shield_jorn(root: Node3D) -> void:
	var mt := D._round(root, 0.40, D_IRON, HONEY.darkened(0.15))
	_ball(mt, "Bear", Vector3(0.150, 0.36, 0.19), Vector3(0.080, 0.02, -0.10), BEAR_D)
	_ball(mt, "Bear", Vector3(0.034, 0.15, 0.13), Vector3(0.084, -0.165, -0.150), BEAR_D)
	_ball(mt, "Bear", Vector3(0.030, 0.045, 0.045), Vector3(0.086, -0.150, -0.080), BEAR_D)
	_slab(mt, "Moon", [[0.02, 0.150], [0.085, 0.120], [0.115, 0.050], [0.095, -0.020], [0.035, -0.045], [0.070, 0.005], [0.075, 0.060], [0.055, 0.110]].map(func(q): return [q[0] + 0.03, q[1] + 0.03]), D_BONE, "shield", 0.078, 0.014)
	_box(mt, "TeamBand", Vector3(0.025, 0.34, 0.075), Vector3(0.094, 0, 0.275), TEAM)


# ---------------------------------------------------------------------------
# 「小馬」馬格努斯：二十多歲的新秀，騎一匹特別高大的馬
# ---------------------------------------------------------------------------
## 高瘦挺拔：鐵片甲配深藍短衣，窄長的深藍披風，肩上一邊鐵護肩、一邊短馬毛穗，腰後箭袋
static func armor_magnus(root: Node3D) -> void:
	P._northern(root, {"body": D_IRON, "body2": D.IRON_D, "tunic": FJORD, "hem": D_BONE.darkened(0.25), "low": -0.34, "w": 1.02, "wide": 0.96, "fore": LEATHER, "shin": D_IRON, "shin_n": "MetalGreave", "thigh": FJORD.darkened(0.3), "trim": D_BONE.darkened(0.15)})
	P._long_cape(root, FJORD, D_BONE.darkened(0.30), 0.92, 0.40, FJORD.lightened(0.04))
	var sl := _j(root, "ShoulderL")
	_ball(sl, "MetalPauldron", Vector3(0.27, 0.20, 0.29), Vector3(0.02, 0.03, 0), D_IRON.lightened(0.04))
	_loft(sl, "MetalTrim", [[-0.01, 0.132, 0.140], [-0.05, 0.135, 0.143]], D_BONE.darkened(0.2))
	var sr := _j(root, "ShoulderR")
	for k in 7:
		var a := lerpf(-1.9, 1.3, k / 6.0) - PI * 0.5
		_ball(sr, "HairFringe", Vector3(0.050, 0.17, 0.050), Vector3(sin(a) * 0.125, -0.05, cos(a) * 0.130), Color(0.13, 0.095, 0.075) if k % 2 == 0 else Color(0.19, 0.14, 0.10))
	_ball(sr, "Leather", Vector3(0.25, 0.17, 0.27), Vector3(-0.02, 0.04, 0), LEATHER)
	var q := ProceduralRigs._joint(_j(root, "Hips"), "QuiverHip", Vector3(-0.24, -0.02, -0.10))
	q.rotation_degrees = Vector3(28, 0, -8)
	_cyl(q, "Quiver", 0.060, 0.050, 0.40, Vector3(0, -0.02, 0), LEATHER_D)
	for k in 4:
		_box(q, "Fletch", Vector3(0.020, 0.09, 0.020), Vector3(0.022 * (k - 1.5), 0.22, 0.015 * (k % 2)), D_BONE)
	P._marks(root, 0.205)


## 露臉、沒有鬍子，麥色長髮高高束成一條馬尾垂到背上
static func head_magnus(root: Node3D) -> void:
	var hair := Color(0.44, 0.30, 0.14)
	var head := P._face_m(root, hair, 0)
	P._hair(head, hair, 0.05, 1.15)
	_cyl(head, "MetalTie", 0.040, 0.046, 0.055, Vector3(0, 0.318, -0.110), D_BONE, Vector3(-58, 0, 0))
	for k in 7:
		var t := k / 6.0
		_ball(head, "Hair", Vector3(0.105, 0.150, 0.100) * (1.0 - 0.35 * t), Vector3(0.012 * sin(k * 1.7), 0.335 - 0.52 * t * t - 0.03 * t, -0.165 - 0.115 * sin(t * 1.9)), hair if k % 2 == 0 else hair.darkened(0.16))
	_loft(head, "TeamBand", [[0.238, 0.1385, 0.139], [0.205, 0.140, 0.141]], TEAM)


## 雙手劍：窄長的劍身，護手兩端做成馬蹄形
static func weapon_magnus(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "GSword__Grip", 0.022, 0.023, 0.36, Vector3(0, -0.10, 0), FJORD)
	_box(w, "GSword__MetalGuard", Vector3(0.32, 0.040, 0.05), Vector3(0, 0.105, 0), D_IRON)
	for s in [1.0, -1.0]:
		_cyl(w, "GSword__MetalGuard", 0.042, 0.042, 0.045, Vector3(0.165 * s, 0.120, 0), D_IRON, Vector3(90, 0, 0))
	_cyl(w, "GSword__MetalPommel", 0.050, 0.050, 0.045, Vector3(0, -0.30, 0), D_BONE.darkened(0.1), Vector3(90, 0, 0))
	_slab(w, "GSword__MetalBlade", [[-0.052, 0.12], [0.052, 0.12], [0.042, 1.14], [0.0, 1.30], [-0.042, 1.14]], BLADE, "blade", 0.0, 0.014)
	_box(w, "GSword__MetalFuller", Vector3(0.020, 0.60, 0.034), Vector3(0, 0.45, 0), STEEL_D)


# ---------------------------------------------------------------------------
# 「蠻牛」福爾克：三十出頭、胖、脾氣衝，步行拿雙手巨斧
# ---------------------------------------------------------------------------
## 重甲包著圓肚子：層疊鐵片、寬皮帶上一塊牛頭鐵牌，黑白花牛皮披在背上
static func armor_folke(root: Node3D) -> void:
	P._northern(root, {"body": D_IRON, "body2": D.IRON_D, "tunic": D_RED.darkened(0.15), "hem": OXHIDE, "low": -0.40, "w": 1.28, "fore": D_IRON, "fore_n": "MetalBracer", "shin": D_IRON, "shin_n": "MetalGreave", "thigh": D.HEMP_D})
	var spine := _j(root, "Spine")
	var hips := _j(root, "Hips")
	for k in 4:
		var y := 0.270 - 0.075 * k
		var r: float = [0.212, 0.238, 0.248, 0.238][k]
		_loft(spine, "MetalBelly", [[y, r, r * 0.92, 0.022], [y - 0.082, r + 0.010, (r + 0.010) * 0.92, 0.028]], D_IRON if k % 2 == 0 else D.IRON_D)
	_loft(hips, "Belt", [[0.150, 0.246, 0.224, 0.020], [0.030, 0.254, 0.230, 0.020]], LEATHER)
	_cyl(hips, "MetalBuckle", 0.082, 0.088, 0.04, Vector3(0, 0.085, 0.262), D_OCHRE.darkened(0.15), Vector3(88, 0, 0))
	for s in [1.0, -1.0]:              # 牛頭牌的兩支角
		_cyl(hips, "Horn", 0.004, 0.022, 0.12, Vector3(0.110 * s, 0.130, 0.262), D_BONE, Vector3(0, 0, -52 * s))
	_box(hips, "MetalOx", Vector3(0.055, 0.085, 0.03), Vector3(0, 0.080, 0.288), D.IRON_D)
	P._long_pelt(root, OXHIDE, OXHIDE.darkened(0.25), 1.06, 0.34)
	var j := P._cape_low(root)
	for q in [[-0.16, -0.05, 0.19], [0.14, -0.16, 0.22], [-0.05, -0.27, 0.17], [0.22, 0.02, 0.12], [-0.24, -0.22, 0.13]]:      # 白色花斑
		_ball(j, "PeltPatch", Vector3(q[2], q[2] * 0.85, 0.05), Vector3(q[0], q[1], -0.110 + 0.30 * absf(q[0]) * absf(q[0])), OXHIDE_W)
	P._collar(root, OXHIDE.lightened(0.05), OXHIDE_W.darkened(0.10), Vector2(0.275, 0.205), 0.185, 0.455)
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "MetalPauldron", Vector3(0.32, 0.23, 0.33), Vector3(0.03 if s == "L" else -0.03, 0.03, 0), D_IRON)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.23, 0.18, 0.23), Vector3(0, 0.01, 0.03), D_IRON)
	P._marks(root, 0.262)
	L3._stout(root)


## 圓胖的紅臉、火紅的短髮與兩條編起來的大鬍子，鼻下一枚小鐵環
static func head_folke(root: Node3D) -> void:
	var hair := Color(0.42, 0.155, 0.055)
	var skin := Color(0.73, 0.47, 0.35)
	var head := P._face_m(root, hair, 1, skin)
	_ball(head, "FaceCheek", Vector3(0.300, 0.215, 0.250), Vector3(0, 0.085, 0.010), skin)
	for s in [1.0, -1.0]:
		_ball(head, "FaceCheek", Vector3(0.080, 0.065, 0.040), Vector3(0.082 * s, 0.098, 0.122), Color(0.62, 0.29, 0.21))
		_box(head, "Eye", Vector3(0.036, 0.028, 0.03), Vector3(0.056 * s, 0.142, 0.130), DARK)
		_box(head, "HairBrow", Vector3(0.080, 0.030, 0.035), Vector3(0.056 * s, 0.178, 0.132), hair, Vector3(0, 0, 13 * s))
	_ball(head, "Beard", Vector3(0.28, 0.19, 0.20), Vector3(0, -0.005, 0.085), hair)
	for s in [1.0, -1.0]:
		P._braid(head, hair, Vector3(0.060 * s, -0.060, 0.175), Vector3(0.006 * s, -0.062, 0.016), 5, 0.088, D_IRON)
	_box(head, "MetalRing", Vector3(0.044, 0.012, 0.014), Vector3(0, 0.074, 0.162), STEEL)
	P._hair(head, hair, 0.0)
	_loft(head, "MetalDome", [[0.375, 0.02, 0.02], [0.345, 0.098, 0.102], [0.275, 0.148, 0.153], [0.235, 0.158, 0.163]], D_IRON)
	_loft(head, "MetalBrow", [[0.262, 0.160, 0.166], [0.222, 0.166, 0.172]], D.IRON_D)
	_loft(head, "TeamBand", [[0.292, 0.146, 0.151], [0.262, 0.158, 0.164]], TEAM)


## 雙手巨斧：一面特別寬的斧刃，背面鐵錘頭
static func weapon_folke(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeTS__Haft", 0.030, 0.034, 1.40, Vector3(0, 0.30, 0), Color(0.24, 0.145, 0.085))
	for y in [-0.12, 0.30]:
		_cyl(w, "AxeTS__Wrap", 0.039, 0.039, 0.17, Vector3(0, y, 0), OXHIDE_W.darkened(0.25) if y > 0.0 else OXHIDE)
	_box(w, "AxeTS__MetalCheek", Vector3(0.16, 0.20, 0.10), Vector3(0.0, 0.84, 0), D_IRON)
	_slab(w, "AxeTS__MetalBlade", [[0.06, 0.93], [0.18, 1.00], [0.30, 1.17], [0.42, 1.05], [0.470, 0.88], [0.460, 0.72], [0.40, 0.56], [0.28, 0.46], [0.19, 0.67], [0.06, 0.75]], D_IRON.lightened(0.06), "blade", 0.0, 0.028)
	_slab(w, "AxeTS__MetalEdge", [[0.30, 1.17], [0.42, 1.05], [0.470, 0.88], [0.460, 0.72], [0.40, 0.56], [0.28, 0.46], [0.350, 0.62], [0.400, 0.74], [0.405, 0.87], [0.365, 1.02]], BLADE, "blade", 0.0, 0.034)
	_box(w, "AxeTS__MetalHammer", Vector3(0.12, 0.13, 0.12), Vector3(-0.125, 0.84, 0), D.IRON_D)
	_cyl(w, "AxeTS__MetalButt", 0.026, 0.042, 0.10, Vector3(0, -0.42, 0), D_IRON)


# ---------------------------------------------------------------------------
# 「金雞」托爾瓦：養雞起家的雅爾，中年、溫和，能打
# ---------------------------------------------------------------------------
## 鎖甲配赭紅長衣，肩上一圈金黃帶褐的羽毛披肩，背後短披風下緣也縫了羽毛
static func armor_torvald(root: Node3D) -> void:
	P._northern(root, {"body": MAIL, "tunic": Color(0.33, 0.13, 0.07), "hem": PLUME_D, "low": -0.38, "w": 1.10, "fore": D_IRON, "fore_n": "MetalBracer", "shin": LEATHER, "thigh": D.HEMP_D, "trim": P.OLD_GOLD})
	D._wraps(root, D.HEMP_D)
	P._long_cape(root, PLUME_D.darkened(0.15), PLUME_D.darkened(0.45), 0.98, 0.20)
	var spine := _j(root, "Spine")
	_loft(spine, "Scarf", [[0.52, 0.135, 0.125], [0.45, 0.235, 0.180], [0.36, 0.285, 0.225]], PLUME_D)
	for row in 3:                      # 三層往下疊的羽毛
		var n := 15
		for k in n:
			var a := TAU * (k + 0.5 * (row % 2)) / n
			var r := Vector2(0.295 - 0.040 * row, 0.232 - 0.030 * row)
			_ball(spine, "Plume", Vector3(0.062, 0.145, 0.050), Vector3(sin(a) * r.x, 0.325 + 0.075 * row, cos(a) * r.y), [PLUME_D, PLUME, PLUME.lightened(0.12)][row] if (k + row) % 3 else PLUME.darkened(0.25), Vector3(-16 * cos(a), 0, 16 * sin(a)))
	var j := P._cape_low(root)
	for k in 9:                        # 披風下緣：深綠黑的尾羽
		var a := lerpf(2.0, TAU - 2.0, k / 8.0)
		_ball(j, "PlumeTail", Vector3(0.075, 0.24, 0.045), Vector3(sin(a) * 0.350, -0.24 - 0.04 * (k % 2), cos(a) * 0.285 + 0.185), Color(0.06, 0.13, 0.11) if k % 2 == 0 else PLUME)
	P._marks(root, 0.222)


## 鐵盔頂上一排鋸齒的紅冠，像雞冠；麥色鬍子、耳邊兩片紅垂布
static func helm_torvald(root: Node3D) -> void:
	var hair := D.HAIR_Y.darkened(0.08)
	var head := P._face_m(root, hair, 1)
	P._hair(head, hair, -0.02)
	_loft(head, "MetalDome", [[0.385, 0.02, 0.02], [0.355, 0.090, 0.094], [0.275, 0.146, 0.151], [0.215, 0.158, 0.163]], P.OLD_GOLD.darkened(0.12))
	_loft(head, "MetalBrow", [[0.250, 0.161, 0.167], [0.208, 0.167, 0.173]], D.IRON_D)
	_cyl(head, "MetalBeak", 0.004, 0.036, 0.10, Vector3(0, 0.205, 0.195), P.OLD_GOLD, Vector3(112, 0, 0))
	for k in 6:                        # 冠：五、六片高低不齊的紅齒
		var a := lerpf(-0.75, 1.15, k / 5.0)
		var h: float = [0.105, 0.150, 0.175, 0.160, 0.135, 0.105][k]
		_ball(head, "Comb", Vector3(0.038, h, 0.092), Vector3(0, 0.235 + (0.165 + h * 0.30) * cos(a), -(0.165 + h * 0.30) * sin(a)), COMB if k % 2 == 0 else COMB.lightened(0.07), Vector3(-rad_to_deg(a), 0, 0))
	for s in [1.0, -1.0]:
		_box(head, "Comb", Vector3(0.020, 0.115, 0.060), Vector3(0.160 * s, 0.100, 0.035), COMB)
	_loft(head, "TeamBand", [[0.284, 0.144, 0.149], [0.252, 0.160, 0.166]], TEAM)


## 圓盾：金黃底、一圈往外張的尾羽，中央鐵臍
static func shield_torvald(root: Node3D) -> void:
	var mt := D._round(root, 0.36, D_IRON, Color(0.33, 0.13, 0.07))
	for k in 9:
		var a := lerpf(-1.75, 1.75, k / 8.0)
		_box(mt, "Tail", Vector3(0.020, 0.060, 0.225), Vector3(0.078, sin(a) * 0.165, cos(a) * 0.165 - 0.06), [PLUME, Color(0.07, 0.15, 0.13), PLUME.lightened(0.12)][k % 3], Vector3(-rad_to_deg(a), 0, 0))
	_ball(mt, "MetalBoss", Vector3(0.150, 0.190, 0.190), Vector3(0.084, 0, -0.050), P.OLD_GOLD)
	_box(mt, "TeamBand", Vector3(0.025, 0.30, 0.070), Vector3(0.094, 0, 0.245), TEAM)


## 單手斧：短寬的斧刃、斧面一個圓孔，柄尾繫一撮羽毛
static func weapon_torvald(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeHL__Haft", 0.022, 0.024, 1.00, Vector3(0, 0.38, 0), WOOD)
	_cyl(w, "AxeHL__Wrap", 0.030, 0.030, 0.15, Vector3(0, -0.02, 0), LEATHER_D)
	_box(w, "AxeHL__MetalCheek", Vector3(0.10, 0.12, 0.055), Vector3(0.015, 0.79, 0), P.OLD_GOLD.darkened(0.1))
	_slab(w, "AxeHL__MetalBlade", [[0.03, 0.85], [0.13, 0.89], [0.22, 0.97], [0.285, 0.86], [0.295, 0.75], [0.255, 0.61], [0.14, 0.69], [0.03, 0.73]], BLADE, "blade", 0.0, 0.018)
	for k in 3:
		_ball(w, "AxeHL__Plume", Vector3(0.036, 0.11, 0.030), Vector3(0.018 * (k - 1), -0.165, 0), [PLUME, COMB, PLUME_D][k], Vector3(0, 0, 14 * (k - 1)))
