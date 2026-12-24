extends TribeTacks
## 赤日綠洲的坐騎。COATS：馬的名稱 → [毛色, 口鼻深色, 腳踝, 馬具函式]

const COATS := {
	"horse_o_rider": [Color(0.50, 0.38, 0.23), Color(0.24, 0.17, 0.11), Color(0.50, 0.38, 0.23), "_o_rider"],
	"horse_o_scimitar": [Color(0.43, 0.26, 0.14), Color(0.20, 0.12, 0.08), Color(0.55, 0.50, 0.42), "_o_scimitar"],
	"horse_o_scale": [Color(0.34, 0.20, 0.12), Color(0.16, 0.10, 0.07), Color(0.16, 0.10, 0.07), "_o_scale"],
	"horse_o_iron": [Color(0.52, 0.40, 0.25), Color(0.20, 0.15, 0.11), Color(0.20, 0.15, 0.11), "_o_iron"],
}


static func _o_rider(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_pad(body, NationPartsO.SAND_D, NationPartsO.RUST, 0.02)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	_blanket(body)
	M._bridle(root)


## 赭紅長鞍布滾沙色邊、胸前一排穗子
static func _o_scimitar(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_pad(body, NationPartsO.RUST, NationPartsO.SAND, -0.18, -0.42, 0.32)
	M._team_saddle_cloth(body, NationPartsO.SAND, -0.01)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	M._bridle(root)
	_tassels(root, 5, NationPartsO.RUST)


## 皮鱗馬甲、皮面甲
static func _o_scale(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_peytral(body, NationPartsO.HIDE, NationPartsO.HIDE_D, NationPartsO.RUST, 5, -0.30)
	_crupper(body, NationPartsO.HIDE, NationPartsO.HIDE_D, NationPartsO.RUST, 4, -0.16)
	_pad(body, NationPartsO.SAND_D, NationPartsO.RUST, -0.14, -0.30, 0.26)
	M._team_saddle_cloth(body, NationPartsO.SAND, 0.0, 0.392)
	M._saddle(body, C.LEATHER_D, C.LEATHER, C.LEATHER)
	M._bridle(root)
	_chanfron(root, TribeParts.IRON, NationPartsO.HIDE_D)


## 藍灰鐵鱗馬甲、下緣赭紅布、鐵頸甲與面甲、銅飾（概念圖右）
static func _o_iron(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_crupper(body, NationPartsO.O_BLUE_IRON, NationPartsO.O_BLUE_IRON_D, NationPartsO.RUST, 5, -0.32)
	_peytral(body, NationPartsO.O_BLUE_IRON, NationPartsO.O_BLUE_IRON_D, NationPartsO.RUST, 6, -0.44)
	_pad(body, NationPartsO.RUST, NationPartsO.SAND, -0.20, -0.32, 0.28)
	M._team_saddle_cloth(body, TribeParts.BRASS.darkened(0.1), -0.02, 0.395)
	M._saddle(body, C.LEATHER_D, TribeParts.BRASS, NationPartsO.RUST_D)
	M._e_crinet(root, NationPartsO.O_BLUE_IRON, NationPartsO.O_BLUE_IRON_D, 5)
	var head := _chanfron(root, NationPartsO.O_BLUE_IRON, NationPartsO.O_BLUE_IRON_D, 0.15)
	C.cyl(head, "MetalChanfronBoss", 0.045, 0.050, 0.03, Vector3(0, 0.165, 0.10), TribeParts.BRASS, Vector3(12, 0, 0))
	M.tube(head, "Noseband", [[0.40, 0.080, 0.115, 0.0], [0.44, 0.078, 0.110, 0.0]], C.LEATHER_D)
	_head_plume(root)
