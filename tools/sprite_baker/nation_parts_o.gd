class_name NationPartsO
extends TribeParts
## 赤日綠洲的裝備零件（概念圖 Leo 2026-12-23）：長袍、頭巾、鱗甲、大方盾、彎刀。
## 赭紅與沙色為主，靛藍只用在頭巾與腰帶；低階是布袍，越高階鱗甲越多。家徽是太陽（不用新月）。

const SETS := {
	# 步兵線
	"o_militia": ["armor_sand_robe", "helm_turban", "shield_wicker_round", "weapon_spear_plain"],
	"o_spearman": ["armor_rust_leather", "helm_turban_cap", "shield_wicker_tall", "weapon_spear_leaf"],
	"o_pavise": ["armor_scale_vest", "helm_turban_iron", "shield_square", "weapon_spear_lug"],
	"o_scimitar": ["armor_sash_robe", "helm_turban_tail", "shield_sun_round", "weapon_scimitar"],
	"o_glaive": ["armor_long_guard", "helm_guard_veil", "weapon_long_blade"],
	# 遠程線
	"o_archer": ["armor_loose_tunic", "helm_headcloth", "quiver_basket", "weapon_jambiya"],
	"o_dune_archer": ["armor_dune_vest", "helm_indigo_veil", "quiver_dune", "weapon_scimitar"],
	"o_xbow": ["armor_xbow_coat", "helm_turban_cap", "shield_wicker_round", "weapon_scimitar"],
	"o_pavise_xbow": ["armor_xbow_scale", "helm_turban_mail", "shield_square_blue", "weapon_scimitar"],
	# 騎兵線
	"o_rider": ["armor_rider_robe", "helm_headcloth", "shield_cav_wicker", "weapon_scimitar"],
	"o_scimitar_cav": ["armor_rider_leather", "helm_turban_tail", "shield_cav_rust", "weapon_scimitar_fine"],
	"o_scale_cav": ["armor_rider_scale", "helm_turban_mail", "shield_cav_boss", "lance_sash"],
	"o_iron_cav": ["armor_sun_iron", "helm_sun_iron", "shield_cav_sun", "lance_sun"],
	# 戰象塔座前方的弓手（象、駕象人、長矛手在 ElephantRig）
	"o_elephant": ["armor_dune_vest", "helm_turban_mail", "quiver_dune", "weapon_scimitar"],
}
## 沿用通用兵器的兵種 → 保留哪些名字開頭的零件
const KEEP_PARTS := {
	"o_archer": ["Bow_"], "o_dune_archer": ["Bow_"], "o_elephant": ["Bow_"], "o_xbow": ["Xbow_"], "o_pavise_xbow": ["Xbow_"],
	"o_scale_cav": ["MaceHL_", "MaceHS_"], "o_iron_cav": ["MaceHL_", "MaceHS_"],
}

const RUST := Color(0.42, 0.155, 0.085)      # 赭紅
const RUST_D := Color(0.27, 0.105, 0.07)
const SAND := Color(0.52, 0.42, 0.27)        # 沙色布
const SAND_D := Color(0.36, 0.28, 0.18)
const LINEN := Color(0.60, 0.53, 0.40)       # 米白頭巾
const LINEN_D := Color(0.45, 0.38, 0.27)
const INDIGO := Color(0.12, 0.155, 0.27)
const HIDE := Color(0.36, 0.215, 0.12)       # 皮鱗甲
const HIDE_D := Color(0.24, 0.14, 0.085)
const WICKER := Color(0.47, 0.30, 0.15)
const O_BLUE_IRON := Color(0.25, 0.28, 0.33) # 鐵騎的藍灰鱗甲
const O_BLUE_IRON_D := Color(0.155, 0.17, 0.205)


## 長袍下襬到小腿，前面開衩露出裡面的布
static func _long_robe(hips: Node3D, c: Color, inner: Color, low := -0.56, hem := Color(0, 0, 0, 0)) -> void:
	_loft(hips, "Tunic", [[0.02, 0.170, 0.146], [low + 0.04, 0.262, 0.232]], inner)
	_loft(hips, "Robe", [[0.06, 0.186, 0.161], [low, 0.292, 0.262]], c, Vector2(0.20, TAU - 0.20))
	if hem.a > 0.0:
		_loft(hips, "RobeHem", [[low + 0.07, 0.283, 0.253], [low - 0.02, 0.298, 0.268]], hem, Vector2(0.20, TAU - 0.20))


## 腰間纏好幾圈的布帶，左前方垂下一段
static func _wrap_sash(hips: Node3D, c: Color, r: float, tail := 0.26) -> void:
	_loft(hips, "Coat", [[0.16, r - 0.004, r * 0.86], [0.09, r + 0.012, r * 0.86 + 0.014], [0.02, r + 0.004, r * 0.86 + 0.006]], c)
	if tail > 0.0:
		_box(hips, "Tabard", Vector3(0.09, tail, 0.02), Vector3(0.10, 0.02 - tail * 0.5, r * 0.86 + 0.045), c, Vector3(-9, 14, 4))


## 圍在肩頸的布
static func _neck_wrap(spine: Node3D, c: Color, w := 1.0) -> void:
	_loft(spine, "Scarf", [[0.56, 0.115, 0.115], [0.50, 0.19 * w, 0.165 * w], [0.43, 0.215 * w, 0.17 * w], [0.38, 0.19 * w, 0.15 * w]], c)


## 頭巾：一圈一圈纏起來，兩色交錯；top 高度
static func _turban(head: Node3D, c1: Color, c2: Color, top := 0.40) -> void:
	_loft(head, "Pad", [[top + 0.02, 0.02, 0.02], [top - 0.02, 0.09, 0.095], [0.28, 0.145, 0.150]], c2)
	_ball(head, "Coat", Vector3(0.29, 0.15, 0.30), Vector3(0, top - 0.035, 0), c2)
	var y := 0.20
	for k in 3:
		var r: float = [0.182, 0.190, 0.158][k]
		_loft(head, "Coat", [[y - 0.006, r - 0.028, r - 0.022], [y + 0.028, r, r + 0.005], [y + 0.066, r - 0.024, r - 0.018]], c1 if k % 2 == 0 else c2)
		y += 0.058


# ---------------------------------------------------------------------------
# 步兵線
# ---------------------------------------------------------------------------
## 沙色粗布長袍（綠洲民兵）
static func armor_sand_robe(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SAND, "fore": SAND_D, "fore_n": "Wrap", "glove": SKIN, "thigh": LINEN_D, "shin": LINEN_D, "shin_n": "Wrap", "boot": LEATHER, "w": 0.94})
	_torso(spine, "Tunic", SAND)
	_long_robe(hips, SAND, LINEN_D, -0.48)
	_wrap_sash(hips, RUST, 0.192)
	_sash(root, 0.21)


## 赭紅袍、皮胸甲、米白頸巾（盾矛兵）
static func armor_rust_leather(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": RUST, "fore": LEATHER, "glove": LEATHER_D, "thigh": LINEN_D, "shin": LINEN_D, "shin_n": "Wrap", "boot": LEATHER, "w": 1.0})
	_torso(spine, "Pad", HIDE, 1.03)
	for y in [0.30, 0.16, 0.03]:
		_loft(spine, "Strap", [[y, 0.213, 0.179], [y - 0.03, 0.212, 0.178]], HIDE_D)
	_long_robe(hips, RUST, LINEN_D, -0.50)
	_belt(hips, LEATHER_D, 0.203, BRASS)
	_neck_wrap(spine, LINEN)
	_sash(root, 0.215)


## 皮鱗甲背心、肩皮、赭紅長袍、腰包（方盾矛兵；概念圖左）
static func armor_scale_vest(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": RUST, "fore": LEATHER, "glove": LEATHER_D, "thigh": SAND_D, "shin": LINEN_D, "shin_n": "Wrap", "boot": LEATHER_D, "w": 1.08})
	_lames(spine, "MetalScale", [0.44, 0.198, 0.152], [0.0, 0.222, 0.186], 5, HIDE, HIDE_D)
	_long_robe(hips, RUST, LINEN_D, -0.56, RUST_D)
	for arc in [Vector2(0.35, PI - 0.3), Vector2(PI + 0.3, TAU - 0.35)]:
		_lames(hips, "MetalSkirt", [0.04, 0.215, 0.188], [-0.22, 0.258, 0.228], 3, HIDE_D, HIDE, arc)
	_belt(hips, LEATHER, 0.230, BRASS)
	_box(hips, "Pad", Vector3(0.11, 0.13, 0.08), Vector3(-0.15, -0.03, 0.19), LEATHER)
	_box(hips, "Pad", Vector3(0.10, 0.12, 0.08), Vector3(0.17, -0.04, 0.18), LEATHER_D)
	for s in ["L", "R"]:
		_lames(_j(root, "Shoulder" + s), "Pad", [0.10, 0.12, 0.13], [-0.13, 0.145, 0.155], 2, LEATHER, LEATHER_D)
	_neck_wrap(spine, LINEN, 1.08)
	_sash(root, 0.24)


## 赭紅短袍、寬藍腰帶、單肩皮甲（彎刀兵）
static func armor_sash_robe(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": LINEN_D, "fore": LEATHER, "glove": LEATHER_D, "thigh": RUST_D, "shin": LEATHER_D, "shin_n": "Wrap", "boot": LEATHER_D, "w": 1.02})
	_torso(spine, "Coat", RUST, 1.02)
	_box(spine, "Tabard", Vector3(0.10, 0.36, 0.02), Vector3(0, 0.27, 0.176), LINEN_D, Vector3(-5, 0, 0))
	_long_robe(hips, RUST, RUST_D, -0.38, SAND)
	_wrap_sash(hips, INDIGO, 0.208, 0.30)
	_strap(spine, LEATHER, 38.0, 0.188, 0.07)
	_lames(_j(root, "ShoulderR"), "Pad", [0.10, 0.12, 0.13], [-0.18, 0.140, 0.150], 3, HIDE, HIDE_D)
	_sash(root, 0.225)


## 長鱗甲到膝、銅肩甲、米白長袍（綠洲長刀衛）
static func armor_long_guard(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": LINEN_D, "fore": BRASS, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": RUST_D, "shin": HIDE_D, "boot": LEATHER_D, "w": 1.10})
	_lames(spine, "MetalScale", [0.45, 0.20, 0.155], [0.0, 0.226, 0.190], 6, IRON, IRON_D)
	_long_robe(hips, LINEN_D, RUST, -0.60, RUST)
	for arc in [Vector2(0.28, PI - 0.2), Vector2(PI + 0.2, TAU - 0.28)]:
		_lames(hips, "MetalSkirt", [0.04, 0.220, 0.194], [-0.38, 0.288, 0.258], 5, IRON_D, IRON, arc)
	_wrap_sash(hips, RUST, 0.234, 0.34)
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "MetalPauldron", Vector3(0.31, 0.23, 0.33), Vector3(0.03 if s == "L" else -0.03, 0.03, 0), BRASS)
		_lames(_j(root, "Shoulder" + s), "MetalSleeve", [-0.03, 0.135, 0.140], [-0.20, 0.130, 0.135], 2, IRON_D, IRON)
	_neck_wrap(spine, RUST, 1.10)
	_sash(root, 0.255)


## 米白小頭巾（綠洲民兵）
static func helm_turban(root: Node3D) -> void:
	var head := _face(root)
	_turban(head, LINEN, LINEN_D, 0.36)
	_ball(head, "TeamKnot", Vector3(0.10, 0.09, 0.05), Vector3(0.03, 0.27, 0.180), TEAM)


## 頭巾裹皮盔、後面垂布護頸（盾矛兵、綠洲弩兵）
static func helm_turban_cap(root: Node3D) -> void:
	var head := _face(root, DARK)
	_loft(head, "Lappet", [[0.20, 0.158, 0.162], [0.02, 0.172, 0.170], [-0.10, 0.20, 0.18]], LINEN_D, Vector2(1.0, TAU - 1.0))
	_loft(head, "Pad", [[0.45, 0.02, 0.02], [0.40, 0.085, 0.09], [0.28, 0.145, 0.150]], LEATHER)
	_loft(head, "Coat", [[0.19, 0.160, 0.164], [0.235, 0.190, 0.195], [0.290, 0.166, 0.170]], LINEN)
	_loft(head, "TeamBand", [[0.325, 0.150, 0.155], [0.280, 0.170, 0.175]], TEAM)


## 尖鐵盔裹米白頭巾、布護頸圍到下巴（方盾矛兵；概念圖左）
static func helm_turban_iron(root: Node3D) -> void:
	var head := _face(root, DARK)
	_loft(head, "Lappet", [[0.20, 0.158, 0.162], [0.02, 0.180, 0.175], [-0.10, 0.23, 0.20]], LINEN, Vector2(0.85, TAU - 0.85))
	_loft(head, "MetalCone", [[0.50, 0.010, 0.010], [0.44, 0.060, 0.063], [0.36, 0.118, 0.123], [0.28, 0.145, 0.150]], IRON)
	_loft(head, "Coat", [[0.18, 0.162, 0.166], [0.225, 0.198, 0.203], [0.270, 0.180, 0.185]], LINEN)
	_loft(head, "Coat", [[0.255, 0.176, 0.181], [0.295, 0.186, 0.191], [0.335, 0.140, 0.145]], LINEN_D)
	_box(head, "TeamTail", Vector3(0.11, 0.24, 0.03), Vector3(0, 0.16, -0.205), TEAM, Vector3(8, 0, 0))


## 靛藍頭巾、長長一條垂到背後（彎刀兵、彎刀騎兵）
static func helm_turban_tail(root: Node3D) -> void:
	var head := _face(root, DARK)
	_turban(head, INDIGO, RUST, 0.40)
	_cyl(head, "MetalSpike", 0.0, 0.030, 0.10, Vector3(0, 0.45, 0), BRASS)
	for k in 3:
		_box(head, "TeamTail", Vector3(0.10, 0.14, 0.03), Vector3(0.02, 0.24 - 0.13 * k, -0.200 - 0.022 * k), TEAM, Vector3(9, 0, 0))


## 高銅盔、鎖子面簾、赭紅頭巾（綠洲長刀衛）
static func helm_guard_veil(root: Node3D) -> void:
	var head := _face(root)
	_aventail(head, IRON, 0.80)
	_loft(head, "Mail", [[0.105, 0.140, 0.156], [0.0, 0.152, 0.164], [-0.10, 0.19, 0.175]], IRON)
	_loft(head, "MetalDome", [[0.54, 0.010, 0.010], [0.47, 0.055, 0.058], [0.37, 0.122, 0.127], [0.24, 0.155, 0.160]], BRASS)
	_loft(head, "Coat", [[0.19, 0.163, 0.167], [0.235, 0.196, 0.201], [0.290, 0.164, 0.168]], RUST)
	_plume(head, "TeamStreamer", TEAM, 0.48, 3)


## 小圓編藤盾（綠洲民兵、綠洲弩兵）
static func shield_wicker_round(root: Node3D) -> void:
	var mt := _round_shield(root, 0.26, HIDE, WICKER, STEEL_D)
	for z in [-0.13, -0.02]:
		_box(mt, "Slit", Vector3(0.02, 0.36, 0.014), Vector3(0.078, 0, z), HIDE_D)


## 高橢圓編藤盾、赭紅中帶（盾矛兵）
static func shield_wicker_tall(root: Node3D) -> void:
	var mt := _j(root, "ShieldMount")
	var o := _oval(0.27, 0.47, -0.06)
	_slab(mt, "Back", _scaled(o, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "Rim", o, HIDE, "shield", 0.03, 0.04)
	_slab(mt, "Face", _scaled(o, 0.88), WICKER, "shield", 0.045, 0.04)
	_box(mt, "Rib", Vector3(0.02, 0.10, 0.76), Vector3(0.082, 0, -0.06), RUST)
	_slab(mt, "MetalBoss", _oval(0.075, 0.075, -0.06), BRASS, "shield", 0.10, 0.04)
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.09), Vector3(0.086, 0, 0.20), TEAM)


## 大方盾：銅邊銅條、編藤底、銅臍（方盾矛兵；概念圖左）。方盾的舉盾動作會把它立在身前
static func _square(root: Node3D, face: Color, bar: Color) -> void:
	var mt := _j(root, "ShieldMount")
	var o := [[-0.29, 0.44], [0.29, 0.44], [0.31, 0.38], [0.31, -0.60], [0.29, -0.66], [-0.29, -0.66], [-0.31, -0.60], [-0.31, 0.38]]
	_slab(mt, "Back", _scaled(o, 0.96), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", o, bar, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(o, 0.89), face, "shield", 0.045, 0.05)
	_box(mt, "MetalBar", Vector3(0.02, 0.055, 0.98), Vector3(0.092, 0, -0.11), bar)
	for z in [-0.42, 0.06]:
		_box(mt, "MetalBar", Vector3(0.02, 0.55, 0.05), Vector3(0.085, 0, z), bar)
	_slab(mt, "MetalBoss", _oval(0.10, 0.10, -0.18), bar, "shield", 0.105, 0.05)
	_box(mt, "TeamBand", Vector3(0.025, 0.50, 0.12), Vector3(0.088, 0, 0.25), TEAM)


static func shield_square(root: Node3D) -> void:
	_square(root, WICKER, BRASS.darkened(0.12))


static func shield_square_blue(root: Node3D) -> void:
	_square(root, RUST_D, IRON)


## 太陽：中間圓、八道光芒
static func _sun(mt: Node3D, c: Color, r: float, z := 0.0, x := 0.086) -> void:
	for k in 4:
		_box(mt, "MetalRay", Vector3(0.02, 0.045, r * 2.0), Vector3(x, 0, z), c, Vector3(45.0 * k, 0, 0))
	_slab(mt, "MetalBoss", _oval(r * 0.48, r * 0.48, z), c, "shield", x + 0.004, 0.035)


## 赭紅圓盾、沙色太陽（彎刀兵）
static func shield_sun_round(root: Node3D) -> void:
	var mt := _round_shield(root, 0.31, BRASS.darkened(0.2), RUST, BRASS, true)
	_sun(mt, SAND, 0.19, -0.03)


static func weapon_spear_plain(root: Node3D) -> void:
	_spear(root, WOOD, STEEL_D, 0.040)


static func weapon_spear_leaf(root: Node3D) -> void:
	_ball(_spear(root, WOOD, BRASS, 0.048), "Spear__Tassel", Vector3(0.09, 0.15, 0.09), Vector3(0, 1.43, 0), RUST)


static func weapon_spear_lug(root: Node3D) -> void:
	_ball(_spear(root, LEATHER, BRASS, 0.058, true), "Spear__Tassel", Vector3(0.10, 0.20, 0.10), Vector3(0, 1.38, 0), SAND)


static func weapon_scimitar(root: Node3D) -> void:
	_saber(root, LEATHER_D, BRASS, 0.80, 0.20, 0.038)


static func weapon_scimitar_fine(root: Node3D) -> void:
	_saber(root, RUST_D, BRASS, 0.88, 0.22, 0.040)


## 雙手長柄刀：長桿、又寬又彎的刀身（綠洲長刀衛）
static func weapon_long_blade(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Haft", 0.024, 0.026, 1.72, Vector3(0, 0.36, 0), RUST_D)
	_cyl(w, "MetalButt", 0.034, 0.02, 0.12, Vector3(0, -0.52, 0), BRASS)
	_cyl(w, "MetalCollar", 0.045, 0.045, 0.12, Vector3(0, 1.22, 0), BRASS)
	_ball(w, "Tassel", Vector3(0.12, 0.18, 0.12), Vector3(0, 1.10, 0), INDIGO)
	var pts := [[0.0, 1.26, 0.045], [0.03, 1.44, 0.070], [0.03, 1.62, 0.085], [-0.03, 1.80, 0.070], [-0.14, 1.98, 0.012]]
	for k in pts.size() - 1:
		var a: Array = pts[k]
		var b: Array = pts[k + 1]
		_slab(w, "MetalBlade", [[a[0] - a[2], a[1]], [a[0] + a[2], a[1]], [b[0] + b[2], b[1]], [b[0] - b[2], b[1]]], BLADE, "blade", 0.0, 0.014)


# ---------------------------------------------------------------------------
# 遠程線
# ---------------------------------------------------------------------------
## 露前臂的寬鬆短衣、斜披一塊布（綠洲弓手）
static func armor_loose_tunic(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": LINEN_D, "fore": SKIN, "fore_n": "Bare", "glove": SKIN, "thigh": SAND_D, "shin": LINEN_D, "shin_n": "Wrap", "boot": LEATHER, "w": 0.94})
	_torso(spine, "Tunic", LINEN_D)
	_strap(spine, RUST, -36.0, 0.178, 0.11)
	_skirt(hips, "Tunic", LINEN_D, -0.36, 0.25)
	_wrap_sash(hips, RUST, 0.192, 0.0)
	_sash(root, 0.21)


## 沙色皮背心、寬藍腰帶、赭紅長下襬、皮護臂（沙丘弓手；概念圖中）
static func armor_dune_vest(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": LINEN_D, "fore": LEATHER, "glove": LEATHER_D, "thigh": SAND_D, "shin": LINEN_D, "shin_n": "Wrap", "boot": LEATHER, "w": 0.99})
	_torso(spine, "Pad", SAND, 1.03)
	_strap(spine, LEATHER, 38.0, 0.190, 0.06)
	_long_robe(hips, RUST, SAND_D, -0.44, SAND)
	_wrap_sash(hips, INDIGO, 0.206, 0.28)
	for s in ["L", "R"]:
		_loft(_j(root, "Shoulder" + s), "Cape", [[0.08, 0.10, 0.11], [0.0, 0.130, 0.140], [-0.13, 0.142, 0.152]], RUST)
	_neck_wrap(spine, INDIGO, 1.04)
	_sash(root, 0.225)


## 皮胸甲、沙色長袍（綠洲弩兵）
static func armor_xbow_coat(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": SAND, "fore": LEATHER, "glove": LEATHER_D, "thigh": SAND_D, "shin": LEATHER, "boot": LEATHER_D, "w": 1.0})
	_torso(spine, "Pad", LEATHER, 1.04)
	_box(spine, "Strap", Vector3(0.05, 0.42, 0.02), Vector3(0.07, 0.21, 0.184), LEATHER_D, Vector3(-3, 0, 0))
	_box(spine, "Strap", Vector3(0.05, 0.42, 0.02), Vector3(-0.07, 0.21, 0.184), LEATHER_D, Vector3(-3, 0, 0))
	_long_robe(hips, SAND, RUST_D, -0.44, RUST)
	_belt(hips, LEATHER_D, 0.206, BRASS)
	_neck_wrap(spine, RUST)
	_sash(root, 0.22)


## 鐵鱗短甲、赭紅長袍、皮肩（方盾弩兵）
static func armor_xbow_scale(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": RUST, "fore": IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": SAND_D, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.06})
	_lames(spine, "MetalScale", [0.44, 0.196, 0.150], [0.0, 0.218, 0.182], 6, IRON, IRON_D)
	_long_robe(hips, RUST, SAND_D, -0.52, SAND)
	_belt(hips, LEATHER, 0.224, BRASS)
	_box(hips, "Pad", Vector3(0.13, 0.15, 0.09), Vector3(-0.15, -0.05, 0.18), LEATHER_D)
	_sleeves(root, "Pad", HIDE, HIDE_D, 2, 1.06)
	_neck_wrap(spine, LINEN, 1.04)
	_sash(root, 0.235)


## 一塊布綁在頭上、垂到肩（綠洲弓手、綠洲騎手）
static func helm_headcloth(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Coat", [[0.38, 0.03, 0.03], [0.35, 0.105, 0.11], [0.26, 0.152, 0.157], [0.20, 0.158, 0.162]], LINEN)
	_loft(head, "Coat", [[0.22, 0.158, 0.162], [0.05, 0.176, 0.172], [-0.10, 0.215, 0.19]], LINEN, Vector2(0.95, TAU - 0.95))
	_loft(head, "TeamBand", [[0.290, 0.150, 0.155], [0.245, 0.162, 0.167]], TEAM)


## 靛藍配赭紅的大頭巾、蒙面（沙丘弓手；概念圖中）
static func helm_indigo_veil(root: Node3D) -> void:
	var head := _face(root)
	_loft(head, "Scarf", [[0.105, 0.138, 0.150], [0.03, 0.152, 0.160], [-0.08, 0.16, 0.155]], RUST)
	_loft(head, "Lappet", [[0.20, 0.158, 0.162], [0.0, 0.178, 0.172], [-0.08, 0.20, 0.18]], INDIGO, Vector2(1.0, TAU - 1.0))
	_turban(head, INDIGO, RUST, 0.40)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.10, 0.15, 0.03), Vector3(0.02, 0.22 - 0.14 * k, -0.200 - 0.022 * k), TEAM, Vector3(9, 0, 0))


## 圓鐵盔、頭巾、鎖子護頸（方盾弩兵、鱗甲騎兵）
static func helm_turban_mail(root: Node3D) -> void:
	var head := _face(root, DARK)
	_aventail(head, IRON)
	_loft(head, "MetalCone", [[0.52, 0.008, 0.008], [0.45, 0.050, 0.053], [0.36, 0.118, 0.123], [0.24, 0.152, 0.157]], IRON)
	_loft(head, "Coat", [[0.185, 0.162, 0.166], [0.230, 0.192, 0.197], [0.280, 0.164, 0.168]], RUST)
	_box(head, "MetalNasal", Vector3(0.04, 0.13, 0.03), Vector3(0, 0.150, 0.172), BRASS)
	_plume(head, "TeamStreamer", TEAM, 0.48, 3)


static func quiver_basket(root: Node3D) -> void:
	_quiver(root, WICKER, 0.42, LINEN)


static func quiver_dune(root: Node3D) -> void:
	_quiver(root, Color(0.40, 0.25, 0.13), 0.48, RUST)


static func weapon_jambiya(root: Node3D) -> void:
	_saber(root, LEATHER, BRASS, 0.42, 0.08, 0.030)


# ---------------------------------------------------------------------------
# 騎兵線：下襬只到大腿
# ---------------------------------------------------------------------------
## 米白短袍、赭紅腰布（綠洲騎手）
static func armor_rider_robe(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": LINEN, "fore": LINEN_D, "fore_n": "Wrap", "glove": SKIN, "thigh": SAND_D, "shin": LEATHER, "boot": LEATHER, "w": 0.95})
	_torso(spine, "Tunic", LINEN)
	_skirt(hips, "Tunic", LINEN, -0.24, 0.245)
	_wrap_sash(hips, RUST, 0.194, 0.0)
	_sash(root, 0.21)


## 赭紅袍、皮背心、靛藍頸巾（彎刀騎兵）
static func armor_rider_leather(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": RUST, "fore": LEATHER, "glove": LEATHER_D, "thigh": SAND, "shin": LEATHER_D, "boot": LEATHER_D, "w": 1.0})
	_lames(spine, "Pad", [0.45, 0.188, 0.144], [0.0, 0.208, 0.174], 4, HIDE, HIDE_D)
	_skirt(hips, "Coat", RUST, -0.25, 0.255, SAND)
	_wrap_sash(hips, INDIGO, 0.210, 0.0)
	_neck_wrap(spine, INDIGO)
	_sleeves(root, "Pad", HIDE, HIDE_D, 2, 0.98)
	_sash(root, 0.225)


## 全身鐵鱗甲、赭紅袍邊、鱗甲護腿（鱗甲騎兵）
static func armor_rider_scale(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": RUST, "fore": IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": RUST, "shin": IRON_D, "shin_n": "MetalGreave", "boot": LEATHER_D, "w": 1.08})
	_lames(spine, "MetalScale", [0.45, 0.196, 0.150], [0.0, 0.222, 0.186], 6, IRON, IRON_D)
	_skirt(hips, "Coat", RUST, -0.28, 0.272, SAND)
	_wrap_sash(hips, SAND, 0.230, 0.0)
	_sleeves(root, "MetalSleeve", IRON, IRON_D, 3, 1.08)
	_tassets(root, "MetalTasset", IRON, IRON_D, 3, -0.34)
	_neck_wrap(spine, LINEN, 1.05)
	_sash(root, 0.245)


## 藍灰厚鱗甲、銅太陽胸徽、大片肩甲、鎖子裙、短披風（新月鐵騎；概念圖右）
static func armor_sun_iron(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	_limbs(root, {"arm": O_BLUE_IRON_D, "arm_n": "MailUpper", "fore": O_BLUE_IRON, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": RUST, "shin": O_BLUE_IRON, "shin_n": "MetalGreave", "boot": O_BLUE_IRON_D, "w": 1.14})
	_lames(spine, "MetalScale", [0.45, 0.206, 0.160], [0.0, 0.236, 0.198], 5, O_BLUE_IRON, O_BLUE_IRON_D)
	for k in 4:
		_box(spine, "MetalRay", Vector3(0.028, 0.20, 0.02), Vector3(0, 0.24, 0.205), BRASS, Vector3(0, 0, 45.0 * k))
	_cyl(spine, "MetalSun", 0.050, 0.055, 0.03, Vector3(0, 0.24, 0.212), BRASS, Vector3(90, 0, 0))
	_skirt(hips, "Mail", O_BLUE_IRON_D, -0.29, 0.285)
	_loft(hips, "CoatHem", [[-0.25, 0.282, 0.252], [-0.32, 0.292, 0.262]], RUST)
	_wrap_sash(hips, RUST, 0.244, 0.0)
	_tassets(root, "MetalTasset", O_BLUE_IRON, O_BLUE_IRON_D, 4, -0.40)
	for s in ["L", "R"]:
		var out := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_lames(sh, "MetalPauldron", [0.13, 0.13, 0.14], [-0.22, 0.172, 0.182], 4, O_BLUE_IRON, O_BLUE_IRON_D)
		_ball(sh, "MetalBossS", Vector3(0.09, 0.09, 0.05), Vector3(0.10 * out, 0.02, 0.13), BRASS)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.21, 0.17, 0.22), Vector3(0, 0.01, 0.03), BRASS)
	_cloak(spine, -0.08, RUST_D, SAND)
	_neck_wrap(spine, LINEN, 1.14)


## 高尖鐵盔、銅邊、整面鎖子面簾、頭巾（新月鐵騎；概念圖右）
static func helm_sun_iron(root: Node3D) -> void:
	var head := _face(root)
	_aventail(head, O_BLUE_IRON, 0.78)
	_loft(head, "Mail", [[0.105, 0.142, 0.158], [0.0, 0.156, 0.168], [-0.10, 0.20, 0.185]], O_BLUE_IRON)
	_loft(head, "MetalDome", [[0.50, 0.018, 0.018], [0.44, 0.080, 0.084], [0.34, 0.136, 0.142], [0.20, 0.160, 0.165]], O_BLUE_IRON)
	_cyl(head, "MetalSpike", 0.0, 0.026, 0.18, Vector3(0, 0.56, 0), BRASS)
	_loft(head, "Coat", [[0.200, 0.164, 0.168], [0.240, 0.196, 0.201], [0.288, 0.166, 0.170]], LINEN)
	_box(head, "MetalNasal", Vector3(0.045, 0.16, 0.03), Vector3(0, 0.155, 0.178), BRASS)
	_ball(head, "MetalFront", Vector3(0.10, 0.11, 0.04), Vector3(0, 0.300, 0.172), BRASS)
	_plume(head, "TeamStreamer", TEAM, 0.50, 4)


static func shield_cav_wicker(root: Node3D) -> void:
	_round_shield(root, 0.25, HIDE_D, WICKER, STEEL_D)


static func shield_cav_rust(root: Node3D) -> void:
	_studs(_round_shield(root, 0.29, BRASS.darkened(0.2), RUST, BRASS, true), 8, 0.17, 0.080, BRASS)


static func shield_cav_boss(root: Node3D) -> void:
	var mt := _round_shield(root, 0.31, IRON, HIDE, IRON, true)
	_studs(mt, 10, 0.22, 0.080, IRON)


## 鐵圓盾、大太陽（新月鐵騎）
static func shield_cav_sun(root: Node3D) -> void:
	var mt := _round_shield(root, 0.34, BRASS.darkened(0.15), O_BLUE_IRON, BRASS, true)
	_sun(mt, BRASS, 0.23, -0.03, 0.088)


static func lance_sash(root: Node3D) -> void:
	var w := _lance(root, WOOD, STEEL_D)
	_box(w, "Lance__Cloth", Vector3(0.09, 0.26, 0.014), Vector3(0.06, 1.38, 0), SAND, Vector3(0, 0, 16))


static func lance_sun(root: Node3D) -> void:
	var w := _lance(root, RUST_D, BLADE)
	_cyl(w, "Lance__MetalVamplate", 0.035, 0.100, 0.10, Vector3(0, 0.16, 0), BRASS)
	_cyl(w, "Lance__MetalRing", 0.045, 0.045, 0.06, Vector3(0, 1.55, 0), BRASS)
	_box(w, "Lance__Cloth", Vector3(0.09, 0.30, 0.014), Vector3(0.07, 1.38, 0), RUST, Vector3(0, 0, 16))
	_box(w, "Lance__Cloth", Vector3(0.07, 0.24, 0.014), Vector3(0.13, 1.42, 0), SAND, Vector3(0, 0, 30))
