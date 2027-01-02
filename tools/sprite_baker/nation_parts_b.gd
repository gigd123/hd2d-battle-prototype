class_name NationPartsB
extends NationRigs
## B 承胤帝國的裝備零件（格式同 nation_parts_a.gd）：一個函式 = 一件裝備，SETS = 每個兵種穿哪幾件。
## 徵召兵是布衣、第 2 階是皮甲或短札甲、第 3 階分成山文甲（長戟、大盾刀）與步人甲（重裝長槍、陌刀）、明光甲（重騎兵）。

const SETS := {
	# 步兵線
	"b_levy": ["armor_hemp_coat", "helm_headcloth", "shield_rattan", "weapon_spear_plain"],
	"b_spearman": ["armor_short_lamellar", "helm_iron_pot", "shield_six_corner", "weapon_spear_tassel"],
	"b_heavy_spear": ["armor_buren", "helm_buren", "shield_tower", "weapon_spear_b"],
	"b_halberd": ["armor_shanwen_long", "helm_wing_dome", "weapon_ji"],
	"b_dao_shield": ["armor_hide_lamellar", "helm_leather_dome", "shield_round_red", "weapon_hengdao"],
	"b_heavy_dao": ["armor_shanwen", "helm_dome_tassel", "shield_long_red", "weapon_dao_b"],
	"b_modao": ["armor_buren_half", "helm_high_plume"],
	# 第 4 階（2026-12-27）：同一條線的甲再加一層，青銅與明光圓護變多、兩肩獸首、短披風；飛鴻與黑紅披風是鴻翼背嵬的，這裡不用
	"b_elite_spear": ["armor_elite_buren", "helm_elite_veil", "shield_elite_tower", "weapon_spear_b_fine"],
	"b_elite_dao": ["armor_elite_shanwen", "helm_elite_crest", "shield_elite_long", "weapon_dao_b_fine"],
	"b_elite_modao": ["armor_elite_modao", "helm_elite_mask"],
	# 弓弩線
	"b_levy_archer": ["armor_hemp_coat", "helm_bamboo_hat", "quiver_hip", "shield_rattan", "weapon_hengdao"],
	"b_strongbow": ["armor_archer_robe", "helm_futou", "quiver_hip", "shield_lacquer", "weapon_hengdao"],
	"b_crossbow": ["armor_short_lamellar", "helm_iron_hat", "quiver_bolts", "shield_lacquer", "weapon_hengdao"],
	"b_heavy_xbow": ["armor_xbow_heavy", "helm_buren", "quiver_bolts", "shield_lacquer", "weapon_hengdao"],
	"b_elite_xbow": ["armor_elite_xbow", "helm_elite_brim", "quiver_elite", "shield_elite_lacquer", "weapon_hengdao"],
	# 騎兵線
	"b_levy_rider": ["armor_hemp_coat", "helm_leather_dome", "shield_rattan", "weapon_hengdao_cav"],
	"b_light_cav": ["armor_rider_vest", "helm_iron_pot", "shield_lacquer", "weapon_hengdao_cav"],
	"b_armored_cav": ["armor_mingguang_plain", "helm_dome_tassel", "shield_oval_black", "lance_shuo"],
	"b_elite_cav": ["armor_mingguang", "helm_phoenix", "shield_oval_cav", "weapon_hengdao_cav", "lance_shuo"],
	# 長城派系領主專屬
	"b_hongyi_guard": ["armor_hongyi_foot", "helm_hongyi", "quiver_bolts", "shield_hongyi", "weapon_ji_hongyi", "weapon_shenbi", "weapon_dao_hongyi"],
	"b_hongyi_rider": ["armor_hongyi_cav", "helm_hongyi", "shield_hongyi_cav", "weapon_dao_hongyi_cav", "lance_hongyi", "bow_hongyi"],
}

const HEMP := Color(0.50, 0.42, 0.30)
const HEMP_D := Color(0.33, 0.27, 0.20)
const HIDE := Color(0.25, 0.155, 0.10)
const HIDE_L := Color(0.35, 0.22, 0.14)
const BUREN := Color(0.17, 0.165, 0.19)      # 步人甲：暗鐵色，甲片多，用一般鐵色陽光下會整身發白


## 山文甲：大片披膊、兩面圓護、左右腿裙（大盾刀兵）
static func armor_shanwen(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_RED_D, "fore": B_BLACK, "glove": LEATHER_D, "thigh": B_RED_D, "shin": B_BLACK, "boot": B_BLACK, "w": 1.04})
	_lames(spine, "MetalScale", [0.46, 0.17, 0.13], [0.02, 0.205, 0.165], 6, B_IRON_L, B_IRON)
	# 胸前兩面圓護、中間束甲帶
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalMirror", 0.075, 0.085, 0.03, Vector3(0.095 * s, 0.31, 0.175), B_BRONZE, Vector3(86, 0, 0))
		_box(spine, "Strap", Vector3(0.045, 0.22, 0.03), Vector3(0.095 * s, 0.44, 0.125), B_RED, Vector3(-34, 0, 0))
	_box(spine, "StrapV", Vector3(0.045, 0.34, 0.03), Vector3(0, 0.24, 0.18), B_RED, Vector3(-4, 0, 0))
	_loft(hips, "Belt", [[0.12, 0.215, 0.178], [0.03, 0.222, 0.184]], B_BLACK)
	_cyl(hips, "MetalBuckle", 0.055, 0.06, 0.03, Vector3(0, 0.075, 0.195), B_BRONZE, Vector3(90, 0, 0))
	# 腿裙：左右兩片甲、前後露紅戰袍
	_loft(hips, "Robe", [[0.04, 0.18, 0.155], [-0.52, 0.27, 0.235]], B_RED)
	_loft(hips, "RobeHem", [[-0.47, 0.272, 0.237], [-0.54, 0.28, 0.245]], B_BRONZE)
	for arc in [Vector2(0.28, PI - 0.25), Vector2(PI + 0.25, TAU - 0.28)]:
		_lames(hips, "MetalTasset", [0.03, 0.205, 0.175], [-0.38, 0.285, 0.25], 5, B_RED_D, B_IRON, arc)
		_loft(hips, "TassetHem", [[-0.37, 0.297, 0.262], [-0.42, 0.302, 0.268]], B_RED_D, arc)
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalCap", Vector3(0.23, 0.17, 0.25), Vector3(0, 0.04, 0), B_BRONZE)
		_lames(sh, "MetalSleeve", [0.02, 0.11, 0.12], [-0.22, 0.125, 0.135], 3, B_RED_D, B_IRON)
		_loft(sh, "SleeveHem", [[-0.21, 0.13, 0.14], [-0.26, 0.135, 0.145]], B_RED)
	# 頸巾
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.11, 0.11], [0.02, 0.17, 0.15], [-0.06, 0.19, 0.16]], B_RED)
	_sash(root, 0.21)


## 圓頂盔：護頸外翻、青銅眉、高盔纓（大盾刀兵）
static func helm_dome_tassel(root: Node3D) -> void:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_box(head, "Beard", Vector3(0.11, 0.07, 0.04), Vector3(0, 0.02, 0.115), DARK)
	_lames(head, "MetalNape", [0.18, 0.155, 0.16], [-0.09, 0.225, 0.215], 3, B_IRON, B_IRON_L, Vector2(0.85, TAU - 0.85))
	_loft(head, "MetalDome", [[0.40, 0.02, 0.02], [0.37, 0.08, 0.085], [0.28, 0.145, 0.15], [0.17, 0.16, 0.165]], B_IRON_L)
	_loft(head, "MetalBrow", [[0.225, 0.162, 0.168], [0.17, 0.172, 0.18]], B_BRONZE)
	_box(head, "MetalFront", Vector3(0.07, 0.11, 0.03), Vector3(0, 0.255, 0.16), B_BRONZE)
	_cyl(head, "MetalSpike", 0.012, 0.03, 0.12, Vector3(0, 0.44, 0), B_BRONZE)
	for k in 4:
		_ball(head, "TeamTassel", Vector3(0.12 - 0.012 * k, 0.12, 0.12 - 0.012 * k), Vector3(0, 0.50 - 0.055 * k * k * 0.5, -0.02 - 0.055 * k), TEAM)


## 朱紅長盾：青銅邊、中央圓護（大盾刀兵）
static func shield_long_red(root: Node3D) -> void:
	# 長盾：朱紅底、青銅邊、中央圓護；識別帶在上段
	var mt := _j(root, "ShieldMount")
	var tall := [[-0.22, 0.38], [-0.13, 0.46], [0.13, 0.46], [0.22, 0.38], [0.25, 0.0], [0.22, -0.50], [0.13, -0.58], [-0.13, -0.58], [-0.22, -0.50], [-0.25, 0.0]]
	_slab(mt, "Back", _scaled(tall, 0.94), B_BLACK, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", tall, B_BRONZE, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(tall, 0.87), B_RED, "shield", 0.045, 0.05)
	_box(mt, "Rib", Vector3(0.02, 0.045, 0.80), Vector3(0.09, 0, -0.06), B_RED_D)
	_slab(mt, "MetalRing", _oval(0.125, 0.125, -0.06), B_BRONZE, "shield", 0.10, 0.01)
	_slab(mt, "RingIn", _oval(0.085, 0.085, -0.06), B_BLACK, "shield", 0.112, 0.005)
	_slab(mt, "MetalBoss", _oval(0.05, 0.05, -0.06), B_BRONZE, "shield", 0.12, 0.03)
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.13), Vector3(0.085, 0, 0.27), TEAM)


## 手刀：單面刃、越往前越寬（大盾刀兵）
static func weapon_shoudao(root: Node3D) -> void:
	# 手刀：單面刃，越往前越寬，刀尖斜切；環首
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.022, 0.18, Vector3(0, -0.02, 0), B_BLACK)
	_box(w, "MetalGuard", Vector3(0.13, 0.03, 0.08), Vector3(0.01, 0.08, 0), B_BRONZE)
	_ball(w, "MetalRingPommel", Vector3(0.085, 0.085, 0.04), Vector3(0, -0.14, 0), B_BRONZE)
	_slab(w, "MetalBlade", [[-0.03, 0.09], [0.04, 0.09], [0.075, 0.45], [0.085, 0.66], [0.02, 0.80], [-0.035, 0.84], [-0.03, 0.45]], BLADE, "blade", 0.0, 0.012)


## 明光甲：兩面大圓護、分片長腿裙、短披風（承胤重騎兵）。騎馬與落馬用同一套，戰袍只到大腿，腿裙掛在腿上跟著腿動
static func armor_mingguang(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_RED_D, "fore": B_IRON_L, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": B_RED_D, "shin": B_IRON, "shin_n": "MetalGreave", "boot": B_BLACK, "w": 1.06})
	_lames(spine, "MetalScale", [0.46, 0.18, 0.135], [0.02, 0.21, 0.17], 6, B_IRON_L, B_IRON)
	# 明光甲：兩面磨亮的大圓護、青銅框、中間一條甲絆，腹部再一面小的
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalMirrorRim", 0.104, 0.112, 0.03, Vector3(0.105 * s, 0.30, 0.172), B_BRONZE, Vector3(84, 0, 0))
		_cyl(spine, "MetalMirror", 0.074, 0.082, 0.03, Vector3(0.105 * s, 0.305, 0.190), STEEL, Vector3(84, 0, 0))
		_box(spine, "Strap", Vector3(0.05, 0.20, 0.03), Vector3(0.10 * s, 0.45, 0.125), B_RED, Vector3(-34, 0, 0))
	_box(spine, "StrapV", Vector3(0.05, 0.36, 0.03), Vector3(0, 0.24, 0.186), B_RED, Vector3(-4, 0, 0))
	_loft(hips, "Belt", [[0.13, 0.22, 0.182], [0.03, 0.228, 0.19]], B_RED)
	_cyl(hips, "MetalBuckle", 0.070, 0.076, 0.035, Vector3(0, 0.085, 0.20), B_BRONZE, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.185, 0.16], [-0.30, 0.265, 0.23]], B_RED)
	for arc in [Vector2(0.42, PI - 0.36), Vector2(PI + 0.36, TAU - 0.42)]:
		_lames(hips, "MetalTasset", [0.03, 0.212, 0.18], [-0.16, 0.255, 0.222], 2, B_IRON_L, B_IRON, arc)
	for s in ["L", "R"]:
		var leg := _j(root, "Leg" + s)
		# 腿裙（Leo 2026-12-23）：左右兩片分開，蓋過膝蓋到小腿上段。上半掛在大腿、下半掛在小腿，騎馬時跟著腿彎
		var knee := _j(root, "Knee" + s)
		var out := 1.0 if s == "L" else -1.0
		_lames(leg, "MetalTasset", [-0.04, 0.122, 0.142], [-0.40, 0.132, 0.162], 4, B_IRON_L, B_IRON)
		_lames(knee, "MetalTasset", [0.05, 0.132, 0.162], [-0.13, 0.140, 0.176], 2, B_IRON_L, B_IRON)
		# 每片前後的內側邊鑲朱紅寬邊，看得出中間是開的；下緣青銅邊
		for z in [1.0, -1.0]:
			_box(leg, "TassetEdge", Vector3(0.075, 0.38, 0.03), Vector3(-0.085 * out, -0.22, 0.128 * z), B_RED, Vector3(-3 * z, -28 * out * z, 0))
			_box(knee, "TassetEdge", Vector3(0.075, 0.19, 0.03), Vector3(-0.090 * out, -0.035, 0.142 * z), B_RED, Vector3(-3 * z, -28 * out * z, 0))
		_loft(knee, "TassetHem", [[-0.11, 0.152, 0.188], [-0.165, 0.156, 0.192]], B_BRONZE)
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalCap", Vector3(0.27, 0.20, 0.29), Vector3(0, 0.05, 0), B_BRONZE)
		_lames(sh, "MetalSleeve", [0.02, 0.125, 0.135], [-0.22, 0.14, 0.15], 3, B_IRON_L, B_RED_D)
		_loft(sh, "SleeveHem", [[-0.21, 0.145, 0.155], [-0.26, 0.15, 0.16]], B_RED)
	# 短披風：只到腰，騎馬時不會插進馬背
	var back := Vector2(1.9, TAU - 1.9)
	_loft(spine, "Cape", [[0.47, 0.22, 0.15], [0.24, 0.27, 0.24, -0.02], [-0.10, 0.31, 0.29, -0.06]], B_RED, back, 16)
	_loft(spine, "CapeEdge", [[-0.07, 0.313, 0.293, -0.06], [-0.14, 0.318, 0.298, -0.065]], B_BRONZE, back, 16)
	_box(spine, "TeamSash", Vector3(0.14, 0.30, 0.03), Vector3(0, 0.12, -0.285), TEAM, Vector3(9, 0, 0))
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.12, 0.12], [0.02, 0.19, 0.16], [-0.06, 0.21, 0.17]], B_RED)


## 鳳翅盔：護頸外翻、兩側青銅鳳翅、高盔纓（承胤重騎兵）
static func helm_phoenix(root: Node3D) -> void:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_box(head, "Beard", Vector3(0.13, 0.08, 0.04), Vector3(0, 0.015, 0.115), DARK)
	_lames(head, "MetalNape", [0.19, 0.158, 0.163], [-0.10, 0.245, 0.23], 3, B_IRON_L, B_RED_D, Vector2(0.80, TAU - 0.80))
	_loft(head, "MetalDome", [[0.42, 0.02, 0.02], [0.385, 0.08, 0.085], [0.28, 0.150, 0.155], [0.17, 0.163, 0.168]], B_IRON_L)
	_loft(head, "MetalBrow", [[0.235, 0.166, 0.172], [0.17, 0.177, 0.185]], B_BRONZE)
	_box(head, "MetalFront", Vector3(0.09, 0.14, 0.03), Vector3(0, 0.27, 0.165), B_BRONZE)
	for s in [1.0, -1.0]:
		for k in 3:
			_box(head, "MetalWing", Vector3(0.025, 0.17 - 0.03 * k, 0.06), Vector3((0.185 + 0.012 * k) * s, 0.29 - 0.035 * k, 0.03 - 0.055 * k), B_BRONZE, Vector3(-28, 0, -14 * s))
	_cyl(head, "MetalSpike", 0.014, 0.034, 0.14, Vector3(0, 0.46, 0), B_BRONZE)
	for k in 5:
		_ball(head, "TeamTassel", Vector3(0.14 - 0.012 * k, 0.14, 0.14 - 0.012 * k), Vector3(0, 0.55 - 0.03 * k * k, -0.02 - 0.062 * k), TEAM)


## 東方騎兵盾：寬橢圓、朱紅底、中央圓護（承胤重騎兵）
static func shield_oval_cav(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var oval := _oval(0.32, 0.40, -0.04)
	_slab(mt, "Back", _scaled(oval, 0.94), B_BLACK, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", oval, B_BRONZE, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(oval, 0.86), B_RED, "shield", 0.045, 0.05)
	_slab(mt, "MetalRing", _oval(0.165, 0.185, -0.04), B_BRONZE, "shield", 0.085, 0.01)
	_slab(mt, "RingIn", _oval(0.125, 0.145, -0.04), B_BLACK, "shield", 0.097, 0.005)
	_slab(mt, "MetalBoss", _oval(0.075, 0.075, -0.04), B_BRONZE, "shield", 0.105, 0.05)
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.11), Vector3(0.085, 0, 0.215), TEAM)


## 橫刀：窄直單面刃、小護手、環首（騎兵用，比步兵的短一點）
static func weapon_hengdao_cav(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.019, 0.02, 0.19, Vector3(0, -0.02, 0), B_RED_D)
	_box(w, "MetalGuard", Vector3(0.10, 0.03, 0.06), Vector3(0, 0.085, 0), B_BRONZE)
	_ball(w, "MetalRingPommel", Vector3(0.08, 0.08, 0.035), Vector3(0, -0.14, 0), B_BRONZE)
	_slab(w, "MetalBlade", [[-0.028, 0.10], [0.030, 0.10], [0.030, 0.84], [-0.028, 0.93]], BLADE, "blade", 0.0, 0.012)


## 馬槊：暗紅長桿、紅纓、又長又寬的槍頭（長度跟通用騎槍一樣）
static func lance_shuo(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Lance__Haft", 0.026, 0.028, 2.1, Vector3(0, 0.55, 0), B_RED_D)
	_cyl(w, "Lance__MetalButt", 0.034, 0.02, 0.12, Vector3(0, -0.52, 0), B_BRONZE)
	_cyl(w, "Lance__MetalCollar", 0.036, 0.036, 0.08, Vector3(0, 1.50, 0), B_BRONZE)
	for k in 3:
		_ball(w, "Lance__Tassel", Vector3(0.13 - 0.02 * k, 0.12, 0.13 - 0.02 * k), Vector3(0, 1.44 - 0.07 * k, 0), B_RED)
	_slab(w, "Lance__MetalBlade", [[-0.028, 1.52], [0.028, 1.52], [0.062, 1.62], [0.0, 1.88], [-0.062, 1.62]], BLADE, "blade", 0.0, 0.02)


# ---------------------------------------------------------------------------
# 步兵線
const STRAW := Color(0.66, 0.54, 0.31)        # 草鞋

# ---------------------------------------------------------------------------
## 交領的衣襟：領圈＋一條斜到腰側的寬邊
static func _collar(spine: Node3D, c: Color, z := 0.165) -> void:
	_loft(spine, "Scarf", [[0.52, 0.10, 0.095], [0.45, 0.145, 0.125]], c)
	_box(spine, "Tabard", Vector3(0.065, 0.42, 0.02), Vector3(0.01, 0.27, z), c, Vector3(-6, 0, -20))


## 麻布短衣、紅腰帶、綁腿、草鞋（徵召步兵）
static func armor_hemp_coat(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": HEMP, "fore": HEMP_D, "fore_n": "Wrap", "glove": SKIN, "thigh": HEMP_D, "shin": Color(0.42, 0.37, 0.30), "shin_n": "Wrap", "boot": STRAW, "w": 0.94})
	_loft(spine, "Tunic", [[0.48, 0.12, 0.11], [0.40, 0.19, 0.145], [0.24, 0.195, 0.165], [0.0, 0.172, 0.15]], HEMP)
	_collar(spine, B_RED)
	_loft(hips, "Skirt", [[0.08, 0.172, 0.15], [-0.30, 0.245, 0.215]], HEMP)
	_loft(hips, "SkirtHem", [[-0.27, 0.242, 0.212], [-0.32, 0.25, 0.22]], HEMP_D)
	_loft(hips, "Belt", [[0.12, 0.18, 0.158], [0.03, 0.188, 0.165]], B_RED)
	_box(hips, "Belt", Vector3(0.07, 0.24, 0.02), Vector3(0.10, -0.06, 0.185), B_RED, Vector3(-9, 0, 4))
	_sash(root, 0.18)


## 朱紅戰袍外面套短札甲：黑鐵甲片只護胸腹，肩上兩條紅帶（長槍兵）
static func armor_short_lamellar(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_RED, "fore": LEATHER_D, "glove": LEATHER_D, "thigh": B_BLACK, "shin": B_BLACK, "shin_n": "Wrap", "boot": LEATHER_D, "w": 0.98})
	_loft(spine, "Robe", [[0.49, 0.12, 0.11], [0.40, 0.19, 0.145], [0.30, 0.198, 0.16]], B_RED)
	_lames(spine, "MetalScale", [0.38, 0.185, 0.155], [0.02, 0.20, 0.165], 5, B_IRON_L, B_IRON)
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.055, 0.20, 0.03), Vector3(0.10 * s, 0.43, 0.115), HIDE_L, Vector3(-34, 0, 0))
	_loft(hips, "Belt", [[0.12, 0.205, 0.172], [0.04, 0.21, 0.176]], LEATHER)
	_loft(hips, "Robe", [[0.05, 0.18, 0.155], [-0.42, 0.265, 0.232]], B_RED)
	_loft(hips, "RobeHem", [[-0.38, 0.262, 0.23], [-0.44, 0.272, 0.238]], B_BLACK)
	for arc in [Vector2(0.45, PI - 0.4), Vector2(PI + 0.4, TAU - 0.45)]:
		_lames(hips, "MetalTasset", [0.03, 0.208, 0.176], [-0.17, 0.24, 0.21], 3, B_IRON, B_IRON_L, arc)
	_sash(root, 0.20)


## 步人甲：全身鐵札甲，甲裙一直蓋到小腿，兩肩大片披膊（重裝長槍兵）
static func armor_buren(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_BLACK, "fore": B_IRON_L, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": B_RED_D, "shin": B_IRON, "shin_n": "MetalGreave", "boot": B_BLACK, "w": 1.06})
	_lames(spine, "MetalScale", [0.46, 0.18, 0.14], [0.02, 0.215, 0.178], 6, B_IRON, BUREN)
	_box(spine, "StrapV", Vector3(0.05, 0.40, 0.03), Vector3(0, 0.24, 0.182), B_RED_D, Vector3(-4, 0, 0))
	_loft(hips, "Belt", [[0.13, 0.226, 0.19], [0.04, 0.232, 0.196]], B_RED)
	_cyl(hips, "MetalBuckle", 0.06, 0.065, 0.03, Vector3(0, 0.085, 0.206), B_BRONZE, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.18, 0.155], [-0.58, 0.275, 0.24]], B_RED_D)
	for arc in [Vector2(0.16, PI - 0.14), Vector2(PI + 0.14, TAU - 0.16)]:
		_lames(hips, "MetalTasset", [0.03, 0.215, 0.185], [-0.52, 0.30, 0.265], 7, B_IRON, BUREN, arc)
		_loft(hips, "TassetHem", [[-0.51, 0.314, 0.279], [-0.57, 0.32, 0.285]], B_RED, arc)
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		_lames(sh, "MetalSleeve", [0.10, 0.105, 0.115], [-0.26, 0.145, 0.155], 5, B_IRON, BUREN)
		_loft(sh, "SleeveHem", [[-0.25, 0.150, 0.160], [-0.295, 0.153, 0.163]], B_RED)
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.11, 0.11], [0.02, 0.17, 0.15], [-0.06, 0.19, 0.16]], B_RED_D)
	_sash(root, 0.23)


## 半身步人甲：胸腹與短甲裙是鐵札甲，兩袖紅戰袍捲起、露前臂護腕，方便揮陌刀（陌刀兵）
static func armor_buren_half(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_RED, "fore": B_BLACK, "glove": LEATHER_D, "thigh": B_BLACK, "shin": B_IRON, "shin_n": "MetalGreave", "boot": B_BLACK, "w": 1.05})
	_lames(spine, "MetalScale", [0.45, 0.175, 0.14], [0.02, 0.208, 0.172], 6, B_IRON, B_BLACK)
	# 斜掛的紅肩帶與一面小護心鏡
	_box(spine, "Strap", Vector3(0.06, 0.52, 0.02), Vector3(0.0, 0.25, 0.178), B_RED, Vector3(-3, 0, 32))
	_cyl(spine, "MetalMirror", 0.070, 0.078, 0.03, Vector3(0, 0.27, 0.196), B_BRONZE, Vector3(86, 0, 0))
	_loft(hips, "Belt", [[0.14, 0.222, 0.184], [0.03, 0.23, 0.19]], B_RED)
	_loft(hips, "Robe", [[0.04, 0.18, 0.155], [-0.50, 0.275, 0.24]], B_RED)
	_loft(hips, "RobeHem", [[-0.46, 0.274, 0.239], [-0.53, 0.284, 0.248]], B_BLACK)
	for arc in [Vector2(0.30, PI - 0.26), Vector2(PI + 0.26, TAU - 0.30)]:
		_lames(hips, "MetalTasset", [0.03, 0.212, 0.18], [-0.27, 0.262, 0.23], 4, B_IRON, B_BLACK, arc)
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		_lames(sh, "MetalSleeve", [0.09, 0.10, 0.11], [-0.10, 0.128, 0.138], 3, B_IRON, B_BLACK)
		_loft(_j(root, "Elbow" + s), "Cuff_Roll", [[0.05, 0.095, 0.095], [-0.04, 0.10, 0.10]], B_RED_D)
	_sash(root, 0.22)


## 山文甲配長戰袍：青銅色甲緣、兩肩獸面護肩、背後短披風（長戟兵）
static func armor_shanwen_long(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_BLACK, "fore": B_BRONZE, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": B_BLACK, "shin": B_BLACK, "boot": B_BLACK, "w": 1.03})
	_lames(spine, "MetalScale", [0.46, 0.175, 0.135], [0.02, 0.208, 0.168], 6, B_IRON, B_BRONZE.darkened(0.45))
	_box(spine, "StrapV", Vector3(0.05, 0.36, 0.03), Vector3(0, 0.25, 0.176), B_RED, Vector3(-4, 0, 0))
	_loft(spine, "StrapH", [[0.20, 0.206, 0.172], [0.15, 0.209, 0.175]], B_RED)
	_loft(hips, "Belt", [[0.13, 0.216, 0.18], [0.03, 0.224, 0.186]], B_BLACK)
	_cyl(hips, "MetalBuckle", 0.065, 0.07, 0.03, Vector3(0, 0.08, 0.198), B_BRONZE, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.18, 0.155], [-0.60, 0.29, 0.255]], B_BLACK)
	_loft(hips, "RobeHem", [[-0.55, 0.29, 0.255], [-0.63, 0.30, 0.265]], B_RED)
	for arc in [Vector2(0.34, PI - 0.30), Vector2(PI + 0.30, TAU - 0.34)]:
		_lames(hips, "MetalTasset", [0.03, 0.208, 0.177], [-0.30, 0.268, 0.235], 4, B_IRON, B_BRONZE.darkened(0.45), arc)
		_loft(hips, "TassetHem", [[-0.29, 0.280, 0.247], [-0.34, 0.286, 0.252]], B_BRONZE, arc)
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalCap", Vector3(0.26, 0.20, 0.27), Vector3(0, 0.05, 0), B_BRONZE)
		_lames(sh, "MetalSleeve", [0.0, 0.115, 0.125], [-0.18, 0.125, 0.135], 2, B_IRON, B_BRONZE.darkened(0.45))
	var back := Vector2(1.9, TAU - 1.9)
	_loft(spine, "Cape", [[0.47, 0.22, 0.15], [0.24, 0.26, 0.22, -0.02], [-0.20, 0.30, 0.27, -0.06]], B_RED, back, 16)
	_box(spine, "TeamSash", Vector3(0.14, 0.30, 0.03), Vector3(0, 0.10, -0.275), TEAM, Vector3(9, 0, 0))
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.11, 0.11], [0.02, 0.18, 0.155], [-0.06, 0.20, 0.165]], B_RED)


## 牛皮札甲：棕色皮片用紅繩串起，單邊皮披膊（刀盾兵）
static func armor_hide_lamellar(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_RED_D, "fore": HIDE, "glove": LEATHER_D, "thigh": B_BLACK, "shin": B_RED_D, "shin_n": "Wrap", "boot": LEATHER_D, "w": 0.99})
	_loft(spine, "Robe", [[0.49, 0.12, 0.11], [0.42, 0.18, 0.14]], B_RED_D)
	_lames(spine, "Pad", [0.44, 0.175, 0.14], [0.02, 0.202, 0.166], 5, HIDE_L, HIDE)
	for y in [0.35, 0.18]:
		_loft(spine, "Lace", [[y, 0.200, 0.166], [y - 0.025, 0.202, 0.168]], B_RED)
	_loft(hips, "Belt", [[0.12, 0.208, 0.174], [0.04, 0.213, 0.179]], B_BLACK)
	_cyl(hips, "MetalBuckle", 0.045, 0.05, 0.03, Vector3(0, 0.08, 0.184), B_BRONZE, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.05, 0.18, 0.155], [-0.36, 0.255, 0.222]], B_RED_D)
	for arc in [Vector2(0.40, PI - 0.36), Vector2(PI + 0.36, TAU - 0.40)]:
		_lames(hips, "Pad", [0.03, 0.21, 0.178], [-0.24, 0.255, 0.224], 3, HIDE_L, HIDE, arc)
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "Pad", [0.09, 0.098, 0.108], [-0.15, 0.122, 0.132], 3, HIDE_L, HIDE)
	_sash(root, 0.21)


static func _face(root: Node3D) -> Node3D:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	return head


## 頭巾包髮髻，布結垂在腦後（徵召步兵）
static func helm_headcloth(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Hair", [[0.20, 0.136, 0.140], [0.08, 0.142, 0.142, -0.01], [0.03, 0.12, 0.12, -0.02]], DARK, Vector2(1.1, TAU - 1.1))
	_loft(head, "Wrap", [[0.33, 0.06, 0.065, -0.01], [0.29, 0.125, 0.130], [0.19, 0.146, 0.150]], B_RED_D)
	_ball(head, "Wrap", Vector3(0.12, 0.12, 0.12), Vector3(0, 0.36, -0.04), B_RED_D)
	_loft(head, "TeamBand", [[0.235, 0.147, 0.152], [0.190, 0.152, 0.157]], TEAM)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.07, 0.13, 0.03), Vector3(0.02 * k, 0.15 - 0.10 * k, -0.175 - 0.02 * k), TEAM, Vector3(12, 0, 6))


## 熟鐵圓盔：窄帽簷、皮護耳、小紅纓座（長槍兵）
static func helm_iron_pot(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Pad", [[0.19, 0.150, 0.155], [0.0, 0.160, 0.160, -0.01]], HIDE, Vector2(0.95, TAU - 0.95))
	_loft(head, "MetalDome", [[0.40, 0.02, 0.02], [0.365, 0.085, 0.09], [0.28, 0.142, 0.148], [0.22, 0.152, 0.158]], B_IRON)
	_loft(head, "MetalBrow", [[0.235, 0.156, 0.162], [0.205, 0.180, 0.188]], B_BLACK)
	_cyl(head, "MetalSpike", 0.012, 0.028, 0.08, Vector3(0, 0.42, 0), B_BRONZE)
	for k in 2:
		_ball(head, "TeamTassel", Vector3(0.10, 0.10, 0.10), Vector3(0, 0.47 - 0.04 * k, -0.02 - 0.05 * k), TEAM)


## 步人盔：深圓頂、前面護額、三層大護頸一直圍到臉頰（重裝長槍兵）
static func helm_buren(root: Node3D) -> void:
	var head := _face(root)
	_lames(head, "MetalNape", [0.20, 0.158, 0.163], [-0.12, 0.235, 0.225], 4, B_IRON, BUREN, Vector2(0.95, TAU - 0.95))
	_loft(head, "MetalDome", [[0.41, 0.02, 0.02], [0.38, 0.085, 0.09], [0.28, 0.150, 0.156], [0.205, 0.161, 0.167]], BUREN)
	for a in 4:
		_box(head, "MetalRib", Vector3(0.022, 0.20, 0.022), Vector3(sin(TAU * a / 4 + 0.785) * 0.130, 0.315, cos(TAU * a / 4 + 0.785) * 0.135), B_BRONZE, Vector3(0, 45 + 90 * a, 0) + Vector3(-28, 0, 0))
	_loft(head, "MetalBrow", [[0.255, 0.164, 0.170], [0.205, 0.173, 0.180]], B_BRONZE)
	_cyl(head, "MetalSpike", 0.014, 0.034, 0.10, Vector3(0, 0.44, 0), B_BRONZE)
	for k in 3:
		_ball(head, "TeamTassel", Vector3(0.13 - 0.012 * k, 0.12, 0.13 - 0.012 * k), Vector3(0, 0.50 - 0.05 * k, -0.02 - 0.055 * k), TEAM)


## 青銅緣圓盔，兩側小翼、護頸披在肩上（長戟兵）
static func helm_wing_dome(root: Node3D) -> void:
	var head := _face(root)
	_box(head, "Beard", Vector3(0.10, 0.06, 0.04), Vector3(0, 0.02, 0.115), DARK)
	_lames(head, "MetalNape", [0.18, 0.156, 0.161], [-0.07, 0.215, 0.205], 3, B_IRON, B_BRONZE.darkened(0.45), Vector2(0.9, TAU - 0.9))
	_loft(head, "MetalDome", [[0.40, 0.02, 0.02], [0.37, 0.08, 0.085], [0.28, 0.146, 0.151], [0.17, 0.160, 0.165]], B_IRON)
	_loft(head, "MetalBrow", [[0.230, 0.163, 0.169], [0.17, 0.173, 0.181]], B_BRONZE)
	for s in [1.0, -1.0]:
		_box(head, "MetalWing", Vector3(0.025, 0.15, 0.07), Vector3(0.180 * s, 0.27, 0.0), B_BRONZE, Vector3(-24, 0, -16 * s))
	_cyl(head, "MetalSpike", 0.012, 0.03, 0.12, Vector3(0, 0.44, 0), B_BRONZE)
	for k in 3:
		_ball(head, "TeamTassel", Vector3(0.12 - 0.012 * k, 0.12, 0.12 - 0.012 * k), Vector3(0, 0.51 - 0.05 * k, -0.02 - 0.055 * k), TEAM)


## 皮盔：棕色皮片拼成圓頂，鐵箍一圈（刀盾兵）
static func helm_leather_dome(root: Node3D) -> void:
	var head := _face(root)
	_lames(head, "Pad", [0.19, 0.152, 0.157], [-0.03, 0.185, 0.178], 2, HIDE, HIDE_L, Vector2(0.95, TAU - 0.95))
	_loft(head, "Hat", [[0.38, 0.03, 0.03], [0.355, 0.085, 0.09], [0.28, 0.142, 0.148], [0.19, 0.155, 0.161]], HIDE_L)
	_box(head, "HatRidge", Vector3(0.03, 0.03, 0.24), Vector3(0, 0.365, 0), HIDE)
	_loft(head, "MetalBrow", [[0.225, 0.158, 0.164], [0.18, 0.164, 0.170]], B_IRON_L)
	for k in 2:
		_ball(head, "TeamTassel", Vector3(0.10, 0.10, 0.10), Vector3(0, 0.42 - 0.04 * k, -0.02 - 0.05 * k), TEAM)


## 高纓盔：往後垂的長盔纓、鐵面頰（陌刀兵）
static func helm_high_plume(root: Node3D) -> void:
	var head := _face(root)
	_box(head, "Beard", Vector3(0.13, 0.09, 0.04), Vector3(0, 0.005, 0.115), DARK)
	_lames(head, "MetalNape", [0.19, 0.157, 0.162], [-0.05, 0.205, 0.198], 3, B_BLACK, B_IRON, Vector2(0.70, TAU - 0.70))
	_loft(head, "MetalDome", [[0.41, 0.03, 0.03], [0.37, 0.09, 0.095], [0.28, 0.147, 0.152], [0.18, 0.160, 0.165]], B_BLACK)
	_loft(head, "MetalBrow", [[0.235, 0.163, 0.169], [0.18, 0.172, 0.180]], B_IRON_L)
	_box(head, "MetalFront", Vector3(0.06, 0.12, 0.03), Vector3(0, 0.27, 0.158), B_BRONZE)
	_cyl(head, "MetalSpike", 0.018, 0.036, 0.16, Vector3(0, 0.46, 0), B_BRONZE)
	for k in 4:
		_ball(head, "TeamTassel", Vector3(0.12, 0.13, 0.12), Vector3(0, 0.57 + 0.05 * k - 0.035 * k * k, -0.01 - 0.05 * k), TEAM)


## 藤牌：黃褐色圓盾、一圈圈藤編、中間紅布（徵召步兵）
static func shield_rattan(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var straw := Color(0.50, 0.38, 0.20)
	_slab(mt, "Back", _oval(0.26, 0.26), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", _oval(0.28, 0.28), straw.darkened(0.45), "shield", 0.03, 0.03)
	for k in 3:
		_slab(mt, "Face", _oval(0.25 - 0.065 * k, 0.25 - 0.065 * k), straw if k % 2 == 0 else straw.darkened(0.30), "shield", 0.045 + 0.014 * k, 0.03)
	_slab(mt, "Center", _oval(0.07, 0.07), B_RED, "shield", 0.10, 0.03)
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.08), Vector3(0.095, 0, 0.15), TEAM)


## 六角長盾：黑底、朱紅直條、皮邊（長槍兵）
static func shield_six_corner(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[0.0, 0.46], [0.22, 0.30], [0.22, -0.36], [0.0, -0.52], [-0.22, -0.36], [-0.22, 0.30]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", o, HIDE_L, "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(o, 0.87), B_BLACK, "shield", 0.045, 0.04)
	_box(mt, "Rib", Vector3(0.02, 0.10, 0.72), Vector3(0.082, 0, -0.03), B_RED)
	_slab(mt, "MetalBoss", _oval(0.065, 0.065, -0.05), B_IRON_L, "shield", 0.10, 0.03)
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.10), Vector3(0.078, 0, 0.22), TEAM)


## 步兵大方盾：上緣三個尖、鐵邊，中央青銅獸面（重裝長槍兵）
static func shield_tower(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.25, 0.42], [-0.13, 0.44], [0.0, 0.52], [0.13, 0.44], [0.25, 0.42], [0.25, -0.58], [-0.25, -0.58]]
	_slab(mt, "Back", _scaled(o, 0.94), B_BLACK, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, B_IRON_L, "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(o, 0.88), B_RED_D, "shield", 0.045, 0.04)
	for y in [0.13, -0.13]:
		_box(mt, "Rib", Vector3(0.02, 0.03, 0.84), Vector3(0.080, y, -0.06), B_BRONZE)
	# 獸面：寬額、兩隻眼、一排牙
	_slab(mt, "MetalFace", [[-0.13, 0.08], [-0.15, 0.16], [0.0, 0.11], [0.15, 0.16], [0.13, 0.08], [0.10, -0.14], [-0.10, -0.14]], B_BRONZE, "shield", 0.088, 0.03)
	for s in [1.0, -1.0]:
		_box(mt, "Eye", Vector3(0.03, 0.05, 0.04), Vector3(0.115, 0.055 * s, 0.04), DARK)
	_box(mt, "Slit", Vector3(0.03, 0.13, 0.035), Vector3(0.115, 0, -0.07), DARK)
	_box(mt, "TeamBand", Vector3(0.025, 0.40, 0.10), Vector3(0.085, 0, 0.27), TEAM)


## 大圓盾：朱紅底、黑圈、六顆銅釘（刀盾兵）
static func shield_round_red(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var z := -0.03
	_slab(mt, "Back", _oval(0.33, 0.33, z), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", _oval(0.35, 0.35, z), HIDE, "shield", 0.03, 0.04)
	_slab(mt, "Face", _oval(0.31, 0.31, z), B_RED, "shield", 0.045, 0.04)
	_slab(mt, "Ring", _oval(0.19, 0.19, z), B_BLACK, "shield", 0.078, 0.01)
	_slab(mt, "Face", _oval(0.145, 0.145, z), B_RED, "shield", 0.088, 0.01)
	_slab(mt, "MetalBoss", _oval(0.075, 0.075, z), B_BRONZE, "shield", 0.095, 0.04)
	for a in 6:
		_slab(mt, "MetalStud", _oval(0.030, 0.030).map(func(q): return [q[0] + cos(TAU * a / 6.0) * 0.25, q[1] + sin(TAU * a / 6.0) * 0.25 + z]), B_BRONZE, "shield", 0.075, 0.02)
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.09), Vector3(0.095, 0, 0.17), TEAM)


## 長槍：桿長與槍頭位置照通用長槍，只換樣子
static func _spear(root: Node3D, haft: Color, metal: Color, tassel: bool, wide: float) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Haft", 0.022, 0.024, 2.1, Vector3(0, 0.55, 0), haft)
	_cyl(w, "MetalCollar", 0.034, 0.034, 0.08, Vector3(0, 1.56, 0), metal)
	if tassel:
		for k in 2:
			_ball(w, "Tassel", Vector3(0.13 - 0.02 * k, 0.12, 0.13 - 0.02 * k), Vector3(0, 1.50 - 0.07 * k, 0), B_RED)
	_slab(w, "MetalBlade", [[-0.022, 1.58], [0.022, 1.58], [wide, 1.67], [0.0, 1.86], [-wide, 1.67]], BLADE, "blade", 0.0, 0.02)


static func weapon_spear_plain(root: Node3D) -> void:
	_spear(root, WOOD, B_IRON_L, false, 0.040)


static func weapon_spear_tassel(root: Node3D) -> void:
	_spear(root, B_RED_D, B_IRON_L, true, 0.045)


static func weapon_spear_bronze(root: Node3D) -> void:
	_spear(root, B_BLACK, B_BRONZE, true, 0.060)
	_cyl(_j(root, "WeaponMount"), "MetalButt", 0.034, 0.02, 0.12, Vector3(0, -0.52, 0), B_BRONZE)


## 從通用兵器裡只留一種（橫刀、戟：模型在 NationRigs.b_weapons）
static func _shared_weapon(root: Node3D, prefix: String) -> void:
	var w := _j(root, "WeaponMount")
	var before := w.get_children()          # 弩也掛在這隻手，不能一起刪掉
	b_weapons(w)
	for m in w.get_children():
		if not before.has(m) and not String(m.name).begins_with(prefix):
			w.remove_child(m)
			m.free()


static func weapon_hengdao(root: Node3D) -> void:
	_shared_weapon(root, "HengDao_")


static func weapon_ji(root: Node3D) -> void:
	_shared_weapon(root, "Ji_")


# ---------------------------------------------------------------------------
# 弓弩線
# ---------------------------------------------------------------------------
## 朱紅圓領袍、右肩一片皮披膊、寬皮腰封（強弓手）
static func armor_archer_robe(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_RED, "fore": HIDE, "glove": LEATHER_D, "thigh": B_BLACK, "shin": B_BLACK, "boot": B_BLACK, "w": 0.97})
	_loft(spine, "Robe", [[0.50, 0.11, 0.105], [0.41, 0.19, 0.145], [0.24, 0.198, 0.168], [0.0, 0.176, 0.152]], B_RED)
	_loft(spine, "Scarf", [[0.53, 0.10, 0.095], [0.47, 0.135, 0.12]], B_BLACK)
	_loft(spine, "Pad", [[0.13, 0.194, 0.168], [-0.02, 0.188, 0.162]], HIDE_L)
	_box(spine, "Strap", Vector3(0.05, 0.50, 0.02), Vector3(0.0, 0.27, 0.166), HIDE, Vector3(-3, 0, 34))
	_loft(hips, "Belt", [[0.13, 0.196, 0.168], [0.05, 0.200, 0.172]], B_BLACK)
	_cyl(hips, "MetalBuckle", 0.045, 0.05, 0.03, Vector3(0, 0.085, 0.178), B_BRONZE, Vector3(90, 0, 0))
	_loft(hips, "Skirt", [[0.06, 0.176, 0.152], [-0.44, 0.272, 0.238]], B_RED)
	_loft(hips, "SkirtHem", [[-0.40, 0.268, 0.234], [-0.46, 0.278, 0.244]], B_BRONZE.darkened(0.2))
	_lames(_j(root, "ShoulderR"), "Pad", [0.09, 0.10, 0.11], [-0.16, 0.122, 0.132], 3, HIDE_L, HIDE)
	_sash(root, 0.20)


## 全身鐵札甲配黑戰袍、兩肩披膊、腰間寬紅布（重弩兵）
static func armor_xbow_heavy(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_BLACK, "fore": B_BLACK, "glove": LEATHER_D, "thigh": B_BLACK, "shin": B_IRON, "shin_n": "MetalGreave", "boot": B_BLACK, "w": 1.03})
	_lames(spine, "MetalScale", [0.46, 0.175, 0.138], [0.02, 0.205, 0.170], 6, B_RED_D, BUREN)
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.05, 0.20, 0.03), Vector3(0.10 * s, 0.44, 0.125), B_BRONZE, Vector3(-34, 0, 0))
	_loft(hips, "Belt", [[0.16, 0.214, 0.178], [0.02, 0.222, 0.186]], B_RED)
	_loft(hips, "Robe", [[0.04, 0.18, 0.155], [-0.48, 0.272, 0.238]], B_BLACK)
	_loft(hips, "RobeHem", [[-0.44, 0.272, 0.238], [-0.51, 0.282, 0.247]], B_RED)
	for arc in [Vector2(0.36, PI - 0.32), Vector2(PI + 0.32, TAU - 0.36)]:
		_lames(hips, "MetalTasset", [0.02, 0.210, 0.178], [-0.26, 0.258, 0.226], 4, B_RED_D, BUREN, arc)
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.10, 0.10, 0.11], [-0.20, 0.13, 0.14], 4, B_RED_D, BUREN)
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.11, 0.11], [0.02, 0.17, 0.15], [-0.06, 0.19, 0.16]], B_RED)
	_sash(root, 0.22)


## 尖頂竹笠，下面繫布帶（徵召弓手）
static func helm_bamboo_hat(root: Node3D) -> void:
	var head := _face(root)
	var bamboo := Color(0.50, 0.40, 0.22)
	_loft(head, "Hair", [[0.22, 0.136, 0.140], [0.08, 0.142, 0.142, -0.01], [0.03, 0.12, 0.12, -0.02]], DARK, Vector2(1.0, TAU - 1.0))
	_loft(head, "Hat", [[0.42, 0.01, 0.01], [0.35, 0.11, 0.112], [0.24, 0.265, 0.270]], bamboo)
	_loft(head, "HatRim", [[0.250, 0.258, 0.263], [0.222, 0.275, 0.280]], bamboo.darkened(0.35))
	_loft(head, "TeamBand", [[0.355, 0.108, 0.110], [0.305, 0.180, 0.183]], TEAM)


## 黑紗幞頭：方頂、腦後兩條垂帶（強弓手）
static func helm_futou(root: Node3D) -> void:
	var head := _face(root)
	_box(head, "Beard", Vector3(0.09, 0.05, 0.04), Vector3(0, 0.02, 0.115), DARK)
	_loft(head, "Hair", [[0.20, 0.136, 0.140], [0.08, 0.142, 0.142, -0.01], [0.03, 0.12, 0.12, -0.02]], DARK, Vector2(1.1, TAU - 1.1))
	_loft(head, "Wrap", [[0.31, 0.11, 0.115], [0.27, 0.142, 0.147], [0.19, 0.150, 0.155]], B_BLACK)
	_ball(head, "Wrap", Vector3(0.20, 0.15, 0.15), Vector3(0, 0.34, -0.045), B_BLACK)
	_loft(head, "TeamBand", [[0.240, 0.152, 0.157], [0.195, 0.156, 0.161]], TEAM)
	for s in [1.0, -1.0]:
		_box(head, "Wrap", Vector3(0.05, 0.22, 0.02), Vector3(0.05 * s, 0.10, -0.19), B_BLACK, Vector3(10, 0, 8 * s))


## 鐵笠盔：寬簷，簷下皮護頸（弩兵）
static func helm_iron_hat(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Pad", [[0.20, 0.150, 0.155], [-0.03, 0.175, 0.170, -0.01]], HIDE, Vector2(1.0, TAU - 1.0))
	_loft(head, "MetalDome", [[0.40, 0.02, 0.02], [0.37, 0.08, 0.085], [0.29, 0.135, 0.140], [0.24, 0.148, 0.153]], B_IRON)
	_loft(head, "MetalBrim", [[0.250, 0.146, 0.151], [0.205, 0.235, 0.242]], BUREN)
	_loft(head, "TeamBand", [[0.300, 0.136, 0.141], [0.248, 0.154, 0.159]], TEAM)
	_ball(head, "Tassel", Vector3(0.09, 0.09, 0.09), Vector3(0, 0.43, 0), B_RED)


## 小圓漆盾：黑漆底、朱紅圈、青銅盾臍（弓弩手、輕裝騎兵）
static func shield_lacquer(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.25, 0.25), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", _oval(0.27, 0.27), B_RED, "shield", 0.03, 0.03)
	_slab(mt, "Face", _oval(0.23, 0.23), B_BLACK, "shield", 0.045, 0.03)
	_slab(mt, "Ring", _oval(0.13, 0.13), B_RED, "shield", 0.070, 0.01)
	_slab(mt, "MetalBoss", _oval(0.08, 0.08), B_BRONZE, "shield", 0.080, 0.04)
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.08), Vector3(0.075, 0, 0.145), TEAM)


## 右腰箭袋、短弩箭袋
static func quiver_hip(root: Node3D) -> void:
	_quiver(root, B_BLACK, 0.44, B_RED)


static func quiver_bolts(root: Node3D) -> void:
	_quiver(root, HIDE, 0.30, HEMP)


# ---------------------------------------------------------------------------
# 騎兵線
# ---------------------------------------------------------------------------
## 朱紅短袍套黑皮背心、短肩巾、高筒馬靴（輕裝騎兵）
static func armor_rider_vest(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_RED, "fore": B_BLACK, "glove": LEATHER_D, "thigh": HEMP_D, "shin": B_BLACK, "boot": B_BLACK, "w": 0.97})
	_loft(spine, "Pad", [[0.47, 0.13, 0.12], [0.41, 0.195, 0.147], [0.25, 0.202, 0.170], [0.0, 0.180, 0.154]], B_BLACK)
	for y in [0.33, 0.22, 0.11]:
		_loft(spine, "Lace", [[y, 0.204, 0.172], [y - 0.025, 0.204, 0.172]], B_BRONZE.darkened(0.25))
	_loft(hips, "Skirt", [[0.06, 0.174, 0.150], [-0.26, 0.248, 0.218]], B_RED)
	_loft(hips, "SkirtHem", [[-0.23, 0.244, 0.214], [-0.28, 0.253, 0.223]], B_BLACK)
	_loft(hips, "Belt", [[0.11, 0.188, 0.162], [0.04, 0.194, 0.167]], HIDE_L)
	_loft(spine, "Scarf", [[0.56, 0.12, 0.115], [0.49, 0.18, 0.15], [0.42, 0.225, 0.178]], B_RED)
	_sash(root, 0.20)


## 素面明光甲：黑鐵札甲、胸前兩面青銅圓護、分片腿裙，沒有披風（裝甲騎兵）
static func armor_mingguang_plain(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_BLACK, "fore": B_IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": B_BLACK, "shin": B_IRON, "shin_n": "MetalGreave", "boot": B_BLACK, "w": 1.04})
	_lames(spine, "MetalScale", [0.46, 0.178, 0.135], [0.02, 0.208, 0.168], 6, B_IRON, BUREN)
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalMirror", 0.080, 0.090, 0.03, Vector3(0.100 * s, 0.30, 0.176), B_BRONZE.darkened(0.15), Vector3(84, 0, 0))
		_box(spine, "Strap", Vector3(0.045, 0.20, 0.03), Vector3(0.10 * s, 0.45, 0.125), B_RED_D, Vector3(-34, 0, 0))
	_loft(hips, "Belt", [[0.13, 0.218, 0.180], [0.03, 0.225, 0.188]], B_RED_D)
	_loft(hips, "Robe", [[0.04, 0.185, 0.16], [-0.28, 0.260, 0.226]], B_RED_D)
	for arc in [Vector2(0.42, PI - 0.36), Vector2(PI + 0.36, TAU - 0.42)]:
		_lames(hips, "MetalTasset", [0.03, 0.210, 0.178], [-0.18, 0.254, 0.221], 3, B_IRON, BUREN, arc)
	for s in ["L", "R"]:
		_lames(_j(root, "Leg" + s), "MetalTasset", [-0.04, 0.120, 0.140], [-0.38, 0.130, 0.158], 4, B_IRON, BUREN)
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.10, 0.108, 0.118], [-0.20, 0.135, 0.145], 4, B_IRON, BUREN)
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.11, 0.11], [0.02, 0.18, 0.155], [-0.06, 0.20, 0.165]], B_RED)
	_sash(root, 0.215)


## 東方騎兵盾，黑底紅圈、鐵邊（裝甲騎兵）
static func shield_oval_black(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var oval := _oval(0.29, 0.37, -0.04)
	_slab(mt, "Back", _scaled(oval, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", oval, B_IRON_L, "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(oval, 0.87), B_BLACK, "shield", 0.045, 0.04)
	_slab(mt, "Ring", _oval(0.155, 0.185, -0.04), B_RED, "shield", 0.080, 0.01)
	_slab(mt, "RingIn", _oval(0.115, 0.145, -0.04), B_BLACK, "shield", 0.092, 0.005)
	_slab(mt, "MetalBoss", _oval(0.065, 0.065, -0.04), B_IRON_L, "shield", 0.098, 0.04)
	_box(mt, "TeamBand", Vector3(0.025, 0.34, 0.10), Vector3(0.080, 0, 0.20), TEAM)


# ---------------------------------------------------------------------------
# 鴻翼背嵬（長城派系領主的精兵，Leo 2026-12-24）：黑鐵札甲、暗銀邊、明顯的暗紅布，樸素耐用、有刮痕與修補。
# 飛鴻只出現在三個地方：盔側貼頭往後掃的深色羽片、額前小飛鴻、盾面的側面飛鴻。展翅的鴻翼盔留給孤鴻
# ---------------------------------------------------------------------------
const HY_IRON := Color(0.155, 0.155, 0.175)
const HY_IRON_L := Color(0.235, 0.235, 0.26)
const HY_SILVER := Color(0.40, 0.41, 0.44)      # 暗銀：邊、飛鴻紋
const HY_RED := Color(0.42, 0.055, 0.06)
const HY_RED_D := Color(0.27, 0.04, 0.05)
const HY_GREY := Color(0.13, 0.125, 0.135)


## 黑鐵札甲、暗紅圍巾與戰裙（戟衛）
static func armor_hongyi_foot(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	_hongyi_upper(root)
	# 戰裙長到小腿、下襬參差；兩側甲裙蓋到膝上，正面露出紅布
	_loft(hips, "Robe", [[0.04, 0.18, 0.155], [-0.56, 0.285, 0.25]], HY_RED)
	for k in 9:
		var a := TAU * k / 9.0
		_box(hips, "RobeRag", Vector3(0.13, 0.05 + 0.035 * (k % 3), 0.02), Vector3(sin(a) * 0.275, -0.57 - 0.01 * (k % 3), cos(a) * 0.24), HY_RED_D, Vector3(0, rad_to_deg(a), 0))
	for arc in [Vector2(0.36, PI - 0.30), Vector2(PI + 0.30, TAU - 0.36)]:
		_lames(hips, "MetalTasset", [0.03, 0.215, 0.185], [-0.38, 0.285, 0.252], 5, HY_IRON_L, HY_IRON, arc)
		_loft(hips, "TassetHem", [[-0.37, 0.298, 0.265], [-0.42, 0.303, 0.27]], LEATHER_D, arc)
	_sash(root, 0.25)


## 同一套黑鐵札甲的騎兵版：腿裙掛在腿上，騎馬時跟著腿彎（驍騎）
static func armor_hongyi_cav(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	_hongyi_upper(root)
	_loft(hips, "Robe", [[0.04, 0.185, 0.16], [-0.32, 0.268, 0.234]], HY_RED)
	for arc in [Vector2(0.42, PI - 0.36), Vector2(PI + 0.36, TAU - 0.42)]:
		_lames(hips, "MetalTasset", [0.03, 0.215, 0.183], [-0.16, 0.258, 0.225], 2, HY_IRON_L, HY_IRON, arc)
	for s in ["L", "R"]:
		var leg := _j(root, "Leg" + s)
		_lames(leg, "MetalTasset", [-0.04, 0.122, 0.142], [-0.34, 0.132, 0.160], 4, HY_IRON_L, HY_IRON)
		_loft(leg, "TassetHem", [[-0.33, 0.146, 0.174], [-0.38, 0.149, 0.177]], LEATHER_D)
		_loft(leg, "RobeRag", [[-0.37, 0.128, 0.150], [-0.45, 0.138, 0.162]], HY_RED)
	_sash(root, 0.23)


## 胸甲、肩甲、圍巾、短披風（兩種兵共用）
static func _hongyi_upper(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": HY_RED_D, "fore": HY_IRON_L, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": HY_GREY, "shin": LEATHER_D, "shin_n": "Wrap", "boot": LEATHER_D, "w": 1.07})
	_lames(spine, "MetalScale", [0.46, 0.18, 0.14], [0.02, 0.213, 0.175], 6, HY_IRON_L, HY_IRON)
	# 兩條皮肩帶、後來補上的兩片甲片
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.05, 0.20, 0.03), Vector3(0.12 * s, 0.44, 0.128), LEATHER_D, Vector3(-34, 0, 0))
	_box(spine, "MetalPatch", Vector3(0.080, 0.07, 0.02), Vector3(-0.10, 0.13, 0.170), HY_SILVER, Vector3(-4, -30, -6))
	_box(spine, "MetalPatch", Vector3(0.065, 0.06, 0.02), Vector3(0.09, 0.25, 0.166), HY_SILVER.darkened(0.25), Vector3(-6, 24, 8))
	_loft(hips, "Belt", [[0.14, 0.224, 0.187], [0.03, 0.23, 0.193]], LEATHER)
	_cyl(hips, "MetalBuckle", 0.055, 0.06, 0.03, Vector3(0, 0.085, 0.204), HY_SILVER, Vector3(90, 0, 0))
	for s in ["L", "R"]:
		var out := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalCap", Vector3(0.26, 0.19, 0.28), Vector3(0, 0.05, 0), HY_IRON_L)
		_lames(sh, "MetalSleeve", [0.02, 0.125, 0.135], [-0.20, 0.142, 0.152], 3, HY_IRON, HY_IRON_L)
		_loft(sh, "SleeveHem", [[-0.19, 0.150, 0.160], [-0.235, 0.153, 0.163]], LEATHER_D)
		# 肩甲上三道往後掃的羽翼線條，只比底下的鐵亮一點
		for k in 3:
			_box(sh, "MetalFeather", Vector3(0.022, 0.034, 0.20 - 0.045 * k), Vector3((0.092 + 0.018 * k) * out, 0.088 - 0.062 * k, -0.01 - 0.012 * k), HY_SILVER.darkened(0.2), Vector3(20, 26 * out, 0))
	# 厚圍巾，前面垂一段
	_loft(_j(root, "Neck"), "Scarf", [[0.045, 0.115, 0.105], [0.0, 0.19, 0.155], [-0.06, 0.235, 0.185], [-0.12, 0.215, 0.175]], HY_RED)
	_box(spine, "Scarf", Vector3(0.09, 0.20, 0.03), Vector3(0.05, 0.36, 0.172), HY_RED, Vector3(-10, 0, 8))
	# 短披風只到腰（騎馬不會插進馬背），下襬參差
	var back := Vector2(1.95, TAU - 1.95)
	_loft(spine, "Cape", [[0.47, 0.22, 0.15], [0.24, 0.27, 0.24, -0.02], [-0.08, 0.305, 0.285, -0.06]], HY_RED, back, 16)
	for k in 5:
		var a := PI + (k - 2) * 0.42
		_box(spine, "CapeRag", Vector3(0.12, 0.05 + 0.04 * ((k + 1) % 2), 0.02), Vector3(sin(a) * 0.30, -0.09, cos(a) * 0.28 - 0.06), HY_RED_D, Vector3(0, rad_to_deg(a), 0))


## 背嵬盔：黑鐵圓頂、暗銀眉、額前小飛鴻、兩側三片貼著盔往後掃的深色羽片、暗紅長纓。盔後布條是陣營色
static func helm_hongyi(root: Node3D) -> void:
	var head := _face(root)
	_box(head, "Beard", Vector3(0.10, 0.05, 0.04), Vector3(0, 0.015, 0.113), DARK)
	_lames(head, "MetalNape", [0.19, 0.157, 0.162], [-0.08, 0.215, 0.205], 3, HY_IRON, HY_IRON_L, Vector2(0.85, TAU - 0.85))
	_loft(head, "MetalDome", [[0.40, 0.02, 0.02], [0.37, 0.085, 0.09], [0.28, 0.148, 0.154], [0.18, 0.160, 0.166]], HY_IRON)
	_loft(head, "MetalBrow", [[0.225, 0.163, 0.169], [0.18, 0.171, 0.179]], HY_SILVER.darkened(0.2))
	# 額前飛鴻：一個小身體、兩道往上斜的短翅
	_box(head, "MetalFront", Vector3(0.030, 0.085, 0.025), Vector3(0, 0.255, 0.162), HY_SILVER)
	for s in [1.0, -1.0]:
		_box(head, "MetalFront", Vector3(0.075, 0.026, 0.022), Vector3(0.048 * s, 0.278, 0.156), HY_SILVER, Vector3(0, 18 * s, 24 * s))
		for k in 3:
			_box(head, "MetalFeather", Vector3(0.020, 0.040, 0.23 - 0.03 * k), Vector3((0.135 + 0.013 * k) * s, 0.305 - 0.042 * k, -0.055 - 0.008 * k), HY_IRON_L.lightened(0.10) if k % 2 == 0 else HY_IRON_L, Vector3(12, 24 * s, 0))
	_cyl(head, "MetalSpike", 0.014, 0.032, 0.10, Vector3(0, 0.43, 0), HY_SILVER.darkened(0.2))
	for k in 6:
		_ball(head, "Plume", Vector3(0.12 - 0.011 * k, 0.12, 0.13 - 0.008 * k), Vector3(0, 0.50 + 0.02 * k - 0.016 * k * k, -0.02 - 0.058 * k), HY_RED)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.085, 0.13, 0.03), Vector3(0, 0.17 - 0.11 * k, -0.205 - 0.022 * k), TEAM, Vector3(12, 0, 0))


## 長圓盾：黑鐵色盾面、暗銀邊、一隻側面往前飛的鴻雁。hw、hh = 半寬、半高
static func _hongyi_shield(root: Node3D, hw: float, hh: float) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(hw, hh, -0.04)
	_slab(mt, "Back", _scaled(o, 0.94), LEATHER_D, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, HY_SILVER.darkened(0.15), "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(o, 0.88), HY_GREY, "shield", 0.045, 0.10)
	# 飛鴻：長頸往前上方伸直、一翅往後上揚、一翅往前下撲、短尾
	for q in [
			[[-0.14, -0.13], [-0.05, -0.02], [0.05, 0.055], [0.17, 0.115], [0.19, 0.095], [0.09, 0.02], [0.02, -0.06]],
			[[0.035, 0.03], [-0.03, 0.12], [-0.14, 0.18], [-0.11, 0.08], [-0.055, -0.02]],
			[[0.055, 0.02], [0.105, -0.07], [0.115, -0.19], [0.03, -0.13], [-0.03, -0.05]]]:
		_slab(mt, "MetalGoose", q.map(func(p: Array) -> Array: return [p[0] * hw / 0.25 * 0.95, p[1] - 0.05]), HY_SILVER.lightened(0.12), "shield", 0.150, 0.006)
	_box(mt, "TeamBand", Vector3(0.025, hw * 1.25, 0.09), Vector3(0.085, 0, hh * 0.66 - 0.04), TEAM)
	# 刮痕與補釘
	_box(mt, "MetalPatch", Vector3(0.02, 0.09, 0.06), Vector3(0.080, hw * 0.45, -hh * 0.62), HY_IRON_L, Vector3(12, 0, 0))


static func shield_hongyi(root: Node3D) -> void:
	_hongyi_shield(root, 0.25, 0.41)


static func shield_hongyi_cav(root: Node3D) -> void:
	_hongyi_shield(root, 0.29, 0.38)


## 長戟：外型同 B 國的戟，黑鐵箍、暗紅纓。名字開頭 Ji__ = 自己的圖層（同一隻手還要拿弩與短刀）
static func weapon_ji_hongyi(root: Node3D) -> void:
	weapon_ji(root)
	for m in _j(root, "WeaponMount").get_children():
		var n := String(m.name)
		if n.begins_with("Ji_"):
			m.name = "Ji__" + n.substr(3)
			if n.contains("Collar") or n.contains("Butt") or n.contains("Arm"):
				_paint(m, HY_IRON_L)
			elif n.contains("Haft"):
				_paint(m, LEATHER_D)
			elif n.contains("Tassel"):
				_paint(m, HY_RED)


## 神臂弓：長弩身、又長又彎的木弩臂、前端一個踩著上弦的大鐵鐙
static func weapon_shenbi(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	var wood := Color(0.30, 0.18, 0.11)
	_box(w, "Xbow__Stock", Vector3(0.060, 0.90, 0.075), Vector3(0, 0.20, 0), wood)
	_box(w, "Xbow__Butt", Vector3(0.070, 0.16, 0.12), Vector3(0, -0.20, -0.025), wood)
	for y in [0.02, 0.40]:
		_box(w, "Xbow__MetalBand", Vector3(0.076, 0.045, 0.090), Vector3(0, y, 0), HY_IRON_L)
	for s in [1.0, -1.0]:
		_box(w, "Xbow__Prod", Vector3(0.27, 0.060, 0.052), Vector3(0.13 * s, 0.575, 0), HIDE, Vector3(0, 0, -7 * s))
		_box(w, "Xbow__Prod", Vector3(0.25, 0.046, 0.044), Vector3(0.365 * s, 0.505, 0), HIDE, Vector3(0, 0, -28 * s))
		_box(w, "Xbow__String", Vector3(0.48, 0.014, 0.014), Vector3(0.235 * s, 0.425, 0.02), Color(0.70, 0.68, 0.60), Vector3(0, 0, -3 * s))
		_box(w, "Xbow__MetalStirrup", Vector3(0.026, 0.15, 0.030), Vector3(0.062 * s, 0.725, 0), HY_IRON_L, Vector3(0, 0, -10 * s))
	_box(w, "Xbow__MetalStirrup", Vector3(0.17, 0.030, 0.034), Vector3(0, 0.80, 0), HY_IRON_L)
	_cyl(w, "Xbow__Bolt", 0.011, 0.011, 0.36, Vector3(0, 0.44, 0.055), WOOD)
	_cyl(w, "Xbow__MetalHead", 0.0, 0.028, 0.07, Vector3(0, 0.65, 0.055), BLADE)


## 短刀：橫刀的短版，黑鐵護手、暗紅柄（步兵貼身用；騎兵的長一截）
static func _hongyi_dao(root: Node3D, length: float) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.020, 0.022, 0.18, Vector3(0, -0.02, 0), HY_RED_D)
	_box(w, "MetalGuard", Vector3(0.11, 0.032, 0.06), Vector3(0, 0.082, 0), HY_IRON_L)
	_ball(w, "MetalRingPommel", Vector3(0.08, 0.08, 0.035), Vector3(0, -0.135, 0), HY_SILVER)
	_slab(w, "MetalBlade", [[-0.030, 0.10], [0.034, 0.10], [0.036, length - 0.10], [-0.030, length]], BLADE, "blade", 0.0, 0.013)


static func weapon_dao_hongyi(root: Node3D) -> void:
	_hongyi_dao(root, 0.76)


static func weapon_dao_hongyi_cav(root: Node3D) -> void:
	_hongyi_dao(root, 0.92)


## 馬槊：同重騎兵的長度，黑鐵箍、暗紅纓、皮色長桿
static func lance_hongyi(root: Node3D) -> void:
	lance_shuo(root)
	for m in _j(root, "WeaponMount").get_children():
		var n := String(m.name)
		if n.begins_with("Lance__"):
			_paint(m, LEATHER_D if n.contains("Haft") else HY_RED if n.contains("Tassel") else BLADE if n.contains("Blade") else HY_IRON_L)


## 硬弓：沿用通用的弓，換深色漆木
static func bow_hongyi(root: Node3D) -> void:
	for m in _j(root, "BowMount").find_children("Bow_Limb*", "MeshInstance3D", true, false):
		_paint(m, Color(0.24, 0.12, 0.08))


static func _paint(m: Node, c: Color) -> void:
	(m as MeshInstance3D).mesh.surface_set_material(0, ProceduralRigs._mat(c))


# ---------------------------------------------------------------------------
# 第 4 階步兵與弩兵（2026-12-27）：製作時自訂的設計，沿用本國已有的甲冑形制（步人甲、山文甲、明光圓護），沒有參考圖
# ---------------------------------------------------------------------------
## 獸首護肩：青銅圓殼、往外翹的兩隻短角，下面接甲片披膊
static func _beast_shoulders(root: Node3D, c1: Color, c2: Color, low := -0.24, horns := true) -> void:
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		var out := 1.0 if s == "L" else -1.0
		_ball(sh, "MetalCap", Vector3(0.28, 0.21, 0.29), Vector3(0, 0.05, 0), B_BRONZE)
		if horns:
			for z in [0.06, -0.06]:
				_box(sh, "MetalHorn", Vector3(0.028, 0.10, 0.034), Vector3(0.10 * out, 0.15, z), B_BRONZE.lightened(0.12), Vector3(0, 0, -34 * out))
		_lames(sh, "MetalSleeve", [0.02, 0.125, 0.135], [low, 0.145, 0.155], 4, c1, c2)
		_loft(sh, "SleeveHem", [[low + 0.01, 0.150, 0.160], [low - 0.04, 0.154, 0.164]], B_BRONZE)


## 兩面磨亮的胸前圓護（比重騎兵的小一圈）
static func _mirrors(spine: Node3D, y: float, z: float, r := 0.082) -> void:
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalMirrorRim", r + 0.020, r + 0.026, 0.03, Vector3(0.100 * s, y, z), B_BRONZE, Vector3(84, 0, 0))
		_cyl(spine, "MetalMirror", r - 0.010, r - 0.004, 0.03, Vector3(0.100 * s, y + 0.004, z + 0.017), STEEL, Vector3(84, 0, 0))


## 短披風：到腰下，青銅色滾邊（把識別布帶改掛在披風外面）
static func _short_cape(root: Node3D, c: Color, low := -0.12) -> void:
	var spine := _j(root, "Spine")
	var back := Vector2(1.9, TAU - 1.9)
	_loft(spine, "Cape", [[0.47, 0.23, 0.16], [0.24, 0.275, 0.24, -0.02], [low, 0.315, 0.29, -0.06]], c, back, 16)
	_loft(spine, "CapeEdge", [[low + 0.03, 0.316, 0.292, -0.06], [low - 0.04, 0.322, 0.298, -0.065]], B_BRONZE, back, 16)
	_box(spine, "TeamSash", Vector3(0.14, 0.30, 0.03), Vector3(0, 0.12, -0.29), TEAM, Vector3(9, 0, 0))


## 重步人甲：甲片鑲青銅邊，胸口一面大圓護，甲裙到小腿、中間再垂一片護襠甲（精銳重裝長槍兵）
static func armor_elite_buren(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_BLACK, "fore": B_BRONZE, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": B_RED_D, "shin": B_IRON_L, "shin_n": "MetalGreave", "boot": B_BLACK, "w": 1.10})
	_lames(spine, "MetalScale", [0.47, 0.19, 0.15], [0.02, 0.225, 0.188], 6, BUREN, B_IRON)
	_loft(spine, "MetalGorget", [[0.52, 0.12, 0.115], [0.45, 0.195, 0.155]], B_BRONZE)
	_cyl(spine, "MetalMirrorRim", 0.115, 0.122, 0.03, Vector3(0, 0.27, 0.186), B_BRONZE, Vector3(85, 0, 0))
	_cyl(spine, "MetalMirror", 0.084, 0.090, 0.03, Vector3(0, 0.273, 0.204), STEEL, Vector3(85, 0, 0))
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.045, 0.24, 0.03), Vector3(0.10 * s, 0.38, 0.150), B_RED, Vector3(-24, 0, 24 * s))
	_loft(hips, "Belt", [[0.14, 0.236, 0.20], [0.03, 0.243, 0.207]], B_RED)
	_cyl(hips, "MetalBuckle", 0.075, 0.08, 0.035, Vector3(0, 0.085, 0.218), B_BRONZE, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.19, 0.165], [-0.60, 0.285, 0.25]], B_RED)
	for arc in [Vector2(0.24, PI - 0.14), Vector2(PI + 0.14, TAU - 0.24)]:
		_lames(hips, "MetalTasset", [0.03, 0.225, 0.195], [-0.54, 0.315, 0.28], 7, BUREN, B_IRON, arc)
		_loft(hips, "TassetHem", [[-0.53, 0.330, 0.295], [-0.60, 0.337, 0.302]], B_BRONZE, arc)
	_box(hips, "MetalApron", Vector3(0.13, 0.30, 0.025), Vector3(0, -0.13, 0.245), B_IRON_L, Vector3(-11, 0, 0))
	_box(hips, "ApronHem", Vector3(0.14, 0.05, 0.03), Vector3(0, -0.29, 0.277), B_BRONZE, Vector3(-11, 0, 0))
	_beast_shoulders(root, BUREN, B_IRON, -0.27)
	_sash(root, 0.25)


## 垂面重盔：高圓頂、青銅稜，甲片護頸一直圍到下巴，只露眼睛（精銳重裝長槍兵）
static func helm_elite_veil(root: Node3D) -> void:
	var head := _face(root)
	_lames(head, "MetalNape", [0.21, 0.163, 0.168], [-0.13, 0.250, 0.240], 4, BUREN, B_IRON, Vector2(0.55, TAU - 0.55))
	_lames(head, "MetalVeil", [0.095, 0.150, 0.158], [-0.07, 0.172, 0.182], 3, B_IRON, BUREN, Vector2(-0.75, 0.75))
	_loft(head, "MetalDome", [[0.43, 0.02, 0.02], [0.395, 0.09, 0.095], [0.29, 0.155, 0.161], [0.205, 0.166, 0.172]], BUREN)
	for a in 6:
		_box(head, "MetalRib", Vector3(0.022, 0.20, 0.022), Vector3(sin(TAU * a / 6 + 0.52) * 0.136, 0.325, cos(TAU * a / 6 + 0.52) * 0.141), B_BRONZE, Vector3(-28, 30 + 60 * a, 0))
	_loft(head, "MetalBrow", [[0.260, 0.169, 0.175], [0.195, 0.179, 0.187]], B_BRONZE)
	_box(head, "MetalFront", Vector3(0.10, 0.12, 0.03), Vector3(0, 0.285, 0.166), B_BRONZE)
	_cyl(head, "MetalSpike", 0.016, 0.040, 0.16, Vector3(0, 0.48, 0), B_BRONZE)
	for k in 4:
		_ball(head, "TeamTassel", Vector3(0.145 - 0.012 * k, 0.13, 0.145 - 0.012 * k), Vector3(0, 0.57 - 0.045 * k, -0.02 - 0.058 * k), TEAM)


## 青銅大方盾：黑漆面、寬青銅邊、上緣三尖、中央圓護與四角銅釘（精銳重裝長槍兵）
static func shield_elite_tower(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.26, 0.42], [-0.14, 0.45], [0.0, 0.55], [0.14, 0.45], [0.26, 0.42], [0.26, -0.58], [0.0, -0.64], [-0.26, -0.58]]
	_slab(mt, "Back", _scaled(o, 0.94), B_BLACK, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, B_BRONZE, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(o, 0.84), B_BLACK, "shield", 0.045, 0.05)
	_box(mt, "Rib", Vector3(0.02, 0.40, 0.035), Vector3(0.088, 0, 0.13), B_RED)
	_box(mt, "Rib", Vector3(0.02, 0.40, 0.035), Vector3(0.088, 0, -0.33), B_RED)
	_slab(mt, "MetalRing", _oval(0.165, 0.165, -0.10), B_BRONZE, "shield", 0.095, 0.015)
	_slab(mt, "RingIn", _oval(0.120, 0.120, -0.10), B_RED_D, "shield", 0.112, 0.005)
	_slab(mt, "MetalBoss", _oval(0.070, 0.070, -0.10), B_BRONZE.lightened(0.15), "shield", 0.118, 0.045)
	for q in [[-0.17, 0.06], [0.17, 0.06], [-0.17, -0.45], [0.17, -0.45]]:
		_slab(mt, "MetalStud", _oval(0.030, 0.030).map(func(v): return [v[0] + q[0], v[1] + q[1]]), B_BRONZE, "shield", 0.095, 0.02)
	_box(mt, "TeamBand", Vector3(0.025, 0.40, 0.11), Vector3(0.085, 0, 0.27), TEAM)


## 翼槍：槍頭下多兩片短翼、桿上纏青銅箍（精銳重裝長槍兵；長度跟長槍一樣）
static func weapon_spear_wing(root: Node3D) -> void:
	_spear(root, B_RED_D, B_BRONZE, true, 0.070)
	var w := _j(root, "WeaponMount")
	_cyl(w, "MetalButt", 0.036, 0.02, 0.14, Vector3(0, -0.51, 0), B_BRONZE)
	for y in [0.35, 0.95, 1.30]:
		_cyl(w, "MetalBand", 0.031, 0.031, 0.05, Vector3(0, y, 0), B_BRONZE)
	for s in [1.0, -1.0]:
		_box(w, "MetalWing", Vector3(0.11, 0.032, 0.022), Vector3(0.065 * s, 1.585, 0), BLADE, Vector3(0, 0, 28 * s))


## 明光山文甲：山文甲加兩面明光圓護與小腹獸面，青銅甲緣、短披風（精銳大盾刀兵）
static func armor_elite_shanwen(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_RED_D, "fore": B_BRONZE, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": B_RED_D, "shin": B_IRON_L, "shin_n": "MetalGreave", "boot": B_BLACK, "w": 1.08})
	_lames(spine, "MetalScale", [0.47, 0.18, 0.14], [0.02, 0.215, 0.176], 6, B_IRON_L, B_BRONZE.darkened(0.35))
	_mirrors(spine, 0.31, 0.180)
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.05, 0.20, 0.03), Vector3(0.095 * s, 0.45, 0.132), B_RED, Vector3(-34, 0, 0))
	_box(spine, "StrapV", Vector3(0.05, 0.36, 0.03), Vector3(0, 0.24, 0.190), B_RED, Vector3(-4, 0, 0))
	_loft(hips, "Belt", [[0.14, 0.226, 0.188], [0.03, 0.234, 0.195]], B_RED)
	_cyl(hips, "MetalBuckle", 0.075, 0.08, 0.035, Vector3(0, 0.085, 0.206), B_BRONZE, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.185, 0.16], [-0.56, 0.285, 0.25]], B_RED)
	_loft(hips, "RobeHem", [[-0.51, 0.285, 0.25], [-0.59, 0.295, 0.26]], B_BRONZE)
	for arc in [Vector2(0.28, PI - 0.25), Vector2(PI + 0.25, TAU - 0.28)]:
		_lames(hips, "MetalTasset", [0.03, 0.215, 0.185], [-0.42, 0.300, 0.265], 6, B_IRON_L, B_BRONZE.darkened(0.35), arc)
		_loft(hips, "TassetHem", [[-0.41, 0.312, 0.277], [-0.47, 0.318, 0.283]], B_RED_D, arc)
	_beast_shoulders(root, B_IRON_L, B_BRONZE.darkened(0.35))
	_short_cape(root, B_RED)
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.12, 0.12], [0.02, 0.18, 0.16], [-0.06, 0.20, 0.17]], B_BLACK)


## 雙層眉盔：外翻大護頸、前額一片高立的青銅牌、前後長盔纓（精銳大盾刀兵）
static func helm_elite_crest(root: Node3D) -> void:
	var head := _face(root)
	_box(head, "Beard", Vector3(0.13, 0.08, 0.04), Vector3(0, 0.015, 0.115), DARK)
	_lames(head, "MetalNape", [0.19, 0.160, 0.165], [-0.11, 0.255, 0.24], 4, B_IRON_L, B_RED_D, Vector2(0.80, TAU - 0.80))
	_loft(head, "MetalDome", [[0.42, 0.02, 0.02], [0.385, 0.085, 0.09], [0.28, 0.150, 0.156], [0.17, 0.164, 0.170]], B_IRON_L)
	_loft(head, "MetalBrow", [[0.235, 0.168, 0.174], [0.17, 0.180, 0.188]], B_BRONZE)
	_loft(head, "MetalBrow", [[0.315, 0.142, 0.148], [0.285, 0.155, 0.161]], B_BRONZE)
	_box(head, "MetalFront", Vector3(0.085, 0.20, 0.03), Vector3(0, 0.315, 0.160), B_BRONZE.lightened(0.10), Vector3(-12, 0, 0))
	_box(head, "FrontGem", Vector3(0.036, 0.07, 0.02), Vector3(0, 0.30, 0.182), B_RED, Vector3(-12, 0, 0))
	_cyl(head, "MetalSpike", 0.016, 0.036, 0.16, Vector3(0, 0.47, 0), B_BRONZE)
	for k in 5:
		_ball(head, "TeamTassel", Vector3(0.15 - 0.012 * k, 0.14, 0.15 - 0.012 * k), Vector3(0, 0.57 - 0.028 * k * k, -0.02 - 0.060 * k), TEAM)


## 八角長盾：朱紅底、寬青銅邊與橫箍、中央大圓護（精銳大盾刀兵）
static func shield_elite_long(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.27, 0.30], [-0.14, 0.50], [0.14, 0.50], [0.27, 0.30], [0.27, -0.42], [0.14, -0.62], [-0.14, -0.62], [-0.27, -0.42]]
	_slab(mt, "Back", _scaled(o, 0.94), B_BLACK, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, B_BRONZE, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(o, 0.84), B_RED, "shield", 0.045, 0.05)
	for z in [0.11, -0.33]:
		_box(mt, "MetalBar", Vector3(0.022, 0.42, 0.045), Vector3(0.090, 0, z), B_BRONZE)
	_slab(mt, "MetalRing", _oval(0.155, 0.155, -0.11), B_BRONZE, "shield", 0.100, 0.012)
	_slab(mt, "RingIn", _oval(0.115, 0.115, -0.11), B_BLACK, "shield", 0.114, 0.005)
	_slab(mt, "MetalBoss", _oval(0.070, 0.070, -0.11), STEEL, "shield", 0.120, 0.045)
	_box(mt, "TeamBand", Vector3(0.025, 0.40, 0.12), Vector3(0.085, 0, 0.26), TEAM)


## 青銅脊手刀：刀背加青銅脊、大環首繫紅穗（精銳大盾刀兵；長度跟手刀一樣）
static func weapon_shoudao_bronze(root: Node3D) -> void:
	weapon_shoudao(root)
	var w := _j(root, "WeaponMount")
	_box(w, "MetalSpine", Vector3(0.022, 0.46, 0.030), Vector3(-0.030, 0.36, 0), B_BRONZE)
	_box(w, "MetalGuard", Vector3(0.17, 0.035, 0.09), Vector3(0.01, 0.085, 0), B_BRONZE)
	for k in 2:
		_ball(w, "Tassel", Vector3(0.06, 0.09, 0.06), Vector3(0, -0.21 - 0.07 * k, 0), B_RED)


## 重陌刀甲：半身步人甲補成全袖，胸前兩面圓護、左肩獸首，前後戰袍開衩方便邁步（精銳陌刀兵）
static func armor_elite_modao(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_BLACK, "fore": B_IRON_L, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": B_BLACK, "shin": B_BRONZE, "shin_n": "MetalGreave", "boot": B_BLACK, "w": 1.09})
	_lames(spine, "MetalScale", [0.47, 0.18, 0.145], [0.02, 0.216, 0.180], 6, B_BLACK, B_IRON)
	_mirrors(spine, 0.30, 0.184, 0.076)
	_box(spine, "Strap", Vector3(0.06, 0.52, 0.02), Vector3(0.0, 0.25, 0.190), B_RED, Vector3(-3, 0, 32))
	_loft(hips, "Belt", [[0.16, 0.230, 0.192], [0.02, 0.238, 0.20]], B_RED)
	_cyl(hips, "MetalBuckle", 0.070, 0.076, 0.035, Vector3(0, 0.09, 0.212), B_BRONZE, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.185, 0.16], [-0.54, 0.285, 0.25]], B_RED)
	_loft(hips, "RobeHem", [[-0.49, 0.284, 0.249], [-0.57, 0.294, 0.259]], B_BRONZE)
	for arc in [Vector2(0.32, PI - 0.28), Vector2(PI + 0.28, TAU - 0.32)]:
		_lames(hips, "MetalTasset", [0.03, 0.220, 0.188], [-0.36, 0.285, 0.252], 5, B_BLACK, B_IRON, arc)
		_loft(hips, "TassetHem", [[-0.35, 0.298, 0.265], [-0.40, 0.304, 0.271]], B_BRONZE, arc)
	_beast_shoulders(root, B_BLACK, B_IRON, -0.20)
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.12, 0.12], [0.02, 0.18, 0.16], [-0.06, 0.20, 0.17]], B_RED)
	_sash(root, 0.24)


## 鐵面高纓盔：半截鐵護面遮住口鼻、兩道盔纓往後垂（精銳陌刀兵）
static func helm_elite_mask(root: Node3D) -> void:
	var head := _face(root)
	_lames(head, "MetalNape", [0.19, 0.160, 0.165], [-0.09, 0.225, 0.215], 4, B_BLACK, B_IRON, Vector2(0.70, TAU - 0.70))
	_loft(head, "MetalMask", [[0.105, 0.132, 0.142], [0.02, 0.118, 0.140], [-0.04, 0.070, 0.105]], B_IRON_L, Vector2(-1.0, 1.0))
	_loft(head, "MetalDome", [[0.42, 0.03, 0.03], [0.385, 0.092, 0.097], [0.28, 0.151, 0.156], [0.18, 0.164, 0.169]], B_BLACK)
	_loft(head, "MetalBrow", [[0.240, 0.167, 0.173], [0.18, 0.178, 0.186]], B_BRONZE)
	_box(head, "MetalRidge", Vector3(0.03, 0.035, 0.28), Vector3(0, 0.39, 0), B_BRONZE)
	_box(head, "MetalFront", Vector3(0.075, 0.15, 0.03), Vector3(0, 0.285, 0.160), B_BRONZE)
	_cyl(head, "MetalSpike", 0.018, 0.040, 0.18, Vector3(0, 0.47, 0), B_BRONZE)
	for k in 6:
		_ball(head, "TeamTassel", Vector3(0.135, 0.14, 0.135), Vector3(0, 0.60 + 0.05 * k - 0.030 * k * k, -0.01 - 0.055 * k), TEAM)


## 重弩手甲：鐵札甲加圓護與青銅肩、過膝黑戰袍、腰後上弦鉤（精銳重弩兵）
static func armor_elite_xbow(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": B_BLACK, "fore": B_IRON_L, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": B_BLACK, "shin": B_IRON_L, "shin_n": "MetalGreave", "boot": B_BLACK, "w": 1.06})
	_lames(spine, "MetalScale", [0.47, 0.18, 0.142], [0.02, 0.212, 0.176], 6, BUREN, B_RED_D)
	_mirrors(spine, 0.31, 0.178, 0.072)
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.05, 0.20, 0.03), Vector3(0.095 * s, 0.445, 0.130), B_BRONZE, Vector3(-34, 0, 0))
	_loft(hips, "Belt", [[0.16, 0.224, 0.188], [0.02, 0.232, 0.196]], B_RED)
	_cyl(hips, "MetalBuckle", 0.062, 0.068, 0.035, Vector3(0, 0.09, 0.206), B_BRONZE, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.185, 0.16], [-0.54, 0.283, 0.248]], B_BLACK)
	_loft(hips, "RobeHem", [[-0.49, 0.283, 0.248], [-0.57, 0.293, 0.258]], B_RED)
	for arc in [Vector2(0.34, PI - 0.30), Vector2(PI + 0.30, TAU - 0.34)]:
		_lames(hips, "MetalTasset", [0.02, 0.218, 0.185], [-0.34, 0.278, 0.246], 5, BUREN, B_RED_D, arc)
		_loft(hips, "TassetHem", [[-0.33, 0.291, 0.259], [-0.38, 0.297, 0.265]], B_BRONZE, arc)
	# 披膊短一點、沒有角，才不會卡到弩托
	_beast_shoulders(root, BUREN, B_RED_D, -0.18, false)
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.12, 0.12], [0.02, 0.18, 0.16], [-0.06, 0.20, 0.17]], B_RED)
	for s in [1.0, -1.0]:
		_box(hips, "MetalHook", Vector3(0.028, 0.15, 0.03), Vector3(0.05 * s, 0.0, 0.225), B_IRON_L, Vector3(-8, 0, 0))
	_sash(root, 0.24)


## 寬簷鐵盔：青銅簷邊與稜、甲片長護頸、短盔纓（精銳重弩兵）
static func helm_elite_brim(root: Node3D) -> void:
	var head := _face(root)
	_box(head, "Beard", Vector3(0.10, 0.06, 0.04), Vector3(0, 0.02, 0.115), DARK)
	_lames(head, "MetalNape", [0.20, 0.158, 0.163], [-0.10, 0.225, 0.215], 4, BUREN, B_IRON, Vector2(0.85, TAU - 0.85))
	_loft(head, "MetalDome", [[0.41, 0.02, 0.02], [0.38, 0.085, 0.09], [0.29, 0.144, 0.149], [0.235, 0.156, 0.161]], BUREN)
	_loft(head, "MetalBrim", [[0.250, 0.152, 0.157], [0.215, 0.215, 0.222]], B_IRON)
	_loft(head, "MetalBrimEdge", [[0.222, 0.212, 0.219], [0.200, 0.232, 0.239]], B_BRONZE)
	for a in 4:
		_box(head, "MetalRib", Vector3(0.022, 0.18, 0.022), Vector3(sin(TAU * a / 4 + 0.785) * 0.126, 0.325, cos(TAU * a / 4 + 0.785) * 0.131), B_BRONZE, Vector3(-28, 45 + 90 * a, 0))
	_cyl(head, "MetalSpike", 0.014, 0.034, 0.12, Vector3(0, 0.45, 0), B_BRONZE)
	for k in 3:
		_ball(head, "TeamTassel", Vector3(0.135 - 0.012 * k, 0.12, 0.135 - 0.012 * k), Vector3(0, 0.52 - 0.05 * k, -0.02 - 0.055 * k), TEAM)


## 青銅邊黑漆小圓盾（精銳重弩兵）
static func shield_elite_lacquer(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.25, 0.25), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.28, 0.28), B_BRONZE, "shield", 0.03, 0.04)
	_slab(mt, "Face", _oval(0.225, 0.225), B_BLACK, "shield", 0.045, 0.035)
	_slab(mt, "MetalRing", _oval(0.135, 0.135), B_BRONZE, "shield", 0.075, 0.01)
	_slab(mt, "RingIn", _oval(0.100, 0.100), B_RED, "shield", 0.086, 0.005)
	_slab(mt, "MetalBoss", _oval(0.062, 0.062), STEEL, "shield", 0.092, 0.04)
	_box(mt, "TeamBand", Vector3(0.025, 0.28, 0.08), Vector3(0.080, 0, 0.150), TEAM)


## 青銅口的黑漆弩箭袋（精銳重弩兵）
static func quiver_elite(root: Node3D) -> void:
	_quiver(root, B_BLACK, 0.32, B_BRONZE)


# ---------------------------------------------------------------------------
# 承胤步兵線的兵器（Leo 2027-01-03：第 3 階換新模型、承胤長槍偏中式；精製版同一個模型，青銅換成金、多一節金箍）
# ---------------------------------------------------------------------------
const GILT := Color(0.80, 0.56, 0.16)


## 承胤長槍：黑漆長桿纏紅繩、柳葉形長槍頭起脊、青銅吞口、一大把垂下來的紅纓
static func weapon_spear_b(root: Node3D, trim := B_BRONZE, fine := false) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Haft", 0.023, 0.026, 2.05, Vector3(0, 0.525, 0), B_BLACK)
	_cyl(w, "MetalButt", 0.040, 0.016, 0.15, Vector3(0, -0.53, 0), trim)
	for y in [-0.22, 0.30, 0.82]:
		_cyl(w, "Wrap", 0.031, 0.031, 0.16, Vector3(0, y, 0), B_RED)
	# 紅纓：上窄下寬的一束，往下散開
	_loft(w, "Tassel", [[1.50, 0.040, 0.040], [1.42, 0.085, 0.085], [1.30, 0.105, 0.105], [1.12, 0.135, 0.135]], B_RED)
	_loft(w, "TasselLow", [[1.15, 0.085, 0.085], [1.03, 0.060, 0.060]], B_RED_D)
	_cyl(w, "MetalCollar", 0.036, 0.050, 0.10, Vector3(0, 1.53, 0), trim)
	_ball(w, "MetalThroat", Vector3(0.12, 0.09, 0.09), Vector3(0, 1.60, 0), trim)
	_slab(w, "MetalBlade", [[-0.026, 1.62], [0.026, 1.62], [0.082, 1.74], [0.064, 1.88], [0.0, 2.08], [-0.064, 1.88], [-0.082, 1.74]], BLADE, "blade", 0.0, 0.016)
	_slab(w, "MetalRidge", [[-0.011, 1.63], [0.011, 1.63], [0.0, 1.95]], STEEL_D, "blade", 0.0, 0.026)
	if fine:
		for y in [0.10, 0.62, 1.06]:
			_cyl(w, "MetalBand", 0.034, 0.034, 0.06, Vector3(0, y, 0), trim)


static func weapon_spear_b_fine(root: Node3D) -> void:
	weapon_spear_b(root, GILT, true)


## 承胤橫刀：比一般的刀長而寬的直刃，斜切刀尖、深色刀背，圓盤護手，大環首繫紅穗
static func weapon_dao_b(root: Node3D, trim := B_BRONZE, fine := false) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.022, 0.024, 0.20, Vector3(0, -0.02, 0), B_BLACK)
	_cyl(w, "Wrap", 0.027, 0.027, 0.05, Vector3(0, -0.02, 0), B_RED)
	_cyl(w, "MetalGuard", 0.085, 0.085, 0.035, Vector3(0.005, 0.09, 0), trim)
	_box(w, "MetalThroat", Vector3(0.095, 0.09, 0.040), Vector3(0.005, 0.145, 0), trim)
	_ball(w, "MetalRingPommel", Vector3(0.11, 0.11, 0.045), Vector3(0, -0.16, 0), trim)
	_slab(w, "MetalBlade", [[-0.050, 0.17], [0.064, 0.17], [0.064, 0.88], [-0.050, 1.06]], BLADE, "blade", 0.0, 0.012)
	_slab(w, "MetalSpine", [[-0.056, 0.17], [-0.022, 0.17], [-0.022, 0.96], [-0.056, 1.00]], trim if fine else STEEL_D, "blade", 0.0, 0.020)
	for k in 3:
		_ball(w, "Tassel", Vector3(0.065, 0.10, 0.065) * (1.0 - 0.12 * k), Vector3(0, -0.24 - 0.075 * k, 0), B_RED)


static func weapon_dao_b_fine(root: Node3D) -> void:
	weapon_dao_b(root, GILT, true)
