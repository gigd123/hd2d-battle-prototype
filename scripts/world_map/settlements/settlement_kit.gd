class_name SettlementKit
extends RefCounted
## 大地圖據點的共用零件：城牆、塔、屋頂、民房、旗桿……各國的造型檔（style_a.gd、style_b.gd…）用這些零件拼。
## 所有零件都加進同一個網格（一座據點一次繪製）。座標：x 往東、z 往南（正門朝 +z）、y 往上，1 單位跟大地圖相同。
## 換位置、轉向用 at()；顏色一律傳 sRGB。會動的（風車、水車）與旗子是另外的節點，見 spinner()、flag()。

# 材質種類，對應 world_build.gdshader
const PLASTER := 0
const STONE := 1
const BRICK := 2
const SLATE := 3
const WOOD := 4
const THATCH := 5
const TIMBER := 6                          # 木骨架白牆
const TILE := 7                            # 東方筒瓦
const METAL := 8
const PAVE := 9
const PADDY := 10
const WATER := 11
const LEAF := 12
const SHEET := 13                          # 金屬板屋頂：一片一片直的接縫
const ROCK := 14                           # 天然岩石、礦堆

const DARK := Color(0.10, 0.09, 0.10)      # 門洞、窗
const GOLD := Color(0.80, 0.60, 0.24)

## 之後的零件積多少雪（0～1）：朝上的面被雪蓋住的比例，牆面不受影響
var snow := 0.0
var rng := RandomNumberGenerator.new()
var _st := SurfaceTool.new()
var _xf := Transform3D()
var _extra: Array[Node3D] = []
var _spots: Array[Vector3] = []            # 已經蓋了房子的地方（x、z、半徑），place() 用

static var _mat: ShaderMaterial


func _init(sd: int) -> void:
	rng.seed = sd
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)


## 之後的零件都放在 pos、轉 turn 弧度（逆時針）的座標裡，直到下一次 at()
func at(pos := Vector3.ZERO, turn := 0.0) -> SettlementKit:
	_xf = Transform3D(Basis(Vector3.UP, turn), pos)
	return self


## 在現在的座標裡再放一個小座標：make 裡的零件以 pos 為原點、轉 turn，做完回到原本的座標
func local(pos: Vector3, turn: float, make: Callable) -> void:
	var keep := _xf
	_xf = keep * Transform3D(Basis(Vector3.UP, turn), pos)
	make.call()
	_xf = keep


static func material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/world_build.gdshader")
	return _mat


## 做成節點。旗子叫 Flag0、Flag1…，要換主人時呼叫 set_owner_flag
func build() -> Node3D:
	var root := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	mi.mesh = _st.commit()
	mi.material_override = material()
	root.add_child(mi)
	for n in _extra:
		root.add_child(n)
	return root


# ---------------------------------------------------------------------------
# 基本形狀
# ---------------------------------------------------------------------------
## 一個平面（三或四個點），法線背向 inside
func face(pts: Array, kind: int, c: Color, inside: Vector3) -> void:
	var n: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0])
	if n.length_squared() < 1e-10 and pts.size() > 3:
		n = (pts[2] - pts[0]).cross(pts[3] - pts[0])
	if n.length_squared() < 1e-10:
		return
	var flip := n.dot(pts[0] - inside) < 0.0
	n = (_xf.basis * (-n if flip else n)).normalized()
	for t in range(1, pts.size() - 1):
		var tri := [pts[0], pts[t], pts[t + 1]] if flip else [pts[0], pts[t + 1], pts[t]]
		for v: Vector3 in tri:
			_st.set_normal(n)
			_st.set_color(c.srgb_to_linear())
			_st.set_uv(Vector2(kind, snow))
			_st.add_vertex(_xf * v)


## 方塊：pos 是底面中心。top = 頂面縮成幾倍（城牆、城樓的斜面）
func box(pos: Vector3, size: Vector3, kind: int, c: Color, top := 1.0) -> void:
	prism(pos, [Vector2(-0.5, -0.5) * Vector2(size.x, size.z), Vector2(0.5, -0.5) * Vector2(size.x, size.z),
		Vector2(0.5, 0.5) * Vector2(size.x, size.z), Vector2(-0.5, 0.5) * Vector2(size.x, size.z)], size.y, kind, c, top)


## 任意多邊形往上長高 h，頂面縮成 top 倍（0 = 尖頂）
func prism(pos: Vector3, poly: Array, h: float, kind: int, c: Color, top := 1.0, top_kind := -1) -> void:
	var mid := pos + Vector3(0, h * 0.4, 0)
	var up: Array = []
	for k in poly.size():
		var a: Vector2 = poly[k]
		var b: Vector2 = poly[(k + 1) % poly.size()]
		var a1 := pos + Vector3(a.x * top, h, a.y * top)
		up.append(a1)
		var b1 := pos + Vector3(b.x * top, h, b.y * top)
		face([pos + Vector3(a.x, 0, a.y), pos + Vector3(b.x, 0, b.y), b1, a1] if top > 0.0 else [pos + Vector3(a.x, 0, a.y), pos + Vector3(b.x, 0, b.y), a1], kind, c, mid)
	if top > 0.0:
		face(up, kind if top_kind < 0 else top_kind, c, mid)


static func circle(r: float, seg: int) -> Array:
	var out: Array = []
	for k in seg:
		out.append(Vector2.from_angle(TAU * (k + 0.5) / seg) * r)
	return out


func cylinder(pos: Vector3, r: float, h: float, kind: int, c: Color, top := 1.0, seg := 10) -> void:
	prism(pos, circle(r, seg), h, kind, c, top)


## 尖頂：塔的圓錐（seg 大）或四角錐（seg = 4）
func spire(pos: Vector3, r: float, h: float, kind: int, c: Color, seg := 10) -> void:
	prism(pos, circle(r, seg), h, kind, c, 0.0)
	cylinder(pos + Vector3(0, h - 0.06, 0), 0.035, 0.3, METAL, GOLD, 0.6, 4)


# ---------------------------------------------------------------------------
# 屋頂
# ---------------------------------------------------------------------------
## 人字屋頂：屋脊沿 x，底寬 w（x）× d（z）。wall = 兩端三角牆的顏色
func gable(pos: Vector3, w: float, d: float, h: float, kind: int, c: Color, wall: Color, eave := 0.12) -> void:
	var x := w * 0.5
	var z := d * 0.5 + eave
	var drop := h * eave / (d * 0.5)
	var t := Vector3(0, 0.07, 0)
	var mid := pos + Vector3(0, -h, 0)
	for s: float in [-1.0, 1.0]:
		var e := x + eave * 0.6
		face([pos + Vector3(-e, -drop, s * z) + t, pos + Vector3(e, -drop, s * z) + t, pos + Vector3(e, h, 0) + t, pos + Vector3(-e, h, 0) + t], kind, c, mid)
		face([pos + Vector3(-e, -drop, s * z), pos + Vector3(e, -drop, s * z), pos + Vector3(e, -drop, s * z) + t, pos + Vector3(-e, -drop, s * z) + t], WOOD, c.darkened(0.35), mid)
		face([pos + Vector3(s * x, 0, -d * 0.5), pos + Vector3(s * x, 0, d * 0.5), pos + Vector3(s * x, h, 0)], PLASTER, wall, pos)


## 四坡屋頂：四面斜，屋脊沿長邊
func hip(pos: Vector3, w: float, d: float, h: float, kind: int, c: Color, eave := 0.12) -> void:
	curved_roof(pos, w, d, h, kind, c, eave, 0.0, false)


## 東方屋頂：坡面內凹、四角起翹 lift，屋脊兩端有脊飾。lift = 0 就是普通四坡頂
func curved_roof(pos: Vector3, w: float, d: float, h: float, kind: int, c: Color, eave := 0.3, lift := 0.22, ridge := true) -> void:
	var hx := w * 0.5 + eave
	var hz := d * 0.5 + eave
	var rx := maxf(hx - hz, 0.0) + (minf(hx, hz) * 0.25 if ridge else 0.0)
	var rz := maxf(hz - hx, 0.0)
	var steps: Array = [[0.0, 0.0], [0.45, 0.28], [1.0, 1.0]] if lift > 0.0 else [[0.0, 0.0], [1.0, 1.0]]
	var cuts: Array = [-1.0, -0.72, 0.0, 0.72, 1.0] if lift > 0.0 else [-1.0, 1.0]
	var inner := pos - Vector3(0, h * 3.0, 0)
	for sd in 4:
		for i in steps.size() - 1:
			for j in cuts.size() - 1:
				var q: Array = []
				for e in [[i, j], [i, j + 1], [i + 1, j + 1], [i + 1, j]]:
					var t: float = steps[e[0]][0]
					var u: float = cuts[e[1]]
					var ex := lerpf(hx, rx, t)
					var ez := lerpf(hz, rz, t)
					var y: float = h * steps[e[0]][1] + (lift if absf(u) > 0.9 else 0.0) * (1.0 - t) * (1.0 - t)
					q.append(pos + ([Vector3(u * ex, y, ez), Vector3(ex, y, u * ez), Vector3(u * ex, y, -ez), Vector3(-ex, y, u * ez)][sd] as Vector3))
				face(q, kind, c, inner)
	if ridge:
		box(pos + Vector3(0, h - 0.04, 0), Vector3(rx * 2.0 + 0.1, 0.12, 0.12), TILE, c.darkened(0.25))
		for s: float in [-1.0, 1.0]:
			box(pos + Vector3(s * (rx + 0.02), h, 0), Vector3(0.12, 0.24, 0.12), METAL, GOLD)


# ---------------------------------------------------------------------------
# 城防
# ---------------------------------------------------------------------------
## 一段城牆 a → b（x、z），上面有垛口；base = 牆腳另外的顏色（alpha 0 = 沒有）
func wall(a: Vector2, b: Vector2, h: float, thick: float, kind: int, c: Color, base := Color(0, 0, 0, 0)) -> void:
	var keep := _xf
	var d := b - a
	var len := d.length()
	_xf = keep * Transform3D(Basis(Vector3.UP, -d.angle()), Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5))
	box(Vector3(0, -1.2, 0), Vector3(len, h + 1.2, thick), kind, c)
	if base.a > 0.0:
		box(Vector3(0, -1.2, 0), Vector3(len, 1.55, thick + 0.14), STONE, base)
	var n := maxi(int(len / 0.42), 1)
	for k in n:
		for s: float in [-1.0, 1.0]:
			box(Vector3((k + 0.5) / n * len - len * 0.5, h, s * (thick * 0.5 - 0.06)), Vector3(0.22, 0.2, 0.12), kind, c.lightened(0.05))
	_xf = keep


## 斜面厚牆 a → b：下寬上窄，牆頂厚 thick，兩側牆腳各往外 lean；轉角要有塔蓋住
func slope_wall(a: Vector2, b: Vector2, h: float, thick: float, lean: float, kind: int, c: Color, base := Color(0, 0, 0, 0)) -> void:
	var len := a.distance_to(b)
	local(Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5), -(b - a).angle(), func():
		# 高度 y 的牆面離中線多遠
		var out := func(y: float) -> float: return thick * 0.5 + lean * (1.0 - y / h)
		var side := func(y0: float, y1: float, extra: float, k: int, col: Color):
			for s: float in [-1.0, 1.0]:
				var z0: float = s * (out.call(y0) + extra)
				var z1: float = s * (out.call(y1) + extra)
				face([Vector3(-len * 0.5, y0, z0), Vector3(len * 0.5, y0, z0), Vector3(len * 0.5, y1, z1), Vector3(-len * 0.5, y1, z1)], k, col, Vector3(0, y0, 0))
		side.call(-1.0, h, 0.0, kind, c)
		if base.a > 0.0:
			side.call(-1.0, 0.35, 0.05, STONE, base))
	wall(a, b, h, thick, kind, c)


## 沿多邊形圍一圈牆；skip = 不蓋的那一段（正門）
func walls(poly: Array, h: float, thick: float, kind: int, c: Color, skip := -1, base := Color(0, 0, 0, 0)) -> void:
	for k in poly.size():
		if k != skip:
			wall(poly[k], poly[(k + 1) % poly.size()], h, thick, kind, c, base)


## 圓塔：roof_h = 0 是平頂垛口
func round_tower(at2: Vector2, r: float, h: float, c: Color, roof: Color, roof_h: float, kind := STONE) -> void:
	var p := Vector3(at2.x, 0, at2.y)
	cylinder(p + Vector3(0, -1.2, 0), r * 1.06, h + 1.2, kind, c, 0.94)
	cylinder(p + Vector3(0, h, 0), r * 1.18, 0.28, kind, c.lightened(0.06))
	for k in 3:
		var a := PI * 0.5 + (k - 1) * 0.9
		box(p + Vector3(cos(a) * r * 0.97, h * 0.62, sin(a) * r * 0.97), Vector3(0.1, 0.26, 0.1), PLASTER, DARK)
	if roof_h > 0.0:
		spire(p + Vector3(0, h + 0.28, 0), r * 1.35, roof_h, SLATE, roof)
	else:
		_merlons(p + Vector3(0, h + 0.28, 0), r * 1.05, 8, kind, c.darkened(0.1))


## 方塔：頂上垛口，roof_h > 0 時加四角錐頂
func square_tower(at2: Vector2, w: float, h: float, kind: int, c: Color, roof: Color, roof_h: float, taper := 1.0) -> void:
	var p := Vector3(at2.x, 0, at2.y)
	box(p + Vector3(0, -1.2, 0), Vector3(w, h + 1.2, w), kind, c, taper)
	var t := w * taper
	box(p + Vector3(0, h, 0), Vector3(t + 0.2, 0.26, t + 0.2), kind, c.lightened(0.06))
	for s in [Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0)]:
		box(p + Vector3(s.x * t * 0.5, h * 0.7, s.y * t * 0.5), Vector3(0.12, 0.28, 0.12), PLASTER, DARK)
	if roof_h > 0.0:
		var keep := _xf
		_xf = keep * Transform3D(Basis(), p + Vector3(0, h + 0.26, 0))
		hip(Vector3.ZERO, t + 0.05, t + 0.05, roof_h, SLATE, roof, 0.16)
		_xf = keep
	else:
		var e := t * 0.5 + 0.03
		for k in 3:
			for s: float in [-1.0, 1.0]:
				var o := (k - 1) * e * 0.95
				box(p + Vector3(o, h + 0.26, s * e), Vector3(0.24, 0.22, 0.14), kind, c.lightened(0.08))
				box(p + Vector3(s * e, h + 0.26, o), Vector3(0.14, 0.22, 0.24), kind, c.lightened(0.08))


## 木柵、原木牆 a → b：一根根削尖的木樁，從 y 高度開始往上 h。step = 木樁間距
func palisade(a: Vector2, b: Vector2, y: float, h: float, c: Color, step := 0.24) -> void:
	var n := maxi(int(a.distance_to(b) / step), 1)
	for i in n:
		var p := a.lerp(b, (i + 0.5) / n)
		var tall := h * rng.randf_range(0.94, 1.06)
		var w := step * 0.92
		var col := c.darkened(rng.randf_range(0.0, 0.16))
		cylinder(Vector3(p.x, y, p.y), w * 0.62, tall, WOOD, col, 1.0, 5)
		prism(Vector3(p.x, y + tall, p.y), circle(w * 0.62, 5), w * 0.9, WOOD, col.lightened(0.12), 0.0)


## 木望樓：石砌底座（base 高）＋木板塔身＋四面開口的平台＋四坡頂
func log_tower(at2: Vector2, w: float, base: float, h: float, stone: Color, wood: Color, roof_kind: int, roof: Color) -> void:
	local(Vector3(at2.x, 0, at2.y), 0.0, func():
		box(Vector3(0, -1.2, 0), Vector3(w * 1.1, base + 1.2, w * 1.1), STONE, stone, 0.94)
		if h > base:
			box(Vector3(0, base, 0), Vector3(w * 0.94, h - base, w * 0.94), WOOD, wood)
		box(Vector3(0, h, 0), Vector3(w * 1.28, 0.12, w * 1.28), WOOD, wood.darkened(0.2))
		var e := w * 0.56
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				box(Vector3(sx * e, h, sz * e), Vector3(0.12, 0.85, 0.12), WOOD, wood.darkened(0.15))
		for s: float in [-1.0, 1.0]:
			box(Vector3(0, h + 0.1, s * e), Vector3(w * 1.2, 0.28, 0.07), WOOD, wood)
			box(Vector3(s * e, h + 0.1, 0), Vector3(0.07, 0.28, w * 1.2), WOOD, wood)
		hip(Vector3(0, h + 0.85, 0), w * 1.2, w * 1.2, w * 0.62, roof_kind, roof, 0.16))


## 稜堡：尖端朝 dir（弧度）的五角形實心矮台，牆面往內斜，外緣有矮胸牆。size = 中心到尖端
func bastion(at2: Vector2, dir: float, size: float, h: float, kind: int, c: Color, top: Color) -> void:
	var u := Vector2.from_angle(dir)
	var v := Vector2(-u.y, u.x)
	var poly := [-u * size * 0.55 - v * size * 0.5, u * size * 0.05 - v * size * 0.78, u * size, u * size * 0.05 + v * size * 0.78, -u * size * 0.55 + v * size * 0.5]
	local(Vector3(at2.x, 0, at2.y), 0.0, func():
		prism(Vector3(0, -0.8, 0), poly, h + 0.8, kind, c, 0.86)
		prism(Vector3(0, h, 0), poly.map(func(q): return q * 0.74), 0.03, PAVE, top)
		for i in range(4):
			var a: Vector2 = poly[i] * 0.82
			var b: Vector2 = poly[i + 1] * 0.82
			local(Vector3((a.x + b.x) * 0.5, h, (a.y + b.y) * 0.5), -(b - a).angle(), func():
				box(Vector3.ZERO, Vector3(a.distance_to(b) + 0.1, 0.24, 0.17), kind, c.lightened(0.08))))


func _merlons(p: Vector3, r: float, n: int, kind: int, c: Color) -> void:
	for k in n:
		var d := Vector2.from_angle(TAU * k / n) * r
		box(p + Vector3(d.x, 0, d.y), Vector3(0.2, 0.22, 0.2), kind, c)


## 門洞：朝 +z 的深色拱門，bottom 在 pos
func gate_hole(pos: Vector3, w: float, h: float, door := DARK, pointed := false) -> void:
	box(pos, Vector3(w, h * 0.7, 0.1), WOOD, door)
	prism(pos + Vector3(0, h * 0.7, 0), [Vector2(-w * 0.5, -0.05), Vector2(w * 0.5, -0.05), Vector2(w * 0.5, 0.05), Vector2(-w * 0.5, 0.05)],
		h * (0.42 if pointed else 0.3), WOOD, door, 0.08 if pointed else 0.55)


## 牆上掛的直幅
func banner(pos: Vector3, w: float, h: float, c: Color) -> void:
	box(pos, Vector3(w, h, 0.05), PLASTER, c)
	box(pos + Vector3(0, h * 0.42, 0.03), Vector3(w * 0.45, w * 0.5, 0.03), METAL, GOLD)


# ---------------------------------------------------------------------------
# 房子、地景
# ---------------------------------------------------------------------------
## 民房：底層＋（可選）上層＋人字屋頂。正面朝 +z，屋脊沿 x
func house(w: float, d: float, low: float, high: float, low_kind: int, low_c: Color, up_kind: int, up_c: Color, roof_kind: int, roof: Color, roof_h: float, chimney := false) -> void:
	box(Vector3(0, -0.4, 0), Vector3(w, low + 0.4, d), low_kind, low_c)
	var top := low
	if high > 0.0:
		box(Vector3(0, low, 0), Vector3(w + 0.1, high, d + 0.1), up_kind, up_c)
		top += high
	gable(Vector3(0, top, 0), w + 0.1, d + 0.1, roof_h, roof_kind, roof, up_c if high > 0.0 else low_c)
	box(Vector3(w * 0.18, 0, d * 0.5), Vector3(0.2, 0.36, 0.06), WOOD, Color(0.22, 0.14, 0.09))
	for x: float in [-0.28, 0.0, 0.3]:
		if high > 0.0:
			box(Vector3(x * w, low + high * 0.35, d * 0.5 + 0.05), Vector3(0.13, 0.17, 0.05), PLASTER, DARK)
	if chimney:
		box(Vector3(w * 0.3, top, d * 0.18), Vector3(0.18, roof_h + 0.3, 0.18), STONE, Color(0.52, 0.49, 0.45))


## 長屋：長邊沿 x，屋簷壓得很低，兩端山牆是木板、屋脊兩頭有交叉的出頭木。trim = 封簷板的顏色
func longhouse(w: float, d: float, low: float, roof_h: float, wall_kind: int, wall_c: Color, roof_kind: int, roof: Color, trim: Color) -> void:
	box(Vector3(0, -0.4, 0), Vector3(w, low + 0.4, d), wall_kind, wall_c)
	gable(Vector3(0, low, 0), w + 0.1, d, roof_h, roof_kind, roof, wall_c, d * 0.16)
	var slope := atan2(roof_h, d * 0.5)
	var run := Vector2(d * 0.66, roof_h * 1.32).length() + 0.35
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var keep := _xf
			# 沿著屋頂斜面的木條，頂端超出屋脊
			_xf = keep * Transform3D(Basis(Vector3.RIGHT, sz * slope), Vector3(sx * (w * 0.5 + d * 0.12), low + roof_h * 1.12 + 0.12, -sz * 0.14))
			box(Vector3(0, -0.05, sz * run * 0.5 - sz * 0.2), Vector3(0.1, 0.1, run), WOOD, trim)
			_xf = keep
	var n := maxi(int(w / 0.6), 2)
	for i in n + 1:
		for sz: float in [-1.0, 1.0]:
			box(Vector3((float(i) / n - 0.5) * w, 0, sz * (d * 0.5 + 0.03)), Vector3(0.09, low, 0.09), WOOD, trim.darkened(0.3))
	for sx: float in [-1.0, 1.0]:
		box(Vector3(sx * (w * 0.5 + 0.02), 0, 0), Vector3(0.08, low * 0.95, d * 0.26), WOOD, DARK)


## 磚砌煙囪：下粗上細
func stack(pos: Vector3, r: float, h: float, c: Color) -> void:
	cylinder(pos, r, h, BRICK, c, 0.68, 8)
	cylinder(pos + Vector3(0, h, 0), r * 0.82, 0.14, BRICK, c.darkened(0.3), 1.0, 8)
	cylinder(pos + Vector3(0, h + 0.14, 0), r * 0.5, 0.01, PLASTER, DARK, 1.0, 8)


## 針葉樹：三層往上縮的枝葉
func pine(p: Vector2, h: float, c := Color(0.22, 0.31, 0.20)) -> void:
	cylinder(Vector3(p.x, -0.2, p.y), 0.08, h * 0.3 + 0.2, WOOD, Color(0.30, 0.21, 0.14), 1.0, 5)
	for i in 3:
		prism(Vector3(p.x, h * (0.18 + 0.25 * i), p.y), circle(h * (0.27 - 0.06 * i), 7), h * 0.36, LEAF, c.lightened(0.05 * i), 0.0)


## 一堆石頭、礦石、雪堆：n 塊往中間疊高的不規則塊
func heap(p: Vector2, r: float, h: float, kind: int, c: Color, n := 6) -> void:
	for i in n:
		var o := Vector2.from_angle(TAU * i / n + rng.randf()) * r * rng.randf_range(0.2, 0.7) * (0.0 if i == 0 else 1.0)
		var e := r * rng.randf_range(0.5, 0.75)
		prism(Vector3(p.x + o.x, -0.2, p.y + o.y), circle(e, 5 + i % 3), h * (1.0 if i == 0 else rng.randf_range(0.35, 0.75)) + 0.2, kind, c.darkened(rng.randf_range(0.0, 0.15)), 0.45)


## 在 ok(點) 成立的範圍裡找空地放 n 間房子；make(點, 編號) 負責蓋。radius = 每間佔多大
func scatter(n: int, area: Rect2, radius: float, ok: Callable, make: Callable) -> void:
	var made := 0
	for tries in n * 40:
		if made >= n:
			return
		var p := Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y))
		if not ok.call(p) or _spots.any(func(s): return Vector2(s.x, s.y).distance_to(p) < s.z + radius):
			continue
		block(p, radius)
		make.call(p, made)
		made += 1


## 標記這塊已經有東西，scatter 會避開
func block(p: Vector2, r: float) -> void:
	_spots.append(Vector3(p.x, p.y, r))


## 一條土路（貼地的薄板）
func path(pts: Array, w: float, c := Color(0.50, 0.41, 0.29)) -> void:
	var keep := _xf
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		_xf = keep * Transform3D(Basis(Vector3.UP, -(b - a).angle()), Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5))
		box(Vector3(0, -0.3, 0), Vector3(a.distance_to(b) + w * 0.6, 0.34, w), PLASTER, c)
	_xf = keep


func fence(a: Vector2, b: Vector2, c := Color(0.36, 0.26, 0.17)) -> void:
	var n := maxi(int(a.distance_to(b) / 0.5), 1)
	for k in n + 1:
		var p := a.lerp(b, float(k) / n)
		box(Vector3(p.x, -0.2, p.y), Vector3(0.09, 0.62, 0.09), WOOD, c)
	var keep := _xf
	_xf = keep * Transform3D(Basis(Vector3.UP, -(b - a).angle()), Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5))
	for y: float in [0.14, 0.3]:
		box(Vector3(0, y, 0), Vector3(a.distance_to(b), 0.06, 0.05), WOOD, c)
	_xf = keep


## 樹叢：一團葉子
func bush(p: Vector2, r: float, h: float, c: Color) -> void:
	cylinder(Vector3(p.x, 0.0, p.y), r, h * 0.55, LEAF, c.darkened(0.2), 1.15, 7)
	cylinder(Vector3(p.x, h * 0.55, p.y), r * 1.15, h * 0.45, LEAF, c, 0.35, 7)


# ---------------------------------------------------------------------------
# 會動的零件、旗子（獨立節點）
# ---------------------------------------------------------------------------
## 會轉的零件（風車葉片、水車）：make 用自己的一套零件，繞 z 軸轉
func spinner(pos: Vector3, turn: float, speed: float, make: Callable) -> void:
	var kit := SettlementKit.new(1)
	make.call(kit)
	var hub := Node3D.new()
	hub.transform = _xf * Transform3D(Basis(Vector3.UP, turn), pos)
	var n := kit.build()
	n.set_script(load("res://scripts/world_map/settlements/spin.gd"))
	n.set("speed", speed)
	hub.add_child(n)
	_extra.append(hub)


## 旗桿位置：旗子由據點現在的主人決定，建築不變。size = 旗子大小
func flag(pos: Vector3, size := 1.0) -> void:
	var n := Node3D.new()
	n.name = "Flag%d" % _extra.size()
	n.position = _xf * pos
	n.set_meta("flag_size", size)
	n.add_to_group("settlement_flag")
	_extra.append(n)


## 把據點的旗子換成 nation 的（被佔領時只換這個）。nation 也可以是蠻族部落 id，見 TribeFlags
static func set_owner_flag(root: Node3D, nation: String) -> void:
	for n in root.get_children():
		if n.has_meta("flag_size"):
			for old in n.get_children():
				old.queue_free()
			n.add_child(WorldMapParty.flag_node(nation, BattleFlags.crest_for(nation, 0), 0.03125 * float(n.get_meta("flag_size")), false))
