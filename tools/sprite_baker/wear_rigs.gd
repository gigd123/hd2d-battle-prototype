class_name WearRigs
extends NationRigs
## 可以換裝的人（玩家、夥伴，2026-12-31）：臉、頭髮、身體盔甲、頭盔各烘成一個圖層，放在 art/hd/wear，遊戲裡照身上穿的疊起來（WearLook）。
## 零件直接用各國士兵現成的模型，不用重做。要加一件：PIECES 加一行 → look_configs.py wear 重寫設定檔 → 只烘那一層（--layers=）。
##   face_<人>  臉、鬍子、戴盔時從盔底露出來的頭髮　　hair_<人>  沒戴頭盔時的頭髮　　tail_<人>  垂在盔外的辮子（不一定有）
##   body_<國>_<盔甲>、helm_<國>_<頭盔>  盔甲編號同 UnitDefs.ARMORS，none = 沒穿盔甲的便服；body_own_<人>、helm_own_<人>  名將自己那一套
##
## 每個圖層都不知道會跟誰搭，所以互相遮住的地方照一個通用的假人（dummy_）挖掉，不照某一套盔甲：
## 由後往前疊 臉 → 身體 → 頭盔或頭髮 → 辮子 → 箭袋 → 盾、武器。身體在通用的臉前後才挖洞，圍領、肩甲擋住下巴時才會對。

const LOOK := "h_wear"
const A := "res://tools/sprite_baker/nation_parts_a.gd"
const B := "res://tools/sprite_baker/nation_parts_b.gd"
const C := "res://tools/sprite_baker/nation_parts_c.gd"
const D := "res://tools/sprite_baker/nation_parts_d.gd"
const E := "res://tools/sprite_baker/nation_parts_e.gd"
const F := "res://tools/sprite_baker/nation_parts_f.gd"
const IG := "res://tools/sprite_baker/ironrock_gale_parts.gd"
const LY := "res://tools/sprite_baker/lynx_parts.gd"
const SM := "res://tools/sprite_baker/shieldmaiden_parts.gd"
const L2 := "res://tools/sprite_baker/lord_parts_2.gd"
const L5 := "res://tools/sprite_baker/lord_parts_5.gd"
## 圖層 → [零件檔, 零件...]。最後可以加 "-名字"：拿掉名字這樣開頭的（長披風會擋到武器，武器卻不知道有披風）
const PIECES := {
	"body_a_none": [A, "armor_linen_tunic"],
	"body_a_gambeson": [A, "armor_gambeson"],
	"body_a_mail": [A, "armor_mail_surcoat"],
	"body_a_plate": [A, "armor_plate_jupon"],
	"body_a_heavy_plate": [A, "armor_full_plate", "-Cape"],
	"body_a_gale_plate": [IG, "armor_gale", "-Cape"],
	"body_a_ironrock_plate": [IG, "armor_ironrock", "-Cape"],
	"helm_a_leather_cap": [A, "helm_leather_cap"],
	"helm_a_helmet": [A, "helm_open_bascinet"],
	"helm_a_great_helm": [A, "helm_great_plume"],
	"body_b_none": [B, "armor_hemp_coat"],
	"body_b_gambeson": [B, "armor_archer_robe"],
	"body_b_mail": [B, "armor_shanwen"],
	"body_b_brigandine": [B, "armor_elite_shanwen", "-Cape"],
	"body_b_hongyi_foot": [B, "armor_hongyi_foot"],
	"body_b_hongyi_cav": [B, "armor_hongyi_cav"],
	"helm_b_leather_cap": [B, "helm_leather_dome"],
	"helm_b_helmet": [B, "helm_dome_tassel"],
	"helm_b_great_helm": [B, "helm_elite_crest"],
	"body_c_none": [C, "armor_wool_coat"],
	"body_c_gambeson": [C, "armor_leather_cuirass"],
	"body_c_mail": [C, "armor_mail_mantle"],
	"body_c_brigandine": [C, "armor_guard_cape", "-Cape"],
	"body_c_noble_scale": [C, "armor_noble_guard", "-Cape"],
	"body_c_bear_mail": [C, "armor_bear_pelt"],
	"body_c_snow_coat": [C, "armor_deer_rider"],
	"helm_c_leather_cap": [C, "helm_fur_hat"],
	"helm_c_helmet": [C, "helm_aventail"],
	"helm_c_great_helm": [C, "helm_silver_wing"],
	"body_d_none": [D, "armor_wool_tunic"],
	"body_d_gambeson": [D, "armor_padded_ochre"],
	"body_d_mail": [D, "armor_mail_shirt"],
	"body_d_plate": [D, "armor_lamellar_mantle", "-Cape"],
	"body_d_berserker_mail": [D, "armor_fur_mantle", "-Pelt", "-TeamSash"],
	"body_d_lynx_plate": [LY, "armor_lynx"],
	"helm_d_leather_cap": [D, "helm_leather_cap"],
	"helm_d_helmet": [D, "helm_spectacle"],
	"body_e_none": [E, "armor_quilted_vest"],
	"body_e_gambeson": [E, "armor_quilted"],
	"body_e_mail": [E, "armor_rider_mail"],
	"body_e_steel_mail": [E, "armor_breast_mail"],
	"body_e_plate": [E, "armor_guard_plate"],
	"body_e_heavy_plate": [E, "armor_royal_plate", "-Cape"],
	"body_e_steel_plate": [E, "armor_grand_plate", "-Cape"],
	"helm_e_helmet": [E, "helm_steel_hat"],
	"helm_e_great_helm": [E, "helm_bucket"],
	"helm_e_steel_great_helm": [E, "helm_grand"],
	# 每種外觀各一件（ArmorStyles）
	"helm_a_hood": [A, "helm_hood"],
	"helm_a_straw_hat": [A, "helm_straw_hat"],
	"helm_b_headcloth": [B, "helm_headcloth"],
	"helm_b_bamboo_hat": [B, "helm_bamboo_hat"],
	"helm_d_headband": [D, "helm_headband"],
	"body_d_linen": [D, "armor_linen_tunic"],
	"body_a_padded_jack": [A, "armor_padded_jack"],
	"body_a_riveted": [A, "armor_brigandine"],
	"body_a_jerkin": [A, "armor_leather_jerkin"],
	"body_a_plate_tabard": [A, "armor_plate_tabard"],
	"body_a_breast_mail": [A, "armor_mail_breastplate"],
	"helm_a_skullcap": [A, "helm_skullcap"],
	"helm_a_kettle": [A, "helm_kettle"],
	"helm_a_beaked": [A, "helm_beaked"],
	"helm_a_coif": [A, "helm_coif"],
	"helm_a_nasal": [A, "helm_nasal"],
	"helm_a_gale": [IG, "helm_gale"],
	"helm_a_ironrock": [IG, "helm_ironrock"],
	"body_b_rider_vest": [B, "armor_rider_vest"],
	"body_b_short_scale": [B, "armor_short_lamellar"],
	"body_b_buren": [B, "armor_buren"],
	"body_b_hide_scale": [B, "armor_hide_lamellar"],
	"body_b_modao": [B, "armor_buren_half"],
	"body_b_elite_modao": [B, "armor_elite_modao"],
	"body_b_heavy_xbow": [B, "armor_xbow_heavy"],
	"body_b_elite_xbow": [B, "armor_elite_xbow"],
	"body_b_plain_mirror": [B, "armor_mingguang_plain"],
	"body_b_elite_buren": [B, "armor_elite_buren"],
	"body_b_mirror": [B, "armor_mingguang"],
	"helm_b_iron_pot": [B, "helm_iron_pot"],
	"helm_b_buren_helm": [B, "helm_buren"],
	"helm_b_plume": [B, "helm_high_plume"],
	"helm_b_mask": [B, "helm_elite_mask"],
	"helm_b_iron_hat": [B, "helm_iron_hat"],
	"helm_b_elite_hat": [B, "helm_elite_brim"],
	"helm_b_phoenix": [B, "helm_phoenix"],
	"helm_b_veil": [B, "helm_elite_veil"],
	"helm_b_futou": [B, "helm_futou"],
	"helm_b_hongyi": [B, "helm_hongyi"],
	"body_c_sheepskin": [C, "armor_sheepskin_vest"],
	"body_c_quilted_coat": [C, "armor_quilted_coat"],
	"body_c_royal_archer": [C, "armor_royal_archer"],
	"body_c_noble_coat": [C, "armor_noble_coat"],
	"body_c_ranger": [C, "armor_ranger"],
	"body_c_scout": [C, "armor_scout"],
	"body_c_fur_scale": [C, "armor_scale_fur"],
	"body_c_rider_mail": [C, "armor_mail_rider"],
	"body_c_rider_scale": [C, "armor_scale_rider"],
	"helm_c_fur_brim": [C, "helm_fur_brim"],
	"helm_c_tall_fur": [C, "helm_tall_fur"],
	"helm_c_royal_hood": [C, "helm_royal_hood"],
	"helm_c_masked": [C, "helm_masked_cone"],
	"helm_c_cone_fur": [C, "helm_cone_fur"],
	"helm_c_wool_hood": [C, "helm_wool_hood"],
	"helm_c_ice_hood": [C, "helm_ice_hood"],
	"helm_c_bear": [C, "helm_bear_head"],
	"helm_c_antler": [C, "helm_antler_hood"],
	"helm_c_ranger_hood": [C, "helm_ranger_hood"],
	"body_d_red_tunic": [D, "armor_red_tunic"],
	"body_d_fur_archer": [D, "armor_fur_archer"],
	"body_d_wolf": [D, "armor_wolf_harness"],
	"body_d_heavy_pelt": [D, "armor_heavy_pelt"],
	"body_d_long_mail": [D, "armor_mail_long"],
	"body_d_cav_mail": [D, "armor_mail_rider"],
	"body_d_rider_leather": [D, "armor_leather_rider"],
	"body_d_maiden_mail": [SM, "armor_maiden_mail"],
	"body_d_maiden_scale": [SM, "armor_maiden_lamellar"],
	"body_d_maiden_scarf": [SM, "armor_maiden_scarf"],
	"helm_d_nasal": [D, "helm_nasal"],
	"helm_d_gilded": [D, "helm_gilded"],
	"helm_d_fur_hood": [D, "helm_fur_hood"],
	"helm_d_horsetail": [D, "helm_horsetail"],
	"helm_d_moss_hood": [D, "helm_moss_hood"],
	"helm_d_wolf_head": [D, "helm_wolf"],
	"helm_d_wolf_mask": [D, "helm_wolf_mask"],
	"helm_d_lynx": [LY, "helm_lynx"],
	"helm_d_maiden_nasal": [SM, "helm_maiden_nasal", "-Wrap"],
	"helm_d_maiden_spectacle": [SM, "helm_maiden_spectacle", "-Wrap"],
	"body_e_xbow_plate": [E, "armor_xbow_plate"],
	"body_e_half_plate": [E, "armor_half_plate"],
	"body_e_breast_jack": [E, "armor_breast_jack"],
	"body_e_royal_xbow": [E, "armor_xbow_royal"],
	"body_e_rider_breast": [E, "armor_rider_breast"],
	"body_e_knight": [E, "armor_knight_plate"],
	"helm_e_iron_cap": [E, "helm_iron_cap"],
	"helm_e_sallet": [E, "helm_sallet"],
	"helm_e_grey_coif": [E, "helm_grey_coif"],
	"helm_e_gorget_hat": [E, "helm_gorget_hat"],
	"helm_e_beak_sallet": [E, "helm_beak_sallet"],
	"helm_e_barbute": [E, "helm_barbute"],
	"helm_e_royal_crest": [E, "helm_royal_crest"],
	"helm_e_knight_helm": [E, "helm_knight"],
	"body_own_b_qi": [B, "armor_hongyi_cav"],
	"helm_own_b_qi": [B, "helm_hongyi"],
	"body_own_f_darovik": [F, "armor_ironhorn"],
	"helm_own_f_darovik": [F, "helm_ironhorn"],
	"body_own_d_eskil": [L2, "armor_d_eskil"],
	"helm_own_d_eskil": [L2, "helm_d_eskil"],
	"body_own_b_pengjichu": [L5, "armor_b_pengjichu"],
	"quiver": [A, "quiver_hip"],
}
## 頭盔的零件檔裡連著臉與頭髮，這裡拿掉：換誰戴就露誰的臉
const NOT_HELM := ["Face", "Eye", "Beard", "Hair", "MetalTie"]

const TAN := Color(0.80, 0.58, 0.42)
const PALE := Color(0.95, 0.76, 0.63)
## 人的長相：skin 膚色、hair 髮色、beard 鬍子 0～2、woman；style 頭髮（short、long、knot 髮髻、bald 禿頂）；tail 辮子（side 一條在胸前、pair 兩條、back 背後一條）
const PEOPLE := {
	"player": {"skin": SKIN, "hair": Color(0.20, 0.12, 0.07), "style": "short"},
	"a_colette": {"skin": PALE, "hair": Color(0.42, 0.19, 0.08), "woman": true, "style": "short", "tail": "side"},
	"a_barnaby": {"skin": TAN, "hair": Color(0.42, 0.38, 0.33), "beard": 2, "style": "bald"},
	"b_ahe": {"skin": SKIN, "hair": Color(0.09, 0.07, 0.07), "style": "knot", "band": Color(0.50, 0.42, 0.30)},
	"b_qi": {"skin": TAN, "hair": Color(0.10, 0.08, 0.08), "beard": 1, "style": "knot", "band": B_RED_D},
	"b_pengjichu": {"skin": SKIN, "hair": Color(0.09, 0.07, 0.07), "beard": 1, "style": "knot", "band": Color(0.60, 0.42, 0.18)},
	"f_darovik": {"skin": TAN, "hair": Color(0.08, 0.06, 0.06), "beard": 2, "style": "long"},
	"c_nisha": {"skin": PALE, "hair": Color(0.72, 0.58, 0.36), "woman": true, "style": "short", "tail": "pair"},
	"c_talvi": {"skin": TAN, "hair": Color(0.58, 0.57, 0.55), "beard": 1, "style": "long"},
	"d_solveig": {"skin": PALE, "hair": Color(0.66, 0.44, 0.17), "woman": true, "style": "short", "tail": "back"},
	"d_eskil": {"skin": SKIN, "hair": Color(0.27, 0.145, 0.07), "beard": 2, "style": "long"},
	"e_hannes": {"skin": PALE, "hair": Color(0.45, 0.32, 0.17), "style": "short"},
	"e_dietmar": {"skin": SKIN, "hair": Color(0.34, 0.33, 0.33), "beard": 1, "style": "bald"},
}


## 全部圖層的名字（look_configs.py 讀 PIECES 與 PEOPLE 產生設定檔，順序要一樣）
static func _pieces_of(layer: String, root: Node3D) -> void:
	var who := layer.get_slice("_", 0)
	if who in ["face", "hair", "tail"]:
		var p: Dictionary = PEOPLE[layer.substr(5)]
		match who:
			"face": _face(root, p)
			"hair": _hair(root, p)
			"tail": _tail(root, p)
		return
	var parts: GDScript = load(PIECES[layer][0])
	for piece: String in PIECES[layer].slice(1):
		if not piece.begins_with("-"):
			parts.call(piece, root)


## 一副骨架掛上這幾個圖層的零件，名字開頭 = 圖層。烘圖時每次只掛要烘的那一層（零件自己加的關節同名會搶），dummy 是假人
static func build_wear(layers: Array, dummy := true) -> Node3D:
	NationRigs._k = 0
	var root := ProceduralRigs.build_knight()
	for m in root.find_children("*", "MeshInstance3D", true, false):
		m.get_parent().remove_child(m)
		m.free()
	for layer: String in layers:
		var had := {}
		for m in root.find_children("*", "MeshInstance3D", true, false):
			had[m] = true
		_pieces_of(layer, root)
		var drop: Array = NOT_HELM.duplicate() if layer.begins_with("helm_") else []
		for piece: String in PIECES.get(layer, []):
			if piece.begins_with("-"):
				drop.append(piece.substr(1))
		for m in root.find_children("*", "MeshInstance3D", true, false):
			if had.has(m):
				continue
			if drop.any(func(f: String) -> bool: return String(m.name).begins_with(f)):
				m.get_parent().remove_child(m)
				m.free()
			else:
				m.name = layer + "__" + String(m.name)
	if dummy:
		_dummy(root)
		if "helm_d_headband" in layers:      # 頭帶繞在頭髮外面：拿頭髮的形狀擋住後半圈
			_loft(_j(root, "Head"), "dummy_head__", [[0.325, 0.02, 0.02, -0.01], [0.30, 0.09, 0.095, -0.01], [0.24, 0.138, 0.143, -0.01], [0.18, 0.146, 0.15, -0.01]], DARK)
	_j(root, "Head").scale = HEAD
	_broaden(root)
	_dress(root)
	return root


## 烘圖器用：命令列 --layers= 指定的那幾層
static func build_baking() -> Node3D:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--layers="):
			return build_wear(Array(a.get_slice("=", 1).split(",", false)))
	return build_wear(PIECES.keys())


## 通用假人：一般板甲的粗細。dummy_body 身體與手腳、dummy_head 臉
static func _dummy(root: Node3D) -> void:
	var had := root.find_children("*", "MeshInstance3D", true, false)
	_limbs(root, {"arm": DARK, "fore": DARK, "glove": DARK, "thigh": DARK, "shin": DARK, "boot": DARK, "w": 1.03})
	_loft(_j(root, "Spine"), "Trunk", [[0.50, 0.13, 0.12], [0.43, 0.212, 0.152], [0.25, 0.212, 0.180], [0.0, 0.185, 0.155]], DARK)
	_loft(_j(root, "Hips"), "Trunk", [[0.10, 0.20, 0.172], [-0.12, 0.240, 0.210], [-0.28, 0.275, 0.240]], DARK)
	for s in ["L", "R"]:
		_ball(_j(root, "Shoulder" + s), "Cap", Vector3(0.25, 0.20, 0.27), Vector3(0, 0.03, 0), DARK)
	for m in root.find_children("*", "MeshInstance3D", true, false):
		if not had.has(m):
			m.name = "dummy_body__" + String(m.name)
	_ball(_j(root, "Head"), "dummy_head__", Vector3(0.245, 0.285, 0.25), Vector3(0, 0.13, 0.01), DARK)


# ---------------------------------------------------------------------------
# 人的頭
# ---------------------------------------------------------------------------
static func _face(root: Node3D, p: Dictionary) -> void:
	var skin: Color = p["skin"]
	var hair: Color = p["hair"]
	var head := _j(root, "Head")
	_cyl(head, "FaceNeck", 0.070, 0.080, 0.16, Vector3(0, -0.04, -0.01), skin.darkened(0.12))
	if p.get("woman", false):
		_ball(head, "Face", Vector3(0.225, 0.26, 0.235), Vector3(0, 0.145, 0.01), skin)
		_ball(head, "FaceChin", Vector3(0.12, 0.12, 0.12), Vector3(0, 0.055, 0.055), skin)
	else:
		_ball(head, "Face", Vector3(0.245, 0.29, 0.25), Vector3(0, 0.13, 0.01), skin)
		_box(head, "FaceJaw", Vector3(0.155, 0.09, 0.11), Vector3(0, 0.045, 0.055), skin)
		_box(head, "FaceNose", Vector3(0.036, 0.065, 0.035), Vector3(0, 0.110, 0.140), skin.darkened(0.12))
	for s in [1.0, -1.0]:
		_box(head, "Eye", Vector3(0.036, 0.036, 0.03), Vector3(0.054 * s, 0.140, 0.120), DARK)
		_box(head, "BrowHair", Vector3(0.066, 0.022, 0.03), Vector3(0.057 * s, 0.182, 0.122), hair, Vector3(0, 0, 4 * s))
	# 兩側與後頸的短髮：戴頭盔時從盔底露出來
	_loft(head, "BrowHair", [[0.215, 0.133, 0.133, -0.012], [0.10, 0.135, 0.136, -0.020], [0.02, 0.112, 0.118, -0.032]], hair, Vector2(1.15, TAU - 1.15))
	var beard := int(p.get("beard", 0))
	if beard > 0:
		_ball(head, "Beard", Vector3(0.21, 0.13, 0.14), Vector3(0, 0.015, 0.075), hair)
		_box(head, "Beard", Vector3(0.115, 0.030, 0.03), Vector3(0, 0.078, 0.128), hair)
	if beard > 1:
		_ball(head, "Beard", Vector3(0.19, 0.20, 0.12), Vector3(0, -0.05, 0.10), hair)


static func _hair(root: Node3D, p: Dictionary) -> void:
	var c: Color = p["hair"]
	var head := _j(root, "Head")
	if p["style"] == "bald":                # 頭頂光的，兩側留著
		_loft(head, "Face", [[0.300, 0.001, 0.001, -0.01], [0.272, 0.086, 0.090, -0.01], [0.215, 0.128, 0.128, -0.010]], p["skin"])
		_loft(head, "Hair", [[0.235, 0.133, 0.130, -0.020], [0.10, 0.142, 0.142, -0.022], [0.02, 0.120, 0.125, -0.034]], c, Vector2(1.30, TAU - 1.30))
		return
	var low := -0.13 if p["style"] == "long" else 0.03
	LordParts._hair(head, c, low, 1.05)
	if p.get("woman", false):              # 中分的瀏海
		for s in [1.0, -1.0]:
			_box(head, "Hair", Vector3(0.10, 0.045, 0.03), Vector3(0.050 * s, 0.232, 0.104), c, Vector3(-28, 0, -24 * s))
	elif p["style"] == "short":            # 往一邊梳的瀏海
		_ball(head, "Hair", Vector3(0.20, 0.075, 0.09), Vector3(0.02, 0.262, 0.085), c.lightened(0.05), Vector3(0, 0, -8))
	if p["style"] == "knot":
		_cyl(head, "Band", 0.060, 0.064, 0.045, Vector3(0, 0.325, -0.035), p["band"])
		_ball(head, "Hair", Vector3(0.115, 0.13, 0.115), Vector3(0, 0.385, -0.035), c)


static func _tail(root: Node3D, p: Dictionary) -> void:
	var c: Color = p["hair"]
	var spine := _j(root, "Spine")
	var tie := Color(0.50, 0.16, 0.12)
	if p["tail"] == "back":
		LordParts._braid(spine, c, Vector3(0, 0.50, -0.185), Vector3(0, -0.080, -0.006), 6, 0.115, tie)
		return
	for s in ([1.0, -1.0] if p["tail"] == "pair" else [1.0]):
		LordParts._braid(spine, c, Vector3(0.115 * s, 0.47, 0.150), Vector3(-0.004 * s, -0.078, 0.009), 4, 0.085, tie)
