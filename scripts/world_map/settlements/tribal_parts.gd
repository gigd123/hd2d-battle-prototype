class_name TribalParts
extends RefCounted
## 蠻族四個文化群（style_steppe、style_oasis、style_darkwood、style_ridge）共用的零件：帳篷、原木寨牆、泥磚屋、圓頂、岩壁、牲畜……
## 都畫在 SettlementKit 現在的座標裡（先呼叫 k.at()）；五國共用的零件在 settlement_kit.gd。

const K := preload("res://scripts/world_map/settlements/settlement_kit.gd")
const LOG := Color(0.33, 0.24, 0.17)
const HORSE := [Color(0.42, 0.25, 0.14), Color(0.70, 0.62, 0.50), Color(0.24, 0.16, 0.11), Color(0.55, 0.36, 0.20)]


## 在目前座標裡再移到 pos、轉 turn，跑完 make 還原
static func sub(k: K, pos: Vector3, turn: float, make: Callable) -> void:
	var keep: Transform3D = k._xf
	k._xf = keep * Transform3D(Basis(Vector3.UP, turn), pos)
	make.call()
	k._xf = keep


## 旋轉體：rings = [[半徑, 高度], …] 由下往上，colors 是每一段的顏色。圓頂、氈帳用
static func lathe(k: K, pos: Vector3, rings: Array, kind: int, colors: Array, seg := 12) -> void:
	var dir: Array = K.circle(1.0, seg)
	for i in rings.size() - 1:
		var r0: float = rings[i][0]
		var r1: float = rings[i + 1][0]
		var y0: float = rings[i][1]
		var y1: float = rings[i + 1][1]
		var mid := pos + Vector3(0, minf(y0, y1) - 0.3 * maxf(r0, r1), 0)
		for s in seg:
			var a: Vector2 = dir[s]
			var b: Vector2 = dir[(s + 1) % seg]
			var q := [pos + Vector3(a.x * r0, y0, a.y * r0), pos + Vector3(b.x * r0, y0, b.y * r0)]
			if r1 > 0.001:
				q.append(pos + Vector3(b.x * r1, y1, b.y * r1))
			q.append(pos + Vector3(a.x * r1, y1, a.y * r1))
			k.face(q, kind, colors[i % colors.size()], mid)


# ---------------------------------------------------------------------------
# 帳篷
# ---------------------------------------------------------------------------
## 圓頂氈帳：門朝 +z。trim = 牆頂那圈織帶與門簾的顏色
static func yurt(k: K, r: float, felt: Color, trim: Color, door := Color(0.50, 0.20, 0.13)) -> void:
	var h := r * 0.72
	lathe(k, Vector3.ZERO, [[r, -0.3], [r, h * 0.72], [r * 1.03, h * 0.72], [r * 1.03, h], [r * 1.07, h], [r * 0.72, h * 1.52], [r * 0.26, h * 1.86]],
		K.PLASTER, [felt.darkened(0.08), trim, trim, trim, felt, felt.lightened(0.05)], 12)
	k.cylinder(Vector3(0, h * 1.80, 0), r * 0.27, h * 0.16, K.WOOD, Color(0.24, 0.17, 0.12), 0.85, 8)
	k.box(Vector3(0, 0, r * 0.97), Vector3(r * 0.52, h * 0.92, 0.12), K.WOOD, Color(0.30, 0.20, 0.13))
	k.box(Vector3(0, 0, r * 0.97 + 0.03), Vector3(r * 0.36, h * 0.8, 0.12), K.WOOD, door)
	# 壓氈的繩子
	for i in 6:
		var d := Vector2.from_angle(TAU * i / 6.0 + 0.26) * r
		k.box(Vector3(d.x * 1.0, 0.0, d.y * 1.0), Vector3(0.05, h * 0.98, 0.05), K.WOOD, felt.darkened(0.45))


## 大集會帳：高牆、垂邊帳頂、頂上再一層小圓頂。r = 半徑
static func great_tent(k: K, r: float, felt: Color, top: Color, trim: Color) -> void:
	var h := r * 0.52
	lathe(k, Vector3.ZERO, [[r, -0.3], [r, h * 0.78], [r * 1.02, h * 0.78], [r * 1.02, h * 0.96], [r * 1.16, h * 0.90], [r * 1.08, h * 1.01],
		[r * 0.80, h * 1.40], [r * 0.56, h * 1.70], [r * 0.36, h * 1.92]],
		K.PLASTER, [felt.darkened(0.08), trim, trim, trim, trim, felt, felt.lightened(0.04), top], 16)
	# 帳頂垂下來的尖角飾布
	var dir: Array = K.circle(1.0, 16)
	for i in 16:
		var a: Vector2 = dir[i]
		var b: Vector2 = dir[(i + 1) % 16]
		var m := (a + b).normalized() * (0.90 if i % 2 == 0 else 0.76)
		var y := h * (1.27 if i % 2 == 0 else 1.46) + 0.05
		k.face([Vector3(a.x * r * 0.57, h * 1.70 + 0.02, a.y * r * 0.57), Vector3(b.x * r * 0.57, h * 1.70 + 0.02, b.y * r * 0.57), Vector3(m.x * r, y, m.y * r)], K.PLASTER, top, Vector3.ZERO)
	# 頂上的採光小圓頂
	lathe(k, Vector3(0, h * 1.86, 0), [[r * 0.36, 0.0], [r * 0.36, h * 0.24], [r * 0.44, h * 0.22], [r * 0.24, h * 0.52], [0.0, h * 0.74]], K.PLASTER,
		[Color(0.30, 0.20, 0.13), trim, felt, top], 12)
	k.cylinder(Vector3(0, h * 2.5, 0), 0.05, r * 0.42, K.METAL, K.GOLD, 0.6, 5)
	k.box(Vector3(0, h * 2.5 + r * 0.22, 0), Vector3(0.16, 0.16, 0.16), K.METAL, K.GOLD)
	# 垂邊上的三角旗與外圍拉繩柱
	for i in 16:
		var a := TAU * i / 16.0
		var d := Vector2.from_angle(a)
		sub(k, Vector3(d.x * r * 1.1, h * 0.72, d.y * r * 1.1), -a + PI * 0.5, func(): k.box(Vector3.ZERO, Vector3(r * 0.19, h * 0.2, 0.04), K.PLASTER, trim if i % 2 == 0 else top))
	# 門廊
	for x: float in [-0.34, 0.34]:
		k.box(Vector3(x * r, 0, r * 1.42), Vector3(0.09, h * 0.86, 0.09), K.WOOD, LOG)
	k.face([Vector3(-0.42 * r, h * 0.84, r * 1.46), Vector3(0.42 * r, h * 0.84, r * 1.46), Vector3(0.36 * r, h * 1.02, r * 0.95), Vector3(-0.36 * r, h * 1.02, r * 0.95)], K.PLASTER, top, Vector3.ZERO)
	k.box(Vector3(0, 0, r * 0.98), Vector3(r * 0.44, h * 0.72, 0.1), K.WOOD, Color(0.13, 0.09, 0.08))


## 撐起來的布棚：四根柱子，布面中間微垂。w（x）× d（z）
static func awning(k: K, w: float, d: float, h: float, c: Color, slope := 0.12) -> void:
	for x: float in [-0.5, 0.5]:
		for z: float in [-0.5, 0.5]:
			k.box(Vector3(x * w, 0, z * d), Vector3(0.06, h - (slope if z > 0.0 else 0.0), 0.06), K.WOOD, LOG)
	var x1 := w * 0.5 + 0.06
	var z1 := d * 0.5 + 0.06
	var back := h
	var front := h - slope
	var dip := (back + front) * 0.5 - 0.09
	var below := Vector3(0, -2, 0)
	k.face([Vector3(-x1, back, -z1), Vector3(x1, back, -z1), Vector3(x1, dip, 0), Vector3(-x1, dip, 0)], K.PLASTER, c, below)
	k.face([Vector3(-x1, dip, 0), Vector3(x1, dip, 0), Vector3(x1, front, z1), Vector3(-x1, front, z1)], K.PLASTER, c.darkened(0.06), below)
	k.box(Vector3(0, front - 0.13, z1), Vector3(x1 * 2.0, 0.14, 0.03), K.PLASTER, c.darkened(0.25))


## 方形帳篷：直牆、四面斜頂
static func square_tent(k: K, w: float, d: float, h: float, c: Color, trim: Color) -> void:
	k.box(Vector3(0, -0.2, 0), Vector3(w, h * 0.55 + 0.2, d), K.PLASTER, c.darkened(0.08), 0.96)
	k.box(Vector3(0, h * 0.48, 0), Vector3(w + 0.1, 0.1, d + 0.1), K.PLASTER, trim)
	k.box(Vector3(0, h * 0.55, 0), Vector3(w + 0.16, h * 0.45, d + 0.16), K.PLASTER, c, 0.12)
	k.box(Vector3(0, 0, d * 0.5), Vector3(w * 0.3, h * 0.42, 0.05), K.PLASTER, K.DARK)


## 人字小帳：兩片布，脊沿 z
static func ridge_tent(k: K, w: float, d: float, h: float, c: Color) -> void:
	for s: float in [-1.0, 1.0]:
		k.face([Vector3(s * w * 0.5, -0.05, -d * 0.5), Vector3(s * w * 0.5, -0.05, d * 0.5), Vector3(0, h, d * 0.5), Vector3(0, h, -d * 0.5)], K.PLASTER, c if s < 0.0 else c.darkened(0.07), Vector3.ZERO)
		k.face([Vector3(-w * 0.5, 0, s * d * 0.46), Vector3(w * 0.5, 0, s * d * 0.46), Vector3(0, h, s * d * 0.46)], K.PLASTER, c.darkened(0.3), Vector3.ZERO)
		k.box(Vector3(0, 0, s * d * 0.5), Vector3(0.05, h + 0.14, 0.05), K.WOOD, LOG)
	k.box(Vector3(0, 0, d * 0.47), Vector3(w * 0.22, h * 0.55, 0.04), K.PLASTER, K.DARK)


# ---------------------------------------------------------------------------
# 木造
# ---------------------------------------------------------------------------
## 一段削尖的原木寨牆 a → b
static func palisade(k: K, a: Vector2, b: Vector2, h: float, c := LOG) -> void:
	var n := maxi(int(a.distance_to(b) / 0.2), 1)
	for i in n:
		var p := a.lerp(b, (i + 0.5) / n)
		var y := h * (1.0 + 0.09 * sin(i * 2.4 + a.x))
		var col := c.darkened(0.16 * (0.5 + 0.5 * sin(i * 5.1)))
		k.cylinder(Vector3(p.x, -0.8, p.y), 0.115, y + 0.8, K.WOOD, col, 1.0, 5)
		k.cylinder(Vector3(p.x, y, p.y), 0.115, 0.2, K.PLASTER, c.lightened(0.28), 0.0, 5)
	# 內側兩道橫木
	var m := (a + b) * 0.5
	sub(k, Vector3(m.x, 0, m.y), -(b - a).angle(), func():
		for y: float in [0.3, 0.72]:
			for s: float in [-0.13, 0.13]:
				k.box(Vector3(0, h * y, s), Vector3(a.distance_to(b), 0.07, 0.05), K.WOOD, c.darkened(0.3)))


## 沿多邊形圍寨牆，skip = 留給寨門的那一段（-1 = 不留）
static func palisades(k: K, poly: Array, h: float, skip := -1, c := LOG) -> void:
	for i in poly.size():
		if i != skip:
			palisade(k, poly[i], poly[(i + 1) % poly.size()], h, c)


## 四腳木瞭望台：roof = 0 沒有頂
static func lookout(k: K, w: float, h: float, roof: float, c := LOG, roof_c := Color(0.36, 0.28, 0.20)) -> void:
	var lean := 0.7
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			var foot := Vector3(x * w * 0.5 / lean, -0.4, z * w * 0.5 / lean)
			var top := Vector3(x * w * 0.5, h, z * w * 0.5)
			for o in [[Vector3(0.05, 0, 0), Vector3(-0.05, 0, 0)], [Vector3(0, 0, 0.05), Vector3(0, 0, -0.05)]]:
				k.face([foot + o[0], foot + o[1], top + o[1], top + o[0]], K.WOOD, c, Vector3(0, h * 0.5, 0))
	for y: float in [0.35, 0.68]:
		var e := lerpf(w / lean, w, y)
		for s: float in [-0.5, 0.5]:
			k.box(Vector3(0, h * y, s * e), Vector3(e, 0.06, 0.05), K.WOOD, c.darkened(0.2))
			k.box(Vector3(s * e, h * y, 0), Vector3(0.05, 0.06, e), K.WOOD, c.darkened(0.2))
	k.box(Vector3(0, h, 0), Vector3(w + 0.24, 0.1, w + 0.24), K.WOOD, c.lightened(0.12))
	for s: float in [-0.5, 0.5]:
		k.box(Vector3(0, h + 0.1, s * (w + 0.2)), Vector3(w + 0.24, 0.28, 0.06), K.WOOD, c)
		k.box(Vector3(s * (w + 0.2), h + 0.1, 0), Vector3(0.06, 0.28, w + 0.24), K.WOOD, c)
	if roof > 0.0:
		for x: float in [-0.5, 0.5]:
			for z: float in [-0.5, 0.5]:
				k.box(Vector3(x * w, h, z * w), Vector3(0.07, 0.72, 0.07), K.WOOD, c)
		sub(k, Vector3(0, h + 0.72, 0), 0.0, func(): k.hip(Vector3.ZERO, w, w, roof, K.WOOD, roof_c, 0.2))


## 開放式棚子（馬廄、鍛造棚）：柱子＋單坡或人字頂。開口朝 +z
static func shed(k: K, w: float, d: float, h: float, roof_kind: int, roof: Color, c := LOG) -> void:
	k.box(Vector3(0, -0.2, -d * 0.5), Vector3(w, h + 0.2, 0.08), K.WOOD, c)
	for i in 4:
		k.box(Vector3((i / 3.0 - 0.5) * (w - 0.1), -0.2, d * 0.5 - 0.05), Vector3(0.08, h + 0.2, 0.08), K.WOOD, c)
	k.gable(Vector3(0, h, 0), w, d, 0.36, roof_kind, roof, c.darkened(0.2), 0.12)


# ---------------------------------------------------------------------------
# 牲畜、車、火堆
# ---------------------------------------------------------------------------
## 馬（或 hump > 0 的駱駝）：頭朝 +x
static func horse(k: K, c: Color, hump := 0.0) -> void:
	var up := 0.1 if hump > 0.0 else 0.0
	for x: float in [-0.16, 0.16]:
		for z: float in [-0.055, 0.055]:
			k.box(Vector3(x, 0, z), Vector3(0.055, 0.26 + up, 0.05), K.PLASTER, c.darkened(0.25))
	k.box(Vector3(0, 0.22 + up, 0), Vector3(0.46, 0.18, 0.18), K.PLASTER, c)
	if hump > 0.0:
		k.box(Vector3(-0.02, 0.38 + up, 0), Vector3(0.22, hump, 0.14), K.PLASTER, c.darkened(0.08), 0.4)
	k.box(Vector3(0.24, 0.3 + up, 0), Vector3(0.12, 0.26, 0.1), K.PLASTER, c)
	k.box(Vector3(0.33, 0.47 + up, 0), Vector3(0.24, 0.11, 0.1), K.PLASTER, c.darkened(0.06))
	if hump <= 0.0:
		k.box(Vector3(0.19, 0.38, 0), Vector3(0.06, 0.24, 0.05), K.PLASTER, c.darkened(0.6))
		k.box(Vector3(-0.25, 0.14, 0), Vector3(0.05, 0.24, 0.06), K.PLASTER, c.darkened(0.6))


static func sheep(k: K) -> void:
	k.box(Vector3(0, 0.07, 0), Vector3(0.26, 0.17, 0.16), K.PLASTER, Color(0.82, 0.78, 0.68))
	k.box(Vector3(0.16, 0.13, 0), Vector3(0.1, 0.1, 0.09), K.PLASTER, Color(0.25, 0.20, 0.17))


## 圍欄（橢圓 rx × rz）裡放 n 隻牲畜，make(編號) 畫一隻
static func pen(k: K, rx: float, rz: float, n: int, make: Callable) -> void:
	var c: Array = K.circle(1.0, 9)
	for i in 9:
		var a: Vector2 = c[i]
		var b: Vector2 = c[(i + 1) % 9]
		k.fence(Vector2(a.x * rx, a.y * rz), Vector2(b.x * rx, b.y * rz))
	k.prism(Vector3(0, -0.3, 0), c.map(func(v): return Vector2(v.x * rx, v.y * rz)), 0.33, K.PLASTER, Color(0.47, 0.39, 0.27))
	for i in n:
		var d := Vector2.from_angle(TAU * i / n + 0.5) * (0.5 if n > 1 else 0.0)
		sub(k, Vector3(d.x * rx, 0.03, d.y * rz), k.rng.randf() * TAU, make.bind(i))


static func horses(k: K) -> Callable:
	return func(i: int): horse(k, HORSE[i % 4])


## 篷車：車身沿 x
static func wagon(k: K, cloth := Color(0.78, 0.72, 0.60)) -> void:
	k.box(Vector3(0, 0.2, 0), Vector3(0.86, 0.14, 0.46), K.WOOD, LOG.lightened(0.1))
	for x: float in [-0.26, 0.26]:
		for z: float in [-0.27, 0.27]:
			k.prism(Vector3(x, 0.17, z), [Vector2(-0.17, -0.03), Vector2(0.17, -0.03), Vector2(0.17, 0.03), Vector2(-0.17, 0.03)], 0.17, K.WOOD, LOG.darkened(0.25), 0.4)
			k.prism(Vector3(x, 0.0, z), [Vector2(-0.08, -0.03), Vector2(0.08, -0.03), Vector2(0.08, 0.03), Vector2(-0.08, 0.03)], 0.17, K.WOOD, LOG.darkened(0.25), 2.1)
	var arc := [Vector2(-0.24, 0.32), Vector2(-0.24, 0.56), Vector2(-0.12, 0.72), Vector2(0.12, 0.72), Vector2(0.24, 0.56), Vector2(0.24, 0.32)]
	for i in 5:
		var a: Vector2 = arc[i]
		var b: Vector2 = arc[i + 1]
		k.face([Vector3(-0.4, a.y, a.x), Vector3(0.4, a.y, a.x), Vector3(0.4, b.y, b.x), Vector3(-0.4, b.y, b.x)], K.PLASTER, cloth, Vector3(0, 0.45, 0))
	for x: float in [-0.39, 0.39]:
		k.face(arc.map(func(v): return Vector3(x, v.y, v.x)), K.PLASTER, cloth.darkened(0.55), Vector3(0, 0.45, 0))
	for z: float in [-0.12, 0.12]:
		k.box(Vector3(0.66, 0.2, z), Vector3(0.5, 0.04, 0.04), K.WOOD, LOG)


## 火堆：一圈石頭、木柴、火焰
static func campfire(k: K, s := 1.0) -> void:
	k.cylinder(Vector3(0, -0.2, 0), 0.62 * s, 0.24, K.PLASTER, Color(0.30, 0.25, 0.20), 1.0, 10)
	for i in 8:
		var d := Vector2.from_angle(TAU * i / 8.0) * 0.32 * s
		k.box(Vector3(d.x, 0, d.y), Vector3(0.14, 0.13, 0.14) * s, K.PLASTER, Color(0.50, 0.48, 0.44), 0.8)
	k.cylinder(Vector3(0, 0.02, 0), 0.2 * s, 0.4 * s, K.METAL, Color(1.0, 0.42, 0.08), 0.0, 5)
	k.cylinder(Vector3(0.02, 0.05, 0.03), 0.11 * s, 0.32 * s, K.METAL, Color(1.0, 0.86, 0.35), 0.0, 4)


static func barrels(k: K, n: int) -> void:
	for i in n:
		k.cylinder(Vector3((i % 3) * 0.22, 0, (i / 3) * 0.22), 0.1, 0.24, K.WOOD, LOG.lightened(0.1 * (i % 2)), 0.9, 7)


# ---------------------------------------------------------------------------
# 綠洲
# ---------------------------------------------------------------------------
## 圓頂：坐在 pos，半徑 r，頂上有尖
static func dome(k: K, pos: Vector3, r: float, kind: int, c: Color, tall := 1.0, tip := true, seg := 12) -> void:
	lathe(k, pos, [[r * 0.96, 0.0], [r * 1.04, r * 0.26 * tall], [r * 0.92, r * 0.60 * tall], [r * 0.62, r * 0.90 * tall], [r * 0.24, r * 1.10 * tall], [0.0, r * 1.24 * tall]],
		kind, [c, c, c, c, c], seg)
	if tip:
		k.cylinder(pos + Vector3(0, r * 1.2 * tall, 0), 0.04, r * 0.5, K.METAL, K.GOLD, 0.3, 4)


## 平頂泥磚屋：女兒牆、小窗、木樑頭；top > 0 = 上面再疊一間小的
static func adobe(k: K, w: float, d: float, h: float, c: Color, top := 0.0) -> void:
	k.box(Vector3(0, -0.4, 0), Vector3(w, h + 0.4, d), K.PLASTER, c)
	for s: float in [-0.5, 0.5]:
		k.box(Vector3(0, h, s * (w * 0 + d - 0.08)), Vector3(w, 0.13, 0.09), K.PLASTER, c.lightened(0.08))
		k.box(Vector3(s * (w - 0.08), h, 0), Vector3(0.09, 0.13, d), K.PLASTER, c.lightened(0.08))
	k.box(Vector3(w * 0.2, 0, d * 0.5), Vector3(0.22, 0.4, 0.05), K.WOOD, Color(0.30, 0.19, 0.12))
	k.box(Vector3(-w * 0.22, h * 0.5, d * 0.5), Vector3(0.14, 0.18, 0.05), K.PLASTER, K.DARK)
	k.box(Vector3(w * 0.5, h * 0.5, 0), Vector3(0.05, 0.18, 0.14), K.PLASTER, K.DARK)
	for i in 4:
		k.box(Vector3((i / 3.0 - 0.5) * w * 0.8, h - 0.12, d * 0.5 + 0.04), Vector3(0.06, 0.06, 0.12), K.WOOD, LOG)
	if top > 0.0:
		k.box(Vector3(-w * 0.18, h, -d * 0.14), Vector3(w * 0.56, top, d * 0.62), K.PLASTER, c.lightened(0.05))
		k.box(Vector3(-w * 0.18, h + top * 0.4, d * 0.17), Vector3(0.12, 0.18, 0.05), K.PLASTER, K.DARK)


## 椰棗樹
static func palm(k: K, p: Vector2, h: float) -> void:
	var lean := Vector2.from_angle(k.rng.randf() * TAU) * 0.16
	var q := Vector3(p.x, 0, p.y)
	for i in 3:
		k.cylinder(q + Vector3(lean.x * i, h * i / 3.0 - (0.2 if i == 0 else 0.0), lean.y * i), 0.075, h / 3.0 + 0.2, K.WOOD, Color(0.42, 0.31, 0.20), 0.85, 5)
	var top := q + Vector3(lean.x * 2.4, h, lean.y * 2.4)
	for i in 8:
		var a := TAU * i / 8.0 + k.rng.randf() * 0.3
		var d := Vector3(cos(a), 0, sin(a))
		var e := Vector3(-d.z, 0, d.x) * 0.13
		var g := Color(0.30, 0.40, 0.17).darkened(0.18 * (i % 2))
		var m := top + d * 0.42 + Vector3(0, 0.12, 0)
		var t := top + d * 0.82 + Vector3(0, -0.24, 0)
		k.face([top - e * 0.4, top + e * 0.4, m + e, m - e], K.LEAF, g, top + Vector3(0, -2, 0))
		k.face([m - e, m + e, t], K.LEAF, g, top + Vector3(0, -2, 0))


## 水井：石圈＋小木頂
static func well(k: K, roof := Color(0.36, 0.24, 0.16)) -> void:
	k.cylinder(Vector3(0, -0.2, 0), 0.32, 0.48, K.STONE, Color(0.66, 0.60, 0.50), 1.0, 8)
	k.cylinder(Vector3(0, 0.28, 0), 0.23, 0.02, K.WATER, Color(0.16, 0.34, 0.38), 1.0, 8)
	for x: float in [-0.3, 0.3]:
		k.box(Vector3(x, 0.1, 0), Vector3(0.06, 0.8, 0.06), K.WOOD, LOG)
	k.gable(Vector3(0, 0.88, 0), 0.7, 0.5, 0.22, K.WOOD, roof, roof)


# ---------------------------------------------------------------------------
# 山岩、針葉樹
# ---------------------------------------------------------------------------
## 岩台：頂面是平的 poly（高度 h），四周岩壁不規則往外斜。top_kind／top_c = 頂面材質
static func crag(k: K, poly: Array, h: float, c: Color, top_kind := 0, top_c := Color(0.42, 0.40, 0.27), flare := 0.5, base := -1.2) -> void:
	var mid2 := Vector2.ZERO
	for v: Vector2 in poly:
		mid2 += v / poly.size()
	# 邊太長的切開，岩面才有稜角
	var ring: Array = []
	for i in poly.size():
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % poly.size()]
		var n := maxi(int(a.distance_to(b) / 0.85), 1)
		for j in n:
			ring.append(a.lerp(b, float(j) / n))
	var levels: Array = []
	var steps := 3 if h - base > 1.6 else 2
	for s in steps + 1:
		var t := float(s) / steps
		var row: Array = []
		for v: Vector2 in ring:
			var out := (v - mid2).normalized()
			var j := 0.0 if s == steps else k.rng.randf_range(-0.16, 0.22)
			var p := v + out * (flare * (1.0 - t) + j)
			row.append(Vector3(p.x, lerpf(base, h, t) + (0.0 if s == steps or s == 0 else k.rng.randf_range(-0.16, 0.16)), p.y))
		levels.append(row)
	for s in steps:
		for i in ring.size():
			var j := (i + 1) % ring.size()
			var a: Vector3 = levels[s][i]
			var b: Vector3 = levels[s][j]
			var cc: Vector3 = levels[s + 1][j]
			var d: Vector3 = levels[s + 1][i]
			var inside := Vector3(mid2.x, (a.y + cc.y) * 0.5 - 0.4, mid2.y)
			var shade := c.darkened(k.rng.randf_range(0.0, 0.24))
			k.face([a, b, cc], K.PLASTER, shade, inside)
			k.face([a, cc, d], K.PLASTER, shade.darkened(k.rng.randf_range(0.0, 0.14)), inside)
	k.face(poly.map(func(v): return Vector3(v.x, h, v.y)), top_kind, top_c, Vector3(mid2.x, h - 1.0, mid2.y))


## 岩峰：底 r、高 h，頂上收尖
static func peak(k: K, p: Vector2, r: float, h: float, c: Color) -> void:
	var rows: Array = []
	var off := Vector2(k.rng.randf_range(-0.2, 0.2), -0.1) * r
	for s in 5:
		var t := s / 4.0
		var row: Array = []
		for i in 8:
			var v := Vector2.from_angle(TAU * i / 8.0) * r * (1.0 - pow(t, 1.4) * 0.80) * k.rng.randf_range(0.82, 1.15) + off * t
			row.append(Vector3(p.x + v.x, -1.2 + (h + 1.2) * t + (k.rng.randf_range(-0.22, 0.22) * h * 0.3 if s in [1, 2, 3, 4] else 0.0), p.y + v.y))
		rows.append(row)
	for s in 4:
		for i in 8:
			var j := (i + 1) % 8
			var inside := Vector3(p.x + off.x * s / 4.0, rows[s][i].y - 0.5, p.y + off.y * s / 4.0)
			var shade := c.darkened(k.rng.randf_range(0.0, 0.26))
			k.face([rows[s][i], rows[s][j], rows[s + 1][j]], K.PLASTER, shade, inside)
			k.face([rows[s][i], rows[s + 1][j], rows[s + 1][i]], K.PLASTER, shade.darkened(0.08), inside)
	var tip := Vector3(p.x + off.x, h * 1.04, p.y + off.y)
	for i in 8:
		k.face([rows[4][i], rows[4][(i + 1) % 8], tip], K.PLASTER, c.lightened(0.05), tip - Vector3(0, 2, 0))


## 石階：從 a（低）到 b（高），寬 w
static func stairs(k: K, a: Vector3, b: Vector3, w: float, c: Color) -> void:
	var flat := Vector2(b.x - a.x, b.z - a.z)
	var n := maxi(int((b.y - a.y) / 0.14), 2)
	sub(k, a, -flat.angle(), func():
		var run := flat.length() / n
		for i in n:
			var y := (b.y - a.y) * (i + 1) / n
			k.box(Vector3((i + 0.5) * run, y - 0.6, 0), Vector3(run, 0.6, w), K.STONE, c.lightened(0.06 * (i % 2))))


## 針葉樹：三層
static func pine(k: K, p: Vector2, h: float, c := Color(0.17, 0.24, 0.14), y := 0.0) -> void:
	k.cylinder(Vector3(p.x, y - 0.3, p.y), 0.08, h * 0.3 + 0.3, K.WOOD, LOG, 0.9, 5)
	for i in 3:
		k.cylinder(Vector3(p.x, y + h * (0.16 + 0.25 * i), p.y), h * (0.26 - 0.06 * i), h * 0.38, K.LEAF, c.lightened(0.05 * i), 0.0, 7)
