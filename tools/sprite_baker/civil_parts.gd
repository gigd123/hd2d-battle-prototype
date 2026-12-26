class_name CivilParts
extends NationRigs
## 平民，五國與蠻族四群（2026-12-24）：每國男、女各一套日常衣服，格式同 nation_parts_a.gd。外型名稱 p_<國>_man／p_<國>_woman。
## 只烘站與走（configs/civil.json）。主要那件衣服名字帶 Team，據點裡每個人染成不同布色（TownFolk.CLOTHS），一套圖就能站一條街。
## 女性用 NationRigs.body_female 的體型；gait_ 是平民的站姿與走路，要放在 SETS 的最後（裙襬的關節要先建好）。
## 設計依據：中世紀各地平民服裝的共通形制（長衫、圍裙、頭巾、交領襦裙、毛皮外套、吊帶裙），配色沿用各國兵種。

const SETS := {
	"p_a_man": ["dress_a_man", "head_a_man", "gait_man"],
	"p_a_woman": ["body_female", "dress_a_woman", "head_a_woman", "gait_woman"],
	"p_b_man": ["dress_b_man", "head_b_man", "gait_man"],
	"p_b_woman": ["body_female", "dress_b_woman", "head_b_woman", "gait_woman"],
	"p_c_man": ["dress_c_man", "head_c_man", "gait_man"],
	"p_c_woman": ["body_female", "dress_c_woman", "head_c_woman", "gait_woman"],
	"p_d_man": ["dress_d_man", "head_d_man", "gait_man"],
	"p_d_woman": ["body_female", "dress_d_woman", "head_d_woman", "gait_woman"],
	"p_e_man": ["dress_e_man", "head_e_man", "gait_man"],
	"p_e_woman": ["body_female", "dress_e_woman", "head_e_woman", "gait_woman"],
	# E 國人民不必像士兵一身灰黑（Leo 2026-12-24）：多幾套不同行業的衣服
	"p_e_man2": ["dress_e_merchant", "head_e_merchant", "gait_man"],
	"p_e_man3": ["dress_e_miner", "head_e_miner", "gait_man"],
	"p_e_woman2": ["body_female", "dress_e_bodice", "head_e_bodice", "gait_woman"],
	"p_e_woman3": ["body_female", "dress_e_shawl", "head_e_shawl", "gait_woman"],
	# 蠻族四群
	"p_n_man": ["dress_n_man", "head_n_man", "gait_man"],
	"p_n_woman": ["body_female", "dress_n_woman", "head_n_woman", "gait_woman"],
	"p_o_man": ["dress_o_man", "head_o_man", "gait_man"],
	"p_o_woman": ["body_female", "dress_o_woman", "head_o_woman", "gait_woman"],
	"p_f_man": ["dress_f_man", "head_f_man", "gait_man"],
	"p_f_woman": ["body_female", "dress_f_woman", "head_f_woman", "gait_woman"],
	"p_m_man": ["dress_m_man", "head_m_man", "gait_man"],
	"p_m_woman": ["body_female", "dress_m_woman", "head_m_woman", "gait_woman"],
}

const LINEN := Color(0.55, 0.50, 0.41)      # 陽光會提亮，太淺會發白
const LINEN_D := Color(0.46, 0.41, 0.33)
const FACE := Color(0.70, 0.50, 0.37)       # 平民沒戴盔，臉和手整片受光，一般膚色會發白
const HOSE := Color(0.27, 0.23, 0.19)
const HAIR_K := Color(0.085, 0.07, 0.065)
const HAIR_B := Color(0.26, 0.16, 0.09)
const HAIR_Y := Color(0.52, 0.37, 0.18)
const FELT := Color(0.32, 0.31, 0.24)
const E_APRON := Color(0.13, 0.125, 0.125)
const E_LINEN := Color(0.27, 0.29, 0.325)


# ---------------------------------------------------------------------------
# 共用
# ---------------------------------------------------------------------------
## 男人的頭：臉、眼、後腦的頭髮；beard 1 = 短鬍、2 = 長鬍
static func _face_m(root: Node3D, hair: Color, beard := 0) -> Node3D:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), FACE)
	_eyes(head)
	_loft(head, "Hair", [[0.31, 0.001, 0.001, -0.01], [0.285, 0.095, 0.10, -0.01], [0.215, 0.135, 0.138, -0.01]], hair)
	_loft(head, "Hair", [[0.22, 0.135, 0.138, -0.01], [0.05, 0.135, 0.135, -0.03]], hair, Vector2(1.15, TAU - 1.15))
	if beard > 0:
		_ball(head, "Beard", Vector3(0.19, 0.13, 0.11), Vector3(0, 0.01, 0.09), hair)
	if beard > 1:
		_ball(head, "Beard", Vector3(0.16, 0.20, 0.11), Vector3(0, -0.07, 0.11), hair)
	return head


## 女人的頭：臉小一點、下巴較尖、有眉；髮際中分。頭髮後面的樣式由各國自己加
static func _face_f(root: Node3D, hair: Color, skin := FACE) -> Node3D:
	var head := _j(root, "Head")
	_cyl(_j(root, "Neck"), "FaceNeck", 0.055, 0.065, 0.12, Vector3(0, 0.05, 0), skin)
	_ball(head, "Face", Vector3(0.225, 0.26, 0.235), Vector3(0, 0.145, 0.01), skin)
	_ball(head, "FaceChin", Vector3(0.12, 0.12, 0.12), Vector3(0, 0.055, 0.055), skin)
	for s in [1.0, -1.0]:
		_box(head, "Eye", Vector3(0.036, 0.042, 0.03), Vector3(0.052 * s, 0.135, 0.115), DARK)
		_box(head, "Hair", Vector3(0.10, 0.045, 0.03), Vector3(0.050 * s, 0.232, 0.098), hair, Vector3(-28, 0, -24 * s))
	_loft(head, "Hair", [[0.312, 0.001, 0.001, -0.01], [0.285, 0.095, 0.098, -0.01], [0.225, 0.130, 0.128, -0.012]], hair)
	_loft(head, "Hair", [[0.23, 0.130, 0.130, -0.012], [0.12, 0.132, 0.134, -0.022], [0.03, 0.105, 0.115, -0.035]], hair, Vector2(1.05, TAU - 1.05))
	return head


## 長裙：腰到大腿一段掛在髖部，大腿以下一段有自己的關節 SkirtLow，走路時擺動。hem = 裙襬多低（-0.72 = 腳踝）
static func _skirt(root: Node3D, n: String, c: Color, hem: float, wide := 1.0, trim_n := "", trim := Color.BLACK) -> Node3D:
	var hips := _j(root, "Hips")
	_loft(hips, n, [[0.12, 0.165, 0.145], [0.0, 0.188 * wide, 0.170 * wide], [-0.20, 0.210 * wide, 0.198 * wide], [-0.36, 0.226 * wide, 0.216 * wide]], c, Vector2(-PI, PI), 20)
	var low := ProceduralRigs._joint(hips, "SkirtLow", Vector3(0, -0.30, 0))
	_loft(low, n, [[0.0, 0.222 * wide, 0.212 * wide], [hem + 0.30, 0.272 * wide, 0.262 * wide]], c, Vector2(-PI, PI), 20)
	if trim_n != "":
		_loft(low, trim_n, [[hem + 0.37, 0.270 * wide, 0.260 * wide], [hem + 0.295, 0.284 * wide, 0.274 * wide]], trim, Vector2(-PI, PI), 20)
	return low


## 圍裙：蓋住裙子正面，跟著 SkirtLow 一起擺
static func _apron(root: Node3D, n: String, c: Color, hem: float, half: float, wide := 1.0) -> void:
	var arc := Vector2(-half, half)
	_loft(_j(root, "Hips"), n, [[0.10, 0.176, 0.158], [0.0, 0.197 * wide, 0.182 * wide], [-0.20, 0.219 * wide, 0.210 * wide], [-0.33, 0.232 * wide, 0.224 * wide]], c, arc, 8)
	_loft(_j(root, "SkirtLow"), n, [[0.0, 0.232 * wide, 0.224 * wide], [hem + 0.30, 0.270 * wide, 0.264 * wide]], c, arc, 8)


## 上身的衣服（貼身到腰）
static func _bodice(root: Node3D, n: String, c: Color, top := 0.46) -> void:
	_loft(_j(root, "Spine"), n, [[top, 0.125, 0.105], [0.41, 0.195, 0.140], [0.25, 0.198, 0.166], [0.10, 0.172, 0.146], [-0.02, 0.168, 0.146]], c)


## 四肢只有布：arm_n、fore_n 帶 Team 就跟著染色；手露出皮膚
static func _cloth_limbs(root: Node3D, arm_n: String, arm: Color, fore_n: String, fore: Color, leg: Color, boot: Color, shin_n := "Shin", shin := Color(0, 0, 0, 0), glove := FACE) -> void:
	_limbs(root, {"arm": LINEN_D, "arm_n": "OldArm", "fore": fore, "fore_n": fore_n, "glove": glove, "thigh": leg, "shin": shin if shin.a > 0.0 else leg, "shin_n": shin_n, "boot": boot, "w": 0.92})
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		var old := _j(root, "Shoulder" + s).find_children("OldArm*", "MeshInstance3D", false, false)[0]
		old.get_parent().remove_child(old)          # 換成下面有肩頭的袖子
		old.free()
		# 肩頭往內斜接到領口，手肘補一球，彎手時不會露出底下的顏色
		_ball(_j(root, "Shoulder" + s), arm_n, Vector3(0.20, 0.155, 0.18), Vector3(-0.034 * side, -0.022, 0), arm, Vector3(0, 0, -30 * side))
		_loft(_j(root, "Shoulder" + s), arm_n, [[-0.02, 0.086, 0.088], [-0.29, 0.074, 0.074]], arm)
		_ball(_j(root, "Elbow" + s), arm_n, Vector3(0.155, 0.15, 0.155), Vector3.ZERO, arm)


## 敞開的寬袖口（B 國）
static func _wide_cuff(root: Node3D, n: String, c: Color, r: float) -> void:
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), n, [[0.03, 0.078, 0.078], [-0.21, r, r]], c)


## 腰帶上的小布包
static func _pouch(root: Node3D, c: Color, x := -0.17) -> void:
	_ball(_j(root, "Hips"), "Pad", Vector3(0.12, 0.14, 0.09), Vector3(x, -0.02, 0.10), c)


## 包到肩膀的頭巾：頭頂到後頸，臉露在前面
static func _headscarf(head: Node3D, n: String, c: Color, low: float, open := 0.95) -> void:
	_loft(head, n, [[0.335, 0.001, 0.001, -0.015], [0.305, 0.105, 0.108, -0.012], [0.235, 0.146, 0.146, -0.008]], c)
	_loft(head, n, [[0.24, 0.146, 0.146, -0.008], [0.10, 0.152, 0.150, -0.015], [low, 0.175, 0.150, -0.03]], c, Vector2(open, TAU - open))


# ---------------------------------------------------------------------------
# 站姿與走路
# ---------------------------------------------------------------------------
static func gait_man(root: Node3D) -> void:
	_add_gait(root, _man_idle, _man_walk)


static func gait_woman(root: Node3D) -> void:
	_add_gait(root, _woman_idle, _woman_walk)


static func _add_gait(root: Node3D, idle: Callable, walk: Callable) -> void:
	var lib := (root.get_node("AnimationPlayer") as AnimationPlayer).get_animation_library("")
	lib.add_animation("civil_idle", ProceduralRigs._make_anim(root, idle, 3.2, true))
	lib.add_animation("civil_walk", ProceduralRigs._make_anim(root, walk, 1.0, true))


## 兩手自然垂下，重心在一腳，偶爾轉頭
static func _man_idle(t: float) -> Dictionary:
	var b := sin(t * TAU)
	var p := ProceduralRigs._knight_legs_stand()
	p["Hips"] = [Vector3(0, 4, 0), Vector3(0, -0.012 * (0.5 + 0.5 * b), 0)]
	p["Spine"] = [Vector3(1.5 * b, -4, 0)]
	p["Head"] = [Vector3(0, 14.0 * b, 0)]
	p["ShoulderL"] = [Vector3(2, 0, 9)]
	p["ShoulderR"] = [Vector3(-3, 0, -9)]
	p["ElbowL"] = [Vector3(-14, 0, 0)]
	p["ElbowR"] = [Vector3(-20, 0, 0)]
	return p


static func _man_walk(t: float) -> Dictionary:
	var ph := t * TAU
	var p := ProceduralRigs._walk_legs(t)
	p["Spine"] = [Vector3(3, -5.0 * sin(ph), 0)]
	p["ShoulderL"] = [Vector3(24.0 * sin(ph), 0, 7)]
	p["ShoulderR"] = [Vector3(-24.0 * sin(ph), 0, -7)]
	p["ElbowL"] = [Vector3(-20 + 10.0 * sin(ph), 0, 0)]
	p["ElbowR"] = [Vector3(-20 - 10.0 * sin(ph), 0, 0)]
	return p


## 兩手交疊在身前
static func _woman_idle(t: float) -> Dictionary:
	var b := sin(t * TAU)
	var p := ProceduralRigs._knight_legs_stand()
	p["LegL"] = [Vector3(-2, 0, 0)]
	p["LegR"] = [Vector3(2, 0, 0)]
	p["Hips"] = [Vector3(0, 3, 0), Vector3(0, -0.010 * (0.5 + 0.5 * b), 0)]
	p["Spine"] = [Vector3(1.2 * b, -3, 0)]
	p["Head"] = [Vector3(3, 12.0 * b, 0)]
	p["ShoulderL"] = [Vector3(-14, 0, 6)]
	p["ShoulderR"] = [Vector3(-14, 0, -6)]
	p["ElbowL"] = [Vector3(-56, -48, 0)]
	p["ElbowR"] = [Vector3(-56, 48, 0)]
	p["SkirtLow"] = [Vector3(0.8 * b, 0, 0)]
	return p


## 步子小一點、手擺得少，裙襬跟著腿晃
static func _woman_walk(t: float) -> Dictionary:
	var ph := t * TAU
	var s := 19.0 * sin(ph)
	return {
		"Body": [Vector3.ZERO, Vector3.ZERO],
		"Hips": [Vector3(0, 5.0 * sin(ph), 1.5 * cos(ph)), Vector3(0, 0.022 * cos(2.0 * ph) - 0.012, 0)],
		"LegL": [Vector3(-s, 0, 1)], "LegR": [Vector3(s, 0, -1)],
		"KneeL": [Vector3(5 + 26.0 * maxf(0.0, cos(ph)), 0, 0)], "KneeR": [Vector3(5 + 26.0 * maxf(0.0, -cos(ph)), 0, 0)],
		"FootL": [Vector3(-3, 0, 0)], "FootR": [Vector3(-3, 0, 0)],
		"Spine": [Vector3(2, -4.0 * sin(ph), -1.5 * cos(ph))],
		"Head": [Vector3.ZERO],
		"ShoulderL": [Vector3(15.0 * sin(ph), 0, 7)], "ShoulderR": [Vector3(-15.0 * sin(ph), 0, -7)],
		"ElbowL": [Vector3(-24 + 6.0 * sin(ph), 0, 0)], "ElbowR": [Vector3(-24 - 6.0 * sin(ph), 0, 0)],
		"SkirtLow": [Vector3(3.5 + 2.5 * cos(2.0 * ph), 5.0 * sin(ph), 2.5 * cos(ph))],
	}


# ---------------------------------------------------------------------------
# A 瓦爾德馬克王國：染色羊毛長衫、亞麻、深藍點綴
# ---------------------------------------------------------------------------
## 及膝長衫、皮腰帶與布包、緊身褲
static func dress_a_man(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, HOSE, LEATHER_D)
	_bodice(root, "TeamCotte", TEAM)
	_loft(hips, "TeamCotte", [[0.10, 0.178, 0.155], [-0.15, 0.215, 0.19], [-0.38, 0.255, 0.225]], TEAM, Vector2(0.14, TAU - 0.14), 18)
	_loft(hips, "Skirt", [[0.05, 0.16, 0.14], [-0.35, 0.235, 0.205]], LINEN_D)
	_loft(hips, "Belt", [[0.11, 0.188, 0.165], [0.05, 0.194, 0.170]], LEATHER)
	_pouch(root, LEATHER)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "CuffLinen", [[-0.205, 0.066, 0.066], [-0.245, 0.064, 0.064]], LINEN)


## 深藍兜帽放下來圍在肩上，頭戴亞麻小帽
static func head_a_man(root: Node3D) -> void:
	var head := _face_m(root, HAIR_B, 1)
	_loft(head, "Coif", [[0.33, 0.001, 0.001, -0.01], [0.30, 0.10, 0.105, -0.01], [0.205, 0.148, 0.150, -0.008]], LINEN)
	_loft(head, "Coif", [[0.21, 0.148, 0.150, -0.008], [0.09, 0.146, 0.146, -0.02]], LINEN, Vector2(1.25, TAU - 1.25))
	_loft(_j(root, "Spine"), "Scarf", [[0.56, 0.115, 0.115], [0.50, 0.17, 0.145], [0.39, 0.235, 0.18]], A_BLUE)
	_ball(_j(root, "Spine"), "ScarfHood", Vector3(0.20, 0.17, 0.13), Vector3(0, 0.49, -0.15), A_BLUE)


## 合身長裙、亞麻圍裙、袖口捲起
static func dress_a_woman(root: Node3D) -> void:
	_cloth_limbs(root, "TeamSleeve", TEAM, "LinenSleeve", LINEN, HOSE, LEATHER_D)
	_bodice(root, "TeamKirtle", TEAM, 0.44)
	_skirt(root, "TeamKirtle", TEAM, -0.70, 1.0, "Hem", A_BLUE)
	_apron(root, "SkirtApron", LINEN, -0.60, 0.72)
	_loft(_j(root, "Hips"), "Belt", [[0.125, 0.180, 0.160], [0.075, 0.184, 0.164]], A_BLUE)
	# 方領口露出亞麻內衣，前襟一道繫繩
	_loft(_j(root, "Spine"), "LinenNeck", [[0.485, 0.10, 0.085], [0.43, 0.16, 0.132]], LINEN)
	_box(_j(root, "Spine"), "Lace", Vector3(0.025, 0.20, 0.02), Vector3(0, 0.24, 0.166), LINEN_D, Vector3(-4, 0, 0))


## 亞麻頭巾，垂到肩後
static func head_a_woman(root: Node3D) -> void:
	var head := _face_f(root, HAIR_B)
	_headscarf(head, "Veil", LINEN, -0.10)
	_loft(head, "ScarfBand", [[0.262, 0.143, 0.143, -0.008], [0.225, 0.151, 0.151, -0.008]], A_BLUE)


# ---------------------------------------------------------------------------
# B 承胤帝國：交領、麻布、朱紅點綴
# ---------------------------------------------------------------------------
## 交領：兩條斜的領緣，左邊壓在右邊上面
static func _cross_collar(root: Node3D, c: Color, inner: Color) -> void:
	var spine := _j(root, "Spine")
	_box(spine, "Collar", Vector3(0.045, 0.27, 0.022), Vector3(-0.052, 0.355, 0.148), inner, Vector3(-10, 0, 30))
	_box(spine, "Collar", Vector3(0.050, 0.36, 0.022), Vector3(0.025, 0.315, 0.160), c, Vector3(-8, 0, -30))
	_loft(spine, "Collar", [[0.50, 0.095, 0.090], [0.44, 0.125, 0.112]], c, Vector2(1.0, TAU - 1.0))


## 交領短衣、布腰帶、束腳褲、草鞋色布鞋
static func dress_b_man(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, NationPartsB.HEMP_D, LEATHER, "Wrap", NationPartsB.HEMP)
	_wide_cuff(root, "TeamSleeve", TEAM, 0.098)
	_bodice(root, "TeamRobe", TEAM)
	_cross_collar(root, NationPartsB.HEMP_D, NationPartsB.HEMP)
	_loft(hips, "TeamRobe", [[0.10, 0.178, 0.155], [-0.12, 0.215, 0.19], [-0.28, 0.245, 0.215]], TEAM, Vector2(0.10, TAU - 0.10), 18)
	_loft(hips, "RobeIn", [[0.0, 0.16, 0.14], [-0.24, 0.225, 0.195]], NationPartsB.HEMP_D)
	_loft(hips, "Scarf", [[0.125, 0.187, 0.163], [0.035, 0.193, 0.170]], B_RED_D)
	for x in [0.05, 0.10]:
		_box(hips, "ScarfEnd", Vector3(0.045, 0.19, 0.02), Vector3(x, -0.04, 0.195), B_RED_D, Vector3(-9, 14, 6))


## 束髮包布巾
static func head_b_man(root: Node3D) -> void:
	var head := _face_m(root, HAIR_K)
	_box(head, "Beard", Vector3(0.085, 0.02, 0.02), Vector3(0, 0.068, 0.126), HAIR_K)
	_ball(head, "Beard", Vector3(0.06, 0.08, 0.05), Vector3(0, 0.0, 0.105), HAIR_K)
	_loft(head, "Scarf", [[0.31, 0.06, 0.06, -0.01], [0.285, 0.110, 0.114, -0.01], [0.215, 0.146, 0.150, -0.01]], NationPartsB.HEMP_D)
	_ball(head, "Scarf", Vector3(0.115, 0.13, 0.115), Vector3(0, 0.365, -0.03), NationPartsB.HEMP_D)
	_box(head, "ScarfEnd", Vector3(0.05, 0.16, 0.02), Vector3(0.035, 0.17, -0.165), NationPartsB.HEMP_D, Vector3(10, 0, 8))


## 交領短襦、高腰長裙、腰間垂帶
static func dress_b_woman(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var ivory := Color(0.53, 0.46, 0.35)
	_cloth_limbs(root, "Upper", ivory, "Sleeve_cloth", ivory, NationPartsB.HEMP_D, B_RED_D)
	_wide_cuff(root, "TunicCuff", ivory, 0.125)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "TunicHem", [[-0.185, 0.121, 0.121], [-0.225, 0.129, 0.129]], B_RED_D)
	_bodice(root, "Tunic", ivory)
	_cross_collar(root, B_RED, LINEN)
	_skirt(root, "TeamRobe", TEAM, -0.72, 1.04, "RobeHem", B_RED_D)
	_loft(_j(root, "Spine"), "TeamRobe", [[0.17, 0.186, 0.166], [0.02, 0.176, 0.156]], TEAM)
	_loft(_j(root, "Spine"), "Scarf", [[0.185, 0.190, 0.170], [0.115, 0.186, 0.166]], B_RED)
	for x in [-0.02, 0.03]:
		_box(hips, "ScarfEnd", Vector3(0.036, 0.40, 0.018), Vector3(x, -0.02, 0.200), B_RED, Vector3(-7, 0, 2))


## 後腦盤髻、一支木簪
static func head_b_woman(root: Node3D) -> void:
	var head := _face_f(root, HAIR_K)
	_ball(head, "Hair", Vector3(0.15, 0.13, 0.14), Vector3(0, 0.34, -0.05), HAIR_K)
	_ball(head, "Hair", Vector3(0.17, 0.15, 0.11), Vector3(0, 0.12, -0.14), HAIR_K)
	_cyl(head, "Pin", 0.011, 0.011, 0.26, Vector3(0, 0.335, -0.05), B_BRONZE, Vector3(0, 0, 78))
	_ball(head, "Pin", Vector3(0.045, 0.045, 0.045), Vector3(0.13, 0.362, -0.05), B_RED)


# ---------------------------------------------------------------------------
# C 伊斯卡爾王國：灰白羊毛、毛皮邊，冰藍只點綴
# ---------------------------------------------------------------------------
## 毛邊厚外套、手套、毛靴
static func dress_c_man(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, NationPartsC.WOOL_D, LEATHER_D, "BootFur", NationPartsC.HARE, LEATHER)
	_bodice(root, "TeamCoat", TEAM)
	_loft(hips, "TeamCoat", [[0.10, 0.185, 0.162], [-0.36, 0.262, 0.232]], TEAM, Vector2(-PI, PI), 18)
	_loft(hips, "CoatFur", [[-0.33, 0.262, 0.232], [-0.38, 0.290, 0.260], [-0.45, 0.262, 0.232]], NationPartsC.HARE)
	_box(spine, "FurFront", Vector3(0.07, 0.42, 0.03), Vector3(0, 0.21, 0.166), NationPartsC.HARE, Vector3(-4, 0, 0))
	_loft(hips, "Belt", [[0.12, 0.196, 0.172], [0.05, 0.202, 0.178]], LEATHER)
	_pouch(root, LEATHER_D)
	NationPartsC._fur_ring(spine, 9, Vector2(0.17, 0.125), 0.485, 0.13, NationPartsC.HARE, NationPartsC.HARE_D)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.17, 0.074, 0.074], [-0.20, 0.094, 0.094], [-0.25, 0.074, 0.074]], NationPartsC.HARE)


## 護耳毛帽、短鬍
static func head_c_man(root: Node3D) -> void:
	var head := _face_m(root, HAIR_Y.darkened(0.25), 1)
	_loft(head, "Cap", [[0.40, 0.001, 0.001], [0.37, 0.085, 0.09], [0.25, 0.146, 0.150]], NationPartsC.WOOL_D)
	_loft(head, "CapFur", [[0.285, 0.146, 0.150], [0.25, 0.178, 0.182], [0.195, 0.156, 0.160]], NationPartsC.HARE)
	for s in [1.0, -1.0]:
		_ball(head, "Lappet", Vector3(0.07, 0.17, 0.13), Vector3(0.140 * s, 0.12, -0.005), NationPartsC.HARE_D)


## 厚羊毛長裙、毛邊短斗篷
static func dress_c_woman(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, NationPartsC.WOOL_D, LEATHER_D, "BootFur", NationPartsC.HARE, LEATHER)
	_bodice(root, "TeamCoat", TEAM)
	var low := _skirt(root, "TeamCoat", TEAM, -0.66, 1.05)
	_loft(low, "CoatFur", [[-0.33, 0.278, 0.268], [-0.375, 0.306, 0.296], [-0.43, 0.284, 0.274]], NationPartsC.BEAR_D, Vector2(-PI, PI), 20)
	# 腰帶：冰藍織帶，前面垂一段
	_loft(hips, "Scarf", [[0.125, 0.180, 0.162], [0.065, 0.186, 0.168]], C_ICE_D)
	_box(hips, "ScarfEnd", Vector3(0.05, 0.30, 0.018), Vector3(0.03, -0.07, 0.200), C_ICE_D, Vector3(-7, 0, 2))
	# 短斗篷：蓋到手肘上方，下緣與領口是毛
	_loft(spine, "Cape", [[0.50, 0.11, 0.10], [0.42, 0.235, 0.165], [0.22, 0.300, 0.225]], NationPartsC.WOOL, Vector2(0.30, TAU - 0.30), 18)
	_loft(spine, "CapeHem", [[0.255, 0.292, 0.216], [0.215, 0.326, 0.250], [0.165, 0.302, 0.226]], NationPartsC.BEAR_D, Vector2(0.26, TAU - 0.26), 18)
	NationPartsC._fur_ring(spine, 9, Vector2(0.145, 0.115), 0.485, 0.115, NationPartsC.BEAR, NationPartsC.BEAR_D)
	_ball(spine, "MetalClasp", Vector3(0.07, 0.07, 0.04), Vector3(0, 0.415, 0.175), C_SILVER)


## 毛邊圓帽，兩條長辮垂在胸前
static func head_c_woman(root: Node3D) -> void:
	var hair := HAIR_Y
	var head := _face_f(root, hair)
	_loft(head, "Cap", [[0.385, 0.001, 0.001, -0.01], [0.36, 0.085, 0.088, -0.01], [0.26, 0.140, 0.142, -0.01]], C_ICE_D)
	_loft(head, "CapFur", [[0.30, 0.140, 0.142, -0.01], [0.265, 0.172, 0.174, -0.01], [0.215, 0.150, 0.152, -0.01]], NationPartsC.BEAR)
	_braids(root, hair, 3)


## 兩條辮子：從耳後垂到胸前
static func _braids(root: Node3D, hair: Color, count: int) -> void:
	var spine := _j(root, "Spine")
	for s in [1.0, -1.0]:
		_ball(_j(root, "Head"), "Hair", Vector3(0.07, 0.15, 0.08), Vector3(0.112 * s, 0.03, 0.03), hair)
		for k in count:
			_ball(spine, "Hair", Vector3(0.072, 0.115, 0.07), Vector3((0.125 - 0.008 * k) * s, 0.44 - 0.085 * k, 0.150 + 0.014 * mini(k, 2)), hair if k % 2 == 0 else hair.darkened(0.22))
		_ball(spine, "Wrap", Vector3(0.055, 0.05, 0.055), Vector3((0.125 - 0.008 * count) * s, 0.445 - 0.085 * count, 0.178), LEATHER_D)


# ---------------------------------------------------------------------------
# D 斯卡德海姆王國：維京風粗布、獸皮、綁腿、青銅胸針
# ---------------------------------------------------------------------------
## 粗羊毛短衫、獸皮肩、綁腿、鬆褲
static func dress_d_man(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "Bracer", LEATHER, NationPartsD.HEMP_D, LEATHER_D, "Shin", NationPartsD.HEMP)
	NationPartsD._wraps(root, LEATHER)
	_bodice(root, "TeamTunic", TEAM)
	_loft(hips, "TeamTunic", [[0.10, 0.182, 0.158], [-0.14, 0.222, 0.196], [-0.27, 0.248, 0.220]], TEAM, Vector2(-PI, PI), 18)
	_loft(hips, "SkirtHem", [[-0.245, 0.250, 0.222], [-0.305, 0.260, 0.232]], NationPartsD.OCHRE)
	_loft(spine, "Collar", [[0.47, 0.13, 0.11], [0.42, 0.185, 0.145]], NationPartsD.OCHRE)
	NationPartsD._belt(hips, Vector2(0.192, 0.168))
	# 單肩獸皮，皮帶斜過胸口
	_box(spine, "Strap", Vector3(0.045, 0.50, 0.36), Vector3(0, 0.20, 0), LEATHER_D, Vector3(0, 0, -34))
	for k in 6:
		var a := TAU * k / 6.0
		_ball(spine, "Pelt", Vector3(0.15, 0.12, 0.15), Vector3(0.17 + 0.075 * sin(a), 0.45, 0.09 * cos(a)), D_PELT if k % 2 == 0 else D_PELT_D)


## 長髮、大鬍子、額頭皮繩
static func head_d_man(root: Node3D) -> void:
	var head := _face_m(root, D_BEARD.darkened(0.15), 2)
	_loft(head, "Hair", [[0.10, 0.140, 0.140, -0.03], [-0.09, 0.160, 0.125, -0.05]], D_BEARD.darkened(0.15), Vector2(1.35, TAU - 1.35))
	_loft(head, "Strap", [[0.245, 0.137, 0.142, -0.008], [0.215, 0.143, 0.148, -0.008]], LEATHER_D)


## 麻布內裙＋吊帶外裙，兩枚青銅橢圓胸針、中間一串珠子
static func dress_d_woman(root: Node3D) -> void:
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "Upper", NationPartsD.HEMP, "Tunic_fore", NationPartsD.HEMP, NationPartsD.HEMP_D, LEATHER_D)
	_loft(spine, "Tunic", [[0.47, 0.115, 0.100], [0.41, 0.192, 0.138], [0.28, 0.194, 0.158]], NationPartsD.HEMP)
	_loft(spine, "TeamDress", [[0.345, 0.204, 0.166], [0.25, 0.204, 0.172], [0.10, 0.180, 0.154], [-0.02, 0.174, 0.152]], TEAM)
	_loft(spine, "SkirtTrim", [[0.36, 0.206, 0.168], [0.315, 0.210, 0.174]], NationPartsD.OCHRE)
	_skirt(root, "TunicSkirt", NationPartsD.HEMP, -0.72, 0.99)
	var hips := _j(root, "Hips")
	_loft(hips, "TeamDress", [[0.10, 0.178, 0.158], [0.0, 0.199, 0.181], [-0.20, 0.224, 0.212], [-0.34, 0.240, 0.230]], TEAM, Vector2(-PI, PI), 20)
	_loft(_j(root, "SkirtLow"), "TeamDress", [[0.0, 0.236, 0.226], [-0.24, 0.268, 0.258]], TEAM, Vector2(-PI, PI), 20)
	_loft(_j(root, "SkirtLow"), "SkirtTrim", [[-0.22, 0.268, 0.258], [-0.285, 0.278, 0.268]], NationPartsD.OCHRE, Vector2(-PI, PI), 20)
	_loft(hips, "Belt", [[0.115, 0.184, 0.164], [0.065, 0.189, 0.169]], LEATHER)
	for s in [1.0, -1.0]:
		_box(spine, "TeamStrap", Vector3(0.048, 0.17, 0.025), Vector3(0.115 * s, 0.405, 0.125), TEAM, Vector3(-28, 0, 0))
		_ball(spine, "MetalBrooch", Vector3(0.07, 0.09, 0.045), Vector3(0.115 * s, 0.345, 0.165), D_OCHRE)
	for k in 5:
		var t := k / 4.0 * 2.0 - 1.0
		_ball(spine, "Bead", Vector3(0.036, 0.036, 0.036), Vector3(0.080 * t, 0.300 + 0.030 * t * t, 0.186), D_RED if k % 2 == 0 else D_BONE)


## 額帶、背後一條粗辮子
static func head_d_woman(root: Node3D) -> void:
	var hair := D_BEARD
	var head := _face_f(root, hair)
	_loft(head, "Strap", [[0.262, 0.134, 0.134, -0.012], [0.232, 0.141, 0.141, -0.012]], NationPartsD.OCHRE)
	# 一條粗辮子垂在背後，胸前留給胸針
	_ball(head, "Hair", Vector3(0.20, 0.22, 0.13), Vector3(0, 0.10, -0.110), hair)
	for k in 6:
		_ball(_j(root, "Spine"), "Hair", Vector3(0.115 - 0.008 * k, 0.12, 0.085), Vector3(0, 0.50 - 0.085 * k, -0.165 - 0.010 * mini(k, 2)), hair if k % 2 == 0 else hair.darkened(0.22))
	_ball(_j(root, "Spine"), "Wrap", Vector3(0.07, 0.06, 0.07), Vector3(0, 0.0, -0.18), LEATHER_D)


# ---------------------------------------------------------------------------
# E 艾森哈特王國：皮圍裙、銀扣；衣服有顏色，灰黑只留給皮件與配件
# ---------------------------------------------------------------------------
## 灰布上衣捲袖、及膝皮圍裙、長手套（工匠）
static func dress_e_man(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "Bracer", NationPartsE.E_HIDE, NationPartsE.E_PAD_D, NationPartsE.E_HIDE, "Shin", NationPartsE.E_PAD_D, NationPartsE.E_HIDE)
	_bodice(root, "TeamTunic", TEAM)
	_loft(hips, "TeamTunic", [[0.10, 0.180, 0.156], [-0.14, 0.218, 0.192], [-0.24, 0.238, 0.210]], TEAM)
	_loft(spine, "Collar", [[0.50, 0.105, 0.100], [0.43, 0.150, 0.122]], NationPartsE.E_PAD_D)
	# 皮圍裙：胸口一片、腰下一片到膝，兩條吊帶在背後交叉
	_loft(spine, "PadApron", [[0.36, 0.206, 0.166], [0.20, 0.206, 0.174], [0.0, 0.180, 0.162]], E_APRON, Vector2(-0.62, 0.62), 8)
	_loft(hips, "PadApron", [[0.08, 0.188, 0.166], [-0.14, 0.228, 0.206], [-0.42, 0.258, 0.240]], E_APRON, Vector2(-0.85, 0.85), 10)
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.035, 0.16, 0.02), Vector3(0.095 * s, 0.41, 0.125), E_APRON, Vector3(-30, 0, 0))
		_box(spine, "Strap", Vector3(0.035, 0.44, 0.02), Vector3(0, 0.24, -0.165), E_APRON, Vector3(0, 0, 32 * s))
		_ball(spine, "MetalStud", Vector3(0.04, 0.04, 0.03), Vector3(0.095 * s, 0.345, 0.168), E_SILVER)
	_loft(hips, "Belt", [[0.115, 0.194, 0.172], [0.055, 0.200, 0.177]], NationPartsE.E_HIDE)
	_box(hips, "MetalBuckle", Vector3(0.06, 0.06, 0.03), Vector3(0, 0.085, 0.180), E_SILVER)


## 扁布帽、短鬍
static func head_e_man(root: Node3D) -> void:
	var head := _face_m(root, HAIR_K.lightened(0.05), 1)
	_loft(head, "Cap", [[0.345, 0.001, 0.001, -0.01], [0.325, 0.135, 0.138, -0.015], [0.275, 0.172, 0.174, -0.015], [0.235, 0.146, 0.150, -0.008]], E_IRON_L)
	_loft(head, "CapBand", [[0.245, 0.148, 0.152, -0.008], [0.200, 0.150, 0.154, -0.008]], E_IRON_D)


## 高領長裙、深色圍裙、銀扣
static func dress_e_woman(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, NationPartsE.E_PAD_D, NationPartsE.E_HIDE)
	_bodice(root, "TeamGown", TEAM)
	_skirt(root, "TeamGown", TEAM, -0.71, 1.0, "Hem", E_IRON_D)
	_apron(root, "SkirtApron", E_IRON_L, -0.62, 0.66)
	_loft(_j(root, "Neck"), "Collar", [[0.05, 0.080, 0.082], [-0.05, 0.115, 0.105]], E_IRON_D)
	_loft(hips, "Belt", [[0.125, 0.182, 0.162], [0.065, 0.188, 0.168]], NationPartsE.E_HIDE)
	_box(hips, "MetalBuckle", Vector3(0.07, 0.07, 0.03), Vector3(0, 0.095, 0.172), E_SILVER)
	for y in [0.40, 0.31, 0.22]:
		_ball(spine, "MetalButton", Vector3(0.036, 0.036, 0.03), Vector3(0, y, 0.150 + 0.018 * float(y < 0.38)), E_SILVER)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "HemCuff", [[-0.195, 0.076, 0.076], [-0.24, 0.074, 0.074]], E_LINEN)
	# 肩上一條灰披巾，在胸前交叉
	_loft(spine, "Scarf", [[0.47, 0.125, 0.112], [0.41, 0.215, 0.158], [0.31, 0.236, 0.182]], E_IRON_L, Vector2(0.42, TAU - 0.42), 16)


## 灰亞麻頭巾，在腦後打結
static func head_e_woman(root: Node3D) -> void:
	var head := _face_f(root, HAIR_K)
	_loft(head, "Scarf", [[0.335, 0.001, 0.001, -0.015], [0.305, 0.105, 0.108, -0.012], [0.225, 0.144, 0.146, -0.010]], E_LINEN)
	_loft(head, "Scarf", [[0.235, 0.144, 0.146, -0.010], [0.10, 0.140, 0.146, -0.025]], E_LINEN, Vector2(1.35, TAU - 1.35))
	_ball(head, "Scarf", Vector3(0.11, 0.09, 0.08), Vector3(0, 0.09, -0.175), E_LINEN)
	for s in [1.0, -1.0]:
		_box(head, "ScarfEnd", Vector3(0.05, 0.14, 0.02), Vector3(0.035 * s, 0.01, -0.185), E_LINEN, Vector3(8, 0, 14 * s))


## 商人：及膝開襟長外套、亞麻內衫、寬腰帶、錢袋
static func dress_e_merchant(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, HOSE, LEATHER_D, "Shin", LEATHER_D)
	_bodice(root, "Tunic", LINEN)
	_loft(hips, "Tunic", [[0.10, 0.168, 0.146], [-0.24, 0.215, 0.190]], LINEN)
	var open := Vector2(0.30, TAU - 0.30)
	_loft(spine, "TeamCoat", [[0.47, 0.135, 0.115], [0.41, 0.206, 0.150], [0.25, 0.210, 0.176], [0.08, 0.186, 0.160], [-0.02, 0.182, 0.158]], TEAM, open, 18)
	_loft(hips, "TeamCoat", [[0.10, 0.186, 0.162], [-0.15, 0.228, 0.202], [-0.44, 0.278, 0.250]], TEAM, open, 18)
	_loft(hips, "CoatHem", [[-0.42, 0.279, 0.251], [-0.47, 0.287, 0.259]], LEATHER, open, 18)
	for s in [1.0, -1.0]:
		_box(spine, "CollarPelt", Vector3(0.055, 0.36, 0.03), Vector3(0.082 * s, 0.30, 0.150), LEATHER, Vector3(-8, 0, 12 * s))
	_loft(spine, "CollarPelt", [[0.52, 0.10, 0.095], [0.45, 0.165, 0.135]], LEATHER, Vector2(0.55, TAU - 0.55))
	_loft(hips, "Belt", [[0.125, 0.196, 0.174], [0.045, 0.202, 0.180]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.08, 0.075, 0.03), Vector3(0, 0.085, 0.184), D_OCHRE)
	_pouch(root, LEATHER)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "CuffPelt", [[-0.17, 0.080, 0.080], [-0.235, 0.084, 0.084]], LEATHER)


## 寬沿氈帽插一根羽毛、短鬍
static func head_e_merchant(root: Node3D) -> void:
	var head := _face_m(root, HAIR_B, 1)
	_loft(head, "Hat", [[0.40, 0.001, 0.001, -0.01], [0.385, 0.095, 0.10, -0.01], [0.27, 0.142, 0.146, -0.01]], FELT)
	_loft(head, "HatBrim", [[0.285, 0.140, 0.144, -0.01], [0.245, 0.225, 0.230, -0.01]], FELT)
	_loft(head, "TeamBand", [[0.310, 0.138, 0.142, -0.01], [0.272, 0.147, 0.151, -0.01]], TEAM)
	_box(head, "Feather", Vector3(0.02, 0.17, 0.05), Vector3(0.145, 0.38, -0.05), LINEN, Vector3(-28, 0, -12))


## 礦工：亞麻捲袖衫、有顏色的背心、斜背一捆麻繩、長靴
static func dress_e_miner(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "LinenSleeve", LINEN, "ForeSkin", FACE, HOSE, LEATHER_D, "Shin", LEATHER)
	_bodice(root, "Tunic", LINEN)
	_loft(hips, "Tunic", [[0.10, 0.176, 0.154], [-0.20, 0.232, 0.206]], LINEN)
	_loft(spine, "TeamVest", [[0.46, 0.15, 0.125], [0.40, 0.208, 0.154], [0.25, 0.212, 0.178], [0.0, 0.184, 0.162]], TEAM, Vector2(0.16, TAU - 0.16), 18)
	_loft(hips, "TeamVest", [[0.09, 0.186, 0.164], [-0.10, 0.216, 0.192]], TEAM, Vector2(0.16, TAU - 0.16), 18)
	_loft(hips, "Belt", [[0.115, 0.194, 0.172], [0.050, 0.200, 0.178]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.06, 0.06, 0.03), Vector3(0, 0.08, 0.182), E_SILVER)
	_loft(spine, "Scarf", [[0.52, 0.10, 0.098], [0.44, 0.165, 0.140]], D_RED)
	for k in 22:                       # 麻繩：從左肩斜到右腰，前後各半圈
		var a := TAU * k / 22.0
		_ball(spine, "WrapRope", Vector3(0.085, 0.085, 0.075), Vector3(0.20 * sin(a), 0.21 + 0.19 * sin(a), 0.190 * cos(a)), LINEN_D if k % 2 == 0 else LINEN_D.darkened(0.3))
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "LinenRoll", [[0.0, 0.086, 0.086], [-0.06, 0.090, 0.090]], LINEN)
		_loft(_j(root, "Knee" + s), "BootTop", [[-0.02, 0.092, 0.098], [-0.08, 0.098, 0.104]], LEATHER_D)


## 皮製軟帽、大鬍子
static func head_e_miner(root: Node3D) -> void:
	var head := _face_m(root, D_BEARD.darkened(0.35), 2)
	_loft(head, "PadCap", [[0.365, 0.001, 0.001, -0.01], [0.335, 0.095, 0.10, -0.01], [0.215, 0.150, 0.153, -0.008]], LEATHER)
	_loft(head, "PadCap", [[0.22, 0.150, 0.153, -0.008], [0.07, 0.150, 0.145, -0.03]], LEATHER, Vector2(1.45, TAU - 1.45))


## 市集婦女：亞麻寬袖衫、深色綁帶背心、有顏色的長裙與淺圍裙
static func dress_e_bodice(root: Node3D) -> void:
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "LinenSleeve", LINEN, "LinenSleeve", LINEN, HOSE, LEATHER_D)
	_wide_cuff(root, "LinenSleeve", LINEN, 0.092)
	_loft(spine, "Linen", [[0.47, 0.115, 0.100], [0.41, 0.192, 0.138], [0.28, 0.194, 0.158]], LINEN)
	_loft(spine, "VestDark", [[0.335, 0.202, 0.164], [0.25, 0.204, 0.172], [0.10, 0.180, 0.154], [-0.03, 0.180, 0.158]], LEATHER_D)
	for s in [1.0, -1.0]:
		_box(spine, "VestStrap", Vector3(0.05, 0.16, 0.025), Vector3(0.125 * s, 0.395, 0.125), LEATHER_D, Vector3(-28, 0, 0))
	for y in [0.29, 0.21, 0.13]:
		_box(spine, "Lace", Vector3(0.085, 0.020, 0.02), Vector3(0, y, 0.176 - 0.10 * absf(y - 0.25)), LINEN)
	_skirt(root, "TeamSkirt", TEAM, -0.69, 1.05, "TeamHem", TEAM)
	_loft(_j(root, "SkirtLow"), "SkirtTrim", [[-0.29, 0.282, 0.272], [-0.335, 0.288, 0.278]], LINEN_D, Vector2(-PI, PI), 20)
	_apron(root, "SkirtApron", LINEN_D, -0.52, 0.60, 1.05)


## 三角頭巾，髮髻露在後面
static func head_e_bodice(root: Node3D) -> void:
	var head := _face_f(root, HAIR_B)
	_loft(head, "TeamKerchief", [[0.335, 0.001, 0.001, -0.015], [0.305, 0.105, 0.108, -0.012], [0.235, 0.144, 0.146, -0.012]], TEAM)
	_ball(head, "Hair", Vector3(0.15, 0.15, 0.12), Vector3(0, 0.13, -0.150), HAIR_B)


## 冬天的樣子：素色長裙、有顏色的大披肩，用銀別針扣住
static func dress_e_shawl(root: Node3D) -> void:
	var spine := _j(root, "Spine")
	var wool := Color(0.33, 0.27, 0.21)
	_cloth_limbs(root, "Upper", wool, "Sleeve_cloth", wool, HOSE, LEATHER_D)
	_bodice(root, "Tunic", wool)
	_skirt(root, "TunicSkirt", wool, -0.71, 1.02, "TeamHem", TEAM)
	_loft(_j(root, "Hips"), "Belt", [[0.12, 0.182, 0.162], [0.065, 0.188, 0.168]], LEATHER_D)
	_loft(spine, "TeamCape", [[0.51, 0.12, 0.110], [0.42, 0.238, 0.168], [0.17, 0.302, 0.228]], TEAM, Vector2(0.20, TAU - 0.20), 18)
	for k in 12:                       # 披肩下緣的流蘇
		var a := lerpf(0.30, TAU - 0.30, k / 11.0)
		_box(spine, "FringeWool", Vector3(0.035, 0.07, 0.03), Vector3(0.298 * sin(a), 0.145, 0.224 * cos(a)), LINEN_D, Vector3(0, rad_to_deg(a), 0))
	_ball(spine, "MetalClasp", Vector3(0.065, 0.065, 0.04), Vector3(0, 0.415, 0.170), E_SILVER)


## 辮子盤在頭頂一圈
static func head_e_shawl(root: Node3D) -> void:
	var hair := HAIR_Y.darkened(0.15)
	var head := _face_f(root, hair)
	for k in 12:
		var a := TAU * k / 12.0
		_ball(head, "Hair", Vector3(0.085, 0.07, 0.085), Vector3(0.112 * sin(a), 0.285, 0.108 * cos(a) - 0.012), hair if k % 2 == 0 else hair.darkened(0.25))
	_ball(head, "Hair", Vector3(0.18, 0.13, 0.10), Vector3(0, 0.08, -0.115), hair)


# ---------------------------------------------------------------------------
# 蠻族共用
# ---------------------------------------------------------------------------
## 一圈毛團：毛領、毛帽沿
static func _tufts(p: Node3D, r: Vector2, y: float, size: float, c1: Color, c2: Color, n := 10) -> void:
	for k in n:
		var a := TAU * k / n
		_ball(p, "Fur", Vector3(size, size * 0.9, size), Vector3(sin(a) * r.x, y, cos(a) * r.y), c1 if k % 2 == 0 else c2)


## 掛在腰側的一捆麻繩
static func _rope_coil(root: Node3D, x: float) -> void:
	for k in 10:
		var a := TAU * k / 10.0
		_ball(_j(root, "Hips"), "WrapRope", Vector3(0.055, 0.055, 0.055), Vector3(x, -0.06 + 0.085 * sin(a), 0.05 + 0.075 * cos(a)), LINEN_D if k % 2 == 0 else LINEN_D.darkened(0.3))


# ---------------------------------------------------------------------------
# N 蒼原遊牧：斜襟長袍、寬布腰帶、翻毛帽、馬靴
# ---------------------------------------------------------------------------
## 斜襟：領口斜到右腋下的一道滾邊
static func _slant_front(root: Node3D, c: Color) -> void:
	var spine := _j(root, "Spine")
	_box(spine, "Collar", Vector3(0.046, 0.34, 0.022), Vector3(-0.065, 0.345, 0.158), c, Vector3(-8, -14, 42))
	_box(spine, "Collar", Vector3(0.046, 0.16, 0.022), Vector3(-0.166, 0.190, 0.108), c, Vector3(0, -52, 0))
	_loft(spine, "Collar", [[0.53, 0.090, 0.090], [0.47, 0.118, 0.108]], c)


## 過膝斜襟袍、寬腰帶、掛小刀與皮囊、軟皮長靴
static func dress_n_man(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, HOSE, LEATHER_D, "BootShin", LEATHER_D)
	_bodice(root, "TeamRobe", TEAM)
	_slant_front(root, NationPartsN.FELT_D)
	_loft(hips, "TeamRobe", [[0.10, 0.182, 0.158], [-0.15, 0.222, 0.198], [-0.44, 0.282, 0.254]], TEAM, Vector2(0.12, TAU - 0.12), 18)
	_loft(hips, "RobeIn", [[0.0, 0.16, 0.14], [-0.38, 0.248, 0.220]], NationPartsN.FELT_D)
	_loft(hips, "RobeHem", [[-0.415, 0.280, 0.252], [-0.465, 0.289, 0.261]], NationPartsN.FELT_D, Vector2(0.12, TAU - 0.12), 18)
	_loft(hips, "Scarf", [[0.165, 0.184, 0.160], [0.09, 0.200, 0.176], [0.02, 0.208, 0.184]], NationPartsN.TEAL)
	_box(hips, "Sheath", Vector3(0.045, 0.20, 0.045), Vector3(0.19, -0.04, 0.07), LEATHER_D, Vector3(-12, 0, 10))
	_pouch(root, LEATHER)


## 翻毛沿的氈帽，帽頂一顆布結，短鬍
static func head_n_man(root: Node3D) -> void:
	var head := _face_m(root, HAIR_K, 0)
	_ball(head, "Beard", Vector3(0.10, 0.08, 0.06), Vector3(0, -0.005, 0.105), HAIR_K)
	_box(head, "Beard", Vector3(0.10, 0.022, 0.02), Vector3(0, 0.070, 0.126), HAIR_K)
	_loft(head, "Cap", [[0.44, 0.001, 0.001, -0.01], [0.40, 0.055, 0.058, -0.01], [0.33, 0.115, 0.118, -0.01], [0.25, 0.148, 0.150, -0.01]], NationPartsN.FELT_D)
	_tufts(head, Vector2(0.150, 0.152), 0.235, 0.085, NationPartsN.PELT_D, NationPartsN.PELT_D.lightened(0.12), 12)
	_ball(head, "TeamKnot", Vector3(0.06, 0.06, 0.06), Vector3(0, 0.44, -0.01), TEAM)


## 長袍外罩一件無袖氈背心、布腰帶垂穗
static func dress_n_woman(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, HOSE, LEATHER_D)
	_bodice(root, "TeamRobe", TEAM)
	_slant_front(root, NationPartsN.FELT)
	_skirt(root, "TeamRobe", TEAM, -0.68, 1.03, "RobeHem", NationPartsN.FELT_D)
	var open := Vector2(0.55, TAU - 0.55)
	_loft(spine, "VestFelt", [[0.45, 0.165, 0.130], [0.40, 0.212, 0.156], [0.25, 0.214, 0.182], [0.08, 0.192, 0.166], [-0.02, 0.188, 0.164]], NationPartsN.FELT_D, open, 18)
	_loft(hips, "VestFelt", [[0.10, 0.190, 0.168], [-0.10, 0.222, 0.204], [-0.26, 0.240, 0.228]], NationPartsN.FELT_D, open, 18)
	_loft(hips, "VestTrim", [[-0.235, 0.241, 0.229], [-0.28, 0.248, 0.236]], NationPartsN.TEAL, open, 18)
	_loft(hips, "Scarf", [[0.140, 0.192, 0.172], [0.06, 0.200, 0.180]], NationPartsN.TEAL)
	for x in [0.03, 0.08]:
		_box(hips, "ScarfEnd", Vector3(0.036, 0.26, 0.018), Vector3(x, -0.05, 0.205), NationPartsN.TEAL, Vector3(-7, 6, 3))


## 尖頂小氈帽、毛沿，兩條黑辮子
static func head_n_woman(root: Node3D) -> void:
	var head := _face_f(root, HAIR_K)
	_loft(head, "TeamCap", [[0.45, 0.001, 0.001, -0.01], [0.40, 0.045, 0.046, -0.01], [0.33, 0.100, 0.102, -0.01], [0.27, 0.136, 0.138, -0.01]], TEAM)
	_loft(head, "CapFur", [[0.305, 0.136, 0.138, -0.01], [0.27, 0.168, 0.170, -0.01], [0.225, 0.146, 0.148, -0.01]], NationPartsN.PELT_D)
	_braids(root, HAIR_K.lightened(0.04), 4)


# ---------------------------------------------------------------------------
# O 赤日綠洲：寬鬆長袍、纏頭巾、靛藍與赭紅腰帶
# ---------------------------------------------------------------------------
## 到腳踝的長袍、纏腰布、開襟短背心、皮涼鞋
static func dress_o_man(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, NationPartsO.SAND_D, LEATHER_D)
	_wide_cuff(root, "TeamSleeve", TEAM, 0.105)
	_bodice(root, "TeamRobe", TEAM)
	_loft(hips, "TeamRobe", [[0.10, 0.180, 0.156], [-0.15, 0.215, 0.192], [-0.60, 0.286, 0.260]], TEAM, Vector2(0.10, TAU - 0.10), 18)
	_loft(hips, "RobeIn", [[0.0, 0.16, 0.14], [-0.56, 0.262, 0.236]], NationPartsO.SAND_D)
	var open := Vector2(0.38, TAU - 0.38)
	_loft(spine, "VestDark", [[0.46, 0.150, 0.125], [0.40, 0.208, 0.154], [0.25, 0.212, 0.178], [0.05, 0.188, 0.164]], NationPartsO.RUST_D, open, 18)
	_loft(hips, "Scarf", [[0.165, 0.184, 0.160], [0.09, 0.204, 0.178], [0.02, 0.208, 0.184]], NationPartsO.INDIGO)
	_box(hips, "ScarfEnd", Vector3(0.075, 0.26, 0.02), Vector3(0.09, -0.08, 0.205), NationPartsO.INDIGO, Vector3(-9, 14, 4))
	_pouch(root, LEATHER_D)


## 纏好幾圈的頭巾，一端搭在肩後，短黑鬍
static func head_o_man(root: Node3D) -> void:
	var head := _face_m(root, HAIR_K, 1)
	var c := NationPartsO.LINEN_D
	_ball(head, "Scarf", Vector3(0.26, 0.15, 0.27), Vector3(0, 0.315, -0.01), c.darkened(0.15))
	for k in 3:
		var y: float = 0.205 + 0.052 * k
		var r: float = [0.170, 0.178, 0.150][k]
		_loft(head, "Scarf", [[y - 0.004, r - 0.026, r - 0.022], [y + 0.026, r, r + 0.004], [y + 0.058, r - 0.022, r - 0.018]], c if k != 1 else c.darkened(0.12))
	_loft(head, "Scarf", [[0.21, 0.150, 0.150, -0.01], [0.02, 0.165, 0.150, -0.04], [-0.10, 0.190, 0.140, -0.06]], c, Vector2(2.0, TAU - 2.0), 8)


## 長裙、繡邊短衫、寬腰帶垂穗
static func dress_o_woman(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, NationPartsO.SAND_D, LEATHER_D)
	_wide_cuff(root, "TeamSleeve", TEAM, 0.110)
	_bodice(root, "TeamRobe", TEAM, 0.44)
	_skirt(root, "TeamRobe", TEAM, -0.71, 1.06, "RobeHem", NationPartsO.RUST)
	_box(spine, "Collar", Vector3(0.055, 0.24, 0.02), Vector3(0, 0.34, 0.158), NationPartsO.RUST, Vector3(-8, 0, 0))
	_loft(spine, "Collar", [[0.49, 0.100, 0.090], [0.43, 0.150, 0.126]], NationPartsO.RUST)
	_loft(hips, "Scarf", [[0.155, 0.180, 0.162], [0.08, 0.196, 0.178], [0.02, 0.198, 0.180]], NationPartsO.RUST_D)
	for x in [-0.07, -0.02, 0.03]:
		_box(hips, "ScarfEnd", Vector3(0.034, 0.24 + absf(x), 0.018), Vector3(x, -0.08, 0.206), NationPartsO.RUST_D, Vector3(-7, 0, 0))
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "TunicHem", [[-0.175, 0.106, 0.106], [-0.215, 0.114, 0.114]], NationPartsO.RUST)


## 長頭紗蓋到背上，額前一條銅飾帶
static func head_o_woman(root: Node3D) -> void:
	var head := _face_f(root, HAIR_K)
	var veil := NationPartsO.INDIGO.lightened(0.08)
	_headscarf(head, "Veil", veil, -0.08, 0.90)
	_loft(_j(root, "Spine"), "Veil", [[0.50, 0.150, 0.130, -0.02], [0.40, 0.245, 0.170, -0.02], [0.10, 0.262, 0.205, -0.03]], veil, Vector2(1.05, TAU - 1.05), 16)
	_loft(head, "ScarfBand", [[0.268, 0.143, 0.143, -0.008], [0.232, 0.152, 0.152, -0.008]], NationPartsO.RUST)
	for k in 5:
		var a := (k - 2) * 0.30
		_ball(head, "MetalCoin", Vector3(0.034, 0.040, 0.02), Vector3(0.150 * sin(a), 0.222, 0.150 * cos(a) - 0.008), B_BRONZE)


# ---------------------------------------------------------------------------
# F 黑林鐵騎：厚粗毛布、翻毛背心、皮綁腿，色調偏暗
# ---------------------------------------------------------------------------
## 粗毛布上衣、翻毛皮背心、寬皮帶掛小斧
static func dress_f_man(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, NationPartsF.F_WOOL_D, LEATHER_D, "BootShin", NationPartsF.F_LEATHER)
	_bodice(root, "TeamTunic", TEAM)
	_loft(hips, "TeamTunic", [[0.10, 0.182, 0.158], [-0.14, 0.224, 0.198], [-0.34, 0.256, 0.228]], TEAM, Vector2(-PI, PI), 18)
	var open := Vector2(0.30, TAU - 0.30)
	_loft(spine, "PadVest", [[0.46, 0.155, 0.130], [0.40, 0.214, 0.160], [0.25, 0.218, 0.184], [0.02, 0.192, 0.170]], NationPartsF.F_LEATHER, open, 18)
	_loft(hips, "PadVest", [[0.10, 0.194, 0.172], [-0.16, 0.236, 0.212]], NationPartsF.F_LEATHER, open, 18)
	_loft(hips, "CoatFur", [[-0.13, 0.236, 0.212], [-0.17, 0.262, 0.238], [-0.21, 0.236, 0.212]], NationPartsF.F_FUR, open, 18)
	_tufts(spine, Vector2(0.165, 0.120), 0.475, 0.115, NationPartsF.F_FUR, NationPartsF.F_FUR_D, 10)
	_loft(hips, "Belt", [[0.125, 0.204, 0.182], [0.045, 0.210, 0.188]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.07, 0.07, 0.03), Vector3(0, 0.085, 0.192), NationPartsF.F_COPPER)
	_cyl(hips, "Haft", 0.014, 0.014, 0.30, Vector3(-0.215, -0.05, 0.05), WOOD, Vector3(-8, 0, 0))
	_box(hips, "MetalHead", Vector3(0.025, 0.07, 0.11), Vector3(-0.215, 0.075, 0.075), NationPartsF.F_IRON_L)


## 粗毛布圓帽、毛邊、大鬍子
static func head_f_man(root: Node3D) -> void:
	var head := _face_m(root, NationPartsF.F_BEARD, 2)
	_loft(head, "Hair", [[0.12, 0.140, 0.140, -0.03], [-0.06, 0.155, 0.125, -0.05]], NationPartsF.F_BEARD, Vector2(1.35, TAU - 1.35))
	_loft(head, "Cap", [[0.365, 0.001, 0.001, -0.01], [0.340, 0.085, 0.088, -0.01], [0.24, 0.146, 0.150, -0.01]], NationPartsF.F_PINE)
	_loft(head, "CapFur", [[0.275, 0.146, 0.150, -0.01], [0.235, 0.176, 0.180, -0.01], [0.190, 0.154, 0.158, -0.01]], NationPartsF.F_FUR_D)


## 厚長裙、皮圍裙、肩上一整塊翻毛披肩
static func dress_f_woman(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, NationPartsF.F_WOOL_D, LEATHER_D)
	_bodice(root, "TeamDress", TEAM)
	_skirt(root, "TeamDress", TEAM, -0.69, 1.04, "SkirtHem", NationPartsF.F_LEATHER)
	_apron(root, "PadApron", NationPartsF.F_WOOL_D, -0.54, 0.62, 1.04)
	_loft(hips, "Belt", [[0.135, 0.184, 0.164], [0.065, 0.194, 0.174]], NationPartsF.F_LEATHER_D)
	_loft(spine, "CapePelt", [[0.50, 0.12, 0.108], [0.42, 0.236, 0.166], [0.26, 0.288, 0.214]], NationPartsF.F_FUR_D, Vector2(0.24, TAU - 0.24), 18)
	for k in 15:                       # 披肩下緣參差的毛
		var a := lerpf(0.30, TAU - 0.30, k / 14.0)
		_ball(spine, "Fur", Vector3(0.105, 0.13, 0.085), Vector3(0.282 * sin(a), 0.245, 0.208 * cos(a)), NationPartsF.F_FUR if k % 2 == 0 else NationPartsF.F_FUR_D)
	for s in [1.0, -1.0]:
		_ball(spine, "MetalClasp", Vector3(0.055, 0.055, 0.04), Vector3(0.055 * s, 0.41, 0.172), NationPartsF.F_COPPER)
	for k in 3:                        # 腰間一串鑰匙與乾草藥
		_box(hips, "Herb", Vector3(0.028, 0.12, 0.028), Vector3(0.165 + 0.02 * k, -0.02, 0.115 - 0.02 * k), NationPartsF.F_PINE.lightened(0.10), Vector3(0, 0, 8 * k))


## 紅棕粗辮盤到一側，松綠頭巾
static func head_f_woman(root: Node3D) -> void:
	var hair := NationPartsF.F_BEARD
	var head := _face_f(root, hair)
	_loft(head, "Scarf", [[0.335, 0.001, 0.001, -0.015], [0.305, 0.105, 0.108, -0.012], [0.240, 0.144, 0.146, -0.012]], NationPartsF.F_PINE.lightened(0.05))
	_ball(head, "Hair", Vector3(0.18, 0.18, 0.12), Vector3(0, 0.09, -0.115), hair)
	for k in 5:
		_ball(_j(root, "Spine"), "Hair", Vector3(0.092 - 0.006 * k, 0.115, 0.085), Vector3(0.120 - 0.010 * k, 0.49 - 0.082 * k, 0.150 + 0.022 * mini(k, 3)), hair if k % 2 == 0 else hair.darkened(0.25))


# ---------------------------------------------------------------------------
# M 裂海山嶺：岩灰粗毛、破邊短披肩、麻繩、編織帽
# ---------------------------------------------------------------------------
## 短披肩：下緣一塊一塊長短不齊
static func _ragged_cape(spine: Node3D, c: Color, edge: Color, low := 0.24) -> void:
	_loft(spine, "Cape", [[0.52, 0.115, 0.108], [0.43, 0.236, 0.164], [low, 0.292, 0.218]], c, Vector2(-PI, PI), 18)
	for k in 14:
		var a := TAU * (k + 0.5) / 14.0
		var h := 0.07 + 0.03 * (k * 5 % 3)
		_box(spine, "Cape", Vector3(0.125, h, 0.022), Vector3(sin(a) * 0.288, low - h * 0.35, cos(a) * 0.214), c if k % 3 else edge, Vector3(0, rad_to_deg(atan2(sin(a) / 0.288, cos(a) / 0.214)), 0))


## 粗布短衣、岩灰短披肩、腰間一捆繩、皮綁腿
static func dress_m_man(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	_cloth_limbs(root, "TeamSleeve", TEAM, "Bracer", NationPartsM.HIDE, NationPartsM.STONE_D, NationPartsM.HIDE_D, "Shin", NationPartsM.HIDE)
	_bodice(root, "TeamTunic", TEAM)
	_loft(hips, "TeamTunic", [[0.10, 0.182, 0.158], [-0.14, 0.222, 0.196], [-0.31, 0.250, 0.222]], TEAM, Vector2(-PI, PI), 18)
	_loft(hips, "Belt", [[0.120, 0.192, 0.168], [0.050, 0.198, 0.174]], NationPartsM.HIDE_D)
	_ragged_cape(_j(root, "Spine"), NationPartsM.STONE_D, NationPartsM.SAGE)
	_rope_coil(root, 0.215)
	_pouch(root, NationPartsM.HIDE)


## 編織垂尾帽、短鬚
static func head_m_man(root: Node3D) -> void:
	var head := _face_m(root, NationPartsM.HAIR, 1)
	_loft(head, "Cap", [[0.415, 0.030, 0.030, -0.06], [0.375, 0.080, 0.085, -0.03], [0.29, 0.138, 0.142, -0.01], [0.215, 0.150, 0.153, -0.008]], NationPartsM.SAGE.lightened(0.05))
	_loft(head, "CapBand", [[0.255, 0.152, 0.155, -0.008], [0.205, 0.156, 0.159, -0.008]], NationPartsM.STONE)
	_ball(head, "Cap", Vector3(0.075, 0.075, 0.075), Vector3(0, 0.40, -0.10), NationPartsM.STONE)


## 粗毛長裙、羊毛大披巾從一肩斜裹到腰、背帶掛魚簍
static func dress_m_woman(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_cloth_limbs(root, "TeamSleeve", TEAM, "TeamSleeve", TEAM, NationPartsM.STONE_D, NationPartsM.HIDE_D)
	_bodice(root, "TeamDress", TEAM)
	_skirt(root, "TeamDress", TEAM, -0.68, 1.02, "SkirtHem", NationPartsM.STONE_D)
	_apron(root, "SkirtApron", NationPartsM.STONE, -0.50, 0.55, 1.02)
	_loft(hips, "Belt", [[0.125, 0.182, 0.162], [0.070, 0.188, 0.168]], NationPartsM.HIDE_D)
	_ragged_cape(spine, NationPartsM.SAGE, NationPartsM.STONE_D, 0.28)
	_box(spine, "MetalPin", Vector3(0.12, 0.022, 0.022), Vector3(0.06, 0.40, 0.182), E_SILVER, Vector3(0, 0, 24))
	_loft(hips, "WrapBasket", [[0.04, 0.085, 0.070, 0.0], [-0.16, 0.062, 0.052, 0.0]], LINEN_D.darkened(0.25)).position = Vector3(-0.245, 0.0, 0.02)


## 灰亞麻頭巾繞到頸後，額前露髮
static func head_m_woman(root: Node3D) -> void:
	var head := _face_f(root, NationPartsM.HAIR)
	_headscarf(head, "Scarf", NationPartsM.STONE, -0.04, 1.10)
	_loft(head, "ScarfBand", [[0.262, 0.143, 0.143, -0.008], [0.228, 0.151, 0.151, -0.008]], NationPartsM.SAGE_D)
