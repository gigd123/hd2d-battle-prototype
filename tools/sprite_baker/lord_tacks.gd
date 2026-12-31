class_name LordTacks
## 國王與領主專屬坐騎的毛色與馬具（2026-12-24）。體型同一般戰馬，只換外觀；數值沿用原本那匹（TroopDefs.HORSES）。
## A 國領主照騎士的習慣，馬衣用自己的家色；其他國只有國王有專屬坐騎。積木沿用 MountRigs。

const M := preload("res://tools/sprite_baker/mount_rigs.gd")
const C := preload("res://tools/art_sample/sample_rigs.gd")
const N := preload("res://tools/sprite_baker/nation_rigs.gd")
const L := preload("res://tools/sprite_baker/lord_parts.gd")

const SNOW_DUN := Color(0.52, 0.48, 0.42)    # C 國王的馬：灰米色、深鬃
const GOLDEN := Color(0.40, 0.24, 0.10)      # 皇帝的馬：金棕色、黑鬃
const L2 := preload("res://tools/sprite_baker/lord_parts_2.gd")
const L3 := preload("res://tools/sprite_baker/lord_parts_3.gd")
const L4 := preload("res://tools/sprite_baker/lord_parts_4.gd")
const L5 := preload("res://tools/sprite_baker/lord_parts_5.gd")
const LIVER := Color(0.23, 0.14, 0.10)


static func has(kind: String) -> bool:
	return kind.begins_with("horse_l_")


static func dress(root: Node3D, kind: String) -> void:
	match kind:
		"horse_l_a_king":
			M._horse_body(root, M.B_COAT, M.B_COAT_D, M.B_COAT_D)
			_caparison(root, N.A_IVORY.darkened(0.18), N.A_BLUE, C.GOLD, N.A_PLATE, C.GOLD.darkened(0.12))
			_crownlet(root, C.GOLD)
		"horse_l_a_grant":
			M._horse_body(root, M.B_COAT_D, C.DARK, C.DARK)
			_caparison(root, L.CRIMSON, N.A_IVORY.darkened(0.12), N.A_IVORY.darkened(0.12), N.A_PLATE, N.A_PLATE_D)
		"horse_l_a_marshal":
			M._horse_body(root, LIVER, C.DARK, C.DARK)
			_caparison(root, L.MARSHAL_BLUE, L.MARSHAL_RED, L.OLD_GOLD.darkened(0.35), N.A_PLATE.darkened(0.14), N.A_PLATE_D.darkened(0.12))
		"horse_l_a_hesser":
			M._horse_body(root, LIVER, C.DARK, M.DUN)
			_caparison(root, L.MUSTARD, C.DARK.lightened(0.07), C.DARK.lightened(0.07), N.A_PLATE_D, C.DARK.lightened(0.1))
		"horse_l_a_reynard":
			M._horse_body(root, M.DAPPLE, M.DAPPLE_D, M.DAPPLE_D)
			_caparison(root, L.FOX, N.A_IVORY.darkened(0.14), L.WHITE_FUR_D, N.A_PLATE, L.FOX.darkened(0.3))
		"horse_l_a_edwin":
			M._horse_body(root, M.DAPPLE, M.DAPPLE_D, C.DARK)
			_caparison(root, L.RIVER, N.A_IVORY.darkened(0.14), N.A_IVORY.darkened(0.14), N.A_PLATE, N.STEEL_D)
		"horse_l_a_corwin":
			M._horse_body(root, C.DARK.lightened(0.03), C.DARK, C.DARK)
			_caparison(root, L.RAVEN, N.A_BLUE.darkened(0.35), N.A_BLUE.darkened(0.2), N.A_PLATE_D, N.STEEL_D)
		"horse_l_a_gerwin":
			M._horse_body(root, C.DARK.lightened(0.03), C.DARK, C.DARK)
			_caparison(root, L2.SLATE, N.STEEL_D, N.STEEL_D, N.A_PLATE, L2.SLATE)
		"horse_l_a_beaumont":
			M._horse_body(root, M.DUN, M.B_COAT_D, C.CREAM)
			_caparison(root, L2.WINE, L2.VINE, L.OLD_GOLD, N.A_PLATE, L.OLD_GOLD.darkened(0.2))
		"horse_l_a_deane":
			M._horse_body(root, M.B_COAT, M.B_COAT_D, C.DARK)
			_caparison(root, L2.ROAD, N.A_IVORY.darkened(0.16), C.LEATHER_D, N.A_PLATE, N.A_PLATE_D)
		"horse_l_a_hobart":
			M._horse_body(root, C.DARK.lightened(0.05), C.DARK, C.CREAM)
			_caparison(root, L3.COAL, N.A_IVORY.darkened(0.20), N.STEEL_D, N.A_PLATE, N.A_PLATE_D)
		"horse_l_a_durand":
			M._horse_body(root, M.B_COAT, M.B_COAT_D, M.B_COAT_D)
			_caparison(root, L3.BRICK, C.LEATHER_D, L.COPPER, N.A_PLATE_D, N.A_PLATE_D)
		"horse_l_a_edward":
			M._horse_body(root, M.DAPPLE, M.DAPPLE_D, C.CREAM)
			_caparison(root, N.A_IVORY.darkened(0.14), L3.SUNRISE, L3.SUNRISE, N.A_PLATE, N.A_PLATE_D)
		"horse_l_a_cheff":
			M._horse_body(root, LIVER, C.DARK, C.CREAM)
			_caparison(root, L5.TIDE, N.A_IVORY.darkened(0.16), N.A_IVORY.darkened(0.25), N.A_PLATE, N.A_PLATE_D)
		"horse_l_b_xiedong":
			M._horse_body(root, C.DARK.lightened(0.05), C.DARK, C.DARK)
			M._b_hongyi_tack(root)
			# 比背嵬的馬多一層：胸前整片鐵札甲與一排紅纓
			var body := M.j(root, "Body")
			for i in 3:
				var pt := [[0.50, 0.385, 0.44, 0.10 - 0.15 * i], [0.66, 0.345, 0.42, 0.08 - 0.15 * i], [0.82, 0.225, 0.32, 0.06 - 0.15 * i], [0.93, 0.05, 0.16, 0.06 - 0.15 * i]]
				M.cloth(body, "MetalPeytral%d" % i, pt.map(func(r): return [r[0] * (1.0 - 0.012 * i), r[1] - 0.012 * i, r[2], r[3]]), NationPartsB.HY_IRON_L if i % 2 == 0 else NationPartsB.HY_IRON)
			for k in 5:
				var x := -0.20 + 0.10 * k
				C.ball(body, "Tassel%d" % k, Vector3(0.075, 0.17, 0.075), Vector3(x, -0.10, 0.95 - absf(x) * 0.5), NationPartsB.HY_RED)
		"horse_l_f_moragh":
			# 蠻族盟主：鐵角重騎的馬具，胸前多四色穗（四個文化群）
			M._horse_body(root, C.DARK.lightened(0.03), C.DARK, Color(0.30, 0.29, 0.28))
			preload("res://tools/sprite_baker/tribe_tacks_f.gd")._f_iron_horn(root)
			for k in 8:
				var x := -0.245 + 0.07 * k
				C.ball(M.j(root, "Body"), "Tassel%d" % k, Vector3(0.060, 0.24, 0.055), Vector3(x, -0.20, 0.97 - absf(x) * 0.55), L4.PACT[k % 4])
		"horse_l_b_emperor":
			M._horse_body(root, GOLDEN, C.DARK, C.CREAM)
			_emperor(root)
		"horse_l_c_king":
			M._horse_body(root, SNOW_DUN, M.C_PONY_D, M.C_PONY_D)
			_snow_king(root)
		"horse_l_d_magnus":
			M._horse_body(root, C.DARK.lightened(0.05), C.DARK, C.CREAM)
			_folke(root)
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


## 皇帝：黑鐵甲片壓一排金片的馬甲、黑布底、暗紅與金的滾邊
static func _emperor(root: Node3D) -> void:
	var body := M.j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.06], [-0.90, 0.22, 0.32, -0.26], [-0.70, 0.335, 0.42, -0.38], [-0.40, 0.345, 0.41, -0.32], [-0.05, 0.345, 0.37, -0.20],
		[0.25, 0.34, 0.39, -0.22], [0.50, 0.315, 0.42, -0.38], [0.72, 0.255, 0.38, -0.38], [0.84, 0.12, 0.24, -0.28], [0.87, 0.03, 0.12, -0.08]]
	var rows := 6
	for i in rows:
		var out := 0.035 * (1.0 - float(i) / rows)
		var nm := "MetalBard%d" % i
		M.cloth(body, nm, cl.map(func(r): return [r[0] * (1.0 + out * 0.6), r[1] + out, r[2], r[3]]), (L.OLD_GOLD if i in [0, 5] else (N.B_IRON if i % 2 == 0 else N.B_IRON_L)), float(i) / rows, float(i + 1) / rows)
		body.get_node(nm).set_meta("pattern", 8)
	M.cloth(body, "BardCloth", cl.map(func(r): return [r[0] * 1.02, r[1] + 0.030, r[2], r[3] - 0.10]), L.IMPERIAL, 0.0, 0.20)
	M.cloth(body, "BardHem", cl.map(func(r): return [r[0] * 1.03, r[1] + 0.040, r[2], r[3] - 0.13]), L.OLD_GOLD, 0.0, 0.08)
	M._team_saddle_cloth(body, C.GOLD, -0.04, 0.392)
	M._saddle(body, N.B_RED_D, C.GOLD, N.B_RED_D)
	var nl: float = M.KINDS["horse"]["neck_len"]
	var neck := M.j(root, "Neck")
	var prof := [[nl * 0.86, 0.125, 0.185, -0.02], [nl * 0.62, 0.140, 0.215, -0.03], [nl * 0.40, 0.160, 0.255, -0.03], [nl * 0.18, 0.190, 0.305, -0.03], [-0.04, 0.235, 0.36, -0.02], [-0.16, 0.255, 0.37, 0.0]]
	for i in prof.size() - 1:
		var b: Array = prof[i + 1].duplicate()
		b[1] += 0.016
		b[2] += 0.016
		C.loft(neck, "MetalCrinet%d" % i, [prof[i], b], L.OLD_GOLD if i == 0 else (N.B_IRON if i % 2 == 0 else N.B_IRON_L)).set_meta("pattern", 2)
	C.loft(neck, "CrinetHem", [[nl * 0.90, 0.128, 0.188, -0.02], [nl * 0.80, 0.138, 0.202, -0.02]], N.B_RED)
	# 胸前一排紅纓
	for k in 5:
		var x := -0.20 + 0.10 * k
		C.ball(body, "Tassel%d" % k, Vector3(0.075, 0.17, 0.075), Vector3(x, -0.10, 0.90 - absf(x) * 0.5), N.B_RED)
	_chanfron(root, C.GOLD, L.OLD_GOLD, N.B_RED)


## 奧托卡：艾森哈特禁衛騎士的層疊馬甲加寬銀邊、黑布及膝，額前一排城垛（E 國的馬不放陣營色鞍布）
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


## 福爾克（馬格努斯的馬，體型在 MountRigs.KINDS）：重挽馬的樣子，厚鬃、四蹄一大叢白毛；整身鐵片馬甲、深藍厚呢
static func _folke(root: Node3D) -> void:
	var Y := LynxParts
	var body := M.j(root, "Body")
	var bone := N.D_BONE.darkened(0.30)
	var cl := [[-0.94, 0.06, 0.20, -0.06], [-0.90, 0.22, 0.32, -0.26], [-0.70, 0.340, 0.42, -0.36], [-0.40, 0.350, 0.41, -0.32], [-0.05, 0.345, 0.37, -0.20],
		[0.25, 0.345, 0.39, -0.24], [0.50, 0.325, 0.42, -0.38], [0.72, 0.265, 0.38, -0.38], [0.84, 0.13, 0.24, -0.28], [0.87, 0.03, 0.12, -0.08]]
	M.cloth(body, "Caparison", cl, Y.FJORD.lightened(0.03))
	for i in 4:
		var out := 0.034 - 0.007 * i
		var nm := "MetalBard%d" % i
		M.cloth(body, nm, cl.map(func(r): return [r[0] * (1.0 + out * 0.5), r[1] + out, r[2], r[3]]), N.D_IRON if i % 2 == 0 else N.D_IRON.darkened(0.28), 0.16 + 0.20 * i, 0.36 + 0.20 * i)
		body.get_node(nm).set_meta("pattern", 8)
	M.cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.018, r[2], r[3] - 0.03]), bone, 0.0, 0.10)
	M._team_saddle_cloth(body, bone, -0.04, 0.388)
	M._saddle(body, C.LEATHER, bone, C.LEATHER_D)
	var nl: float = M.KINDS["horse"]["neck_len"]
	var neck := M.j(root, "Neck")
	var prof := [[nl * 0.72, 0.140, 0.212, -0.03], [nl * 0.50, 0.160, 0.248, -0.03], [nl * 0.28, 0.186, 0.294, -0.03], [nl * 0.06, 0.225, 0.345, -0.02], [-0.16, 0.262, 0.376, 0.0]]
	for i in prof.size() - 1:
		var b: Array = prof[i + 1].duplicate()
		b[1] += 0.014
		b[2] += 0.014
		C.loft(neck, "MetalCrinet%d" % i, [prof[i], b], N.D_IRON if i % 2 == 0 else N.D_IRON.darkened(0.28)).set_meta("pattern", 4)
	for m in 8:                        # 又長又厚的鬃毛，往一邊垂
		var t := m / 7.0
		C.ball(neck, "ManeLong%d" % m, Vector3(0.10, 0.27, 0.15), Vector3(0.085 + 0.050 * (1.0 - t), lerpf(0.10, nl - 0.02, t) - 0.05, -0.02 - lerpf(0.24, 0.09, t)), C.DARK.lightened(0.05) if m % 2 == 0 else C.DARK, Vector3(0, 0, 24))
	for leg in ["FL", "FR", "HL", "HR"]:      # 蹄上的長毛
		var knee := M.j(root, "Knee" + leg)
		for k in 6:
			var a := TAU * k / 6.0
			C.ball(knee, "Feather%d" % k, Vector3(0.105, 0.21, 0.105), Vector3(sin(a) * 0.060, -M.L_LO + 0.135, cos(a) * 0.060), C.CREAM.darkened(0.20 if k % 2 == 0 else 0.32))
	var head := _chanfron(root, N.D_IRON, N.D_IRON.darkened(0.28), bone)
	C.ball(head, "Forelock", Vector3(0.09, 0.05, 0.20), Vector3(0, 0.165, 0.02), C.DARK.lightened(0.05), Vector3(14, 0, 0))


## C 國王的馬：粗壯的雪地馬，灰白毛氈鞍毯鑲厚毛、銀胸甲，鬃毛編辮
static func _snow_king(root: Node3D) -> void:
	var body := M.j(root, "Body")
	var cl := [[-0.62, 0.350, 0.42, -0.22], [-0.30, 0.356, 0.40, -0.26], [-0.05, 0.356, 0.385, -0.22], [0.25, 0.356, 0.395, -0.26], [0.50, 0.336, 0.41, -0.30], [0.72, 0.275, 0.37, -0.32], [0.86, 0.14, 0.24, -0.26], [0.89, 0.03, 0.12, -0.10]]
	M.cloth(body, "KingCloth", cl, Color(0.42, 0.43, 0.45))
	M.cloth(body, "KingBand", cl.map(func(r): return [r[0], r[1] + 0.008, r[2], r[3]]), N.C_ICE_D, 0.20, 0.32)
	M.cloth(body, "KingFur", cl.map(func(r): return [r[0] * 1.02, r[1] + 0.034, r[2], r[3] - 0.06]), L.WHITE_FUR, 0.0, 0.20)
	body.get_node("KingFur").set_meta("pattern", 5)
	var pt := [[0.46, 0.360, 0.40, 0.04], [0.60, 0.335, 0.40, 0.0], [0.74, 0.285, 0.36, -0.02], [0.86, 0.165, 0.26, 0.0], [0.905, 0.04, 0.14, 0.04]]
	M.cloth(body, "MetalPeytral", pt, N.C_SILVER.darkened(0.15))
	M.cloth(body, "MetalPeytralHem", pt.map(func(r): return [r[0] * 1.01, r[1] + 0.014, r[2], r[3] - 0.03]), N.C_SILVER, 0.0, 0.20)
	M._team_saddle_cloth(body, N.C_SILVER, 0.0, 0.372)
	M._saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	M._bridle(root)
	var nl: float = M.KINDS["horse"]["neck_len"]
	var neck := M.j(root, "Neck")
	C.loft(neck, "FurCollar", [[0.20, 0.196, 0.310, -0.03], [0.10, 0.238, 0.352, -0.02], [0.0, 0.232, 0.350, -0.02]], L.WHITE_FUR).set_meta("pattern", 5)
	for sx in [1.0, -1.0]:
		for k in 3:
			for m in 4:
				C.ball(neck, "Braid%d_%d_%d" % [sx, k, m], Vector3(0.06, 0.085, 0.06), Vector3((0.115 + 0.020 * m) * sx, nl * (0.80 - 0.20 * k) - 0.075 * m, -0.10 - 0.02 * k), C.DARK.lightened(0.06))
	var head := M.j(root, "HeadJ")
	C.ball(head, "TeamHeadPlume", Vector3(0.08, 0.22, 0.13), Vector3(0, 0.25, -0.02), C.TEAM, Vector3(-35, 0, 0))
