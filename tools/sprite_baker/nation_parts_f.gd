class_name NationPartsF
extends TribeParts
## 蠻族「黑林鐵騎」的裝備零件（格式同 nation_parts_a.gd）：一個函式 = 一件裝備，SETS = 每個兵種穿哪幾件。
## 深棕皮革、松綠粗布、發黑的暖色鐵甲、棕熊毛皮，高階加銅件。每一種兵肩上都有毛皮。
## 跟別國拉開：E 國是冷灰全板甲、尖底盾，這裡是甲片＋毛皮＋圓盾；D 國是暗紅赭黃與單肩獸皮，這裡沒有紅色。
## 鐵角重騎（最高階）：頭盔一對往後彎的鐵角、銅邊、大毛皮披風；馬的鐵角面甲在 tribe_tacks_f.gd 的 _f_iron_horn。

const SETS := {
	# 長槍線
	"f_militia": ["armor_wool_coat", "helm_wool_hood", "shield_plank_round", "weapon_boar_spear"],
	"f_spearman": ["armor_studded_coat", "helm_kettle", "shield_plank_long", "weapon_iron_spear"],
	"f_pikeman": ["armor_scale_fur", "helm_kettle_mail", "weapon_pike"],
	"f_frost_guard": ["armor_frost_scale", "helm_frost_mask", "weapon_twin_pike"],
	# 錘盾線
	"f_mace": ["armor_strap_mail", "helm_banded", "shield_round_iron", "weapon_knob_mace"],
	"f_heavy_mace": ["armor_brigand_pauldron", "helm_mail_veil", "shield_horn_wall", "weapon_flanged_mace"],
	# 弓兵線
	"f_hunter": ["armor_hunter_vest", "helm_hide_cap", "quiver_hide", "weapon_hunting_knife"],
	"f_archer": ["armor_pine_cloak", "helm_pine_hood", "quiver_hide"],
	# 騎兵線
	"f_rider": ["armor_rider_wool", "helm_hide_cap", "shield_cav_hide", "weapon_plain_sword"],
	"f_armored_cav": ["armor_rider_studded", "helm_spectacle_mail", "shield_cav_boss", "weapon_rider_axe", "lance_leaf"],
	"f_heavy_cav": ["armor_rider_scale", "helm_masked_dome", "shield_cav_ringed", "weapon_rider_axe", "lance_hooked"],
	"f_iron_horn": ["armor_ironhorn", "helm_ironhorn", "shield_cav_horn", "weapon_horn_mace", "lance_ironhorn"],
}

## 沿用通用兵器的兵種 → 保留哪些名字開頭的零件
const KEEP_PARTS := {"f_hunter": ["Bow_"], "f_archer": ["Bow_", "AxeHS_"]}

const F_LEATHER := Color(0.255, 0.155, 0.090)
const F_LEATHER_D := Color(0.150, 0.095, 0.060)
const F_PINE := Color(0.125, 0.190, 0.125)       # 松綠粗布：這一群的國家色
const F_PINE_D := Color(0.075, 0.115, 0.080)
const F_WOOL := Color(0.330, 0.270, 0.190)       # 沒染色的粗毛布：最低階用
const F_WOOL_D := Color(0.205, 0.165, 0.120)
const F_IRON := Color(0.255, 0.240, 0.225)       # 發黑的鐵，刻意偏暖，跟 E 國的冷灰分開
const F_IRON_L := Color(0.365, 0.350, 0.325)
const F_IRON_D := Color(0.150, 0.140, 0.132)
const F_SCALE_D := Color(0.195, 0.182, 0.170)     # 甲片交錯的深色排：跟 F_IRON 差一點點就好，差太多會像條紋衫
const F_MAIL := Color(0.225, 0.215, 0.205)
const F_COPPER := Color(0.500, 0.265, 0.115)
const F_FUR := Color(0.375, 0.260, 0.160)        # 棕熊
const F_FUR_D := Color(0.215, 0.145, 0.092)
const F_FUR_B := Color(0.130, 0.115, 0.105)      # 黑熊：霜刃槍衛與鐵角重騎
const F_FUR_BL := Color(0.215, 0.190, 0.170)
const F_BONE := Color(0.660, 0.620, 0.520)
const F_BEARD := Color(0.300, 0.155, 0.075)
const F_BEARD_G := Color(0.340, 0.320, 0.290)


# ---------------------------------------------------------------------------
# 共用
# ---------------------------------------------------------------------------
static func _head_face(root: Node3D, beard: Color, size := 1.0) -> Node3D:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN.darkened(0.10))
	_eyes(head)
	if size > 0.0:
		_ball(head, "Beard", Vector3(0.20, 0.15 * size, 0.12), Vector3(0, 0.005, 0.095), beard)
	return head


## 肩上的毛皮領：大小不一的毛團圍一圈。front = false 時胸前留空，露出甲片
static func _fur_collar(root: Node3D, r: Vector2, y: float, size: float, c1: Color, c2: Color, front := true) -> void:
	var spine := _j(root, "Spine")
	_loft(spine, "FurBase", [[y + 0.11, 0.13, 0.12], [y + 0.04, r.x * 0.92, r.y * 0.95], [y - 0.05, r.x, r.y]], c2, Vector2(-PI, PI) if front else Vector2(0.75, TAU - 0.75))
	for k in 14:
		var a := TAU * k / 14.0
		if not front and absf(wrapf(a, -PI, PI)) < 0.75:
			continue
		var z := size * (1.0 + 0.18 * (k % 3 - 1))
		_ball(spine, "Pelt", Vector3(z, z * 1.10, z * 0.95), Vector3(sin(a) * r.x, y - 0.022 * (k % 3), cos(a) * r.y), c1 if k % 2 == 0 else c2)


## 肩甲上緣露出的毛皮：掛在肩關節，跟著手臂動，正面才看得到
static func _fur_shoulders(root: Node3D, s: float, c1: Color, c2: Color) -> void:
	for n in ["L", "R"]:
		var side := 1.0 if n == "L" else -1.0
		var sh := _j(root, "Shoulder" + n)
		for q in [[-0.09, 0.105, 0.075, 0.145], [-0.10, 0.110, -0.075, 0.150], [-0.035, 0.135, 0.02, 0.140], [-0.11, 0.050, 0.130, 0.120], [-0.03, 0.095, -0.115, 0.130]]:
			_ball(sh, "Pelt", Vector3(q[3], q[3] * 0.95, q[3]) * s, Vector3(q[0] * side, q[1], q[2]) * s, c1 if q[2] > 0.0 else c2)


## 背後的毛皮披風，下緣高低不齊；披風上一條陣營色布帶
static func _fur_cape(root: Node3D, low: float, w: float, c1: Color, c2: Color) -> void:
	var spine := _j(root, "Spine")
	var back := Vector2(1.80, TAU - 1.80)
	_loft(spine, "Pelt", [[0.46, 0.25 * w, 0.18], [0.20, 0.30 * w, 0.25, -0.03], [low, 0.35 * w, 0.33, -0.09]], c1, back, 16)
	for k in 7:
		var a := lerpf(2.0, TAU - 2.0, k / 6.0)
		_ball(spine, "Pelt", Vector3(0.14, 0.24, 0.12), Vector3(sin(a) * 0.34 * w, low - 0.02 - 0.05 * (k % 2), cos(a) * 0.32 - 0.09), c2 if k % 2 == 0 else c1)
	_box(spine, "TeamSash", Vector3(0.14, 0.34, 0.03), Vector3(0, low + 0.16, -lerpf(0.455, 0.31, 0.16 / (0.20 - low))), TEAM, Vector3(9, 0, 0))


static func _f_belt(root: Node3D, w: float, d: float, buckle := F_IRON_L) -> void:
	var hips := _j(root, "Hips")
	_loft(hips, "Belt", [[0.13, w, d], [0.03, w + 0.006, d + 0.006]], F_LEATHER_D)
	_ball(hips, "MetalBuckle", Vector3(0.10, 0.10, 0.05), Vector3(0, 0.08, d + 0.004), buckle)


## 靴口與小腿的毛
static func _fur_boots(root: Node3D, c: Color, w := 1.0) -> void:
	for s in ["L", "R"]:
		_loft(_j(root, "Knee" + s), "BootFur", [[-0.02, 0.098 * w, 0.106 * w], [-0.10, 0.108 * w, 0.116 * w], [-0.14, 0.094 * w, 0.102 * w]], c)


## 肩甲：lames 片往下疊的甲片，rim = 鑲邊（透明 = 不鑲）；肘甲、膝甲
static func _pauldrons(root: Node3D, s: float, lames: int, c: Color, cd: Color, rim := Color(0, 0, 0, 0), joints := true) -> void:
	for n in ["L", "R"]:
		var side := 1.0 if n == "L" else -1.0
		var sh := _j(root, "Shoulder" + n)
		for i in lames:
			var y := -0.02 - 0.065 * i
			_loft(sh, "MetalLame", [[y, (0.112 - 0.005 * i) * s, (0.120 - 0.005 * i) * s], [y - 0.075, (0.128 - 0.005 * i) * s, (0.136 - 0.005 * i) * s]], c if i % 2 == 1 else cd)
			if rim.a > 0.0:
				_loft(sh, "MetalLameRim", [[y - 0.060, (0.127 - 0.005 * i) * s, (0.135 - 0.005 * i) * s], [y - 0.082, (0.132 - 0.005 * i) * s, (0.140 - 0.005 * i) * s]], rim)
		_ball(sh, "MetalPauldron", Vector3(0.26, 0.20, 0.28) * s, Vector3(0.02 * side * s, 0.03, 0), c)
		if joints:
			_ball(_j(root, "Elbow" + n), "MetalElbow", Vector3(0.175, 0.14, 0.175), Vector3(0, 0.02, 0), c)
			_ball(_j(root, "Knee" + n), "MetalKnee", Vector3(0.19, 0.16, 0.19), Vector3(0, 0.01, 0.03), rim if rim.a > 0.0 else c)


## 胸前固定毛皮的兩顆圓釦與斜皮帶
static func _clasps(root: Node3D, z: float, c: Color) -> void:
	var spine := _j(root, "Spine")
	for s in [1.0, -1.0]:
		_ball(spine, "MetalClasp", Vector3(0.10, 0.10, 0.05), Vector3(0.115 * s, 0.375, z), c)


## 圓頂盔身（一圈圈照圓弧收）
static func _dome(head: Node3D, base: float, top: float, w: float, d: float, c: Color) -> void:
	var rings := []
	for i in 6:
		var a := (5 - i) / 5.0 * PI * 0.5
		rings.append([base + (top - base) * sin(a), maxf(w * cos(a), 0.01), maxf(d * cos(a), 0.01)])
	_loft(head, "MetalSkull", rings, c)


static func _team_tail(head: Node3D, y: float, z: float) -> void:
	for k in 2:
		_box(head, "TeamTail", Vector3(0.09, 0.13, 0.03), Vector3(0.02 * k, y - 0.11 * k, z - 0.02 * k), TEAM, Vector3(12, 0, 6))


## 鎖甲護頸，臉前開口 open（弧度）
static func _f_aventail(head: Node3D, open: float, w := 1.0) -> void:
	_loft(head, "Mail", [[0.20, 0.148, 0.154], [0.04, 0.158 * w, 0.160 * w, -0.01], [-0.06, 0.205 * w, 0.180 * w], [-0.11, 0.235 * w, 0.195 * w]], F_MAIL, Vector2(open, TAU - open))


## 一根彎角：由 from 起，沿 dirs（每節的方向）一節一節變細。最後一節是尖的
static func _horn(p: Node3D, n: String, from: Vector3, dirs: Array, seg: float, r: float, c: Color, tip: Color) -> void:
	var at := from
	for i in dirs.size():
		var d: Vector3 = (dirs[i] as Vector3).normalized()
		var r0 := lerpf(r, 0.0, float(i) / dirs.size())
		var r1 := lerpf(r, 0.0, float(i + 1) / dirs.size())
		var m := _cyl(p, n, r1, r0, seg * 1.12, Vector3.ZERO, tip if i == dirs.size() - 1 else c)
		m.transform = Transform3D(Basis(Quaternion(Vector3.UP, d)), at + d * seg * 0.5)
		at += d * seg


# ---------------------------------------------------------------------------
# 長槍線
# ---------------------------------------------------------------------------
## 粗毛布短衣、松綠下襬、一小圈毛領，沒有甲（林地民兵）
static func armor_wool_coat(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_WOOL, "fore": F_LEATHER, "glove": SKIN.darkened(0.1), "thigh": F_PINE_D, "shin": F_WOOL_D, "boot": F_LEATHER_D, "w": 0.99})
	NationPartsD._wraps(root, F_LEATHER)
	_loft(spine, "Tunic", [[0.49, 0.12, 0.11], [0.41, 0.20, 0.146], [0.23, 0.204, 0.170], [0.0, 0.180, 0.155]], F_WOOL)
	_loft(hips, "Tunic", [[0.06, 0.18, 0.155], [-0.28, 0.252, 0.222]], F_WOOL)
	_loft(hips, "TunicHem", [[-0.23, 0.248, 0.218], [-0.30, 0.260, 0.230]], F_PINE)
	_box(spine, "Strap", Vector3(0.05, 0.58, 0.36), Vector3(0, 0.21, 0), F_LEATHER, Vector3(0, 0, 32))
	_f_belt(root, 0.192, 0.166)
	_fur_collar(root, Vector2(0.185, 0.130), 0.41, 0.095, F_FUR, F_FUR_D)
	_sash(root, 0.205)


## 長袖鎖子甲外面一件釘滿鐵釘的深棕皮甲、毛領（黑林長槍兵）
static func armor_studded_coat(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_MAIL, "arm_n": "MailUpper", "fore": F_LEATHER, "glove": F_LEATHER_D, "thigh": F_PINE_D, "shin": F_LEATHER, "boot": F_LEATHER_D, "w": 1.05})
	_loft(spine, "Pad", [[0.49, 0.13, 0.12], [0.42, 0.212, 0.154], [0.25, 0.220, 0.186], [0.0, 0.194, 0.168]], F_LEATHER)
	_f_studs(root, 0.200)
	_loft(hips, "MailSkirt", [[0.02, 0.195, 0.168], [-0.36, 0.278, 0.246]], F_MAIL)
	_loft(hips, "Pad", [[0.06, 0.200, 0.172], [-0.22, 0.256, 0.226]], F_LEATHER)
	_loft(hips, "PadHem", [[-0.20, 0.256, 0.226], [-0.25, 0.266, 0.236]], F_LEATHER_D)
	_f_belt(root, 0.207, 0.180)
	_fur_boots(root, F_FUR_D)
	_fur_collar(root, Vector2(0.215, 0.145), 0.42, 0.125, F_FUR, F_FUR_D)
	_sash(root, 0.225)


## 胸口三排鐵釘
static func _f_studs(root: Node3D, z: float) -> void:
	var spine := _j(root, "Spine")
	for y in [0.28, 0.18, 0.08]:
		for x in [-0.13, -0.045, 0.045, 0.13]:
			_ball(spine, "MetalStud", Vector3(0.042, 0.042, 0.03), Vector3(x, y, z * (1.0 - 2.2 * x * x * 4.0) - 0.05 * absf(y - 0.2)), F_IRON_L)


## 整身鐵甲片長衣、三片肩甲、鐵護腿、大毛領與短毛披風（黑林長槍重步兵，照概念圖）
static func armor_scale_fur(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_MAIL, "arm_n": "MailUpper", "fore": F_IRON, "fore_n": "MetalBracer", "glove": F_LEATHER, "thigh": F_LEATHER_D, "shin": F_IRON, "shin_n": "MetalGreave", "boot": F_IRON_D, "w": 1.12})
	_lames(spine, "MetalScale", [0.44, 0.232, 0.166], [0.0, 0.216, 0.186], 5, F_IRON, F_SCALE_D)
	_loft(spine, "MetalScale", [[0.50, 0.14, 0.13], [0.42, 0.232, 0.170]], F_IRON_D)
	_lames(hips, "MetalScale", [0.10, 0.212, 0.182], [-0.30, 0.288, 0.256], 4, F_IRON, F_SCALE_D)
	_loft(hips, "Skirt", [[-0.20, 0.250, 0.220], [-0.44, 0.300, 0.268]], F_PINE)
	_box(spine, "Strap", Vector3(0.06, 0.60, 0.42), Vector3(0, 0.21, 0), F_LEATHER, Vector3(0, 0, 34))
	_f_belt(root, 0.226, 0.196)
	_loft(hips, "BeltLow", [[0.0, 0.235, 0.205], [-0.05, 0.246, 0.216]], F_LEATHER)
	_box(hips, "PadPouch", Vector3(0.13, 0.14, 0.08), Vector3(-0.19, -0.05, 0.14), F_LEATHER, Vector3(0, -40, 0))
	_pauldrons(root, 1.12, 3, F_IRON_L, F_IRON)
	_fur_boots(root, F_FUR, 1.12)
	_fur_cape(root, 0.0, 0.95, F_FUR, F_FUR_D)
	_fur_collar(root, Vector2(0.235, 0.155), 0.44, 0.145, F_FUR, F_FUR_D, false)
	_clasps(root, 0.178, F_IRON_L)
	_fur_shoulders(root, 1.12, F_FUR, F_FUR_D)


## 又長又厚的雙層甲片、五片肩甲，黑熊皮從兩肩拖到膝後，腰前一條骨白戰裙（霜刃槍衛）
static func armor_frost_scale(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_IRON_D, "arm_n": "MetalUpper", "fore": F_IRON_L, "fore_n": "MetalBracer", "glove": F_IRON_D, "thigh": F_MAIL, "shin": F_IRON_L, "shin_n": "MetalGreave", "boot": F_IRON_D, "w": 1.20})
	_lames(spine, "MetalScale", [0.45, 0.252, 0.180], [0.0, 0.232, 0.200], 5, F_IRON_L, F_IRON)
	_loft(spine, "MetalGorget", [[0.58, 0.13, 0.13], [0.50, 0.195, 0.165], [0.42, 0.250, 0.182]], F_IRON)
	_loft(spine, "MetalBreast", [[0.40, 0.160, 0.186], [0.30, 0.215, 0.216], [0.16, 0.170, 0.206]], F_IRON, Vector2(-1.0, 1.0))
	_lames(hips, "MetalScale", [0.10, 0.228, 0.196], [-0.42, 0.330, 0.296], 5, F_IRON_L, F_IRON)
	_loft(hips, "MetalHem", [[-0.41, 0.334, 0.300], [-0.45, 0.342, 0.308]], F_IRON_L)
	_box(hips, "SkirtFront", Vector3(0.17, 0.46, 0.03), Vector3(0, -0.20, 0.272), F_BONE, Vector3(-13, 0, 0))
	_box(hips, "SkirtMark", Vector3(0.035, 0.30, 0.035), Vector3(-0.035, -0.20, 0.276), F_IRON_D, Vector3(-13, 0, 0))
	_box(hips, "SkirtMark", Vector3(0.035, 0.30, 0.035), Vector3(0.035, -0.20, 0.276), F_IRON_D, Vector3(-13, 0, 0))
	_f_belt(root, 0.246, 0.214, F_BONE)
	_pauldrons(root, 1.26, 4, F_IRON_L, F_IRON_D)
	_fur_boots(root, F_FUR_B, 1.22)
	_fur_cape(root, -0.34, 1.08, F_FUR_B, F_FUR_BL)
	_fur_collar(root, Vector2(0.275, 0.175), 0.46, 0.175, F_FUR_BL, F_FUR_B, false)
	_clasps(root, 0.196, F_BONE)
	_fur_shoulders(root, 1.24, F_FUR_BL, F_FUR_B)


## 松綠毛布兜帽，額頭一圈陣營色布帶（林地民兵）
static func helm_wool_hood(root: Node3D) -> void:
	var head := _head_face(root, F_BEARD, 0.0)
	_loft(head, "Scarf", [[0.36, 0.02, 0.02, -0.02], [0.33, 0.09, 0.10, -0.02], [0.24, 0.146, 0.154], [0.18, 0.152, 0.158]], F_PINE)
	_loft(head, "Scarf", [[0.20, 0.150, 0.156], [0.03, 0.158, 0.162, -0.01], [-0.06, 0.215, 0.185]], F_PINE, Vector2(0.70, TAU - 0.70))
	_loft(head, "TeamBand", [[0.260, 0.142, 0.150], [0.205, 0.158, 0.164]], TEAM)
	_team_tail(head, 0.19, -0.18)


## 寬沿鐵帽、皮護頸（黑林長槍兵）
static func helm_kettle(root: Node3D) -> void:
	var head := _head_face(root, F_BEARD)
	_loft(head, "Scarf", [[0.20, 0.146, 0.152], [0.03, 0.154, 0.158, -0.01], [-0.06, 0.20, 0.175]], F_LEATHER_D, Vector2(0.72, TAU - 0.72))
	_kettle(head, F_IRON, F_IRON_D)


## 鐵帽本體：圓頂、往下斜的寬帽沿、十字鐵條、陣營色帽圈
static func _kettle(head: Node3D, c: Color, cd: Color) -> void:
	_dome(head, 0.215, 0.385, 0.154, 0.162, c)
	_loft(head, "MetalBrim", [[0.232, 0.152, 0.159], [0.165, 0.245, 0.252]], cd)
	_loft(head, "MetalBrimRim", [[0.172, 0.242, 0.249], [0.152, 0.250, 0.257]], c)
	_ball(head, "MetalKnob", Vector3(0.07, 0.05, 0.07), Vector3(0, 0.385, 0), cd)
	_box(head, "MetalComb", Vector3(0.035, 0.030, 0.13), Vector3(0, 0.372, 0), cd)
	_loft(head, "TeamBand", [[0.280, 0.149, 0.157], [0.226, 0.160, 0.168]], TEAM)


## 鑲亮鐵邊的寬沿鐵帽，鎖甲護頸包到下巴（黑林長槍重步兵）
static func helm_kettle_mail(root: Node3D) -> void:
	var head := _head_face(root, F_BEARD, 0.0)
	_f_aventail(head, 0.55, 1.05)
	_loft(head, "Mail", [[0.075, 0.150, 0.160], [-0.02, 0.165, 0.175], [-0.10, 0.225, 0.195]], F_MAIL)
	_kettle(head, F_IRON_L, F_IRON)
	for k in 8:
		var a := TAU * k / 8.0 + 0.2
		_ball(head, "MetalStud", Vector3(0.036, 0.036, 0.036), Vector3(sin(a) * 0.205, 0.205, cos(a) * 0.212), F_IRON_L)


## 高頂鐵面盔：整張鐵面具、骨白眉線，盔頂一束往後垂的骨白長鬃（霜刃槍衛）
static func helm_frost_mask(root: Node3D) -> void:
	var head := _j(root, "Head")
	_f_aventail(head, 0.40, 1.10)
	_loft(head, "MetalSkull", [[0.50, 0.018, 0.018], [0.42, 0.080, 0.086], [0.32, 0.142, 0.150], [0.20, 0.163, 0.172]], F_IRON)
	_cyl(head, "MetalSocket", 0.030, 0.040, 0.07, Vector3(0, 0.51, 0), F_IRON_L)
	for k in 5:
		_ball(head, "Hair", Vector3(0.085, 0.15, 0.10), Vector3(0, 0.55 - 0.085 * k - 0.012 * k * k * 0.5, -0.03 - 0.055 * k), F_BONE)
	_loft(head, "MetalMask", [[0.25, 0.158, 0.170], [0.10, 0.158, 0.190], [-0.05, 0.125, 0.170]], F_IRON_L, Vector2(-1.25, 1.25))
	for s in [1.0, -1.0]:
		_box(head, "Slit", Vector3(0.085, 0.040, 0.05), Vector3(0.062 * s, 0.185, 0.165), DARK, Vector3(0, 0, 8 * s))
		_box(head, "MetalBrow", Vector3(0.12, 0.030, 0.05), Vector3(0.062 * s, 0.232, 0.168), F_BONE, Vector3(0, 18 * s, 14 * s))
	_box(head, "MetalNasal", Vector3(0.036, 0.17, 0.04), Vector3(0, 0.150, 0.190), F_IRON)
	for y in [0.055, 0.015]:
		_box(head, "Breath", Vector3(0.10, 0.018, 0.03), Vector3(0, y, 0.182), DARK)
	_loft(head, "TeamBand", [[0.305, 0.146, 0.155], [0.250, 0.162, 0.171]], TEAM)
	_team_tail(head, 0.24, -0.19)


# ---------------------------------------------------------------------------
# 錘盾線
# ---------------------------------------------------------------------------
## 短袖鎖子甲、交叉寬皮帶、松綠長下襬，光露前臂的皮護腕（錘盾兵）
static func armor_strap_mail(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_PINE, "fore": F_LEATHER, "glove": F_LEATHER_D, "thigh": F_LEATHER_D, "shin": F_WOOL_D, "boot": F_LEATHER_D, "w": 1.08})
	NationPartsD._wraps(root, F_LEATHER)
	_loft(spine, "Mail", [[0.49, 0.13, 0.12], [0.42, 0.220, 0.156], [0.24, 0.228, 0.186], [0.0, 0.202, 0.174]], F_MAIL)
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.075, 0.62, 0.405), Vector3(0, 0.21, 0), F_LEATHER, Vector3(0, 0, 36 * s))
	_ball(spine, "MetalClasp", Vector3(0.13, 0.13, 0.05), Vector3(0, 0.21, 0.200), F_IRON_L)
	_loft(hips, "Skirt", [[0.02, 0.190, 0.165], [-0.42, 0.290, 0.258]], F_PINE)
	_loft(hips, "MailSkirt", [[0.03, 0.212, 0.182], [-0.21, 0.258, 0.226]], F_MAIL)
	_f_belt(root, 0.217, 0.188)
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Sleeve", [[0.05, 0.078, 0.078], [0.0, 0.110, 0.110], [-0.17, 0.104, 0.104]], F_MAIL)
	_fur_collar(root, Vector2(0.225, 0.150), 0.43, 0.130, F_FUR_D, F_FUR)
	_sash(root, 0.235)


## 深棕布面鐵甲（一排排鐵釘條）、一整塊的大鐵肩甲、鐵護腿，毛皮墊在肩甲底下（重裝錘盾兵）
static func armor_brigand_pauldron(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_MAIL, "arm_n": "MailUpper", "fore": F_IRON, "fore_n": "MetalBracer", "glove": F_IRON_D, "thigh": F_MAIL, "shin": F_IRON, "shin_n": "MetalGreave", "boot": F_IRON_D, "w": 1.18})
	_loft(spine, "Pad", [[0.50, 0.14, 0.13], [0.43, 0.240, 0.172], [0.25, 0.252, 0.214], [0.0, 0.216, 0.186]], F_LEATHER)
	for y in [0.33, 0.22, 0.11]:
		_loft(spine, "MetalBand", [[y + 0.022, 0.252, 0.206], [y - 0.022, 0.250, 0.212]], F_IRON)
	_loft(hips, "MailSkirt", [[0.02, 0.215, 0.186], [-0.40, 0.306, 0.273]], F_MAIL)
	_loft(hips, "Pad", [[0.06, 0.222, 0.192], [-0.26, 0.288, 0.256]], F_LEATHER)
	for y in [-0.08, -0.20]:
		_loft(hips, "MetalBand", [[y + 0.022, 0.262 - 0.21 * (y + 0.2), 0.230 - 0.21 * (y + 0.2)], [y - 0.022, 0.272 - 0.21 * (y + 0.2), 0.240 - 0.21 * (y + 0.2)]], F_IRON)
	_f_belt(root, 0.232, 0.202)
	_fur_collar(root, Vector2(0.265, 0.170), 0.43, 0.155, F_FUR, F_FUR_D)
	_pauldrons(root, 1.30, 2, F_IRON_L, F_IRON)
	for n in ["L", "R"]:
		var side := 1.0 if n == "L" else -1.0
		_cyl(_j(root, "Shoulder" + n), "MetalSpike", 0.0, 0.045, 0.13, Vector3(0.12 * side, 0.13, 0), F_IRON_D, Vector3(0, 0, -42 * side))
	_sash(root, 0.265)
	_fur_shoulders(root, 1.12, F_FUR, F_FUR_D)


## 四片鐵條箍起來的圓盔、護鼻，露出大鬍子（錘盾兵）
static func helm_banded(root: Node3D) -> void:
	var head := _head_face(root, F_BEARD, 1.5)
	_loft(head, "Hair", [[0.20, 0.145, 0.150, -0.01], [-0.06, 0.165, 0.158, -0.02]], F_BEARD, Vector2(1.05, TAU - 1.05))
	_dome(head, 0.195, 0.400, 0.156, 0.164, F_IRON)
	_box(head, "MetalStrip", Vector3(0.045, 0.030, 0.16), Vector3(0, 0.385, 0), F_IRON_L)
	_box(head, "MetalStrip", Vector3(0.16, 0.030, 0.045), Vector3(0, 0.383, 0), F_IRON_L)
	_box(head, "MetalNasal", Vector3(0.040, 0.15, 0.035), Vector3(0, 0.160, 0.166), F_IRON_L)
	_loft(head, "TeamBand", [[0.250, 0.153, 0.161], [0.195, 0.163, 0.171]], TEAM)
	_team_tail(head, 0.19, -0.19)


## 尖頂鐵盔，眼睛以下整片鎖甲面簾，盔沿一圈毛（重裝錘盾兵）
static func helm_mail_veil(root: Node3D) -> void:
	var head := _head_face(root, F_BEARD, 0.0)
	_f_aventail(head, 0.50, 1.10)
	_loft(head, "Mail", [[0.115, 0.152, 0.168], [0.02, 0.160, 0.185], [-0.12, 0.215, 0.205]], F_MAIL, Vector2(-1.2, 1.2))
	_loft(head, "MetalSkull", [[0.47, 0.012, 0.012], [0.40, 0.070, 0.075], [0.31, 0.135, 0.143], [0.21, 0.160, 0.168]], F_IRON_L)
	_cyl(head, "MetalSpike", 0.0, 0.028, 0.11, Vector3(0, 0.50, 0), F_IRON_D)
	_box(head, "MetalNasal", Vector3(0.040, 0.13, 0.035), Vector3(0, 0.160, 0.172), F_IRON)
	_loft(head, "TeamBand", [[0.300, 0.141, 0.149], [0.250, 0.157, 0.165]], TEAM)
	for k in 12:
		var a := TAU * k / 12.0
		_ball(head, "FurTrim", Vector3(0.085, 0.070, 0.075), Vector3(sin(a) * 0.158, 0.218 + 0.012 * (k % 2), cos(a) * 0.164), F_FUR if k % 2 == 0 else F_FUR_D)
	_team_tail(head, 0.20, -0.20)


# ---------------------------------------------------------------------------
# 弓兵線
# ---------------------------------------------------------------------------
## 粗毛布衣外面一件翻毛背心（獵弓手）
static func armor_hunter_vest(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_WOOL, "fore": F_LEATHER, "glove": SKIN.darkened(0.1), "thigh": F_LEATHER, "shin": F_LEATHER_D, "boot": F_LEATHER_D, "w": 0.95})
	_loft(spine, "Tunic", [[0.49, 0.12, 0.11], [0.41, 0.192, 0.142], [0.23, 0.196, 0.165], [0.0, 0.174, 0.150]], F_WOOL)
	_loft(spine, "FurVest", [[0.45, 0.170, 0.142], [0.38, 0.208, 0.160], [0.20, 0.216, 0.184], [-0.02, 0.200, 0.172]], F_FUR, Vector2(0.34, TAU - 0.34), 18)
	_loft(hips, "FurVest", [[0.04, 0.200, 0.172], [-0.14, 0.236, 0.206]], F_FUR, Vector2(0.40, TAU - 0.40), 18)
	_loft(hips, "Tunic", [[0.06, 0.175, 0.150], [-0.26, 0.240, 0.210]], F_WOOL)
	_loft(hips, "TunicHem", [[-0.22, 0.236, 0.206], [-0.28, 0.247, 0.217]], F_PINE)
	_f_belt(root, 0.206, 0.178)
	_sash(root, 0.215)


## 皮甲外面一件松綠短斗篷，肩上一圈毛（林地弓手）
static func armor_pine_cloak(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_PINE, "fore": F_LEATHER, "glove": F_LEATHER_D, "thigh": F_LEATHER_D, "shin": F_LEATHER, "boot": F_LEATHER_D, "w": 0.99})
	_loft(spine, "Pad", [[0.49, 0.13, 0.12], [0.42, 0.204, 0.150], [0.25, 0.210, 0.178], [0.0, 0.186, 0.160]], F_LEATHER)
	_f_studs(root, 0.192)
	_loft(hips, "Skirt", [[0.04, 0.185, 0.160], [-0.36, 0.272, 0.242]], F_PINE)
	_loft(hips, "Pad", [[0.06, 0.194, 0.168], [-0.18, 0.242, 0.212]], F_LEATHER)
	_f_belt(root, 0.200, 0.174)
	_fur_boots(root, F_FUR)
	var back := Vector2(1.55, TAU - 1.55)
	_loft(spine, "Cape", [[0.46, 0.22, 0.16], [0.18, 0.27, 0.23, -0.02], [-0.22, 0.315, 0.30, -0.06]], F_PINE, back, 16)
	_loft(spine, "CapeEdge", [[-0.19, 0.316, 0.300, -0.06], [-0.26, 0.326, 0.310, -0.065]], F_PINE_D, back, 16)
	_box(spine, "TeamSash", Vector3(0.13, 0.32, 0.03), Vector3(0, 0.0, -0.315), TEAM, Vector3(8, 0, 0))
	_fur_collar(root, Vector2(0.215, 0.145), 0.42, 0.120, F_FUR, F_FUR_D)


## 翻毛皮帽，兩側護耳（獵弓手、林地騎手）
static func helm_hide_cap(root: Node3D) -> void:
	var head := _head_face(root, F_BEARD, 0.8)
	_loft(head, "CapFur", [[0.385, 0.03, 0.03], [0.355, 0.105, 0.110], [0.27, 0.158, 0.165], [0.20, 0.166, 0.173]], F_LEATHER)
	for k in 11:
		var a := TAU * k / 11.0
		_ball(head, "FurTrim", Vector3(0.10, 0.085, 0.085), Vector3(sin(a) * 0.162, 0.215, cos(a) * 0.168), F_FUR if k % 2 == 0 else F_FUR_D)
	for s in [1.0, -1.0]:
		_ball(head, "FurFlap", Vector3(0.07, 0.20, 0.13), Vector3(0.150 * s, 0.09, -0.01), F_FUR_D)
	_loft(head, "TeamBand", [[0.318, 0.134, 0.140], [0.268, 0.163, 0.170]], TEAM)
	_team_tail(head, 0.20, -0.21)


## 松綠尖兜帽，底下一圈毛（林地弓手）
static func helm_pine_hood(root: Node3D) -> void:
	var head := _head_face(root, F_BEARD, 0.0)
	_loft(head, "Scarf", [[0.40, 0.015, 0.015, -0.09], [0.36, 0.08, 0.09, -0.05], [0.26, 0.150, 0.160, -0.01], [0.19, 0.162, 0.170]], F_PINE)
	_loft(head, "Scarf", [[0.22, 0.158, 0.168], [0.04, 0.168, 0.172, -0.01], [-0.06, 0.225, 0.190]], F_PINE, Vector2(0.62, TAU - 0.62))
	_loft(head, "Scarf", [[0.07, 0.140, 0.150], [-0.05, 0.165, 0.170]], F_LEATHER_D, Vector2(-1.2, 1.2))
	_loft(head, "TeamBand", [[0.275, 0.148, 0.156, -0.01], [0.225, 0.164, 0.172]], TEAM)
	_team_tail(head, 0.19, -0.19)


static func quiver_hide(root: Node3D) -> void:
	_quiver(root, F_LEATHER, 0.44, F_BONE)


# ---------------------------------------------------------------------------
# 騎兵線：下襬都只到大腿，騎馬時不會插進馬背
# ---------------------------------------------------------------------------
## 粗毛布衣、皮背心、毛領（林地騎手）
static func armor_rider_wool(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_PINE, "fore": F_LEATHER, "glove": F_LEATHER_D, "thigh": F_WOOL_D, "shin": F_LEATHER, "boot": F_LEATHER_D, "w": 0.97})
	_loft(spine, "Tunic", [[0.49, 0.12, 0.11], [0.41, 0.196, 0.144], [0.23, 0.200, 0.166], [0.0, 0.176, 0.152]], F_PINE)
	_loft(spine, "PadVest", [[0.44, 0.176, 0.146], [0.25, 0.210, 0.178], [0.0, 0.188, 0.162]], F_LEATHER, Vector2(0.30, TAU - 0.30), 18)
	_loft(hips, "Tunic", [[0.06, 0.178, 0.153], [-0.24, 0.246, 0.216]], F_PINE)
	_loft(hips, "TunicHem", [[-0.20, 0.241, 0.211], [-0.26, 0.252, 0.222]], F_WOOL)
	_f_belt(root, 0.196, 0.170)
	_fur_collar(root, Vector2(0.195, 0.135), 0.41, 0.105, F_FUR, F_FUR_D)
	_sash(root, 0.210)


## 釘鐵釘的深棕皮甲、鎖甲袖與裙、厚毛皮肩（披甲騎兵，照概念圖）
static func armor_rider_studded(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_MAIL, "arm_n": "MailUpper", "fore": F_LEATHER, "glove": F_LEATHER_D, "thigh": F_LEATHER_D, "shin": F_LEATHER, "boot": F_LEATHER_D, "w": 1.05})
	_loft(spine, "Pad", [[0.49, 0.13, 0.12], [0.42, 0.216, 0.156], [0.25, 0.224, 0.190], [0.0, 0.196, 0.170]], F_LEATHER)
	_f_studs(root, 0.204)
	_loft(hips, "MailSkirt", [[0.03, 0.195, 0.168], [-0.26, 0.262, 0.230]], F_MAIL)
	_loft(hips, "Pad", [[0.06, 0.202, 0.174], [-0.13, 0.244, 0.214]], F_LEATHER)
	_f_belt(root, 0.210, 0.182)
	_fur_boots(root, F_FUR)
	_fur_cape(root, 0.04, 0.92, F_FUR, F_FUR_D)
	_fur_collar(root, Vector2(0.235, 0.155), 0.43, 0.155, F_FUR, F_FUR_D, false)
	_clasps(root, 0.170, F_IRON_L)
	_fur_shoulders(root, 1.08, F_FUR, F_FUR_D)


## 鐵甲片上衣、三片肩甲、鐵護臂護腿，毛披風（黑林甲騎）
static func armor_rider_scale(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_MAIL, "arm_n": "MailUpper", "fore": F_IRON, "fore_n": "MetalBracer", "glove": F_IRON_D, "thigh": F_MAIL, "shin": F_IRON, "shin_n": "MetalGreave", "boot": F_IRON_D, "w": 1.10})
	_loft(spine, "MetalScale", [[0.50, 0.14, 0.13], [0.42, 0.228, 0.168]], F_IRON_D)
	_lames(spine, "MetalScale", [0.44, 0.228, 0.166], [0.0, 0.210, 0.182], 5, F_IRON, F_SCALE_D)
	_lames(hips, "MetalScale", [0.10, 0.208, 0.180], [-0.20, 0.270, 0.238], 3, F_IRON, F_SCALE_D)
	_loft(hips, "Skirt", [[-0.10, 0.230, 0.200], [-0.28, 0.276, 0.244]], F_PINE)
	_f_belt(root, 0.222, 0.194, F_COPPER)
	_pauldrons(root, 1.14, 3, F_IRON_L, F_IRON)
	_fur_cape(root, -0.04, 1.0, F_FUR, F_FUR_D)
	_fur_collar(root, Vector2(0.245, 0.160), 0.45, 0.160, F_FUR, F_FUR_D, false)
	_clasps(root, 0.178, F_COPPER)
	_fur_shoulders(root, 1.16, F_FUR, F_FUR_D)


## 發黑的胸甲鑲銅邊、五片大肩甲、甲片裙，一整張黑熊皮從兩肩披到馬背（鐵角重騎）
static func armor_ironhorn(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": F_IRON_D, "arm_n": "MetalUpper", "fore": F_IRON_L, "fore_n": "MetalBracer", "glove": F_IRON_D, "thigh": F_MAIL, "shin": F_IRON_L, "shin_n": "MetalGreave", "boot": F_IRON_D, "w": 1.18})
	_loft(spine, "MetalCuirass", [[0.50, 0.14, 0.13], [0.44, 0.250, 0.176], [0.27, 0.260, 0.226], [0.09, 0.212, 0.184], [0.0, 0.224, 0.192]], F_IRON)
	_box(spine, "MetalKeel", Vector3(0.045, 0.32, 0.04), Vector3(0, 0.22, 0.218), F_COPPER, Vector3(-4, 0, 0))
	for s in [1.0, -1.0]:
		_box(spine, "MetalKeel", Vector3(0.040, 0.20, 0.035), Vector3(0.075 * s, 0.29, 0.205), F_COPPER, Vector3(-6, 0, -44 * s))
	_lames(hips, "MetalScale", [0.10, 0.228, 0.196], [-0.24, 0.300, 0.268], 4, F_IRON, F_SCALE_D)
	_loft(hips, "MetalHem", [[-0.225, 0.304, 0.272], [-0.265, 0.312, 0.280]], F_COPPER)
	_f_belt(root, 0.240, 0.208, F_COPPER)
	_pauldrons(root, 1.28, 4, F_IRON_L, F_IRON_D, F_COPPER)
	_loft(spine, "MetalGorget", [[0.57, 0.13, 0.13], [0.50, 0.190, 0.162]], F_IRON_L)
	_fur_cape(root, -0.18, 1.16, F_FUR_D, F_FUR)
	_fur_collar(root, Vector2(0.285, 0.180), 0.47, 0.185, F_FUR, F_FUR_D, false)
	_clasps(root, 0.196, F_COPPER)
	_fur_shoulders(root, 1.32, F_FUR, F_FUR_D)


## 圓盔加眼眶護面，鎖甲護頸，下巴露鬍子（披甲騎兵，照概念圖）
static func helm_spectacle_mail(root: Node3D) -> void:
	var head := _head_face(root, F_BEARD, 1.1)
	_f_aventail(head, 0.62)
	_dome(head, 0.195, 0.415, 0.157, 0.165, F_IRON_L)
	_box(head, "MetalComb", Vector3(0.030, 0.035, 0.13), Vector3(0, 0.408, 0), F_IRON_D)
	_loft(head, "MetalGoggles", [[0.225, 0.157, 0.169], [0.105, 0.155, 0.172]], F_IRON, Vector2(-1.15, 1.15), 10)
	for s in [1.0, -1.0]:
		_ball(head, "Slit", Vector3(0.080, 0.058, 0.05), Vector3(0.060 * s, 0.165, 0.150), DARK)
	_box(head, "MetalNasal", Vector3(0.036, 0.12, 0.035), Vector3(0, 0.140, 0.176), F_IRON_L)
	_loft(head, "TeamBand", [[0.292, 0.144, 0.152], [0.240, 0.160, 0.168]], TEAM)
	_team_tail(head, 0.22, -0.19)


## 整張鐵面具的高圓盔，額前銅眉，一束盔纓（黑林甲騎）
static func helm_masked_dome(root: Node3D) -> void:
	var head := _j(root, "Head")
	_f_aventail(head, 0.45, 1.06)
	_loft(head, "MetalSkull", [[0.455, 0.015, 0.015], [0.40, 0.085, 0.090], [0.31, 0.140, 0.148], [0.19, 0.162, 0.170]], F_IRON)
	_loft(head, "MetalMask", [[0.235, 0.159, 0.170], [0.09, 0.156, 0.184], [-0.04, 0.122, 0.166]], F_IRON_L, Vector2(-1.2, 1.2))
	for s in [1.0, -1.0]:
		_ball(head, "Slit", Vector3(0.082, 0.050, 0.05), Vector3(0.062 * s, 0.170, 0.158), DARK)
		_box(head, "MetalBrow", Vector3(0.115, 0.034, 0.045), Vector3(0.060 * s, 0.218, 0.166), F_COPPER, Vector3(0, 18 * s, -10 * s))
	_box(head, "Breath", Vector3(0.10, 0.024, 0.03), Vector3(0, 0.035, 0.176), DARK)
	for k in 4:
		_ball(head, "TeamPlume", Vector3(0.09, 0.16, 0.13), Vector3(0, 0.47 - 0.07 * k, -0.03 - 0.075 * k), TEAM)


## 眼縫全罩盔、銅鼻脊，兩側一對往後往上彎的大鐵角（鐵角重騎）
static func helm_ironhorn(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalHelm", [[0.24, 0.162, 0.172], [0.05, 0.162, 0.174], [-0.07, 0.150, 0.160]], F_IRON)
	_dome(head, 0.23, 0.425, 0.162, 0.172, F_IRON_L)
	_loft(head, "MetalVisor", [[0.25, 0.160, 0.178], [0.08, 0.166, 0.216], [-0.06, 0.148, 0.172]], F_IRON_L, Vector2(-1.2, 1.2), 10)
	_box(head, "MetalRidge", Vector3(0.036, 0.24, 0.04), Vector3(0, 0.070, 0.208), F_COPPER)
	_box(head, "Slit", Vector3(0.22, 0.042, 0.05), Vector3(0, 0.195, 0.176), DARK)
	_loft(head, "MetalBrow", [[0.268, 0.159, 0.170], [0.228, 0.166, 0.180]], F_COPPER)
	for s in [1.0, -1.0]:
		_cyl(head, "MetalHornBase", 0.058, 0.066, 0.06, Vector3(0.165 * s, 0.275, -0.01), F_COPPER, Vector3(0, 0, -78 * s))
		_horn(head, "MetalHorn", Vector3(0.18 * s, 0.280, -0.01),
			[Vector3(1.0 * s, 0.15, -0.15), Vector3(0.75 * s, 0.75, -0.30), Vector3(0.25 * s, 1.0, -0.30), Vector3(-0.15 * s, 1.0, 0.0)], 0.085, 0.056, F_IRON_L, F_BONE)
	_loft(head, "MetalGorget", [[-0.03, 0.158, 0.168], [-0.11, 0.215, 0.190]], F_IRON_D)
	for k in 5:
		_ball(head, "TeamPlume", Vector3(0.10, 0.17, 0.14), Vector3(0, 0.45 - 0.075 * k, -0.07 - 0.060 * k), TEAM)


# ---------------------------------------------------------------------------
# 盾：步兵長圓盾、騎兵圓盾（都不用 E、A 國的尖底盾）
# ---------------------------------------------------------------------------
## 直木板拼的圓盾面。planks = 板縫數
static func _planks(mt: Node3D, hw: float, hh: float, n: int, x: float) -> void:
	for k in n:
		var y := lerpf(-hw, hw, (k + 1.0) / (n + 1.0))
		var h := 2.0 * hh * sqrt(maxf(1.0 - y * y / (hw * hw), 0.0))
		_box(mt, "Strap", Vector3(0.02, 0.018, h * 0.92), Vector3(x, y, 0), F_LEATHER_D)


static func _boss(mt: Node3D, r: float, x: float, c: Color) -> void:
	_slab(mt, "MetalBoss", _oval(r, r), c, "shield", x, 0.07)


## 小圓木盾，只有生皮邊（林地民兵）
static func shield_plank_round(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.29, 0.29)
	_slab(mt, "Back", _scaled(o, 0.94), WOOD.darkened(0.5), "shield", 0.015, 0.02)
	_slab(mt, "Strap", o, F_LEATHER_D, "shield", 0.03, 0.03)
	_slab(mt, "Haft", _scaled(o, 0.88), WOOD.darkened(0.30), "shield", 0.045, 0.03)
	_planks(mt, 0.25, 0.25, 3, 0.074)
	_box(mt, "TeamBand", Vector3(0.025, 0.40, 0.09), Vector3(0.080, 0, 0.13), TEAM)
	_boss(mt, 0.075, 0.075, F_IRON_D)


## 長圓木盾：松綠底、鐵邊、鐵圓心（黑林長槍兵）
static func shield_plank_long(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.30, 0.47, -0.04)
	_slab(mt, "Back", _scaled(o, 0.94), WOOD.darkened(0.5), "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, F_IRON_D, "shield", 0.03, 0.04)
	_slab(mt, "Haft", _scaled(o, 0.88), F_PINE, "shield", 0.045, 0.04)
	_planks(mt, 0.26, 0.40, 3, 0.080)
	_box(mt, "MetalStrip", Vector3(0.022, 0.50, 0.045), Vector3(0.082, 0, -0.04), F_IRON)
	_box(mt, "TeamBand", Vector3(0.025, 0.45, 0.10), Vector3(0.088, 0, 0.20), TEAM)
	_boss(mt, 0.095, 0.082, F_IRON_L)


## 大圓盾：深棕皮面、寬鐵邊、四道鐵條、外圈鐵釘（錘盾兵）
static func shield_round_iron(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.38, 0.38, -0.02)
	_slab(mt, "Back", _scaled(o, 0.94), WOOD.darkened(0.5), "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, F_IRON, "shield", 0.03, 0.04)
	_slab(mt, "Pad", _scaled(o, 0.84), F_LEATHER, "shield", 0.045, 0.045)
	for a in [45.0, -45.0]:
		_box(mt, "MetalStrip", Vector3(0.022, 0.62, 0.05), Vector3(0.082, 0, -0.02), F_IRON, Vector3(a, 0, 0))
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		_ball(mt, "MetalStud", Vector3(0.05, 0.05, 0.05), Vector3(0.055, cos(a) * 0.345, sin(a) * 0.345 - 0.02), F_IRON_L)
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.10), Vector3(0.092, 0, 0.19), TEAM)
	_boss(mt, 0.105, 0.088, F_IRON_L)


## 盾面的一對鐵角圖案：中間往兩側上彎（這一群的標記）
static func _horn_mark(mt: Node3D, x: float, z: float, s: float, c: Color) -> void:
	for sy in [1.0, -1.0]:
		for q in [[0.055, 0.0, 0.13, 10.0], [0.140, 0.055, 0.13, 50.0], [0.170, 0.150, 0.12, 95.0]]:
			_box(mt, "MetalHornMark", Vector3(0.024, q[2] * s, 0.055 * s), Vector3(x, q[0] * s * sy, z + q[1] * s), c, Vector3(q[3] * sy, 0, 0))


## 高大的包鐵木盾：上緣平、下緣圓，鐵條格與鐵角標記（重裝錘盾兵）
static func shield_horn_wall(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.31, 0.40], [0.31, 0.40], [0.33, 0.10], [0.31, -0.24], [0.20, -0.48], [0.0, -0.57], [-0.20, -0.48], [-0.31, -0.24], [-0.33, 0.10]]
	_slab(mt, "Back", _scaled(o, 0.94), WOOD.darkened(0.5), "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, F_IRON_L, "shield", 0.03, 0.05)
	_slab(mt, "MetalPlateFace", _scaled(o, 0.88), F_IRON_D, "shield", 0.045, 0.05)
	_box(mt, "MetalStrip", Vector3(0.022, 0.56, 0.05), Vector3(0.088, 0, -0.33), F_IRON)
	_horn_mark(mt, 0.098, -0.12, 1.15, F_IRON_L)
	_boss(mt, 0.080, 0.092, F_IRON_L)
	_box(mt, "TeamBand", Vector3(0.025, 0.54, 0.11), Vector3(0.090, 0, 0.27), TEAM)


## 小圓皮盾（林地騎手）
static func shield_cav_hide(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.25, 0.25)
	_slab(mt, "Back", _scaled(o, 0.94), WOOD.darkened(0.5), "shield", 0.015, 0.02)
	_slab(mt, "Pad", o, F_LEATHER_D, "shield", 0.03, 0.03)
	_slab(mt, "PadFace", _scaled(o, 0.84), F_LEATHER, "shield", 0.045, 0.03)
	_box(mt, "TeamBand", Vector3(0.025, 0.34, 0.09), Vector3(0.078, 0, 0.11), TEAM)
	_boss(mt, 0.065, 0.075, F_IRON)


## 圓盾：黑鐵面、鐵邊、一圈鐵釘、大圓心（披甲騎兵，照概念圖）
static func shield_cav_boss(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.33, 0.33)
	_slab(mt, "Back", _scaled(o, 0.94), WOOD.darkened(0.5), "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, F_IRON_L, "shield", 0.03, 0.04)
	_slab(mt, "Haft", _scaled(o, 0.87), WOOD.darkened(0.55), "shield", 0.045, 0.045)
	for k in 8:
		var a := TAU * k / 8.0
		_ball(mt, "MetalStud", Vector3(0.05, 0.045, 0.045), Vector3(0.072, cos(a) * 0.225, sin(a) * 0.225), F_IRON_L)
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.10), Vector3(0.090, 0, 0.155), TEAM)
	_slab(mt, "MetalBossRing", _oval(0.125, 0.125), F_IRON_D, "shield", 0.086, 0.02)
	_boss(mt, 0.090, 0.096, F_IRON_L)


## 大圓盾：松綠皮面、雙層鐵圈、銅圓心（黑林甲騎）
static func shield_cav_ringed(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.38, 0.38, -0.02)
	_slab(mt, "Back", _scaled(o, 0.94), WOOD.darkened(0.5), "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, F_IRON_L, "shield", 0.03, 0.04)
	_slab(mt, "Pad", _scaled(o, 0.86), F_PINE, "shield", 0.045, 0.045)
	_slab(mt, "MetalRing", _scaled(o, 0.52), F_IRON, "shield", 0.082, 0.015)
	_horn_mark(mt, 0.100, -0.06, 1.05, F_IRON_L)
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.10), Vector3(0.092, 0, 0.215), TEAM)
	_boss(mt, 0.080, 0.098, F_COPPER)


## 黑鐵圓盾：銅邊、銅鐵角標記、中央長刺（鐵角重騎）
static func shield_cav_horn(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.41, 0.41, -0.03)
	_slab(mt, "Back", _scaled(o, 0.94), F_LEATHER_D, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, F_COPPER, "shield", 0.03, 0.05)
	_slab(mt, "MetalPlateFace", _scaled(o, 0.88), F_IRON_D, "shield", 0.045, 0.05)
	_slab(mt, "MetalRing", _scaled(o, 0.62), F_IRON, "shield", 0.085, 0.015)
	_horn_mark(mt, 0.106, -0.08, 1.35, F_COPPER)
	_box(mt, "TeamBand", Vector3(0.025, 0.42, 0.10), Vector3(0.096, 0, 0.245), TEAM)
	_boss(mt, 0.085, 0.100, F_IRON_L)
	_cyl(mt, "MetalBossSpike", 0.0, 0.050, 0.16, Vector3(0.22, 0, -0.03), F_IRON_L, Vector3(0, 0, -90))


# ---------------------------------------------------------------------------
# 武器：柄長與握法跟通用兵器一樣
# ---------------------------------------------------------------------------
## 槍桿＋槍頭。head = 槍頭半寬，lug = 槍頭底下的橫耳長度（0 = 沒有）；pre = 圖層名字開頭（騎槍用 Lance__）
static func _f_spear(root: Node3D, pre: String, shaft: Color, r: float, head: float, lug: float) -> Node3D:
	var w := _j(root, "WeaponMount")
	_cyl(w, pre + "Haft", r * 0.85, r, 2.1, Vector3(0, 0.55, 0), shaft)
	_cyl(w, pre + "MetalCollar", r + 0.010, r + 0.014, 0.12, Vector3(0, 1.52, 0), F_IRON)
	_slab(w, pre + "MetalBlade", [[-0.022, 1.56], [0.022, 1.56], [head, 1.66], [0.0, 1.94], [-head, 1.66]], BLADE, "blade", 0.0, 0.020)
	if lug > 0.0:
		for s in [1.0, -1.0]:
			_slab(w, pre + "MetalLug", [[0.015 * s, 1.50], [0.015 * s, 1.57], [lug * s, 1.60], [lug * 0.75 * s, 1.52]], BLADE, "blade", 0.0, 0.016)
	return w


static func weapon_boar_spear(root: Node3D) -> void:
	_f_spear(root, "Spear__", WOOD.darkened(0.20), 0.025, 0.045, 0.0)


static func weapon_iron_spear(root: Node3D) -> void:
	_f_spear(root, "Spear__", WOOD.darkened(0.42), 0.027, 0.055, 0.0)


## 雙手長槍：寬刃、兩側鐵耳、桿尾鐵套（黑林長槍重步兵，照概念圖）
static func weapon_pike(root: Node3D) -> void:
	var w := _f_spear(root, "Spear__", WOOD.darkened(0.50), 0.032, 0.068, 0.115)
	_cyl(w, "Spear__MetalButt", 0.040, 0.012, 0.16, Vector3(0, -0.54, 0), F_IRON_L)
	_cyl(w, "Spear__Wrap", 0.038, 0.038, 0.24, Vector3(0, 0.08, 0), F_LEATHER)


## 霜刃槍：槍頭是兩片並排的長刃，底下纏一圈黑毛（霜刃槍衛）
static func weapon_twin_pike(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Spear__Haft", 0.030, 0.034, 2.0, Vector3(0, 0.50, 0), F_IRON_D)
	_cyl(w, "Spear__MetalButt", 0.042, 0.010, 0.20, Vector3(0, -0.55, 0), F_BONE)
	_cyl(w, "Spear__Wrap", 0.040, 0.040, 0.26, Vector3(0, 0.08, 0), F_LEATHER_D)
	_box(w, "Spear__MetalCollar", Vector3(0.17, 0.07, 0.06), Vector3(0, 1.50, 0), F_IRON_L)
	for k in 5:
		var a := TAU * k / 5.0
		_ball(w, "Spear__FurTuft", Vector3(0.09, 0.15, 0.09), Vector3(sin(a) * 0.05, 1.40, cos(a) * 0.05), F_FUR_BL if k % 2 == 0 else F_FUR_B)
	for s in [1.0, -1.0]:
		_slab(w, "Spear__MetalBlade", [[0.020 * s, 1.53], [0.082 * s, 1.53], [0.100 * s, 1.72], [0.050 * s, 2.00], [0.022 * s, 1.78]], Color(0.84, 0.88, 0.92), "blade", 0.0, 0.018)


static func _mace(root: Node3D, haft: Color) -> Node3D:
	var w := _j(root, "WeaponMount")
	_cyl(w, "MaceHL__Haft", 0.024, 0.026, 0.95, Vector3(0, 0.36, 0), haft)
	_cyl(w, "MaceHL__Wrap", 0.032, 0.032, 0.18, Vector3(0, -0.02, 0), F_LEATHER_D)
	return w


## 釘頭木錘：鐵箍圓錘頭加短釘（錘盾兵）
static func weapon_knob_mace(root: Node3D) -> void:
	var w := _mace(root, WOOD.darkened(0.40))
	_ball(w, "MaceHL__MetalHead", Vector3(0.17, 0.19, 0.17), Vector3(0, 0.82, 0), F_IRON)
	for k in 6:
		var a := TAU * k / 6.0
		_box(w, "MaceHL__MetalStud", Vector3(0.045, 0.045, 0.045), Vector3(sin(a) * 0.088, 0.82 + 0.03 * (k % 2 * 2 - 1), cos(a) * 0.088), F_IRON_L, Vector3(45, rad_to_deg(a), 0))


## 六片翼的鐵錘（重裝錘盾兵）
static func weapon_flanged_mace(root: Node3D) -> void:
	var w := _mace(root, F_IRON_D)
	_flanges(w, "MaceHL__", 0.82, 0.115, 0.26, F_IRON_L)


static func _flanges(w: Node3D, pre: String, y: float, r: float, h: float, c: Color) -> void:
	_cyl(w, pre + "MetalCore", 0.045, 0.045, h, Vector3(0, y, 0), F_IRON_D)
	for k in 6:
		_box(w, pre + "MetalFlange", Vector3(0.022, h * 0.86, r * 2.0), Vector3(0, y, 0), c, Vector3(0, 30.0 * k, 0))
	_cyl(w, pre + "MetalTip", 0.0, 0.035, 0.09, Vector3(0, y + h * 0.60, 0), c)


## 鐵角錘：錘頭兩側伸出一對彎角、銅箍（鐵角重騎）。馬上用長柄（MaceHL__）、落馬後用短柄（MaceHS__，見 TroopTree.FOOT_OF）
static func weapon_horn_mace(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	for q in [["MaceHL__", 0.82], ["MaceHS__", 0.50]]:
		var y: float = q[1]
		_cyl(w, q[0] + "Haft", 0.024, 0.026, y + 0.13, Vector3(0, (y - 0.11) * 0.5, 0), F_IRON_D)
		_cyl(w, q[0] + "Wrap", 0.032, 0.032, 0.18, Vector3(0, -0.02, 0), F_LEATHER_D)
		_flanges(w, q[0], y, 0.095, 0.22, F_IRON_L)
		for dy in [-0.14, 0.14]:
			_cyl(w, q[0] + "MetalRing", 0.055, 0.055, 0.04, Vector3(0, y + dy, 0), F_COPPER)
		for s in [1.0, -1.0]:
			_horn(w, q[0] + "MetalHorn", Vector3(0.06 * s, y - 0.02, 0), [Vector3(1.0 * s, 0.1, 0), Vector3(0.6 * s, 0.9, 0), Vector3(-0.1 * s, 1.0, 0)], 0.075, 0.042, F_COPPER, F_BONE)


## 獵刀（獵弓手的短刀）
static func weapon_hunting_knife(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.021, 0.021, 0.15, Vector3(0, -0.02, 0), F_BONE)
	_slab(w, "MetalBlade", [[-0.028, 0.06], [0.034, 0.06], [0.036, 0.36], [-0.020, 0.48]], BLADE.darkened(0.08), "blade", 0.0, 0.012)


## 素鐵劍（林地騎手）
static func weapon_plain_sword(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.021, 0.021, 0.17, Vector3(0, -0.02, 0), F_LEATHER)
	_box(w, "MetalGuard", Vector3(0.18, 0.04, 0.05), Vector3(0, 0.08, 0), F_IRON_D)
	_ball(w, "MetalPommel", Vector3(0.08, 0.07, 0.05), Vector3(0, -0.12, 0), F_IRON_D)
	_slab(w, "MetalBlade", [[-0.042, 0.09], [0.042, 0.09], [0.034, 0.78], [0.0, 0.90], [-0.034, 0.78]], BLADE.darkened(0.12), "blade", 0.0, 0.012)


## 騎兵戰斧：下緣往下勾的寬刃、背後短釘（披甲騎兵、黑林甲騎）
static func weapon_rider_axe(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeHL__Haft", 0.023, 0.026, 0.96, Vector3(0, 0.37, 0), WOOD.darkened(0.45))
	_cyl(w, "AxeHL__Wrap", 0.032, 0.032, 0.18, Vector3(0, -0.02, 0), F_LEATHER_D)
	_box(w, "AxeHL__MetalCheek", Vector3(0.09, 0.13, 0.055), Vector3(0.01, 0.75, 0), F_IRON)
	_slab(w, "AxeHL__MetalBlade", [[0.03, 0.80], [0.19, 0.93], [0.25, 0.76], [0.21, 0.52], [0.13, 0.62], [0.03, 0.69]], BLADE, "blade", 0.0, 0.016)
	_slab(w, "AxeHL__MetalSpike", [[-0.03, 0.79], [-0.14, 0.75], [-0.03, 0.71]], F_IRON_L, "blade", 0.0, 0.016)


## 葉形槍頭的騎槍，槍頭下綁一束毛（披甲騎兵，照概念圖）
static func lance_leaf(root: Node3D) -> void:
	var w := _f_spear(root, "Lance__", WOOD.darkened(0.42), 0.030, 0.062, 0.0)
	for k in 3:
		_ball(w, "Lance__FurTuft", Vector3(0.10, 0.17, 0.10), Vector3(0.02 * (k - 1), 1.42 - 0.04 * k, 0), F_FUR if k % 2 == 0 else F_FUR_D)


## 帶鐵耳的重騎槍、一條松綠破旗（黑林甲騎）
static func lance_hooked(root: Node3D) -> void:
	var w := _f_spear(root, "Lance__", WOOD.darkened(0.52), 0.036, 0.066, 0.105)
	_cyl(w, "Lance__MetalVamplate", 0.040, 0.095, 0.10, Vector3(0, 0.17, 0), F_IRON)
	_box(w, "Lance__PennonCloth", Vector3(0.22, 0.13, 0.014), Vector3(0.13, 1.40, 0), F_PINE)
	_box(w, "Lance__PennonCloth", Vector3(0.12, 0.06, 0.014), Vector3(0.29, 1.43, 0), F_PINE)


## 黑鐵重騎槍：銅箍、喇叭形護手、破黑旗（鐵角重騎，照概念圖）
static func lance_ironhorn(root: Node3D) -> void:
	var w := _f_spear(root, "Lance__", F_IRON_D, 0.040, 0.072, 0.120)
	_cyl(w, "Lance__MetalVamplate", 0.045, 0.125, 0.14, Vector3(0, 0.17, 0), F_COPPER)
	for y in [0.55, 0.95, 1.30]:
		_cyl(w, "Lance__MetalRing", 0.044, 0.046, 0.06, Vector3(0, y, 0), F_COPPER)
	_box(w, "Lance__PennonCloth", Vector3(0.24, 0.17, 0.014), Vector3(0.145, 1.42, 0), F_FUR_B)
	_box(w, "Lance__PennonCloth", Vector3(0.15, 0.06, 0.014), Vector3(0.33, 1.47, 0), F_FUR_B, Vector3(0, 0, -8))
	_box(w, "Lance__PennonCloth", Vector3(0.10, 0.05, 0.014), Vector3(0.30, 1.37, 0), F_FUR_B, Vector3(0, 0, 10))
