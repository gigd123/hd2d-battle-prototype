class_name WearRigs
extends NationRigs
## 可以換穿的人物（試做，2026-12-31）：臉、頭盔（或頭髮）、身體盔甲各烘成一個圖層，遊戲裡任意搭配疊起來。
## 一副骨架同時掛著所有零件，用名字開頭分圖層（configs/hd_hero_wear.json）：face_<人>、armor_<盔甲>、helm_<頭盔或頭髮>、quiver_<人>。
## 零件直接用各國與領主現成的模型，不用重做；要加一套就在 PIECES 加一行、設定檔加一個圖層，再只烘那一層（--layers=）。
##
## 每個圖層都不知道會跟誰搭，所以互相遮住的地方照一個通用的假人（dummy_）挖掉，不照某一套盔甲：
## 由後往前疊 臉 → 盔甲 → 頭盔 → 箭袋 → 武器。盔甲在通用的臉前後才挖洞，圍領、肩甲擋住下巴時才會對。

const LOOK := "h_wear"
const HERO := "res://tools/sprite_baker/hero_parts.gd"
const A := "res://tools/sprite_baker/nation_parts_a.gd"
## 圖層 → [零件檔, 零件...]。頭盔的零件檔裡本來就連著臉，這裡會把臉拿掉（FACE）
const PIECES := {
	"face_guhong": [HERO, "helm_guhong"],
	"armor_guhong": [HERO, "armor_guhong", "cape_guhong", "quiver_guhong"],
	"armor_a_knight": [A, "armor_plate_jupon"],
	"helm_guhong": [HERO, "helm_guhong"],
	"helm_a_knight": [A, "helm_open_bascinet"],
	"hair_guhong": [HERO, "head_guhong"],
	"quiver_guhong": [HERO, "quiver_guhong"],
}
const FACE := ["Face", "Eye", "Beard", "BrowHair"]


static func build_wear() -> Node3D:
	NationRigs._k = 0
	var root := ProceduralRigs.build_knight()
	for m in root.find_children("*", "MeshInstance3D", true, false):
		m.get_parent().remove_child(m)
		m.free()
	for layer: String in PIECES:
		var had := {}
		for m in root.find_children("*", "MeshInstance3D", true, false):
			had[m] = true
		var parts: GDScript = load(PIECES[layer][0])
		for piece: String in PIECES[layer].slice(1):
			parts.call(piece, root)
		if layer.begins_with("face_"):      # 頭盔底下露出來的脖子
			_cyl(_j(root, "Head"), "FaceNeck", 0.075, 0.085, 0.16, Vector3(0, -0.04, -0.01), HeroParts.TAN.darkened(0.12))
		for m in root.find_children("*", "MeshInstance3D", true, false):
			if had.has(m):
				continue
			var is_face := FACE.any(func(f: String) -> bool: return String(m.name).begins_with(f))
			if not layer.begins_with("armor_") and not layer.begins_with("quiver_") and is_face != layer.begins_with("face_"):
				m.get_parent().remove_child(m)
				m.free()
			else:
				m.name = layer + "__" + String(m.name)
	HeroParts.weapon_guhong_zhan(root)
	for m in _j(root, "WeaponMount").find_children("*", "MeshInstance3D", true, false):
		m.name = "Weapon__" + String(m.name)
	HeroParts.bow_zhentian(root)
	_dummy(root)
	_j(root, "Head").scale = HEAD
	_broaden(root)
	_dress(root)
	return root


## 通用假人：一般板甲的粗細。dummy_body 身體與手腳、dummy_head 臉、dummy_dome 頭盔頂（只擋武器）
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
	var head := _j(root, "Head")
	_ball(head, "dummy_head__", Vector3(0.245, 0.285, 0.25), Vector3(0, 0.13, 0.01), DARK)
	_loft(head, "dummy_dome__", [[0.42, 0.02, 0.02], [0.36, 0.085, 0.09], [0.26, 0.148, 0.156], [0.04, 0.152, 0.158]], DARK)
