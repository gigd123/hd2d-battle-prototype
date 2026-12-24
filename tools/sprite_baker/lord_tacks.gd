class_name LordTacks
## 國王與領主專屬坐騎的毛色與馬具（2026-12-24）。體型同一般戰馬／雪鹿，只換外觀；數值沿用原本那匹（TroopDefs.HORSES）。
## A 國領主照騎士的習慣，馬衣用自己的家色；其他國只有國王有專屬坐騎。積木沿用 MountRigs。

const M := preload("res://tools/sprite_baker/mount_rigs.gd")
const C := preload("res://tools/art_sample/sample_rigs.gd")
const N := preload("res://tools/sprite_baker/nation_rigs.gd")
const L := preload("res://tools/sprite_baker/lord_parts.gd")

const GREY_WHITE := Color(0.60, 0.59, 0.57)
const GOLDEN := Color(0.46, 0.27, 0.10)      # 皇帝的馬：金棕色、黑鬃
const LIVER := Color(0.23, 0.14, 0.10)


static func has(kind: String) -> bool:
	return kind.begins_with("horse_l_")


static func dress(root: Node3D, kind: String) -> void:
	match kind:
		"horse_l_a_king":
			M._horse_body(root, GREY_WHITE, M.DAPPLE, M.DAPPLE)
			_caparison(root, N.A_IVORY.darkened(0.16), N.A_BLUE, C.GOLD, C.GOLD.darkened(0.12), C.GOLD)
			_crownlet(root, C.GOLD)
		"horse_l_a_grant":
			M._horse_body(root, M.B_COAT_D, C.DARK, C.DARK)
			_caparison(root, L.CRIMSON, N.A_IVORY.darkened(0.12), N.A_IVORY.darkened(0.12), N.A_PLATE, N.A_PLATE_D)
		"horse_l_a_edmund":
			M._horse_body(root, M.D_CHESTNUT, M.B_COAT_D, C.CREAM)
			_caparison(root, L.FOREST, L.OLD_GOLD, L.OLD_GOLD, N.A_PLATE_D, L.OLD_GOLD)
		"horse_l_a_hesser":
			M._horse_body(root, LIVER, C.DARK, M.DUN)
			_caparison(root, L.MUSTARD, C.DARK.lightened(0.07), C.DARK.lightened(0.07), N.A_PLATE_D, C.DARK.lightened(0.1))
		"horse_l_a_reynard":
			M._horse_body(root, M.DAPPLE, M.DAPPLE_D, M.DAPPLE_D)
			_caparison(root, L.FOX, N.A_IVORY.darkened(0.14), L.WHITE_FUR_D, N.A_PLATE, L.FOX.darkened(0.3))
		"horse_l_a_corwin":
			M._horse_body(root, C.DARK.lightened(0.03), C.DARK, C.DARK)
			_caparison(root, L.RAVEN, N.A_BLUE.darkened(0.35), N.A_BLUE.darkened(0.2), N.A_PLATE_D, N.STEEL_D)
		"horse_l_b_emperor":
			M._horse_body(root, GOLDEN, C.DARK, C.CREAM)
			_emperor(root)
		"horse_l_e_king":
			M._horse_body(root, M.E_BLACK, C.DARK, C.DARK)
			_steel_king(root)


## 整件馬衣＋胸甲＋頸甲＋面甲（輪廓同 MountRigs._a_royal_tack）：main 馬衣、pale 前後各一片直幅、hem 滾邊、plate 鐵片、pd 暗鐵
static func _caparison(root: Node3D, main: Color, pale: Color, hem: Color, plate: Color, pd: Color) -> void:
	var body := M.j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.14], [-0.90, 0.22, 0.32, -0.44], [-0.70, 0.345, 0.42, -0.56], [-0.40, 0.350, 0.41, -0.46], [-0.05, 0.345, 0.37, -0.20],
		[0.25, 0.345, 0.39, -0.28], [0.50, 0.325, 0.42, -0.54], [0.72, 0.265, 0.38, -0.54], [0.84, 0.13, 0.24, -0.42], [0.87, 0.03, 0.12, -0.14]]
	M.cloth(body, "Caparison", cl, main)
	for z in [[2, 3], [6, 7]]:
		M.cloth(body, "CapPale%d" % z[0], [cl[z[0]], cl[z[1]]].map(func(r): return [r[0], r[1] + 0.010, r[2] + 0.006, r[3]]), pale, 0.0, 0.80)
	M.cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.018, r[2], r[3] - 0.03]), hem, 0.0, 0.10)
	var pt := [[0.46, 0.355, 0.40, 0.02], [0.60, 0.325, 0.40, -0.02], [0.74, 0.270, 0.36, -0.04], [0.86, 0.150, 0.26, -0.02], [0.895, 0.04, 0.14, 0.02]]
	M.cloth(body, "MetalPeytral", pt, plate)
	M.cloth(body, "MetalPeytralHem", pt.map(func(r): return [r[0] * 1.01, r[1] + 0.014, r[2], r[3] - 0.03]), pd, 0.0, 0.22)
	M._team_saddle_cloth(body, hem, -0.04, 0.366)
	M._saddle(body, C.LEATHER, hem, C.LEATHER_D)
	var nl: float = M.KINDS["horse"]["neck_len"]
	var neck := M.j(root, "Neck")
	var prof := [[nl * 0.88, 0.125, 0.185, -0.02], [nl * 0.66, 0.138, 0.212, -0.03], [nl * 0.44, 0.158, 0.250, -0.03]]
	for i in prof.size() - 1:
		var b: Array = prof[i + 1].duplicate()
		b[1] += 0.014
		b[2] += 0.014
		C.loft(neck, "MetalCrinet%d" % i, [prof[i], b], plate if i % 2 == 0 else pd).set_meta("pattern", 4)
	C.loft(neck, "NeckCloth", [[nl * 0.46, 0.158, 0.250, -0.03], [nl * 0.20, 0.190, 0.303, -0.03], [-0.04, 0.238, 0.362, -0.02], [-0.16, 0.258, 0.372, 0.0]], main)
	C.loft(neck, "NeckHem", [[nl * 0.45, 0.174, 0.266, -0.03], [nl * 0.38, 0.180, 0.278, -0.03]], hem)
	_chanfron(root, plate, pd, hem)


static func _chanfron(root: Node3D, plate: Color, side: Color, gem: Color) -> Node3D:
	var head := M.j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.15, 0.04, 0.42), Vector3(0, 0.130, 0.19), plate, Vector3(12, 0, 0))
	for sx in [1.0, -1.0]:
		C.box(head, "MetalChanfronSide%d" % sx, Vector3(0.03, 0.16, 0.24), Vector3(0.098 * sx, -0.02, 0.26), side, Vector3(0, -8 * sx, 0))
	C.ball(head, "MetalChanfronBoss", Vector3(0.08, 0.05, 0.08), Vector3(0, 0.165, 0.12), gem)
	C.ball(head, "TeamHeadPlume", Vector3(0.10, 0.28, 0.15), Vector3(0, 0.28, -0.02), C.TEAM, Vector3(-30, 0, 0))
	M.tube(head, "Noseband", [[0.40, 0.080, 0.115, 0.0], [0.44, 0.078, 0.110, 0.0]], C.LEATHER_D)
	return head


## 國王的馬額前一圈小金冠
static func _crownlet(root: Node3D, c: Color) -> void:
	var head := M.j(root, "HeadJ")
	for k in 5:
		var a := deg_to_rad(-60.0 + 30.0 * k)
		C.cyl(head, "MetalChanfronTip%d" % k, 0.0, 0.028, 0.15, Vector3(sin(a) * 0.105, 0.215, 0.02 + cos(a) * 0.07), c, Vector3(20, 0, -16 * sin(a)))


## 皇帝：金色甲片與黑鐵片交錯的馬甲、明黃底、朱紅滾邊
static func _emperor(root: Node3D) -> void:
	var body := M.j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.06], [-0.90, 0.22, 0.32, -0.26], [-0.70, 0.335, 0.42, -0.38], [-0.40, 0.345, 0.41, -0.32], [-0.05, 0.345, 0.37, -0.20],
		[0.25, 0.34, 0.39, -0.22], [0.50, 0.315, 0.42, -0.38], [0.72, 0.255, 0.38, -0.38], [0.84, 0.12, 0.24, -0.28], [0.87, 0.03, 0.12, -0.08]]
	var rows := 6
	for i in rows:
		var out := 0.035 * (1.0 - float(i) / rows)
		var nm := "MetalBard%d" % i
		M.cloth(body, nm, cl.map(func(r): return [r[0] * (1.0 + out * 0.6), r[1] + out, r[2], r[3]]), L.OLD_GOLD if i % 2 == 0 else N.B_IRON, float(i) / rows, float(i + 1) / rows)
		body.get_node(nm).set_meta("pattern", 8)
	M.cloth(body, "BardCloth", cl.map(func(r): return [r[0] * 1.02, r[1] + 0.030, r[2], r[3] - 0.10]), L.IMPERIAL, 0.0, 0.20)
	M.cloth(body, "BardHem", cl.map(func(r): return [r[0] * 1.03, r[1] + 0.040, r[2], r[3] - 0.13]), N.B_RED, 0.0, 0.08)
	M._team_saddle_cloth(body, C.GOLD, -0.04, 0.392)
	M._saddle(body, N.B_RED_D, C.GOLD, N.B_RED_D)
	var nl: float = M.KINDS["horse"]["neck_len"]
	var neck := M.j(root, "Neck")
	var prof := [[nl * 0.86, 0.125, 0.185, -0.02], [nl * 0.62, 0.140, 0.215, -0.03], [nl * 0.40, 0.160, 0.255, -0.03], [nl * 0.18, 0.190, 0.305, -0.03], [-0.04, 0.235, 0.36, -0.02], [-0.16, 0.255, 0.37, 0.0]]
	for i in prof.size() - 1:
		var b: Array = prof[i + 1].duplicate()
		b[1] += 0.016
		b[2] += 0.016
		C.loft(neck, "MetalCrinet%d" % i, [prof[i], b], L.OLD_GOLD if i % 2 == 0 else N.B_IRON).set_meta("pattern", 2)
	C.loft(neck, "CrinetHem", [[nl * 0.90, 0.128, 0.188, -0.02], [nl * 0.80, 0.138, 0.202, -0.02]], N.B_RED)
	# 胸前一排紅纓
	for k in 5:
		var x := -0.20 + 0.10 * k
		C.ball(body, "Tassel%d" % k, Vector3(0.075, 0.17, 0.075), Vector3(x, -0.10, 0.90 - absf(x) * 0.5), N.B_RED)
	_chanfron(root, C.GOLD, L.OLD_GOLD, N.B_RED)


## 奧托卡：鋼鐵大騎士的層疊馬甲加寬銀邊、黑布及膝，額前一排城垛（E 國的馬不放陣營色鞍布）
static func _steel_king(root: Node3D) -> void:
	var body := M.j(root, "Body")
	var silver := N.E_SILVER.lightened(0.12)
	var cl := M._e_bard_rings(0.30)
	M.cloth(body, "Caparison", cl, N.E_CLOTH.darkened(0.3))
	M.cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.014, r[2], r[3] - 0.03]), silver, 0.0, 0.10)
	M._e_plates(root, N.E_IRON_L, N.E_IRON, N.E_IRON_D, 3, 0.02, silver)
	M._saddle(body, C.LEATHER_D, silver, N.E_IRON_L)
	M._e_crinet(root, N.E_IRON, N.E_IRON_L, 5, silver)
	var head := M._e_chanfron(root, N.E_IRON_L, N.E_IRON)
	C.box(head, "MetalChanfronRidge", Vector3(0.04, 0.05, 0.40), Vector3(0, 0.150, 0.19), silver, Vector3(12, 0, 0))
	for k in 3:
		C.box(head, "MetalChanfronMerlon%d" % k, Vector3(0.062, 0.12, 0.03), Vector3(-0.085 + 0.085 * k, 0.225, 0.06), silver, Vector3(-10, 0, 0))
	C.ball(head, "TeamHeadPlume", Vector3(0.11, 0.30, 0.16), Vector3(0, 0.29, -0.06), C.TEAM, Vector3(-32, 0, 0))


## 女王的雪鹿：白毛大鞍毯、冰藍胸飾與銀鏈，額前一枚銀冰晶（底子同雪鹿）
static func queen_deer(root: Node3D) -> void:
	var w: float = M.KINDS["snow_deer"]["w"]
	var body := M.j(root, "Body")
	for n in ["TeamSaddleCloth", "ClothHem"]:      # 雪鹿原本的鞍布，會從大鞍毯底下穿出來
		body.get_node(n).free()
	var cl := [[-0.72, 0.330 * w, 0.42, -0.30], [-0.40, 0.350 * w, 0.42, -0.36], [-0.05, 0.358 * w, 0.39, -0.24], [0.36, 0.350 * w, 0.42, -0.36], [0.56, 0.320 * w, 0.42, -0.30]]
	M.cloth(body, "QueenCloth", cl, N.C_ICE_D)
	M.cloth(body, "QueenFur", cl.map(func(r): return [r[0] * 1.03, r[1] + 0.030, r[2], r[3] - 0.05]), L.WHITE_FUR, 0.0, 0.17)
	body.get_node("QueenFur").set_meta("pattern", 5)
	var tc := [[-0.34, 0.366 * w, 0.43, -0.02], [-0.05, 0.370 * w, 0.40, -0.02], [0.28, 0.366 * w, 0.42, -0.02]]
	M.cloth(body, "TeamQueenCloth", tc, C.TEAM)
	M.cloth(body, "MetalQueenHem", tc.map(func(r): return [r[0] * 1.03, r[1] + 0.010, r[2], r[3] - 0.03]), N.C_SILVER, 0.0, 0.16)
	var neck := M.j(root, "Neck")
	C.loft(neck, "MetalCollar", [[0.30, 0.225, 0.335, 0.02], [0.22, 0.240, 0.350, 0.03]], N.C_SILVER)
	C.loft(neck, "QueenCollar", [[0.22, 0.238, 0.348, 0.03], [0.08, 0.262, 0.372, 0.05]], N.C_ICE_D)
	var head := M.j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.10, 0.035, 0.26), Vector3(0, 0.135, 0.12), N.C_SILVER, Vector3(12, 0, 0))
	C.ball(head, "MetalChanfronGem", Vector3(0.07, 0.06, 0.10), Vector3(0, 0.165, 0.10), N.C_ICE)
