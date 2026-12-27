class_name MountRigs
extends RefCounted
## 新美術的坐騎（戰馬、馴鹿、雪鹿），2026-12-23 依真實比例重做：頭頸加長、腿加粗、胸與後臀有分量、布幔貼著身體。
##
## 關節名稱跟 ProceduralRigs.build_horse 相同（Body、Neck、HeadJ、LegFL、KneeFL…、Saddle）。
## 站、小跑、奔馳是用「蹄子踩在地上哪裡」反算腿的角度（_leg），所以著地的蹄不會浮空也不會滑；
## 倒地沿用原本的動作。要調體型改 KINDS，單位公尺。

const COAT := Color(0.45, 0.27, 0.16)
const COAT_D := Color(0.27, 0.16, 0.11)
const B_COAT := Color(0.20, 0.13, 0.10)      # 承胤重騎兵的馬：深棗色
const B_COAT_D := Color(0.12, 0.085, 0.075)
const DUN := Color(0.52, 0.41, 0.27)         # A 國民兵騎手的馬：土黃
const DUN_D := Color(0.24, 0.17, 0.11)
const DAPPLE := Color(0.55, 0.54, 0.52)      # A 國輕騎兵的馬：灰白
const DAPPLE_D := Color(0.30, 0.29, 0.29)
const B_PONY := Color(0.40, 0.33, 0.25)      # B 國徵召騎手的馬：灰褐
const B_PONY_D := Color(0.17, 0.13, 0.10)
const C_PONY := Color(0.47, 0.41, 0.33)      # C 國輕騎兵的馬：淺灰褐
const C_PONY_D := Color(0.21, 0.17, 0.14)
const C_BAY := Color(0.33, 0.23, 0.17)       # C 國騎兵的馬：褐
const C_BAY_D := Color(0.18, 0.13, 0.11)
const C_WHITE := Color(0.62, 0.62, 0.61)     # C 國貴族騎士的馬：白
const D_PONY := Color(0.27, 0.22, 0.18)      # D 國部族騎手的馬：黑褐
const D_PONY_D := Color(0.12, 0.10, 0.09)
const D_CHESTNUT := Color(0.44, 0.22, 0.11)  # D 國輕騎兵的馬：紅栗色
const D_CHESTNUT_D := Color(0.50, 0.38, 0.22)
const D_DUN := Color(0.36, 0.32, 0.27)       # D 國山貓騎士的馬：灰褐
const E_GREY := Color(0.33, 0.33, 0.35)      # E 國輕騎兵的馬：鐵灰
const E_GREY_D := Color(0.16, 0.16, 0.18)
const E_BLACK_L := Color(0.16, 0.155, 0.165)  # E 國騎兵、騎士的馬：黑
const E_BLACK := Color(0.10, 0.10, 0.11)     # E 國最高兩階的馬：純黑
const A_COAT := Color(0.30, 0.28, 0.27)      # A 國重裝騎士的馬：深灰
const A_COAT_D := Color(0.17, 0.16, 0.16)
const C := preload("res://tools/art_sample/sample_rigs.gd")

## 身體中心離地高度（縮放前）。鞍的位置要跟騎士的坐姿對得上，不要改
const BODY_Y := 1.22
const HIP_Y := -0.22             # 腿根在身體中心下方多少
const L_UP := 0.46               # 腿上半截
const L_LO := 0.57               # 腿下半截（到蹄底）

## scale 整隻大小；neck/neck_len 脖子前傾角與長度；head 臉朝下的角度（0 = 水平往前）；head_s 頭的大小；
## w/h 身體粗細倍率；leg 腿的粗細倍率
const KINDS := {
	"horse": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_b_elite": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},    # 體型同一般戰馬，只換馬具
	"horse_b_hongyi": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_b_levy": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_b_light": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_b_armored": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_c_light": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_c_cav": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_c_knight": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_c_noble": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_d_tribal": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_d_light": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_d_lynx": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	# 「小馬」馬格努斯的福爾克：高 7%、整匹橫向再寬 wide 倍（馬具跟著寬），毛色與馬具在 LordTacks
	"horse_l_d_magnus": {"scale": 1.18, "wide": 1.12, "neck": 31.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.18, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_e_light": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_e_cav": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_e_knight": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_e_royal": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_e_grand": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_a_militia": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_a_light": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_a_squire": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_a_noble": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_a_knight": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_a_gale": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_a_ironrock": {"scale": 1.12, "wide": 1.06, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},
	"horse_a_royal": {"scale": 1.10, "neck": 33.0, "neck_len": 0.80, "head": 50.0, "head_s": 1.12, "w": 1.0, "h": 1.0, "leg": 1.0},    # 同上
	"reindeer": {"scale": 0.95, "neck": 52.0, "neck_len": 0.62, "head": 34.0, "head_s": 1.02, "w": 1.05, "h": 1.0, "leg": 1.0},
	"snow_deer": {"scale": 1.08, "neck": 30.0, "neck_len": 0.80, "head": 32.0, "head_s": 1.10, "w": 1.16, "h": 1.16, "leg": 1.32},
}


static func build(kind: String) -> Node3D:
	if kind == "elephant_o":
		return ElephantRig.build()
	var k: Dictionary = KINDS.get(kind, KINDS["horse"])      # 蠻族的馬（TribeTacks）體型同一般戰馬
	var root := Node3D.new()
	root.name = kind.to_pascal_case()
	var rig := ProceduralRigs._joint(root, "Rig", Vector3.ZERO)
	rig.scale = Vector3(float(k.get("wide", 1.0)), 1.0, 1.0) * float(k["scale"])
	var body := ProceduralRigs._joint(rig, "Body", Vector3(0, BODY_Y, 0))
	var neck := ProceduralRigs._joint(body, "Neck", Vector3(0, 0.13, 0.58))
	neck.rotation_degrees.x = k["neck"]
	var head := ProceduralRigs._joint(neck, "HeadJ", Vector3(0, float(k["neck_len"]), 0.0))
	head.rotation_degrees.x = float(k["head"]) - float(k["neck"])
	head.scale = Vector3.ONE * float(k["head_s"])
	var tail := ProceduralRigs._joint(body, "Tail", Vector3(0, 0.20, -0.84))
	tail.rotation_degrees.x = -155.0
	ProceduralRigs._marker(body, "Saddle", Vector3(0, 0.42, 0.0))
	for leg in [["FL", 0.15, 0.50], ["FR", -0.15, 0.50], ["HL", 0.15, -0.60], ["HR", -0.15, -0.60]]:
		var hip := ProceduralRigs._joint(body, "Leg" + leg[0], Vector3(leg[1], HIP_Y, leg[2]))
		ProceduralRigs._joint(hip, "Knee" + leg[0], Vector3(0, -L_UP, 0))
	match kind:
		"horse":
			_horse_body(root, COAT, COAT_D, C.CREAM)
			_horse_tack(root)
		"horse_b_elite":
			_horse_body(root, B_COAT, B_COAT_D, B_COAT_D)
			_b_elite_tack(root)
		"horse_b_hongyi":
			_horse_body(root, B_COAT_D.lightened(0.04), C.DARK, C.DARK)
			_b_hongyi_tack(root)
		"horse_b_levy":
			_horse_body(root, B_PONY, B_PONY_D, B_PONY_D)
			_b_levy_tack(root)
		"horse_b_light":
			_horse_body(root, COAT, COAT_D, C.DARK)
			_b_light_tack(root)
		"horse_b_armored":
			_horse_body(root, B_COAT_D, C.DARK, C.DARK)
			_b_armored_tack(root)
		"horse_c_light":
			_horse_body(root, C_PONY, C_PONY_D, C_PONY_D)
			_c_light_tack(root)
		"horse_c_cav":
			_horse_body(root, C_BAY, C_BAY_D, C.CREAM)
			_c_cav_tack(root)
		"horse_c_knight":
			_horse_body(root, A_COAT, A_COAT_D, A_COAT_D)
			_c_knight_tack(root)
		"horse_c_noble":
			_horse_body(root, C_WHITE, DAPPLE_D, DAPPLE_D)
			_c_noble_tack(root)
		"horse_d_tribal":
			_horse_body(root, D_PONY, D_PONY_D, D_PONY_D)
			_d_tribal_tack(root)
		"horse_d_light":
			_horse_body(root, D_CHESTNUT, D_CHESTNUT_D, C.CREAM)
			_d_light_tack(root)
		"horse_d_lynx":
			_horse_body(root, D_DUN, D_PONY_D, D_PONY_D)
			_d_lynx_tack(root)
		"horse_e_light":
			_horse_body(root, E_GREY, E_GREY_D, E_GREY_D)
			_e_light_tack(root)
		"horse_e_cav":
			_horse_body(root, E_BLACK_L, E_BLACK, C.CREAM)
			_e_cav_tack(root)
		"horse_e_knight":
			_horse_body(root, E_BLACK_L, E_BLACK, E_BLACK)
			_e_knight_tack(root)
		"horse_e_royal":
			_horse_body(root, E_BLACK, C.DARK, C.DARK)
			_e_royal_tack(root)
		"horse_e_grand":
			_horse_body(root, E_BLACK, C.DARK, C.DARK)
			_e_grand_tack(root)
		"horse_a_militia":
			_horse_body(root, DUN, DUN_D, DUN_D)
			_a_militia_tack(root)
		"horse_a_light":
			_horse_body(root, DAPPLE, DAPPLE_D, DAPPLE_D)
			_a_light_tack(root)
		"horse_a_squire":
			_horse_body(root, COAT, COAT_D, COAT_D)
			_a_squire_tack(root)
		"horse_a_noble":
			_horse_body(root, B_COAT, B_COAT_D, C.CREAM)
			_a_noble_tack(root)
		"horse_a_knight":
			_horse_body(root, B_COAT_D, C.DARK, B_COAT_D)
			_a_knight_tack(root)
		"horse_a_gale":
			_horse_body(root, B_COAT, B_COAT_D, C.CREAM)
			_a_gale_tack(root)
		"horse_a_ironrock":
			_horse_body(root, C.DARK.lightened(0.09), C.DARK, C.DARK)
			_a_ironrock_tack(root)
		"horse_a_royal":
			_horse_body(root, A_COAT, A_COAT_D, A_COAT_D)
			_a_royal_tack(root)
		"reindeer", "snow_deer":
			_deer(root, kind == "snow_deer")
		_:
			if LordTacks.has(kind):
				LordTacks.dress(root, kind)
			else:
				TribeTacks.dress(root, kind)
	ProceduralRigs._add_player(root, {
		"idle": [_idle.bind(k), 1.6, true],
		"trot": [_trot.bind(k), 0.7, true],
		"gallop": [_gallop.bind(k), 0.6, true],
		"death": [_death.bind(k), 0.9, false],
		"graze": [_graze.bind(k), 2.0, true],
	})
	return root


# ---------------------------------------------------------------------------
# 外觀
# ---------------------------------------------------------------------------
static func j(root: Node3D, n: String) -> Node3D:
	return root.find_child(n, true, false) as Node3D


## 沿前後方向的曲面：pts = [[z, 半寬, 半高, 中心高], ...]
static func tube(parent: Node3D, n: String, pts: Array, c: Color) -> void:
	C.loft(parent, n, pts.map(func(p): return [p[0], p[1], p[2], -p[3]]), c, Vector2(-PI, PI), 16, Vector3.ZERO, Vector3(90, 0, 0))


## 披在身上的布：rings = [[z, 半寬, 背的高度, 下緣高度], ...]，兩側垂直垂下；trim = 下緣鑲邊的高度（0 = 不要）
static func cloth(parent: Node3D, n: String, rings: Array, c: Color, y0 := 0.0, y1 := 1.0) -> void:
	# 每圈由左下緣繞過背到右下緣；y0～y1 = 只做「下緣算起」的這一段高度比例（鑲邊用）
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var prof := []
	for r in rings:
		var w: float = r[1]
		var top: float = r[2]
		var hem: float = r[3]
		var side := []
		for i in 5:                                  # 垂下的部分，越往下越外張
			var t := i / 4.0
			side.append(Vector2(w * (1.10 - 0.10 * t), lerpf(hem, 0.06, t)))
		for i in range(1, 6):                        # 繞過背
			var a := i / 5.0 * PI * 0.5
			side.append(Vector2(w * cos(a), 0.06 + (top - 0.06) * sin(a)))
		# 範圍以下的點收到輪廓在 y0 高度的位置（只改高度會多出一片往外凸的邊）
		var low: Vector2 = side[0]
		var y_low := lerpf(hem, top, y0)
		for i in side.size() - 1:
			if side[i].y <= y_low and side[i + 1].y > y_low:
				low = (side[i] as Vector2).lerp(side[i + 1], inverse_lerp(side[i].y, side[i + 1].y, y_low))
		var keep := []
		for q: Vector2 in side:
			var t := inverse_lerp(hem, top, q.y)
			if t < y0:
				q = low
			elif t > y1:
				q.y = lerpf(hem, top, y1)
			keep.append(q)
		var line := []
		for q: Vector2 in keep:
			line.append(Vector3(q.x, q.y, r[0]))
		for i in range(keep.size() - 2, -1, -1):
			line.append(Vector3(-keep[i].x, keep[i].y, r[0]))
		prof.append(line)
	for i in prof.size() - 1:
		for m in (prof[i] as Array).size() - 1:
			var a: Vector3 = prof[i][m]
			var b: Vector3 = prof[i][m + 1]
			var d: Vector3 = prof[i + 1][m]
			var e: Vector3 = prof[i + 1][m + 1]
			for v in [a, b, d, b, e, d]:
				st.add_vertex(v)
	st.index()
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = n
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, ProceduralRigs._mat(c))
	parent.add_child(mi)


static func _torso(body: Node3D, w: float, h: float, c: Color) -> void:
	tube(body, "Barrel", [[-0.92, 0.04 * w, 0.06, 0.12], [-0.87, 0.18 * w, 0.22 * h, 0.08], [-0.70, 0.29 * w, 0.34 * h, 0.04],
		[-0.42, 0.30 * w, 0.34 * h, 0.03], [-0.05, 0.31 * w, 0.33 * h, 0.0], [0.28, 0.30 * w, 0.36 * h, -0.01], [0.54, 0.27 * w, 0.38 * h, 0.0],
		[0.72, 0.21 * w, 0.31 * h, 0.02], [0.82, 0.05 * w, 0.10, 0.03]], c)


static func _legs(root: Node3D, t: float, c: Color, lower: Color, sock: Color, hoof: Color, feather: float) -> void:
	for ln: String in ["FL", "FR", "HL", "HR"]:
		var hip := j(root, "Leg" + ln)
		var knee := j(root, "Knee" + ln)
		if ln.begins_with("H"):
			C.ball(hip, "Haunch" + ln, Vector3(0.30, 0.62, 0.52) * Vector3(t, 1, 1), Vector3(-0.01 if ln == "HL" else 0.01, 0.06, 0.02), c)
			C.loft(hip, "UpperLeg" + ln, [[0.0, 0.12 * t, 0.19 * t, 0.01], [-0.20, 0.095 * t, 0.14 * t], [-0.40, 0.062 * t, 0.080 * t], [-0.50, 0.055 * t, 0.070 * t, -0.01]], c)
			C.ball(knee, "Hock" + ln, Vector3(0.12, 0.15, 0.17) * t, Vector3(0, 0.0, -0.02), c)
		else:
			C.loft(hip, "UpperLeg" + ln, [[0.10, 0.12 * t, 0.17 * t], [-0.12, 0.10 * t, 0.13 * t], [-0.38, 0.062 * t, 0.070 * t], [-0.50, 0.058 * t, 0.062 * t]], c)
			C.ball(knee, "KneeCap" + ln, Vector3(0.13, 0.15, 0.14) * t, Vector3(0, 0.0, 0.01), c)
		C.loft(knee, "Cannon" + ln, [[0.0, 0.056 * t, 0.062 * t], [-0.16, 0.046 * t, 0.052 * t], [-0.34, 0.048 * t, 0.056 * t], [-0.40, 0.060 * t, 0.068 * t], [-0.48, 0.050 * t, 0.056 * t]], lower)
		C.loft(knee, "Sock" + ln, [[-0.27, 0.052 * t, 0.058 * t], [-0.40, 0.068 * t * feather, 0.078 * t * feather], [-0.49, 0.070 * t * feather, 0.080 * t * feather]], sock)
		C.cyl(knee, "Hoof" + ln, 0.062 * t * feather, 0.088 * t * feather, 0.10, Vector3(0, -L_LO + 0.05, 0.015), hoof)


## 馬本身：身體、脖子、頭、鬃毛、尾巴、腿（不含馬具）
static func _horse_body(root: Node3D, coat: Color, coat_d: Color, sock: Color) -> void:
	_torso(j(root, "Body"), 1.0, 1.0, coat)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	C.loft(neck, "NeckMesh", [[nl + 0.04, 0.075, 0.11, 0.02], [nl - 0.06, 0.095, 0.145, 0.0], [nl * 0.62, 0.115, 0.185, -0.03], [nl * 0.3, 0.145, 0.25, -0.03], [-0.02, 0.20, 0.33, -0.02], [-0.16, 0.20, 0.30, 0.0]], coat)
	for m in 7:
		var t := m / 6.0
		C.ball(neck, "Mane%d" % m, Vector3(0.09, 0.21, 0.15), Vector3(0, lerpf(0.12, nl + 0.02, t), -0.03 - lerpf(0.29, 0.12, t)), C.DARK)
	var head := j(root, "HeadJ")
	tube(head, "HeadMesh", [[-0.13, 0.05, 0.06, 0.02], [-0.07, 0.095, 0.13, 0.0], [0.05, 0.110, 0.165, -0.02], [0.18, 0.100, 0.150, -0.02], [0.34, 0.075, 0.110, 0.0],
		[0.48, 0.068, 0.092, 0.0]], coat)
	tube(head, "Muzzle", [[0.44, 0.070, 0.092, 0.0], [0.54, 0.075, 0.090, -0.01], [0.61, 0.055, 0.065, -0.02], [0.63, 0.01, 0.01, -0.02]], coat_d)
	for sx in [1.0, -1.0]:
		C.ball(head, "Eye%d" % sx, Vector3(0.035, 0.055, 0.06), Vector3(0.102 * sx, 0.05, 0.10), C.DARK)
		C.cyl(head, "Ear%d" % sx, 0.0, 0.042, 0.17, Vector3(0.07 * sx, 0.20, -0.06), coat_d, Vector3(-20, 0, -12 * sx))
	var tail := j(root, "Tail")
	for m in 6:
		C.ball(tail, "TailMesh%d" % m, Vector3(0.13 - 0.010 * m, 0.24, 0.15 - 0.012 * m), Vector3(0, 0.04 + m * 0.13, 0.012 * m * m), C.DARK)
	_legs(root, 1.0, coat, coat, sock, C.DARK, 1.1)


## 一般戰馬的馬具：陣營色馬衣、鐵面甲
static func _horse_tack(root: Node3D) -> void:
	var body := j(root, "Body")
	# 馬衣：前胸與後臀長、中間（騎士的腿）短，露出肚子與腿的線條
	var cl := [[-0.94, 0.06, 0.20, -0.02], [-0.90, 0.22, 0.32, -0.16], [-0.70, 0.335, 0.42, -0.24], [-0.40, 0.345, 0.41, -0.20], [-0.05, 0.345, 0.37, -0.12],
		[0.25, 0.34, 0.39, -0.14], [0.50, 0.315, 0.42, -0.24], [0.72, 0.255, 0.38, -0.24], [0.84, 0.12, 0.24, -0.16], [0.87, 0.03, 0.12, -0.04]]
	cloth(body, "TeamCaparison", cl, C.TEAM)
	cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.012, r[2], r[3] - 0.03]), C.CREAM, 0.0, 0.13)
	for sx in [1.0, -1.0]:
		C.box(body, "EmbV%d" % sx, Vector3(0.03, 0.26, 0.08), Vector3(0.35 * sx, 0.08, -0.55), C.CREAM)
		C.box(body, "EmbH%d" % sx, Vector3(0.03, 0.08, 0.22), Vector3(0.35 * sx, 0.12, -0.55), C.CREAM)
	_saddle(body, C.LEATHER, C.GOLD, C.LEATHER_D)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	C.loft(neck, "TeamNeckCloth", [[nl * 0.50, 0.140, 0.218, -0.03], [nl * 0.25, 0.170, 0.275, -0.03], [-0.02, 0.23, 0.355, -0.02], [-0.14, 0.25, 0.36, 0.0]], C.TEAM)
	C.loft(neck, "NeckHem", [[nl * 0.55, 0.134, 0.210, -0.03], [nl * 0.48, 0.146, 0.225, -0.03]], C.CREAM)
	var head := j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.12, 0.035, 0.36), Vector3(0, 0.128, 0.20), C.STEEL, Vector3(12, 0, 0))
	C.ball(head, "TeamHeadPlume", Vector3(0.08, 0.22, 0.13), Vector3(0, 0.25, -0.02), C.TEAM, Vector3(-35, 0, 0))
	tube(head, "Noseband", [[0.36, 0.080, 0.115, 0.0], [0.40, 0.078, 0.110, 0.0]], C.LEATHER_D)


## 承胤重騎兵的馬具（Leo 2026-12-23）：一排排紅黑甲片的具裝、朱紅滾邊、青銅面甲。
## 陣營色只有頭頂的纓與馬鞍底下的鞍布
static func _b_elite_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.04], [-0.90, 0.22, 0.32, -0.22], [-0.70, 0.335, 0.42, -0.34], [-0.40, 0.345, 0.41, -0.30], [-0.05, 0.345, 0.37, -0.20],
		[0.25, 0.34, 0.39, -0.22], [0.50, 0.315, 0.42, -0.36], [0.72, 0.255, 0.38, -0.36], [0.84, 0.12, 0.24, -0.26], [0.87, 0.03, 0.12, -0.08]]
	# 由下往上一排排甲片，越下面越往外張
	var rows := 6
	for i in rows:
		var out := 0.035 * (1.0 - float(i) / rows)
		var nm := "MetalBard%d" % i
		cloth(body, nm, cl.map(func(r): return [r[0] * (1.0 + out * 0.6), r[1] + out, r[2], r[3]]), N.B_IRON if i % 2 == 0 else N.B_RED_D, float(i) / rows, float(i + 1) / rows)
		body.get_node(nm).set_meta("pattern", 8)
	cloth(body, "BardHem", cl.map(func(r): return [r[0] * 1.03, r[1] + 0.045, r[2], r[3] - 0.05]), N.B_RED, 0.0, 0.13)
	_team_saddle_cloth(body, N.B_BRONZE, -0.04, 0.392)
	_saddle(body, C.LEATHER_D, N.B_BRONZE, N.B_RED_D)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	# 頸甲：從耳後一排排蓋到胸前
	var prof := [[nl * 0.86, 0.125, 0.185, -0.02], [nl * 0.62, 0.140, 0.215, -0.03], [nl * 0.40, 0.160, 0.255, -0.03], [nl * 0.18, 0.190, 0.305, -0.03], [-0.04, 0.235, 0.36, -0.02], [-0.16, 0.255, 0.37, 0.0]]
	for i in prof.size() - 1:
		var b: Array = prof[i + 1].duplicate()
		b[1] += 0.016
		b[2] += 0.016
		C.loft(neck, "MetalCrinet%d" % i, [prof[i], b], N.B_RED_D if i % 2 == 0 else N.B_IRON).set_meta("pattern", 2)
	C.loft(neck, "CrinetHem", [[nl * 0.90, 0.128, 0.188, -0.02], [nl * 0.82, 0.136, 0.200, -0.02]], N.B_RED)
	var head := j(root, "HeadJ")
	# 面甲：蓋住額頭到鼻樑與兩頰，眼睛露出來
	C.box(head, "MetalChanfron", Vector3(0.15, 0.04, 0.40), Vector3(0, 0.130, 0.19), N.B_BRONZE.darkened(0.15), Vector3(12, 0, 0))
	for sx in [1.0, -1.0]:
		C.box(head, "MetalChanfronSide%d" % sx, Vector3(0.03, 0.15, 0.24), Vector3(0.098 * sx, -0.02, 0.26), N.B_IRON_L, Vector3(0, -8 * sx, 0))
	C.ball(head, "TeamHeadPlume", Vector3(0.10, 0.28, 0.15), Vector3(0, 0.28, -0.02), C.TEAM, Vector3(-30, 0, 0))
	tube(head, "Noseband", [[0.38, 0.080, 0.115, 0.0], [0.42, 0.078, 0.110, 0.0]], N.B_RED)


## 鴻翼驍騎的馬具：黑鐵札甲（前胸、後臀兩大片，中間讓出騎士的腿），底下暗紅馬衣下襬參差，鱗片頸甲、黑鐵面甲，馬臀右側掛箭袋
static func _b_hongyi_tack(root: Node3D) -> void:
	var N := NationRigs
	var P := NationPartsB
	var body := j(root, "Body")
	var under := [[-0.94, 0.06, 0.20, -0.10], [-0.90, 0.23, 0.32, -0.30], [-0.80, 0.29, 0.38, -0.36], [-0.70, 0.340, 0.42, -0.42], [-0.58, 0.345, 0.42, -0.34], [-0.46, 0.350, 0.41, -0.40], [-0.34, 0.350, 0.41, -0.26], [-0.05, 0.345, 0.37, -0.20],
		[0.25, 0.34, 0.39, -0.24], [0.38, 0.33, 0.41, -0.38], [0.50, 0.32, 0.42, -0.33], [0.62, 0.29, 0.40, -0.44], [0.74, 0.255, 0.38, -0.36], [0.84, 0.13, 0.24, -0.30], [0.87, 0.03, 0.12, -0.10]]
	under = under.map(func(r): return [r[0] * 0.99, r[1] - 0.012, r[2] - 0.03, r[3]])
	cloth(body, "Caparison", under, P.HY_RED)
	cloth(body, "CapHem", under.map(func(r): return [r[0] * 1.006, r[1] + 0.006, r[2], r[3] - 0.01]), P.HY_RED_D, 0.0, 0.09)
	var cl := [[-0.94, 0.08, 0.21, 0.00], [-0.90, 0.24, 0.33, -0.14], [-0.70, 0.350, 0.43, -0.20], [-0.42, 0.360, 0.42, -0.18], [-0.30, 0.358, 0.41, -0.06], [-0.05, 0.352, 0.38, 0.02],
		[0.22, 0.350, 0.40, -0.06], [0.36, 0.345, 0.42, -0.18], [0.50, 0.330, 0.43, -0.22], [0.72, 0.270, 0.39, -0.22], [0.84, 0.135, 0.25, -0.14], [0.88, 0.04, 0.13, -0.02]]
	var rows := 5
	for i in rows:
		var out := 0.032 * (1.0 - float(i) / rows)
		var nm := "MetalBard%d" % i
		cloth(body, nm, cl.map(func(r): return [r[0] * (1.0 + out * 0.6), r[1] + out, r[2], r[3]]), P.HY_IRON_L if i % 2 == 0 else P.HY_IRON, float(i) / rows, float(i + 1) / rows)
		body.get_node(nm).set_meta("pattern", 8)
	cloth(body, "BardHem", cl.map(func(r): return [r[0] * 1.02, r[1] + 0.036, r[2], r[3] - 0.03]), C.LEATHER_D, 0.0, 0.09)
	_team_saddle_cloth(body, P.HY_RED_D, -0.06, 0.408)
	_saddle(body, C.LEATHER_D, P.HY_IRON_L, P.HY_RED_D)
	# 箭袋（弓在騎士手上）
	var q := ProceduralRigs._joint(body, "HorseQuiver", Vector3(-0.44, 0.16, -0.42))
	q.rotation_degrees = Vector3(-24, 0, -6)
	C.cyl(q, "Pad", 0.085, 0.065, 0.48, Vector3.ZERO, C.LEATHER)
	C.cyl(q, "PadRim", 0.092, 0.092, 0.05, Vector3(0, 0.22, 0), C.LEATHER_D)
	for k in 5:
		C.box(q, "Fletch%d" % k, Vector3(0.034, 0.16, 0.034), Vector3(0.045 * cos(k * 1.3), 0.33, 0.045 * sin(k * 1.3)), P.HY_RED if k % 2 == 0 else N.B_BLACK)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	var prof := [[nl * 0.88, 0.125, 0.185, -0.02], [nl * 0.70, 0.136, 0.206, -0.03], [nl * 0.52, 0.150, 0.234, -0.03], [nl * 0.34, 0.168, 0.270, -0.03], [nl * 0.16, 0.194, 0.312, -0.03], [-0.04, 0.236, 0.36, -0.02], [-0.16, 0.256, 0.37, 0.0]]
	for i in prof.size() - 1:
		var b: Array = prof[i + 1].duplicate()
		b[1] += 0.016
		b[2] += 0.016
		C.loft(neck, "MetalCrinet%d" % i, [prof[i], b], P.HY_IRON if i % 2 == 0 else P.HY_IRON_L).set_meta("pattern", 2)
	C.loft(neck, "BreastStrap", [[0.02, 0.246, 0.376, -0.02], [-0.04, 0.258, 0.386, -0.02]], C.LEATHER_D)
	var head := j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.15, 0.04, 0.40), Vector3(0, 0.130, 0.19), P.HY_IRON_L, Vector3(12, 0, 0))
	C.box(head, "MetalChanfronRidge", Vector3(0.035, 0.03, 0.36), Vector3(0, 0.155, 0.19), P.HY_SILVER, Vector3(12, 0, 0))
	for sx in [1.0, -1.0]:
		C.box(head, "MetalChanfronSide%d" % sx, Vector3(0.03, 0.15, 0.24), Vector3(0.098 * sx, -0.02, 0.26), P.HY_IRON, Vector3(0, -8 * sx, 0))
	tube(head, "Noseband", [[0.38, 0.080, 0.115, 0.0], [0.42, 0.078, 0.110, 0.0]], C.LEATHER)


## 馬鞍底下的陣營色鞍布，A～D 國共用（Leo 2026-12-23：原本鋪在馬臀上，太突兀，改到馬鞍位置）。
## hem 滾邊顏色、low 下緣高度、w 半寬（要比底下的馬衣或馬甲寬一點，才不會被蓋住）
static func _team_saddle_cloth(body: Node3D, hem: Color, low: float, w := 0.362) -> void:
	var tc := [[-0.44, w - 0.004, 0.425, low], [-0.05, w, 0.400, low], [0.36, w - 0.004, 0.415, low]]
	cloth(body, "TeamSaddleCloth", tc, C.TEAM)
	cloth(body, "SaddleClothHem", tc.map(func(r): return [r[0] * 1.02, r[1] + 0.008, r[2], r[3] - 0.03]), hem, 0.0, 0.15)


static func _bridle(root: Node3D) -> void:
	var neck := j(root, "Neck")
	C.loft(neck, "BreastStrap", [[0.10, 0.195, 0.315, -0.03], [0.04, 0.215, 0.335, -0.02]], C.LEATHER_D)
	var head := j(root, "HeadJ")
	tube(head, "Noseband", [[0.36, 0.080, 0.115, 0.0], [0.40, 0.078, 0.110, 0.0]], C.LEATHER_D)
	tube(head, "Browband", [[-0.02, 0.106, 0.150, -0.01], [0.02, 0.112, 0.160, -0.02]], C.LEATHER_D)


## B 國徵召騎手的馬具：麻布墊、木鞍，鞍後捲一條陣營色毯子
static func _b_levy_tack(root: Node3D) -> void:
	var body := j(root, "Body")
	var pad := [[-0.32, 0.340, 0.395, 0.04], [-0.05, 0.345, 0.380, 0.0], [0.24, 0.340, 0.390, 0.04]]
	cloth(body, "SaddleCloth", pad, Color(0.40, 0.33, 0.24))
	_saddle(body, C.LEATHER_D, C.LEATHER, C.LEATHER)
	C.cyl(body, "TeamBlanketRoll", 0.085, 0.085, 0.56, Vector3(0, 0.46, -0.40), C.TEAM, Vector3(0, 0, 90))
	_bridle(root)


## B 國輕裝騎兵的馬具：朱紅方鞍墊、黑邊，胸前一顆紅纓
static func _b_light_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var pad := [[-0.36, 0.345, 0.40, -0.14], [-0.05, 0.350, 0.385, -0.14], [0.28, 0.345, 0.395, -0.14]]
	cloth(body, "SaddleCloth", pad, N.B_RED)
	cloth(body, "SaddleHem", pad.map(func(r): return [r[0], r[1] + 0.008, r[2], r[3] - 0.03]), N.B_BLACK, 0.0, 0.16)
	_team_saddle_cloth(body, N.B_BLACK, 0.0)
	_saddle(body, C.LEATHER_D, N.B_RED_D, N.B_RED_D)
	_bridle(root)
	C.ball(j(root, "Neck"), "Tassel", Vector3(0.12, 0.20, 0.12), Vector3(0, 0.0, 0.33), N.B_RED)


## B 國裝甲騎兵的馬具：暗紅長馬衣、青銅滾邊與額飾，沒有鐵甲（馬沒有減傷）
static func _b_armored_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.02], [-0.90, 0.22, 0.32, -0.18], [-0.70, 0.335, 0.42, -0.26], [-0.40, 0.345, 0.41, -0.22], [-0.05, 0.345, 0.37, -0.14],
		[0.25, 0.34, 0.39, -0.16], [0.50, 0.315, 0.42, -0.26], [0.72, 0.255, 0.38, -0.26], [0.84, 0.12, 0.24, -0.18], [0.87, 0.03, 0.12, -0.04]]
	cloth(body, "Caparison", cl, N.B_RED_D)
	cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.012, r[2], r[3] - 0.03]), N.B_BRONZE.darkened(0.15), 0.0, 0.13)
	_team_saddle_cloth(body, N.B_BRONZE.darkened(0.15), -0.04)
	_saddle(body, C.LEATHER_D, N.B_BRONZE, N.B_RED_D)
	_bridle(root)
	var head := j(root, "HeadJ")
	C.ball(head, "MetalForehead", Vector3(0.10, 0.05, 0.12), Vector3(0, 0.135, 0.08), N.B_BRONZE)
	C.ball(head, "TeamHeadPlume", Vector3(0.08, 0.20, 0.12), Vector3(0, 0.25, -0.02), C.TEAM, Vector3(-35, 0, 0))


## C 國輕騎兵的馬具：灰褐毛皮鞍墊，鞍後捲一條陣營色毯子
static func _c_light_tack(root: Node3D) -> void:
	var body := j(root, "Body")
	_c_fur_pad(body, Color(0.40, 0.35, 0.30), 0.02)
	_saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	C.cyl(body, "TeamBlanketRoll", 0.085, 0.085, 0.56, Vector3(0, 0.46, -0.40), C.TEAM, Vector3(0, 0, 90))
	_bridle(root)


## 毛皮鞍墊：下緣一排毛球
static func _c_fur_pad(body: Node3D, c: Color, low: float) -> void:
	var pad := [[-0.36, 0.345, 0.405, low], [-0.05, 0.350, 0.385, low - 0.03], [0.28, 0.345, 0.395, low]]
	cloth(body, "FurPad", pad, c)
	body.get_node("FurPad").set_meta("pattern", 5)
	for sx in [1.0, -1.0]:
		for k in 6:
			C.ball(body, "Fur%d_%d" % [int(sx), k], Vector3(0.07, 0.10, 0.13), Vector3(0.375 * sx, low - 0.02, -0.32 + 0.115 * k), c.darkened(0.12 * (k % 2))).set_meta("pattern", 5)


## C 國騎兵的馬具：冰藍方鞍布、灰白邊，上面再鋪毛皮
static func _c_cav_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var pad := [[-0.40, 0.340, 0.40, -0.18], [-0.05, 0.345, 0.380, -0.18], [0.32, 0.340, 0.390, -0.18]]
	cloth(body, "SaddleCloth", pad, N.C_ICE_D)
	cloth(body, "SaddleHem", pad.map(func(r): return [r[0], r[1] + 0.008, r[2], r[3] - 0.03]), Color(0.47, 0.46, 0.44), 0.0, 0.15)
	_team_saddle_cloth(body, C.LEATHER_D, -0.05, 0.343)
	_c_fur_pad(body, Color(0.40, 0.35, 0.30), 0.10)
	_saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	_bridle(root)


## C 國披甲馬衣的外形（騎士、貴族騎士共用）
static func _c_bard(root: Node3D, c1: Color, c2: Color, rows: int, hem: Color) -> void:
	var body := j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.02], [-0.90, 0.22, 0.32, -0.18], [-0.70, 0.335, 0.42, -0.28], [-0.40, 0.345, 0.41, -0.24], [-0.05, 0.345, 0.37, -0.15],
		[0.25, 0.34, 0.39, -0.17], [0.50, 0.315, 0.42, -0.28], [0.72, 0.255, 0.38, -0.28], [0.84, 0.12, 0.24, -0.20], [0.87, 0.03, 0.12, -0.05]]
	for i in rows:
		var out := 0.035 * (1.0 - float(i) / rows)
		var nm := "MetalBard%d" % i
		cloth(body, nm, cl.map(func(r): return [r[0] * (1.0 + out * 0.6), r[1] + out, r[2], r[3]]), c1 if i % 2 == 0 else c2, float(i) / rows, float(i + 1) / rows)
		body.get_node(nm).set_meta("pattern", 8)
	cloth(body, "FurHem", cl.map(func(r): return [r[0] * 1.03, r[1] + 0.05, r[2], r[3] - 0.06]), hem, 0.0, 0.15)
	body.get_node("FurHem").set_meta("pattern", 5)


## C 國騎士的馬具：深鐵甲片、灰白毛邊、鐵面甲（披甲戰馬有減傷）
static func _c_knight_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	_c_bard(root, Color(0.17, 0.19, 0.24), Color(0.27, 0.30, 0.36), 5, N.C_FUR_D)
	_team_saddle_cloth(body, N.C_FUR_D, -0.04, 0.392)
	_saddle(body, C.LEATHER_D, C.LEATHER, C.LEATHER)
	_bridle(root)
	var nl: float = KINDS["horse"]["neck_len"]
	C.loft(j(root, "Neck"), "FurCollar", [[nl * 0.34, 0.155, 0.25, -0.03], [0.02, 0.235, 0.355, -0.02], [-0.14, 0.26, 0.37, 0.0]], N.C_FUR_D).set_meta("pattern", 5)
	C.box(j(root, "HeadJ"), "MetalChanfron", Vector3(0.12, 0.035, 0.36), Vector3(0, 0.128, 0.20), Color(0.27, 0.30, 0.36), Vector3(12, 0, 0))


## C 國貴族騎士的馬具：冷銀甲片、白毛邊、冰藍頸布、銀面甲
static func _c_noble_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	_c_bard(root, N.C_ICE_D, Color(0.33, 0.38, 0.46), 5, N.C_FUR)
	_team_saddle_cloth(body, N.C_FUR, -0.04, 0.392)
	_saddle(body, C.LEATHER_D, N.C_SILVER, N.C_ICE_D)
	_bridle(root)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	C.loft(neck, "NeckCloth", [[nl * 0.62, 0.130, 0.200, -0.03], [nl * 0.30, 0.170, 0.275, -0.03], [-0.02, 0.232, 0.357, -0.02], [-0.14, 0.252, 0.362, 0.0]], N.C_ICE_D)
	C.loft(neck, "FurCollar", [[nl * 0.68, 0.130, 0.198, -0.03], [nl * 0.56, 0.155, 0.225, -0.03]], N.C_FUR).set_meta("pattern", 5)
	var head := j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.14, 0.04, 0.38), Vector3(0, 0.130, 0.19), N.C_SILVER, Vector3(12, 0, 0))
	C.ball(head, "TeamHeadPlume", Vector3(0.08, 0.22, 0.13), Vector3(0, 0.25, -0.02), C.TEAM, Vector3(-35, 0, 0))


## D 國部族騎手的馬具：一塊深色獸皮當鞍墊，鞍後捲一條陣營色毯子
static func _d_tribal_tack(root: Node3D) -> void:
	var body := j(root, "Body")
	_c_fur_pad(body, NationRigs.D_PELT, -0.02)
	_saddle(body, C.LEATHER_D, C.LEATHER_D, C.LEATHER_D)
	C.cyl(body, "TeamBlanketRoll", 0.085, 0.085, 0.56, Vector3(0, 0.46, -0.40), C.TEAM, Vector3(0, 0, 90))
	_bridle(root)


## D 國輕騎兵的馬具：暗紅鞍布滾赭黃邊，上面鋪獸皮，胸前掛一圈骨白獸牙
static func _d_light_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var pad := [[-0.40, 0.340, 0.40, -0.18], [-0.05, 0.345, 0.380, -0.18], [0.32, 0.340, 0.390, -0.18]]
	cloth(body, "SaddleCloth", pad, N.D_RED)
	cloth(body, "SaddleHem", pad.map(func(r): return [r[0], r[1] + 0.008, r[2], r[3] - 0.03]), N.D_OCHRE.darkened(0.2), 0.0, 0.17)
	_team_saddle_cloth(body, C.LEATHER_D, -0.05, 0.343)
	_c_fur_pad(body, N.D_PELT, 0.10)
	_saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	_bridle(root)
	var neck := j(root, "Neck")
	for k in 5:
		C.ball(neck, "Fang%d" % k, Vector3(0.045, 0.12, 0.045), Vector3(0.08 * (k - 2), -0.02 + 0.015 * absi(k - 2), 0.33 - 0.02 * absi(k - 2)), N.D_BONE)


## D 國山貓騎士的馬具（2026-12-27）：暗紅厚呢馬衣外三排鐵片、胸甲、鐵面甲，鞍後一塊斑點毛皮
static func _d_lynx_tack(root: Node3D) -> void:
	var N := NationRigs
	var Y := LynxParts
	var body := j(root, "Body")
	var cl := [[-0.92, 0.10, 0.24, -0.08], [-0.86, 0.25, 0.34, -0.26], [-0.66, 0.342, 0.42, -0.34], [-0.38, 0.350, 0.41, -0.30], [-0.05, 0.345, 0.37, -0.18],
		[0.25, 0.345, 0.39, -0.22], [0.50, 0.322, 0.42, -0.36], [0.72, 0.262, 0.38, -0.36], [0.84, 0.13, 0.24, -0.26], [0.87, 0.03, 0.12, -0.08]]
	cloth(body, "Caparison", cl, N.D_RED.darkened(0.25))
	for i in 3:
		var nm := "MetalBard%d" % i
		var out := 0.026 - 0.007 * i
		cloth(body, nm, cl.map(func(r): return [r[0] * (1.0 + out * 0.5), r[1] + out, r[2], r[3]]), N.D_IRON if i % 2 == 0 else N.D_IRON.darkened(0.30), 0.22 + 0.24 * i, 0.46 + 0.24 * i)
		body.get_node(nm).set_meta("pattern", 8)
	cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.016, r[2], r[3] - 0.03]), N.D_OCHRE.darkened(0.3), 0.0, 0.10)
	_team_saddle_cloth(body, N.D_OCHRE.darkened(0.2), -0.04, 0.380)
	_c_fur_pad(body, Y.LYNX, 0.12)
	for q in [[0.20, -0.40], [-0.20, -0.42], [0.0, -0.48], [0.12, -0.56], [-0.12, -0.58]]:
		C.ball(body, "PeltSpot%d" % int(q[0] * 100), Vector3(0.080, 0.045, 0.080), Vector3(q[0], 0.455 - absf(q[0]) * 0.35, q[1]), Y.LYNX_SPOT)
	_saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	for i in 4:
		var t := nl * (0.78 - 0.20 * i)
		C.loft(neck, "MetalCrinet%d" % i, [[t, 0.128 + 0.020 * i, 0.196 + 0.036 * i, -0.03], [t - nl * 0.22, 0.156 + 0.022 * i, 0.240 + 0.036 * i, -0.03]], N.D_IRON if i % 2 == 0 else N.D_IRON.darkened(0.30)).set_meta("pattern", 4)
	var head := j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.14, 0.04, 0.40), Vector3(0, 0.130, 0.19), N.D_IRON, Vector3(12, 0, 0))
	for k in 3:
		C.box(head, "Claw%d" % k, Vector3(0.018, 0.012, 0.16), Vector3(-0.036 + 0.036 * k, 0.158, 0.17), N.D_BONE, Vector3(12, 8, 0))
	C.ball(head, "TeamHeadPlume", Vector3(0.09, 0.22, 0.13), Vector3(0, 0.25, -0.02), C.TEAM, Vector3(-32, 0, 0))
	tube(head, "Noseband", [[0.38, 0.080, 0.115, 0.0], [0.42, 0.078, 0.110, 0.0]], C.LEATHER_D)


## E 國的馬都沒有鞍後的陣營色布（Leo 2026-12-23 要求拿掉）
## E 國輕騎兵的馬具：一塊灰布鞍墊、黑皮具
static func _e_light_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var pad := [[-0.36, 0.340, 0.40, -0.10], [-0.05, 0.345, 0.380, -0.10], [0.28, 0.340, 0.390, -0.10]]
	cloth(body, "SaddleCloth", pad, Color(0.265, 0.285, 0.325))
	cloth(body, "SaddleHem", pad.map(func(r): return [r[0], r[1] + 0.008, r[2], r[3] - 0.03]), N.E_CLOTH, 0.0, 0.16)
	_saddle(body, C.LEATHER_D, N.E_IRON_L, C.LEATHER_D)
	_bridle(root)


## E 國騎兵的馬具：深灰長馬衣、淺灰滾邊，額頭一塊小鐵片，沒有鐵甲（馬沒有減傷）
static func _e_cav_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.02], [-0.90, 0.22, 0.32, -0.18], [-0.70, 0.335, 0.42, -0.26], [-0.40, 0.345, 0.41, -0.22], [-0.05, 0.345, 0.37, -0.14],
		[0.25, 0.34, 0.39, -0.16], [0.50, 0.315, 0.42, -0.26], [0.72, 0.255, 0.38, -0.26], [0.84, 0.12, 0.24, -0.18], [0.87, 0.03, 0.12, -0.04]]
	cloth(body, "Caparison", cl, N.E_CLOTH)
	cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.014, r[2], r[3] - 0.03]), Color(0.265, 0.285, 0.325), 0.0, 0.12)
	_saddle(body, C.LEATHER_D, N.E_IRON_L, C.LEATHER_D)
	_bridle(root)
	C.box(j(root, "HeadJ"), "MetalChanfron", Vector3(0.11, 0.035, 0.26), Vector3(0, 0.135, 0.15), N.E_SILVER, Vector3(12, 0, 0))


## E 國馬甲的輪廓。low = 前胸與後臀的下緣再往下多少（騎士的腿那段只加一點，才看得到腿）
static func _e_bard_rings(low: float) -> Array:
	return [[-0.94, 0.06, 0.20, -0.04 - low], [-0.90, 0.22, 0.32, -0.20 - low], [-0.70, 0.340, 0.42, -0.30 - low], [-0.40, 0.348, 0.41, -0.26 - low], [-0.05, 0.345, 0.37, -0.17 - low * 0.35],
		[0.25, 0.343, 0.39, -0.20 - low * 0.45], [0.50, 0.320, 0.42, -0.32 - low], [0.72, 0.260, 0.38, -0.32 - low], [0.84, 0.13, 0.24, -0.24 - low], [0.87, 0.03, 0.12, -0.08 - low * 0.5]]


## 一排排往外張的鐵板馬甲：rows 排數，c1／c2 兩色交錯，hem 下緣滾邊
static func _e_bard(root: Node3D, c1: Color, c2: Color, rows: int, low: float, hem: Color) -> void:
	var body := j(root, "Body")
	var cl := _e_bard_rings(low)
	for i in rows:
		var out := 0.050 * (1.0 - float(i) / rows)
		cloth(body, "MetalBard%d" % i, cl.map(func(r): return [r[0] * (1.0 + out * 0.6), r[1] + out, r[2], r[3]]), c1 if i % 2 == 0 else c2, float(i) / rows, float(i + 1) / rows)
		body.get_node("MetalBard%d" % i).set_meta("pattern", 4)
	cloth(body, "MetalBardHem", cl.map(func(r): return [r[0] * 1.032, r[1] + 0.058, r[2], r[3] - 0.04]), hem, 0.0, 0.09)


## 輪廓在某個前後位置的那一圈（_e_plates 切塊用）
static func _ring_at(cl: Array, z: float) -> Array:
	for i in cl.size() - 1:
		if z <= cl[i + 1][0]:
			var t := clampf(inverse_lerp(cl[i][0], cl[i + 1][0], z), 0.0, 1.0)
			return range(4).map(func(k): return lerpf(cl[i][k], cl[i + 1][k], t))
	return cl[-1]


## 一塊一塊的方形厚板，上下排錯開、上排壓住下排，板縫透出底下的黑色（艾森哈特禁衛騎士的馬，照概念圖的層疊板甲）
static func _e_plates(root: Node3D, c1: Color, c2: Color, under: Color, rows: int, low: float, hem: Color) -> void:
	var body := j(root, "Body")
	var cl := _e_bard_rings(low)
	cloth(body, "MetalUnder", cl.map(func(r): return [r[0], r[1] + 0.02, r[2], r[3]]), under)
	var size := 0.26
	for i in rows:
		var z := -0.94 - (size * 0.5 if i % 2 == 1 else 0.0)
		var n := 0
		while z < 0.86:
			var za := maxf(z + 0.018, -0.935)
			var zb := minf(z + size - 0.018, 0.865)
			z += size
			n += 1
			if zb - za < 0.05:
				continue
			# 每塊板下緣往外翹，上緣收進上一排底下
			var out := 0.040 + 0.055 * (1.0 - float(i) / rows)
			var ring := [za, (za + zb) * 0.5, zb].map(func(q): return _ring_at(cl, q)).map(func(r): return [r[0] * 1.03, r[1] + out, r[2] + 0.01, r[3]])
			var nm := "MetalPlateB%d_%d" % [i, n]
			cloth(body, nm, ring, c1 if (n + i) % 2 == 0 else c2, (i + 0.10) / rows, (i + 1.0) / rows)
			body.get_node(nm).set_meta("pattern", 4)
			if i == 0:
				cloth(body, "MetalPlateHem%d" % n, ring.map(func(r): return [r[0], r[1] + 0.010, r[2], r[3] - 0.02]), hem, 0.0, 0.10)


## 頸甲：從耳後一排排蓋到胸前。to = 蓋到第幾排
static func _e_crinet(root: Node3D, c1: Color, c2: Color, to: int, edge := Color(0, 0, 0, 0)) -> void:
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	var prof := [[nl * 0.90, 0.125, 0.185, -0.02], [nl * 0.68, 0.138, 0.212, -0.03], [nl * 0.46, 0.156, 0.248, -0.03], [nl * 0.22, 0.186, 0.300, -0.03], [-0.02, 0.232, 0.357, -0.02], [-0.16, 0.258, 0.372, 0.0]]
	for i in to:
		var b: Array = prof[i + 1].duplicate()
		b[1] += 0.020
		b[2] += 0.020
		C.loft(neck, "MetalCrinet%d" % i, [prof[i], b], c1 if i % 2 == 0 else c2).set_meta("pattern", 4)
		if edge.a > 0.0:
			C.loft(neck, "MetalCrinetEdge%d" % i, [[b[0] + 0.03, b[1] + 0.002, b[2] + 0.002, b[3]], [b[0] - 0.01, b[1] + 0.008, b[2] + 0.008, b[3]]], edge)


## 馬面甲：額頭到鼻樑一塊，兩頰各一片
static func _e_chanfron(root: Node3D, c: Color, side: Color) -> Node3D:
	var head := j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.15, 0.04, 0.42), Vector3(0, 0.130, 0.19), c, Vector3(12, 0, 0))
	for sx in [1.0, -1.0]:
		C.box(head, "MetalChanfronSide%d" % sx, Vector3(0.03, 0.16, 0.24), Vector3(0.098 * sx, -0.02, 0.26), side, Vector3(0, -8 * sx, 0))
	tube(head, "Noseband", [[0.40, 0.080, 0.115, 0.0], [0.44, 0.078, 0.110, 0.0]], C.LEATHER_D)
	return head


## E 國騎士的馬具：胸前與脖子是鐵灰板甲，後半身深灰布（重型戰馬）
static func _e_knight_tack(root: Node3D) -> void:
	var N := NationRigs
	var steel := Color(0.285, 0.32, 0.385)
	var steel_d := Color(0.18, 0.205, 0.255)
	var body := j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.06], [-0.90, 0.22, 0.32, -0.28], [-0.70, 0.340, 0.42, -0.36], [-0.40, 0.348, 0.41, -0.32], [-0.05, 0.345, 0.37, -0.17],
		[0.25, 0.343, 0.39, -0.20], [0.50, 0.322, 0.42, -0.34], [0.72, 0.262, 0.38, -0.34], [0.84, 0.13, 0.24, -0.26], [0.87, 0.03, 0.12, -0.08]]
	cloth(body, "Caparison", cl, N.E_CLOTH)
	cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.016, r[2], r[3] - 0.03]), steel, 0.0, 0.10)
	var pt := [[0.40, 0.360, 0.40, -0.10], [0.58, 0.338, 0.40, -0.16], [0.74, 0.280, 0.36, -0.18], [0.86, 0.160, 0.26, -0.12], [0.90, 0.04, 0.14, -0.02]]
	cloth(body, "MetalPeytral", pt, steel)
	cloth(body, "MetalPeytralHem", pt.map(func(r): return [r[0] * 1.01, r[1] + 0.014, r[2], r[3] - 0.03]), steel_d, 0.0, 0.30)
	_saddle(body, C.LEATHER_D, N.E_IRON_L, C.LEATHER_D)
	_e_crinet(root, steel, steel_d, 5)
	_e_chanfron(root, steel, steel_d)


## E 國皇家騎士的馬具：全身黑鐵板馬甲、冷銀下緣、面甲頂一撮纓（優質重型戰馬）
static func _e_royal_tack(root: Node3D) -> void:
	var N := NationRigs
	_e_bard(root, N.E_IRON, N.E_IRON_L, 4, 0.06, N.E_SILVER)
	var body := j(root, "Body")
	_saddle(body, C.LEATHER_D, N.E_SILVER, N.E_IRON_L)
	_e_crinet(root, N.E_IRON_L, N.E_IRON, 5)
	var head := _e_chanfron(root, N.E_SILVER, N.E_IRON_L)
	C.ball(head, "TeamHeadPlume", Vector3(0.09, 0.24, 0.14), Vector3(0, 0.27, -0.02), C.TEAM, Vector3(-32, 0, 0))


## E 國艾森哈特禁衛騎士的馬具：一塊塊厚板錯開層疊、最下排鑲銀邊，下緣垂到膝蓋，底下露出破黑布，面甲額頭一根尖角（鋼鐵披甲戰馬）
static func _e_grand_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	# 破布：前後各幾條，長短不一，從板甲底下垂出來
	var z := [-0.82, -0.66, -0.50, -0.34, 0.40, 0.54, 0.68]
	for i in z.size():
		for sx in [1.0, -1.0]:
			C.box(body, "TornCloth%d%d" % [i, sx], Vector3(0.02, 0.22 + 0.07 * ((i * 2 + int(sx > 0)) % 3), 0.13), Vector3((0.40 - 0.10 * float(absf(z[i]) > 0.6)) * sx, -0.52, z[i]), N.E_IRON_D, Vector3(0, 0, 5 * sx))
	_e_plates(root, N.E_IRON_L, N.E_IRON, N.E_IRON_D, 4, 0.18, N.E_SILVER)
	_saddle(body, C.LEATHER_D, N.E_SILVER, N.E_IRON_L)
	_e_crinet(root, N.E_IRON, N.E_IRON_L, 5, N.E_IRON_D)
	var head := _e_chanfron(root, N.E_IRON_L, N.E_IRON)
	C.box(head, "MetalChanfronRidge", Vector3(0.04, 0.05, 0.40), Vector3(0, 0.150, 0.19), N.E_SILVER, Vector3(12, 0, 0))
	C.cyl(head, "MetalHorn", 0.0, 0.045, 0.24, Vector3(0, 0.27, 0.12), N.E_SILVER, Vector3(35, 0, 0))
	C.ball(head, "TeamHeadPlume", Vector3(0.11, 0.30, 0.16), Vector3(0, 0.29, -0.06), C.TEAM, Vector3(-32, 0, 0))


## A 國民兵騎手的馬具：粗布墊、舊皮鞍，鞍後捲一條陣營色毯子
static func _a_militia_tack(root: Node3D) -> void:
	var body := j(root, "Body")
	var pad := [[-0.30, 0.340, 0.395, 0.02], [-0.05, 0.345, 0.380, 0.0], [0.24, 0.340, 0.390, 0.02]]
	cloth(body, "SaddleCloth", pad, Color(0.46, 0.40, 0.30))
	_saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	C.cyl(body, "TeamBlanketRoll", 0.085, 0.085, 0.56, Vector3(0, 0.46, -0.40), C.TEAM, Vector3(0, 0, 90))
	_bridle(root)


## A 國輕騎兵的馬具：短的深藍鞍墊、前後尖角，上面一塊陣營色鞍布
static func _a_light_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var pad := [[-0.40, 0.345, 0.41, -0.16], [-0.16, 0.350, 0.39, -0.04], [0.10, 0.350, 0.385, -0.04], [0.28, 0.345, 0.395, -0.12]]
	cloth(body, "SaddleCloth", pad, N.A_BLUE)
	cloth(body, "SaddleHem", pad.map(func(r): return [r[0], r[1] + 0.008, r[2], r[3] - 0.03]), N.A_IVORY, 0.0, 0.14)
	_team_saddle_cloth(body, C.LEATHER_D, 0.04)
	_saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	_bridle(root)


## A 國貴族侍從的馬具：只有皮韁繩與一塊深藍鞍墊
static func _a_squire_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var pad := [[-0.34, 0.345, 0.40, -0.10], [-0.05, 0.350, 0.385, -0.14], [0.26, 0.345, 0.395, -0.10]]
	cloth(body, "SaddleCloth", pad, N.A_BLUE)
	cloth(body, "SaddleHem", pad.map(func(r): return [r[0], r[1] + 0.008, r[2], r[3] - 0.03]), N.A_IVORY.darkened(0.15), 0.0, 0.14)
	_team_saddle_cloth(body, C.LEATHER_D, 0.0)
	_saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	var neck := j(root, "Neck")
	C.loft(neck, "BreastStrap", [[0.10, 0.195, 0.315, -0.03], [0.04, 0.215, 0.335, -0.02]], C.LEATHER_D)
	var head := j(root, "HeadJ")
	tube(head, "Noseband", [[0.36, 0.080, 0.115, 0.0], [0.40, 0.078, 0.110, 0.0]], C.LEATHER_D)
	tube(head, "Browband", [[-0.02, 0.106, 0.150, -0.01], [0.02, 0.112, 0.160, -0.02]], C.LEATHER_D)


## A 國貴族騎兵的馬具：半長的深藍馬衣、象牙白滾邊，沒有鐵甲
static func _a_noble_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.02], [-0.90, 0.22, 0.32, -0.16], [-0.70, 0.335, 0.42, -0.24], [-0.40, 0.345, 0.41, -0.20], [-0.05, 0.345, 0.37, -0.12],
		[0.25, 0.34, 0.39, -0.14], [0.50, 0.315, 0.42, -0.24], [0.72, 0.255, 0.38, -0.24], [0.84, 0.12, 0.24, -0.16], [0.87, 0.03, 0.12, -0.04]]
	cloth(body, "Caparison", cl, N.A_BLUE)
	cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.012, r[2], r[3] - 0.03]), N.A_IVORY, 0.0, 0.13)
	_team_saddle_cloth(body, N.A_IVORY, -0.02)
	_saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	C.loft(neck, "NeckCloth", [[nl * 0.30, 0.170, 0.275, -0.03], [-0.02, 0.232, 0.357, -0.02], [-0.14, 0.252, 0.362, 0.0]], N.A_BLUE)
	C.loft(neck, "NeckHem", [[nl * 0.34, 0.166, 0.268, -0.03], [nl * 0.27, 0.178, 0.285, -0.03]], N.A_IVORY)
	var head := j(root, "HeadJ")
	tube(head, "Noseband", [[0.36, 0.080, 0.115, 0.0], [0.40, 0.078, 0.110, 0.0]], C.LEATHER_D)
	tube(head, "Browband", [[-0.02, 0.106, 0.150, -0.01], [0.02, 0.112, 0.160, -0.02]], C.LEATHER_D)
	C.ball(head, "TeamHeadPlume", Vector3(0.07, 0.17, 0.11), Vector3(0, 0.24, -0.02), C.TEAM, Vector3(-35, 0, 0))


## A 國騎士的馬具：前後對分的藍白長馬衣、金邊，馬臉有鐵面甲
static func _a_knight_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.06], [-0.90, 0.22, 0.32, -0.30], [-0.70, 0.340, 0.42, -0.40], [-0.40, 0.348, 0.41, -0.34], [-0.05, 0.345, 0.37, -0.17],
		[0.25, 0.343, 0.39, -0.20], [0.50, 0.322, 0.42, -0.40], [0.72, 0.262, 0.38, -0.40], [0.84, 0.13, 0.24, -0.30], [0.87, 0.03, 0.12, -0.10]]
	cloth(body, "CaparisonRear", cl.slice(0, 5), N.A_BLUE)
	cloth(body, "CaparisonFront", cl.slice(4), N.A_IVORY)
	cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.016, r[2], r[3] - 0.03]), C.GOLD, 0.0, 0.10)
	_team_saddle_cloth(body, C.GOLD, -0.04, 0.364)
	_saddle(body, C.LEATHER, C.GOLD, C.LEATHER_D)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	C.loft(neck, "NeckCloth", [[nl * 0.62, 0.130, 0.200, -0.03], [nl * 0.30, 0.170, 0.275, -0.03], [-0.02, 0.232, 0.357, -0.02], [-0.14, 0.252, 0.362, 0.0]], N.A_BLUE)
	C.loft(neck, "NeckHem", [[nl * 0.66, 0.126, 0.194, -0.03], [nl * 0.59, 0.138, 0.210, -0.03]], C.GOLD)
	var head := j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.14, 0.04, 0.40), Vector3(0, 0.130, 0.19), N.A_PLATE, Vector3(12, 0, 0))
	C.ball(head, "TeamHeadPlume", Vector3(0.09, 0.23, 0.13), Vector3(0, 0.26, -0.02), C.TEAM, Vector3(-32, 0, 0))
	tube(head, "Noseband", [[0.38, 0.080, 0.115, 0.0], [0.42, 0.078, 0.110, 0.0]], C.LEATHER_D)


## 疾風戰馬：只護前半身的輕馬甲、象牙白短馬衣（後下襬往後收高），頸甲三排，額甲兩側往後掠的小翼
static func _a_gale_tack(root: Node3D) -> void:
	var N := NationRigs
	var G := IronrockGaleParts
	var body := j(root, "Body")
	var cl := [[-0.80, 0.30, 0.40, 0.10], [-0.62, 0.345, 0.42, 0.02], [-0.36, 0.350, 0.41, -0.08], [-0.05, 0.345, 0.37, -0.16],
		[0.25, 0.345, 0.39, -0.24], [0.50, 0.325, 0.42, -0.36], [0.72, 0.265, 0.38, -0.36], [0.84, 0.13, 0.24, -0.28], [0.87, 0.03, 0.12, -0.10]]
	cloth(body, "Caparison", cl, G.IVORY)
	cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.018, r[2], r[3] - 0.03]), G.AMBER, 0.0, 0.14)
	var pt := [[0.40, 0.358, 0.40, 0.04], [0.60, 0.328, 0.40, -0.04], [0.74, 0.273, 0.36, -0.08], [0.86, 0.153, 0.26, -0.06], [0.895, 0.04, 0.14, 0.0]]
	cloth(body, "MetalPeytral", pt, G.GALE_STEEL)
	cloth(body, "MetalPeytralHem", pt.map(func(r): return [r[0] * 1.01, r[1] + 0.014, r[2], r[3] - 0.03]), N.A_PLATE_D, 0.0, 0.22)
	_team_saddle_cloth(body, G.AMBER, -0.04, 0.366)
	_saddle(body, C.LEATHER, G.AMBER, C.LEATHER_D)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	for i in 3:
		var t := nl * (0.84 - 0.21 * i)
		C.loft(neck, "MetalCrinet%d" % i, [[t, 0.128 + 0.018 * i, 0.190 + 0.032 * i, -0.025], [t - nl * 0.23, 0.154 + 0.020 * i, 0.232 + 0.034 * i, -0.03]], G.GALE_STEEL if i % 2 == 0 else N.A_PLATE_D).set_meta("pattern", 4)
	C.loft(neck, "NeckHem", [[nl * 0.24, 0.192, 0.302, -0.03], [nl * 0.16, 0.202, 0.318, -0.03]], G.AMBER)
	var head := j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.14, 0.04, 0.42), Vector3(0, 0.130, 0.19), G.GALE_STEEL, Vector3(12, 0, 0))
	for sx in [1.0, -1.0]:
		for i in 2:
			C.box(head, "MetalFin%d_%d" % [sx, i], Vector3(0.020, 0.050, 0.23 - 0.05 * i), Vector3((0.098 + 0.012 * i) * sx, 0.105 - 0.055 * i, 0.03), G.GALE_STEEL.lightened(0.1), Vector3(20, -14 * sx, 0))
	C.ball(head, "TeamHeadPlume", Vector3(0.08, 0.20, 0.24), Vector3(0, 0.25, -0.08), C.TEAM, Vector3(-58, 0, 0))
	tube(head, "Noseband", [[0.40, 0.080, 0.115, 0.0], [0.44, 0.078, 0.110, 0.0]], C.LEATHER_D)


## 鐵岩戰馬：全身厚鐵甲，一排排方甲片到膝，深灰襯布，額甲中間一道岩稜
static func _a_ironrock_tack(root: Node3D) -> void:
	var G := IronrockGaleParts
	var body := j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.10], [-0.90, 0.22, 0.32, -0.34], [-0.70, 0.345, 0.42, -0.46], [-0.40, 0.350, 0.41, -0.40], [-0.05, 0.345, 0.37, -0.22],
		[0.25, 0.345, 0.39, -0.28], [0.50, 0.325, 0.42, -0.46], [0.72, 0.265, 0.38, -0.46], [0.84, 0.13, 0.24, -0.36], [0.87, 0.03, 0.12, -0.12]]
	cloth(body, "Caparison", cl, G.SLATE)
	for i in 5:
		var nm := "MetalBard%d" % i
		var out := 0.040 - 0.007 * i
		cloth(body, nm, cl.map(func(r): return [r[0] * (1.0 + out * 0.5), r[1] + out, r[2], r[3]]), [G.ROCK, G.ROCK_D, G.ROCK_L][i % 3], 0.10 + 0.175 * i, 0.275 + 0.175 * i)
		body.get_node(nm).set_meta("pattern", 8)
	_team_saddle_cloth(body, G.ROCK_L, -0.04, 0.392)
	_saddle(body, C.LEATHER_D, G.ROCK_L, C.LEATHER_D)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	var prof := [[nl * 0.88, 0.130, 0.192, -0.02], [nl * 0.66, 0.146, 0.222, -0.03], [nl * 0.44, 0.166, 0.260, -0.03], [nl * 0.22, 0.194, 0.308, -0.03], [-0.02, 0.240, 0.362, -0.02], [-0.16, 0.264, 0.378, 0.0]]
	for i in prof.size() - 1:
		var b: Array = prof[i + 1].duplicate()
		b[1] += 0.016
		b[2] += 0.016
		C.loft(neck, "MetalCrinet%d" % i, [prof[i], b], G.ROCK if i % 2 == 0 else G.ROCK_D).set_meta("pattern", 4)
	var head := j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.17, 0.05, 0.44), Vector3(0, 0.130, 0.19), G.ROCK, Vector3(12, 0, 0))
	C.box(head, "MetalChanfronRidge", Vector3(0.045, 0.045, 0.40), Vector3(0, 0.170, 0.18), G.ROCK_L, Vector3(12, 0, 0))
	for sx in [1.0, -1.0]:
		C.box(head, "MetalChanfronSide%d" % sx, Vector3(0.035, 0.17, 0.26), Vector3(0.102 * sx, -0.02, 0.25), G.ROCK_D, Vector3(0, -8 * sx, 0))
	C.ball(head, "TeamHeadPlume", Vector3(0.10, 0.20, 0.13), Vector3(0, 0.26, -0.02), C.TEAM, Vector3(-28, 0, 0))
	tube(head, "Noseband", [[0.40, 0.080, 0.115, 0.0], [0.44, 0.078, 0.110, 0.0]], C.LEATHER_D)


## A 國重裝騎士的馬具（2026-12-23）：藍白長馬衣、金邊，胸前、頸背與馬臉是磨亮的鐵甲。
## 陣營色只有頭頂的纓與馬鞍底下的鞍布
static func _a_royal_tack(root: Node3D) -> void:
	var N := NationRigs
	var body := j(root, "Body")
	var cl := [[-0.94, 0.06, 0.20, -0.10], [-0.90, 0.22, 0.32, -0.38], [-0.70, 0.345, 0.42, -0.50], [-0.40, 0.350, 0.41, -0.42], [-0.05, 0.345, 0.37, -0.20],
		[0.25, 0.345, 0.39, -0.26], [0.50, 0.325, 0.42, -0.50], [0.72, 0.265, 0.38, -0.50], [0.84, 0.13, 0.24, -0.40], [0.87, 0.03, 0.12, -0.14]]
	cloth(body, "Caparison", cl, N.A_BLUE)
	# 象牙白直幅：後臀與前胸各一片
	for z in [[2, 3], [6, 7]]:
		cloth(body, "CapPale%d" % z[0], [cl[z[0]], cl[z[1]]].map(func(r): return [r[0], r[1] + 0.010, r[2] + 0.006, r[3]]), N.A_IVORY, 0.0, 0.80)
	cloth(body, "CapHem", cl.map(func(r): return [r[0] * 1.012, r[1] + 0.018, r[2], r[3] - 0.03]), C.GOLD, 0.0, 0.09)
	# 胸甲：兩排鐵片，蓋在馬衣外面
	var pt := [[0.46, 0.355, 0.40, 0.02], [0.60, 0.325, 0.40, -0.02], [0.74, 0.270, 0.36, -0.04], [0.86, 0.150, 0.26, -0.02], [0.895, 0.04, 0.14, 0.02]]
	cloth(body, "MetalPeytral", pt, N.A_PLATE)
	cloth(body, "MetalPeytralHem", pt.map(func(r): return [r[0] * 1.01, r[1] + 0.014, r[2], r[3] - 0.03]), N.A_PLATE_D, 0.0, 0.22)
	_team_saddle_cloth(body, C.GOLD, -0.04, 0.366)
	_saddle(body, C.LEATHER, C.GOLD, C.LEATHER_D)
	var nl: float = KINDS["horse"]["neck_len"]
	var neck := j(root, "Neck")
	# 頸甲：一排排鐵片到頸根，底下接藍布
	var prof := [[nl * 0.88, 0.125, 0.185, -0.02], [nl * 0.66, 0.138, 0.212, -0.03], [nl * 0.44, 0.158, 0.250, -0.03], [nl * 0.22, 0.185, 0.298, -0.03]]
	for i in prof.size() - 1:
		var b: Array = prof[i + 1].duplicate()
		b[1] += 0.014
		b[2] += 0.014
		C.loft(neck, "MetalCrinet%d" % i, [prof[i], b], N.A_PLATE if i % 2 == 0 else N.A_PLATE_D).set_meta("pattern", 4)
	C.loft(neck, "NeckCloth", [[nl * 0.24, 0.182, 0.295, -0.03], [-0.04, 0.238, 0.362, -0.02], [-0.16, 0.258, 0.372, 0.0]], N.A_BLUE)
	C.loft(neck, "NeckHem", [[nl * 0.23, 0.196, 0.310, -0.03], [nl * 0.17, 0.203, 0.320, -0.03]], C.GOLD)
	var head := j(root, "HeadJ")
	C.box(head, "MetalChanfron", Vector3(0.15, 0.04, 0.42), Vector3(0, 0.130, 0.19), N.A_PLATE, Vector3(12, 0, 0))
	for sx in [1.0, -1.0]:
		C.box(head, "MetalChanfronSide%d" % sx, Vector3(0.03, 0.16, 0.24), Vector3(0.098 * sx, -0.02, 0.26), N.A_PLATE_D, Vector3(0, -8 * sx, 0))
	C.ball(head, "MetalRosette", Vector3(0.08, 0.05, 0.08), Vector3(0, 0.165, 0.12), C.GOLD)
	C.ball(head, "TeamHeadPlume", Vector3(0.10, 0.28, 0.15), Vector3(0, 0.28, -0.02), C.TEAM, Vector3(-30, 0, 0))
	tube(head, "Noseband", [[0.40, 0.080, 0.115, 0.0], [0.44, 0.078, 0.110, 0.0]], C.LEATHER_D)


static func _saddle(body: Node3D, seat: Color, front: Color, back: Color) -> void:
	C.box(body, "SaddleSeat", Vector3(0.38, 0.09, 0.50), Vector3(0, 0.40, 0.02), seat)
	C.box(body, "MetalPommel" if front == C.GOLD else "Pommel", Vector3(0.22, 0.18, 0.07), Vector3(0, 0.48, 0.27), front)
	C.box(body, "Cantle", Vector3(0.32, 0.20, 0.07), Vector3(0, 0.48, -0.24), back)


static func _deer(root: Node3D, snow: bool) -> void:
	var P := ProceduralRigs
	var k: Dictionary = KINDS["snow_deer" if snow else "reindeer"]
	var coat: Color = P.C_SD_COAT if snow else P.C_RD_COAT
	var dark: Color = P.C_SD_DARK if snow else P.C_RD_DARK
	var ruff: Color = P.C_SD_RUFF if snow else P.C_RD_RUFF
	var antler: Color = P.C_SD_ANTLER if snow else P.C_RD_ANTLER
	var tip: Color = P.C_SD_TIP if snow else antler
	if snow:
		# 新光影下原本的白會整片過曝，看不出身體與角的層次（2026-12-23）：毛色壓暗、角再暗一點，騎手才看得清楚
		coat = coat.darkened(0.30)
		ruff = ruff.darkened(0.12)
		dark = dark.darkened(0.25)
		antler = antler.darkened(0.42)
		tip = tip.darkened(0.25)
	var w: float = k["w"]
	var body := j(root, "Body")
	_torso(body, w, k["h"], coat)
	C.ball(body, "RumpPatch", Vector3(0.40 * w, 0.40, 0.20), Vector3(0, 0.10, -0.83), ruff)
	C.ball(body, "Belly", Vector3(0.42 * w, 0.16, 1.0), Vector3(0, -0.29 * float(k["h"]), -0.05), ruff)
	# 鞍布：馴鹿是毛皮滾邊、雪鹿是銀邊
	var cl := [[-0.42, 0.335 * w, 0.40, -0.16], [-0.05, 0.345 * w, 0.37, -0.20], [0.34, 0.335 * w, 0.40, -0.16]]
	cloth(body, "TeamSaddleCloth", cl, C.TEAM)
	cloth(body, "ClothHem", cl.map(func(r): return [r[0] * 1.03, r[1] + 0.012, r[2], r[3] - 0.03]), P.C_SILVER if snow else ruff, 0.0, 0.15)
	_saddle(body, C.LEATHER, C.LEATHER_D, C.LEATHER_D)
	if not snow:
		C.ball(body, "SaddleFur", Vector3(0.56, 0.16, 0.20), Vector3(0, 0.42, -0.38), ruff)      # 鞍後捲起的毛毯
	var nl: float = k["neck_len"]
	var g := 1.34 if snow else 1.0
	var neck := j(root, "Neck")
	C.loft(neck, "NeckMesh", [[nl + 0.04, 0.07 * g, 0.10 * g, 0.02], [nl - 0.06, 0.095 * g, 0.14 * g, 0.0], [nl * 0.5, 0.13 * g, 0.20 * g, -0.02], [nl * 0.2, 0.16 * g, 0.26 * g, -0.02], [-0.04, 0.20 * w, 0.31 * g, 0.0], [-0.16, 0.18 * w, 0.26 * g, 0.0]], coat)
	# 脖子下的長毛：馴鹿一大圈垂到胸前，雪鹿從喉嚨到胸口一片
	if snow:
		C.loft(neck, "Ruff", [[nl * 0.80, 0.06, 0.07, 0.09], [nl * 0.45, 0.13, 0.15, 0.17], [0.04, 0.17, 0.17, 0.27], [-0.12, 0.10, 0.10, 0.32], [-0.22, 0.02, 0.02, 0.32]], ruff)
	else:
		C.loft(neck, "Ruff", [[nl * 0.85, 0.08, 0.08, 0.10], [nl * 0.5, 0.15, 0.16, 0.14], [0.05, 0.20, 0.20, 0.22], [-0.14, 0.13, 0.13, 0.26], [-0.24, 0.02, 0.02, 0.26]], ruff)
	var head := j(root, "HeadJ")
	# 鹿臉比馬短；馴鹿鼻子寬厚
	var mz := 0.8 if snow else 1.12
	tube(head, "HeadMesh", [[-0.13, 0.05, 0.06, 0.02], [-0.06, 0.095, 0.12, 0.0], [0.06, 0.105, 0.14, -0.01], [0.20, 0.085, 0.115, -0.01], [0.36, 0.066 * mz, 0.085 * mz, -0.01]], coat)
	tube(head, "Muzzle", [[0.33, 0.068 * mz, 0.088 * mz, -0.01], [0.45, 0.070 * mz, 0.082 * mz, -0.015], [0.52, 0.05 * mz, 0.06 * mz, -0.02], [0.54, 0.01, 0.01, -0.02]], dark)
	C.ball(head, "Nose", Vector3(0.09, 0.07, 0.06), Vector3(0, 0.03, 0.51), P.C_HOOF)
	tube(head, "Noseband", [[0.27, 0.086, 0.112, -0.01], [0.31, 0.082, 0.106, -0.01]], C.LEATHER_D)
	for sx in [1.0, -1.0]:
		C.ball(head, "Eye%d" % sx, Vector3(0.035, 0.055, 0.06), Vector3(0.098 * sx, 0.04, 0.10), C.DARK)
		C.ball(head, "Ear%d" % sx, Vector3(0.20, 0.08, 0.07), Vector3(0.17 * sx, 0.08, -0.06), coat, Vector3(0, 0, 25 * sx))
	# 鹿角：底座抵銷頭的靜止傾角，之後用「身體方向」擺（+Y 上、+Z 前），動作時跟著頭動
	var ar := P._joint(head, "AntlerRoot", Vector3(0, 0.10, -0.05))
	ar.rotation_degrees = Vector3(-float(k["head"]), 0, 0)
	if snow:
		for sx in [1.0, -1.0]:
			_palm_antler(ar, sx, antler, tip)
	else:
		var pts := [Vector3(0.05, 0, 0), Vector3(0.15, 0.20, -0.18), Vector3(0.26, 0.46, -0.26), Vector3(0.31, 0.72, -0.14), Vector3(0.25, 0.88, 0.06)]
		var tines := [[2, Vector3(0.20, 0.56, 0.0)], [3, Vector3(0.42, 0.92, -0.12)], [3, Vector3(0.18, 0.94, -0.04)]]
		P._antler(ar, 1.0, pts, tines, 0.048, antler, antler)
		P._antler(ar, -1.0, pts, tines, 0.048, antler, antler)
		P._seg(ar, "BrowTine", Vector3(0.05, 0.03, 0.0), Vector3(0.03, 0.14, 0.20), 0.035, 0.028, antler)
		C.box(ar, "BrowShovel", Vector3(0.05, 0.15, 0.13), Vector3(0.02, 0.15, 0.26), antler, Vector3(30, 0, 0))
	var tail := j(root, "Tail")
	C.ball(tail, "TailMesh", Vector3(0.13, 0.24, 0.12), Vector3(0, 0.08, 0), ruff)
	_legs(root, k["leg"], coat, dark, ruff if not snow else dark, P.C_STEEL_DARK if snow else P.C_HOOF, 1.0 if snow else 1.25)


## 掌狀大角（2026-12-23 Leo 給的駝鹿參考圖）：主幹往外伸，接一片往外上方張開的寬扁角面，
## 角面上緣一排短尖叉，主幹前方另有一小片往前的眉叉。座標是「身體方向」（+Y 上、+Z 前），side 正負 = 左右
static func _palm_antler(ar: Node3D, side: float, c: Color, tip: Color) -> void:
	var m := Vector3(side, 1, 1)
	var id := "L" if side > 0.0 else "R"
	var P := ProceduralRigs
	var o := Vector3(0.36, 0.10, 0.02)
	P._seg(ar, "Beam0" + id, Vector3(0.04, -0.02, 0) * m, Vector3(0.20, 0.03, 0.03) * m, 0.046, 0.041, c)
	P._seg(ar, "Beam1" + id, Vector3(0.19, 0.03, 0.03) * m, o * m, 0.041, 0.044, c)
	# 大角面：u = 往外上方，v = 往後、往內上方；寬面朝前，正面、斜前、側面都看得到角的形狀
	var u := Vector3(0.70, 0.70, -0.08).normalized()
	var v := Vector3(-0.55, 0.45, -0.70)
	v = (v - u * v.dot(u)).normalized()
	var rim := [Vector2(0.27, -0.19), Vector2(0.46, -0.19), Vector2(0.57, -0.08), Vector2(0.59, 0.07), Vector2(0.52, 0.20), Vector2(0.36, 0.28)]
	_plate(ar, "Palm" + id, [Vector2(-0.06, -0.035), Vector2(0.11, -0.09)] + rim + [Vector2(0.18, 0.16), Vector2(-0.04, 0.04)], o, u, v, m, 0.07, c)
	var dirs := [Vector2(0.5, -1.0), Vector2(0.9, -0.7), Vector2(1.0, -0.2), Vector2(1.0, 0.15), Vector2(0.9, 0.55), Vector2(0.45, 1.0)]
	var lens := [0.28, 0.31, 0.33, 0.33, 0.31, 0.28]
	for k in rim.size():
		_tine(ar, "%s%d" % [id, k], rim[k], dirs[k], lens[k], o, u, v, m, c, tip)
	# 眉叉：往前外方的小角面
	var o2 := Vector3(0.22, 0.03, 0.05)
	var u2 := Vector3(0.45, 0.30, 0.84).normalized()
	var v2 := Vector3(0.80, 0.25, -0.50)
	v2 = (v2 - u2 * v2.dot(u2)).normalized()
	_plate(ar, "Brow" + id, [Vector2(-0.05, -0.05), Vector2(0.18, -0.10), Vector2(0.24, 0.0), Vector2(0.18, 0.12), Vector2(-0.04, 0.07)], o2, u2, v2, m, 0.06, c)
	var brow := [[Vector2(0.18, -0.09), Vector2(1.0, -0.5)], [Vector2(0.23, 0.0), Vector2(1.0, 0.0)], [Vector2(0.18, 0.11), Vector2(1.0, 0.6)]]
	for k in 3:
		_tine(ar, "%sb%d" % [id, k], brow[k][0], brow[k][1], 0.24, o2, u2, v2, m, c, tip)


static func _tine(ar: Node3D, n: String, at: Vector2, dir: Vector2, length: float, o: Vector3, u: Vector3, v: Vector3, m: Vector3, c: Color, tip: Color) -> void:
	dir = dir.normalized()
	var p := func(d: float) -> Vector3:
		var q := at + dir * d
		return (o + u * q.x + v * q.y) * m
	ProceduralRigs._seg(ar, "Tine" + n, p.call(-0.04), p.call(length * 0.55), 0.058, 0.038, c)
	ProceduralRigs._seg(ar, "TineTip" + n, p.call(length * 0.55), p.call(length), 0.038, 0.012, tip)


## 平面多邊形擠出厚度：pts 在 (u, v) 平面上，o 是原點，m 是左右鏡像
static func _plate(parent: Node3D, n: String, pts: Array, o: Vector3, u: Vector3, v: Vector3, m: Vector3, thick: float, c: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := u.cross(v) * thick * 0.5
	var at := func(q: Vector2, s: float) -> Vector3: return (o + u * q.x + v * q.y + w * s) * m
	var tri := func(a: Vector3, b: Vector3, d: Vector3, out: Vector3) -> void:
		st.set_normal(out)
		for q in ([a, d, b] if (b - a).cross(d - a).dot(out) > 0.0 else [a, b, d]):      # Godot 正面 = 順時針
			st.add_vertex(q)
	var idx := Geometry2D.triangulate_polygon(PackedVector2Array(pts))
	for s: float in [1.0, -1.0]:
		for i in range(0, idx.size(), 3):
			tri.call(at.call(pts[idx[i]], s), at.call(pts[idx[i + 1]], s), at.call(pts[idx[i + 2]], s), (w * s * m).normalized())
	var mid := Vector2.ZERO
	for q: Vector2 in pts:
		mid += q / pts.size()
	for i in pts.size():
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		var e := (b - a).orthogonal().normalized()
		if e.dot((a + b) * 0.5 - mid) < 0.0:
			e = -e
		var out := ((u * e.x + v * e.y) * m).normalized()
		tri.call(at.call(a, 1.0), at.call(b, 1.0), at.call(b, -1.0), out)
		tri.call(at.call(a, 1.0), at.call(b, -1.0), at.call(a, -1.0), out)
	var mi := MeshInstance3D.new()
	mi.name = n
	mi.mesh = st.commit()
	mi.mesh.surface_set_material(0, ProceduralRigs._mat(c))
	parent.add_child(mi)


# ---------------------------------------------------------------------------
# 動作
# ---------------------------------------------------------------------------
## 讓一隻腳的蹄底落在「腿根前方 dz、離地 lift」：反算大腿與膝蓋的角度。
## pitch = 身體前傾角（度，正 = 頭往下）、by = 身體上下位移、hz = 腿根的前後位置
static func _leg(out: Dictionary, ln: String, hz: float, dz: float, lift: float, pitch: float, by: float) -> void:
	var pr := deg_to_rad(pitch)
	var hip_y := BODY_Y + by + HIP_Y * cos(pr) - hz * sin(pr)
	var hip_z := HIP_Y * sin(pr) + hz * cos(pr)
	var tz := hz + dz - hip_z
	var ty := maxf(hip_y - lift, 0.1)
	var r := clampf(sqrt(tz * tz + ty * ty), 0.35, L_UP + L_LO - 0.002)
	var aim := atan2(tz, ty)
	var b := acos(clampf((L_UP * L_UP + r * r - L_LO * L_LO) / (2.0 * L_UP * r), -1.0, 1.0))
	var g := acos(clampf((L_LO * L_LO + r * r - L_UP * L_UP) / (2.0 * L_LO * r), -1.0, 1.0))
	var s := 1.0 if ln.begins_with("F") else -1.0        # 前膝往前彎、後腳飛節往後彎
	out["Leg" + ln] = [Vector3(-rad_to_deg(aim + s * b) - pitch, 0, 0)]
	out["Knee" + ln] = [Vector3(s * rad_to_deg(b + g), 0, 0)]


## 一步的循環：ph 0～duty 踩地（蹄從 +reach 往後滑到 −reach，跟身體前進同速），其餘抬腳往前收
static func _step(ph: float, duty: float, reach: float, height: float) -> Vector2:
	ph = fposmod(ph, 1.0)
	if ph < duty:
		return Vector2(lerpf(reach, -reach, ph / duty), 0.0)
	var s := (ph - duty) / (1.0 - duty)
	return Vector2(lerpf(-reach, reach, smoothstep(0.0, 1.0, s)) + reach * 0.25 * sin(PI * s) * s, height * pow(sin(PI * pow(s, 0.85)), 0.9))


const HZ := {"FL": 0.50, "FR": 0.50, "HL": -0.60, "HR": -0.60}


static func _pose(k: Dictionary, pitch: float, by: float, neck: float, head: float, tail: float) -> Dictionary:
	return {"Body": [Vector3(pitch, 0, 0), Vector3(0, by, 0)], "Neck": [Vector3(float(k["neck"]) + neck, 0, 0)],
		"HeadJ": [Vector3(float(k["head"]) - float(k["neck"]) + head, 0, 0)], "Tail": [Vector3(tail, 0, 0)]}


static func _idle(t: float, k: Dictionary) -> Dictionary:
	var b := sin(t * TAU)
	var p := _pose(k, 0.0, -0.012 * (0.5 + 0.5 * b), 3.0 * b, -2.0 * b, -155.0)
	for ln in HZ:
		_leg(p, ln, HZ[ln], {"FL": 0.03, "FR": -0.02, "HL": -0.08, "HR": 0.02}[ln], 0.0, 0.0, -0.012 * (0.5 + 0.5 * b))
	return p


## 小跑：對角的兩隻腳一起動
static func _trot(t: float, k: Dictionary) -> Dictionary:
	var by := -0.03 + 0.03 * cos(2.0 * (t - 0.42) * TAU)
	var p := _pose(k, 0.0, by, 4.0 + 2.0 * cos(2.0 * t * TAU), -4.0, -145.0)
	for e in [["FL", 0.0], ["HR", 0.02], ["FR", 0.5], ["HL", 0.52]]:
		var f := _step(t - float(e[1]), 0.36, 0.42, 0.24 if (e[0] as String).begins_with("F") else 0.17)
		_leg(p, e[0], HZ[e[0]], f.x, f.y, 0.0, by)
	return p


## 奔馳：後腳先後著地、前腳先後著地，最後四腳收在身體下騰空；後腳踩地時頭略抬、前腳踩地時頭略低
static func _gallop(t: float, k: Dictionary) -> Dictionary:
	var pitch := 4.0 * sin((t - 0.30) * TAU)
	var by := -0.05 + 0.05 * cos((t - 0.84) * TAU)
	var p := _pose(k, pitch, by, 12.0 - 6.0 * sin((t - 0.15) * TAU), -12.0 + 3.0 * sin(t * TAU), -122.0 + 8.0 * sin(t * TAU))
	for e in [["HL", 0.0, 0.10], ["HR", 0.11, 0.10], ["FL", 0.32, 0.04], ["FR", 0.44, 0.04]]:
		var front := (e[0] as String).begins_with("F")
		var f := _step(t - float(e[1]), 0.25, 0.52, 0.42 if front else 0.34)
		_leg(p, e[0], HZ[e[0]], f.x + float(e[2]), f.y, pitch, by)
	return p


## 低頭吃草：嘴碰到地面附近，尾巴慢慢甩
static func _graze(t: float, k: Dictionary) -> Dictionary:
	var b := sin(t * TAU)
	var p := _idle(0.0, k)
	p["Body"] = [Vector3(5, 0, 0), Vector3(0, -0.04, 0)]
	p["Neck"] = [Vector3(128 + 3.0 * b, 0, 0)]
	p["HeadJ"] = [Vector3(-62 - 4.0 * b, 0, 0)]
	p["Tail"] = [Vector3(-155, 12.0 * b, 0)]
	for ln in HZ:
		_leg(p, ln, HZ[ln], {"FL": 0.22, "FR": -0.12, "HL": -0.08, "HR": 0.02}[ln], 0.0, 5.0, -0.04)
	return p


## 倒地沿用原本的關鍵姿勢，頭的角度換成這副骨架的基準
static func _death(t: float, k: Dictionary) -> Dictionary:
	var p := ProceduralRigs._horse_death(t)
	var h: Vector3 = p["HeadJ"][0]
	h.x += float(k["head"]) - float(k["neck"]) - 62.0 * (1.0 - t) - 18.0 * t
	p["HeadJ"] = [h]
	var n: Vector3 = p["Neck"][0]
	n.x += float(k["neck"]) - 38.0
	p["Neck"] = [n]
	return p
