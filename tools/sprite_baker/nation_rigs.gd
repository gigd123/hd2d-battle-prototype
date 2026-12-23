class_name NationRigs
extends RefCounted
## 五國士兵的模型（規範：Leo 2026-12-23）。骨架與動作沿用 ProceduralRigs，只換外觀；一個 build 名稱 = 一套外型 = art/hd/look_<名稱>/。
## 國家色直接上色、不會變；只有名字帶 Team 的零件乘陣營色：盔纓或盔後布條、盾面一條識別帶、腰後布帶。
## 名字帶 Metal 的零件吃高光。零件掛在哪個關節決定圖層：ShieldMount 底下 = 盾、WeaponMount 底下 = 武器、其他 = 身體。
## 顏色要比想要的暗一截：戰場的陽光會把受光面提亮約一半，朱紅會變橘、暗紫會變粉紅。
## 在遊戲裡一公尺只有 32 像素，花紋要粗：甲片一排至少 6 公分，徽章只用大塊形狀。

const LOOKS := ["a_heavy_inf", "a_archer", "a_heavy_knight", "b_heavy_dao", "b_elite_cav", "c_elite_guard", "d_heavy_sword", "e_royal_guard"]

## 沿用通用兵器的模型（弓、雙手劍、錘、斧等）：保留哪些名字開頭的零件，設定檔的圖層用同一個開頭
const KEEP := {"a_archer": ["Bow_"], "a_heavy_knight": ["GSword_", "AxeHL_", "MaceHS_"]}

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
# A 騎士王國：皇家深藍、象牙白、金
const A_BLUE := Color(0.13, 0.24, 0.60)
const A_IVORY := Color(0.92, 0.88, 0.76)
const A_PLATE := Color(0.44, 0.47, 0.53)     # 重裝騎士的板甲與馬甲：比一般鐵色暗，陽光下才不會整身發白
const A_PLATE_D := Color(0.31, 0.335, 0.39)
# B 東方帝國：朱紅、暗紅、黑、青銅金
const B_RED := Color(0.56, 0.09, 0.07)
const B_RED_D := Color(0.30, 0.06, 0.07)
const B_IRON := Color(0.25, 0.24, 0.27)
const B_IRON_L := Color(0.35, 0.33, 0.35)
const B_BRONZE := Color(0.66, 0.45, 0.17)
const B_BLACK := Color(0.16, 0.13, 0.15)
# C 雪國：冰藍、灰白、深灰、冷銀
const C_ICE := Color(0.28, 0.48, 0.66)
const C_ICE_D := Color(0.17, 0.30, 0.44)
const C_FUR := Color(0.76, 0.78, 0.79)
const C_FUR_D := Color(0.55, 0.58, 0.63)
const C_SILVER := Color(0.47, 0.53, 0.61)
const C_GREY := Color(0.23, 0.25, 0.31)
# D 重步兵王國：鐵灰、暗紅、赭黃、骨白
const D_IRON := Color(0.40, 0.40, 0.42)
const D_RED := Color(0.44, 0.09, 0.09)
const D_OCHRE := Color(0.72, 0.52, 0.22)
const D_BONE := Color(0.84, 0.79, 0.66)
const D_PELT := Color(0.33, 0.24, 0.17)
const D_PELT_D := Color(0.21, 0.15, 0.11)
const D_BEARD := Color(0.56, 0.28, 0.11)
# E 鋼鐵王國：國家色深灰（Leo 2026-12-23），黑灰鐵甲、冷銀邊，不用紫色。
# 底色刻意偏冷：陽光偏黃，用中性灰在戰場上會變成褐色
const E_IRON := Color(0.115, 0.135, 0.175)
const E_IRON_L := Color(0.19, 0.22, 0.28)
const E_IRON_D := Color(0.065, 0.075, 0.10)
const E_CLOTH := Color(0.145, 0.17, 0.215)
const E_SILVER := Color(0.40, 0.44, 0.52)

## 體型（Leo 2026-12-23：原本太瘦長）：身體與四肢橫向、前後各放大幾倍，肩膀與髖部跟著外移；高度不變
const BROAD := Vector3(1.24, 1.0, 1.18)
const HEAD := Vector3(1.12, 1.04, 1.12)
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


static func build(look: String) -> Node3D:
	_k = 0
	var root := ProceduralRigs.build_knight()
	for m in root.find_children("*", "MeshInstance3D", true, false):
		if _kept(look, m.name):
			continue
		m.get_parent().remove_child(m)
		m.free()
	match look:
		"a_heavy_inf":
			_a_heavy_inf(root)
		"a_archer":
			_a_archer(root)
		"a_heavy_knight":
			_a_heavy_knight(root)
		"b_heavy_dao":
			_b_heavy_dao(root)
		"b_elite_cav":
			_b_elite_cav(root)
		"c_elite_guard":
			_c_elite_guard(root)
		"d_heavy_sword":
			_d_heavy_sword(root)
		"e_royal_guard":
			_e_royal_guard(root)
		_:
			push_error("沒有這套外型：" + look)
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
	return KEEP.get(look, []).any(func(k: String) -> bool: return n.begins_with(k))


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


# ---------------------------------------------------------------------------
# A 重裝步兵：修長、板甲＋深藍長罩袍、尖嘴騎士盔、風箏盾
# ---------------------------------------------------------------------------
static func _a_heavy_inf(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var head := _j(root, "Head")
	_limbs(root, {"arm": STEEL_D, "arm_n": "MetalUpper", "fore": STEEL, "fore_n": "MetalBracer", "glove": STEEL_D, "thigh": STEEL_D, "shin": STEEL, "shin_n": "MetalGreave", "boot": STEEL_D, "w": 0.96})
	_loft(spine, "Tabard", [[0.48, 0.13, 0.11], [0.40, 0.20, 0.155], [0.25, 0.205, 0.175], [0.06, 0.165, 0.145], [-0.03, 0.172, 0.15]], A_BLUE)
	# 罩袍長到小腿，前面開衩露出象牙白內裡，下緣金邊
	_loft(hips, "SkirtIn", [[0.05, 0.16, 0.14], [-0.44, 0.25, 0.22]], A_IVORY)
	_loft(hips, "Skirt", [[0.08, 0.178, 0.155], [-0.15, 0.225, 0.195], [-0.46, 0.30, 0.265]], A_BLUE, Vector2(0.38, TAU - 0.38), 18)
	_loft(hips, "SkirtHem", [[-0.44, 0.302, 0.267], [-0.51, 0.315, 0.278]], GOLD, Vector2(0.38, TAU - 0.38), 18)
	_loft(hips, "Belt", [[0.10, 0.182, 0.16], [0.03, 0.186, 0.164]], LEATHER)
	_box(hips, "MetalBuckle", Vector3(0.07, 0.07, 0.03), Vector3(0, 0.065, 0.165), GOLD)
	# 胸前國徽：金色菱形星
	_box(spine, "Star", Vector3(0.13, 0.13, 0.02), Vector3(0, 0.27, 0.172), GOLD, Vector3(-4, 0, 45))
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalPauldron", Vector3(0.22, 0.19, 0.24), Vector3(0, 0.02, 0), STEEL)
		_loft(sh, "MetalTrim", [[-0.03, 0.112, 0.118], [-0.075, 0.112, 0.118]], GOLD)
		_ball(_j(root, "Elbow" + s), "MetalElbow", Vector3(0.17, 0.13, 0.17), Vector3(0, 0.02, 0), STEEL)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.18, 0.15, 0.18), Vector3(0, 0.01, 0.03), STEEL)
	# 頭盔：後仰的尖頂、前面突出的尖嘴面罩
	_loft(head, "MetalSkull", [[0.44, 0.01, 0.01, -0.07], [0.36, 0.075, 0.085, -0.035], [0.24, 0.142, 0.15], [0.05, 0.145, 0.15], [-0.05, 0.12, 0.125]], STEEL)
	_loft(head, "MetalGorget", [[0.02, 0.135, 0.14], [-0.08, 0.17, 0.15]], STEEL_D)
	_cyl(head, "MetalSnout", 0.012, 0.115, 0.17, Vector3(0, 0.10, 0.185), STEEL, Vector3(98, 0, 0))
	_box(head, "Slit", Vector3(0.17, 0.035, 0.05), Vector3(0, 0.205, 0.135), DARK)
	_loft(head, "MetalBand", [[0.275, 0.137, 0.146], [0.235, 0.148, 0.156]], GOLD)
	for k in 6:
		var t := k / 5.0
		_ball(head, "TeamPlume", Vector3(0.10, 0.17 - 0.04 * t, 0.15), Vector3(0, 0.46 + 0.07 * sin(t * 2.6) - 0.34 * t * t, -0.07 - 0.24 * t), TEAM)
	_sash(root, 0.17)
	# 風箏盾：深藍底、象牙白十字、上緣陣營色
	var mt := _j(root, "ShieldMount")
	var kite := [[-0.27, 0.32], [0.0, 0.37], [0.27, 0.32], [0.285, 0.10], [0.21, -0.20], [0.0, -0.56], [-0.21, -0.20], [-0.285, 0.10]]
	_slab(mt, "Back", _scaled(kite, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", kite, GOLD, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(kite, 0.86), A_BLUE, "shield", 0.045, 0.03)
	_box(mt, "Pale", Vector3(0.02, 0.10, 0.70), Vector3(0.075, 0, -0.08), A_IVORY)
	_box(mt, "Fess", Vector3(0.02, 0.42, 0.10), Vector3(0.072, 0, 0.02), A_IVORY)
	_box(mt, "Star", Vector3(0.02, 0.15, 0.15), Vector3(0.09, 0, 0.02), GOLD, Vector3(45, 0, 0))
	_box(mt, "TeamChief", Vector3(0.025, 0.46, 0.12), Vector3(0.078, 0, 0.25), TEAM)
	_a_sword(root)


## 單手騎士劍
static func _a_sword(root: Node3D) -> void:
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.16, Vector3(0, -0.02, 0), LEATHER)
	_box(w, "MetalGuard", Vector3(0.24, 0.035, 0.045), Vector3(0, 0.07, 0), GOLD)
	_ball(w, "MetalPommel", Vector3(0.07, 0.07, 0.05), Vector3(0, -0.12, 0), GOLD)
	_slab(w, "MetalBlade", [[-0.038, 0.08], [0.038, 0.08], [0.028, 0.80], [0.0, 0.92], [-0.028, 0.80]], BLADE, "blade", 0.0, 0.012)


# ---------------------------------------------------------------------------
# A 弓箭手：寬沿鐵帽、象牙白肩巾、深藍棉甲長衣、腰側箭袋（參考圖：五國遠程兵概念圖左一）
# ---------------------------------------------------------------------------
static func _a_archer(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var head := _j(root, "Head")
	_limbs(root, {"arm": A_BLUE, "fore": LEATHER, "glove": LEATHER_D, "thigh": Color(0.30, 0.26, 0.21), "shin": LEATHER, "boot": LEATHER_D, "w": 0.98})
	_loft(spine, "Tunic", [[0.48, 0.13, 0.11], [0.40, 0.20, 0.15], [0.25, 0.205, 0.172], [0.06, 0.178, 0.15], [-0.03, 0.182, 0.155]], A_BLUE)
	# 棉甲的直向車縫線與前襟
	for x in [-0.115, 0.115]:
		_box(spine, "Seam", Vector3(0.018, 0.34, 0.02), Vector3(x, 0.20, 0.143), A_BLUE.darkened(0.45), Vector3(-3, 0, 0))
	_box(spine, "Seam", Vector3(0.03, 0.38, 0.02), Vector3(0, 0.20, 0.168), A_BLUE.darkened(0.5), Vector3(-3, 0, 0))
	_loft(hips, "SkirtIn", [[0.05, 0.16, 0.14], [-0.30, 0.225, 0.20]], A_IVORY.darkened(0.15))
	_loft(hips, "Skirt", [[0.08, 0.185, 0.158], [-0.15, 0.23, 0.20], [-0.33, 0.275, 0.24]], A_BLUE, Vector2(0.24, TAU - 0.24), 18)
	_loft(hips, "SkirtHem", [[-0.32, 0.275, 0.24], [-0.365, 0.285, 0.25]], A_BLUE.darkened(0.45), Vector2(0.24, TAU - 0.24), 18)
	_loft(hips, "Belt", [[0.11, 0.192, 0.166], [0.04, 0.197, 0.17]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.07, 0.07, 0.03), Vector3(0, 0.075, 0.172), GOLD)
	for s in ["L", "R"]:
		# 棉甲底下露出的鎖甲短袖
		_loft(_j(root, "Shoulder" + s), "MailSleeve", [[0.06, 0.07, 0.07], [0.0, 0.11, 0.115], [-0.15, 0.10, 0.105]], MAIL)
		_loft(_j(root, "Knee" + s), "BootTop", [[0.0, 0.098, 0.105], [-0.07, 0.108, 0.115]], LEATHER_D)
	# 象牙白肩巾
	_loft(spine, "Scarf", [[0.58, 0.12, 0.115], [0.51, 0.185, 0.155], [0.45, 0.225, 0.18], [0.425, 0.22, 0.175]], A_IVORY.darkened(0.22))
	# 頭：鎖甲頭巾、寬沿鐵帽，帽身一圈陣營色布條
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_loft(head, "Mail", [[0.22, 0.135, 0.14], [0.06, 0.15, 0.15, -0.01], [-0.06, 0.16, 0.15]], MAIL, Vector2(0.75, TAU - 0.75))
	_loft(head, "MetalHat", [[0.40, 0.01, 0.01], [0.375, 0.08, 0.085], [0.29, 0.138, 0.145], [0.215, 0.15, 0.155]], STEEL)
	_loft(head, "MetalBrim", [[0.225, 0.15, 0.155], [0.175, 0.245, 0.25]], STEEL_D)
	_loft(head, "TeamBand", [[0.275, 0.150, 0.156], [0.215, 0.158, 0.163]], TEAM)
	for k in 2:
		_box(head, "TeamTail", Vector3(0.09, 0.13, 0.03), Vector3(0.02 * k, 0.17 - 0.11 * k, -0.20 - 0.02 * k), TEAM, Vector3(12, 0, 6))
	# 斜背皮帶與右腰箭袋（不擋背後的識別布帶）
	_box(spine, "Strap", Vector3(0.05, 0.52, 0.37), Vector3(0, 0.18, 0), LEATHER, Vector3(0, 0, 34))
	var q := ProceduralRigs._joint(hips, "QuiverA", Vector3(-0.27, -0.10, -0.06))
	q.rotation_degrees = Vector3(-22, 0, -12)
	_cyl(q, "Pad", 0.085, 0.06, 0.44, Vector3.ZERO, LEATHER)
	_cyl(q, "PadRim", 0.092, 0.092, 0.05, Vector3(0, 0.20, 0), LEATHER_D)
	for k in 5:
		_box(q, "Fletch", Vector3(0.032, 0.15, 0.032), Vector3(0.045 * cos(k * 1.3), 0.30, 0.045 * sin(k * 1.3)), A_IVORY if k % 2 == 0 else A_BLUE)
	_sash(root, 0.20)
	_a_sword(root)


# ---------------------------------------------------------------------------
# A 重裝騎士：磨亮的全身板甲、尖嘴全罩盔、藍白短披風、藍白盾（參考圖：ACDE 高階兵概念圖第 3 張左上）。坐騎見 MountRigs 的 horse_a_royal。
# 騎馬與落馬同一套，所以裙甲與披風都短，不會插進馬背
# ---------------------------------------------------------------------------
static func _a_heavy_knight(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var head := _j(root, "Head")
	_limbs(root, {"arm": A_PLATE_D, "arm_n": "MetalUpper", "fore": A_PLATE, "fore_n": "MetalBracer", "glove": A_PLATE_D, "thigh": A_PLATE_D, "shin": A_PLATE, "shin_n": "MetalGreave", "boot": A_PLATE_D, "w": 1.06})
	# 胸甲：中間起稜、收腰，下接三排裙甲
	_loft(spine, "MetalCuirass", [[0.50, 0.13, 0.12], [0.43, 0.215, 0.155], [0.27, 0.225, 0.20], [0.10, 0.18, 0.155], [-0.02, 0.195, 0.165]], A_PLATE)
	_box(spine, "MetalKeel", Vector3(0.035, 0.32, 0.04), Vector3(0, 0.25, 0.192), BLADE, Vector3(-6, 0, 0))
	_loft(spine, "MetalGilt", [[0.45, 0.212, 0.157], [0.41, 0.224, 0.170]], GOLD)
	_lames(hips, "MetalFauld", [0.10, 0.195, 0.168], [-0.17, 0.262, 0.23], 3, A_PLATE, A_PLATE_D)
	_loft(hips, "Skirt", [[0.0, 0.18, 0.155], [-0.27, 0.275, 0.243]], A_BLUE)
	_loft(hips, "SkirtHem", [[-0.25, 0.275, 0.243], [-0.30, 0.283, 0.25]], GOLD)
	_loft(hips, "Belt", [[0.12, 0.202, 0.172], [0.05, 0.207, 0.177]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.08, 0.08, 0.03), Vector3(0, 0.085, 0.182), GOLD)
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalPauldron", Vector3(0.29, 0.23, 0.31), Vector3(0.02 * side, 0.04, 0), A_PLATE)
		_loft(sh, "MetalTrim", [[0.0, 0.140, 0.148], [-0.045, 0.142, 0.150]], GOLD)
		_loft(sh, "MetalLame", [[-0.04, 0.122, 0.127], [-0.15, 0.108, 0.113]], A_PLATE_D)
		_ball(_j(root, "Elbow" + s), "MetalElbow", Vector3(0.19, 0.15, 0.19), Vector3(0, 0.02, 0), A_PLATE)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.21, 0.17, 0.21), Vector3(0, 0.01, 0.03), A_PLATE)
		_loft(_j(root, "Leg" + s), "MetalCuisse", [[-0.12, 0.115, 0.12], [-0.40, 0.096, 0.10]], A_PLATE)
	# 短披風：深藍、中間一道象牙白、下緣金邊；識別帶在披風外面
	var back := Vector2(1.9, TAU - 1.9)
	_loft(spine, "Cape", [[0.47, 0.22, 0.15], [0.24, 0.27, 0.24, -0.02], [-0.10, 0.32, 0.30, -0.06]], A_BLUE, back, 16)
	_loft(spine, "CapePale", [[0.45, 0.226, 0.158], [0.24, 0.276, 0.246, -0.02], [-0.09, 0.325, 0.305, -0.06]], A_IVORY, Vector2(PI - 0.62, PI + 0.62), 8)
	_loft(spine, "CapeEdge", [[-0.08, 0.325, 0.305, -0.06], [-0.14, 0.333, 0.313, -0.065]], GOLD, back, 16)
	_box(spine, "TeamSash", Vector3(0.14, 0.32, 0.03), Vector3(0, 0.12, -0.30), TEAM, Vector3(9, 0, 0))
	# 頭盔：尖頂、突出的尖嘴面罩、窺孔，高大的盔纓往後垂
	_loft(head, "MetalSkull", [[0.45, 0.01, 0.01, -0.05], [0.37, 0.085, 0.095, -0.025], [0.25, 0.148, 0.156], [0.05, 0.152, 0.158], [-0.05, 0.128, 0.133]], A_PLATE)
	_loft(head, "MetalGorget", [[0.03, 0.142, 0.147], [-0.05, 0.175, 0.16], [-0.10, 0.20, 0.17]], A_PLATE_D)
	_cyl(head, "MetalSnout", 0.02, 0.122, 0.15, Vector3(0, 0.09, 0.185), A_PLATE, Vector3(100, 0, 0))
	_box(head, "Slit", Vector3(0.19, 0.035, 0.05), Vector3(0, 0.205, 0.140), DARK)
	for y in [0.10, 0.05]:
		_box(head, "Breath", Vector3(0.10, 0.018, 0.03), Vector3(0, y, 0.225), DARK)
	_loft(head, "MetalBand", [[0.285, 0.140, 0.150], [0.240, 0.153, 0.162]], GOLD)
	for k in 7:
		var t := k / 6.0
		_ball(head, "TeamPlume", Vector3(0.13, 0.20 - 0.05 * t, 0.18), Vector3(0, 0.50 + 0.10 * sin(t * 2.6) - 0.42 * t * t, -0.05 - 0.30 * t), TEAM)
	# 騎士盾：藍白四分、金邊、中央金星，上緣識別帶
	var mt := _j(root, "ShieldMount")
	var heater := [[-0.27, 0.32], [0.27, 0.32], [0.28, 0.06], [0.19, -0.24], [0.0, -0.48], [-0.19, -0.24], [-0.28, 0.06]]
	_slab(mt, "Back", _scaled(heater, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", heater, GOLD, "shield", 0.03, 0.03)
	_slab(mt, "Face", _scaled(heater, 0.86), A_BLUE, "shield", 0.045, 0.03)
	_box(mt, "Quarter", Vector3(0.02, 0.22, 0.22), Vector3(0.070, 0.115, 0.085), A_IVORY)
	_slab(mt, "Quarter", [[0.0, -0.03], [-0.225, -0.03], [-0.165, -0.20], [0.0, -0.40]], A_IVORY, "shield", 0.072, 0.006)
	_box(mt, "Star", Vector3(0.02, 0.15, 0.15), Vector3(0.088, 0, -0.03), GOLD, Vector3(45, 0, 0))
	_box(mt, "TeamChief", Vector3(0.025, 0.47, 0.11), Vector3(0.078, 0, 0.245), TEAM)
	_a_sword(root)
	# 騎槍：藍白螺旋彩繪、鐵護手盤、尖槍頭（長度跟通用騎槍一樣）
	var w := _j(root, "WeaponMount")
	for k in 12:
		var y := -0.50 + 0.175 * k
		var rr := lerpf(0.040, 0.026, k / 11.0)
		_cyl(w, "Lance__Haft", rr - 0.001, rr, 0.177, Vector3(0, y + 0.0875, 0), A_BLUE if k % 2 == 0 else A_IVORY)
	_cyl(w, "Lance__MetalVamplate", 0.035, 0.115, 0.13, Vector3(0, 0.16, 0), STEEL)
	_cyl(w, "Lance__MetalHead", 0.0, 0.042, 0.28, Vector3(0, 1.74, 0), BLADE)


# ---------------------------------------------------------------------------
# B 大盾刀兵：山文甲、大片披膊、護頸外翻的圓頂盔、朱紅長盾、手刀
# ---------------------------------------------------------------------------
static func _b_heavy_dao(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var head := _j(root, "Head")
	_limbs(root, {"arm": B_RED_D, "fore": B_BLACK, "glove": LEATHER_D, "thigh": B_RED_D, "shin": B_BLACK, "boot": B_BLACK, "w": 1.04})
	_lames(spine, "MetalScale", [0.46, 0.17, 0.13], [0.02, 0.205, 0.165], 6, B_IRON_L, B_IRON)
	# 胸前兩面圓護、中間束甲帶
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalMirror", 0.075, 0.085, 0.03, Vector3(0.095 * s, 0.31, 0.175), B_BRONZE, Vector3(86, 0, 0))
		_box(spine, "Strap", Vector3(0.045, 0.22, 0.03), Vector3(0.095 * s, 0.44, 0.125), B_RED, Vector3(-34, 0, 0))
	_box(spine, "StrapV", Vector3(0.045, 0.34, 0.03), Vector3(0, 0.24, 0.18), B_RED, Vector3(-4, 0, 0))
	_loft(hips, "Belt", [[0.12, 0.215, 0.178], [0.03, 0.222, 0.184]], B_BLACK)
	_cyl(hips, "MetalBuckle", 0.055, 0.06, 0.03, Vector3(0, 0.075, 0.195), B_BRONZE, Vector3(90, 0, 0))
	# 腿裙：左右兩片甲、前後露紅戰袍
	_loft(hips, "Robe", [[0.04, 0.18, 0.155], [-0.52, 0.27, 0.235]], B_RED)
	_loft(hips, "RobeHem", [[-0.47, 0.272, 0.237], [-0.54, 0.28, 0.245]], B_BRONZE)
	for arc in [Vector2(0.28, PI - 0.25), Vector2(PI + 0.25, TAU - 0.28)]:
		_lames(hips, "MetalTasset", [0.03, 0.205, 0.175], [-0.38, 0.285, 0.25], 5, B_RED_D, B_IRON, arc)
		_loft(hips, "TassetHem", [[-0.37, 0.297, 0.262], [-0.42, 0.302, 0.268]], B_RED_D, arc)
	for s in ["L", "R"]:
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalCap", Vector3(0.23, 0.17, 0.25), Vector3(0, 0.04, 0), B_BRONZE)
		_lames(sh, "MetalSleeve", [0.02, 0.11, 0.12], [-0.22, 0.125, 0.135], 3, B_RED_D, B_IRON)
		_loft(sh, "SleeveHem", [[-0.21, 0.13, 0.14], [-0.26, 0.135, 0.145]], B_RED)
	# 頸巾
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.11, 0.11], [0.02, 0.17, 0.15], [-0.06, 0.19, 0.16]], B_RED)
	# 頭
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_box(head, "Beard", Vector3(0.11, 0.07, 0.04), Vector3(0, 0.02, 0.115), DARK)
	_lames(head, "MetalNape", [0.18, 0.155, 0.16], [-0.09, 0.225, 0.215], 3, B_IRON, B_IRON_L, Vector2(0.85, TAU - 0.85))
	_loft(head, "MetalDome", [[0.40, 0.02, 0.02], [0.37, 0.08, 0.085], [0.28, 0.145, 0.15], [0.17, 0.16, 0.165]], B_IRON_L)
	_loft(head, "MetalBrow", [[0.225, 0.162, 0.168], [0.17, 0.172, 0.18]], B_BRONZE)
	_box(head, "MetalFront", Vector3(0.07, 0.11, 0.03), Vector3(0, 0.255, 0.16), B_BRONZE)
	_cyl(head, "MetalSpike", 0.012, 0.03, 0.12, Vector3(0, 0.44, 0), B_BRONZE)
	for k in 4:
		_ball(head, "TeamTassel", Vector3(0.12 - 0.012 * k, 0.12, 0.12 - 0.012 * k), Vector3(0, 0.50 - 0.055 * k * k * 0.5, -0.02 - 0.055 * k), TEAM)
	_sash(root, 0.21)
	# 長盾：朱紅底、青銅邊、中央圓護；識別帶在上段
	var mt := _j(root, "ShieldMount")
	var tall := [[-0.22, 0.38], [-0.13, 0.46], [0.13, 0.46], [0.22, 0.38], [0.25, 0.0], [0.22, -0.50], [0.13, -0.58], [-0.13, -0.58], [-0.22, -0.50], [-0.25, 0.0]]
	_slab(mt, "Back", _scaled(tall, 0.94), B_BLACK, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", tall, B_BRONZE, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(tall, 0.87), B_RED, "shield", 0.045, 0.05)
	_box(mt, "Rib", Vector3(0.02, 0.045, 0.80), Vector3(0.09, 0, -0.06), B_RED_D)
	_slab(mt, "MetalRing", _oval(0.125, 0.125, -0.06), B_BRONZE, "shield", 0.10, 0.01)
	_slab(mt, "RingIn", _oval(0.085, 0.085, -0.06), B_BLACK, "shield", 0.112, 0.005)
	_slab(mt, "MetalBoss", _oval(0.05, 0.05, -0.06), B_BRONZE, "shield", 0.12, 0.03)
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.13), Vector3(0.085, 0, 0.27), TEAM)
	# 手刀：單面刃，越往前越寬，刀尖斜切；環首
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.022, 0.18, Vector3(0, -0.02, 0), B_BLACK)
	_box(w, "MetalGuard", Vector3(0.13, 0.03, 0.08), Vector3(0.01, 0.08, 0), B_BRONZE)
	_ball(w, "MetalRingPommel", Vector3(0.085, 0.085, 0.04), Vector3(0, -0.14, 0), B_BRONZE)
	_slab(w, "MetalBlade", [[-0.03, 0.09], [0.04, 0.09], [0.075, 0.45], [0.085, 0.66], [0.02, 0.80], [-0.035, 0.84], [-0.03, 0.45]], BLADE, "blade", 0.0, 0.012)


# ---------------------------------------------------------------------------
# B 帝國精銳重騎兵：明光甲（胸前兩面大圓護）、鳳翅盔、短披風、東方騎兵盾、馬槊與橫刀。坐騎見 MountRigs 的 horse_b_elite。
# 騎馬與落馬用同一套，所以戰袍只到大腿，長腿裙左右分開、掛在腿上跟著腿動
# ---------------------------------------------------------------------------
static func _b_elite_cav(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var head := _j(root, "Head")
	_limbs(root, {"arm": B_RED_D, "fore": B_IRON_L, "fore_n": "MetalBracer", "glove": LEATHER_D, "thigh": B_RED_D, "shin": B_IRON, "shin_n": "MetalGreave", "boot": B_BLACK, "w": 1.06})
	_lames(spine, "MetalScale", [0.46, 0.18, 0.135], [0.02, 0.21, 0.17], 6, B_IRON_L, B_IRON)
	# 明光甲：兩面磨亮的大圓護、青銅框、中間一條甲絆，腹部再一面小的
	for s in [1.0, -1.0]:
		_cyl(spine, "MetalMirrorRim", 0.104, 0.112, 0.03, Vector3(0.105 * s, 0.30, 0.172), B_BRONZE, Vector3(84, 0, 0))
		_cyl(spine, "MetalMirror", 0.074, 0.082, 0.03, Vector3(0.105 * s, 0.305, 0.190), STEEL, Vector3(84, 0, 0))
		_box(spine, "Strap", Vector3(0.05, 0.20, 0.03), Vector3(0.10 * s, 0.45, 0.125), B_RED, Vector3(-34, 0, 0))
	_box(spine, "StrapV", Vector3(0.05, 0.36, 0.03), Vector3(0, 0.24, 0.186), B_RED, Vector3(-4, 0, 0))
	_loft(hips, "Belt", [[0.13, 0.22, 0.182], [0.03, 0.228, 0.19]], B_RED)
	_cyl(hips, "MetalBuckle", 0.070, 0.076, 0.035, Vector3(0, 0.085, 0.20), B_BRONZE, Vector3(90, 0, 0))
	_loft(hips, "Robe", [[0.04, 0.185, 0.16], [-0.30, 0.265, 0.23]], B_RED)
	for arc in [Vector2(0.42, PI - 0.36), Vector2(PI + 0.36, TAU - 0.42)]:
		_lames(hips, "MetalTasset", [0.03, 0.212, 0.18], [-0.16, 0.255, 0.222], 2, B_IRON_L, B_IRON, arc)
	for s in ["L", "R"]:
		var leg := _j(root, "Leg" + s)
		# 腿裙（Leo 2026-12-23）：左右兩片分開，蓋過膝蓋到小腿上段。上半掛在大腿、下半掛在小腿，騎馬時跟著腿彎
		var knee := _j(root, "Knee" + s)
		var out := 1.0 if s == "L" else -1.0
		_lames(leg, "MetalTasset", [-0.04, 0.122, 0.142], [-0.40, 0.132, 0.162], 4, B_IRON_L, B_IRON)
		_lames(knee, "MetalTasset", [0.05, 0.132, 0.162], [-0.13, 0.140, 0.176], 2, B_IRON_L, B_IRON)
		# 每片前後的內側邊鑲朱紅寬邊，看得出中間是開的；下緣青銅邊
		for z in [1.0, -1.0]:
			_box(leg, "TassetEdge", Vector3(0.075, 0.38, 0.03), Vector3(-0.085 * out, -0.22, 0.128 * z), B_RED, Vector3(-3 * z, -28 * out * z, 0))
			_box(knee, "TassetEdge", Vector3(0.075, 0.19, 0.03), Vector3(-0.090 * out, -0.035, 0.142 * z), B_RED, Vector3(-3 * z, -28 * out * z, 0))
		_loft(knee, "TassetHem", [[-0.11, 0.152, 0.188], [-0.165, 0.156, 0.192]], B_BRONZE)
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalCap", Vector3(0.27, 0.20, 0.29), Vector3(0, 0.05, 0), B_BRONZE)
		_lames(sh, "MetalSleeve", [0.02, 0.125, 0.135], [-0.22, 0.14, 0.15], 3, B_IRON_L, B_RED_D)
		_loft(sh, "SleeveHem", [[-0.21, 0.145, 0.155], [-0.26, 0.15, 0.16]], B_RED)
	# 短披風：只到腰，騎馬時不會插進馬背
	var back := Vector2(1.9, TAU - 1.9)
	_loft(spine, "Cape", [[0.47, 0.22, 0.15], [0.24, 0.27, 0.24, -0.02], [-0.10, 0.31, 0.29, -0.06]], B_RED, back, 16)
	_loft(spine, "CapeEdge", [[-0.07, 0.313, 0.293, -0.06], [-0.14, 0.318, 0.298, -0.065]], B_BRONZE, back, 16)
	_box(spine, "TeamSash", Vector3(0.14, 0.30, 0.03), Vector3(0, 0.12, -0.285), TEAM, Vector3(9, 0, 0))
	_loft(_j(root, "Neck"), "Scarf", [[0.10, 0.12, 0.12], [0.02, 0.19, 0.16], [-0.06, 0.21, 0.17]], B_RED)
	# 頭：護頸外翻、兩側青銅鳳翅、高盔纓
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_box(head, "Beard", Vector3(0.13, 0.08, 0.04), Vector3(0, 0.015, 0.115), DARK)
	_lames(head, "MetalNape", [0.19, 0.158, 0.163], [-0.10, 0.245, 0.23], 3, B_IRON_L, B_RED_D, Vector2(0.80, TAU - 0.80))
	_loft(head, "MetalDome", [[0.42, 0.02, 0.02], [0.385, 0.08, 0.085], [0.28, 0.150, 0.155], [0.17, 0.163, 0.168]], B_IRON_L)
	_loft(head, "MetalBrow", [[0.235, 0.166, 0.172], [0.17, 0.177, 0.185]], B_BRONZE)
	_box(head, "MetalFront", Vector3(0.09, 0.14, 0.03), Vector3(0, 0.27, 0.165), B_BRONZE)
	for s in [1.0, -1.0]:
		for k in 3:
			_box(head, "MetalWing", Vector3(0.025, 0.17 - 0.03 * k, 0.06), Vector3((0.185 + 0.012 * k) * s, 0.29 - 0.035 * k, 0.03 - 0.055 * k), B_BRONZE, Vector3(-28, 0, -14 * s))
	_cyl(head, "MetalSpike", 0.014, 0.034, 0.14, Vector3(0, 0.46, 0), B_BRONZE)
	for k in 5:
		_ball(head, "TeamTassel", Vector3(0.14 - 0.012 * k, 0.14, 0.14 - 0.012 * k), Vector3(0, 0.55 - 0.03 * k * k, -0.02 - 0.062 * k), TEAM)
	# 東方騎兵盾：寬橢圓、朱紅底、青銅邊與一圈鉚釘、中央圓護；比大盾刀兵的長盾短
	var mt := _j(root, "ShieldMount")
	var oval := _oval(0.32, 0.40, -0.04)
	_slab(mt, "Back", _scaled(oval, 0.94), B_BLACK, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", oval, B_BRONZE, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(oval, 0.86), B_RED, "shield", 0.045, 0.05)
	_slab(mt, "MetalRing", _oval(0.165, 0.185, -0.04), B_BRONZE, "shield", 0.085, 0.01)
	_slab(mt, "RingIn", _oval(0.125, 0.145, -0.04), B_BLACK, "shield", 0.097, 0.005)
	_slab(mt, "MetalBoss", _oval(0.075, 0.075, -0.04), B_BRONZE, "shield", 0.105, 0.05)
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.11), Vector3(0.085, 0, 0.215), TEAM)
	var w := _j(root, "WeaponMount")
	# 橫刀：窄直的單面刃、小護手、環首
	_cyl(w, "Grip", 0.019, 0.02, 0.19, Vector3(0, -0.02, 0), B_RED_D)
	_box(w, "MetalGuard", Vector3(0.10, 0.03, 0.06), Vector3(0, 0.085, 0), B_BRONZE)
	_ball(w, "MetalRingPommel", Vector3(0.08, 0.08, 0.035), Vector3(0, -0.14, 0), B_BRONZE)
	_slab(w, "MetalBlade", [[-0.028, 0.10], [0.030, 0.10], [0.030, 0.84], [-0.028, 0.93]], BLADE, "blade", 0.0, 0.012)
	# 馬槊：暗紅長桿、紅纓、又長又寬的槍頭（長度跟通用騎槍一樣）
	_cyl(w, "Lance__Haft", 0.026, 0.028, 2.1, Vector3(0, 0.55, 0), B_RED_D)
	_cyl(w, "Lance__MetalButt", 0.034, 0.02, 0.12, Vector3(0, -0.52, 0), B_BRONZE)
	_cyl(w, "Lance__MetalCollar", 0.036, 0.036, 0.08, Vector3(0, 1.50, 0), B_BRONZE)
	for k in 3:
		_ball(w, "Lance__Tassel", Vector3(0.13 - 0.02 * k, 0.12, 0.13 - 0.02 * k), Vector3(0, 1.44 - 0.07 * k, 0), B_RED)
	_slab(w, "Lance__MetalBlade", [[-0.028, 1.52], [0.028, 1.52], [0.062, 1.62], [0.0, 1.88], [-0.062, 1.62]], BLADE, "blade", 0.0, 0.02)


# ---------------------------------------------------------------------------
# C 雪國精銳衛士：整圈白毛領、冰藍長披風、錐形盔、長橢圓盾
# ---------------------------------------------------------------------------
static func _c_elite_guard(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var head := _j(root, "Head")
	_limbs(root, {"arm": MAIL, "fore": C_GREY, "glove": C_GREY, "thigh": C_GREY, "shin": C_GREY, "boot": LEATHER_D, "w": 1.04})
	_lames(spine, "MetalScale", [0.42, 0.19, 0.145], [0.0, 0.20, 0.165], 5, C_SILVER, STEEL_D)
	_loft(hips, "Coat", [[0.05, 0.185, 0.16], [-0.44, 0.265, 0.235]], C_ICE)
	_loft(hips, "CoatFur", [[-0.40, 0.275, 0.245], [-0.44, 0.30, 0.27], [-0.51, 0.27, 0.24]], C_FUR)
	_lames(hips, "MetalSkirt", [0.03, 0.20, 0.175], [-0.24, 0.245, 0.215], 3, STEEL_D, C_SILVER)
	_loft(hips, "Belt", [[0.11, 0.21, 0.178], [0.03, 0.215, 0.182]], LEATHER_D)
	_box(hips, "MetalBuckle", Vector3(0.09, 0.08, 0.03), Vector3(0, 0.07, 0.185), C_SILVER)
	for s in ["L", "R"]:
		_loft(_j(root, "Elbow" + s), "Cuff", [[-0.14, 0.08, 0.08], [-0.18, 0.10, 0.10], [-0.24, 0.08, 0.08]], C_FUR)
		_loft(_j(root, "Knee" + s), "BootFur", [[-0.02, 0.09, 0.10], [-0.07, 0.125, 0.135], [-0.14, 0.10, 0.11]], C_FUR)
	# 披風：從肩膀到腳踝，只蓋背後與側後
	var back := Vector2(1.85, TAU - 1.85)
	_loft(spine, "Cape", [[0.44, 0.24, 0.17], [0.20, 0.30, 0.25, -0.03], [-0.30, 0.34, 0.32, -0.07], [-0.74, 0.40, 0.38, -0.12]], C_ICE, back, 16)
	_loft(spine, "CapeHem", [[-0.70, 0.402, 0.382, -0.12], [-0.80, 0.415, 0.395, -0.13]], C_FUR, back, 16)
	# 毛領：整圈，內外兩層毛球讓輪廓凹凸
	_loft(spine, "FurBase", [[0.56, 0.13, 0.12], [0.50, 0.25, 0.20], [0.40, 0.31, 0.24], [0.33, 0.27, 0.20]], C_FUR_D)
	for k in 12:
		var a := TAU * k / 12.0
		_ball(spine, "Fur", Vector3(0.18, 0.17, 0.17), Vector3(sin(a) * 0.27, 0.455, cos(a) * 0.20), C_FUR)
	# 頭：毛帽襯在錐形盔底下
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_eyes(head)
	_ball(head, "Beard", Vector3(0.17, 0.12, 0.09), Vector3(0, 0.01, 0.10), C_GREY)
	_loft(head, "CapFur", [[0.24, 0.16, 0.165], [0.19, 0.185, 0.19], [0.14, 0.165, 0.17]], C_FUR)
	_loft(head, "Lappet", [[0.18, 0.152, 0.155], [0.0, 0.165, 0.165], [-0.06, 0.16, 0.15]], C_FUR_D, Vector2(0.75, TAU - 0.75))
	_loft(head, "MetalCone", [[0.49, 0.008, 0.008], [0.40, 0.065, 0.068], [0.31, 0.125, 0.13], [0.23, 0.152, 0.157]], C_SILVER)
	_box(head, "MetalRidge", Vector3(0.035, 0.18, 0.035), Vector3(0, 0.31, 0.125), STEEL_D, Vector3(-30, 0, 0))
	# 盔頂後面垂下的識別布條
	for k in 4:
		_ball(head, "TeamStreamer", Vector3(0.10, 0.14, 0.08), Vector3(0, 0.45 - 0.09 * k, -0.06 - 0.05 * k), TEAM)
	# 陣營色腰帶在披風外面，背後才看得到
	_box(spine, "TeamSash", Vector3(0.13, 0.40, 0.03), Vector3(0.0, -0.06, -0.345), TEAM, Vector3(7, 0, 0))
	# 長橢圓盾：灰白木板、冷銀邊、冰藍雪花
	var mt := _j(root, "ShieldMount")
	var oval := _oval(0.27, 0.52, -0.06)
	_slab(mt, "Back", _scaled(oval, 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", oval, C_SILVER, "shield", 0.03, 0.05)
	_slab(mt, "Face", _scaled(oval, 0.88), C_ICE_D, "shield", 0.045, 0.05)
	for r in [0.0, 60.0, -60.0]:
		_box(mt, "Flake", Vector3(0.02, 0.055, 0.42), Vector3(0.095, 0, -0.10), C_FUR, Vector3(r, 0, 0))
	_slab(mt, "MetalBoss", _oval(0.07, 0.07, -0.10), C_SILVER, "shield", 0.11, 0.04)
	_box(mt, "TeamBand", Vector3(0.025, 0.34, 0.13), Vector3(0.085, 0, 0.23), TEAM)
	# 冷銀長劍：寬劍身、短護手
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.02, 0.02, 0.16, Vector3(0, -0.02, 0), C_ICE_D)
	_box(w, "MetalGuard", Vector3(0.17, 0.045, 0.05), Vector3(0, 0.075, 0), C_SILVER)
	_ball(w, "MetalPommel", Vector3(0.09, 0.06, 0.05), Vector3(0, -0.12, 0), C_SILVER)
	_slab(w, "MetalBlade", [[-0.045, 0.09], [0.045, 0.09], [0.038, 0.78], [0.0, 0.90], [-0.038, 0.78]], BLADE, "blade", 0.0, 0.012)


# ---------------------------------------------------------------------------
# D 重裝劍盾兵：寬厚、光膀子、單肩獸皮、眼罩圓盔、大鬍子、紅圓盾、戰斧
# ---------------------------------------------------------------------------
static func _d_heavy_sword(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var head := _j(root, "Head")
	_limbs(root, {"arm": SKIN, "fore": LEATHER, "glove": SKIN, "thigh": LEATHER_D, "shin": D_BONE, "boot": LEATHER_D, "w": 1.14})
	_loft(spine, "Mail", [[0.49, 0.11, 0.10], [0.43, 0.24, 0.15], [0.24, 0.25, 0.18], [0.0, 0.22, 0.175]], D_IRON)
	_lames(spine, "MetalPlates", [0.34, 0.235, 0.175], [0.06, 0.225, 0.18], 3, STEEL_D, D_IRON)
	# 斜背皮帶
	_box(spine, "Strap", Vector3(0.07, 0.62, 0.40), Vector3(0, 0.21, 0), LEATHER, Vector3(0, 0, 34))
	_loft(hips, "Belt", [[0.13, 0.235, 0.195], [0.02, 0.24, 0.20]], LEATHER)
	_ball(hips, "MetalBuckle", Vector3(0.12, 0.12, 0.05), Vector3(0, 0.075, 0.195), D_OCHRE)
	_loft(hips, "Tunic", [[0.04, 0.20, 0.17], [-0.40, 0.29, 0.255]], D_RED)
	_loft(hips, "TunicHem", [[-0.36, 0.285, 0.25], [-0.42, 0.298, 0.262]], D_OCHRE)
	_loft(hips, "MailSkirt", [[0.03, 0.222, 0.19], [-0.25, 0.27, 0.235]], D_IRON)
	for s in ["L", "R"]:
		# 綁腿
		for y in [-0.10, -0.22]:
			_loft(_j(root, "Knee" + s), "Wrap", [[y, 0.105, 0.115], [y - 0.045, 0.10, 0.11]], LEATHER)
		_loft(_j(root, "Shoulder" + s), "Sleeve", [[0.05, 0.08, 0.08], [0.0, 0.115, 0.115], [-0.13, 0.11, 0.11]], D_IRON)
	# 左右不對稱：右肩皮甲、左肩一大塊獸皮（垂到胸前與背後）
	var shr := _j(root, "ShoulderR")
	_ball(shr, "Pad", Vector3(0.27, 0.20, 0.28), Vector3(-0.01, 0.03, 0), LEATHER)
	_loft(shr, "MetalPadRim", [[-0.03, 0.138, 0.142], [-0.07, 0.138, 0.142]], D_OCHRE)
	for q in [[0.27, 0.45, 0.0, 0.30], [0.20, 0.50, 0.10, 0.22], [0.20, 0.50, -0.11, 0.24], [0.31, 0.36, 0.08, 0.20], [0.31, 0.35, -0.09, 0.22], [0.15, 0.40, 0.17, 0.17], [0.15, 0.36, -0.19, 0.24], [0.12, 0.22, -0.21, 0.22], [0.10, 0.09, -0.22, 0.17]]:
		_ball(spine, "Pelt", Vector3(q[3], q[3] * 0.85, q[3]), Vector3(q[0], q[1], q[2]), D_PELT if _k % 2 == 0 else D_PELT_D)
	# 頭
	_ball(head, "Face", Vector3(0.24, 0.29, 0.25), Vector3(0, 0.13, 0.01), SKIN)
	_loft(head, "Hair", [[0.18, 0.145, 0.15, -0.01], [-0.06, 0.17, 0.16, -0.02]], D_BEARD, Vector2(1.0, TAU - 1.0))
	_ball(head, "Beard", Vector3(0.24, 0.24, 0.16), Vector3(0, -0.02, 0.10), D_BEARD)
	_ball(head, "BeardTip", Vector3(0.13, 0.20, 0.11), Vector3(0, -0.13, 0.13), D_BEARD)
	_loft(head, "MetalSkull", [[0.40, 0.02, 0.02], [0.37, 0.085, 0.09], [0.28, 0.15, 0.155], [0.18, 0.163, 0.168]], STEEL_D)
	_loft(head, "MetalBand", [[0.23, 0.167, 0.172], [0.175, 0.17, 0.176]], D_OCHRE)
	_box(head, "MetalSpectacle", Vector3(0.23, 0.10, 0.03), Vector3(0, 0.135, 0.145), STEEL_D)
	for s in [1.0, -1.0]:
		_box(head, "EyeHole", Vector3(0.065, 0.045, 0.02), Vector3(0.058 * s, 0.135, 0.158), DARK)
	# 盔後綁的識別布條
	_loft(head, "TeamWrap", [[0.285, 0.153, 0.158], [0.235, 0.17, 0.175]], TEAM)
	for k in 3:
		_box(head, "TeamTail", Vector3(0.10, 0.13, 0.03), Vector3(0.02 * k, 0.20 - 0.11 * k, -0.19 - 0.025 * k), TEAM, Vector3(14, 0, 6))
	_sash(root, 0.23)
	# 紅圓盾：四分紅與骨白、鐵盾臍
	var mt := _j(root, "ShieldMount")
	_slab(mt, "Back", _scaled(_oval(0.37, 0.37, -0.02), 0.94), WOOD, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", _oval(0.37, 0.37, -0.02), D_IRON, "shield", 0.03, 0.04)
	_slab(mt, "Face", _oval(0.325, 0.325, -0.02), D_RED, "shield", 0.045, 0.04)
	for r in [45.0, -45.0]:
		_box(mt, "Cross", Vector3(0.02, 0.10, 0.60), Vector3(0.082, 0, -0.02), D_BONE, Vector3(r, 0, 0))
	_box(mt, "TeamBand", Vector3(0.025, 0.36, 0.11), Vector3(0.088, 0, 0.20), TEAM)
	_slab(mt, "MetalBoss", _oval(0.09, 0.09, -0.02), STEEL_D, "shield", 0.095, 0.06)
	# 鬍鬚斧：刃往下勾
	var w := _j(root, "WeaponMount")
	_cyl(w, "Haft", 0.022, 0.024, 0.98, Vector3(0, 0.38, 0), WOOD)
	_cyl(w, "Wrap", 0.03, 0.03, 0.14, Vector3(0, -0.02, 0), LEATHER_D)
	_box(w, "MetalCheek", Vector3(0.09, 0.10, 0.05), Vector3(0.02, 0.78, 0), D_IRON)
	_slab(w, "MetalBlade", [[0.02, 0.83], [0.12, 0.85], [0.22, 0.91], [0.25, 0.75], [0.21, 0.58], [0.13, 0.62], [0.09, 0.72], [0.02, 0.73]], BLADE, "blade", 0.0, 0.016)


# ---------------------------------------------------------------------------
# E 皇家鋼鐵衛士：黑灰板甲、桶狀大盔、超大肩甲、方形重盾
# ---------------------------------------------------------------------------
static func _e_royal_guard(root: Node3D) -> void:
	var hips := _j(root, "Hips")
	var spine := _j(root, "Spine")
	var head := _j(root, "Head")
	_limbs(root, {"arm": E_IRON_D, "arm_n": "MetalUpper", "fore": E_IRON_L, "fore_n": "MetalBracer", "glove": E_IRON_D, "thigh": E_IRON, "shin": E_IRON_L, "shin_n": "MetalGreave", "boot": E_IRON_D, "w": 1.24})
	_loft(spine, "MetalCuirass", [[0.50, 0.14, 0.13], [0.44, 0.26, 0.18], [0.26, 0.275, 0.22], [0.08, 0.215, 0.18], [0.0, 0.23, 0.19]], E_IRON)
	_box(spine, "MetalKeel", Vector3(0.05, 0.34, 0.05), Vector3(0, 0.25, 0.21), E_SILVER, Vector3(-6, 0, 0))
	_lames(hips, "MetalFauld", [0.10, 0.225, 0.19], [-0.20, 0.30, 0.265], 3, E_IRON_L, E_IRON)
	_loft(hips, "Skirt", [[0.0, 0.20, 0.17], [-0.46, 0.30, 0.265]], E_CLOTH)
	_loft(hips, "SkirtHem", [[-0.42, 0.295, 0.26], [-0.48, 0.31, 0.275]], E_SILVER)
	_loft(hips, "Belt", [[0.12, 0.232, 0.195], [0.05, 0.237, 0.20]], E_IRON_D)
	for s in ["L", "R"]:
		var side := 1.0 if s == "L" else -1.0
		var sh := _j(root, "Shoulder" + s)
		_ball(sh, "MetalPauldron", Vector3(0.38, 0.30, 0.40), Vector3(0.06 * side, 0.05, 0), E_IRON_L)
		_loft(sh, "MetalPauldronRim", [[0.0, 0.178, 0.188], [-0.06, 0.182, 0.192]], E_SILVER)
		_loft(sh, "MetalLame", [[-0.05, 0.15, 0.155], [-0.17, 0.135, 0.14]], E_IRON)
		_box(sh, "MetalHaute", Vector3(0.04, 0.16, 0.24), Vector3(-0.03 * side, 0.21, 0), E_IRON, Vector3(0, 0, 12 * side))
		_ball(_j(root, "Elbow" + s), "MetalElbow", Vector3(0.22, 0.17, 0.22), Vector3(0, 0.02, 0), E_IRON_L)
		_ball(_j(root, "Knee" + s), "MetalKnee", Vector3(0.24, 0.19, 0.24), Vector3(0, 0.01, 0.03), E_SILVER)
	# 深灰圍巾
	_loft(spine, "Scarf", [[0.58, 0.15, 0.14], [0.50, 0.215, 0.19], [0.42, 0.20, 0.19]], E_CLOTH)
	# 桶狀大盔：平頂，十字鐵條
	_loft(head, "MetalHelm", [[0.40, 0.02, 0.02], [0.395, 0.15, 0.155], [0.20, 0.172, 0.182], [-0.05, 0.165, 0.18]], E_IRON_L)
	_loft(head, "MetalRimTop", [[0.40, 0.158, 0.163], [0.35, 0.165, 0.171]], E_SILVER)
	_box(head, "MetalCrossV", Vector3(0.05, 0.42, 0.03), Vector3(0, 0.17, 0.178), E_SILVER)
	_box(head, "Slit", Vector3(0.21, 0.045, 0.04), Vector3(0, 0.215, 0.165), DARK)
	for y in [0.10, 0.03]:
		_box(head, "Breath", Vector3(0.15, 0.022, 0.03), Vector3(0, y, 0.172), DARK)
	# 盔頂矮鬃（陣營色）
	for k in 4:
		_box(head, "TeamCrest", Vector3(0.07, 0.10, 0.09), Vector3(0, 0.44 - 0.022 * k * k * 0.5, 0.09 - 0.085 * k), TEAM)
	_sash(root, 0.27)
	# 方形重盾：黑鐵、斜角、冷銀鉚邊、鐵灰山形
	var mt := _j(root, "ShieldMount")
	var tower := [[-0.20, 0.46], [0.20, 0.46], [0.30, 0.36], [0.30, -0.50], [0.20, -0.60], [-0.20, -0.60], [-0.30, -0.50], [-0.30, 0.36]]
	_slab(mt, "Back", _scaled(tower, 0.94), E_IRON_D, "shield", 0.015, 0.02)
	_slab(mt, "MetalRim", tower, E_SILVER, "shield", 0.03, 0.05)
	_slab(mt, "MetalFace", _scaled(tower, 0.88), E_IRON, "shield", 0.045, 0.05)
	for s in [1.0, -1.0]:
		_box(mt, "MetalChevron", Vector3(0.02, 0.34, 0.12), Vector3(0.092, 0.11 * s, -0.12), E_IRON_L, Vector3(-40 * s, 0, 0))
		_box(mt, "ChevronB", Vector3(0.02, 0.34, 0.05), Vector3(0.094, 0.11 * s, -0.27), E_SILVER, Vector3(-40 * s, 0, 0))
	_box(mt, "TeamBand", Vector3(0.025, 0.48, 0.13), Vector3(0.09, 0, 0.26), TEAM)
	# 厚重闊劍
	var w := _j(root, "WeaponMount")
	_cyl(w, "Grip", 0.022, 0.022, 0.17, Vector3(0, -0.02, 0), E_CLOTH)
	_box(w, "MetalGuard", Vector3(0.26, 0.05, 0.06), Vector3(0, 0.075, 0), E_IRON_L)
	_ball(w, "MetalPommel", Vector3(0.09, 0.09, 0.06), Vector3(0, -0.13, 0), E_SILVER)
	_slab(w, "MetalBlade", [[-0.055, 0.10], [0.055, 0.10], [0.05, 0.80], [0.0, 0.92], [-0.05, 0.80]], BLADE, "blade", 0.0, 0.014)
