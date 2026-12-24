class_name NationPartsN
extends TribeParts
## 蒼原遊牧的裝備零件（概念圖 Leo 2026-12-23）：短袍、皮革、尖頂帽盔、騎弓；全員騎馬，下襬都只到大腿。
## 底色是土黃與皮褐，青灰只當點綴；越高階甲片越多、越黑。

const SETS := {
	"n_herder": ["armor_felt_robe", "helm_felt_cone", "quiver_plain", "weapon_steppe_knife"],
	# 騎射線
	"n_horse_archer": ["armor_quilted_robe", "helm_fur_point", "quiver_bark", "weapon_saber"],
	"n_swift": ["armor_leather_scale", "helm_leather_point", "quiver_teal", "weapon_saber"],
	"n_heavy_archer": ["armor_iron_archer", "helm_iron_point", "quiver_bark"],
	"n_darkmane": ["armor_darkmane", "helm_darkmane", "quiver_black"],
	"n_hawkeye": ["armor_hawkeye", "helm_hawk", "quiver_hawk", "weapon_saber_brass"],
	# 槍騎線
	"n_lancer": ["armor_hide_lancer", "helm_banded_cap", "shield_hide", "weapon_saber", "lance_steppe"],
	"n_heavy_lancer": ["armor_iron_lancer", "helm_mail_cone", "shield_bossed", "weapon_saber_brass", "lance_pennon"],
}
## 沿用通用兵器的兵種 → 保留哪些名字開頭的零件
const KEEP_PARTS := {
	"n_herder": ["Bow_"], "n_horse_archer": ["Bow_"], "n_swift": ["Bow_"], "n_hawkeye": ["Bow_"],
	"n_heavy_archer": ["Bow_", "MaceHL_", "MaceHS_"], "n_darkmane": ["Bow_", "MaceHL_", "MaceHS_"],
}

const FELT := Color(0.44, 0.36, 0.24)        # 土黃的毛氈
const FELT_D := Color(0.28, 0.225, 0.155)
const KHAKI := Color(0.33, 0.31, 0.19)
const TEAL := Color(0.15, 0.27, 0.28)        # 青灰：只當點綴
const PELT := Color(0.48, 0.40, 0.29)
const PELT_D := Color(0.23, 0.175, 0.125)
const PELT_B := Color(0.135, 0.115, 0.105)   # 玄鬃的黑褐毛
const N_BLACK := Color(0.125, 0.125, 0.145)
const N_BLACK_L := Color(0.20, 0.20, 0.225)


## 交領：左襟壓右襟的一道深色斜邊
static func _lapel(spine: Node3D, c: Color, z := 0.176) -> void:
	_box(spine, "Tabard", Vector3(0.05, 0.36, 0.02), Vector3(0.015, 0.30, z), c, Vector3(-6, 0, -26))


## 舊羊皮短袍（牧民騎手）
static func armor_felt_robe(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": FELT, "fore": FELT_D, "fore_n": "Wrap", "glove": SKIN, "thigh": FELT_D, "shin": LEATHER, "shin_n": "Wrap", "boot": LEATHER_D, "w": 0.95})
	_torso(spine, "Coat", FELT)
	_lapel(spine, FELT_D)
	_skirt(hips, "Coat", FELT, -0.24, 0.245)
	_belt(hips, LEATHER_D, 0.193)
	_sash(root, 0.20)


## 土黃絎縫袍、斜背皮帶、腰包（草原騎射手；概念圖左）
static func armor_quilted_robe(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": FELT, "fore": LEATHER, "glove": LEATHER_D, "thigh": KHAKI.darkened(0.25), "shin": LEATHER, "boot": LEATHER_D, "w": 1.0})
	_torso(spine, "Coat", FELT, 1.03)
	for y in [0.33, 0.24, 0.15, 0.06]:
		_loft(spine, "Coat", [[y, 0.211, 0.177], [y - 0.022, 0.210, 0.176]], FELT_D)
	_strap(spine, LEATHER_D, 38.0, 0.190)
	_skirt(hips, "Coat", KHAKI, -0.25, 0.255, FELT_D)
	_belt(hips, LEATHER, 0.200, STEEL_D)
	_box(hips, "Pad", Vector3(0.12, 0.12, 0.07), Vector3(0.14, -0.01, 0.17), LEATHER_D)
	_sash(root, 0.21)


## 皮甲片背心、青灰袖袍（疾風騎射手）
static func armor_leather_scale(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": TEAL, "fore": LEATHER, "glove": LEATHER_D, "thigh": FELT_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.0})
	_lames(spine, "Pad", [0.45, 0.185, 0.142], [0.0, 0.206, 0.172], 5, LEATHER, LEATHER_D)
	_skirt(hips, "Coat", TEAL, -0.25, 0.255, FELT)
	_belt(hips, FELT, 0.210, BRASS)
	_fur_ring(spine, 10, Vector2(0.17, 0.125), 0.485, 0.125, PELT, PELT_D)
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "Pad", Vector3(0.24, 0.18, 0.25), Vector3(0, 0.03, 0), LEATHER)
	_boot_fur(root, PELT_D, 0.03)
	_sash(root, 0.215)


## 鐵甲片長背心、鐵袖、皮褐袍（重裝騎射手）
static func armor_iron_archer(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": KHAKI, "fore": LEATHER_D, "fore_n": "Bracer", "glove": LEATHER_D, "thigh": FELT_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.06})
	_lames(spine, "MetalScale", [0.45, 0.19, 0.147], [0.0, 0.216, 0.180], 6, IRON, IRON_D)
	_skirt(hips, "Coat", KHAKI, -0.27, 0.268, LEATHER_D)
	_belt(hips, LEATHER, 0.222, STEEL_D)
	_sleeves(root, "MetalSleeve", IRON, IRON_D, 3)
	_tassets(root, "MetalTasset", IRON_D, IRON, 2, -0.24)
	_strap(spine, LEATHER_D, 36.0, 0.196)
	_loft(spine, "Pelt", [[0.54, 0.12, 0.11], [0.47, 0.205, 0.155], [0.42, 0.20, 0.15]], PELT_D)
	_sash(root, 0.225)


## 烏黑札甲、大毛領護肩、鐵臂甲、長甲裙滾毛邊（玄鬃甲射；概念圖右）
static func armor_darkmane(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": N_BLACK, "arm_n": "MailUpper", "fore": N_BLACK_L, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": N_BLACK, "shin": N_BLACK_L, "shin_n": "MetalGreave", "boot": PELT_B, "w": 1.12})
	_lames(spine, "MetalScale", [0.44, 0.20, 0.155], [0.0, 0.230, 0.192], 5, N_BLACK_L, N_BLACK)
	_skirt(hips, "Coat", N_BLACK, -0.26, 0.275)
	_loft(hips, "CoatFur", [[-0.22, 0.272, 0.242], [-0.27, 0.292, 0.262], [-0.33, 0.27, 0.24]], PELT_B)
	_belt(hips, LEATHER, 0.236, BRASS)
	_tassets(root, "MetalTasset", N_BLACK_L, N_BLACK, 4, -0.38)
	for s in ["L", "R"]:
		var out := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_lames(sh, "MetalSleeve", [0.02, 0.140, 0.150], [-0.22, 0.142, 0.152], 3, N_BLACK_L, N_BLACK)
		_ball(sh, "Fur", Vector3(0.33, 0.21, 0.34), Vector3(0.04 * out, 0.07, 0), PELT_B)
		_ball(sh, "Fur", Vector3(0.20, 0.17, 0.22), Vector3(0.12 * out, 0.0, 0.02), PELT_D)
	_loft(spine, "FurBase", [[0.56, 0.13, 0.12], [0.49, 0.24, 0.18], [0.41, 0.27, 0.20]], PELT_B)
	_fur_ring(spine, 11, Vector2(0.225, 0.165), 0.465, 0.165, PELT_D, PELT_B)
	_sash(root, 0.245)


## 青灰長袍滾銅邊、銅鏡胸甲、豹斑毛領（鷹眼騎射：輕、快，但一看就是頂尖的人）
static func armor_hawkeye(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": TEAL, "fore": BRASS, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": FELT_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.02})
	_torso(spine, "Coat", TEAL, 1.04)
	_box(spine, "Tabard", Vector3(0.055, 0.36, 0.02), Vector3(0.02, 0.30, 0.182), BRASS, Vector3(-6, 0, -26))
	_cyl(spine, "MetalMirror", 0.095, 0.105, 0.03, Vector3(0, 0.20, 0.188), BRASS, Vector3(90, 0, 0))
	_cyl(spine, "MetalMirrorIn", 0.055, 0.060, 0.03, Vector3(0, 0.20, 0.205), STEEL_D, Vector3(90, 0, 0))
	_strap(spine, LEATHER_D, 40.0, 0.184)
	_skirt(hips, "Coat", TEAL, -0.26, 0.262, BRASS.darkened(0.15))
	_belt(hips, LEATHER_D, 0.204, BRASS)
	_tassets(root, "Pad", LEATHER, LEATHER_D, 2, -0.24)
	_sleeves(root, "Pad", LEATHER, LEATHER_D, 2, 1.02)
	_cloak(spine, -0.08, PELT_D, PELT)
	_loft(spine, "FurBase", [[0.55, 0.13, 0.12], [0.49, 0.22, 0.17], [0.42, 0.26, 0.195]], PELT)
	_fur_ring(spine, 12, Vector2(0.225, 0.165), 0.465, 0.15, PELT, PELT_D)
	_boot_fur(root, PELT, 0.03)


## 熟皮長背心、毛邊、土黃袍（草原槍騎兵）
static func armor_hide_lancer(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": KHAKI, "fore": LEATHER, "glove": LEATHER_D, "thigh": FELT_D, "shin": LEATHER_D, "shin_n": "Wrap", "boot": LEATHER_D, "w": 1.02})
	_torso(spine, "Pad", LEATHER, 1.04)
	for y in [0.32, 0.20, 0.08]:
		_loft(spine, "Strap", [[y, 0.215, 0.181], [y - 0.028, 0.214, 0.180]], LEATHER_D)
	_skirt(hips, "Coat", KHAKI, -0.25, 0.255)
	_loft(hips, "CoatFur", [[-0.20, 0.248, 0.218], [-0.24, 0.27, 0.24], [-0.29, 0.248, 0.218]], PELT_D)
	_belt(hips, LEATHER_D, 0.206, STEEL_D)
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "Fur", Vector3(0.25, 0.18, 0.26), Vector3(0, 0.05, 0), PELT_D)
	_sash(root, 0.215)


## 整套鐵札甲：胸甲、大片肩甲、甲裙，底下土黃袍（草原重槍騎兵；概念圖中）
static func armor_iron_lancer(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": KHAKI, "fore": IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": KHAKI, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.08})
	_lames(spine, "MetalScale", [0.45, 0.195, 0.150], [0.0, 0.220, 0.184], 5, IRON, IRON_D)
	_skirt(hips, "Coat", FELT, -0.28, 0.272, FELT_D)
	_belt(hips, LEATHER, 0.226, BRASS)
	_box(spine, "Strap", Vector3(0.05, 0.45, 0.02), Vector3(0, 0.215, 0.200), LEATHER, Vector3(-3, 0, 34))
	_tassets(root, "MetalTasset", IRON, IRON_D, 3, -0.31)
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "MetalPauldron", [0.12, 0.125, 0.135], [-0.20, 0.158, 0.168], 4, IRON, IRON_D)
	_sash(root, 0.23)


## 土黃毛氈尖帽（牧民騎手）
static func helm_felt_cone(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Pad", [[0.44, 0.02, 0.02], [0.36, 0.095, 0.10], [0.27, 0.150, 0.155], [0.21, 0.157, 0.162]], FELT_D)
	_loft(head, "TeamBand", [[0.255, 0.158, 0.163], [0.205, 0.166, 0.171]], TEAM)
	_loft(head, "Hair", [[0.20, 0.140, 0.140, -0.01], [0.02, 0.145, 0.135, -0.02]], DARK, Vector2(1.5, TAU - 1.5))


## 皮褐尖頂、一圈厚毛、垂毛護耳（草原騎射手；概念圖左）
static func helm_fur_point(root: Node3D) -> void:
	var head := _face(root, DARK)
	_loft(head, "Pad", [[0.50, 0.012, 0.012], [0.42, 0.065, 0.068], [0.33, 0.125, 0.130], [0.24, 0.152, 0.157]], LEATHER)
	_loft(head, "CapFur", [[0.295, 0.155, 0.160], [0.245, 0.198, 0.203], [0.185, 0.172, 0.177]], PELT)
	_loft(head, "Lappet", [[0.20, 0.158, 0.162], [0.02, 0.176, 0.168], [-0.05, 0.150, 0.140]], PELT, Vector2(1.0, TAU - 1.0))
	_ball(head, "TeamTassel", Vector3(0.09, 0.11, 0.09), Vector3(0, 0.50, -0.01), TEAM)
	_ball(head, "TeamTassel", Vector3(0.08, 0.13, 0.08), Vector3(0, 0.43, -0.09), TEAM)


## 皮盔鑲鐵尖、青灰護頸、蒙面巾（疾風騎射手）
static func helm_leather_point(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Coat", [[0.20, 0.155, 0.158], [0.03, 0.172, 0.168], [-0.06, 0.19, 0.17]], TEAL, Vector2(0.95, TAU - 0.95))
	_loft(head, "Scarf", [[0.095, 0.137, 0.148], [0.02, 0.150, 0.157], [-0.07, 0.15, 0.15]], TEAL)
	_loft(head, "Pad", [[0.42, 0.050, 0.052], [0.33, 0.128, 0.133], [0.21, 0.157, 0.162]], LEATHER)
	_loft(head, "MetalTip", [[0.54, 0.006, 0.006], [0.46, 0.030, 0.030], [0.40, 0.068, 0.070]], STEEL_D)
	_loft(head, "CapFur", [[0.255, 0.156, 0.161], [0.215, 0.186, 0.191], [0.165, 0.168, 0.173]], PELT_D)
	_plume(head, "TeamStreamer", TEAM, 0.42)


## 四片鐵尖盔、皮護頸（重裝騎射手）
static func helm_iron_point(root: Node3D) -> void:
	var head := _face(root, DARK)
	_loft(head, "Pad", [[0.20, 0.155, 0.160], [0.05, 0.172, 0.170], [-0.05, 0.198, 0.180]], LEATHER_D, Vector2(0.95, TAU - 0.95))
	_cone(head, IRON, LEATHER, 0.48)
	for a in [0.0, PI * 0.5, PI, PI * 1.5]:
		_box(head, "MetalRidge", Vector3(0.03, 0.20, 0.03), Vector3(sin(a) * 0.110, 0.345, cos(a) * 0.114), IRON_D, Vector3(-30 * cos(a), 0, 30 * sin(a)))
	_plume(head, "TeamStreamer", TEAM, 0.44)


## 黑鐵尖盔、鎖子面簾只露眼睛、長黑馬鬃纓（玄鬃甲射；概念圖右）
static func helm_darkmane(root: Node3D) -> void:
	var head := _face(root)
	_aventail(head, N_BLACK_L, 0.80)
	_loft(head, "Mail", [[0.105, 0.140, 0.156], [0.0, 0.152, 0.164], [-0.10, 0.19, 0.175]], N_BLACK_L)
	_cone(head, N_BLACK_L, BRASS, 0.47)
	_box(head, "MetalNasal", Vector3(0.045, 0.13, 0.03), Vector3(0, 0.155, 0.168), BRASS)
	_cyl(head, "MetalSpike", 0.018, 0.026, 0.09, Vector3(0, 0.49, 0), BRASS)
	# 馬鬃：從盔頂揚起再垂到背後，蓋過肩膀
	for k in 6:
		var t := k / 5.0
		_ball(head, "Hair", Vector3(0.12, 0.17, 0.12), Vector3(0, 0.56 - 0.50 * t * t, -0.05 - 0.26 * sqrt(t)), DARK)
	_loft(head, "TeamBand", [[0.300, 0.143, 0.149], [0.255, 0.162, 0.168]], TEAM)


## 銅額冠皮帽、兩側鷹羽（鷹眼騎射）
static func helm_hawk(root: Node3D) -> void:
	var head := _face(root, DARK)
	_loft(head, "Pad", [[0.46, 0.012, 0.012], [0.39, 0.070, 0.073], [0.31, 0.130, 0.135], [0.21, 0.157, 0.162]], TEAL)
	_loft(head, "CapFur", [[0.235, 0.158, 0.163], [0.200, 0.184, 0.189], [0.155, 0.166, 0.171]], PELT)
	_loft(head, "Lappet", [[0.18, 0.156, 0.160], [0.03, 0.168, 0.163], [-0.03, 0.150, 0.142]], PELT_D, Vector2(1.15, TAU - 1.15))
	_loft(head, "MetalBrow", [[0.285, 0.156, 0.162], [0.240, 0.166, 0.172]], BRASS)
	_ball(head, "MetalFront", Vector3(0.08, 0.10, 0.04), Vector3(0, 0.285, 0.168), BRASS)
	# 鷹羽：左右各兩根往後上方斜，白底黑尖
	for m in [1.0, -1.0]:
		for k in 2:
			var tilt := -28.0 - 24.0 * k
			var dir := Vector3(0.16 * m, cos(deg_to_rad(tilt)), sin(deg_to_rad(tilt)))
			var at := Vector3(0.150 * m, 0.28, -0.03)
			_box(head, "Feather", Vector3(0.03, 0.24, 0.075), at + dir * 0.12, D_BONE, Vector3(tilt, 0, -9 * m))
			_box(head, "Feather", Vector3(0.032, 0.09, 0.075), at + dir * 0.28, PELT_D, Vector3(tilt, 0, -9 * m))
	_plume(head, "TeamStreamer", TEAM, 0.42)


## 皮帽加鐵箍、短護耳（草原槍騎兵）
static func helm_banded_cap(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Pad", [[0.42, 0.02, 0.02], [0.385, 0.085, 0.09], [0.30, 0.142, 0.148], [0.20, 0.157, 0.162]], LEATHER)
	_loft(head, "MetalBrow", [[0.250, 0.158, 0.164], [0.205, 0.167, 0.173]], STEEL_D)
	_box(head, "MetalRidge", Vector3(0.035, 0.035, 0.27), Vector3(0, 0.395, 0), STEEL_D)
	_loft(head, "Lappet", [[0.20, 0.156, 0.160], [0.04, 0.170, 0.165]], PELT_D, Vector2(1.05, TAU - 1.05))
	_plume(head, "TeamStreamer", TEAM, 0.42, 2)


## 高尖鐵盔、護鼻、鎖子護頸（草原重槍騎兵；概念圖中）
static func helm_mail_cone(root: Node3D) -> void:
	var head := _face(root, D_BEARD.darkened(0.35))
	_aventail(head, IRON)
	_loft(head, "Mail", [[-0.02, 0.150, 0.158], [-0.09, 0.20, 0.185]], IRON)
	_cone(head, IRON, BRASS, 0.52)
	_box(head, "MetalNasal", Vector3(0.045, 0.15, 0.03), Vector3(0, 0.150, 0.166), BRASS)
	_plume(head, "TeamStreamer", TEAM, 0.50, 4)


static func quiver_plain(root: Node3D) -> void:
	_quiver(root, LEATHER_D, 0.42, FELT)


static func quiver_bark(root: Node3D) -> void:
	_quiver(root, Color(0.44, 0.22, 0.12), 0.48, D_BONE)


static func quiver_teal(root: Node3D) -> void:
	_quiver(root, LEATHER_D, 0.48, TEAL.lightened(0.25))


static func quiver_black(root: Node3D) -> void:
	_quiver(root, N_BLACK, 0.50, B_RED)


static func quiver_hawk(root: Node3D) -> void:
	_quiver(root, TEAL.darkened(0.15), 0.52, D_BONE)


static func weapon_steppe_knife(root: Node3D) -> void:
	_saber(root, LEATHER, STEEL_D, 0.66, 0.07, 0.030)


static func weapon_saber(root: Node3D) -> void:
	_saber(root, LEATHER_D, STEEL_D)


static func weapon_saber_brass(root: Node3D) -> void:
	_saber(root, LEATHER_D, BRASS, 0.86, 0.13, 0.038)


## 生皮小圓盾（草原槍騎兵）
static func shield_hide(root: Node3D) -> void:
	var mt := _round_shield(root, 0.26, LEATHER_D, LEATHER, STEEL_D)
	_studs(mt, 6, 0.15, 0.078, STEEL_D)


## 銅臍大圓盾、一圈鉚釘（草原重槍騎兵；概念圖中）
static func shield_bossed(root: Node3D) -> void:
	var mt := _round_shield(root, 0.33, STEEL_D, Color(0.34, 0.20, 0.12), IRON, true)
	_studs(mt, 10, 0.235, 0.080, BRASS)


static func lance_steppe(root: Node3D) -> void:
	_ball(_lance(root, WOOD, STEEL_D), "Lance__Hair", Vector3(0.11, 0.18, 0.11), Vector3(0, 1.48, 0), DARK)


## 深色桿、一面燕尾小旗（草原重槍騎兵）
static func lance_pennon(root: Node3D) -> void:
	var w := _lance(root, LEATHER, BLADE)
	_box(w, "Lance__PennonCloth", Vector3(0.30, 0.09, 0.014), Vector3(0.17, 1.50, 0), FELT)
	_box(w, "Lance__PennonCloth", Vector3(0.16, 0.05, 0.014), Vector3(0.10, 1.43, 0), TEAL)
	_box(w, "Lance__PennonCloth", Vector3(0.28, 0.07, 0.014), Vector3(0.16, 1.37, 0), FELT)
