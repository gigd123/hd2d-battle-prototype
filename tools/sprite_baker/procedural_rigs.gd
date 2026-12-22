class_name ProceduralRigs
extends RefCounted
## 程式生成的低模 3D 角色與馬（原創，給烘焙流程當範例與佔位）。
##
## 產出的場景結構和「AI 3D 生成 → 自動綁骨 → 匯出 glb」得到的東西一樣：
##   一個根節點、幾個 MeshInstance3D、一個 AnimationPlayer（動畫名稱 = 動作名稱）、
##   幾個空節點當錨點（Seat、Saddle、WeaponTip…）。
## 所以烘焙器只需要一套程式，就能吃這裡的內建模型，也能吃使用者自己的 glb。
##
## 座標慣例：原點在腳底，角色面向 +Z（與 glTF 相同），1 單位 = 1 公尺。
## 命名慣例：名稱含「Team」的零件是陣營色區域；「Sword」「Spear」開頭的是武器層。

const SAMPLE_FPS := 30.0

# 顏色（全部原創配色）
const C_STEEL := Color(0.62, 0.66, 0.72)
const C_STEEL_DARK := Color(0.36, 0.38, 0.44)
const C_MAIL := Color(0.48, 0.50, 0.55)
const C_TEAM := Color(0.92, 0.92, 0.92)      # 陣營色區域先用淺灰，執行期乘上陣營色
const C_LEATHER := Color(0.42, 0.27, 0.16)
const C_LEATHER_DARK := Color(0.26, 0.17, 0.11)
const C_PANTS := Color(0.33, 0.27, 0.22)
const C_SKIN := Color(0.86, 0.66, 0.52)
const C_WOOD := Color(0.55, 0.38, 0.22)
const C_GOLD := Color(0.85, 0.68, 0.30)
const C_COAT := Color(0.50, 0.33, 0.20)
const C_COAT_DARK := Color(0.34, 0.22, 0.14)
const C_MANE := Color(0.16, 0.11, 0.08)
const C_HOOF := Color(0.18, 0.15, 0.13)


static func build(rig_name: String) -> Node3D:
	match rig_name:
		"knight":
			return build_knight()
		"horse":
			return build_horse()
		"hero":
			return build_hero()
		"reindeer":
			return build_deer(false)
		"snow_deer":
			return build_deer(true)
	push_error("ProceduralRigs: 不認識的內建模型 " + rig_name)
	return null


# ---------------------------------------------------------------------------
# 小工具
# ---------------------------------------------------------------------------
static func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	return m


static func _joint(parent: Node3D, n: String, pos: Vector3) -> Node3D:
	var j := Node3D.new()
	j.name = n
	j.position = pos
	parent.add_child(j)
	return j


static func _box(parent: Node3D, n: String, size: Vector3, pos: Vector3, c: Color, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return _mesh(parent, n, m, pos, c, rot_deg)


static func _cyl(parent: Node3D, n: String, r_top: float, r_bottom: float, h: float, pos: Vector3, c: Color, rot_deg := Vector3.ZERO, segs := 8) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = r_top
	m.bottom_radius = r_bottom
	m.height = h
	m.radial_segments = segs
	m.rings = 1
	return _mesh(parent, n, m, pos, c, rot_deg)


static func _cap(parent: Node3D, n: String, r: float, h: float, pos: Vector3, c: Color, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = h
	m.radial_segments = 8
	m.rings = 2
	return _mesh(parent, n, m, pos, c, rot_deg)


static func _sphere(parent: Node3D, n: String, r: float, pos: Vector3, c: Color) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 8
	m.rings = 4
	return _mesh(parent, n, m, pos, c, Vector3.ZERO)


static func _mesh(parent: Node3D, n: String, m: Mesh, pos: Vector3, c: Color, rot_deg: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	mi.mesh = m
	mi.material_override = null
	m.surface_set_material(0, _mat(c))
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func _marker(parent: Node3D, n: String, pos: Vector3) -> Node3D:
	return _joint(parent, n, pos)


## 把「時間 0..1 → {關節名: [旋轉(度), 位移]}」的姿勢函式取樣成 Animation。
static func _make_anim(root: Node3D, pose_fn: Callable, length: float, loop: bool) -> Animation:
	var anim := Animation.new()
	anim.length = length
	anim.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	var samples := maxi(2, int(round(length * SAMPLE_FPS)))
	var tracks := {}
	for s in samples + 1:
		var t := float(s) / float(samples)
		if loop and s == samples:
			t = 0.0                 # 循環動畫的最後一個鍵與第一個相同，接縫才平順
		var pose: Dictionary = pose_fn.call(t)
		for jn in pose:
			var node := root.find_child(jn, true, false) as Node3D
			if node == null:
				continue
			var path := str(root.get_path_to(node))
			var entry: Array = pose[jn]
			var rot: Vector3 = entry[0]
			var q := Basis.from_euler(rot * (PI / 180.0), EULER_ORDER_YXZ).get_rotation_quaternion()
			var key := "%s:rot" % path
			if not tracks.has(key):
				var ti := anim.add_track(Animation.TYPE_ROTATION_3D)
				anim.track_set_path(ti, NodePath(path))
				tracks[key] = ti
			anim.rotation_track_insert_key(tracks[key], float(s) / float(samples) * length, q)
			if entry.size() > 1:
				var pkey := "%s:pos" % path
				if not tracks.has(pkey):
					var tp := anim.add_track(Animation.TYPE_POSITION_3D)
					anim.track_set_path(tp, NodePath(path))
					tracks[pkey] = tp
				anim.position_track_insert_key(tracks[pkey], float(s) / float(samples) * length, node.get_meta("rest_pos", node.position) + (entry[1] as Vector3))
	return anim


static func _add_player(root: Node3D, anims: Dictionary) -> void:
	# 記住每個關節的靜止位置，位移軌道以它為基準
	for n in root.find_children("*", "Node3D", true, false):
		n.set_meta("rest_pos", n.position)
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	root.add_child(ap)
	var lib := AnimationLibrary.new()
	for anim_name in anims:
		var a: Array = anims[anim_name]
		lib.add_animation(anim_name, _make_anim(root, a[0], a[1], a[2]))
	ap.add_animation_library("", lib)


## 關鍵姿勢內插：keys = [[t, {關節: [rot, pos?]}], ...]，t 遞增
static func _keyed(keys: Array, t: float) -> Dictionary:
	var i := 0
	while i < keys.size() - 2 and t > keys[i + 1][0]:
		i += 1
	var a: Array = keys[i]
	var b: Array = keys[i + 1]
	var f := clampf((t - a[0]) / maxf(0.0001, b[0] - a[0]), 0.0, 1.0)
	f = f * f * (3.0 - 2.0 * f)
	var out := {}
	var da: Dictionary = a[1]
	var db: Dictionary = b[1]
	for k in da:
		var ea: Array = da[k]
		var eb: Array = db.get(k, ea)
		var r: Vector3 = (ea[0] as Vector3).lerp(eb[0], f)
		if ea.size() > 1:
			out[k] = [r, (ea[1] as Vector3).lerp(eb[1] if eb.size() > 1 else ea[1], f)]
		else:
			out[k] = [r]
	return out


static func _merge(a: Dictionary, b: Dictionary) -> Dictionary:
	var o := a.duplicate()
	for k in b:
		o[k] = b[k]
	return o


# ---------------------------------------------------------------------------
# 騎士（步兵）
# ---------------------------------------------------------------------------
static func build_knight() -> Node3D:
	var root := Node3D.new()
	root.name = "Knight"
	var body := _joint(root, "Body", Vector3.ZERO)          # 倒地時以腳底為軸
	var hips := _joint(body, "Hips", Vector3(0, 0.86, 0))
	_box(hips, "Skirt_Team", Vector3(0.36, 0.22, 0.25), Vector3(0, -0.06, 0), C_TEAM)
	_box(hips, "Belt", Vector3(0.38, 0.06, 0.27), Vector3(0, 0.06, 0), C_LEATHER_DARK)
	_box(hips, "Buckle", Vector3(0.07, 0.05, 0.02), Vector3(0, 0.06, 0.14), C_GOLD)
	_marker(hips, "Seat", Vector3(0, -0.10, 0))

	var spine := _joint(hips, "Spine", Vector3(0, 0.08, 0))
	_box(spine, "Mail", Vector3(0.44, 0.46, 0.28), Vector3(0, 0.22, 0), C_MAIL)
	_box(spine, "Tunic_Team", Vector3(0.46, 0.40, 0.30), Vector3(0, 0.20, 0), C_TEAM)
	_box(spine, "TunicStripe", Vector3(0.08, 0.40, 0.305), Vector3(0, 0.20, 0.001), C_GOLD)
	_box(spine, "PauldronL", Vector3(0.18, 0.09, 0.26), Vector3(0.26, 0.44, 0), C_STEEL, Vector3(0, 0, -18))
	_box(spine, "PauldronR", Vector3(0.18, 0.09, 0.26), Vector3(-0.26, 0.44, 0), C_STEEL, Vector3(0, 0, 18))

	var neck := _joint(spine, "Neck", Vector3(0, 0.46, 0))
	_cyl(neck, "Coif", 0.09, 0.11, 0.08, Vector3(0, 0.03, 0), C_MAIL)
	var head := _joint(neck, "Head", Vector3(0, 0.06, 0))
	_cyl(head, "Helm", 0.15, 0.155, 0.30, Vector3(0, 0.15, 0), C_STEEL, Vector3.ZERO, 8)
	_cyl(head, "HelmTop", 0.05, 0.15, 0.08, Vector3(0, 0.34, 0), C_STEEL, Vector3.ZERO, 8)
	_box(head, "Visor", Vector3(0.24, 0.035, 0.03), Vector3(0, 0.17, 0.145), C_MANE)
	_box(head, "Nasal", Vector3(0.035, 0.12, 0.03), Vector3(0, 0.12, 0.155), C_STEEL_DARK)
	_box(head, "Crest_Team", Vector3(0.04, 0.09, 0.26), Vector3(0, 0.41, -0.01), C_TEAM)
	_marker(head, "HeadTop", Vector3(0, 0.40, 0))

	for side in [1.0, -1.0]:
		var s := "L" if side > 0.0 else "R"
		var sh := _joint(spine, "Shoulder" + s, Vector3(0.25 * side, 0.40, 0))
		_cap(sh, "UpperArm" + s, 0.065, 0.32, Vector3(0, -0.14, 0), C_MAIL)
		var el := _joint(sh, "Elbow" + s, Vector3(0, -0.28, 0))
		_cap(el, "Forearm" + s, 0.06, 0.28, Vector3(0, -0.12, 0), C_MAIL)
		_cyl(el, "Bracer" + s, 0.07, 0.065, 0.12, Vector3(0, -0.16, 0), C_LEATHER)
		var hand := _joint(el, "Hand" + s, Vector3(0, -0.26, 0))
		_box(hand, "Glove" + s, Vector3(0.09, 0.10, 0.09), Vector3(0, -0.03, 0.01), C_LEATHER_DARK)
		var hip := _joint(hips, "Leg" + s, Vector3(0.10 * side, -0.02, 0))
		_cap(hip, "Thigh" + s, 0.09, 0.42, Vector3(0, -0.19, 0), C_PANTS)
		var knee := _joint(hip, "Knee" + s, Vector3(0, -0.40, 0))
		_cap(knee, "Shin" + s, 0.075, 0.38, Vector3(0, -0.18, 0), C_PANTS)
		_box(knee, "Greave" + s, Vector3(0.12, 0.22, 0.11), Vector3(0, -0.21, 0.02), C_STEEL)
		var foot := _joint(knee, "Foot" + s, Vector3(0, -0.38, 0))
		_box(foot, "Boot" + s, Vector3(0.13, 0.09, 0.24), Vector3(0, -0.035, 0.04), C_LEATHER_DARK)

	# 盾綁在左前臂外側
	var elbow_l := root.find_child("ElbowL", true, false) as Node3D
	var shield := _joint(elbow_l, "ShieldMount", Vector3(0.06, -0.20, 0.06))
	shield.rotation_degrees = Vector3(0, 0, -90)     # 盾面朝前（前臂水平前伸時）
	_box(shield, "ShieldBoard", Vector3(0.04, 0.44, 0.52), Vector3.ZERO, C_WOOD)
	_box(shield, "ShieldFace_Team", Vector3(0.02, 0.36, 0.44), Vector3(0.025, 0, 0), C_TEAM)
	_box(shield, "ShieldBoss", Vector3(0.04, 0.10, 0.10), Vector3(0.04, 0, 0), C_STEEL)
	# 方盾（pavise，2026-12-08）：同一個掛點、很大的長方形厚木盾，中間一條直的脊。只在 pavise 圖層出現（方盾的配置畫這層、不畫圓盾）
	_box(shield, "PaviseBoard", Vector3(0.06, 0.62, 1.05), Vector3(0, 0, -0.12), C_WOOD)
	_box(shield, "PaviseFace_Team", Vector3(0.02, 0.52, 0.92), Vector3(0.035, 0, -0.12), C_TEAM)
	_box(shield, "PaviseRidge", Vector3(0.05, 0.10, 1.0), Vector3(0.05, 0, -0.12), C_WOOD)
	_box(shield, "PaviseRim", Vector3(0.07, 0.66, 0.05), Vector3(0, 0, 0.40), C_STEEL)

	# 武器：握把在右手，劍身沿武器節點的 +Y
	var hand_r := root.find_child("HandR", true, false) as Node3D
	var wpn := _joint(hand_r, "WeaponMount", Vector3(0, -0.04, 0.02))
	wpn.rotation_degrees = Vector3(90, 0, 0)
	_cyl(wpn, "Sword_Grip", 0.02, 0.02, 0.16, Vector3(0, -0.02, 0), C_LEATHER_DARK)
	_box(wpn, "Sword_Guard", Vector3(0.22, 0.03, 0.04), Vector3(0, 0.07, 0), C_GOLD)
	_box(wpn, "Sword_Blade", Vector3(0.06, 0.82, 0.015), Vector3(0, 0.49, 0), C_STEEL)
	_sphere(wpn, "Sword_Pommel", 0.03, Vector3(0, -0.11, 0), C_GOLD)
	_marker(wpn, "WeaponTip", Vector3(0, 0.90, 0))
	# 第二把武器（長槍），示範「同一套動作、換武器只重烘武器層」
	_cyl(wpn, "Spear_Shaft", 0.022, 0.022, 2.1, Vector3(0, 0.55, 0), C_WOOD)
	_cyl(wpn, "Spear_Head", 0.0, 0.05, 0.24, Vector3(0, 1.72, 0), C_STEEL, Vector3.ZERO, 4)
	_build_weapons(wpn)
	_build_new_weapons(wpn)
	_build_bow(root.find_child("HandL", true, false) as Node3D)

	_add_player(root, {
		"idle": [_knight_idle, 1.2, true],
		"walk": [_knight_walk, 0.8, true],
		"run": [_knight_run, 0.55, true],
		"attack_a": [_knight_attack_a, 0.65, false],
		"attack_b": [_knight_attack_b, 0.65, false],
		"death": [_knight_death, 0.6, false],
		"ride_idle": [_knight_ride_idle, 1.2, true],
		"ride_attack_a": [_knight_ride_attack_a, 0.65, false],
		"ride_attack_b": [_knight_ride_attack_b, 0.65, false],
		# 第三輪：邊走邊攻擊（下半身走路、上半身揮擊）、長槍刺擊、舉盾、受擊
		"walk_attack_a": [_knight_walk_attack_a, 0.65, false],
		"walk_attack_b": [_knight_walk_attack_b, 0.65, false],
		"thrust": [_knight_thrust, 0.6, false],
		"walk_thrust": [_knight_walk_thrust, 0.6, false],
		"block": [_knight_block, 1.2, true],
		"walk_block": [_knight_walk_block, 0.8, true],
		"hurt": [_knight_hurt, 0.35, false],
		"ride_block": [_knight_ride_block, 1.2, true],
		"ride_thrust": [_knight_ride_thrust, 0.6, false],
		# 第四輪：雙手武器（大劍、雙手斧、雙手錘）揮砍與用武器格擋；弓
		"heavy_a": [_knight_heavy_a, 0.8, false],
		"heavy_b": [_knight_heavy_b, 0.8, false],
		"walk_heavy_a": [_knight_walk_heavy_a, 0.8, false],
		"walk_heavy_b": [_knight_walk_heavy_b, 0.8, false],
		"ride_heavy_a": [_knight_ride_heavy_a, 0.8, false],
		"ride_heavy_b": [_knight_ride_heavy_b, 0.8, false],
		"parry": [_knight_parry, 1.2, true],
		"walk_parry": [_knight_walk_parry, 0.8, true],
		"ride_parry": [_knight_ride_parry, 1.2, true],
		"bow_draw": [_knight_bow_draw, 0.6, false],
		"bow_release": [_knight_bow_release, 0.35, false],
		"bow_shoot": [_knight_bow_shoot, 0.9, false],
		"walk_bow": [_knight_walk_bow, 0.8, true],
		"ride_bow": [_knight_ride_bow, 1.2, true],
		# 第五輪：按住武器蓄力不放時邊走（下半身走路循環、上半身停在舉起的姿勢）
		"walk_attack_ready_a": [_knight_walk_attack_ready_a, 0.8, true],
		"walk_attack_ready_b": [_knight_walk_attack_ready_b, 0.8, true],
		"walk_heavy_ready_a": [_knight_walk_heavy_ready_a, 0.8, true],
		"walk_heavy_ready_b": [_knight_walk_heavy_ready_b, 0.8, true],
		"walk_thrust_ready": [_knight_walk_thrust_ready, 0.8, true],
		# 第六輪：指揮官技能。戰吼＝高舉武器左右揮動；猛擊＝武器從右後方往左大幅橫掃（2026-12-13 從砸地改成橫掃）
		"warcry": [_knight_warcry, 1.2, false],
		"walk_warcry": [_knight_walk_warcry, 1.2, false],
		"ride_warcry": [_knight_ride_warcry, 1.2, false],
		"slam": [_knight_slam, 0.6, false],
		"walk_slam": [_knight_walk_slam, 0.6, false],
		"ride_slam": [_knight_ride_slam, 0.6, false],
		# 第七輪：落馬（馬被打死摔下來）：往後摔倒在地、躺一下、撐起上身、單膝跪起、站回架勢
		"fall_getup": [_knight_fall_getup, 1.5, false],
		# 第八輪：方盾舉盾（大盾直立擋在身前，不是圓盾那樣橫在胸前）、騎槍平舉衝刺（槍夾在右腋下往前放平）
		"pavise_block": [_knight_pavise_block, 1.2, true],
		"walk_pavise_block": [_knight_walk_pavise_block, 0.8, true],
		"ride_couch": [_knight_ride_couch, 0.5, true],
		# 第九輪（2026-12-13 三國兵種樹）：弩（舉弩瞄準、發射、弩頭朝下轉絞盤上弦、再舉起）、投矛（舉過肩、往前擲出）
		"xbow_shoot": [_knight_xbow_shoot, 1.6, false],
		"throw": [_knight_throw, 0.7, false],
	})
	return root


# ---------------------------------------------------------------------------
# 英雄「孤鴻」（原創）：沿用騎士的骨架與全部動作，換掉頭盔與外衣，
# 加上黑髮夾銀白長髮、紅披風、毛皮肩飾、深色甲衣；武器是方天畫戟（圖層 halberd）
# ---------------------------------------------------------------------------
const C_HERO_ARMOR := Color(0.20, 0.20, 0.25)
const C_HERO_ARMOR_HI := Color(0.36, 0.37, 0.44)
const C_HERO_CLOTH := Color(0.13, 0.12, 0.15)
const C_HERO_HAIR := Color(0.07, 0.07, 0.09)
const C_HERO_SILVER := Color(0.86, 0.87, 0.90)
const C_HERO_CAPE := Color(0.72, 0.10, 0.09)
const C_HERO_CAPE_DARK := Color(0.50, 0.06, 0.06)
const C_HERO_FUR := Color(0.72, 0.56, 0.36)
const C_HERO_FUR_LIGHT := Color(0.90, 0.84, 0.72)
const C_HERO_SKIN := Color(0.98, 0.86, 0.76)
const C_HALBERD_SHAFT := Color(0.16, 0.13, 0.13)
const C_HALBERD_BLADE := Color(0.80, 0.83, 0.88)


static func build_hero() -> Node3D:
	var root := build_knight()
	root.name = "Hero"
	# 拿掉騎士的頭盔、盾與其他武器（英雄只帶方天畫戟）
	var drop := ["Coif", "Helm", "HelmTop", "Visor", "Nasal", "Crest_Team", "TunicStripe", "Buckle"]
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var nm := String(n.name)
		if nm in drop or nm.begins_with("Shield") or nm.begins_with("Sword") or nm.begins_with("Spear") \
				or nm.begins_with("GSword") or nm.begins_with("Axe") or nm.begins_with("Mace") or nm.begins_with("Bow") \
				or nm.begins_with("Pavise") or nm.begins_with("Xbow") or nm.begins_with("Jav") or nm.begins_with("Glaive") or nm.begins_with("Modao"):
			n.get_parent().remove_child(n)
			n.free()
	# 深色甲衣：原本的陣營色外衣改成深色，只留腰帶上的一條陣營色綁帶分辨敵我
	_recolor(root, "Mail", C_HERO_CLOTH)
	_recolor(root, "Tunic_Team", C_HERO_ARMOR)
	(root.find_child("Tunic_Team", true, false) as Node).name = "Cuirass"
	_recolor(root, "Skirt_Team", C_HERO_CLOTH)
	(root.find_child("Skirt_Team", true, false) as Node).name = "Skirt"
	_recolor(root, "Belt", C_HERO_ARMOR_HI)
	for s in ["L", "R"]:
		_recolor(root, "UpperArm" + s, C_HERO_CLOTH)
		_recolor(root, "Forearm" + s, C_HERO_CLOTH)
		_recolor(root, "Bracer" + s, C_HERO_ARMOR_HI)
		_recolor(root, "Glove" + s, C_HERO_ARMOR)
		_recolor(root, "Thigh" + s, C_HERO_CLOTH)
		_recolor(root, "Shin" + s, C_HERO_CLOTH)
		_recolor(root, "Greave" + s, C_HERO_ARMOR)
		_recolor(root, "Boot" + s, C_HERO_HAIR)
		_recolor(root, "Pauldron" + s, C_HERO_ARMOR_HI)
	var hips := root.find_child("Hips", true, false) as Node3D
	_box(hips, "Sash_Team", Vector3(0.40, 0.05, 0.29), Vector3(0, 0.0, 0), C_TEAM)
	# 長下襬（前後兩片）
	_box(hips, "TassetF", Vector3(0.30, 0.34, 0.03), Vector3(0, -0.24, 0.13), C_HERO_ARMOR, Vector3(-6, 0, 0))
	_box(hips, "TassetB", Vector3(0.34, 0.38, 0.03), Vector3(0, -0.26, -0.13), C_HERO_CLOTH, Vector3(6, 0, 0))
	var spine := root.find_child("Spine", true, false) as Node3D
	# 胸前的環扣
	for i in 3:
		_box(spine, "ChestRing%d" % i, Vector3(0.07, 0.07, 0.02), Vector3(0, 0.30 - i * 0.11, 0.16), C_HERO_ARMOR_HI)
	# 毛皮肩飾：圍在肩頸一圈，外緣淺色
	_box(spine, "FurBack", Vector3(0.60, 0.14, 0.18), Vector3(0, 0.45, -0.07), C_HERO_FUR)
	_box(spine, "FurL", Vector3(0.22, 0.13, 0.34), Vector3(0.24, 0.47, 0.0), C_HERO_FUR, Vector3(0, 0, -20))
	_box(spine, "FurR", Vector3(0.22, 0.13, 0.34), Vector3(-0.24, 0.47, 0.0), C_HERO_FUR, Vector3(0, 0, 20))
	_box(spine, "FurEdgeL", Vector3(0.10, 0.07, 0.36), Vector3(0.36, 0.42, 0.0), C_HERO_FUR_LIGHT, Vector3(0, 0, -30))
	_box(spine, "FurEdgeR", Vector3(0.10, 0.07, 0.36), Vector3(-0.36, 0.42, 0.0), C_HERO_FUR_LIGHT, Vector3(0, 0, 30))
	_box(spine, "FurCollar", Vector3(0.30, 0.10, 0.10), Vector3(0, 0.50, 0.10), C_HERO_FUR_LIGHT)
	# 紅披風：掛在背後，往後下方飄開（上下兩段，下段更往後揚）
	var cape := _joint(spine, "CapeMount", Vector3(0, 0.46, -0.16))
	cape.rotation_degrees = Vector3(-14, 0, 0)
	_box(cape, "CapeUpper", Vector3(0.62, 0.55, 0.03), Vector3(0, -0.27, 0), C_HERO_CAPE)
	var cape_low := _joint(cape, "CapeLowerMount", Vector3(0, -0.52, 0))
	cape_low.rotation_degrees = Vector3(-16, 0, 0)
	_box(cape_low, "CapeLower", Vector3(0.70, 0.62, 0.03), Vector3(0, -0.30, 0), C_HERO_CAPE)
	_box(cape_low, "CapeHem", Vector3(0.72, 0.06, 0.035), Vector3(0, -0.60, 0), C_HERO_CAPE_DARK)
	# 頭：露出臉，黑色長髮披到背後，前額兩側各一撮銀白髮
	var head := root.find_child("Head", true, false) as Node3D
	_box(head, "Face", Vector3(0.20, 0.24, 0.20), Vector3(0, 0.15, 0.01), C_HERO_SKIN)
	_box(head, "Brow", Vector3(0.17, 0.025, 0.02), Vector3(0, 0.20, 0.115), C_HERO_HAIR)
	_box(head, "HairTop", Vector3(0.24, 0.10, 0.25), Vector3(0, 0.29, -0.01), C_HERO_HAIR)
	_box(head, "HairBack", Vector3(0.26, 0.30, 0.10), Vector3(0, 0.14, -0.11), C_HERO_HAIR)
	_box(head, "HairSideL", Vector3(0.04, 0.26, 0.18), Vector3(0.12, 0.13, -0.02), C_HERO_HAIR)
	_box(head, "HairSideR", Vector3(0.04, 0.26, 0.18), Vector3(-0.12, 0.13, -0.02), C_HERO_HAIR)
	_box(head, "SilverL", Vector3(0.07, 0.52, 0.07), Vector3(0.12, 0.02, 0.09), C_HERO_SILVER, Vector3(10, 0, 4))
	_box(head, "SilverR", Vector3(0.07, 0.52, 0.07), Vector3(-0.12, 0.02, 0.09), C_HERO_SILVER, Vector3(10, 0, -4))
	_box(head, "SilverTop", Vector3(0.22, 0.05, 0.10), Vector3(0, 0.33, 0.04), C_HERO_SILVER)
	# 長髮掛在脖子後面（跟著上身，不跟頭轉）：一路垂到背中間
	var neck := root.find_child("Neck", true, false) as Node3D
	var hair := _joint(neck, "HairMount", Vector3(0, 0.14, -0.15))
	hair.rotation_degrees = Vector3(-10, 0, 0)
	_box(hair, "HairLong", Vector3(0.28, 0.62, 0.06), Vector3(0, -0.24, 0), C_HERO_HAIR)
	_box(hair, "HairLongSilverL", Vector3(0.07, 0.58, 0.065), Vector3(0.10, -0.24, 0.002), C_HERO_SILVER)
	_box(hair, "HairLongSilverR", Vector3(0.07, 0.58, 0.065), Vector3(-0.10, -0.24, 0.002), C_HERO_SILVER)
	# 方天畫戟：長柄、頂端槍尖、兩側月牙刃、槍尖下紅纓
	var wpn := root.find_child("WeaponMount", true, false) as Node3D
	_build_halberd(wpn)
	return root


static func _recolor(root: Node3D, n: String, c: Color) -> void:
	var mi := root.find_child(n, true, false) as MeshInstance3D
	if mi:
		mi.mesh.surface_set_material(0, _mat(c))


static func _build_halberd(wpn: Node3D) -> void:
	var y0 := -0.75
	var y1 := 1.85
	_cyl(wpn, "Halberd_Shaft", 0.026, 0.026, y1 - y0, Vector3(0, (y0 + y1) * 0.5, 0), C_HALBERD_SHAFT)
	_cyl(wpn, "Halberd_Butt", 0.035, 0.022, 0.12, Vector3(0, y0 - 0.05, 0), C_GOLD)
	_cyl(wpn, "Halberd_Collar", 0.045, 0.045, 0.10, Vector3(0, y1 - 0.02, 0), C_GOLD)
	_box(wpn, "Halberd_Tassel", Vector3(0.13, 0.22, 0.13), Vector3(0, y1 - 0.18, 0), C_HERO_CAPE)
	# 槍尖
	_box(wpn, "Halberd_Tip", Vector3(0.09, 0.55, 0.025), Vector3(0, y1 + 0.32, 0), C_HALBERD_BLADE)
	_cyl(wpn, "Halberd_Point", 0.0, 0.065, 0.20, Vector3(0, y1 + 0.68, 0), C_HALBERD_BLADE, Vector3.ZERO, 4)
	# 兩側月牙刃：每邊三片刃排成一道弧，刃口朝外
	for side in [1.0, -1.0]:
		var sn := "L" if side > 0.0 else "R"
		_box(wpn, "Halberd_Arm" + sn, Vector3(0.14, 0.04, 0.03), Vector3(0.08 * side, y1 + 0.14, 0), C_GOLD)
		_box(wpn, "Halberd_Moon%s0" % sn, Vector3(0.07, 0.22, 0.02), Vector3(0.19 * side, y1 + 0.30, 0), C_HALBERD_BLADE, Vector3(0, 0, -28 * side))
		_box(wpn, "Halberd_Moon%s1" % sn, Vector3(0.08, 0.18, 0.02), Vector3(0.22 * side, y1 + 0.13, 0), C_HALBERD_BLADE)
		_box(wpn, "Halberd_Moon%s2" % sn, Vector3(0.07, 0.22, 0.02), Vector3(0.19 * side, y1 - 0.04, 0), C_HALBERD_BLADE, Vector3(0, 0, 28 * side))


## 其餘近戰武器：握把都在右手（WeaponMount 的 +Y 是武器朝外的方向）。
## 雙手武器的握把往下延伸，左手握在右手下方。名稱前綴 = 烘焙圖層。
static func _build_weapons(wpn: Node3D) -> void:
	# 大劍（雙手）
	_cyl(wpn, "GSword_Grip", 0.022, 0.022, 0.38, Vector3(0, -0.12, 0), C_LEATHER_DARK)
	_box(wpn, "GSword_Guard", Vector3(0.34, 0.04, 0.05), Vector3(0, 0.08, 0), C_STEEL_DARK)
	_box(wpn, "GSword_Blade", Vector3(0.075, 1.25, 0.018), Vector3(0, 0.73, 0), C_STEEL)
	_sphere(wpn, "GSword_Pommel", 0.035, Vector3(0, -0.33, 0), C_STEEL_DARK)
	# 斧：H = 單手、T = 雙手；S = 短柄、L = 長柄
	_axe(wpn, "AxeHS", -0.10, 0.50, 1.0)
	_axe(wpn, "AxeHL", -0.10, 0.85, 1.0)
	_axe(wpn, "AxeTS", -0.35, 0.85, 1.4)
	_axe(wpn, "AxeTL", -0.50, 1.55, 1.5)
	# 錘
	_mace(wpn, "MaceHS", -0.10, 0.50, false)
	_mace(wpn, "MaceHL", -0.10, 0.85, false)
	_mace(wpn, "MaceTS", -0.35, 0.80, true)
	_mace(wpn, "MaceTL", -0.50, 1.50, true)


static func _axe(wpn: Node3D, n: String, y0: float, y1: float, size: float) -> void:
	_cyl(wpn, n + "_Haft", 0.022, 0.022, y1 - y0, Vector3(0, (y0 + y1) * 0.5, 0), C_WOOD)
	var hy := y1 - 0.08 * size
	_box(wpn, n + "_Cheek", Vector3(0.12 * size, 0.07 * size, 0.035), Vector3(0.06 * size, hy, 0), C_STEEL_DARK)
	_box(wpn, n + "_Edge", Vector3(0.05 * size, 0.22 * size, 0.025), Vector3(0.14 * size, hy, 0), C_STEEL)
	if size > 1.2:
		_box(wpn, n + "_Spike", Vector3(0.09, 0.03, 0.03), Vector3(-0.06, hy, 0), C_STEEL_DARK)


static func _mace(wpn: Node3D, n: String, y0: float, y1: float, two_hand: bool) -> void:
	_cyl(wpn, n + "_Haft", 0.022, 0.022, y1 - y0, Vector3(0, (y0 + y1) * 0.5, 0), C_WOOD if two_hand else C_LEATHER_DARK)
	if not two_hand:
		# 單手錘：凸緣錘頭
		_box(wpn, n + "_Head", Vector3(0.11, 0.15, 0.11), Vector3(0, y1, 0), C_STEEL)
		_box(wpn, n + "_Flange", Vector3(0.15, 0.11, 0.04), Vector3(0, y1, 0), C_STEEL_DARK, Vector3(0, 45, 0))
		_box(wpn, n + "_Flange2", Vector3(0.04, 0.11, 0.15), Vector3(0, y1, 0), C_STEEL_DARK, Vector3(0, 45, 0))
	elif y1 - y0 < 1.5:
		# 雙手短柄：大鎚頭
		_box(wpn, n + "_Head", Vector3(0.30, 0.16, 0.16), Vector3(0, y1, 0), C_STEEL_DARK)
		_box(wpn, n + "_Band", Vector3(0.32, 0.05, 0.17), Vector3(0, y1, 0), C_STEEL)
	else:
		# 雙手長柄：戰鎚（一邊平頭、一邊尖刺、頂上一根刺）
		_box(wpn, n + "_Head", Vector3(0.16, 0.10, 0.10), Vector3(0.06, y1, 0), C_STEEL)
		_cyl(wpn, n + "_Beak", 0.0, 0.04, 0.16, Vector3(-0.09, y1, 0), C_STEEL_DARK, Vector3(0, 0, -90), 4)
		_cyl(wpn, n + "_Top", 0.0, 0.03, 0.16, Vector3(0, y1 + 0.12, 0), C_STEEL_DARK, Vector3.ZERO, 4)


## 2026-12-13 三國兵種樹的新武器（都掛在右手 WeaponMount，+Y = 武器朝外）。名稱前綴 = 烘焙圖層：
##   Xbow 弩（crossbow 圖層；弩臂橫在前端、弩矢在上面）、Jav 投矛（javelin）、Glaive 長柄刀（glaive）
static func _build_new_weapons(wpn: Node3D) -> void:
	# 弩：握把在手、弩身往前 0.6、往後抵肩 0.2
	_box(wpn, "Xbow_Stock", Vector3(0.06, 0.82, 0.07), Vector3(0, 0.2, 0), C_WOOD)
	_box(wpn, "Xbow_Butt", Vector3(0.07, 0.16, 0.10), Vector3(0, -0.16, -0.02), C_WOOD)
	for sgn in [1.0, -1.0]:
		_box(wpn, "Xbow_Prod%s" % ("L" if sgn > 0.0 else "R"), Vector3(0.38, 0.04, 0.035), Vector3(0.19 * sgn, 0.56, 0), C_STEEL_DARK,
			Vector3(0, 0, -12.0 * sgn))
	_box(wpn, "Xbow_String", Vector3(0.70, 0.012, 0.012), Vector3(0, 0.44, 0.02), Color(0.9, 0.88, 0.8))
	_box(wpn, "Xbow_Stirrup", Vector3(0.14, 0.03, 0.03), Vector3(0, 0.66, 0), C_STEEL)
	_cyl(wpn, "Xbow_Bolt", 0.01, 0.01, 0.34, Vector3(0, 0.42, 0.05), C_WOOD)
	_cyl(wpn, "Xbow_BoltHead", 0.0, 0.025, 0.06, Vector3(0, 0.62, 0.05), C_STEEL, Vector3.ZERO, 4)
	# 投矛：比長槍短細，握在中段
	_cyl(wpn, "Jav_Shaft", 0.017, 0.017, 1.5, Vector3(0, 0.3, 0), C_WOOD)
	_cyl(wpn, "Jav_Head", 0.0, 0.035, 0.2, Vector3(0, 1.15, 0), C_STEEL, Vector3.ZERO, 4)
	# 長柄刀：長桿＋上端一把微彎的大刀
	_cyl(wpn, "Glaive_Shaft", 0.022, 0.022, 2.0, Vector3(0, 0.45, 0), C_WOOD)
	_box(wpn, "Glaive_Collar", Vector3(0.06, 0.08, 0.06), Vector3(0, 1.46, 0), C_STEEL_DARK)
	_box(wpn, "Glaive_Blade", Vector3(0.10, 0.46, 0.02), Vector3(0.04, 1.72, 0), C_STEEL, Vector3(0, 0, -7))
	_box(wpn, "Glaive_Back", Vector3(0.06, 0.08, 0.02), Vector3(-0.05, 1.54, 0), C_STEEL_DARK)
	_build_modao(wpn)


## 陌刀（2026-12-19 Leo 給的參考圖）：長柄、長直刀。刀身約佔一半、筆直、單刃、刀尖斜切；
## 黑色纏柄、金色柄尾與柄中箍、金色圓形刀鐔。右手握在刀鐔下方，左手握在後段柄上
const C_MODAO_GRIP := Color(0.10, 0.11, 0.15)
const C_MODAO_BLADE := Color(0.76, 0.82, 0.88)
static func _build_modao(wpn: Node3D) -> void:
	_cyl(wpn, "Modao_Grip", 0.023, 0.023, 1.42, Vector3(0, 0.0, 0), C_MODAO_GRIP)
	_cyl(wpn, "Modao_Butt", 0.030, 0.026, 0.07, Vector3(0, -0.73, 0), C_GOLD)
	_cyl(wpn, "Modao_Band", 0.028, 0.028, 0.04, Vector3(0, -0.28, 0), C_GOLD)
	_cyl(wpn, "Modao_Ferrule", 0.030, 0.026, 0.06, Vector3(0, 0.68, 0), C_GOLD)
	_cyl(wpn, "Modao_Guard", 0.075, 0.075, 0.025, Vector3(0, 0.73, 0), C_GOLD)
	_box(wpn, "Modao_Blade", Vector3(0.068, 1.10, 0.016), Vector3(0.006, 1.30, 0), C_MODAO_BLADE)
	_box(wpn, "Modao_Fuller", Vector3(0.012, 0.98, 0.020), Vector3(-0.012, 1.27, 0), C_STEEL_DARK)
	# 斜切刀尖：一個斜著放的扁塊，刃側（+X）比較長
	_box(wpn, "Modao_Tip", Vector3(0.068, 0.10, 0.016), Vector3(0.006, 1.86, 0), C_MODAO_BLADE, Vector3(0, 0, 32))


## 弓握在左手：弓身沿左手的 Z（手臂往前平伸時 = 垂直），弓梢與弦往射手那側（手的 +Y）彎
static func _build_bow(hand_l: Node3D) -> void:
	var bow := _joint(hand_l, "BowMount", Vector3(0, -0.04, 0))
	_box(bow, "Bow_Grip", Vector3(0.045, 0.06, 0.12), Vector3.ZERO, C_LEATHER_DARK)
	for sgn in [1.0, -1.0]:
		var limb := _joint(bow, "BowLimb%s" % ("U" if sgn > 0.0 else "D"), Vector3(0, 0, 0.05 * sgn))
		limb.rotation_degrees = Vector3(-16.0 * sgn, 0, 0)
		_box(limb, "Bow_Limb%s" % ("U" if sgn > 0.0 else "D"), Vector3(0.035, 0.04, 0.58), Vector3(0, 0, 0.29 * sgn), C_WOOD)
	_box(bow, "Bow_String", Vector3(0.008, 0.008, 1.18), Vector3(0, 0.17, 0), Color(0.9, 0.88, 0.8))
	# 搭在弓上的箭：箭頭朝前（手的 -Y），箭尾往射手
	_cyl(bow, "Bow_Arrow", 0.008, 0.008, 0.78, Vector3(0, 0.2, 0.0), C_WOOD)
	_cyl(bow, "Bow_ArrowHead", 0.0, 0.025, 0.08, Vector3(0, -0.22, 0.0), C_STEEL, Vector3(180, 0, 0), 4)
	_box(bow, "Bow_Fletch", Vector3(0.004, 0.12, 0.05), Vector3(0, 0.54, 0.0), Color(0.9, 0.9, 0.85))


static func _knight_arms_ready() -> Dictionary:
	return {
		"ShoulderR": [Vector3(-12, 0, -6)],
		"ElbowR": [Vector3(-48, 0, 0)],
		"HandR": [Vector3(10, 0, 0)],
		"ShoulderL": [Vector3(-28, 0, 10)],
		"ElbowL": [Vector3(-62, 0, 0)],
		"HandL": [Vector3(0, 0, 0)],
		"Spine": [Vector3(0, 0, 0)],
		"Head": [Vector3(0, 0, 0)],
	}


static func _knight_legs_stand() -> Dictionary:
	return {
		"Body": [Vector3.ZERO, Vector3.ZERO],
		"Hips": [Vector3.ZERO, Vector3.ZERO],
		"LegL": [Vector3(-4, 0, 3)], "LegR": [Vector3(4, 0, -3)],
		"KneeL": [Vector3(6, 0, 0)], "KneeR": [Vector3(6, 0, 0)],
		"FootL": [Vector3(-2, 0, 0)], "FootR": [Vector3(-2, 0, 0)],
	}


static func _knight_legs_ride() -> Dictionary:
	return {
		"Body": [Vector3.ZERO, Vector3.ZERO],
		"Hips": [Vector3(0, 0, 0), Vector3.ZERO],
		"LegL": [Vector3(-62, 0, 24)], "LegR": [Vector3(-62, 0, -24)],
		"KneeL": [Vector3(78, 0, 0)], "KneeR": [Vector3(78, 0, 0)],
		"FootL": [Vector3(-14, 0, 0)], "FootR": [Vector3(-14, 0, 0)],
	}


static func _knight_idle(t: float) -> Dictionary:
	var b := sin(t * TAU)
	var p := _merge(_knight_legs_stand(), _knight_arms_ready())
	p["Hips"] = [Vector3.ZERO, Vector3(0, -0.012 * (0.5 + 0.5 * b), 0)]
	p["Spine"] = [Vector3(2.0 * b, 0, 0)]
	return p


static func _knight_walk(t: float) -> Dictionary:
	var ph := t * TAU
	var s := 34.0 * sin(ph)
	var p := _knight_arms_ready()
	p["Body"] = [Vector3.ZERO, Vector3.ZERO]
	p["Hips"] = [Vector3(0, 4.0 * sin(ph), 0), Vector3(0, 0.03 * cos(2.0 * ph) - 0.02, 0)]
	p["LegL"] = [Vector3(-s, 0, 2)]
	p["LegR"] = [Vector3(s, 0, -2)]
	p["KneeL"] = [Vector3(6 + 40.0 * maxf(0.0, cos(ph)), 0, 0)]
	p["KneeR"] = [Vector3(6 + 40.0 * maxf(0.0, -cos(ph)), 0, 0)]
	p["FootL"] = [Vector3(-4, 0, 0)]
	p["FootR"] = [Vector3(-4, 0, 0)]
	p["ShoulderR"] = [Vector3(-12 - 14.0 * sin(ph), 0, -6)]
	p["ShoulderL"] = [Vector3(-28 + 8.0 * sin(ph), 0, 10)]
	p["Spine"] = [Vector3(3, -5.0 * sin(ph), 0)]
	return p


static func _knight_run(t: float) -> Dictionary:
	var ph := t * TAU
	var s := 50.0 * sin(ph)
	var p := _knight_arms_ready()
	p["Body"] = [Vector3.ZERO, Vector3.ZERO]
	p["Hips"] = [Vector3(0, 6.0 * sin(ph), 0), Vector3(0, 0.06 * cos(2.0 * ph) - 0.05, 0)]
	p["LegL"] = [Vector3(-s - 8, 0, 2)]
	p["LegR"] = [Vector3(s - 8, 0, -2)]
	p["KneeL"] = [Vector3(14 + 80.0 * maxf(0.0, cos(ph)), 0, 0)]
	p["KneeR"] = [Vector3(14 + 80.0 * maxf(0.0, -cos(ph)), 0, 0)]
	p["FootL"] = [Vector3(-6, 0, 0)]
	p["FootR"] = [Vector3(-6, 0, 0)]
	p["Spine"] = [Vector3(14, -8.0 * sin(ph), 0)]
	p["Head"] = [Vector3(-10, 0, 0)]
	p["ShoulderR"] = [Vector3(-20 - 30.0 * sin(ph), 0, -8)]
	p["ElbowR"] = [Vector3(-75, 0, 0)]
	p["ShoulderL"] = [Vector3(-30 + 20.0 * sin(ph), 0, 12)]
	p["ElbowL"] = [Vector3(-80, 0, 0)]
	return p


## 揮擊關鍵姿勢：side = +1 右→左（正手），-1 左→右（反手）；low = 往下砍的角度（騎乘用）
static func _swing_keys(side: float, low: float) -> Array:
	var y := func(v: float) -> float: return v * side
	var k := func(spine_y: float, sh_x: float, sh_y: float, el: float, hand: float) -> Dictionary:
		return {
			"Spine": [Vector3(4, y.call(spine_y), 0)],
			"ShoulderR": [Vector3(sh_x + low, y.call(sh_y), -6)],
			"ElbowR": [Vector3(el, 0, 0)],
			"HandR": [Vector3(hand, 0, 0)],
			"ShoulderL": [Vector3(-35, 0, 14)],
			"ElbowL": [Vector3(-70, 0, 0)],
			"Head": [Vector3(0, y.call(-spine_y * 0.5), 0)],
		}
	if side > 0.0:
		return [
			[0.0, k.call(-20, -60, -55, -60, 40)],
			[0.2, k.call(-42, -85, -115, -75, 70)],
			[0.4, k.call(-25, -88, -60, -15, 85)],
			[0.6, k.call(12, -88, 0, 0, 90)],
			[0.8, k.call(38, -85, 60, -10, 85)],
			[1.0, k.call(20, -65, 35, -40, 55)],
		]
	# 反手：從左側收到右側
	return [
		[0.0, k.call(-20, -70, -40, -55, 55)],
		[0.2, k.call(-42, -88, -78, -80, 75)],
		[0.4, k.call(-22, -88, -45, -20, 85)],
		[0.6, k.call(10, -88, 5, 0, 90)],
		[0.8, k.call(36, -85, 70, -12, 85)],
		[1.0, k.call(18, -65, 40, -40, 55)],
	]


static func _knight_attack(t: float, side: float) -> Dictionary:
	var legs := _knight_legs_stand()
	legs["LegL"] = [Vector3(-18, 0, 4)]
	legs["LegR"] = [Vector3(12, 0, -4)]
	legs["KneeL"] = [Vector3(14, 0, 0)]
	legs["KneeR"] = [Vector3(10, 0, 0)]
	legs["Hips"] = [Vector3(0, 0, 0), Vector3(0, -0.04, 0)]
	return _merge(legs, _keyed(_swing_keys(side, 0.0), t))


static func _knight_attack_a(t: float) -> Dictionary:
	return _knight_attack(t, 1.0)


static func _knight_attack_b(t: float) -> Dictionary:
	# 反手 = 把正手的左右鏡像：肩膀繞 Y 的角度與脊椎扭轉反過來
	return _knight_attack(t, -1.0)


static func _knight_death(t: float) -> Dictionary:
	var e := t * t
	var p := _merge(_knight_legs_stand(), _knight_arms_ready())
	p["Body"] = [Vector3(-88.0 * e, 0, 0), Vector3(0, 0.12 * e, 0.85 * e)]
	p["KneeL"] = [Vector3(6 + 40.0 * sin(t * PI), 0, 0)]
	p["KneeR"] = [Vector3(6 + 30.0 * sin(t * PI), 0, 0)]
	p["ShoulderR"] = [Vector3(-12 - 100.0 * e, 0, -6 - 40.0 * e)]
	p["ShoulderL"] = [Vector3(-28 - 80.0 * e, 0, 10 + 40.0 * e)]
	p["ElbowR"] = [Vector3(-48 + 40.0 * e, 0, 0)]
	p["Head"] = [Vector3(-20.0 * e, 0, 0)]
	return p


## 落馬倒地再爬起（1.5 秒，和 BattleManager.HORSE_KNOCKDOWN／玩家 KNOCKDOWN_TIME 同長）：
## 從馬背上被甩下來、往後摔在地上，躺著縮一下腿，撐起上身坐起，單膝跪地、用武器撐著站起來，回到架勢
static func _knight_fall_getup(t: float) -> Dictionary:
	var k := func(body: Array, hips: Array, legs: Array, arms: Array, spine: float, head: float) -> Dictionary:
		return {
			"Body": body, "Hips": hips,
			"LegL": [legs[0]], "LegR": [legs[1]], "KneeL": [legs[2]], "KneeR": [legs[3]],
			"FootL": [Vector3(-2, 0, 0)], "FootR": [Vector3(-2, 0, 0)],
			"ShoulderR": [arms[0]], "ElbowR": [arms[1]], "HandR": [Vector3(10, 0, 0)],
			"ShoulderL": [arms[2]], "ElbowL": [arms[3]], "HandL": [Vector3.ZERO],
			"Spine": [Vector3(spine, 0, 0)], "Head": [Vector3(head, 0, 0)],
		}
	var keys := [
		# 被甩下來：身體往後仰、腳還彎著（剛離開馬鞍）、雙手張開
		[0.0, k.call([Vector3(-28, 0, 6), Vector3(0, 0.30, 0.10)], [Vector3.ZERO, Vector3.ZERO],
			[Vector3(-40, 0, 10), Vector3(-26, 0, -10), Vector3(50, 0, 0), Vector3(40, 0, 0)],
			[Vector3(-70, 0, -60), Vector3(-20, 0, 0), Vector3(-70, 0, 60), Vector3(-20, 0, 0)], -12.0, -14.0)],
		# 背著地：整個人平躺（跟陣亡倒地一樣的姿勢），手攤開
		[0.16, k.call([Vector3(-86, 0, 4), Vector3(0, 0.12, 0.85)], [Vector3.ZERO, Vector3.ZERO],
			[Vector3(-14, 0, 8), Vector3(-6, 0, -8), Vector3(20, 0, 0), Vector3(12, 0, 0)],
			[Vector3(-112, 0, -50), Vector3(-10, 0, 0), Vector3(-104, 0, 54), Vector3(-14, 0, 0)], 0.0, -16.0)],
		# 躺著縮腿、頭抬起來
		[0.42, k.call([Vector3(-84, 0, 2), Vector3(0, 0.12, 0.84)], [Vector3.ZERO, Vector3.ZERO],
			[Vector3(-48, 0, 8), Vector3(-30, 0, -8), Vector3(80, 0, 0), Vector3(56, 0, 0)],
			[Vector3(-80, 0, -36), Vector3(-30, 0, 0), Vector3(-76, 0, 40), Vector3(-30, 0, 0)], 6.0, 18.0)],
		# 撐起上身坐在地上：腿往前伸、雙手在身後撐地
		[0.6, k.call([Vector3(-8, 0, 0), Vector3(0, -0.70, 0.22)], [Vector3.ZERO, Vector3.ZERO],
			[Vector3(-84, 0, 10), Vector3(-70, 0, -10), Vector3(30, 0, 0), Vector3(60, 0, 0)],
			[Vector3(34, 0, -24), Vector3(-10, 0, 0), Vector3(34, 0, 24), Vector3(-10, 0, 0)], -14.0, 6.0)],
		# 單膝跪地：左腳在前踩地、右膝著地，上身前傾，武器撐著
		[0.8, k.call([Vector3.ZERO, Vector3(0, -0.40, 0)], [Vector3.ZERO, Vector3.ZERO],
			[Vector3(-84, 0, 4), Vector3(8, 0, -4), Vector3(86, 0, 0), Vector3(96, 0, 0)],
			[Vector3(-34, 0, -10), Vector3(-44, 0, 0), Vector3(-52, 0, 16), Vector3(-42, 0, 0)], 22.0, -6.0)],
		# 站回架勢
		[1.0, k.call([Vector3.ZERO, Vector3.ZERO], [Vector3.ZERO, Vector3.ZERO],
			[Vector3(-4, 0, 3), Vector3(4, 0, -3), Vector3(6, 0, 0), Vector3(6, 0, 0)],
			[Vector3(-12, 0, -6), Vector3(-48, 0, 0), Vector3(-28, 0, 10), Vector3(-62, 0, 0)], 0.0, 0.0)],
	]
	return _keyed(keys, t)


static func _knight_ride_idle(t: float) -> Dictionary:
	var b := sin(t * TAU)
	var p := _merge(_knight_legs_ride(), _knight_arms_ready())
	p["Spine"] = [Vector3(-2 + 2.0 * b, 0, 0)]
	p["ShoulderR"] = [Vector3(-25, 0, -10)]
	p["ElbowR"] = [Vector3(-55, 0, 0)]
	return p


static func _knight_ride_attack(t: float, side: float) -> Dictionary:
	return _merge(_knight_legs_ride(), _keyed(_swing_keys(side, 22.0), t))


static func _knight_ride_attack_a(t: float) -> Dictionary:
	return _knight_ride_attack(t, 1.0)


static func _knight_ride_attack_b(t: float) -> Dictionary:
	return _knight_ride_attack(t, -1.0)


## 只取走路姿勢的下半身（腿、髖）
static func _walk_legs(t: float) -> Dictionary:
	var w := _knight_walk(t)
	var out := {}
	for k in ["Body", "Hips", "LegL", "LegR", "KneeL", "KneeR", "FootL", "FootR"]:
		out[k] = w[k]
	return out


static func _knight_walk_attack_a(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _keyed(_swing_keys(1.0, 0.0), t))


static func _knight_walk_attack_b(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _keyed(_swing_keys(-1.0, 0.0), t))


## 長槍刺擊：先收槍蓄力（身體後轉），再整隻手臂往前直刺，最後收回
static func _thrust_keys(low: float) -> Array:
	var k := func(spine_x: float, spine_y: float, sh_x: float, sh_y: float, el: float, hand: float) -> Dictionary:
		return {
			"Spine": [Vector3(spine_x, spine_y, 0)],
			"ShoulderR": [Vector3(sh_x + low, sh_y, -4)],
			"ElbowR": [Vector3(el, 0, 0)],
			"HandR": [Vector3(hand, 0, 0)],
			"ShoulderL": [Vector3(-40, 0, 14)],
			"ElbowL": [Vector3(-70, 0, 0)],
			"Head": [Vector3(0, -spine_y * 0.5, 0)],
		}
	return [
		[0.0, k.call(2, -10, -45, -10, -80, 85)],
		[0.3, k.call(-4, -28, -40, -25, -115, 90)],    # 收槍
		[0.5, k.call(12, 10, -86, 0, -5, 90)],         # 刺出
		[0.7, k.call(14, 12, -88, 2, 0, 90)],
		[1.0, k.call(4, 0, -55, -5, -60, 85)],
	]


static func _knight_thrust(t: float) -> Dictionary:
	var legs := _knight_legs_stand()
	legs["LegL"] = [Vector3(-22, 0, 4)]
	legs["LegR"] = [Vector3(14, 0, -4)]
	legs["KneeL"] = [Vector3(18, 0, 0)]
	legs["Hips"] = [Vector3(0, 0, 0), Vector3(0, -0.05, 0)]
	return _merge(legs, _keyed(_thrust_keys(0.0), t))


static func _knight_walk_thrust(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _keyed(_thrust_keys(0.0), t))


## 舉盾：左前臂橫在胸前讓盾面朝前，右手武器收在身側
static func _block_arms() -> Dictionary:
	return {
		"ShoulderL": [Vector3(-78, -30, 6)],
		"ElbowL": [Vector3(-70, 0, 0)],
		"HandL": [Vector3(0, 0, 0)],
		"ShoulderR": [Vector3(-30, 0, -14)],
		"ElbowR": [Vector3(-70, 0, 0)],
		"HandR": [Vector3(30, 0, 0)],
		"Spine": [Vector3(8, 12, 0)],
		"Head": [Vector3(4, -8, 0)],
	}


static func _knight_block(t: float) -> Dictionary:
	var p := _merge(_knight_legs_stand(), _block_arms())
	p["LegL"] = [Vector3(-14, 0, 5)]
	p["KneeL"] = [Vector3(14, 0, 0)]
	p["KneeR"] = [Vector3(12, 0, 0)]
	p["Hips"] = [Vector3.ZERO, Vector3(0, -0.05 - 0.01 * sin(t * TAU), 0)]
	return p


static func _knight_walk_block(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _block_arms())


## 受擊：上身往後仰、雙臂張開、膝蓋一軟，再回到架勢
static func _knight_hurt(t: float) -> Dictionary:
	var e := sin(minf(t / 0.35, 1.0) * PI * 0.5) * (1.0 - smoothstep(0.35, 1.0, t))
	var p := _merge(_knight_legs_stand(), _knight_arms_ready())
	p["Spine"] = [Vector3(-22.0 * e, 8.0 * e, 0)]
	p["Head"] = [Vector3(-18.0 * e, 0, 6.0 * e)]
	p["ShoulderR"] = [Vector3(-12 + 10.0 * e, 0, -6 - 34.0 * e)]
	p["ShoulderL"] = [Vector3(-28 + 14.0 * e, 0, 10 + 30.0 * e)]
	p["KneeL"] = [Vector3(6 + 18.0 * e, 0, 0)]
	p["KneeR"] = [Vector3(6 + 24.0 * e, 0, 0)]
	p["Hips"] = [Vector3.ZERO, Vector3(0, -0.06 * e, -0.06 * e)]
	return p


static func _knight_ride_block(t: float) -> Dictionary:
	var p := _merge(_knight_legs_ride(), _block_arms())
	p["Spine"] = [Vector3(4 + 1.0 * sin(t * TAU), 12, 0)]
	return p


## 馬上長槍：夾在腋下往前平舉（騎槍衝鋒），刺出時再往前送
static func _knight_ride_thrust(t: float) -> Dictionary:
	return _merge(_knight_legs_ride(), _keyed(_thrust_keys(10.0), t))


## 方盾舉盾：左前臂往前平舉、略往內收，讓高大的方盾直立、盾面朝前擋在身前，
## 身體微蹲、側身躲在盾後；右手武器收在盾的右側（長槍從盾邊往前伸）
static func _pavise_arms() -> Dictionary:
	return {
		"ShoulderL": [Vector3(-36, -26, -6)],
		"ElbowL": [Vector3(-60, 0, 0)],
		"HandL": [Vector3(0, 0, 0)],
		"ShoulderR": [Vector3(-34, 0, -12)],
		"ElbowR": [Vector3(-62, 0, 0)],
		"HandR": [Vector3(34, 0, 0)],
		"Spine": [Vector3(10, 16, 0)],
		"Head": [Vector3(2, -12, 0)],
	}


static func _knight_pavise_block(t: float) -> Dictionary:
	var p := _merge(_knight_legs_stand(), _pavise_arms())
	p["LegL"] = [Vector3(-20, 0, 6)]
	p["LegR"] = [Vector3(10, 0, -5)]
	p["KneeL"] = [Vector3(24, 0, 0)]
	p["KneeR"] = [Vector3(18, 0, 0)]
	p["Hips"] = [Vector3.ZERO, Vector3(0, -0.08 - 0.01 * sin(t * TAU), 0)]
	return p


static func _knight_walk_pavise_block(t: float) -> Dictionary:
	var p := _merge(_walk_legs(t), _pavise_arms())
	# 扛著大盾走：步子小、身體壓低
	var ph := t * TAU
	p["LegL"] = [Vector3(-22.0 * sin(ph) - 4, 0, 4)]
	p["LegR"] = [Vector3(22.0 * sin(ph) + 4, 0, -4)]
	p["Hips"] = [Vector3(0, 3.0 * sin(ph), 0), Vector3(0, 0.02 * cos(2.0 * ph) - 0.06, 0)]
	return p


## 騎槍平舉衝刺：上臂貼著身體、前臂往前，槍夾在右腋下放平往前（槍尖略低），
## 上身前傾壓在馬頸上方，左手拉韁繩；隨馬奔馳上下起伏
static func _knight_ride_couch(t: float) -> Dictionary:
	var ph := t * TAU
	var b := sin(ph)
	var p := _knight_legs_ride()
	p["Hips"] = [Vector3(0, 0, 0), Vector3(0, 0.015 * b, 0)]
	p["Spine"] = [Vector3(16 + 2.0 * b, -10, 0)]
	p["Head"] = [Vector3(-12 - 2.0 * b, 8, 0)]
	p["ShoulderR"] = [Vector3(-30, 10, -22)]
	p["ElbowR"] = [Vector3(-66, 0, 0)]
	p["HandR"] = [Vector3(86, 0, 0)]
	p["ShoulderL"] = [Vector3(-52, 0, 8)]
	p["ElbowL"] = [Vector3(-52, 0, 0)]
	p["HandL"] = [Vector3(0, 0, 0)]
	return p


# ---------------------------------------------------------------------------
# 馬
# ---------------------------------------------------------------------------
static func build_horse() -> Node3D:
	var root := Node3D.new()
	root.name = "Horse"
	var body := _joint(root, "Body", Vector3(0, 1.22, 0))
	_cap(body, "Barrel", 0.34, 1.6, Vector3(0, 0, -0.02), C_COAT, Vector3(90, 0, 0))
	_cap(body, "Chest", 0.33, 0.7, Vector3(0, 0.02, 0.52), C_COAT, Vector3(90, 0, 0))
	_cap(body, "Rump", 0.35, 0.7, Vector3(0, 0.03, -0.55), C_COAT, Vector3(90, 0, 0))
	# 鞍與鞍布
	_box(body, "SaddleCloth_Team", Vector3(0.66, 0.42, 0.56), Vector3(0, 0.06, 0.02), C_TEAM)
	_box(body, "SaddleClothTrim", Vector3(0.67, 0.05, 0.57), Vector3(0, -0.13, 0.02), C_GOLD)
	_box(body, "SaddleSeat", Vector3(0.40, 0.10, 0.46), Vector3(0, 0.32, 0.02), C_LEATHER)
	_box(body, "Pommel", Vector3(0.18, 0.12, 0.06), Vector3(0, 0.38, 0.24), C_LEATHER_DARK)
	_box(body, "Cantle", Vector3(0.30, 0.12, 0.06), Vector3(0, 0.38, -0.20), C_LEATHER_DARK)
	_marker(body, "Saddle", Vector3(0, 0.37, 0.0))

	var neck := _joint(body, "Neck", Vector3(0, 0.12, 0.68))
	neck.rotation_degrees = Vector3(38, 0, 0)
	_box(neck, "NeckMesh", Vector3(0.26, 0.80, 0.42), Vector3(0, 0.30, -0.02), C_COAT)
	_box(neck, "Mane", Vector3(0.08, 0.82, 0.10), Vector3(0, 0.32, -0.24), C_MANE)
	var head := _joint(neck, "HeadJ", Vector3(0, 0.66, 0.02))
	head.rotation_degrees = Vector3(62, 0, 0)
	_box(head, "HeadMesh", Vector3(0.24, 0.30, 0.44), Vector3(0, 0.0, 0.14), C_COAT)
	_box(head, "Muzzle", Vector3(0.20, 0.23, 0.24), Vector3(0, -0.02, 0.42), C_COAT_DARK)
	_box(head, "Bridle", Vector3(0.235, 0.04, 0.04), Vector3(0, 0.0, 0.34), C_LEATHER_DARK)
	_box(head, "EarL", Vector3(0.05, 0.12, 0.05), Vector3(0.07, 0.17, -0.02), C_COAT_DARK, Vector3(-15, 0, 10))
	_box(head, "EarR", Vector3(0.05, 0.12, 0.05), Vector3(-0.07, 0.17, -0.02), C_COAT_DARK, Vector3(-15, 0, -10))
	_box(head, "Forelock", Vector3(0.10, 0.06, 0.12), Vector3(0, 0.14, 0.06), C_MANE)

	var tail := _joint(body, "Tail", Vector3(0, 0.12, -0.86))
	tail.rotation_degrees = Vector3(-150, 0, 0)
	_box(tail, "TailMesh", Vector3(0.10, 0.62, 0.12), Vector3(0, 0.30, 0), C_MANE)

	for leg in [["FL", 0.17, 0.58], ["FR", -0.17, 0.58], ["HL", 0.17, -0.60], ["HR", -0.17, -0.60]]:
		var ln: String = leg[0]
		var hip := _joint(body, "Leg" + ln, Vector3(leg[1], -0.12, leg[2]))
		_cap(hip, "Upper" + ln, 0.095 if ln.begins_with("H") else 0.085, 0.50, Vector3(0, -0.20, 0), C_COAT)
		var knee := _joint(hip, "Knee" + ln, Vector3(0, -0.44, 0))
		_cyl(knee, "Lower" + ln, 0.05, 0.045, 0.46, Vector3(0, -0.22, 0), C_COAT_DARK)
		_box(knee, "Hoof" + ln, Vector3(0.11, 0.08, 0.13), Vector3(0, -0.47, 0.01), C_HOOF)

	_add_player(root, {
		"idle": [_horse_idle, 1.6, true],
		"trot": [_horse_trot, 0.7, true],
		"gallop": [_horse_gallop, 0.6, true],
		"death": [_horse_death, 0.9, false],
		"graze": [_horse_graze, 2.0, true],     # 空馬（騎士陣亡）安靜下來後低頭吃草
	})
	return root


# ---------------------------------------------------------------------------
# C 雪國的鹿（2026-12-19 Leo：雪鹿跟馴鹿要跟馬不一樣的造型）。
# 關節名稱、鞍的位置跟馬一樣，所以直接共用馬的動作（站、小跑、奔馳、倒地、吃草）與騎士合成；
# 整隻放在一個縮放過的 Rig 節點下（馴鹿小一號、雪鹿大一號），動作裡的位移也一起縮放。
#   馴鹿：灰褐毛、脖子下一圈米白長毛、腿短粗、寬蹄、往後彎再往前勾的大鹿角（前面有一支眉叉蓋在臉上）、白短尾
#   雪鹿：銀白毛、淡藍灰的腿、修長、高大分叉多的冰白鹿角（叉尖淡藍）、鞍布銀邊
# ---------------------------------------------------------------------------
const C_RD_COAT := Color(0.47, 0.41, 0.34)
const C_RD_DARK := Color(0.30, 0.25, 0.20)
const C_RD_RUFF := Color(0.88, 0.84, 0.74)
const C_RD_ANTLER := Color(0.70, 0.60, 0.44)
const C_SD_COAT := Color(0.88, 0.90, 0.93)
const C_SD_DARK := Color(0.64, 0.69, 0.77)
const C_SD_RUFF := Color(0.98, 0.98, 1.0)
const C_SD_ANTLER := Color(0.86, 0.91, 0.96)
const C_SD_TIP := Color(0.55, 0.80, 1.0)
const C_SILVER := Color(0.80, 0.83, 0.88)


## 兩點之間的圓柱（鹿角用）
static func _seg(parent: Node3D, n: String, a: Vector3, b: Vector3, r0: float, r1: float, c: Color) -> MeshInstance3D:
	var d := b - a
	var mi := _cyl(parent, n, r1, r0, d.length(), (a + b) * 0.5, c, Vector3.ZERO, 6)
	mi.quaternion = Quaternion(Vector3.UP, d.normalized())
	return mi


## 一邊的鹿角（x 正負決定左右）：pts = 主幹各點，tines = [[從主幹第幾點, 終點], ...]；座標是「身體方向」（+Y 上、+Z 前）
static func _antler(root: Node3D, side: float, pts: Array, tines: Array, r: float, c: Color, tip: Color) -> void:
	var sx := Vector3(side, 1, 1)
	for k in pts.size() - 1:
		var last := k == pts.size() - 2
		_seg(root, "Antler%d_%d" % [int(side), k], pts[k] * sx, pts[k + 1] * sx, r * (1.0 - 0.18 * k), r * (1.0 - 0.18 * (k + 1)), tip if last else c)
	for k in tines.size():
		var t: Array = tines[k]
		var a: Vector3 = pts[t[0]] * sx
		var b: Vector3 = (t[1] as Vector3) * sx
		var mid := a.lerp(b, 0.6)
		_seg(root, "Tine%d_%d" % [int(side), k], a, mid, r * 0.62, r * 0.5, c)
		_seg(root, "TineTip%d_%d" % [int(side), k], mid, b, r * 0.5, r * 0.3, tip)


static func build_deer(snow: bool) -> Node3D:
	var coat := C_SD_COAT if snow else C_RD_COAT
	var dark := C_SD_DARK if snow else C_RD_DARK
	var ruff := C_SD_RUFF if snow else C_RD_RUFF
	var antler := C_SD_ANTLER if snow else C_RD_ANTLER
	var tip := C_SD_TIP if snow else antler
	var trim := C_SILVER if snow else C_RD_RUFF
	var root := Node3D.new()
	root.name = "SnowDeer" if snow else "Reindeer"
	var rig := _joint(root, "Rig", Vector3.ZERO)
	rig.scale = Vector3.ONE * (1.06 if snow else 0.86)
	var body := _joint(rig, "Body", Vector3(0, 1.22, 0))
	var bw := 0.31 if snow else 0.36           # 雪鹿身形修長、馴鹿圓胖
	_cap(body, "Barrel", bw, 1.5, Vector3(0, 0, -0.02), coat, Vector3(90, 0, 0))
	_cap(body, "Chest", bw + 0.01, 0.66, Vector3(0, 0.03, 0.50), coat, Vector3(90, 0, 0))
	_cap(body, "Rump", bw, 0.64, Vector3(0, 0.04, -0.52), coat, Vector3(90, 0, 0))
	_box(body, "Belly", Vector3(bw * 1.4, 0.10, 0.9), Vector3(0, -bw + 0.04, 0.0), ruff)
	_sphere(body, "RumpPatch", 0.20, Vector3(0, 0.06, -0.78), ruff)
	# 鞍與鞍布：馴鹿是毛皮滾邊、雪鹿是銀邊
	_box(body, "SaddleCloth_Team", Vector3(bw * 2 - 0.02, 0.42, 0.54), Vector3(0, 0.06, 0.02), C_TEAM)
	_box(body, "SaddleClothTrim", Vector3(bw * 2 - 0.01, 0.07 if not snow else 0.05, 0.55), Vector3(0, -0.13, 0.02), trim)
	_box(body, "SaddleSeat", Vector3(0.40, 0.10, 0.46), Vector3(0, 0.32, 0.02), C_LEATHER)
	_box(body, "Pommel", Vector3(0.18, 0.12, 0.06), Vector3(0, 0.38, 0.24), C_LEATHER_DARK)
	_box(body, "Cantle", Vector3(0.30, 0.12, 0.06), Vector3(0, 0.38, -0.20), C_LEATHER_DARK)
	if not snow:
		_box(body, "SaddleFur", Vector3(0.46, 0.06, 0.20), Vector3(0, 0.36, -0.30), C_RD_RUFF)    # 鞍後捲起的毛毯
	_marker(body, "Saddle", Vector3(0, 0.37, 0.0))

	var neck := _joint(body, "Neck", Vector3(0, 0.12, 0.66))
	neck.rotation_degrees = Vector3(38, 0, 0)
	var nl := 0.74 if snow else 0.66
	_box(neck, "NeckMesh", Vector3(0.22 if snow else 0.28, nl, 0.36 if snow else 0.42), Vector3(0, nl * 0.4, -0.02), coat)
	# 脖子下的長毛：馴鹿一大圈垂到胸前，雪鹿細細一條
	if snow:
		_box(neck, "Ruff", Vector3(0.20, nl * 0.7, 0.10), Vector3(0, nl * 0.3, 0.17), ruff)
	else:
		_box(neck, "Ruff", Vector3(0.34, nl * 0.85, 0.20), Vector3(0, nl * 0.3, 0.20), ruff)
		_box(neck, "RuffHang", Vector3(0.26, 0.22, 0.14), Vector3(0, -0.02, 0.30), ruff, Vector3(20, 0, 0))
	var head := _joint(neck, "HeadJ", Vector3(0, nl * 0.85, 0.02))
	head.rotation_degrees = Vector3(62, 0, 0)
	# 鹿臉比馬短、鼻頭圓；馴鹿鼻子寬厚
	_box(head, "HeadMesh", Vector3(0.22, 0.28, 0.36), Vector3(0, 0.0, 0.10), coat)
	_box(head, "Muzzle", Vector3(0.20 if not snow else 0.16, 0.22, 0.20), Vector3(0, 0.0, 0.32), dark)
	_box(head, "Nose", Vector3(0.12, 0.08, 0.06), Vector3(0, 0.07, 0.42), C_HOOF)
	_box(head, "Bridle", Vector3(0.235, 0.04, 0.04), Vector3(0, 0.0, 0.28), C_LEATHER_DARK)
	# 耳朵往兩側張開（馬是往上豎）
	_box(head, "EarL", Vector3(0.16, 0.06, 0.06), Vector3(0.16, 0.06, -0.04), coat, Vector3(0, 0, 25))
	_box(head, "EarR", Vector3(0.16, 0.06, 0.06), Vector3(-0.16, 0.06, -0.04), coat, Vector3(0, 0, -25))
	# 鹿角：底座抵銷頭的靜止傾角，之後用「身體方向」擺（+Y 上、+Z 前），動作時跟著頭動
	var ar := _joint(head, "AntlerRoot", Vector3(0, 0.02, -0.08))
	ar.rotation_degrees = Vector3(-100, 0, 0)
	if snow:
		# 雪鹿：高大的冠狀角，往上往外張，分叉多
		var pts := [Vector3(0.07, 0, 0), Vector3(0.20, 0.26, -0.06), Vector3(0.34, 0.52, -0.10), Vector3(0.46, 0.76, -0.02), Vector3(0.52, 0.92, 0.12)]
		var tines := [[1, Vector3(0.16, 0.36, 0.20)], [2, Vector3(0.26, 0.70, 0.12)], [2, Vector3(0.56, 0.62, -0.24)],
			[3, Vector3(0.34, 0.96, -0.04)], [3, Vector3(0.66, 0.88, -0.10)]]
		_antler(ar, 1.0, pts, tines, 0.040, antler, tip)
		_antler(ar, -1.0, pts, tines, 0.040, antler, tip)
	else:
		# 馴鹿：往後彎再往前勾的弧形大角，上端開叉；左邊多一支往前蓋在臉上的扁平眉叉
		var pts := [Vector3(0.06, 0, 0), Vector3(0.16, 0.22, -0.16), Vector3(0.26, 0.50, -0.20), Vector3(0.30, 0.74, -0.06), Vector3(0.24, 0.88, 0.12)]
		var tines := [[2, Vector3(0.20, 0.56, 0.06)], [3, Vector3(0.40, 0.92, -0.04)], [3, Vector3(0.18, 0.92, 0.02)]]
		_antler(ar, 1.0, pts, tines, 0.042, antler, antler)
		_antler(ar, -1.0, pts, tines, 0.042, antler, antler)
		_seg(ar, "BrowTine", Vector3(0.06, 0.04, 0.0), Vector3(0.04, 0.16, 0.18), 0.03, 0.025, antler)
		_box(ar, "BrowShovel", Vector3(0.05, 0.14, 0.12), Vector3(0.03, 0.14, 0.24), antler, Vector3(30, 0, 0))

	# 尾巴：鹿是白色短尾
	var tail := _joint(body, "Tail", Vector3(0, 0.16, -0.84))
	tail.rotation_degrees = Vector3(-150, 0, 0)
	_box(tail, "TailMesh", Vector3(0.12, 0.18, 0.08), Vector3(0, 0.08, 0), ruff)

	# 腿：馴鹿短粗、寬蹄、蹄上有一圈毛；雪鹿細長
	var up_r := 0.075 if snow else 0.095
	var lo_r := 0.036 if snow else 0.052
	for leg in [["FL", 0.15, 0.56], ["FR", -0.15, 0.56], ["HL", 0.15, -0.58], ["HR", -0.15, -0.58]]:
		var ln: String = leg[0]
		var hip := _joint(body, "Leg" + ln, Vector3(leg[1], -0.12, leg[2]))
		_cap(hip, "Upper" + ln, up_r + (0.01 if ln.begins_with("H") else 0.0), 0.50, Vector3(0, -0.20, 0), coat)
		var knee := _joint(hip, "Knee" + ln, Vector3(0, -0.44, 0))
		_cyl(knee, "Lower" + ln, lo_r, lo_r * 0.85, 0.46, Vector3(0, -0.22, 0), dark)
		if snow:
			_box(knee, "Hoof" + ln, Vector3(0.08, 0.07, 0.10), Vector3(0, -0.47, 0.02), C_STEEL_DARK)
		else:
			_box(knee, "Fetlock" + ln, Vector3(0.13, 0.08, 0.13), Vector3(0, -0.38, 0.0), C_RD_RUFF)
			_box(knee, "Hoof" + ln, Vector3(0.15, 0.07, 0.16), Vector3(0, -0.47, 0.02), C_HOOF)

	_add_player(root, {
		"idle": [_horse_idle, 1.6, true],
		"trot": [_horse_trot, 0.7, true],
		"gallop": [_horse_gallop, 0.6, true],
		"death": [_horse_death, 0.9, false],
		"graze": [_horse_graze, 2.0, true],
	})
	return root


static func _horse_legs(fl: float, fr: float, hl: float, hr: float, amp: float, bend: float) -> Dictionary:
	var out := {}
	var phases := {"FL": fl, "FR": fr, "HL": hl, "HR": hr}
	for ln in phases:
		var ph: float = phases[ln] * TAU
		var swing := amp * sin(ph)
		var lift := maxf(0.0, cos(ph))
		out["Leg" + ln] = [Vector3(-swing, 0, 0)]
		if ln.begins_with("F"):
			out["Knee" + ln] = [Vector3(bend * 1.3 * lift, 0, 0)]       # 前膝往後折
		else:
			out["Knee" + ln] = [Vector3(-bend * lift + 6.0, 0, 0)]      # 後腳飛節往前折
	return out


static func _horse_idle(t: float) -> Dictionary:
	var b := sin(t * TAU)
	var p := _horse_legs(0, 0, 0, 0, 0, 0)
	p["Body"] = [Vector3.ZERO, Vector3(0, -0.01 * (0.5 + 0.5 * b), 0)]
	p["Neck"] = [Vector3(38 + 3.0 * b, 0, 0)]
	p["HeadJ"] = [Vector3(62, 0, 0)]
	p["Tail"] = [Vector3(-150, 6.0 * b, 0)]
	return p


static func _horse_trot(t: float) -> Dictionary:
	var p := _horse_legs(t, t + 0.5, t + 0.5, t, 30.0, 44.0)
	p["Body"] = [Vector3.ZERO, Vector3(0, 0.035 * cos(2.0 * t * TAU), 0)]
	p["Neck"] = [Vector3(40 + 3.0 * cos(2.0 * t * TAU), 0, 0)]
	p["HeadJ"] = [Vector3(60, 0, 0)]
	p["Tail"] = [Vector3(-145, 0, 0)]
	return p


static func _horse_gallop(t: float) -> Dictionary:
	# 旋轉式襲步：四蹄依序落地，身體每步前後擺一次
	var p := _horse_legs(t, t + 0.12, t + 0.5, t + 0.62, 50.0, 64.0)
	var ph := t * TAU
	p["Body"] = [Vector3(5.0 * sin(ph), 0, 0), Vector3(0, 0.07 * sin(ph + 0.6), 0)]
	p["Neck"] = [Vector3(48 - 8.0 * sin(ph), 0, 0)]
	p["HeadJ"] = [Vector3(52, 0, 0)]
	p["Tail"] = [Vector3(-120 + 8.0 * sin(ph), 0, 0)]
	return p


## 低頭吃草：脖子往下垂、頭貼近地面，尾巴慢慢甩（空馬安靜下來時）
static func _horse_graze(t: float) -> Dictionary:
	var b := sin(t * TAU)
	var p := _horse_legs(0, 0, 0, 0, 0, 0)
	p["LegFL"] = [Vector3(-6, 0, 0)]
	p["Body"] = [Vector3(4, 0, 0), Vector3(0, -0.02, 0)]
	p["Neck"] = [Vector3(112 + 3.0 * b, 0, 0)]
	p["HeadJ"] = [Vector3(30 - 4.0 * b, 0, 0)]
	p["Tail"] = [Vector3(-150, 12.0 * b, 0)]
	return p


## 馬倒下：前腳先跪、身體往前栽，接著往側面翻倒躺平，四腳伸出、脖子貼地
static func _horse_death(t: float) -> Dictionary:
	var legs0 := _horse_legs(0, 0, 0, 0, 0, 0)
	var k0 := _merge(legs0, {
		"Body": [Vector3.ZERO, Vector3.ZERO], "Neck": [Vector3(38, 0, 0)], "HeadJ": [Vector3(62, 0, 0)],
		"Tail": [Vector3(-150, 0, 0)]})
	var k1 := {
		"Body": [Vector3(16, 0, 4), Vector3(0, -0.30, 0)], "Neck": [Vector3(58, 0, 0)], "HeadJ": [Vector3(48, 0, 0)],
		"Tail": [Vector3(-160, 0, 0)],
		"LegFL": [Vector3(-8, 0, 0)], "KneeFL": [Vector3(118, 0, 0)],
		"LegFR": [Vector3(-14, 0, 0)], "KneeFR": [Vector3(112, 0, 0)],
		"LegHL": [Vector3(8, 0, 0)], "KneeHL": [Vector3(-18, 0, 0)],
		"LegHR": [Vector3(10, 0, 0)], "KneeHR": [Vector3(-14, 0, 0)]}
	var k2 := {
		"Body": [Vector3(8, 0, 58), Vector3(0, -0.62, 0)], "Neck": [Vector3(72, 0, 0)], "HeadJ": [Vector3(34, 0, 0)],
		"Tail": [Vector3(-170, 0, 0)],
		"LegFL": [Vector3(-20, 0, 0)], "KneeFL": [Vector3(70, 0, 0)],
		"LegFR": [Vector3(-12, 0, 0)], "KneeFR": [Vector3(80, 0, 0)],
		"LegHL": [Vector3(18, 0, 0)], "KneeHL": [Vector3(-20, 0, 0)],
		"LegHR": [Vector3(8, 0, 0)], "KneeHR": [Vector3(-26, 0, 0)]}
	var k3 := {
		"Body": [Vector3(0, 0, 84), Vector3(0, -0.84, 0)], "Neck": [Vector3(84, 0, 0)], "HeadJ": [Vector3(18, 0, 0)],
		"Tail": [Vector3(-176, 0, 0)],
		"LegFL": [Vector3(-28, 0, 0)], "KneeFL": [Vector3(26, 0, 0)],
		"LegFR": [Vector3(-8, 0, 0)], "KneeFR": [Vector3(48, 0, 0)],
		"LegHL": [Vector3(22, 0, 0)], "KneeHL": [Vector3(-12, 0, 0)],
		"LegHR": [Vector3(6, 0, 0)], "KneeHR": [Vector3(-30, 0, 0)]}
	return _keyed([[0.0, k0], [0.3, k1], [0.65, k2], [1.0, k3]], t)


# ---------------------------------------------------------------------------
# 第六輪：指揮官技能動作
# ---------------------------------------------------------------------------
## 戰吼上半身：右手把武器高舉過頭、左右揮動兩次，左手握拳，胸口挺起、頭往上仰
## ride：騎馬時身體動作小一點（不往後仰太多）
static func _warcry_keys(ride: bool) -> Array:
	var lean := -4.0 if ride else -9.0
	var k := func(sh_z: float, sp_z: float, raise: float) -> Dictionary:
		var r := raise
		return {
			"Spine": [Vector3(lean * r, 0, sp_z)],
			"Head": [Vector3(-20.0 * r, 0, -sp_z * 0.5)],
			"ShoulderR": [Vector3(lerpf(-12, -162, r), 0, lerpf(-6, sh_z, r))],
			"ElbowR": [Vector3(lerpf(-48, -12, r), 0, 0)],
			"HandR": [Vector3(lerpf(10, 90, r), 0, 0)],
			"ShoulderL": [Vector3(lerpf(-28, -46, r), 0, lerpf(10, 46, r))],
			"ElbowL": [Vector3(lerpf(-62, -100, r), 0, 0)],
			"HandL": [Vector3.ZERO],
		}
	return [
		[0.0, k.call(-6, 0, 0.0)],
		[0.18, k.call(-10, 0, 1.0)],
		[0.34, k.call(-34, 6, 1.0)],      # 往外揮
		[0.50, k.call(14, -5, 1.0)],      # 往頭頂內側揮
		[0.66, k.call(-34, 6, 1.0)],
		[0.82, k.call(-8, 0, 1.0)],
		[1.0, k.call(-6, 0, 0.35)],       # 收回一半（遊戲裡接回平常的架勢）
	]


static func _knight_warcry(t: float) -> Dictionary:
	var legs := _knight_legs_stand()
	legs["LegL"] = [Vector3(-10, 0, 6)]
	legs["LegR"] = [Vector3(8, 0, -6)]
	legs["Hips"] = [Vector3.ZERO, Vector3(0, -0.02, 0)]
	return _merge(legs, _keyed(_warcry_keys(false), t))


## 邊走邊喊：下半身走 1.5 步（走路循環 0.8 秒、戰吼 1.2 秒）
static func _knight_walk_warcry(t: float) -> Dictionary:
	return _merge(_walk_legs(fmod(t * 1.5, 1.0)), _keyed(_warcry_keys(false), t))


static func _knight_ride_warcry(t: float) -> Dictionary:
	return _merge(_knight_legs_ride(), _keyed(_warcry_keys(true), t))


## 猛擊上半身（2026-12-13 改成橫掃，Leo：比砸地明顯）：一開始武器已經往右後方拉滿、身體扭到底（技能按下後停在這格 SLAM_RAISE 秒），
## 接著手臂伸直、武器與肩同高，從右往左大幅橫掃過正前方（32% 掃到正前方＝結算），掃到左後方停一下再收回。
## 比一般揮砍（_swing_keys）掃得更大、身體扭轉更多、手臂伸得更直。ride：左手留在韁繩、身體扭轉小一點
static func _slam_keys(ride: bool = false) -> Array:
	var tw := 0.75 if ride else 1.0
	var k := func(sp_y: float, sp_x: float, sh_x: float, sh_y: float, el: float, hand: float, head_y: float) -> Dictionary:
		var d := {
			"Spine": [Vector3(sp_x, sp_y * tw, 0)],
			"Head": [Vector3(-4, -sp_y * tw * 0.45 + head_y, 0)],
			"ShoulderR": [Vector3(sh_x, sh_y, -8)],
			"ElbowR": [Vector3(el, 0, 0)],
			"HandR": [Vector3(hand, 0, 0)],
			"HandL": [Vector3.ZERO],
		}
		if ride:
			d["ShoulderL"] = [Vector3(-35, 0, 14)]
			d["ElbowL"] = [Vector3(-70, 0, 0)]
		else:
			# 左手張開往反方向平衡（掃出去時甩到身後）
			d["ShoulderL"] = [Vector3(-40, 0, lerpf(18, 62, clampf((sp_y + 60.0) / 120.0, 0.0, 1.0)))]
			d["ElbowL"] = [Vector3(-40, 0, 0)]
		return d
	return [
		[0.0, k.call(-58, 6, -86, -112, -26, 76, 0)],     # 往右後方拉滿、刀身放平（蓄勢）
		[0.14, k.call(-40, 10, -90, -82, -22, 82, 0)],    # 開始掃，手臂伸直
		[0.32, k.call(8, 14, -88, -6, -2, 92, 0)],        # 掃過正前方（結算）
		[0.48, k.call(58, 12, -86, 92, -4, 90, 6)],       # 掃到左邊
		[0.64, k.call(66, 10, -84, 112, -10, 86, 6)],     # 停在左後方
		[1.0, k.call(14, 4, -40, 20, -44, 30, 0)],        # 收回架勢
	]


## 下半身：右腳往前跨一步、膝蓋壓低，掃完再站回來
static func _slam_legs(t: float) -> Dictionary:
	var e := clampf(t / 0.32, 0.0, 1.0) * (1.0 - smoothstep(0.64, 1.0, t))
	var legs := _knight_legs_stand()
	legs["LegL"] = [Vector3(-10 - 18.0 * e, 0, 6 + 6.0 * e)]
	legs["LegR"] = [Vector3(8 + 16.0 * e, 0, -6 - 8.0 * e)]
	legs["KneeL"] = [Vector3(8 + 30.0 * e, 0, 0)]
	legs["KneeR"] = [Vector3(8 + 26.0 * e, 0, 0)]
	legs["Hips"] = [Vector3.ZERO, Vector3(0, -0.03 - 0.10 * e, 0)]
	return legs


static func _knight_slam(t: float) -> Dictionary:
	return _merge(_slam_legs(t), _keyed(_slam_keys(), t))


static func _knight_walk_slam(t: float) -> Dictionary:
	return _merge(_walk_legs(fmod(t * 0.75, 1.0)), _keyed(_slam_keys(), t))


## 馬上猛擊：同樣從右後方往左橫掃過馬頭前方，左手留在韁繩
static func _knight_ride_slam(t: float) -> Dictionary:
	return _merge(_knight_legs_ride(), _keyed(_slam_keys(true), t))


# ---------------------------------------------------------------------------
# 第四輪：雙手武器與弓
# ---------------------------------------------------------------------------
## 雙手揮砍：跟單手揮砍同一條軌跡，但身體扭得更多、左手跟著握在柄上
static func _heavy_keys(side: float, low: float) -> Array:
	var keys := _swing_keys(side, low)
	var out := []
	for k in keys:
		var d: Dictionary = (k[1] as Dictionary).duplicate()
		var sp: Vector3 = d["Spine"][0]
		d["Spine"] = [Vector3(sp.x + 6, sp.y * 1.35, 0)]
		var sh: Vector3 = d["ShoulderR"][0]
		var el: Vector3 = d["ElbowR"][0]
		d["ShoulderL"] = [Vector3(sh.x + 4, sh.y + 18.0 * side, -30)]
		d["ElbowL"] = [Vector3(el.x - 12, 0, 0)]
		d["HandL"] = [Vector3(20, 0, 0)]
		out.append([k[0], d])
	return out


static func _heavy_legs() -> Dictionary:
	var legs := _knight_legs_stand()
	legs["LegL"] = [Vector3(-24, 0, 6)]
	legs["LegR"] = [Vector3(16, 0, -6)]
	legs["KneeL"] = [Vector3(20, 0, 0)]
	legs["KneeR"] = [Vector3(14, 0, 0)]
	legs["Hips"] = [Vector3(0, 0, 0), Vector3(0, -0.07, 0)]
	return legs


static func _knight_heavy_a(t: float) -> Dictionary:
	return _merge(_heavy_legs(), _keyed(_heavy_keys(1.0, 0.0), t))


static func _knight_heavy_b(t: float) -> Dictionary:
	return _merge(_heavy_legs(), _keyed(_heavy_keys(-1.0, 0.0), t))


static func _knight_walk_heavy_a(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _keyed(_heavy_keys(1.0, 0.0), t))


static func _knight_walk_heavy_b(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _keyed(_heavy_keys(-1.0, 0.0), t))


## 蓄力姿勢取在揮擊動作的「舉起結束」點（和遊戲裡 WINDUP 結束時的動畫進度一致）
const READY_T := 1.0 / 3.0
const THRUST_READY_T := 0.4


static func _knight_walk_attack_ready_a(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _keyed(_swing_keys(1.0, 0.0), READY_T))


static func _knight_walk_attack_ready_b(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _keyed(_swing_keys(-1.0, 0.0), READY_T))


static func _knight_walk_heavy_ready_a(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _keyed(_heavy_keys(1.0, 0.0), READY_T))


static func _knight_walk_heavy_ready_b(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _keyed(_heavy_keys(-1.0, 0.0), READY_T))


static func _knight_walk_thrust_ready(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _keyed(_thrust_keys(0.0), THRUST_READY_T))


static func _knight_ride_heavy_a(t: float) -> Dictionary:
	return _merge(_knight_legs_ride(), _keyed(_heavy_keys(1.0, 22.0), t))


static func _knight_ride_heavy_b(t: float) -> Dictionary:
	return _merge(_knight_legs_ride(), _keyed(_heavy_keys(-1.0, 22.0), t))


## 用武器格擋：雙手把武器斜舉在身前
static func _parry_arms() -> Dictionary:
	return {
		"ShoulderR": [Vector3(-70, 25, -6)],
		"ElbowR": [Vector3(-55, 0, 0)],
		"HandR": [Vector3(35, 0, 55)],
		"ShoulderL": [Vector3(-66, 40, -30)],
		"ElbowL": [Vector3(-60, 0, 0)],
		"HandL": [Vector3(20, 0, 0)],
		"Spine": [Vector3(6, 6, 0)],
		"Head": [Vector3(4, -4, 0)],
	}


static func _knight_parry(t: float) -> Dictionary:
	var p := _merge(_knight_legs_stand(), _parry_arms())
	p["LegL"] = [Vector3(-14, 0, 5)]
	p["KneeL"] = [Vector3(14, 0, 0)]
	p["KneeR"] = [Vector3(12, 0, 0)]
	p["Hips"] = [Vector3.ZERO, Vector3(0, -0.05 - 0.01 * sin(t * TAU), 0)]
	return p


static func _knight_walk_parry(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _parry_arms())


static func _knight_ride_parry(t: float) -> Dictionary:
	var p := _merge(_knight_legs_ride(), _parry_arms())
	p["Spine"] = [Vector3(4 + 1.0 * sin(t * TAU), 6, 0)]
	return p


## 弓的姿勢：draw = 0（弓放低）→ 1（拉滿）。身體側轉，左手平伸持弓，右手把弦拉到下巴
static func _bow_pose(draw: float, release := 0.0) -> Dictionary:
	var ready := _knight_arms_ready()
	var aim := {
		"Spine": [Vector3(2, -38, 0)],
		"Head": [Vector3(0, 34, 0)],
		"ShoulderL": [Vector3(-86, 38, 0)],
		"ElbowL": [Vector3(-4, 0, 0)],
		"HandL": [Vector3(0, 0, 0)],
		"ShoulderR": [Vector3(-84, 70, -10)],
		"ElbowR": [Vector3(-140, 0, 0)],
		"HandR": [Vector3(0, 0, 0)],
	}
	var nock := aim.duplicate()
	nock["ShoulderR"] = [Vector3(-80, 40, -10)]
	nock["ElbowR"] = [Vector3(-60, 0, 0)]
	var p: Dictionary
	if draw < 0.5:
		p = _keyed([[0.0, ready], [1.0, nock]], draw * 2.0)
	else:
		p = _keyed([[0.0, nock], [1.0, aim]], (draw - 0.5) * 2.0)
	if release > 0.0:
		# 放箭：右手往後彈開
		var r := sin(minf(release / 0.3, 1.0) * PI * 0.5)
		p["ShoulderR"] = [Vector3(-84, 70 + 25.0 * r, -10 - 20.0 * r)]
		p["ElbowR"] = [Vector3(-140 + 60.0 * r, 0, 0)]
	return p


static func _knight_bow_draw(t: float) -> Dictionary:
	return _merge(_knight_legs_stand(), _bow_pose(t))


static func _knight_bow_release(t: float) -> Dictionary:
	return _merge(_knight_legs_stand(), _bow_pose(1.0, t))


## 士兵弓兵一次射擊：前 2/3 拉弓、放箭、收回
static func _knight_bow_shoot(t: float) -> Dictionary:
	if t < 0.66:
		return _merge(_knight_legs_stand(), _bow_pose(t / 0.66))
	return _merge(_knight_legs_stand(), _bow_pose(1.0, (t - 0.66) / 0.34))


static func _knight_walk_bow(t: float) -> Dictionary:
	return _merge(_walk_legs(t), _bow_pose(1.0))


static func _knight_ride_bow(t: float) -> Dictionary:
	var p := _merge(_knight_legs_ride(), _bow_pose(1.0))
	p["Spine"] = [Vector3(2 + 1.0 * sin(t * TAU), -38, 0)]
	return p


# ---------------------------------------------------------------------------
# 第九輪（2026-12-13）：弩與投矛
# ---------------------------------------------------------------------------
## 弩的姿勢：aim 舉弩抵肩瞄準；low 弩頭朝下、彎腰踩住；crank 轉絞盤（雙手在弩身上端來回）
static func _xbow_aim() -> Dictionary:
	return {
		"Spine": [Vector3(4, -12, 0)],
		"Head": [Vector3(4, 10, 0)],
		"ShoulderR": [Vector3(-62, 18, -8)],
		"ElbowR": [Vector3(-78, 0, 0)],
		"HandR": [Vector3(140, 0, 0)],
		"ShoulderL": [Vector3(-82, -26, 8)],
		"ElbowL": [Vector3(-22, 0, 0)],
		"HandL": [Vector3(0, 0, 0)],
	}


static func _xbow_low(crank: float) -> Dictionary:
	return {
		"Spine": [Vector3(30, 0, 0)],
		"Head": [Vector3(-14, 0, 0)],
		"ShoulderR": [Vector3(-34 - 14 * crank, 6, -6)],
		"ElbowR": [Vector3(-40 - 22 * crank, 0, 0)],
		"HandR": [Vector3(144, 0, 0)],
		"ShoulderL": [Vector3(-48 + 10 * crank, -10, 8)],
		"ElbowL": [Vector3(-70 + 18 * crank, 0, 0)],
		"HandL": [Vector3(0, 0, 0)],
	}


## 2026-12-13 第五輪（Leo：弩要有裝填動作）：射出那一刻就是第 0 幀（後座），之後整段都在裝填——
## 弩頭朝下踩住、絞盤轉三圈，最後舉回瞄準。士兵播放時間 = 配置的 shot_anim（約等於上弦間隔，熟練度高就短）
static func _xbow_keys() -> Array:
	var aim := _xbow_aim()
	var recoil := aim.duplicate()
	recoil["ShoulderR"] = [Vector3(-70, 18, -8)]
	recoil["Spine"] = [Vector3(-4, -12, 0)]
	return [
		[0.0, recoil], [0.13, _xbow_low(0.0)], [0.27, _xbow_low(1.0)], [0.41, _xbow_low(0.0)],
		[0.56, _xbow_low(1.0)], [0.70, _xbow_low(0.0)], [0.84, _xbow_low(1.0)], [1.0, aim],
	]


static func _knight_xbow_shoot(t: float) -> Dictionary:
	var legs := _knight_legs_stand()
	if t > 0.08 and t < 0.92:
		# 上弦時一腳往前踩住弩頭的腳鐙
		legs["LegL"] = [Vector3(-30, 0, 4)]
		legs["KneeL"] = [Vector3(40, 0, 0)]
		legs["Hips"] = [Vector3(0, 0, 0), Vector3(0, -0.06, 0)]
	return _merge(legs, _keyed(_xbow_keys(), t))


## 投矛：投矛舉過肩、往後拉，往前擲出，收手
static func _throw_keys() -> Array:
	var k := func(spine_x: float, spine_y: float, sh_x: float, sh_y: float, el: float, hand: float, l_x: float) -> Dictionary:
		return {
			"Spine": [Vector3(spine_x, spine_y, 0)],
			"ShoulderR": [Vector3(sh_x, sh_y, -10)],
			"ElbowR": [Vector3(el, 0, 0)],
			"HandR": [Vector3(hand, 0, 0)],
			"ShoulderL": [Vector3(l_x, -10, 12)],
			"ElbowL": [Vector3(-30, 0, 0)],
			"Head": [Vector3(0, -spine_y * 0.6, 0)],
		}
	return [
		[0.0, k.call(0, 0, -40, 0, -60, 100, -35)],
		[0.35, k.call(-10, -30, -165, 20, -70, 225, -85)],     # 舉過肩往後拉，左手指向目標
		[0.6, k.call(14, 12, -110, 0, -15, 125, -50)],       # 擲出
		[0.8, k.call(22, 18, -55, -10, -10, 75, -30)],
		[1.0, k.call(6, 0, -40, 0, -60, 100, -35)],
	]


static func _knight_throw(t: float) -> Dictionary:
	var legs := _knight_legs_stand()
	legs["LegL"] = [Vector3(-22, 0, 4)]
	legs["LegR"] = [Vector3(14, 0, -4)]
	legs["KneeL"] = [Vector3(16, 0, 0)]
	return _merge(legs, _keyed(_throw_keys(), t))
