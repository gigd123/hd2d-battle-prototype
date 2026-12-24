class_name NationPartsM
extends TribeParts
## 裂海山嶺（北方蠻族四群之一）的裝備零件（概念圖 Leo 2026-12-23；共用積木在 tribe_parts.gd）：一個函式 = 一件裝備，SETS = 每個兵種穿哪幾件。
## 山民：岩灰與灰綠粗布、棕皮、短披肩、兜帽，身上帶麻繩；鐵很少，只有盔、鉚釘和刀。
## 跟 D 國分開：不用眼罩盔、長鬍、厚獸皮披風、暗紅赭黃；毛皮只有突擊兵肩上一圈短的山羊皮（灰白）。
## 跟 C 國分開：沒有毛邊兜帽、冰藍；輪廓是破邊短披肩＋斜背的繩圈。

const SETS := {
	# 輕步兵線
	"m_militia": ["armor_hill_tunic", "helm_knit_cap", "shield_wicker", "weapon_falchion"],
	"m_light_inf": ["armor_climber", "helm_short_hood", "shield_plank_goat", "weapon_ice_axe"],
	"m_assault": ["armor_raider", "helm_goat_cap", "shield_iron_goat", "javelins_hip", "weapon_mountain_sword"],
	"m_serpent": ["armor_shadow", "helm_shadow_hood", "weapon_serpent_blades"],
	# 長槍線
	"m_spearman": ["armor_studded_coat", "helm_iron_cap", "shield_ridge", "weapon_spear_hook"],
	"m_pass_guard": ["armor_pass_guard", "helm_pass_guard", "shield_pass", "weapon_spear_pass"],
	# 弩兵線
	"m_xbow": ["armor_hunter", "helm_flap_cap", "quiver_hide", "weapon_xbow_hunter", "weapon_knife"],
	"m_light_xbow": ["armor_xbow_vest", "helm_leather_hood", "quiver_hide", "shield_wicker", "weapon_xbow_light", "weapon_long_knife"],
	"m_patrol_xbow": ["armor_patrol", "helm_patrol_hood", "quiver_double", "shield_buckler", "weapon_xbow_patrol", "weapon_long_knife"],
	"m_falcon": ["armor_falcon", "helm_falcon", "quiver_double", "shield_falcon", "weapon_xbow_falcon", "weapon_falcon_knife"],
	# 騎兵線
	"m_scout": ["armor_scout", "helm_felt_hat", "shield_wicker_cav", "weapon_falchion"],
	"m_trade_cav": ["armor_trade_rider", "helm_trade_cowl", "shield_trade", "weapon_mountain_sword"],
}
## 沿用通用兵器的兵種（沒有：全部用自己的武器）
const KEEP_PARTS := {}

const SAGE := Color(0.22, 0.28, 0.22)         # 灰綠粗布（主色）
const SAGE_D := Color(0.13, 0.17, 0.14)
const STONE := Color(0.36, 0.37, 0.36)        # 岩灰羊毛
const STONE_D := Color(0.21, 0.22, 0.225)
const HIDE := Color(0.33, 0.20, 0.12)         # 棕皮
const HIDE_L := Color(0.43, 0.28, 0.17)
const HIDE_D := Color(0.18, 0.115, 0.08)
const ROPE := Color(0.62, 0.52, 0.34)         # 麻繩：身上最亮的一條，遠看認得出山民
const GOAT := Color(0.56, 0.54, 0.48)         # 山羊皮
const GOAT_D := Color(0.36, 0.34, 0.30)
const HAIR := Color(0.17, 0.12, 0.09)
const MOSS := Color(0.225, 0.250, 0.190)      # 蛇影刺客：深苔綠
const MOSS_D := Color(0.135, 0.150, 0.118)
const FEATHER := Color(0.47, 0.49, 0.51)      # 灰隼：淺灰羽毛、深灰羽尖
const FEATHER_D := Color(0.23, 0.24, 0.27)


# ---------------------------------------------------------------------------
# 共用
# ---------------------------------------------------------------------------
static func _man(root: Node3D, stubble := false) -> Node3D:
	var head := _j(root, "Head")
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "Hair", [[0.20, 0.140, 0.146, -0.01], [0.02, 0.148, 0.150, -0.015]], HAIR, Vector2(1.1, TAU - 1.1))
	if stubble:
		_ball(head, "Beard", Vector3(0.20, 0.11, 0.12), Vector3(0, 0.005, 0.085), HAIR)
	return head


static func _waist(root: Node3D, r: Vector2, c := HIDE_D) -> void:
	var hips := _j(root, "Hips")
	_loft(hips, "Belt", [[0.13, r.x, r.y], [0.05, r.x + 0.006, r.y + 0.006]], c)
	_ball(hips, "MetalBuckle", Vector3(0.09, 0.09, 0.04), Vector3(0, 0.088, r.y + 0.004), IRON)


## 左腰掛的一捆麻繩
static func _coil(root: Node3D, x: float) -> void:
	var c := ProceduralRigs._joint(_j(root, "Hips"), "RopeCoil", Vector3(x * 0.92, -0.07, 0.15))
	c.rotation_degrees = Vector3(0, -48, 0)
	for k in 12:
		var a := TAU * k / 12.0
		_ball(c, "Rope", Vector3(0.05, 0.070, 0.070), Vector3(0, cos(a) * 0.125, sin(a) * 0.085), ROPE if k % 3 else ROPE.darkened(0.3))
	_box(c, "Strap", Vector3(0.055, 0.07, 0.05), Vector3(0, 0.125, 0), HIDE_D)


## 斜背在胸前的麻繩：右肩到左腰，前後都看得到
static func _rope_sling(spine: Node3D, r: Vector2) -> void:
	for k in 26:
		var a := TAU * k / 26.0
		_ball(spine, "Rope", Vector3(0.055, 0.062, 0.055), Vector3(sin(a) * r.x, 0.215 - 0.80 * sin(a) * r.x, cos(a) * r.y), ROPE if k % 3 else ROPE.darkened(0.3))


## 短披肩：蓋到上臂、下緣剪成一塊一塊長短不齊的破邊
static func _capelet(spine: Node3D, r: Vector2, low: float, c: Color, edge: Color, collar := true) -> void:
	_loft(spine, "Cape", [[0.53, 0.115, 0.115], [0.485, r.x * 0.72, r.y * 0.80], [0.43, r.x * 0.96, r.y * 0.96], [low, r.x * 1.03, r.y * 1.08]], c, Vector2(-PI, PI), 18)
	for k in 16:
		var a := TAU * (k + 0.5) / 16.0
		var h := 0.075 + 0.032 * (k * 5 % 3)
		_box(spine, "Cape", Vector3(0.118, h, 0.022), Vector3(sin(a) * r.x * 1.02, low - h * 0.40, cos(a) * r.y * 1.07), c if k % 3 else edge, Vector3(0, rad_to_deg(atan2(sin(a) / r.x, cos(a) / r.y)), 0))
	if collar:
		_loft(spine, "Scarf", [[0.560, 0.115, 0.115], [0.515, 0.165, 0.150], [0.475, 0.150, 0.135]], edge)


## 小腿的綁帶與翻折的靴口
static func _boots(root: Node3D, wrap: Color, cuff: Color) -> void:
	for s in ["L", "R"]:
		var knee := _j(root, "Knee" + s)
		for y in [-0.12, -0.23]:
			_loft(knee, "Wrap", [[y, 0.100, 0.110], [y - 0.04, 0.095, 0.104]], wrap)
		_loft(knee, "Boot", [[0.0, 0.105, 0.115], [-0.07, 0.112, 0.122]], cuff)


## 兜帽：前緣往前罩住額頭，圓頂、尖角往後垂；陣營色放在脖子上（繞在額頭會看成頭盔）；face = 開口半角（越小露越少）
static func _cowl(head: Node3D, c: Color, edge: Color, face := 0.80, peak := 0.0) -> void:
	_loft(head, "Cape", [[0.405, 0.012, 0.004, -0.175], [0.402, 0.072, 0.050, -0.120], [0.365, 0.122, 0.128, -0.050], [0.29, 0.155, 0.168, -0.012], [0.225, 0.165, 0.175 + peak * 0.4]], c)
	_loft(head, "Cape", [[0.23, 0.165, 0.172], [0.08, 0.176, 0.172, -0.01], [-0.07, 0.195, 0.175, -0.02]], c, Vector2(face, TAU - face))
	_loft(head, "CapeRim", [[0.268, 0.160, 0.172 + peak * 0.5], [0.225, 0.171, 0.184 + peak]], edge, Vector2(-1.5, 1.5))


## 兜帽兵的陣營色：脖子一圈布巾，背後垂兩條尾巴
static func _team_scarf(root: Node3D) -> void:
	var spine := _j(root, "Spine")
	_loft(spine, "TeamScarf", [[0.560, 0.150, 0.160], [0.520, 0.200, 0.180], [0.480, 0.200, 0.172]], TEAM)
	for k in 2:
		_box(spine, "TeamTail", Vector3(0.095, 0.17, 0.03), Vector3(0.03 + 0.05 * k, 0.43 - 0.13 * k, -0.225 - 0.012 * k), TEAM, Vector3(7, 0, 8))


## 帽子外面一圈陣營色布帶，腦後兩條尾巴
static func _team_band(head: Node3D, y: float, rx: float, rz: float) -> void:
	_loft(head, "TeamBand", [[y + 0.022, rx, rz, -0.008], [y - 0.022, rx + 0.008, rz + 0.008, -0.008]], TEAM)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.085, 0.13, 0.03), Vector3(0.02 * k, y - 0.07 - 0.11 * k, -rz - 0.045 - 0.02 * k), TEAM, Vector3(12, 0, 6))


# ---------------------------------------------------------------------------
# 輕步兵線
# ---------------------------------------------------------------------------
## 岩灰粗布衣、灰綠長褲、腰間一捆繩，沒有甲（山民）
static func armor_hill_tunic(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": STONE, "fore": SKIN, "glove": SKIN, "thigh": SAGE_D, "shin": STONE_D, "boot": HIDE_D, "w": 0.96})
	_boots(root, HIDE_L, HIDE)
	_loft(spine, "Tunic", [[0.48, 0.12, 0.11], [0.41, 0.195, 0.142], [0.22, 0.20, 0.168], [0.0, 0.176, 0.152]], STONE)
	_box(spine, "Tunic", Vector3(0.05, 0.17, 0.02), Vector3(0, 0.36, 0.150), SAGE_D, Vector3(-12, 0, 0))
	_loft(hips, "Tunic", [[0.06, 0.176, 0.152], [-0.25, 0.240, 0.210]], STONE)
	_loft(hips, "TunicHem", [[-0.21, 0.238, 0.208], [-0.27, 0.248, 0.218]], STONE_D)
	_loft(spine, "Scarf", [[0.545, 0.115, 0.115], [0.49, 0.170, 0.150], [0.44, 0.150, 0.135]], SAGE)
	_waist(root, Vector2(0.186, 0.160), HIDE)
	_coil(root, 0.235)
	_sash(root, 0.195)


## 皮背心、灰綠短衣、斜背麻繩（山地輕步兵）
static func armor_climber(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SAGE, "fore": HIDE, "glove": HIDE_D, "thigh": STONE_D, "shin": HIDE, "boot": HIDE_D, "w": 1.0})
	_boots(root, HIDE_L, HIDE)
	_loft(spine, "Pad", [[0.47, 0.13, 0.12], [0.41, 0.203, 0.150], [0.22, 0.208, 0.175], [0.0, 0.185, 0.160]], HIDE)
	for y in [0.10, 0.24]:
		_box(spine, "MetalStud", Vector3(0.30, 0.022, 0.02), Vector3(0, y, 0.176), IRON)
	_loft(hips, "Tunic", [[0.05, 0.182, 0.158], [-0.30, 0.255, 0.225]], SAGE)
	_loft(hips, "Pad", [[0.05, 0.192, 0.168], [-0.13, 0.225, 0.198]], HIDE)
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "Pad", Vector3(0.21, 0.15, 0.23), Vector3(0, 0.03, 0), HIDE_L)
	_rope_sling(spine, Vector2(0.232, 0.196))
	_waist(root, Vector2(0.198, 0.172))
	_coil(root, 0.245)
	_sash(root, 0.205)


## 鉚釘皮甲、兩排皮護肩、肩上一圈短山羊皮（山嶺突擊兵）
static func armor_raider(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SAGE, "fore": HIDE, "glove": HIDE_D, "thigh": STONE_D, "shin": HIDE_D, "boot": HIDE_D, "w": 1.08})
	_boots(root, HIDE_L, GOAT_D)
	_loft(spine, "Pad", [[0.47, 0.13, 0.12], [0.41, 0.218, 0.156], [0.22, 0.222, 0.182], [0.0, 0.198, 0.168]], HIDE)
	for y in [0.06, 0.17, 0.28]:
		_loft(spine, "MetalStud", [[y, 0.221, 0.186], [y - 0.020, 0.221, 0.186]], IRON, Vector2(-1.1, 1.1))
	_box(spine, "Strap", Vector3(0.06, 0.60, 0.385), Vector3(0, 0.21, 0), HIDE_D, Vector3(0, 0, 33))
	_rope_sling(spine, Vector2(0.232, 0.196))
	_loft(hips, "Tunic", [[0.04, 0.19, 0.165], [-0.36, 0.270, 0.240]], SAGE)
	_lames(hips, "PadSkirt", [0.05, 0.205, 0.178], [-0.22, 0.262, 0.232], 2, HIDE, HIDE_L)
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "Pad", [0.06, 0.110, 0.118], [-0.15, 0.128, 0.134], 3, HIDE_L, HIDE)
	_loft(spine, "PeltCollar", [[0.54, 0.12, 0.115], [0.47, 0.235, 0.170], [0.385, 0.292, 0.205]], GOAT_D)
	for row in 2:
		for k in 16:
			var a := TAU * (k + 0.5 * row) / 16.0
			var w := 0.105 + 0.02 * (k % 3)
			_ball(spine, "Pelt", Vector3(w, 0.15 + 0.02 * (k % 2), 0.075), Vector3(sin(a) * (0.292 - 0.055 * row), 0.375 + 0.075 * row, cos(a) * (0.205 - 0.035 * row)), GOAT if row else GOAT.darkened(0.22), Vector3(0, rad_to_deg(a), 0))
	_waist(root, Vector2(0.212, 0.184))
	_coil(root, 0.255)
	_sash(root, 0.215)


## 深苔綠的貼身布衣、交叉皮帶、破碎下襬、皮護膝（蛇影刺客）
static func armor_shadow(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": MOSS, "fore": HIDE, "glove": HIDE_D, "thigh": MOSS_D, "shin": MOSS_D, "boot": HIDE_D, "w": 0.94})
	_boots(root, HIDE, MOSS)
	_loft(spine, "Tunic", [[0.48, 0.12, 0.11], [0.41, 0.192, 0.140], [0.24, 0.188, 0.158], [0.0, 0.158, 0.138]], MOSS)
	_box(spine, "Tunic", Vector3(0.10, 0.42, 0.02), Vector3(0.02, 0.24, 0.152), MOSS.lightened(0.10), Vector3(-6, 0, 20))
	for m in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.045, 0.42, 0.335), Vector3(0, 0.17, 0), HIDE, Vector3(0, 0, 33 * m))
	_ball(spine, "MetalRing", Vector3(0.08, 0.08, 0.03), Vector3(0, 0.17, 0.172), IRON)
	# 長短不一的破布條：前後左右都有，跑起來輪廓是碎的
	for k in 10:
		var a := TAU * (k + 0.5) / 10.0
		var h := 0.26 + 0.075 * (k * 7 % 4)
		_box(hips, "Skirt", Vector3(0.120, h, 0.02), Vector3(sin(a) * 0.205, 0.05 - h * 0.5, cos(a) * 0.180), MOSS if k % 2 else MOSS_D, Vector3(-9 * cos(a), rad_to_deg(a), 9 * sin(a)))
	_loft(hips, "Tunic", [[0.06, 0.165, 0.145], [-0.14, 0.200, 0.176]], MOSS_D)
	_waist(root, Vector2(0.172, 0.150), HIDE)
	_coil(root, 0.215)
	for s in ["L", "R"]:
		_ball(_j(root, "Knee" + s), "Pad", Vector3(0.19, 0.16, 0.19), Vector3(0, 0.02, 0.03), HIDE)
		_lames(_j(root, "Shoulder" + s), "Pad", [0.06, 0.092, 0.100], [-0.08, 0.108, 0.114], 2, HIDE, HIDE_D)
	_sash(root, 0.185)


## 灰綠編織帽、耳邊頭髮（山民）
static func helm_knit_cap(root: Node3D) -> void:
	var head := _man(root, true)
	_loft(head, "Tunic", [[0.40, 0.03, 0.03, -0.03], [0.375, 0.085, 0.09, -0.02], [0.29, 0.142, 0.148, -0.01], [0.21, 0.152, 0.158]], SAGE)
	_loft(head, "TunicRim", [[0.245, 0.155, 0.161], [0.200, 0.158, 0.164]], SAGE_D)
	_team_band(head, 0.272, 0.150, 0.156)


## 皮兜帽接短披肩（山地輕步兵）
static func helm_short_hood(root: Node3D) -> void:
	var head := _man(root, true)
	_cowl(head, STONE, STONE_D)
	_team_scarf(root)
	_capelet(_j(root, "Spine"), Vector2(0.300, 0.205), 0.34, STONE, STONE_D)


## 鐵箍皮盔：露臉、前額一塊山羊頭骨形鐵片、兩側皮護頰，頂上一撮羊毛（山嶺突擊兵；不用眼罩盔）
static func helm_goat_cap(root: Node3D) -> void:
	var head := _man(root, true)
	_loft(head, "Pad", [[0.42, 0.02, 0.02], [0.385, 0.088, 0.093], [0.29, 0.150, 0.156], [0.19, 0.164, 0.170]], HIDE)
	for r in [0.0, 90.0]:
		_loft(head, "MetalBand", [[0.030, 0.158, 0.232, 0.0], [-0.030, 0.158, 0.232, 0.0]], IRON, Vector2(-PI * 0.5, PI * 0.5), 12).transform = Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)).rotated(Vector3.UP, deg_to_rad(r)), Vector3(0, 0.195, 0))
	_loft(head, "MetalBrow", [[0.232, 0.166, 0.172], [0.182, 0.171, 0.178]], IRON)
	_slab(head, "MetalFront", [[-0.055, 0.30], [0.055, 0.30], [0.045, 0.22], [0.0, 0.135], [-0.045, 0.22]], IRON.lightened(0.12), "blade", 0.180, 0.018)
	for m in [1.0, -1.0]:
		_box(head, "PadCheek", Vector3(0.03, 0.17, 0.12), Vector3(0.152 * m, 0.095, 0.035), HIDE_L, Vector3(0, 0, 6 * m))
	_loft(head, "Pelt", [[0.055, 0.155, 0.262, 0.0], [-0.055, 0.155, 0.262, 0.0]], GOAT, Vector2(-1.35, 0.85), 10).transform = Transform3D(Basis.from_euler(Vector3(-PI * 0.5, 0, 0)).rotated(Vector3.UP, PI * 0.5), Vector3(0, 0.185, 0))
	for k in 2:
		_box(head, "TeamTail", Vector3(0.10, 0.15, 0.03), Vector3(0.02 * k, 0.20 - 0.12 * k, -0.20 - 0.02 * k), TEAM, Vector3(12, 0, 6))
	_loft(head, "TeamBand", [[0.268, 0.158, 0.164], [0.234, 0.168, 0.174]], TEAM)


## 深兜帽、蒙面布，只露一條眼睛；寬圍巾垂到胸前（蛇影刺客）
static func helm_shadow_hood(root: Node3D) -> void:
	var head := _man(root)
	_cowl(head, MOSS, MOSS_D, 0.66, 0.030)
	_loft(head, "Scarf", [[0.095, 0.138, 0.148], [0.02, 0.150, 0.158], [-0.07, 0.15, 0.15]], MOSS.lightened(0.07))
	_team_scarf(root)
	var spine := _j(root, "Spine")
	_capelet(spine, Vector2(0.278, 0.190), 0.37, MOSS, MOSS_D, false)
	_loft(spine, "Scarf", [[0.50, 0.20, 0.175], [0.455, 0.225, 0.190], [0.40, 0.200, 0.175]], MOSS.lightened(0.07))


## 編柳小圓盾、皮邊（山民、山嶺弩兵）
static func _wicker(root: Node3D, r: float) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(r * 0.94, r * 0.94, -0.02), HIDE_D, "shield", 0.015, 0.02)
	_slab(mt, "Rim", _oval(r, r, -0.02), HIDE, "shield", 0.03, 0.035)
	for k in 4:
		var s := 0.90 - 0.21 * k
		_slab(mt, "Wrap", _oval(r * s, r * s, -0.02), ROPE.darkened(0.42 if k % 2 else 0.22), "shield", 0.045 + 0.012 * k, 0.035)
	_box(mt, "TeamBand", Vector3(0.03, r * 0.95, 0.07), Vector3(0.105, 0, r * 0.52), TEAM)


static func shield_wicker(root: Node3D) -> void:
	_wicker(root, 0.27)


static func shield_wicker_cav(root: Node3D) -> void:
	_wicker(root, 0.29)


## 山羊角圖案：兩支往外彎的角＋中間一塊臉。at = 離盾面多遠、s = 大小
static func _goat(mt: Node3D, at: float, s: float, c: Color, z := 0.0) -> void:
	_slab(mt, "Mark", [[-0.05 * s, z + 0.05 * s], [0.05 * s, z + 0.05 * s], [0.0, z - 0.17 * s]], c, "shield", at, 0.012)
	for m in [1.0, -1.0]:
		for q in [[0.055, 0.085, 0.10, 28.0], [0.125, 0.125, 0.10, 70.0], [0.180, 0.085, 0.09, 130.0]]:
			_box(mt, "Mark", Vector3(0.014, 0.050 * s, q[2] * s), Vector3(at + 0.012, q[0] * m * s, z + q[1] * s), c, Vector3(-q[3] * m, 0, 0))


## 灰綠木板小圓盾、一對山羊角（山地輕步兵）
static func shield_plank_goat(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.27, 0.27, -0.02), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", _oval(0.29, 0.29, -0.02), HIDE_D, "shield", 0.03, 0.035)
	_slab(mt, "Face", _oval(0.255, 0.255, -0.02), SAGE, "shield", 0.045, 0.035)
	_goat(mt, 0.082, 1.0, GOAT, -0.03)
	_box(mt, "TeamBand", Vector3(0.03, 0.26, 0.065), Vector3(0.080, 0, 0.165), TEAM)


## 鐵邊小圓盾、岩灰面、羊角加鐵盾心（山嶺突擊兵）
static func shield_iron_goat(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.29, 0.29, -0.02), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.305, 0.305, -0.02), IRON, "shield", 0.03, 0.04)
	_slab(mt, "Face", _oval(0.262, 0.262, -0.02), SAGE_D, "shield", 0.045, 0.04)
	_goat(mt, 0.086, 1.12, GOAT, -0.02)
	_box(mt, "TeamBand", Vector3(0.03, 0.28, 0.07), Vector3(0.084, 0, 0.175), TEAM)
	_slab(mt, "MetalBoss", _oval(0.055, 0.055, -0.05), IRON.lightened(0.15), "shield", 0.105, 0.05)


## 寬短砍刀（山民、山地斥候）
static func weapon_falchion(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.021, 0.023, 0.17, Vector3(0, -0.02, 0), HIDE_D)
	_box(w, "MetalGuard", Vector3(0.11, 0.03, 0.05), Vector3(0, 0.08, 0), IRON)
	_slab(w, "MetalBlade", [[-0.028, 0.09], [0.034, 0.09], [0.058, 0.55], [0.040, 0.68], [-0.026, 0.76]], BLADE, "blade", 0.0, 0.012)


## 山地直劍：鐵護手往上翹、綠柄（山嶺突擊兵、商路騎兵）
static func weapon_mountain_sword(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.021, 0.022, 0.18, Vector3(0, -0.02, 0), SAGE_D)
	_ball(w, "MetalPommel", Vector3(0.065, 0.065, 0.05), Vector3(0, -0.135, 0), IRON)
	for m in [1.0, -1.0]:
		_box(w, "MetalGuard", Vector3(0.10, 0.034, 0.05), Vector3(0.045 * m, 0.095, 0), IRON, Vector3(0, 0, 16 * m))
	_slab(w, "MetalBlade", [[-0.036, 0.10], [0.036, 0.10], [0.032, 0.70], [0.0, 0.88], [-0.032, 0.70]], BLADE, "blade", 0.0, 0.014)


## 登山斧：一邊斧刃、一邊往下彎的長鑿（山地輕步兵）
static func weapon_ice_axe(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "AxeHS__Haft", 0.021, 0.023, 0.68, Vector3(0, 0.23, 0), WOOD)
	_cyl(w, "AxeHS__Wrap", 0.029, 0.029, 0.13, Vector3(0, -0.02, 0), ROPE)
	_box(w, "AxeHS__MetalCheek", Vector3(0.09, 0.085, 0.05), Vector3(0, 0.52, 0), IRON)
	_slab(w, "AxeHS__MetalBlade", [[0.02, 0.555], [0.15, 0.605], [0.175, 0.51], [0.14, 0.40], [0.02, 0.485]], BLADE, "blade", 0.0, 0.015)
	_slab(w, "AxeHS__MetalPick", [[-0.02, 0.555], [-0.02, 0.50], [-0.13, 0.475], [-0.21, 0.40], [-0.15, 0.525]], BLADE, "blade", 0.0, 0.015)


## 蛇形彎刃：右手一把是武器，左手一把只是外觀（遊戲沒有雙持）
static func _serpent(w: Node3D, tag: String) -> void:
	_cyl(w, tag + "Grip", 0.019, 0.021, 0.15, Vector3(0, -0.02, 0), HIDE_D)
	_box(w, tag + "MetalGuard", Vector3(0.13, 0.030, 0.045), Vector3(0, 0.065, 0), IRON, Vector3(0, 0, 14))
	var n := 5
	for k in n:
		var t0 := float(k) / n
		var t1 := float(k + 1) / n
		var x0 := -0.035 * sin(t0 * PI) + 0.13 * t0 * t0 * t0
		var x1 := -0.035 * sin(t1 * PI) + 0.13 * t1 * t1 * t1
		var h0 := 0.030 + 0.016 * sin(t0 * PI)
		var h1 := (0.030 + 0.016 * sin(t1 * PI)) if k < n - 1 else 0.004
		_slab(w, tag + "MetalBlade", [[x0 - h0, 0.075 + 0.56 * t0], [x0 + h0, 0.075 + 0.56 * t0], [x1 + h1, 0.075 + 0.56 * t1], [x1 - h1, 0.075 + 0.56 * t1]], BLADE, "blade", 0.0, 0.012)


static func weapon_serpent_blades(root: Node3D) -> void:
	_serpent(_j(root, "WeaponMount"), "")
	var off := ProceduralRigs._joint(_j(root, "HandL"), "OffHand", Vector3(0, -0.04, 0.02))
	off.rotation_degrees = Vector3(212, 0, 0)       # 刀尖朝前下方
	_serpent(off, "Off")


# ---------------------------------------------------------------------------
# 長槍線
# ---------------------------------------------------------------------------
## 鉚釘皮長衣、灰綠袖子（山地槍兵）
static func armor_studded_coat(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SAGE, "fore": HIDE, "glove": HIDE_D, "thigh": STONE_D, "shin": HIDE_D, "boot": HIDE_D, "w": 1.02})
	_boots(root, HIDE, HIDE_L)
	_loft(spine, "Coat", [[0.48, 0.12, 0.11], [0.41, 0.206, 0.150], [0.22, 0.212, 0.176], [0.0, 0.190, 0.162]], STONE)
	_loft(hips, "Coat", [[0.05, 0.190, 0.164], [-0.34, 0.265, 0.235]], STONE, Vector2(0.28, TAU - 0.28), 18)
	_loft(hips, "Tunic", [[0.04, 0.18, 0.155], [-0.25, 0.235, 0.205]], SAGE_D)
	_loft(spine, "Pad", [[0.34, 0.216, 0.176], [0.04, 0.202, 0.175]], HIDE)
	for y in [0.31, 0.20, 0.09]:
		_loft(spine, "MetalStud", [[y, 0.219, 0.182], [y - 0.02, 0.219, 0.182]], IRON)
	for m in [1.0, -1.0]:
		_box(spine, "Strap", Vector3(0.05, 0.15, 0.33), Vector3(0.13 * m, 0.40, 0), HIDE_D, Vector3(0, 0, -8 * m))
	_loft(spine, "Scarf", [[0.555, 0.115, 0.115], [0.49, 0.185, 0.160], [0.43, 0.160, 0.140]], SAGE)
	_waist(root, Vector2(0.203, 0.176))
	_coil(root, 0.245)
	_sash(root, 0.210)


## 鎖子甲外罩厚皮甲片、鐵肩、石灰短披肩（隘口守衛：全線最厚重）
static func armor_pass_guard(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": MAIL, "arm_n": "MailUpper", "fore": IRON, "fore_n": "MetalBracer", "glove": HIDE_D, "thigh": STONE_D, "shin": IRON, "shin_n": "MetalGreave", "boot": HIDE_D, "w": 1.12})
	_loft(spine, "Mail", [[0.49, 0.12, 0.11], [0.42, 0.226, 0.156], [0.0, 0.205, 0.172]], MAIL)
	_lames(spine, "PadPlates", [0.40, 0.222, 0.165], [0.0, 0.226, 0.188], 4, HIDE_L, HIDE)
	for y in [0.365, 0.265, 0.165, 0.065]:
		_loft(spine, "MetalStud", [[y, 0.236, 0.190], [y - 0.018, 0.236, 0.192]], IRON, Vector2(-1.2, 1.2))
	_loft(hips, "Tunic", [[0.04, 0.20, 0.172], [-0.42, 0.288, 0.256]], SAGE)
	_loft(hips, "TunicHem", [[-0.38, 0.286, 0.254], [-0.45, 0.298, 0.266]], STONE)
	_loft(hips, "MailSkirt", [[0.05, 0.218, 0.186], [-0.29, 0.278, 0.246]], MAIL)
	_lames(hips, "PadSkirt", [0.05, 0.230, 0.200], [-0.17, 0.268, 0.238], 2, HIDE, HIDE_L)
	_waist(root, Vector2(0.240, 0.208))
	for s in ["L", "R"]:
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.21, 0.17, 0.22), Vector3(0, 0.02, 0.03), IRON)
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [0.07, 0.115, 0.122], [-0.17, 0.140, 0.146], 3, IRON, IRON_D)
	_capelet(spine, Vector2(0.245, 0.195), 0.420, STONE, STONE_D)
	_sash(root, 0.235)


## 圓鐵盔套在布頭巾外（山地槍兵）
static func helm_iron_cap(root: Node3D) -> void:
	var head := _man(root, true)
	_loft(head, "Scarf", [[0.22, 0.158, 0.162, -0.008], [0.05, 0.166, 0.164, -0.012], [-0.07, 0.180, 0.170, -0.015]], SAGE, Vector2(0.85, TAU - 0.85))
	_loft(head, "MetalSkull", [[0.40, 0.02, 0.02], [0.37, 0.086, 0.09], [0.29, 0.146, 0.152], [0.20, 0.164, 0.170]], IRON)
	_loft(head, "MetalBrow", [[0.225, 0.166, 0.172], [0.180, 0.180, 0.188]], IRON_D)
	_team_band(head, 0.262, 0.160, 0.166)


## 高脊尖盔、寬簷、鐵護頰、鎖子護頸：側面像山峰（隘口守衛）
static func helm_pass_guard(root: Node3D) -> void:
	var head := _man(root, true)
	_loft(head, "Mail", [[0.19, 0.165, 0.170], [0.02, 0.182, 0.184], [-0.09, 0.225, 0.205]], MAIL, Vector2(0.72, TAU - 0.72))
	_loft(head, "MetalSkull", [[0.52, 0.012, 0.03, -0.02], [0.45, 0.055, 0.080, -0.01], [0.34, 0.130, 0.150], [0.21, 0.170, 0.178]], IRON)
	_loft(head, "MetalBrim", [[0.235, 0.172, 0.180], [0.195, 0.212, 0.226]], IRON_D)
	_box(head, "MetalRidge", Vector3(0.032, 0.24, 0.035), Vector3(0, 0.375, 0.105), IRON.lightened(0.15), Vector3(-33, 0, 0))
	_box(head, "MetalRidge", Vector3(0.032, 0.24, 0.035), Vector3(0, 0.375, -0.115), IRON.lightened(0.15), Vector3(30, 0, 0))
	for m in [1.0, -1.0]:
		_box(head, "MetalCheek", Vector3(0.03, 0.18, 0.12), Vector3(0.158 * m, 0.095, 0.060), IRON, Vector3(0, -14 * m, 5 * m))
	_team_band(head, 0.275, 0.162, 0.170)


## 尖頂盾的外框：上緣像一座山峰
static func _peak(hw: float, top: float, shoulder: float, low: float) -> Array:
	return [[0.0, top], [hw * 0.45, shoulder + (top - shoulder) * 0.42], [hw, shoulder], [hw * 0.96, low * 0.35], [hw * 0.62, low * 0.78], [0.0, low], [-hw * 0.62, low * 0.78], [-hw * 0.96, low * 0.35], [-hw, shoulder], [-hw * 0.45, shoulder + (top - shoulder) * 0.42]]


## 山形雪頂：盾面上緣的淺色三角
static func _snow_peak(mt: Node3D, hw: float, z: float, h: float, at: float, c: Color) -> void:
	_slab(mt, "Mark", [[-hw, z - h], [0.0, z], [hw, z - h], [hw * 0.45, z - h * 0.72], [0.0, z - h * 1.15], [-hw * 0.45, z - h * 0.72]], c, "shield", at, 0.012)


## 長形木盾、灰綠面、淺色山峰（山地槍兵）
static func shield_ridge(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _peak(0.27, 0.40, 0.29, -0.46)
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", o, HIDE_D, "shield", 0.03, 0.035)
	_slab(mt, "Face", _scaled(o, 0.88), SAGE, "shield", 0.045, 0.04)
	_snow_peak(mt, 0.17, 0.12, 0.20, 0.084, GOAT)
	_box(mt, "TeamBand", Vector3(0.03, 0.40, 0.085), Vector3(0.082, 0, 0.20), TEAM)


## 大尖頂盾：鐵邊鐵條、岩灰面、兩座山峰（隘口守衛）
static func shield_pass(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _peak(0.35, 0.54, 0.40, -0.60)
	_slab(mt, "Back", _scaled(o, 0.95), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, IRON, "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(o, 0.89), STONE_D, "shield", 0.045, 0.045)
	_box(mt, "MetalBar", Vector3(0.025, 0.045, 0.86), Vector3(0.090, 0, -0.03), IRON)
	_snow_peak(mt, 0.24, 0.16, 0.24, 0.096, GOAT)
	_snow_peak(mt, 0.15, -0.14, 0.15, 0.096, SAGE.lightened(0.15))
	_box(mt, "TeamBand", Vector3(0.03, 0.52, 0.10), Vector3(0.090, 0, 0.27), TEAM)


## 長槍：hook = 槍頭下有一支倒鉤
static func _hill_spear(root: Node3D, haft: Color, wide: float, hook: bool) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Spear__Haft", 0.022, 0.024, 2.1, Vector3(0, 0.55, 0), haft)
	_cyl(w, "Spear__Wrap", 0.030, 0.030, 0.16, Vector3(0, 0.0, 0), ROPE)
	_cyl(w, "Spear__MetalCollar", 0.034, 0.034, 0.09, Vector3(0, 1.54, 0), IRON)
	_slab(w, "Spear__MetalBlade", [[-0.02, 1.56], [0.02, 1.56], [wide, 1.66], [0.0, 1.88], [-wide, 1.66]], BLADE, "blade", 0.0, 0.02)
	if hook:
		_slab(w, "Spear__MetalHook", [[0.02, 1.57], [0.02, 1.52], [0.13, 1.44], [0.15, 1.53]], BLADE, "blade", 0.0, 0.015)


static func weapon_spear_hook(root: Node3D) -> void:
	_hill_spear(root, WOOD, 0.044, true)


static func weapon_spear_pass(root: Node3D) -> void:
	_hill_spear(root, HIDE_D, 0.062, false)
	var w := _j(root, "WeaponMount")
	for m in [1.0, -1.0]:
		_box(w, "Spear__MetalWing", Vector3(0.10, 0.035, 0.03), Vector3(0.055 * m, 1.52, 0), IRON, Vector3(0, 0, 24 * m))


# ---------------------------------------------------------------------------
# 弩兵線
# ---------------------------------------------------------------------------
## 粗布衣外罩短羊皮背心（山地弩手）
static func armor_hunter(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SAGE, "fore": HIDE, "glove": SKIN, "thigh": STONE_D, "shin": HIDE, "boot": HIDE_D, "w": 0.94})
	_boots(root, ROPE.darkened(0.35), HIDE)
	_loft(spine, "Tunic", [[0.48, 0.12, 0.11], [0.41, 0.190, 0.140], [0.0, 0.172, 0.148]], SAGE)
	_loft(spine, "Pad", [[0.46, 0.150, 0.130], [0.40, 0.198, 0.150], [0.20, 0.204, 0.172], [0.02, 0.186, 0.160]], HIDE_L, Vector2(0.32, TAU - 0.32), 18)
	_loft(hips, "Tunic", [[0.05, 0.176, 0.152], [-0.27, 0.242, 0.212]], SAGE)
	_loft(hips, "TunicHem", [[-0.23, 0.240, 0.210], [-0.29, 0.250, 0.220]], SAGE_D)
	_waist(root, Vector2(0.188, 0.162))
	_coil(root, 0.235)
	_sash(root, 0.200)


## 皮背心、岩灰長袖、棕皮短披肩（山嶺弩兵；照概念圖輕弩兵）
static func armor_xbow_vest(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": STONE, "fore": HIDE, "glove": HIDE_D, "thigh": SAGE_D, "shin": HIDE, "boot": HIDE_D, "w": 0.99})
	_boots(root, HIDE_D, HIDE_L)
	_loft(spine, "Pad", [[0.47, 0.13, 0.12], [0.41, 0.200, 0.148], [0.22, 0.206, 0.174], [0.0, 0.184, 0.158]], HIDE)
	_loft(hips, "Tunic", [[0.05, 0.182, 0.158], [-0.33, 0.258, 0.228]], STONE)
	_loft(hips, "Pad", [[0.05, 0.194, 0.168], [-0.18, 0.238, 0.208]], HIDE, Vector2(0.26, TAU - 0.26), 18)
	_box(spine, "Strap", Vector3(0.045, 0.36, 0.02), Vector3(0, 0.19, 0.176), HIDE_D, Vector3(-3, 0, 0))
	_capelet(spine, Vector2(0.300, 0.205), 0.345, HIDE_L, HIDE_D)
	_waist(root, Vector2(0.200, 0.174))
	_coil(root, 0.245)
	_sash(root, 0.207)


## 鉚釘皮甲、灰綠長襬、雙層短披肩、斜背麻繩（巡山弩手）
static func armor_patrol(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SAGE, "fore": HIDE_L, "glove": HIDE_D, "thigh": STONE_D, "shin": HIDE_D, "boot": HIDE_D, "w": 1.02})
	_boots(root, HIDE, HIDE_L)
	_loft(spine, "Pad", [[0.47, 0.13, 0.12], [0.41, 0.206, 0.152], [0.22, 0.212, 0.178], [0.0, 0.190, 0.163]], HIDE)
	for y in [0.06, 0.16, 0.26]:
		_loft(spine, "MetalStud", [[y, 0.212, 0.183], [y - 0.02, 0.212, 0.183]], IRON)
	_loft(hips, "Tunic", [[0.05, 0.186, 0.162], [-0.40, 0.275, 0.245]], SAGE)
	_lames(hips, "PadSkirt", [0.05, 0.198, 0.173], [-0.22, 0.254, 0.224], 2, HIDE, HIDE_L)
	_rope_sling(spine, Vector2(0.232, 0.196))
	_capelet(spine, Vector2(0.318, 0.222), 0.285, SAGE, SAGE_D, false)
	_capelet(spine, Vector2(0.288, 0.200), 0.395, HIDE_L, HIDE_D)
	_waist(root, Vector2(0.207, 0.180))
	_coil(root, 0.250)
	_sash(root, 0.213)


## 灰羽披肩、鐵片護胸、岩灰長襬（灰隼弩手）
static func armor_falcon(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": STONE_D, "fore": IRON, "fore_n": "MetalBracer", "glove": HIDE_D, "thigh": STONE_D, "shin": HIDE_D, "boot": HIDE_D, "w": 1.05})
	_boots(root, STONE, FEATHER_D)
	_lames(spine, "MetalScale", [0.42, 0.204, 0.152], [0.0, 0.198, 0.170], 5, IRON, IRON_D)
	_loft(hips, "Tunic", [[0.05, 0.188, 0.164], [-0.44, 0.285, 0.255]], STONE)
	_loft(hips, "TunicHem", [[-0.40, 0.283, 0.253], [-0.47, 0.295, 0.265]], FEATHER_D)
	_lames(hips, "PadSkirt", [0.05, 0.204, 0.178], [-0.24, 0.262, 0.232], 3, HIDE_D, HIDE)
	_waist(root, Vector2(0.213, 0.185), HIDE)
	_coil(root, 0.255)
	# 三層羽毛：外層深、內層淺，背後最長
	_loft(spine, "Cape", [[0.53, 0.12, 0.115], [0.45, 0.24, 0.175], [0.29, 0.300, 0.230]], FEATHER_D)
	for row in 3:
		var n := 12
		for k in n:
			var a := TAU * (k + 0.5 * (row % 2)) / n
			var back := maxf(0.0, -cos(a))
			var h := 0.17 + 0.12 * back
			var r := 0.320 - 0.050 * row
			var y := 0.285 + 0.075 * row - 0.09 * back * (1.0 - row * 0.3)
			_ball(spine, "Cape", Vector3(0.125, h, 0.05), Vector3(sin(a) * r, y, cos(a) * r * 0.80), [FEATHER_D, FEATHER, FEATHER.lightened(0.16)][row], Vector3(0, rad_to_deg(a), 0))
	_loft(spine, "Scarf", [[0.56, 0.12, 0.12], [0.50, 0.17, 0.155], [0.455, 0.155, 0.14]], STONE_D)
	_sash(root, 0.235)


## 皮帽、垂耳（山地弩手）
static func helm_flap_cap(root: Node3D) -> void:
	var head := _man(root)
	_loft(head, "Pad", [[0.385, 0.03, 0.03], [0.355, 0.095, 0.10], [0.28, 0.146, 0.152], [0.20, 0.156, 0.162]], HIDE)
	_loft(head, "PadFlap", [[0.21, 0.158, 0.160], [0.04, 0.166, 0.156]], HIDE_L, Vector2(1.05, 2.15), 6)
	_loft(head, "PadFlap", [[0.21, 0.158, 0.160], [0.04, 0.166, 0.156]], HIDE_L, Vector2(TAU - 2.15, TAU - 1.05), 6)
	_loft(head, "PadRim", [[0.232, 0.157, 0.164], [0.192, 0.163, 0.170]], HIDE_L)
	_team_band(head, 0.268, 0.152, 0.159)


## 棕皮兜帽（山嶺弩兵）
static func helm_leather_hood(root: Node3D) -> void:
	var head := _man(root)
	_cowl(head, HIDE_L, HIDE_D)
	_box(head, "Strap", Vector3(0.02, 0.02, 0.22), Vector3(0, 0.392, -0.02), HIDE_D, Vector3(12, 0, 0))
	_team_scarf(root)


## 灰綠兜帽、裡面一頂鐵帽、蒙住下巴的圍巾（巡山弩手）
static func helm_patrol_hood(root: Node3D) -> void:
	var head := _man(root)
	_cowl(head, SAGE, SAGE_D, 0.80, 0.015)
	_loft(head, "MetalBrow", [[0.262, 0.158, 0.186], [0.215, 0.168, 0.202]], IRON, Vector2(-0.95, 0.95))
	_loft(head, "Scarf", [[0.065, 0.142, 0.150], [0.0, 0.152, 0.158], [-0.07, 0.15, 0.15]], HIDE_L)
	_team_scarf(root)


## 灰隼兜帽：前緣一塊往下勾的鐵喙、頭側羽毛往後掃（灰隼弩手）
static func helm_falcon(root: Node3D) -> void:
	var head := _man(root)
	_cowl(head, FEATHER, FEATHER_D, 0.76, 0.012)
	_loft(head, "Scarf", [[0.075, 0.142, 0.150], [0.0, 0.152, 0.158], [-0.07, 0.15, 0.15]], STONE_D)
	_loft(head, "MetalBrow", [[0.270, 0.162, 0.190], [0.222, 0.172, 0.204]], IRON_D, Vector2(-1.15, 1.15))
	_cyl(head, "MetalBeak", 0.004, 0.044, 0.12, Vector3(0, 0.215, 0.215), Color(0.42, 0.35, 0.20), Vector3(150, 0, 0))
	for m in [1.0, -1.0]:
		for k in 3:
			_ball(head, "Cape", Vector3(0.035, 0.085, 0.24 - 0.03 * k), Vector3(0.150 * m, 0.262 - 0.060 * k, -0.075 - 0.02 * k), [FEATHER.lightened(0.2), FEATHER_D, FEATHER][k], Vector3(10 - 8 * k, 14 * m, 0))
	_team_scarf(root)


## 掛在右腰的短矢袋
static func quiver_hide(root: Node3D) -> void:
	_quiver(root, HIDE_L, 0.30, ROPE)


## 右腰一袋、腰後再一袋（巡山弩手、灰隼弩手帶兩袋弩矢）
static func quiver_double(root: Node3D) -> void:
	_quiver(root, HIDE, 0.32, GOAT)
	var q := ProceduralRigs._joint(_j(root, "Hips"), "QuiverB", Vector3(-0.15, -0.03, -0.265))
	q.rotation_degrees = Vector3(10, 0, 42)
	_cyl(q, "Pad", 0.075, 0.058, 0.30, Vector3.ZERO, HIDE_L)
	_cyl(q, "PadRim", 0.082, 0.082, 0.045, Vector3(0, 0.135, 0), HIDE_D)
	for k in 4:
		_box(q, "Fletch", Vector3(0.03, 0.12, 0.03), Vector3(0.038 * cos(k * 1.6), 0.21, 0.038 * sin(k * 1.6)), GOAT)


## 斜背的投矛袋（山嶺突擊兵）
static func javelins_hip(root: Node3D) -> void:
	var q := ProceduralRigs._joint(_j(root, "Spine"), "JavelinCase", Vector3(-0.07, 0.17, -0.265))
	q.rotation_degrees = Vector3(0, 0, 27)
	_cyl(q, "Pad", 0.080, 0.066, 0.44, Vector3(0, -0.06, 0), HIDE)
	_cyl(q, "PadRim", 0.087, 0.087, 0.05, Vector3(0, 0.14, 0), HIDE_D)
	for k in 3:
		var at := Vector3(0.042 * cos(k * 2.1), 0.36 + 0.035 * k, 0.042 * sin(k * 2.1))
		_cyl(q, "Haft", 0.014, 0.014, 0.46, at, WOOD)
		_cyl(q, "MetalTip", 0.004, 0.027, 0.13, at + Vector3(0, 0.28, 0), IRON.lightened(0.15))


## 小皮盾、鐵盾心（巡山弩手）
static func shield_buckler(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.255, 0.255, -0.02), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.27, 0.27, -0.02), IRON, "shield", 0.03, 0.035)
	_slab(mt, "Face", _oval(0.235, 0.235, -0.02), HIDE, "shield", 0.045, 0.035)
	_goat(mt, 0.080, 0.90, GOAT, -0.03)
	_box(mt, "TeamBand", Vector3(0.03, 0.25, 0.06), Vector3(0.078, 0, 0.150), TEAM)


## 灰隼盾：淺灰面、深色展翅（灰隼弩手）
static func shield_falcon(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.27, 0.27, -0.02), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.285, 0.285, -0.02), IRON, "shield", 0.03, 0.04)
	_slab(mt, "Face", _oval(0.247, 0.247, -0.02), FEATHER, "shield", 0.045, 0.035)
	for m in [1.0, -1.0]:
		_slab(mt, "Mark", [[0.0, 0.0], [0.19 * m, 0.09], [0.17 * m, 0.0], [0.09 * m, -0.07]], FEATHER_D, "shield", 0.086, 0.012)
	_slab(mt, "Mark", [[-0.035, 0.03], [0.0, 0.07], [0.035, 0.03], [0.045, -0.17], [0.0, -0.13], [-0.045, -0.17]], FEATHER_D, "shield", 0.086, 0.014)
	_box(mt, "TeamBand", Vector3(0.03, 0.26, 0.06), Vector3(0.080, 0, 0.165), TEAM)


## 弩（圖層名 Xbow_）：握法與長度跟通用的弩一樣，弩臂比各國的細而彎。stock 弩身、prod 弩臂、span 單邊長、thick 粗細
static func _xbow(root: Node3D, stock: Color, prod: Color, span: float, thick: float, prod_n := "MetalProd") -> Node3D:
	var w := _j(root, "WeaponMount")
	_box(w, "Xbow__Stock", Vector3(0.058, 0.78, 0.065), Vector3(0, 0.2, 0), stock)
	_box(w, "Xbow__Butt", Vector3(0.068, 0.15, 0.10), Vector3(0, -0.15, -0.02), stock)
	for s in [1.0, -1.0]:
		_box(w, "Xbow__" + prod_n, Vector3(span * 0.56, thick, thick), Vector3(span * 0.26 * s, 0.555, 0), prod, Vector3(0, 0, -8 * s))
		_box(w, "Xbow__" + prod_n, Vector3(span * 0.54, thick * 0.8, thick * 0.8), Vector3(span * 0.74 * s, 0.555 - span * 0.20, 0), prod, Vector3(0, 0, -30 * s))
	_box(w, "Xbow__String", Vector3(span * 1.88, 0.014, 0.014), Vector3(0, 0.555 - span * 0.35, 0.02), Color(0.72, 0.68, 0.56))
	_box(w, "Xbow__MetalStirrup", Vector3(0.13, 0.028, 0.028), Vector3(0, 0.655, 0), IRON)
	_cyl(w, "Xbow__Bolt", 0.011, 0.011, 0.34, Vector3(0, 0.42, 0.050), WOOD)
	_cyl(w, "Xbow__MetalHead", 0.0, 0.028, 0.07, Vector3(0, 0.62, 0.050), BLADE)
	return w


## 獵弩：整把木頭（山地弩手）
static func weapon_xbow_hunter(root: Node3D) -> void:
	_xbow(root, WOOD, HIDE_D, 0.40, 0.040, "Prod")


## 輕弩：木身、細鐵臂（山嶺弩兵）
static func weapon_xbow_light(root: Node3D) -> void:
	_xbow(root, WOOD, IRON, 0.36, 0.034)


## 輕弩：深色弩身、纏麻繩（巡山弩手）
static func weapon_xbow_patrol(root: Node3D) -> void:
	var w := _xbow(root, HIDE_D, IRON.lightened(0.12), 0.38, 0.036)
	for y in [0.06, 0.34]:
		_box(w, "Xbow__Wrap", Vector3(0.070, 0.06, 0.078), Vector3(0, y, 0), ROPE)


## 精製輕弩：灰白弩身、亮鋼弩臂、尾端掛兩根羽毛（灰隼弩手）
static func weapon_xbow_falcon(root: Node3D) -> void:
	var w := _xbow(root, FEATHER_D, Color(0.58, 0.62, 0.68), 0.41, 0.040)
	for y in [0.06, 0.34]:
		_box(w, "Xbow__MetalBand", Vector3(0.070, 0.045, 0.078), Vector3(0, y, 0), IRON.lightened(0.25))
	for m in [1.0, -1.0]:
		_ball(w, "Xbow__Feather", Vector3(0.035, 0.15, 0.05), Vector3(0.03 * m, -0.26, 0), FEATHER.lightened(0.2), Vector3(0, 0, 14 * m))


## 短刀：length 刀身長、grip 柄色
static func _knife(root: Node3D, length: float, grip: Color) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.020, 0.021, 0.14, Vector3(0, -0.02, 0), grip)
	_box(w, "MetalGuard", Vector3(0.085, 0.026, 0.045), Vector3(0, 0.06, 0), IRON)
	_slab(w, "MetalBlade", [[-0.028, 0.07], [0.032, 0.07], [0.036, length * 0.72], [-0.026, length]], BLADE, "blade", 0.0, 0.012)


static func weapon_knife(root: Node3D) -> void:
	_knife(root, 0.40, WOOD)


static func weapon_long_knife(root: Node3D) -> void:
	_knife(root, 0.60, HIDE_D)


static func weapon_falcon_knife(root: Node3D) -> void:
	_knife(root, 0.66, FEATHER)


# ---------------------------------------------------------------------------
# 騎兵線：下襬只到大腿，騎馬時不會插進馬背
# ---------------------------------------------------------------------------
## 灰綠短衣、皮護腕、一條斜背繩（山地斥候）
static func armor_scout(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": STONE, "fore": HIDE, "glove": HIDE_D, "thigh": HIDE, "shin": HIDE_D, "boot": HIDE_D, "w": 0.95})
	_loft(spine, "Tunic", [[0.48, 0.12, 0.11], [0.41, 0.194, 0.142], [0.22, 0.198, 0.166], [0.0, 0.174, 0.150]], STONE)
	_loft(spine, "Coat", [[0.46, 0.150, 0.130], [0.40, 0.202, 0.152], [0.20, 0.206, 0.174], [0.02, 0.188, 0.162]], SAGE, Vector2(0.34, TAU - 0.34), 18)
	_loft(hips, "Tunic", [[0.05, 0.178, 0.154], [-0.19, 0.236, 0.206]], SAGE)
	_rope_sling(spine, Vector2(0.232, 0.196))
	_loft(spine, "Scarf", [[0.555, 0.115, 0.115], [0.49, 0.175, 0.155], [0.43, 0.150, 0.135]], STONE_D)
	_waist(root, Vector2(0.189, 0.163))
	_sash(root, 0.200)


## 皮甲、岩灰短披肩、鐵片護肩（商路騎兵）
static func armor_trade_rider(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SAGE, "fore": HIDE_L, "glove": HIDE_D, "thigh": STONE_D, "shin": HIDE, "boot": HIDE_D, "w": 1.02})
	_loft(spine, "Pad", [[0.47, 0.13, 0.12], [0.41, 0.206, 0.152], [0.22, 0.212, 0.178], [0.0, 0.188, 0.162]], HIDE)
	for y in [0.06, 0.16, 0.26]:
		_loft(spine, "MetalStud", [[y, 0.211, 0.182], [y - 0.02, 0.211, 0.182]], IRON)
	_loft(hips, "Tunic", [[0.05, 0.184, 0.160], [-0.24, 0.252, 0.222]], SAGE)
	_lames(hips, "PadSkirt", [0.05, 0.198, 0.172], [-0.16, 0.242, 0.212], 2, HIDE_L, HIDE)
	_capelet(spine, Vector2(0.302, 0.208), 0.335, STONE, STONE_D)
	_waist(root, Vector2(0.205, 0.178))
	_sash(root, 0.212)


## 窄簷氈帽、帽上一根羽毛（山地斥候）
static func helm_felt_hat(root: Node3D) -> void:
	var head := _man(root, true)
	_loft(head, "Coat", [[0.40, 0.04, 0.05], [0.385, 0.095, 0.105], [0.29, 0.138, 0.148], [0.225, 0.152, 0.158]], SAGE_D)
	_loft(head, "CoatBrim", [[0.235, 0.152, 0.158], [0.205, 0.205, 0.235, 0.015]], SAGE_D.lightened(0.05))
	_ball(head, "Fletch", Vector3(0.035, 0.24, 0.07), Vector3(0.145, 0.375, -0.07), GOAT, Vector3(-28, 0, -10))
	_team_band(head, 0.258, 0.150, 0.157)


## 鐵帽外包布巾、護頸披布（商路騎兵）
static func helm_trade_cowl(root: Node3D) -> void:
	var head := _man(root, true)
	_loft(head, "Scarf", [[0.23, 0.160, 0.164, -0.008], [0.05, 0.172, 0.168, -0.015], [-0.08, 0.190, 0.175, -0.025]], STONE, Vector2(0.88, TAU - 0.88))
	_loft(head, "MetalSkull", [[0.44, 0.012, 0.012], [0.39, 0.070, 0.074], [0.30, 0.140, 0.146], [0.21, 0.162, 0.168]], IRON)
	_loft(head, "PadRim", [[0.240, 0.164, 0.170], [0.186, 0.172, 0.180]], HIDE_L)
	_team_band(head, 0.272, 0.156, 0.162)


## 灰綠圓盾、一條斜路紋（商路騎兵）
static func shield_trade(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _oval(0.28, 0.28, -0.02), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.30, 0.30, -0.02), IRON, "shield", 0.03, 0.035)
	_slab(mt, "Face", _oval(0.262, 0.262, -0.02), SAGE, "shield", 0.045, 0.035)
	_goat(mt, 0.082, 1.0, GOAT, -0.03)
	_box(mt, "TeamBand", Vector3(0.03, 0.27, 0.065), Vector3(0.080, 0, 0.17), TEAM)
	for m in [1.0, -1.0]:
		_ball(mt, "MetalStud", Vector3(0.04, 0.05, 0.05), Vector3(0.085, 0.20 * m, -0.10), IRON.lightened(0.2))
