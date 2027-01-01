class_name HeroParts
extends NationRigs
## 有名字的人物（領主、英雄）的裝備零件，格式同 nation_parts_a.gd：一個函式 = 一件裝備，SETS = 每套外型穿哪幾件。
##
## h_guhong      孤鴻（B 國第一大將、長城守軍統帥；規格：Leo 2026-12-24）戰場版，戴盔
## h_player      玩家預設的騎士（2026-12-24，取代最早的通用騎士圖），烘到 art/hd/player/
## h_guhong_bare 同一套盔甲、不戴盔，城鎮裡用
## 設計：深灰黑鐵札甲、暗紅及膝披風；胸甲、肩甲鑲暗金與暗紅的邊（Leo 2026-12-24：要更像威嚴的將軍），不放獸面、龍紋、寶石。
## 遠看靠「鴻翼盔＋暗紅披風＋寬彎刀」認出是他。

const SETS := {
	"h_guhong": ["armor_guhong", "cape_guhong", "helm_guhong", "quiver_guhong", "weapon_guhong_zhan", "bow_zhentian"],
	"h_guhong_bare": ["armor_guhong", "cape_guhong", "head_guhong", "weapon_guhong_zhan"],
	"h_player": ["armor_player", "helm_player", "shield_player", "dagger_player"],
}
## 玩家（預設的騎士）拿得到所有兵器，兵器沿用通用模型
const KEEP_PARTS := {"h_player": ["Sword_", "Spear_", "GSword_", "AxeHS_", "AxeHL_", "AxeTS_", "AxeTL_", "MaceHS_", "MaceHL_", "MaceTS_", "MaceTL_", "Bow_", "Xbow_", "Jav_", "Glaive_", "Modao_"]}

const IRON := Color(0.185, 0.19, 0.215)
const IRON_L := Color(0.275, 0.28, 0.31)
const CLOTH := Color(0.105, 0.10, 0.12)
const RED := Color(0.40, 0.055, 0.06)
const RED_D := Color(0.25, 0.04, 0.05)
const OLD_GOLD := Color(0.47, 0.34, 0.15)
const TRIM_GOLD := Color(0.60, 0.43, 0.17)   # 盔甲鑲邊：比扣件亮一點，縮成一兩個像素才看得到
const HAIR := Color(0.075, 0.06, 0.055)
const TAN := Color(0.78, 0.55, 0.39)
const SABRE := Color(0.33, 0.35, 0.40)       # 刀身：暗銀灰
const SABRE_EDGE := Color(0.70, 0.74, 0.80)  # 開鋒的刃口

## 披風下半截跟著動作擺：[起始角, 結束角, 擺動幅度]（度，正 = 往後揚）。沒寫的動作用 CAPE_REST
const CAPE_REST := [6.0, 6.0, 2.0]
const CAPE_SWING := {
	"walk": [14.0, 14.0, 5.0], "run": [38.0, 38.0, 7.0],
	"death": [6.0, 0.0, 0.0], "fall_getup": [0.0, 6.0, 0.0],
	"slam": [10.0, 24.0, 0.0], "heavy_a": [10.0, 20.0, 0.0], "heavy_b": [10.0, 20.0, 0.0],
}
const CAPE_RIDE := [62.0, 62.0, 3.0]         # 騎馬：披在馬臀上，不會插進馬背

## 單面刃的刀要轉手腕，刀刃才會朝著砍過去的方向：每個動作繞刀身轉幾度（動作名開頭，寫在前面的先比對；走路、騎馬版相同）。
## 0 = 刃朝左（右往左砍、猛擊）、180 = 刃朝右（左往右砍）、-90 = 刃朝下（突刺）。沒寫的（站、走、跑）刃朝右前方
const EDGE_ROLL := [["heavy_ready_a", 0.0], ["heavy_ready_b", 180.0], ["heavy_a", 0.0], ["heavy_b", 180.0], ["slam", 0.0], ["thrust", -90.0], ["parry", 180.0]]
const EDGE_REST := -135.0


## 重裝札甲：多層甲片胸甲、簡單的分層肩甲、皮腰帶，腿裙分左右兩片（騎馬時跟著腿）
static func armor_guhong(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": CLOTH, "fore": IRON_L, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": RED_D, "shin": IRON, "shin_n": "MetalGreave", "boot": LEATHER_D, "w": 1.13})
	_lames(spine, "MetalScale", [0.47, 0.20, 0.145], [0.02, 0.222, 0.182], 6, IRON_L, IRON)
	# 胸口護心甲：暗金寬邊、暗紅內框、中間素面鐵甲；左胸下方一片後來補上的甲片
	var plate := [[-0.150, 0.415], [0.150, 0.415], [0.165, 0.27], [0.0, 0.185], [-0.165, 0.27]]
	_slab(spine, "MetalPlateRim", plate, TRIM_GOLD, "blade", 0.168, 0.018)
	_slab(spine, "PlateLine", _scaled(plate, 0.80), RED, "blade", 0.176, 0.020)
	_slab(spine, "MetalPlate", _scaled(plate, 0.60), IRON_L, "blade", 0.184, 0.022)
	_box(spine, "MetalPatch", Vector3(0.075, 0.07, 0.02), Vector3(0.12, 0.12, 0.172), STEEL_D, Vector3(-4, 34, 7))
	_loft(spine, "MetalWaist", [[0.075, 0.226, 0.187], [0.045, 0.229, 0.190]], TRIM_GOLD)
	for s in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.05, 0.15, 0.03), Vector3(0.135 * s, 0.445, 0.128), LEATHER_D, Vector3(-34, 0, 0))
	_loft(hips, "Belt", [[0.13, 0.232, 0.194], [0.03, 0.238, 0.20]], LEATHER)
	_cyl(hips, "MetalBuckle", 0.058, 0.064, 0.03, Vector3(0, 0.08, 0.212), OLD_GOLD, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.19, 0.165], [-0.32, 0.27, 0.235]], RED_D)
	# 正中間一片護襠甲
	for k in 3:
		_box(hips, "MetalTasset", Vector3(0.15 - 0.012 * k, 0.095, 0.02), Vector3(0, -0.03 - 0.088 * k, 0.212 + 0.018 * k), IRON_L if k % 2 == 0 else IRON, Vector3(-10, 0, 0))
	for arc in [Vector2(0.42, PI - 0.36), Vector2(PI + 0.36, TAU - 0.42)]:
		_lames(hips, "MetalTasset", [0.03, 0.224, 0.19], [-0.16, 0.265, 0.232], 2, IRON_L, IRON, arc)
	for s in ["L", "R"]:
		var leg := _j(root, "Leg" + s)
		var knee := _j(root, "Knee" + s)
		_lames(leg, "MetalTasset", [-0.04, 0.126, 0.146], [-0.38, 0.136, 0.164], 4, IRON_L, IRON)
		_loft(leg, "TassetHem", [[-0.36, 0.150, 0.178], [-0.40, 0.153, 0.181]], RED)
		_loft(leg, "MetalTassetHem", [[-0.40, 0.154, 0.182], [-0.43, 0.156, 0.184]], TRIM_GOLD)
		_ball(knee, "MetalKnee", Vector3(0.17, 0.15, 0.10), Vector3(0, 0.0, 0.075), IRON_L)
		var sh := _j(root, "Shoulder" + s)
		# 肩甲：圓頂鑲一圈暗金，下面三排甲片，第二排暗紅，最下緣暗紅底、暗金邊
		_ball(sh, "MetalCap", Vector3(0.29, 0.21, 0.31), Vector3(0, 0.05, 0), IRON_L)
		_loft(sh, "MetalCapRim", [[0.055, 0.147, 0.157], [0.020, 0.153, 0.163]], TRIM_GOLD)
		_lames(sh, "MetalSleeve", [0.02, 0.140, 0.150], [-0.19, 0.155, 0.165], 3, IRON, RED)
		_loft(sh, "SleeveHem", [[-0.17, 0.163, 0.173], [-0.21, 0.166, 0.176]], RED_D)
		_loft(sh, "MetalSleeveHem", [[-0.21, 0.167, 0.177], [-0.245, 0.169, 0.179]], TRIM_GOLD)
		_loft(sh, "TeamBand", [[-0.245, 0.112, 0.118], [-0.30, 0.108, 0.114]], TEAM)
		_loft(_j(root, "Elbow" + s), "MetalCuff", [[-0.195, 0.076, 0.076], [-0.225, 0.074, 0.074]], OLD_GOLD)
	# 腰側垂下的陣營色布帶（背後有披風，放前面才看得到）
	_box(hips, "TeamSash", Vector3(0.075, 0.30, 0.025), Vector3(0.15, -0.10, 0.205), TEAM, Vector3(-9, 24, 3))


## 暗紅披風：肩到腰一段掛在上身，腰到膝一段自己的關節，走、跑、騎馬時往後揚
static func cape_guhong(root: Node3D) -> void:
	var spine := _j(root, "Spine")
	var back := Vector2(1.75, TAU - 1.75)
	_loft(_j(root, "Neck"), "Scarf", [[0.07, 0.115, 0.11], [0.02, 0.17, 0.14], [-0.04, 0.215, 0.155]], RED)
	_loft(spine, "Cape", [[0.49, 0.24, 0.16], [0.36, 0.30, 0.22, -0.01], [0.16, 0.31, 0.26, -0.03], [-0.02, 0.32, 0.275, -0.05]], RED, back, 18)
	var low := ProceduralRigs._joint(spine, "CapeLow", Vector3(0, 0.0, -0.30))
	low.rotation_degrees.x = CAPE_REST[0]
	_loft(low, "Cape", [[0.0, 0.325, 0.28, 0.20], [-0.24, 0.35, 0.29, 0.19], [-0.47, 0.375, 0.30, 0.18]], RED, back, 18)
	_loft(low, "CapeEdge", [[-0.44, 0.377, 0.303, 0.18], [-0.50, 0.38, 0.306, 0.18]], RED_D, back, 18)
	_cape_swing(root, low)


## 披風下半截（low 關節）在每個動作裡的擺動（lord_parts.gd 也用）
static func _cape_swing(root: Node3D, low: Node3D) -> void:
	var ap := root.get_node("AnimationPlayer") as AnimationPlayer
	for an in ap.get_animation_list():
		var a := ap.get_animation(an)
		var w: Array = CAPE_RIDE if an.begins_with("ride_") else CAPE_SWING.get(an.trim_prefix("walk_"), CAPE_SWING["walk"] if an.begins_with("walk") else CAPE_REST)
		var ti := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(ti, NodePath(str(root.get_path_to(low))))
		for k in 13:
			var t := k / 12.0
			a.rotation_track_insert_key(ti, t * a.length, Quaternion(Vector3.RIGHT, deg_to_rad(lerpf(w[0], w[1], t) + w[2] * sin(t * TAU * 2.0))))


static func _face_guhong(root: Node3D) -> Node3D:
	# 國字臉：下顎寬、濃眉、短鬍渣，曬黑的膚色
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.255, 0.29, 0.25), Vector3(0, 0.13, 0.01), TAN)
	_box(head, "FaceJaw", Vector3(0.175, 0.10, 0.12), Vector3(0, 0.045, 0.055), TAN)
	_box(head, "Beard", Vector3(0.10, 0.035, 0.02), Vector3(0, 0.012, 0.115), HAIR.lerp(TAN, 0.25))
	_box(head, "Beard", Vector3(0.085, 0.018, 0.02), Vector3(0, 0.072, 0.128), HAIR.lerp(TAN, 0.15))
	for s in [1.0, -1.0]:
		_box(head, "Eye", Vector3(0.036, 0.028, 0.03), Vector3(0.056 * s, 0.135, 0.125), DARK)
		_box(head, "Hair", Vector3(0.068, 0.022, 0.03), Vector3(0.058 * s, 0.172, 0.126), HAIR, Vector3(0, 0, 5 * s))
	return head


## 戰場的頭盔「鴻翼盔」：高盔頂、眉前一隻展翅的飛鴻（兩翼往上往後張開）、護頰與暗紅鑲邊的大護頸，長纓垂到肩後
static func helm_guhong(root: Node3D) -> void:
	var head := _face_guhong(root)
	_lames(head, "MetalNape", [0.20, 0.164, 0.169], [-0.08, 0.240, 0.226], 4, IRON_L, IRON, Vector2(0.86, TAU - 0.86))
	_loft(head, "NapeHem", [[-0.07, 0.250, 0.236], [-0.105, 0.254, 0.240]], RED, Vector2(0.86, TAU - 0.86))
	_loft(head, "MetalNapeHem", [[-0.105, 0.255, 0.241], [-0.135, 0.257, 0.243]], TRIM_GOLD, Vector2(0.86, TAU - 0.86))
	for s in [1.0, -1.0]:
		_slab(_cheek(head, s), "MetalCheek", [[-0.045, 0.10], [0.045, 0.10], [0.035, -0.06], [0.0, -0.10], [-0.045, -0.05]], IRON_L, "blade", 0.0, 0.014)
	_loft(head, "MetalDome", [[0.46, 0.02, 0.02], [0.42, 0.075, 0.08], [0.31, 0.148, 0.154], [0.20, 0.166, 0.172]], IRON_L)
	for a in 6:
		var ang := TAU * (a + 0.5) / 6.0
		_box(head, "MetalRib", Vector3(0.022, 0.21, 0.022), Vector3(sin(ang) * 0.122, 0.34, cos(ang) * 0.127), OLD_GOLD, Vector3(-28, rad_to_deg(ang), 0))
	_loft(head, "BrowLine", [[0.262, 0.166, 0.172], [0.235, 0.172, 0.180]], RED)
	_loft(head, "MetalBrow", [[0.235, 0.172, 0.180], [0.185, 0.183, 0.193]], TRIM_GOLD)
	# 飛鴻：中間身體、頭朝上；每邊三根翎，外側最長
	_slab(head, "MetalGoose", [[-0.035, 0.22], [0.0, 0.185], [0.035, 0.22], [0.022, 0.33], [0.0, 0.40], [-0.022, 0.33]], TRIM_GOLD, "blade", 0.185, 0.024)
	for s in [1.0, -1.0]:
		for k in 3:
			var wing := ProceduralRigs._joint(head, "WingMount", Vector3(0.150 * s, 0.245 + 0.028 * k, 0.095 - 0.040 * k))
			wing.rotation_degrees = Vector3(-16, 22 * s, (-46 + 13 * k) * s)
			_slab(wing, "MetalWing", [[-0.026, 0.0], [0.026, 0.0], [0.032, 0.13], [0.0, 0.27 - 0.045 * k], [-0.026, 0.13]], TRIM_GOLD if k != 1 else OLD_GOLD, "blade", 0.0, 0.012)
	_cyl(head, "MetalSpike", 0.018, 0.040, 0.12, Vector3(0, 0.50, 0), TRIM_GOLD)
	for k in 9:
		_ball(head, "Tassel", Vector3(0.115 - 0.004 * k, 0.14, 0.12), Vector3(0, 0.57 + 0.018 * k - 0.0115 * k * k, -0.015 - 0.034 * k), RED)


static func _cheek(head: Node3D, s: float) -> Node3D:
	var j := ProceduralRigs._joint(head, "CheekMount", Vector3(0.135 * s, 0.09, 0.075))
	j.rotation_degrees.y = 62.0 * s
	return j


## 不戴盔：束髮、素面金屬髮冠、髮尾垂到後頸
static func head_guhong(root: Node3D) -> void:
	var head := _face_guhong(root)
	_loft(head, "Hair", [[0.325, 0.03, 0.03, -0.01], [0.30, 0.10, 0.105, -0.01], [0.24, 0.138, 0.140, -0.005], [0.205, 0.142, 0.142, -0.005]], HAIR)
	_loft(head, "Hair", [[0.21, 0.142, 0.142, -0.005], [0.08, 0.140, 0.142, -0.02], [0.0, 0.105, 0.115, -0.03]], HAIR, Vector2(1.25, TAU - 1.25))
	_ball(head, "Hair", Vector3(0.115, 0.12, 0.115), Vector3(0, 0.375, -0.035), HAIR)
	_cyl(head, "MetalCrown", 0.062, 0.066, 0.045, Vector3(0, 0.335, -0.035), OLD_GOLD)
	_box(head, "MetalPin", Vector3(0.20, 0.018, 0.018), Vector3(0, 0.345, -0.035), OLD_GOLD)
	for k in 3:
		_ball(head, "Hair", Vector3(0.12 - 0.02 * k, 0.15, 0.07), Vector3(0, 0.05 - 0.10 * k, -0.150 - 0.012 * k), HAIR)


## 孤鴻斬：雙手重型斬馬刀，全長約 1.55 公尺（刀身 1.15、柄 0.38）。刀背厚、刃往前越寬、整把往刀背方向彎，刀尖上挑。
## 刃在 +X（跟陌刀一樣）；比陌刀寬一倍而且有弧度，遠看才分得出來
static func weapon_guhong_zhan(root: Node3D) -> void:
	var w := ProceduralRigs._joint(_j(root, "WeaponMount"), "GripRoll", Vector3.ZERO)
	var ap := root.get_node("AnimationPlayer") as AnimationPlayer
	for an in ap.get_animation_list():
		var deg := EDGE_REST
		for e in EDGE_ROLL:
			if an.trim_prefix("walk_").trim_prefix("ride_").begins_with(e[0]):
				deg = e[1]
				break
		var a := ap.get_animation(an)
		var ti := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(ti, NodePath(str(root.get_path_to(w))))
		a.rotation_track_insert_key(ti, 0.0, Quaternion(Vector3.UP, deg_to_rad(deg)))
	_cyl(w, "Grip", 0.024, 0.026, 0.38, Vector3(0, -0.115, 0), Color(0.13, 0.085, 0.06))
	for k in 5:
		_cyl(w, "Wrap", 0.028, 0.028, 0.018, Vector3(0, -0.26 + 0.07 * k, 0), CLOTH)
	_cyl(w, "MetalButt", 0.034, 0.030, 0.055, Vector3(0, -0.325, 0), OLD_GOLD)
	_box(w, "MetalGuard", Vector3(0.17, 0.035, 0.075), Vector3(0.005, 0.09, 0), OLD_GOLD)
	# 每站 [高, 刀背 x, 刃線起點 x, 刃口 x]
	var st := [[0.11, -0.045, 0.030, 0.052], [0.35, -0.042, 0.042, 0.070], [0.62, -0.050, 0.046, 0.082], [0.86, -0.070, 0.038, 0.084],
		[1.04, -0.098, 0.012, 0.066], [1.16, -0.124, -0.030, 0.022], [1.26, -0.152, -0.142, -0.132]]
	_blade(w, "MetalBlade", st.map(func(q): return [q[0], q[1], q[2]]), SABRE, 0.017, 0.012)
	_blade(w, "MetalEdge", st.map(func(q): return [q[0], q[2], q[3]]), SABRE_EDGE, 0.012, 0.002)
	# 刀根一隻展翅的飛鴻：兩面各兩筆，低調的暗金
	for z in [0.018, -0.018]:
		for s in [1.0, -1.0]:
			_box(w, "MetalGoose", Vector3(0.036, 0.011, 0.004), Vector3(-0.004 + 0.015 * s, 0.19, z), OLD_GOLD, Vector3(0, 0, 28 * s))


## 掛在右腰的箭袋：黑皮、暗紅與暗金鑲邊
static func quiver_guhong(root: Node3D) -> void:
	_quiver(root, CLOTH, 0.44, RED)


## 震天弓：長約 1.5 公尺的反曲複合弓。黑漆弓臂、暗紅纏帶、弓梢與弓臂根部包暗金，不放獸頭、寶石。
## 弓立在左手（弓臂沿 Z、弓弦在 +Y、箭朝 -Y）；拉弓時弓臂彎、弓弦跟著右手往後，放箭後與平常不搭箭
const BOW_LIMB := [Vector2(0.06, 0.0), Vector2(0.24, 0.015), Vector2(0.42, 0.065), Vector2(0.57, 0.135), Vector2(0.67, 0.115), Vector2(0.76, 0.045)]   # [沿弓臂, 往弦的方向]
const BOW_NOCK := 3              # 弓弦靠在第幾站
const BOW_FLEX := 13.0           # 拉滿時弓臂彎幾度
const BOW_PULL := 0.69           # 拉滿時弦拉到握把後面多遠
## 拉滿的姿勢（度）：身體比一般弓兵側得更開，右手剛好拉在弦上、停在下巴旁。每個關節從 bow_draw 起始的姿勢轉過去
const BOW_AIM := {"Spine": Vector3(2, -62, 0), "Head": Vector3(0, 58, 0), "ShoulderL": Vector3(-88, 62, 0), "ShoulderR": Vector3(-53.4, 44.3, 52.9), "ElbowR": Vector3(-50, 0, 0)}
const BOW_LOOSE := {"ShoulderR": Vector3(-62, 62, 40), "ElbowR": Vector3(-30, 0, 0)}    # 放箭後右手往後彈開

static func bow_zhentian(root: Node3D) -> void:
	var bow := _j(root, "BowMount")
	var lacquer := Color(0.10, 0.06, 0.055)
	_box(bow, "ZhenTian__Grip", Vector3(0.05, 0.065, 0.15), Vector3.ZERO, RED)
	var limbs := []
	var strings := []
	for s in [1.0, -1.0]:
		var limb := ProceduralRigs._joint(bow, "ZtLimb" + ("U" if s > 0.0 else "D"), Vector3.ZERO)
		limbs.append(limb)
		for i in BOW_LIMB.size() - 1:
			var a := Vector3(0, BOW_LIMB[i].y, BOW_LIMB[i].x * s)
			var b := Vector3(0, BOW_LIMB[i + 1].y, BOW_LIMB[i + 1].x * s)
			var ear := i >= BOW_NOCK
			_rod(limb, "ZhenTian__Limb", a, b, 0.036 if ear else 0.058, 0.040 if ear else 0.034, lacquer)
		_rod(limb, "ZhenTian__MetalRoot", Vector3(0, 0, 0.075 * s), Vector3(0, 0.004, 0.115 * s), 0.066, 0.046, TRIM_GOLD)
		_rod(limb, "ZhenTian__Wrap", Vector3(0, 0.022, 0.27 * s), Vector3(0, 0.042, 0.345 * s), 0.064, 0.042, RED)
		_rod(limb, "ZhenTian__MetalTip", Vector3(0, 0.080, 0.715 * s), Vector3(0, 0.035, 0.775 * s), 0.044, 0.048, TRIM_GOLD)
		var st := ProceduralRigs._joint(bow, "ZtString" + ("U" if s > 0.0 else "D"), Vector3.ZERO)
		strings.append(st)
		# 長度另外用一層關節縮放：和旋轉放在同一個關節會縮錯方向
		_box(ProceduralRigs._joint(st, "ZtLen" + ("U" if s > 0.0 else "D"), Vector3.ZERO), "ZhenTian__String", Vector3(0.012, 1.0, 0.012), Vector3(0, 0.5, 0), Color(0.80, 0.76, 0.66))
	var arrow := ProceduralRigs._joint(bow, "ZtArrow", Vector3.ZERO)
	_cyl(arrow, "ZhenTian__Arrow", 0.010, 0.010, 0.86, Vector3(0, -0.43, 0), Color(0.36, 0.25, 0.15))
	_cyl(arrow, "ZhenTian__MetalHead", 0.0, 0.028, 0.10, Vector3(0, -0.90, 0), STEEL_D, Vector3(180, 0, 0))
	_box(arrow, "ZhenTian__Fletch", Vector3(0.006, 0.14, 0.06), Vector3(0, -0.10, 0), RED)
	var ap := root.get_node("AnimationPlayer") as AnimationPlayer
	_bow_aim(ap)
	for an in ap.get_animation_list():
		var a := ap.get_animation(an)
		var full := an in ["walk_bow", "ride_bow"]
		var keys := 9 if an == "bow_draw" else 1
		for i in 2:
			var tr := a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(tr, NodePath(str(root.get_path_to(limbs[i]))))
			var sp := _tracks(a, root, strings[i])
			var len_t := _tracks(a, root, strings[i].get_child(0))
			for k in keys:
				var u := k / maxf(keys - 1, 1.0)
				var pull := 1.0 if full else (clampf(u * 2.0 - 1.0, 0.0, 1.0) if an == "bow_draw" else 0.0)
				var bend := Basis(Vector3.RIGHT, deg_to_rad(-BOW_FLEX * pull) * (1.0 if i == 0 else -1.0))
				var tip: Vector3 = bend * Vector3(0, BOW_LIMB[BOW_NOCK].y + 0.02, BOW_LIMB[BOW_NOCK].x * (1.0 if i == 0 else -1.0))
				var d := Vector3(0, lerpf(BOW_LIMB[BOW_NOCK].y + 0.02, BOW_PULL, pull), 0) - tip
				a.rotation_track_insert_key(tr, u * a.length, bend.get_rotation_quaternion())
				a.position_track_insert_key(sp[0], u * a.length, tip)
				a.rotation_track_insert_key(sp[1], u * a.length, Quaternion(Vector3.UP, d.normalized()))
				a.scale_track_insert_key(len_t[2], u * a.length, Vector3(1, d.length(), 1))
		var ar := _tracks(a, root, arrow)
		for k in keys:
			var u := k / maxf(keys - 1, 1.0)
			var pull := 1.0 if full else clampf(u * 2.0 - 1.0, 0.0, 1.0)
			a.position_track_insert_key(ar[0], u * a.length, Vector3(0, lerpf(BOW_LIMB[BOW_NOCK].y + 0.02, BOW_PULL, pull), 0))
			a.rotation_track_insert_key(ar[1], u * a.length, Quaternion.IDENTITY)
			a.scale_track_insert_key(ar[2], u * a.length, Vector3.ONE * (1.0 if full or (an == "bow_draw" and u > 0.2) else 0.001))


## 把拉弓動作換成 BOW_AIM 的姿勢
static func _bow_aim(ap: AnimationPlayer) -> void:
	var draw := ap.get_animation("bow_draw")
	for an in ["bow_release", "walk_bow", "ride_bow", "bow_draw"]:
		var a := ap.get_animation(an)
		for jn: String in BOW_AIM:
			var aim := _quat(BOW_AIM[jn])
			for ti in a.get_track_count():
				var path := str(a.track_get_path(ti))
				if a.track_get_type(ti) != Animation.TYPE_ROTATION_3D or path.get_file() != jn:
					continue
				var ready: Quaternion = draw.track_get_key_value(draw.find_track(a.track_get_path(ti), Animation.TYPE_ROTATION_3D), 0)
				for k in a.track_get_key_count(ti):
					var u := a.track_get_key_time(ti, k) / a.length
					var q := aim
					if an == "bow_draw":
						q = ready.slerp(aim, smoothstep(0.0, 1.0, u))
					elif an == "bow_release" and BOW_LOOSE.has(jn):
						q = aim.slerp(_quat(BOW_LOOSE[jn]), minf(u / 0.3, 1.0))
					a.track_set_key_value(ti, k, q)


static func _quat(deg: Vector3) -> Quaternion:
	return Basis.from_euler(deg * (PI / 180.0), EULER_ORDER_YXZ).get_rotation_quaternion()


## 一個關節的 [位置, 旋轉, 縮放] 動作軌
static func _tracks(a: Animation, root: Node3D, j: Node3D) -> Array:
	return [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D].map(func(ty: int) -> int:
		var ti := a.add_track(ty)
		a.track_set_path(ti, NodePath(str(root.get_path_to(j))))
		return ti)


## 從 a 到 b 的一段方桿（在 YZ 平面上）：w = 左右寬、t = 厚
static func _rod(p: Node3D, n: String, a: Vector3, b: Vector3, w: float, t: float, c: Color) -> void:
	var d := b - a
	_box(p, n, Vector3(w, t, d.length() + 0.012), (a + b) * 0.5, c, Vector3(rad_to_deg(-atan2(d.y, d.z)), 0, 0))


## 彎刀身：每站 [高, 左 x, 右 x]，左右兩邊的半厚度各是 t0、t1；前後兩面加兩側
static func _blade(p: Node3D, n: String, st: Array, c: Color, t0: float, t1: float) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for i in st.size() - 1:
		var a: Array = st[i]
		var b: Array = st[i + 1]
		# 這一段的四個角，順序繞一圈；z = 半厚度
		var ring := [[a[1], a[0], t0], [a[2], a[0], t1], [b[2], b[0], t1], [b[1], b[0], t0]]
		var f := ring.map(func(q): return Vector3(q[0], q[1], q[2]))
		var g := ring.map(func(q): return Vector3(q[0], q[1], -q[2]))
		# Godot 的正面是順時針
		for q in [[f[0], f[3], f[2], f[1]], [g[0], g[1], g[2], g[3]], [g[0], g[3], f[3], f[0]], [f[1], f[2], g[2], g[1]]]:
			for v in [q[0], q[1], q[2], q[0], q[2], q[3]]:
				tool.add_vertex(v)
	tool.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = _n(n)
	mi.mesh = tool.commit()
	mi.mesh.surface_set_material(0, ProceduralRigs._mat(c))
	p.add_child(mi)


# ---------------------------------------------------------------------------
# 玩家預設的騎士：不屬於任何一國的流浪騎士。舊鐵甲、褪色罩袍（陣營色）、素面盾，沒有國徽
# ---------------------------------------------------------------------------
const PLAYER_CLOTH := Color(0.58, 0.58, 0.58)      # 罩袍乘陣營色後是舊布的深藍／暗紅，不會比旁邊的人亮


## 鎖甲長袖＋胸甲、及膝罩袍、毛領短披肩
static func armor_player(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": MAIL, "arm_n": "Mail", "fore": A_PLATE, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": MAIL.darkened(0.15), "shin": A_PLATE_D, "shin_n": "MetalGreave", "boot": LEATHER_D, "w": 1.02})
	_loft(spine, "TeamTabard", [[0.46, 0.15, 0.125], [0.40, 0.205, 0.155], [0.25, 0.212, 0.180], [0.06, 0.186, 0.160], [-0.03, 0.190, 0.164]], PLAYER_CLOTH)
	_loft(hips, "MailSkirt", [[0.05, 0.17, 0.15], [-0.36, 0.250, 0.220]], MAIL)
	_loft(hips, "TeamTabard", [[0.08, 0.190, 0.166], [-0.14, 0.236, 0.208], [-0.33, 0.276, 0.245]], PLAYER_CLOTH, Vector2(0.20, TAU - 0.20), 18)
	_loft(hips, "SkirtHem", [[-0.31, 0.277, 0.246], [-0.355, 0.285, 0.254]], LEATHER_D, Vector2(0.20, TAU - 0.20), 18)
	_loft(hips, "Belt", [[0.12, 0.200, 0.176], [0.04, 0.206, 0.182]], LEATHER)
	_box(hips, "MetalBuckle", Vector3(0.08, 0.075, 0.03), Vector3(0, 0.08, 0.186), OLD_GOLD)
	_box(spine, "Strap", Vector3(0.05, 0.52, 0.38), Vector3(0, 0.18, 0), LEATHER, Vector3(0, 0, 34))
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		var side := 1.0 if s == "L" else -1.0
		_ball(sh, "MetalPauldron", Vector3(0.25, 0.19, 0.27), Vector3(0.01 * side, 0.03, 0), A_PLATE)
		_loft(sh, "MetalLame", [[-0.03, 0.112, 0.117], [-0.13, 0.102, 0.107]], A_PLATE_D)
		_ball(_j(root, "Elbow" + s), "MetalElbow", Vector3(0.165, 0.13, 0.165), Vector3(0, 0.02, 0), A_PLATE)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.185, 0.155, 0.185), Vector3(0, 0.01, 0.03), A_PLATE)
	# 短披肩：深褐毛皮，跟各國的騎士分得開
	for k in 11:
		var a := TAU * k / 11.0
		_ball(spine, "Pelt", Vector3(0.155, 0.12, 0.15), Vector3(0.185 * sin(a), 0.475, 0.135 * cos(a)), D_PELT if k % 2 == 0 else D_PELT_D)


## 舊鐵全罩盔、橫窺孔，一束陣營色盔纓
static func helm_player(root: Node3D) -> void:
	var head := _j(root, "Head")
	_loft(head, "MetalSkull", [[0.42, 0.01, 0.01, -0.02], [0.37, 0.085, 0.092, -0.01], [0.27, 0.146, 0.154], [0.04, 0.152, 0.160], [-0.05, 0.128, 0.134]], A_PLATE)
	_loft(head, "MetalGorget", [[0.02, 0.146, 0.152], [-0.08, 0.185, 0.165]], A_PLATE_D)
	_box(head, "Slit", Vector3(0.20, 0.034, 0.05), Vector3(0, 0.180, 0.143), DARK)
	_box(head, "MetalNasal", Vector3(0.034, 0.27, 0.03), Vector3(0, 0.145, 0.158), OLD_GOLD)
	_loft(head, "MetalBrow", [[0.250, 0.151, 0.160], [0.212, 0.156, 0.165]], OLD_GOLD)
	for s in [1.0, -1.0]:
		for y in [0.09, 0.045]:
			_box(head, "Breath", Vector3(0.052, 0.016, 0.03), Vector3(0.062 * s, y, 0.146), DARK)
	for k in 6:
		var t := k / 5.0
		_ball(head, "TeamPlume", Vector3(0.10, 0.16 - 0.04 * t, 0.15), Vector3(0, 0.45 + 0.06 * sin(t * 2.6) - 0.34 * t * t, -0.05 - 0.25 * t), PLAYER_CLOTH)


## 木底鐵邊的騎士盾：陣營色盾面，中間一道皮褐直條，沒有徽章
static func shield_player(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var heater := [[-0.27, 0.32], [0.27, 0.32], [0.28, 0.06], [0.19, -0.24], [0.0, -0.48], [-0.19, -0.24], [-0.28, 0.06]]
	_slab(mt, "Back", _scaled(heater, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", heater, A_PLATE_D, "shield", 0.03, 0.03)
	_slab(mt, "TeamFace", _scaled(heater, 0.86), PLAYER_CLOTH, "shield", 0.045, 0.03)
	_box(mt, "HaftPale", Vector3(0.02, 0.10, 0.62), Vector3(0.074, 0, -0.03), LEATHER)
	_ball(mt, "MetalBoss", Vector3(0.05, 0.15, 0.15), Vector3(0.080, 0, 0.03), A_PLATE)


## 短刀（2027-01-01）：刀身約 47 公分，從背後看得到一點刀尖，明顯比長劍短。圖層 dagger，其他兵器沿用通用模型
static func dagger_player(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Dagger__Grip", 0.021, 0.021, 0.13, Vector3(0, -0.02, 0), LEATHER_D)
	_box(w, "Dagger__MetalGuard", Vector3(0.12, 0.03, 0.045), Vector3(0, 0.055, 0), STEEL_D)
	_slab(w, "Dagger__MetalBlade", [[-0.030, 0.07], [0.030, 0.07], [0.027, 0.43], [0.0, 0.54], [-0.027, 0.43]], BLADE, "blade", 0.0, 0.014)
