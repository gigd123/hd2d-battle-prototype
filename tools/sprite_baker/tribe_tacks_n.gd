extends TribeTacks
## 蒼原遊牧的坐騎。COATS：馬的名稱 → [毛色, 口鼻深色, 腳踝, 馬具函式]

const COATS := {
	"horse_n_herder": [Color(0.47, 0.37, 0.24), Color(0.20, 0.15, 0.10), Color(0.24, 0.18, 0.12), "_n_herder"],
	"horse_n_steppe": [Color(0.54, 0.44, 0.29), Color(0.26, 0.19, 0.13), Color(0.22, 0.16, 0.11), "_n_steppe"],
	"horse_n_lancer": [Color(0.37, 0.24, 0.15), Color(0.17, 0.11, 0.08), Color(0.17, 0.11, 0.08), "_n_lancer"],
	"horse_n_swift": [Color(0.47, 0.46, 0.44), Color(0.22, 0.21, 0.21), Color(0.24, 0.23, 0.23), "_n_swift"],
	"horse_n_armored": [Color(0.27, 0.19, 0.13), Color(0.13, 0.10, 0.08), Color(0.13, 0.10, 0.08), "_n_armored"],
	"horse_n_lance": [Color(0.42, 0.20, 0.10), Color(0.22, 0.11, 0.07), Color(0.20, 0.11, 0.08), "_n_lance"],
	"horse_n_darkmane": [Color(0.12, 0.115, 0.125), Color(0.08, 0.08, 0.09), Color(0.08, 0.08, 0.09), "_n_darkmane"],
	"horse_n_hawk": [Color(0.60, 0.57, 0.50), Color(0.33, 0.28, 0.24), Color(0.60, 0.57, 0.50), "_n_hawk"],
}


static func _n_herder(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_pad(body, NationPartsN.FELT_D, NationPartsN.FELT, 0.04)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	_blanket(body)
	M._bridle(root)


static func _n_steppe(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_pad(body, NationPartsN.KHAKI, NationPartsN.FELT, -0.14)
	M._team_saddle_cloth(body, C.LEATHER_D, 0.0)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	M._bridle(root)
	C.ball(M.j(root, "Neck"), "MetalBoss", Vector3(0.09, 0.09, 0.05), Vector3(0, 0.05, 0.325), C.STEEL)


static func _n_lancer(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_pad(body, C.LEATHER, C.LEATHER_D, -0.14, -0.40, 0.32)
	M._team_saddle_cloth(body, C.LEATHER_D, 0.0)
	M._c_fur_pad(body, NationPartsN.PELT_D, 0.12)
	M._saddle(body, C.LEATHER_D, C.LEATHER_D, C.LEATHER_D)
	M._bridle(root)


static func _n_swift(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_pad(body, NationPartsN.TEAL, NationPartsN.PELT, -0.16)
	M._team_saddle_cloth(body, NationPartsN.PELT, 0.0)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	M._bridle(root)
	_tassels(root, 3, NationPartsN.TEAL)


## 皮甲片的胸甲與面甲
static func _n_armored(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_peytral(body, C.LEATHER, C.LEATHER_D, NationPartsN.FELT_D, 4, -0.26)
	_crupper(body, C.LEATHER, C.LEATHER_D, NationPartsN.FELT_D, 3, -0.10)
	_pad(body, NationPartsN.KHAKI, NationPartsN.FELT_D, -0.12, -0.30, 0.26)
	M._team_saddle_cloth(body, C.LEATHER_D, 0.0, 0.392)
	M._saddle(body, C.LEATHER_D, C.LEATHER, C.LEATHER)
	M._bridle(root)
	_chanfron(root, C.LEATHER, C.LEATHER_D)


## 鐵面甲、鐵頸甲、銅扣皮胸帶（概念圖中）
static func _n_lance(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_peytral(body, TribeParts.IRON, TribeParts.IRON_D, C.LEATHER_D, 4, -0.26)
	_crupper(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D, 3, -0.06)
	_pad(body, NationPartsN.TEAL, NationPartsN.FELT, -0.14, -0.30, 0.26)
	M._team_saddle_cloth(body, NationPartsN.FELT, 0.0, 0.392)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	M._e_crinet(root, TribeParts.IRON, TribeParts.IRON_D, 4)
	_chanfron(root, TribeParts.IRON, TribeParts.IRON_D)
	M.tube(M.j(root, "HeadJ"), "Noseband", [[0.40, 0.080, 0.115, 0.0], [0.44, 0.078, 0.110, 0.0]], C.LEATHER_D)


## 黑馬、烏黑甲片胸甲與後臀甲、暗紅鞍墊（概念圖右）
static func _n_darkmane(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_peytral(body, NationPartsN.N_BLACK_L, NationPartsN.IRON_D, C.LEATHER, 5, -0.36)
	_crupper(body, NationPartsN.N_BLACK_L, NationPartsN.IRON_D, C.LEATHER, 4, -0.22)
	_pad(body, NationRigs.B_RED_D, C.LEATHER, -0.16, -0.30, 0.26)
	M._team_saddle_cloth(body, C.LEATHER, -0.02, 0.392)
	M._saddle(body, C.LEATHER_D, NationPartsN.BRASS, C.LEATHER_D)
	M._e_crinet(root, NationPartsN.N_BLACK_L, NationPartsN.N_BLACK, 5)
	_chanfron(root, NationPartsN.IRON_D, NationPartsN.N_BLACK_L)
	M.tube(M.j(root, "HeadJ"), "Noseband", [[0.40, 0.080, 0.115, 0.0], [0.44, 0.078, 0.110, 0.0]], C.LEATHER)
	_head_plume(root)


## 淺色快馬、青灰長鞍布滾銅邊、銅額飾與胸前穗子
static func _n_hawk(root: Node3D) -> void:
	var body := M.j(root, "Body")
	_pad(body, NationPartsN.TEAL, NationPartsN.BRASS.darkened(0.15), -0.22, -0.46, 0.34)
	M._team_saddle_cloth(body, NationPartsN.BRASS.darkened(0.15), -0.02)
	M._c_fur_pad(body, NationPartsN.PELT, 0.12)
	M._saddle(body, C.LEATHER_D, NationPartsN.BRASS, C.LEATHER_D)
	M._bridle(root)
	_tassels(root, 5, NationPartsN.TEAL)
	C.ball(M.j(root, "HeadJ"), "MetalChanfron", Vector3(0.11, 0.05, 0.14), Vector3(0, 0.135, 0.08), NationPartsN.BRASS)
	_head_plume(root, 0.18)
