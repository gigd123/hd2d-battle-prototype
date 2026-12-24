extends TribeTacks
## 裂海山嶺的坐騎。COATS：馬的名稱 → [毛色, 口鼻深色, 腳踝, 馬具函式]

const COATS := {
	"horse_m_scout": [Color(0.36, 0.31, 0.25), Color(0.15, 0.125, 0.105), Color(0.15, 0.125, 0.105), "_m_scout_tack"],
	"horse_m_trade": [Color(0.29, 0.20, 0.14), Color(0.13, 0.095, 0.08), Color(0.62, 0.58, 0.50), "_m_trade_tack"],
}


## 裂海山嶺斥候的馬具：岩灰毛毯、皮鞍，鞍後一捲陣營色毯子，右側掛一捆麻繩
static func _m_scout_tack(root: Node3D) -> void:
	var L := NationPartsM
	var body := M.j(root, "Body")
	var pad := [[-0.32, 0.340, 0.395, 0.02], [-0.05, 0.345, 0.380, -0.02], [0.24, 0.340, 0.390, 0.02]]
	M.cloth(body, "SaddleCloth", pad, L.STONE)
	M.cloth(body, "SaddleHem", pad.map(func(r): return [r[0], r[1] + 0.008, r[2], r[3] - 0.03]), L.SAGE_D, 0.0, 0.16)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	C.cyl(body, "TeamBlanketRoll", 0.085, 0.085, 0.56, Vector3(0, 0.46, -0.40), C.TEAM, Vector3(0, 0, 90))
	_m_rope(body, Vector3(-0.375, 0.10, -0.24))
	M._bridle(root)


## 裂海山嶺商路騎兵的馬具：灰綠鞍墊、陣營色鞍布，鞍後左右各一個皮馱袋，上面綁一捲毯子
static func _m_trade_tack(root: Node3D) -> void:
	var L := NationPartsM
	var body := M.j(root, "Body")
	var pad := [[-0.40, 0.340, 0.40, -0.16], [-0.05, 0.345, 0.380, -0.16], [0.32, 0.340, 0.390, -0.16]]
	M.cloth(body, "SaddleCloth", pad, L.SAGE)
	M.cloth(body, "SaddleHem", pad.map(func(r): return [r[0], r[1] + 0.008, r[2], r[3] - 0.03]), L.STONE, 0.0, 0.16)
	M._team_saddle_cloth(body, C.LEATHER_D, 0.00, 0.350)
	M._saddle(body, C.LEATHER_D, C.LEATHER, C.LEATHER)
	for m in [1.0, -1.0]:
		C.ball(body, "Bag%d" % int(m), Vector3(0.17, 0.32, 0.32), Vector3(0.375 * m, 0.10, -0.46), L.HIDE_L)
		C.ball(body, "BagFlap%d" % int(m), Vector3(0.19, 0.16, 0.33), Vector3(0.375 * m, 0.19, -0.46), L.HIDE)
	C.cyl(body, "BlanketRoll", 0.080, 0.080, 0.58, Vector3(0, 0.45, -0.46), L.STONE, Vector3(0, 0, 90))
	_m_rope(body, Vector3(-0.385, 0.16, 0.20))
	M._bridle(root)


## 掛在鞍邊的一捆麻繩
static func _m_rope(body: Node3D, at: Vector3) -> void:
	for k in 12:
		var a := TAU * k / 12.0
		C.ball(body, "Rope%d" % k, Vector3(0.05, 0.07, 0.07), at + Vector3(0, cos(a) * 0.13, sin(a) * 0.095), NationPartsM.ROPE if k % 3 else NationPartsM.ROPE.darkened(0.3))
