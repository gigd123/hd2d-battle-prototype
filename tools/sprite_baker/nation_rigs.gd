class_name NationRigs
extends RefCounted
## 五國士兵的模型（規範：Leo 2026-12-23）。骨架與動作沿用 ProceduralRigs，只換外觀；一個 build 名稱 = 一套外型 = art/hd/look_<名稱>/。
## 國家色直接上色、不會變；只有名字帶 Team 的零件乘陣營色：盔纓或盔後布條、盾面一條識別帶、腰後布帶。
## 名字帶 Metal 的零件吃高光。零件掛在哪個關節決定圖層：ShieldMount 底下 = 盾、WeaponMount 底下 = 武器、其他 = 身體。
## 顏色要比想要的暗一截：戰場的陽光會把受光面提亮約一半，朱紅會變橘、暗紫會變粉紅。
## 在遊戲裡一公尺只有 32 像素，花紋要粗：甲片一排至少 6 公分，徽章只用大塊形狀。

const LOOKS := ["a_militia_rider", "a_light_cav", "a_militia", "a_spearman", "a_swordsman", "a_heavy_inf", "a_militia_archer", "a_crossbow", "a_archer", "a_squire", "a_noble_cav", "a_knight", "a_heavy_knight", "b_levy_archer", "b_strongbow", "b_crossbow", "b_heavy_xbow", "b_levy_rider", "b_light_cav", "b_armored_cav", "b_levy", "b_spearman", "b_heavy_spear", "b_halberd", "b_dao_shield", "b_modao", "b_elite_spear", "b_elite_dao", "b_elite_modao", "b_elite_xbow", "b_heavy_dao", "b_elite_cav", "c_militia", "c_infantry", "c_heavy_inf", "c_elite_guard", "c_bear", "c_militia_archer", "c_archer", "c_strongbow", "c_royal_bow", "c_ranger", "c_light_cav", "c_cav", "c_knight", "c_noble_knight", "c_reindeer_scout", "c_snow_deer", "d_tribal", "d_sword_warrior", "d_heavy_sword", "d_elite_heavy", "d_berserker", "d_elite_berserker", "d_skirmisher", "d_javelin", "d_heavy_javelin", "d_archer", "d_elite_archer", "d_tribal_rider", "d_light_cav", "e_levy", "e_infantry", "e_heavy_inf", "e_royal_guard", "e_xbow", "e_elite_xbow", "e_heavy_xbow", "e_royal_xbow", "e_light_cav", "e_cav", "e_knight", "e_royal_knight", "e_grand_knight", "b_hongyi_guard", "b_hongyi_rider"]

## 沿用通用兵器的模型（弓、雙手劍、錘、斧等）：保留哪些名字開頭的零件，設定檔的圖層用同一個開頭
const CAV_KEEP := ["GSword_", "AxeHL_", "MaceHS_"]
const C_BOW_KEEP := ["Bow_", "AxeHS_"]
const D_SIDE_KEEP := ["AxeHS_", "AxeHL_", "AxeTS_", "GSword_"]      # D 國遠程兵的副武器每人不同
const D_JAV_KEEP := D_SIDE_KEEP + ["Jav_"]
const D_BOW_KEEP := D_SIDE_KEEP + ["Bow_"]
const KEEP := {"b_hongyi_rider": ["Bow_"], "e_xbow": ["Xbow_"], "d_berserker": ["AxeTS_", "MaceTL_", "GSword_"], "d_elite_berserker": ["MaceTL_", "GSword_"], "d_skirmisher": D_JAV_KEEP, "d_javelin": D_JAV_KEEP, "d_heavy_javelin": D_JAV_KEEP, "d_archer": D_BOW_KEEP, "d_elite_archer": D_BOW_KEEP, "c_militia_archer": ["Bow_"], "c_archer": C_BOW_KEEP, "c_strongbow": C_BOW_KEEP, "c_royal_bow": C_BOW_KEEP, "c_ranger": C_BOW_KEEP, "c_reindeer_scout": ["Bow_"], "c_snow_deer": ["Bow_"], "c_heavy_inf": ["AxeHL_"], "c_bear": ["AxeTS_", "MaceTS_", "AxeHL_"], "b_modao": ["Modao_"], "b_elite_modao": ["Modao_"], "b_elite_xbow": ["Xbow_"], "b_levy_archer": ["Bow_"], "b_strongbow": ["Bow_"], "b_crossbow": ["Xbow_"], "b_heavy_xbow": ["Xbow_"], "a_militia": ["Spear_"], "a_spearman": ["Spear_"], "a_militia_archer": ["Bow_"], "a_crossbow": ["Xbow_"], "a_archer": ["Bow_"], "a_squire": CAV_KEEP, "a_noble_cav": CAV_KEEP, "a_knight": CAV_KEEP, "a_heavy_knight": CAV_KEEP}
## 每一國的零件：外型名稱開頭 → 零件檔（檔案裡的 SETS 寫每個兵種穿哪幾件）
const PARTS := {"a_": "res://tools/sprite_baker/nation_parts_a.gd", "b_": "res://tools/sprite_baker/nation_parts_b.gd", "c_": "res://tools/sprite_baker/nation_parts_c.gd", "d_": "res://tools/sprite_baker/nation_parts_d.gd", "e_": "res://tools/sprite_baker/nation_parts_e.gd",
	# 蠻族四個文化群（2026-12-24）：兵種名單就是各檔的 SETS，沿用的通用兵器寫在各檔的 KEEP_PARTS
	"n_": "res://tools/sprite_baker/nation_parts_n.gd",
	"o_": "res://tools/sprite_baker/nation_parts_o.gd",
	"f_": "res://tools/sprite_baker/nation_parts_f.gd",
	"m_": "res://tools/sprite_baker/nation_parts_m.gd",
	# 有名字的人物（領主、英雄）
	"h_": "res://tools/sprite_baker/hero_parts.gd",
	# 五國國王與領主
	"l_": "res://tools/sprite_baker/lord_parts.gd",
	"v_": "res://tools/sprite_baker/lord_parts_2.gd",
	"w_": "res://tools/sprite_baker/lord_parts_3.gd",
	"z_": "res://tools/sprite_baker/lord_parts_5.gd",
	# 境外蠻族領主
	"x_": "res://tools/sprite_baker/lord_parts_4.gd",
	# 五國平民
	"p_": "res://tools/sprite_baker/civil_parts.gd",
	# D 國盾女
	"s_": "res://tools/sprite_baker/shieldmaiden_parts.gd",
	# D 國貓爪團：五位領主與山貓騎士
	"y_": "res://tools/sprite_baker/lynx_parts.gd",
	# A 國疾風騎士、鐵岩騎士與克里斯
	"k_": "res://tools/sprite_baker/ironrock_gale_parts.gd"}

const TEAM := Color(0.92, 0.92, 0.92)
const SKIN := Color(0.90, 0.68, 0.52)
const DARK := Color(0.09, 0.08, 0.10)
const LEATHER := Color(0.42, 0.26, 0.15)
const LEATHER_D := Color(0.25, 0.16, 0.11)
const WOOD := Color(0.52, 0.35, 0.20)
const STEEL := Color(0.60, 0.64, 0.71)
const STEEL_D := Color(0.42, 0.45, 0.52)
const MAIL := Color(0.38, 0.40, 0.46)
const BLADE := Color(0.74, 0.78, 0.84)
const GOLD := Color(0.88, 0.66, 0.24)
# A 瓦爾德馬克王國：皇家深藍、象牙白、金
const A_BLUE := Color(0.13, 0.24, 0.60)
const A_IVORY := Color(0.92, 0.88, 0.76)
const A_PLATE := Color(0.44, 0.47, 0.53)     # 重裝騎士的板甲與馬甲：比一般鐵色暗，陽光下才不會整身發白
const A_PLATE_D := Color(0.31, 0.335, 0.39)
# B 承胤帝國：朱紅、暗紅、黑、青銅金
const B_RED := Color(0.56, 0.09, 0.07)
const B_RED_D := Color(0.30, 0.06, 0.07)
const B_IRON := Color(0.25, 0.24, 0.27)
const B_IRON_L := Color(0.35, 0.33, 0.35)
const B_BRONZE := Color(0.66, 0.45, 0.17)
const B_BLACK := Color(0.16, 0.13, 0.15)
# C 伊斯卡爾王國：冰藍、灰白、深灰、冷銀
const C_ICE := Color(0.28, 0.48, 0.66)
const C_ICE_D := Color(0.17, 0.30, 0.44)
const C_FUR := Color(0.76, 0.78, 0.79)
const C_FUR_D := Color(0.55, 0.58, 0.63)
const C_SILVER := Color(0.47, 0.53, 0.61)
const C_GREY := Color(0.23, 0.25, 0.31)
# D 斯卡德海姆王國：鐵灰、暗紅、赭黃、骨白
const D_IRON := Color(0.40, 0.40, 0.42)
const D_RED := Color(0.44, 0.09, 0.09)
const D_OCHRE := Color(0.72, 0.52, 0.22)
const D_BONE := Color(0.84, 0.79, 0.66)
const D_PELT := Color(0.33, 0.24, 0.17)
const D_PELT_D := Color(0.21, 0.15, 0.11)
const D_BEARD := Color(0.56, 0.28, 0.11)
# E 艾森哈特王國：國家色深灰（Leo 2026-12-23），黑灰鐵甲、冷銀邊，不用紫色。
# 底色刻意偏冷：陽光偏黃，用中性灰在戰場上會變成褐色
const E_IRON := Color(0.115, 0.135, 0.175)
const E_IRON_L := Color(0.19, 0.22, 0.28)
const E_IRON_D := Color(0.065, 0.075, 0.10)
const E_CLOTH := Color(0.145, 0.17, 0.215)
const E_SILVER := Color(0.40, 0.44, 0.52)

## 體型（Leo 2026-12-23：原本太瘦長）：身體與四肢橫向、前後各放大幾倍，肩膀與髖部跟著外移；高度不變
const BROAD := Vector3(1.24, 1.0, 1.18)
const HEAD := Vector3(1.12, 1.04, 1.12)
## 女性體型（2026-12-24）：SETS 裡放一件 "body_female" 就會套用，任何國家現成的盔甲、衣服、頭盔零件都能直接穿，不用另做一份。
## 軀幹依高度縮放 [離髖關節多高, 橫向, 前後]，中間內插；四肢較細、肩較窄，整個人矮一點（武器與盾維持原尺寸）
const FEMALE_TORSO := [[-0.45, 1.13, 1.12], [-0.08, 1.13, 1.12], [0.17, 0.96, 0.97], [0.37, 1.02, 1.10], [0.48, 0.99, 1.02], [0.62, 1.0, 1.0]]
const FEMALE_LIMB := 0.98
const FEMALE_SHOULDER := 0.93
const FEMALE_HEAD := Vector3(1.05, 1.02, 1.05)
const FEMALE_HEIGHT := 0.94
const DESAT := 0.22               # 國家色往灰色拉一點，看起來像舊布與舊鐵

## 材質花紋（hd_capture.gdshader 的 pattern）：依零件名字決定，寫在前面的先比對
const PATTERNS := [
	["Team", 1], ["Eye", 0], ["Slit", 0], ["Breath", 0], ["Face", 7], ["Glove", 6],
	["MetalScale", 2], ["MetalTasset", 2], ["MetalSleeve", 2], ["MetalNape", 2], ["MetalSkirt", 2], ["MetalPlates", 2],
	["Mail", 3], ["Sleeve", 3], ["Fur", 5], ["CoatFur", 5], ["CapFur", 5], ["BootFur", 5], ["Cuff", 5], ["Lappet", 5], ["CapeHem", 5], ["Pelt", 5], ["Beard", 5], ["Hair", 5],
	["Tabard", 1], ["Skirt", 1], ["Robe", 1], ["Coat", 1], ["Cape", 1], ["Tunic", 1], ["Scarf", 1], ["Thigh", 1], ["Upper", 1],
	["Back", 6], ["Haft", 6], ["Belt", 6], ["Strap", 6], ["Pad", 6], ["Boot", 6], ["Shin", 6], ["Bracer", 6], ["Fore", 6], ["Wrap", 6],
	["Metal", 4],
]

static var _k := 0


static func has_look(look: String) -> bool:
	return LOOKS.has(look) or _tribe_const(look, "SETS").has(look)


## 蠻族零件檔裡的 SETS、KEEP_PARTS（五國的 KEEP 在上面）
static func _tribe_const(look: String, n: String) -> Dictionary:
	return load(PARTS[look.left(2)]).get_script_constant_map().get(n, {}) if PARTS.has(look.left(2)) else {}


static func build(look: String) -> Node3D:
	_k = 0
	var root := ProceduralRigs.build_knight()
	for m in root.find_children("*", "MeshInstance3D", true, false):
		if _kept(look, m.name):
			continue
		m.get_parent().remove_child(m)
		m.free()
	var parts: GDScript = load(PARTS[look.left(2)])
	for piece: String in parts.get_script_constant_map()["SETS"][look]:
		if piece.contains(":"):          # 借別的零件檔的一件，例如 "b_:quiver_hip"
			(load(PARTS[piece.get_slice(":", 0)]) as GDScript).call(piece.get_slice(":", 1), root)
		else:
			parts.call(piece, root)
	if root.has_meta("female"):
		_shape_female(root)
	else:
		_j(root, "Head").scale = HEAD
		_broaden(root)
	_dress(root)
	for part in [["ShieldMount", "Shield__"], ["WeaponMount", "Weapon__"], ["", "Body__"]]:
		var from: Node = root if part[0] == "" else _j(root, part[0])
		for m in from.find_children("*", "MeshInstance3D", true, false):
			if not String(m.name).contains("__") and not _kept(look, m.name):
				m.name = part[1] + String(m.name)
	return root


static func _kept(look: String, n: String) -> bool:
	return (KEEP.get(look, []) + _tribe_const(look, "KEEP_PARTS").get(look, [])).any(func(k: String) -> bool: return n.begins_with(k))


## 只放大零件，不縮放關節，手上的武器與盾才不會跟著變形
static func _broaden(root: Node3D) -> void:
	for jn in ["ShoulderL", "ShoulderR", "LegL", "LegR"]:
		var jt := _j(root, jn)
		jt.position *= BROAD
		jt.set_meta("rest_pos", jt.position)
	var head := _j(root, "Head")
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if head.is_ancestor_of(mi) or _j(root, "WeaponMount").is_ancestor_of(mi) or _j(root, "ShieldMount").is_ancestor_of(mi) \
				or _j(root, "BowMount").is_ancestor_of(mi):
			continue
		mi.transform = Transform3D(Basis.from_scale(BROAD), Vector3.ZERO) * mi.transform


## 零件：換成女性體型（在 build 最後才套用，放在 SETS 哪個位置都可以）
static func body_female(root: Node3D) -> void:
	root.set_meta("female", true)


static func _shape_female(root: Node3D) -> void:
	_j(root, "Head").scale = FEMALE_HEAD
	root.scale = Vector3.ONE * FEMALE_HEIGHT
	for s in ["L", "R"]:
		for q in [["Shoulder", FEMALE_SHOULDER], ["Leg", 1.0]]:
			var jt := _j(root, q[0] + s)
			jt.position.x *= q[1]
			jt.set_meta("rest_pos", jt.position)
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var mounts := ["WeaponMount", "ShieldMount", "BowMount"].map(func(n: String) -> Node3D: return _j(root, n))
	for m: Node3D in mounts:
		m.scale = Vector3.ONE / FEMALE_HEIGHT
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if _j(root, "Head").is_ancestor_of(mi) or mounts.any(func(m: Node3D) -> bool: return m.is_ancestor_of(mi)):
			continue
		var p := mi.get_parent()
		# 髖部以下另有關節的裙襬、披風：關節不轉時的位置也算進高度，跟上半段才接得起來
		if p == hips or p == spine or (p.get_parent() in [hips, spine] and String(p.name).contains("Low")):
			var up := 0.0
			var q := p as Node3D
			while q != hips:
				up += q.position.y
				q = q.get_parent()
			_reshape(mi, up)
		else:
			mi.transform = Transform3D(Basis.from_scale(Vector3(FEMALE_LIMB, 1.0, FEMALE_LIMB)), Vector3.ZERO) * mi.transform


## 逐點縮放一個軀幹零件；頂點仍留在零件自己的座標，花紋才不會變
static func _reshape(mi: MeshInstance3D, up: float) -> void:
	var back := mi.transform.affine_inverse()
	var arr := mi.mesh.surface_get_arrays(0)
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for i in vs.size():
		var v := mi.transform * vs[i]
		var h := v.y + up
		var a: Array = FEMALE_TORSO[0]
		var b: Array = a
		for r: Array in FEMALE_TORSO:
			b = r
			if r[0] >= h:
				break
			a = r
		var f := clampf(inverse_lerp(a[0], b[0], h), 0.0, 1.0) if b[0] > a[0] else 0.0
		vs[i] = back * Vector3(v.x * lerpf(a[1], b[1], f), v.y, v.z * lerpf(a[2], b[2], f))
	arr[Mesh.ARRAY_VERTEX] = vs
	var mat := mi.mesh.surface_get_material(0)
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.surface_set_material(0, mat)
	mi.mesh = am


static func _dress(root: Node3D) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var nm := String(mi.name)
		for p in PATTERNS:
			if nm.contains(p[0]):
				mi.set_meta("pattern", p[1])
				break
		if nm.contains("Team"):
			continue
		var c := (mi.mesh.surface_get_material(0) as BaseMaterial3D).albedo_color
		var g := c.get_luminance()
		mi.mesh.surface_set_material(0, ProceduralRigs._mat(c.lerp(Color(g, g, g), DESAT)))


# ---------------------------------------------------------------------------
# 零件（名字後面加流水號：同名的節點會被 Godot 改名，Team／Metal 標記就不見了）
# ---------------------------------------------------------------------------
static func _j(root: Node3D, n: String) -> Node3D:
	return root.find_child(n, true, false) as Node3D


static func _n(n: String) -> String:
	_k += 1
	return "%s_%d" % [n, _k]


static func _loft(p: Node3D, n: String, rings: Array, c: Color, arc := Vector2(-PI, PI), segs := 14) -> MeshInstance3D:
	return SampleRigs.loft(p, _n(n), rings, c, arc, segs)


static func _ball(p: Node3D, n: String, size: Vector3, pos: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	return SampleRigs.ball(p, _n(n), size, pos, c, rot)


static func _box(p: Node3D, n: String, size: Vector3, pos: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	return ProceduralRigs._box(p, _n(n), size, pos, c, rot)


static func _cyl(p: Node3D, n: String, r_top: float, r_bottom: float, h: float, pos: Vector3, c: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	return ProceduralRigs._cyl(p, _n(n), r_top, r_bottom, h, pos, c, rot, 14)


## 一排一排疊下來的甲片：從 top 到 bottom（各是 [y, 半寬, 半深]）分 count 排，每排下緣往外翹一點，兩色交錯
static func _lames(p: Node3D, n: String, top: Array, bottom: Array, count: int, c1: Color, c2: Color, arc := Vector2(-PI, PI)) -> void:
	for i in count:
		var a := []
		var b := []
		for k in 3:
			a.append(lerpf(top[k], bottom[k], float(i) / count))
			b.append(lerpf(top[k], bottom[k], float(i + 1) / count) + (0.014 if k > 0 else 0.0))
		_loft(p, n, [a, b], c1 if i % 2 == 0 else c2, arc)


## 平板：outline = 順時針或逆時針一圈 [寬, 高]，用在盾面與刀身。axis = "shield"（面朝 +X、寬 = Y、高 = Z、中間鼓起）
## 或 "blade"（面朝 Z、寬 = X、高 = Y、有厚度）
static func _slab(p: Node3D, n: String, outline: Array, c: Color, axis: String, at: float, thick: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mid := Vector2.ZERO
	for q: Array in outline:
		mid += Vector2(q[0], q[1]) / outline.size()
	var shield := axis == "shield"
	var v := func(q: Vector2, d: float) -> Vector3:
		return Vector3(at + d, q.x, q.y) if shield else Vector3(q.x, q.y, at + d)
	for i in outline.size():
		var a := Vector2(outline[i][0], outline[i][1])
		var o: Array = outline[(i + 1) % outline.size()]
		var b := Vector2(o[0], o[1])
		# 正面與背面各一片扇形；兩種繞法都給，材質不管正反面
		for tri in [[v.call(mid, thick), v.call(a, 0.0), v.call(b, 0.0)], [v.call(mid, 0.0 if shield else -thick), v.call(b, 0.0), v.call(a, 0.0)]]:
			var fl: Array = tri.duplicate()
			fl.reverse()
			for t in tri if (tri[1] - tri[0]).cross(tri[2] - tri[0]).dot(Vector3.RIGHT if shield else Vector3.BACK) * (1.0 if tri[0] == v.call(mid, thick) else -1.0) < 0.0 else fl:
				st.add_vertex(t)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = _n(n)
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, ProceduralRigs._mat(c))
	p.add_child(mi)


## B 國通用兵器（Leo 2026-12-23，只換外觀、數值照舊）：掛在通用士兵的右手，名字開頭 = 圖層（configs/hd_knight.json）。
## hengdao 橫刀、ji 戟已進遊戲；changdao 長刀、zhanma 斬馬刀只是原型，還沒有圖層與兵種
static func b_weapons(w: Node3D) -> void:
	# 橫刀：窄直單面刃、小護手、環首
	_cyl(w, "HengDao_Grip", 0.021, 0.022, 0.19, Vector3(0, -0.02, 0), B_RED_D)
	_box(w, "HengDao_MetalGuard", Vector3(0.11, 0.035, 0.06), Vector3(0, 0.085, 0), B_BRONZE)
	_ball(w, "HengDao_MetalRing", Vector3(0.09, 0.09, 0.04), Vector3(0, -0.145, 0), B_BRONZE)
	_slab(w, "HengDao_MetalBlade", [[-0.032, 0.10], [0.034, 0.10], [0.034, 0.82], [-0.032, 0.92]], BLADE, "blade", 0.0, 0.012)
	# 戟：直刺的槍尖，一側月牙刃、另一側短鉤，紅纓；桿長跟原本的長柄斧一樣
	_cyl(w, "Ji_Haft", 0.025, 0.027, 2.05, Vector3(0, 0.525, 0), B_RED_D)
	_cyl(w, "Ji_MetalButt", 0.034, 0.02, 0.12, Vector3(0, -0.54, 0), B_BRONZE)
	_cyl(w, "Ji_MetalCollar", 0.04, 0.04, 0.10, Vector3(0, 1.36, 0), B_BRONZE)
	for k in 3:
		_ball(w, "Ji_Tassel", Vector3(0.15 - 0.02 * k, 0.12, 0.15 - 0.02 * k), Vector3(0, 1.28 - 0.07 * k, 0), B_RED)
	_slab(w, "Ji_MetalTip", [[-0.03, 1.42], [0.03, 1.42], [0.058, 1.62], [0.0, 1.95], [-0.058, 1.62]], BLADE, "blade", 0.0, 0.02)
	_box(w, "Ji_MetalArm", Vector3(0.20, 0.05, 0.035), Vector3(0.10, 1.50, 0), B_BRONZE)
	for q in [[0.225, 1.655, -26.0], [0.255, 1.50, 0.0], [0.225, 1.345, 26.0]]:
		_box(w, "Ji_MetalMoon", Vector3(0.075, 0.20, 0.025), Vector3(q[0], q[1], 0), BLADE, Vector3(0, 0, -q[2]))
	_slab(w, "Ji_MetalHook", [[-0.02, 1.53], [-0.02, 1.47], [-0.17, 1.38], [-0.15, 1.46]], BLADE, "blade", 0.0, 0.016)
	# 長刀（原型）：雙手長直刀，刀身比橫刀長一截、柄長
	_cyl(w, "ChangDao_Grip", 0.022, 0.024, 0.42, Vector3(0, -0.10, 0), B_BLACK)
	_cyl(w, "ChangDao_MetalGuard", 0.065, 0.065, 0.03, Vector3(0, 0.12, 0), B_BRONZE)
	_ball(w, "ChangDao_MetalRing", Vector3(0.09, 0.09, 0.04), Vector3(0, -0.34, 0), B_BRONZE)
	_slab(w, "ChangDao_MetalBlade", [[-0.032, 0.13], [0.036, 0.13], [0.040, 1.18], [-0.032, 1.32]], BLADE, "blade", 0.0, 0.013)
	# 斬馬刀（原型）：寬厚長刃，越往前越寬，刀尖斜切；大環首
	_cyl(w, "ZhanMa_Grip", 0.026, 0.028, 0.44, Vector3(0, -0.11, 0), B_RED_D)
	_box(w, "ZhanMa_MetalGuard", Vector3(0.17, 0.05, 0.08), Vector3(0.01, 0.13, 0), B_BRONZE)
	_ball(w, "ZhanMa_MetalRing", Vector3(0.13, 0.13, 0.05), Vector3(0, -0.38, 0), B_BRONZE)
	_slab(w, "ZhanMa_MetalBlade", [[-0.045, 0.15], [0.055, 0.15], [0.085, 0.60], [0.105, 0.98], [0.02, 1.20], [-0.045, 1.24]], BLADE, "blade", 0.0, 0.017)


static func _oval(hw: float, hh: float, z := 0.0, segs := 20) -> Array:
	var out := []
	for i in segs:
		var a := TAU * i / segs
		out.append([cos(a) * hw, z + sin(a) * hh])
	return out


static func _scaled(outline: Array, s: float) -> Array:
	var mid := Vector2.ZERO
	for q: Array in outline:
		mid += Vector2(q[0], q[1]) / outline.size()
	return outline.map(func(q): return [mid.x + (q[0] - mid.x) * s, mid.y + (q[1] - mid.y) * s])


static func _eyes(head: Node3D) -> void:
	for s in [1.0, -1.0]:
		_box(head, "Eye", Vector3(0.035, 0.045, 0.03), Vector3(0.055 * s, 0.13, 0.125), DARK)


## 四肢。o：arm、fore、glove、thigh、shin、boot = 顏色；w = 粗細倍率；fore_n、shin_n = 名字（帶 Metal 就吃高光）
static func _limbs(root: Node3D, o: Dictionary) -> void:
	var w: float = o.get("w", 1.0)
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		var el := _j(root, "Elbow" + s)
		_loft(sh, o.get("arm_n", "Upper"), [[0.04, 0.06 * w, 0.06 * w], [-0.02, 0.085 * w, 0.085 * w], [-0.30, 0.064 * w, 0.064 * w]], o["arm"])
		_loft(el, "Fore", [[0.03, 0.062 * w, 0.062 * w], [-0.24, 0.05 * w, 0.05 * w]], o["arm"])
		_loft(el, o.get("fore_n", "Bracer"), [[-0.02, 0.078 * w, 0.078 * w], [-0.22, 0.062 * w, 0.062 * w]], o["fore"])
		_ball(_j(root, "Hand" + s), "Glove", Vector3(0.12, 0.13, 0.12) * w, Vector3(0, -0.03, 0.01), o["glove"])
		var knee := _j(root, "Knee" + s)
		_loft(_j(root, "Leg" + s), "Thigh", [[0.0, 0.10 * w, 0.10 * w], [-0.42, 0.078 * w, 0.078 * w]], o["thigh"])
		_loft(knee, o.get("shin_n", "Shin"), [[0.04, 0.085 * w, 0.092 * w], [-0.15, 0.09 * w, 0.098 * w], [-0.36, 0.064 * w, 0.07 * w]], o["shin"])
		_ball(_j(root, "Foot" + s), "Boot", Vector3(0.15 * w, 0.13, 0.30), Vector3(0, -0.03, 0.05), o["boot"])


## 腰後的陣營色布帶：背對鏡頭、看不到盾的時候也認得出敵我
static func _sash(root: Node3D, r: float) -> void:
	var hips := _j(root, "Hips")
	_box(hips, "TeamSash", Vector3(0.13, 0.30, 0.03), Vector3(0.05, -0.10, -r - 0.035), TEAM, Vector3(8, 0, 5))


## 掛在右腰的箭袋（各國共用）
static func _quiver(root: Node3D, c: Color, h: float, fletch: Color) -> void:
	var q := ProceduralRigs._joint(_j(root, "Hips"), "QuiverA", Vector3(-0.27, -0.10, -0.06))
	q.rotation_degrees = Vector3(-22, 0, -12)
	_cyl(q, "Pad", 0.085, 0.06, h, Vector3.ZERO, c)
	_cyl(q, "PadRim", 0.092, 0.092, 0.05, Vector3(0, h * 0.45, 0), LEATHER_D)
	for k in 5:
		_box(q, "Fletch", Vector3(0.032, 0.15, 0.032), Vector3(0.045 * cos(k * 1.3), h * 0.5 + 0.08, 0.045 * sin(k * 1.3)), fletch)
