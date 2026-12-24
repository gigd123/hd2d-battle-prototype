extends TribeTacks
## 黑林鐵騎的坐騎：棕到黑褐的重挽馬，蹄子上方一圈長毛。COATS：馬的名稱 → [毛色, 口鼻深色, 腳踝, 馬具函式]

const F_BROWN_D := Color(0.17, 0.105, 0.075)
const F_BLACK := Color(0.125, 0.100, 0.090)
const COATS := {
	"horse_f_rider": [Color(0.36, 0.22, 0.13), F_BROWN_D, F_BROWN_D, "_f_rider"],
	"horse_f_armored": [Color(0.27, 0.16, 0.11), F_BROWN_D, F_BROWN_D, "_f_armored"],
	"horse_f_heavy": [F_BROWN_D, F_BLACK, F_BLACK, "_f_heavy"],
	"horse_f_iron_horn": [F_BLACK, C.DARK, C.DARK, "_f_iron_horn"],
}


## 黑林鐵騎的馬具共用：蹄子上方一圈長毛（重挽馬），名字帶 Fur 才有毛的花紋
static func _f_feather(root: Node3D, c: Color) -> void:
	for ln: String in ["FL", "FR", "HL", "HR"]:
		C.loft(M.j(root, "Knee" + ln), "FurFeather" + ln, [[-0.30, 0.056, 0.064], [-0.42, 0.090, 0.100], [-0.50, 0.100, 0.112]], c).set_meta("pattern", 5)


## 馬背後半的毛皮：一塊皮加下緣一排毛團。out = 往外多少（蓋在馬甲外面時用）
static func _f_rump_fur(body: Node3D, c: Color, low: float, out := 0.0) -> void:
	var cl := [[-0.90 - out, 0.24 + out, 0.33 + out * 0.4, low + 0.10], [-0.70, 0.350 + out, 0.43 + out * 0.4, low], [-0.36, 0.358 + out, 0.42 + out * 0.4, low + 0.04]]
	M.cloth(body, "FurRump", cl, c)
	body.get_node("FurRump").set_meta("pattern", 5)
	for sx in [1.0, -1.0]:
		for k in 5:
			C.ball(body, "FurRumpHem%d_%d" % [int(sx), k], Vector3(0.07, 0.14, 0.14), Vector3((0.385 + out - 0.05 * float(k == 0)) * sx, low - 0.02 - 0.03 * (k % 2), -0.84 + 0.12 * k), c.darkened(0.14 * (k % 2))).set_meta("pattern", 5)


## 林地騎手的馬具：一塊棕毛皮鞍墊，鞍後捲一條陣營色毯子
static func _f_rider(root: Node3D) -> void:
	var body := M.j(root, "Body")
	M._c_fur_pad(body, NationPartsF.F_FUR_D, 0.0)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	C.cyl(body, "TeamBlanketRoll", 0.085, 0.085, 0.56, Vector3(0, 0.46, -0.40), C.TEAM, Vector3(0, 0, 90))
	M._bridle(root)


## 披甲騎兵的馬具：松綠鞍布、寬皮胸帶與後鞦帶，釘鐵圓片，沒有馬甲（馬沒有減傷）
static func _f_armored(root: Node3D) -> void:
	var P := NationPartsF
	var body := M.j(root, "Body")
	var pad := [[-0.42, 0.345, 0.40, -0.20], [-0.05, 0.350, 0.380, -0.20], [0.34, 0.345, 0.390, -0.20]]
	M.cloth(body, "SaddleCloth", pad, P.F_PINE)
	M.cloth(body, "SaddleHem", pad.map(func(r): return [r[0], r[1] + 0.008, r[2], r[3] - 0.03]), P.F_LEATHER, 0.0, 0.15)
	M._team_saddle_cloth(body, P.F_LEATHER_D, -0.05)
	M._c_fur_pad(body, P.F_FUR, 0.13)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	M._bridle(root)
	M.cloth(body, "StrapRump", [[-0.93, 0.10, 0.20, 0.02], [-0.88, 0.25, 0.32, 0.02], [-0.68, 0.345, 0.42, 0.04], [-0.42, 0.352, 0.41, 0.06]], P.F_LEATHER_D, 0.0, 0.16)
	for sx in [1.0, -1.0]:
		C.ball(body, "MetalDisc%d" % sx, Vector3(0.05, 0.12, 0.12), Vector3(0.36 * sx, 0.08, -0.62), P.F_IRON_L)
		C.ball(M.j(root, "Neck"), "MetalDiscN%d" % sx, Vector3(0.10, 0.12, 0.05), Vector3(0.13 * sx, 0.06, 0.285), P.F_IRON_L)
	C.ball(M.j(root, "Neck"), "MetalDiscC", Vector3(0.13, 0.13, 0.05), Vector3(0, 0.05, 0.325), P.F_IRON_L)
	_f_feather(root, F_BROWN_D)


## 黑林甲騎的馬具：前胸與脖子是一排排鐵甲片，後半是毛皮，面甲額頭一根短鐵角（重型戰馬）
static func _f_heavy(root: Node3D) -> void:
	var P := NationPartsF
	var body := M.j(root, "Body")
	_f_rump_fur(body, P.F_FUR, -0.10)
	var pt := [[0.26, 0.352, 0.40, -0.16], [0.52, 0.335, 0.42, -0.28], [0.72, 0.275, 0.38, -0.30], [0.85, 0.150, 0.26, -0.22], [0.89, 0.04, 0.14, -0.06]]
	_f_scale_cloth(body, "MetalPeytral", pt, 4, P.F_IRON, P.F_IRON_D)
	M._team_saddle_cloth(body, P.F_LEATHER_D, -0.08, 0.368)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	_f_crinet(root, P.F_IRON, P.F_IRON_D, Color(0, 0, 0, 0))
	var head := M._e_chanfron(root, P.F_IRON_L, P.F_IRON)
	C.cyl(head, "MetalChanfronHorn", 0.0, 0.040, 0.18, Vector3(0, 0.235, 0.12), P.F_IRON_L, Vector3(35, 0, 0))
	C.ball(head, "TeamHeadPlume", Vector3(0.08, 0.22, 0.13), Vector3(0, 0.26, -0.05), C.TEAM, Vector3(-32, 0, 0))
	_f_feather(root, F_BLACK)


## 一排排甲片的布（由下往上，越下面越往外張）
static func _f_scale_cloth(body: Node3D, n: String, cl: Array, rows: int, c1: Color, c2: Color) -> void:
	for i in rows:
		var out := 0.012 + 0.036 * (1.0 - float(i) / rows)
		M.cloth(body, "%s%d" % [n, i], cl.map(func(r): return [r[0] * (1.0 + out * 0.5), r[1] + out, r[2], r[3]]), c1 if i % 2 == 0 else c2, float(i) / rows, float(i + 1) / rows)
		body.get_node("%s%d" % [n, i]).set_meta("pattern", 8)


## 頸甲：一排排甲片，edge = 每排下緣鑲邊（透明 = 不鑲）
static func _f_crinet(root: Node3D, c1: Color, c2: Color, edge: Color) -> void:
	M._e_crinet(root, c1, c2, 5, edge)
	for m in M.j(root, "Neck").get_children():
		if String(m.name).begins_with("MetalCrinet") and not String(m.name).contains("Edge"):
			m.set_meta("pattern", 2)


## 鐵角重騎的馬具（照概念圖）：鐵角面甲（額頭與鼻樑各一對大角）、胸前一整塊尖刺胸甲、甲片馬衣垂鎖甲，馬臀蓋一張熊皮（優質重型戰馬）
static func _f_iron_horn(root: Node3D) -> void:
	var P := NationPartsF
	var body := M.j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.08], [-0.90, 0.22, 0.32, -0.28], [-0.70, 0.340, 0.42, -0.38], [-0.40, 0.348, 0.41, -0.32], [-0.05, 0.345, 0.37, -0.18],
		[0.25, 0.343, 0.39, -0.22], [0.50, 0.322, 0.42, -0.40], [0.72, 0.262, 0.38, -0.40], [0.84, 0.13, 0.24, -0.30], [0.87, 0.03, 0.12, -0.10]]
	M.cloth(body, "MailBard", cl.map(func(r): return [r[0], r[1] + 0.02, r[2], r[3] - 0.10 * float(absf(r[0]) > 0.3)]), P.F_MAIL)
	body.get_node("MailBard").set_meta("pattern", 3)
	_f_scale_cloth(body, "MetalBard", cl, 5, P.F_IRON, P.F_IRON_D)
	M.cloth(body, "MetalBardHem", cl.map(func(r): return [r[0] * 1.026, r[1] + 0.054, r[2], r[3] - 0.03]), P.F_COPPER, 0.0, 0.07)
	_f_rump_fur(body, P.F_FUR_D, 0.02, 0.055)
	# 胸甲板與尖刺
	var pt := [[0.46, 0.385, 0.40, -0.14], [0.62, 0.350, 0.40, -0.20], [0.76, 0.285, 0.36, -0.22], [0.89, 0.165, 0.26, -0.16], [0.94, 0.05, 0.14, -0.04]]
	M.cloth(body, "MetalPeytral", pt, P.F_IRON_L)
	M.cloth(body, "MetalPeytralHem", pt.map(func(r): return [r[0] * 1.01, r[1] + 0.012, r[2], r[3] - 0.02]), P.F_COPPER, 0.0, 0.18)
	for q in [[0.36, 0.62, 80.0], [0.20, 0.90, 30.0]]:
		for sx in [1.0, -1.0]:
			C.cyl(body, "MetalSpike%d_%d" % [int(q[2]), int(sx)], 0.0, 0.055, 0.15, Vector3((q[0] + 0.06 * sin(deg_to_rad(q[2]))) * sx, 0.02, q[1] + 0.06 * cos(deg_to_rad(q[2]))), P.F_COPPER, Vector3(90, q[2] * sx, 0))
	M._team_saddle_cloth(body, P.F_COPPER, -0.04, 0.398)
	M._saddle(body, C.LEATHER_D, P.F_COPPER, P.F_FUR_D)
	_f_crinet(root, P.F_IRON, P.F_IRON_D, P.F_COPPER)
	var head := M._e_chanfron(root, P.F_IRON_L, P.F_IRON)
	C.box(head, "MetalChanfronRidge", Vector3(0.04, 0.05, 0.40), Vector3(0, 0.150, 0.19), P.F_COPPER, Vector3(12, 0, 0))
	for sx in [1.0, -1.0]:
		# 名字開頭要在 hd_horse.json 的 front 圖層 copy 清單裡（MetalChanfron*），面向鏡頭時角才會畫在騎士前面
		P._horn(head, "MetalChanfronHorn", Vector3(0.075 * sx, 0.17, 0.05), [Vector3(0.9 * sx, 0.7, -0.2), Vector3(0.45 * sx, 0.9, -0.7), Vector3(0.0, 0.6, -1.0)], 0.115, 0.048, P.F_IRON_L, P.F_BONE)
		P._horn(head, "MetalChanfronHorn", Vector3(0.050 * sx, 0.15, 0.30), [Vector3(0.4 * sx, 1.0, 0.0), Vector3(0.1 * sx, 0.9, -0.5)], 0.075, 0.034, P.F_IRON_L, P.F_BONE)
	C.ball(head, "TeamHeadPlume", Vector3(0.10, 0.28, 0.15), Vector3(0, 0.27, -0.08), C.TEAM, Vector3(-34, 0, 0))
	_f_feather(root, C.DARK)
