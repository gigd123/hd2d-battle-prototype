class_name TownPartsB
extends RefCounted
## B 國（東方王朝）的建築零件：深灰筒瓦的飛簷屋頂、朱紅木柱、下寬上窄的斜城牆與城樓；村莊是灰磚＋木板的舊農舍。
## 照 Leo 2026-12-24 的概念圖；城牆斜傾、農舍不要白牆是 Leo 指定的。
## 寫法跟 TownPartsA 一樣（函式 (k, o)、地面 y = 0、正面朝 +Z）；OWN 沒列的零件（攤位、木箱、牲畜…）沿用 A。

const L := TownKit.L
const OWN := ["shop", "house", "court", "hall", "wall", "gate", "tower", "terrace", "stairs", "farm", "well", "banner", "bridge", "mill", "paddy", "fence"]
const RED := Color(0.92, 0.66, 0.62)          # 朱紅木料（貼 REDWALL）
const TIMBER := Color(0.74, 0.66, 0.60)
const STONE := Color(0.80, 0.80, 0.80)
const BRICK := Color(0.80, 0.80, 0.81)
const WHITES := [Color(0.98, 0.96, 0.92), Color(0.90, 0.88, 0.84), Color(0.94, 0.90, 0.82)]
## 城牆的外皮：城鎮朱紅、城堡深灰磚；rock 是 C 國的毛石
const SKINS := {"red": [L.REDWALL, Color(0.60, 0.48, 0.46)], "grey": [L.BRICK, Color(0.52, 0.53, 0.57)], "rock": [L.RUBBLE, Color.WHITE], "earth": [L.ADOBE, Color(0.94, 0.84, 0.68)]}


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	if id in OWN:
		Callable(TownPartsB, id).call(k, o)
	else:
		if id == "rack":
			o["tint"] = Color(1.0, 0.46, 0.26)      # A 國的藍盾壓成暗紅褐
		TownPartsA.build(id, k, o)


# ---------------------------------------------------------------------------
# 飛簷屋頂
# ---------------------------------------------------------------------------
## 屋面的弧度：屋簷平緩、越往屋脊越陡（t：0 屋簷 → 1 屋脊）
static func _prof(t: float) -> float:
	return t * (0.62 + 0.38 * t)


## 屋頂的一面（轉 deg 度後朝 +Z）：t 從 ta 到 tb，離中心 b0→b1、半寬 ha0→ha1；四角翹起 lift
static func _face(k: TownKit, deg: float, b0: float, b1: float, ha0: float, ha1: float, ta: float, tb: float, y: float, rise: float, lift: float) -> void:
	k.push_at(Vector3.ZERO, deg)
	var rows := maxi(roundi((tb - ta) * 5.0), 1)
	var cols := 8 if lift > 0.0 else 1
	var pt := func(i: int, j: int) -> Vector3:
		var s := float(i) / rows
		var t := lerpf(ta, tb, s)
		var u := float(j) / cols * 2.0 - 1.0
		return Vector3(u * lerpf(ha0, ha1, s), y + _prof(t) * rise + lift * pow(absf(u), 4.0) * pow(1.0 - t, 3.0), lerpf(b0, b1, s))
	var ln := Vector2(b0 - b1, rise * (tb - ta)).length()
	for i in rows:
		for j in cols:
			var p := [pt.call(i, j), pt.call(i, j + 1), pt.call(i + 1, j + 1), pt.call(i + 1, j)]
			var n: Vector3 = (p[1] - p[0] as Vector3).cross(p[3] - p[0] as Vector3).normalized()
			if n.y < 0.0:
				n = -n
			var v0 := ln * i / rows
			var v1 := ln * (i + 1) / rows
			k.quad(L.TILE, p, n, [Vector2(p[0].x, v0), Vector2(p[1].x, v0), Vector2(p[2].x, v1), Vector2(p[3].x, v1)])
			if i == 0 and ta == 0.0:
				# 簷口：瓦當一條、底下朱紅椽子板
				var d1 := Vector3(0, -0.13, 0)
				var d2 := Vector3(0, -0.30, -0.10)
				k.quad(L.TILE, [p[0], p[1], p[1] + d1, p[0] + d1], Vector3.BACK, [Vector2(p[0].x, 0), Vector2(p[1].x, 0), Vector2(p[1].x, 0.13), Vector2(p[0].x, 0.13)], Color(1, 1, 1) * 0.95)
				k.quad(L.REDWALL, [p[0] + d1, p[1] + d1, p[1] + d2, p[0] + d2], Vector3.BACK, [Vector2(p[0].x, 0), Vector2(p[1].x, 0), Vector2(p[1].x, 0.2), Vector2(p[0].x, 0.2)], RED * 0.85)
				k.quad(L.WOOD, [p[0] + d2, p[1] + d2, p[2] + d1, p[3] + d1], -n, [Vector2(p[0].z, p[0].x), Vector2(p[1].z, p[1].x), Vector2(p[2].z, p[2].x), Vector2(p[3].z, p[3].x)], TIMBER * 0.8)
	k.pop()


## 四個角（或山牆邊）的戧脊：從 (x0, z0) 到 (x1, z1)
static func _ridge(k: TownKit, x0: float, z0: float, x1: float, z1: float, ta: float, tb: float, y: float, rise: float, lift: float, r := 0.26) -> void:
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var prev := Vector3.ZERO
			for i in 4:
				var s := i / 3.0
				var t := lerpf(ta, tb, s)
				var p := Vector3(sx * lerpf(x0, x1, s), y + _prof(t) * rise + lift * pow(1.0 - t, 3.0) + 0.06, sz * lerpf(z0, z1, s))
				if i > 0:
					k.beam(prev, p, r, r, Color.WHITE * 0.74, L.TILE)
				prev = p


## 歇山／廡殿頂。w × d 是牆身，y 牆頂；over 出簷；tk：側面屋頂收到哪裡（1 = 廡殿，0.5 左右 = 歇山，上面露出三角山花）
static func _roof(k: TownKit, w: float, d: float, y: float, rise: float, over := 1.1, tk := 0.5, lift := 0.55) -> void:
	var turn := d > w
	if turn:
		k.push_at(Vector3.ZERO, 90.0)
		var q := w
		w = d
		d = q
	var hw := w * 0.5 + over
	var hd := d * 0.5 + over
	var y0 := y - _prof(over / hd) * rise + 0.12
	var hr := maxf(hw - hd * tk, 0.1)
	var dk := hd * (1.0 - tk)
	for a: float in [0.0, 180.0]:
		_face(k, a, hd, dk, hw, hr, 0.0, tk, y0, rise, lift)
		if tk < 0.99:
			_face(k, a, dk, 0.0, hr, hr, tk, 1.0, y0, rise, 0.0)
		_face(k, a + 90.0, hw, hr, hd, dk, 0.0, tk, y0, rise, lift)
	if tk < 0.99:
		for s: float in [-1.0, 1.0]:
			_pediment(k, s * (hr - 0.22), s, dk, tk, y0, rise)
		_ridge(k, hr - 0.06, dk, hr - 0.06, 0.0, tk, 1.0, y0, rise, 0.0)
	_ridge(k, hw, hd, hr, dk, 0.0, tk, y0, rise, lift)
	_main_ridge(k, hr, y0 + rise)
	if turn:
		k.pop()


## 正脊與兩端的脊獸（簡化成往內彎的角）
static func _main_ridge(k: TownKit, hr: float, y: float) -> void:
	k.box(L.TILE, Vector3(-hr, y - 0.15, -0.15), Vector3(hr, y + 0.32, 0.15), Color.WHITE * 0.72, 1, "-y")
	k.box(L.TILE, Vector3(-hr, y + 0.32, -0.2), Vector3(hr, y + 0.42, 0.2), Color.WHITE * 0.95, 0)
	for s: float in [-1.0, 1.0]:
		k.box(L.TILE, Vector3(s * hr - 0.24, y - 0.1, -0.17), Vector3(s * hr + 0.24, y + 0.78, 0.17), Color.WHITE * 0.66, 1)
		k.beam(Vector3(s * hr + s * 0.05, y + 0.7, 0), Vector3(s * (hr - 0.32), y + 1.12, 0), 0.24, 0.24, Color.WHITE * 0.66, L.TILE)


## 山花（歇山頂側面的三角）
static func _pediment(k: TownKit, x: float, s: float, dk: float, tk: float, y: float, rise: float, layer: int = L.REDWALL, tint := RED) -> void:
	var rows := 3
	for i in rows:
		var a := float(i) / rows
		var b := float(i + 1) / rows
		var ya := y + _prof(lerpf(tk, 1.0, a)) * rise
		var yb := y + _prof(lerpf(tk, 1.0, b)) * rise
		var za := dk * (1.0 - a)
		var zb := dk * (1.0 - b)
		k.quad(layer, [Vector3(x, ya, -za), Vector3(x, ya, za), Vector3(x, yb, zb), Vector3(x, yb, -zb)], Vector3(s, 0, 0), [Vector2(-za, -ya), Vector2(za, -ya), Vector2(zb, -yb), Vector2(-zb, -yb)], tint)


## 圍著牆身一圈的腰簷：內緣 w × d，往外伸 out，屋簷在 y、內緣高 rise
static func _skirt(k: TownKit, w: float, d: float, y: float, out: float, rise: float, lift := 0.4) -> void:
	for i in 4:
		var a := d if i % 2 == 0 else w
		var b := w if i % 2 == 0 else d
		_face(k, i * 90.0, a * 0.5 + out, a * 0.5, b * 0.5 + out, b * 0.5, 0.0, 1.0, y, rise, lift)
	_ridge(k, w * 0.5 + out, d * 0.5 + out, w * 0.5, d * 0.5, 0.0, 1.0, y, rise, lift)
	k.box(L.TILE, Vector3(-w * 0.5 - 0.12, y + rise - 0.05, -d * 0.5 - 0.12), Vector3(w * 0.5 + 0.12, y + rise + 0.16, d * 0.5 + 0.12), Color.WHITE * 0.72, 0, "-y")


## 兩坡頂（民房）：有弧度的瓦頂，兩端是山牆；屋脊沿 x
static func _gable(k: TownKit, w: float, d: float, y: float, rise: float, over := 0.7, side := 0.35, wall: int = L.PLASTER, tint := Color.WHITE) -> void:
	var hd := d * 0.5 + over
	var hw := w * 0.5 + side
	var y0 := y - _prof(over / hd) * rise + 0.1
	for a: float in [0.0, 180.0]:
		_face(k, a, hd, 0.0, hw, hw, 0.0, 1.0, y0, rise, 0.0)
	for s: float in [-1.0, 1.0]:
		_pediment(k, s * w * 0.5, s, hd, 0.0, y0 - 0.1, rise, wall, tint)
	_ridge(k, hw - 0.08, hd, hw - 0.08, 0.0, 0.0, 1.0, y0, rise, 0.0, 0.2)
	k.box(L.TILE, Vector3(-hw, y0 + rise - 0.1, -0.13), Vector3(hw, y0 + rise + 0.24, 0.13), Color.WHITE * 0.74, 0, "-y")
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * (hw - 0.5), y0 + rise + 0.2, 0), Vector3(s * (hw + 0.12), y0 + rise + 0.48, 0), 0.22, 0.2, Color.WHITE * 0.68, L.TILE)


## 朱紅柱
static func _column(k: TownKit, x: float, z: float, y0: float, y1: float, r := 0.17) -> void:
	k.cyl(L.ASHLAR, Vector3(x, y0, z), r * 1.6, r * 1.4, 0.16, 8, STONE)
	k.cyl(L.REDWALL, Vector3(x, y0 + 0.1, z), r, r * 0.94, y1 - y0 - 0.1, 8, RED, false)


## 一層牆身：柱、樑、柱間的格子窗；front 是正面中央幾間做成門（0 = 沒有門）；style red／white／wood
static func _storey(k: TownKit, w: float, d: float, y: float, h: float, style: String, doors := 1, dado := 0.9) -> void:
	var hw := w * 0.5
	var hd := d * 0.5
	var tone: Color = WHITES[k.rng.randi() % 3]
	var post := RED if style != "wood" else TIMBER
	var pl: int = L.REDWALL if style != "wood" else L.WOOD
	k.box(L.REDWALL if style == "red" else L.PLASTER, Vector3(-hw, y, -hd), Vector3(hw, y + h, hd), RED * 0.95 if style == "red" else tone, -1, "-y+y")
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		k.push_at(Vector3(0, y, hd if side % 2 == 0 else hw))
		var n := maxi(roundi(fw / 2.5), 1)
		if n % 2 == 0 and side == 0 and doors > 0:
			n += 1
		var bw := fw / n
		k.box(pl, Vector3(-fw * 0.5, h - 0.34, 0), Vector3(fw * 0.5, h, 0.12), post, 0, "-z")
		k.box(pl, Vector3(-fw * 0.5, h - 0.62, 0), Vector3(fw * 0.5, h - 0.5, 0.07), post * 0.9, 0, "-z")
		if dado > 0.0:
			k.box(L.BRICK, Vector3(-fw * 0.5, 0, 0), Vector3(fw * 0.5, dado, 0.05), BRICK * 0.86, -1, "-z-y")
		for i in n + 1:
			var x := clampf(-fw * 0.5 + i * bw, -fw * 0.5 + 0.1, fw * 0.5 - 0.1)
			k.box(pl, Vector3(x - 0.11, 0, 0), Vector3(x + 0.11, h, 0.12), post, 1, "-z-y+y")
			if style == "red" and i < n:
				# 斗拱：柱頭之間一小塊
				k.box(pl, Vector3(x + bw * 0.5 - 0.25, h - 0.34, 0.1), Vector3(x + bw * 0.5 + 0.25, h - 0.06, 0.34), post * 0.8, 0, "-z")
		for i in n:
			var x := (i + 0.5 - n * 0.5) * bw
			if side == 0 and absf(x) < doors * bw * 0.5:
				var s := minf((h - 0.75) / 2.375, (bw - 0.2) / 2.0)
				k.decor("red_door" if style != "wood" else "farm_door", Vector3(x, 1.19 * s if style != "wood" else 1.05, 0.06), Vector3.RIGHT, s if style != "wood" else 1.0)
			elif side != 2 or style == "red":
				var id := "lattice" if style != "wood" else "bars"
				k.decor(id, Vector3(x, dado + (h - 0.62 - dado) * 0.5, 0.02), Vector3.RIGHT, minf((bw - 0.3) / 1.375, (h - 0.7 - dado) / 1.06))
		k.pop()
		k.pop()


# ---------------------------------------------------------------------------
# 街屋、民居、院落
# ---------------------------------------------------------------------------
## 臨街店鋪（兩層樓閣）：一樓前面一排柱廊、腰簷；二樓有欄杆陽台、歇山頂。shop 招牌、awning 同 A 國
static func shop(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 11.0)
	var d: float = o.get("d", 8.0)
	var h := 3.3
	k.box(L.ASHLAR, Vector3(-w * 0.5 - 1.5, -1.0, -d * 0.5 - 0.5), Vector3(w * 0.5 + 1.5, 0.28, d * 0.5 + 1.7), STONE, -1, "-y")
	k.col_box(Vector3(-w * 0.5, 0, -d * 0.5), Vector3(w * 0.5, 7.0, d * 0.5))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, d * 0.5 + 2.4)))
	k.col_ramp(Vector3(0, 0, -w * 0.5 - 1.5), Vector3(0.7, 0.28, w * 0.5 + 1.5))
	k.pop()
	k.col_box(Vector3(-w * 0.5 - 1.5, -0.5, -d * 0.5 - 0.5), Vector3(w * 0.5 + 1.5, 0.28, d * 0.5 + 1.7))
	_storey(k, w, d, 0.28, h, "white", 1)
	var n := maxi(roundi(w / 3.0), 2)
	for i in n + 1:
		var x := -w * 0.5 - 1.0 + i * (w + 2.0) / n
		_column(k, x, d * 0.5 + 1.25, 0.28, h - 0.05)
		k.col_cyl(Vector3(x, 0, d * 0.5 + 1.25), 0.2, 3.0)
	k.box(L.REDWALL, Vector3(-w * 0.5 - 1.15, h - 0.32, d * 0.5 + 1.15), Vector3(w * 0.5 + 1.15, h - 0.02, d * 0.5 + 1.35), RED, 0)
	_skirt(k, w - 0.6, d - 0.6, h - 0.12, 2.1, 1.15)
	# 二樓
	var y := h + 1.1
	_storey(k, w - 1.2, d - 1.2, y, 2.6, "red" if o.get("red", true) else "white", 0, 0.0)
	_railing(k, w - 0.4, d - 0.4, y + 0.05)
	_roof(k, w - 1.2, d - 1.2, y + 2.6, d * 0.46, 1.25, 0.5)
	if o.get("shop", "") != "":
		var sx: float = o.get("sign_x", w * 0.5 - 1.2)
		k.beam(Vector3(sx, h - 0.45, d * 0.5 + 1.2), Vector3(sx, h - 0.45, d * 0.5 + 2.6), 0.09, 0.09, TIMBER)
		for s: float in [-1.0, 1.0]:
			k.decor(o["shop"], Vector3(sx + s * 0.02, h - 1.0, d * 0.5 + 2.1), Vector3(0, 0, -s), 1.15)
	k.decor("plaque", Vector3(0, h - 0.45, d * 0.5 + 1.4), Vector3.RIGHT, 1.15)
	for s: float in [-1.0, 1.0]:
		_lantern(k, Vector3(s * w * 0.27, h - 0.42, d * 0.5 + 1.35))
	if o.has("awning"):
		var a: Array = o["awning"]
		k.push_at(Vector3(a[0], 0, d * 0.5 + 1.4))
		TownPartsA.lean_to(k, {"w": a[1], "d": 2.6, "h": 2.75, "roof": "cloth", "cloth": a[2]})
		k.pop()


static func _lantern(k: TownKit, p: Vector3) -> void:
	k.cyl(L.WOOD, p + Vector3(0, -0.12, 0), 0.02, 0.02, 0.14, 4, TIMBER * 0.6)
	k.blob(L.REDWALL, p + Vector3(0, -0.36, 0), Vector3(0.2, 0.25, 0.2), Color(1.0, 0.62, 0.5), 8, 5)


## 朱紅欄杆一圈（w × d）
static func _railing(k: TownKit, w: float, d: float, y: float, layer: int = L.REDWALL, tint := RED) -> void:
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		k.push_at(Vector3(0, y, (d if side % 2 == 0 else w) * 0.5))
		_rail(k, fw, layer, tint)
		k.pop()
		k.pop()


static func _rail(k: TownKit, fw: float, layer: int, tint: Color, h := 0.85) -> void:
	for yy: float in [0.12, h * 0.55, h]:
		k.box(layer, Vector3(-fw * 0.5, yy - 0.05, -0.05), Vector3(fw * 0.5, yy + 0.04, 0.05), tint, 0)
	var n := maxi(roundi(fw / 1.5), 1)
	for i in n + 1:
		var x := -fw * 0.5 + i * fw / n
		k.box(layer, Vector3(x - 0.08, 0, -0.08), Vector3(x + 0.08, h + 0.14, 0.08), tint * 1.05, 1, "-y")


## 平房或兩層民居：磚腳、灰泥牆、灰瓦兩坡頂。style white／wood
static func house(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 9.0)
	var d: float = o.get("d", 5.5)
	var f: int = o.get("floors", 1)
	var style: String = o.get("style", "wood")
	k.box(L.ASHLAR, Vector3(-w * 0.5 - 0.35, -1.0, -d * 0.5 - 0.35), Vector3(w * 0.5 + 0.35, 0.2, d * 0.5 + 0.6), STONE * 0.9, -1, "-y")
	k.col_box(Vector3(-w * 0.5, -0.5, -d * 0.5), Vector3(w * 0.5, 3.0 * f, d * 0.5))
	var y := 0.2
	for i in f:
		_storey(k, w - 0.3 * i, d - 0.3 * i, y, 2.8, style, 1 if i == 0 else 0, 0.9 if i == 0 else 0.0)
		y += 2.8
		if i < f - 1:
			_skirt(k, w - 0.5, d - 0.5, y - 0.35, 1.0, 0.55, 0.0)
	if o.get("hip", false):
		_roof(k, w, d, y, d * 0.5, 0.9, 0.5, 0.35)
	else:
		_gable(k, w, d, y, d * 0.5, 0.75, 0.4, L.PLASTER, WHITES[1])


## 四合院：灰白院牆＋小門樓，北面正房、東西廂房。kind town（一般人家）／barracks（兵營，木色、院裡放兵器架）／village（村莊：灰磚院牆，三面都是農舍，不用白牆）
static func court(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 17.5)
	var d: float = o.get("d", 13.0)
	var hw := w * 0.5
	var hd := d * 0.5
	var barr: bool = o.get("kind", "town") == "barracks"
	var vil: bool = o.get("kind", "town") == "village"
	for s: Array in [[0.0, -hd, w, 0.0], [-hw, 0.0, d, 90.0], [hw, 0.0, d, 90.0], [-hw * 0.5 - 0.65, hd, hw - 1.3, 0.0], [hw * 0.5 + 0.65, hd, hw - 1.3, 0.0]]:
		k.push_at(Vector3(s[0], 0, s[1]), s[3])
		_yard_wall(k, s[2], barr or vil)
		k.pop()
	# 小門樓
	k.push_at(Vector3(0, 0, hd))
	for s: float in [-1.0, 1.0]:
		k.box(L.BRICK, Vector3(s * 1.4 - 0.3, -0.5, -0.4), Vector3(s * 1.4 + 0.3, 2.7, 0.4), BRICK, -1, "-y")
		k.col_box(Vector3(s * 1.4 - 0.3, -0.5, -0.4), Vector3(s * 1.4 + 0.3, 2.7, 0.4))
		k.push_at(Vector3(s * 1.08, 0, -0.2), s * 70.0)
		k.box(L.PLANK, Vector3(minf(0, -s * 1.0), 0.05, -0.04), Vector3(maxf(0, -s * 1.0), 2.3, 0.04), Color(0.8, 0.7, 0.64))
		k.pop()
	k.box(L.WOOD, Vector3(-1.5, 2.45, -0.3), Vector3(1.5, 2.75, 0.3), TIMBER, 0)
	_gable(k, 3.4, 1.0, 2.75, 0.75, 0.45, 0.15, L.BRICK, BRICK)
	k.pop()
	var st := "wood" if barr or k.rng.randf() < 0.6 else "white"
	var up := "mud" if k.rng.randf() < 0.5 else "plank"
	k.push_at(Vector3(0, 0, -hd + 2.75))
	if vil:
		farm(k, {"w": w * 0.52, "d": 4.3, "upper": up})
	else:
		house(k, {"w": w * 0.52, "d": 4.3, "style": st})
	k.pop()
	for s: float in [-1.0, 1.0]:
		if not barr and k.rng.randf() < 0.18:
			continue
		k.push_at(Vector3(s * (hw - 2.3), 0, hd * 0.18), -s * 90.0)
		if vil:
			farm(k, {"w": d * 0.50, "d": 3.4, "upper": up, "roof": "tile" if s < 0.0 else "shake"})
		else:
			house(k, {"w": d * 0.50, "d": 3.4, "style": st})
		k.pop()
	k.push_at(Vector3(k.rng.randf_range(-1.5, 1.5), 0, 1.0), k.rng.randf() * 90.0)
	if barr:
		TownPartsA.rack(k, {"w": 2.4})
	elif k.rng.randf() < 0.7:
		TownPartsA.clutter(k, {"n": 3})
	k.pop()


static func _yard_wall(k: TownKit, ln: float, plain: bool) -> void:
	var hl := ln * 0.5
	k.box(L.BRICK, Vector3(-hl, -0.8, -0.17), Vector3(hl, 0.8, 0.17), BRICK * 0.9, -1, "-y+y")
	k.box(L.BRICK if plain else L.PLASTER, Vector3(-hl, 0.8, -0.14), Vector3(hl, 2.0, 0.14), BRICK if plain else WHITES[1], -1, "-y+y")
	for s: float in [-1.0, 1.0]:
		k.quad(L.TILE, [Vector3(-hl, 1.95, s * 0.36), Vector3(hl, 1.95, s * 0.36), Vector3(hl, 2.28, 0), Vector3(-hl, 2.28, 0)], Vector3(0, 0.7, s), [Vector2(-hl, 0), Vector2(hl, 0), Vector2(hl, 0.48), Vector2(-hl, 0.48)])
	k.box(L.TILE, Vector3(-hl, 2.22, -0.08), Vector3(hl, 2.36, 0.08), Color.WHITE * 0.72, 0, "-y")
	k.col_box(Vector3(-hl, -0.5, -0.2), Vector3(hl, 2.3, 0.2))


## 農舍（村莊）：毛石基腳、下半灰白舊磚、上半木板或斑駁土牆；roof tile／shake／thatch。不用整片白牆（Leo 2026-12-24）
static func farm(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 10.0)
	var d: float = o.get("d", 5.6)
	var hw := w * 0.5
	var hd := d * 0.5
	var h := 3.0
	var mud: bool = o.get("upper", "plank") == "mud"
	k.box(L.RUBBLE, Vector3(-hw - 0.12, -1.0, -hd - 0.12), Vector3(hw + 0.12, 0.3, hd + 0.12), STONE * 0.86, -1, "-y")
	k.box(L.BRICK, Vector3(-hw, 0.3, -hd), Vector3(hw, 1.35, hd), BRICK, -1, "-y+y")
	var ul: int = L.PLASTER if mud else L.PLANK
	var ut := Color(0.76, 0.66, 0.52) if mud else Color(0.98, 0.90, 0.82)
	k.box(ul, Vector3(-hw + 0.04, 1.35, -hd + 0.04), Vector3(hw - 0.04, h, hd - 0.04), ut, -1, "-y+y")
	k.col_box(Vector3(-hw, -0.5, -hd), Vector3(hw, h, hd))
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		k.push_at(Vector3(0, 0, hd if side % 2 == 0 else hw))
		k.box(L.WOOD, Vector3(-fw * 0.5, 1.28, -0.02), Vector3(fw * 0.5, 1.42, 0.06), TIMBER, 0, "-z")
		k.box(L.WOOD, Vector3(-fw * 0.5, h - 0.2, -0.02), Vector3(fw * 0.5, h, 0.08), TIMBER, 0, "-z")
		var n := maxi(roundi(fw / 2.6), 2)
		for i in n + 1:
			var x := clampf(-fw * 0.5 + i * fw / n, -fw * 0.5 + 0.1, fw * 0.5 - 0.1)
			k.box(L.WOOD, Vector3(x - 0.1, 0.3, -0.02), Vector3(x + 0.1, h, 0.07), TIMBER, 1, "-z-y+y")
		for i in n:
			var x := (i + 0.5 - n * 0.5) * fw / n
			if side == 0 and i == n / 2:
				k.decor("farm_door", Vector3(x, 1.12, 0.07))
				k.box(L.ASHLAR, Vector3(x - 0.9, -0.3, 0), Vector3(x + 0.9, 0.16, 0.8), STONE, -1, "-y-z")
			elif side == 0 or (side != 2 and i == 0):
				k.decor("bars", Vector3(x, 1.85, 0.0))
		k.pop()
		k.pop()
	var roof: String = o.get("roof", "tile")
	var rise := d * (0.48 if roof == "tile" else 0.58)
	if roof == "tile":
		_gable(k, w, d, h, rise, 0.75, 0.45, ul, ut)
	else:
		k.gable(TownPartsA.ROOFS[roof], w + 1.0, d, h, rise, 0.7, 0.36 if roof == "thatch" else 0.14, Color.WHITE * k.rng.randf_range(0.86, 0.98))
		for s: float in [-1.0, 1.0]:
			k.tri(ul, Vector3(s * hw, h, -hd), Vector3(s * hw, h, hd), Vector3(s * hw, h + rise, 0), Vector3(s, 0, 0), Vector2(-hd, -h), Vector2(hd, -h), Vector2(0, -h - rise), ut)
	if o.has("shed"):
		# 側邊搭的茅草或木板棚
		k.push_at(Vector3(hw, 0, 0), 90.0)
		TownPartsA.lean_to(k, {"w": d - 0.5, "d": 2.4, "h": 2.5, "roof": o["shed"]})
		k.push_at(Vector3(0.6, 0, 0.75))
		TownPartsA.woodpile(k, {})
		k.pop()
		k.pop()


# ---------------------------------------------------------------------------
# 大殿
# ---------------------------------------------------------------------------
## 領主大廳、主殿：石台基、外圍柱廊、重簷。w × d 是殿身（不含柱廊）；base 台基高
static func hall(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 20.0)
	var d: float = o.get("d", 10.0)
	var b: float = o.get("base", 1.3)
	var h1: float = o.get("h", 4.6)
	var out := 2.4
	var pw := w * 0.5 + out + 1.0
	var pd := d * 0.5 + out + 1.2
	k.frustum(L.ASHLAR, Vector2(-pw - 0.25, -pd - 0.25), Vector2(pw + 0.25, pd + 0.25), -1.0, Vector2(-pw, -pd), Vector2(pw, pd), b, STONE)
	k.box(L.ASHLAR, Vector3(-pw - 0.12, b - 0.22, -pd - 0.12), Vector3(pw + 0.12, b, pd + 0.12), STONE * 1.08)
	k.col_box(Vector3(-w * 0.5, b, -d * 0.5), Vector3(w * 0.5, b + h1 + 4.0, d * 0.5))
	# 台基的石欄杆，正面中央留階梯
	var sw := minf(w * 0.36, 7.0)
	for side in 4:
		var fw := pw * 2.0 if side % 2 == 0 else pd * 2.0
		k.push_at(Vector3.ZERO, side * 90.0)
		var z := pd if side % 2 == 0 else pw
		if side == 0:
			var seg := (fw - sw) * 0.5
			for s: float in [-1.0, 1.0]:
				k.push_at(Vector3(s * (sw + seg) * 0.5, b, z - 0.12))
				_rail(k, seg, L.ASHLAR, STONE * 1.06, 0.9)
				k.col_box(Vector3(-seg * 0.5, 0, -0.1), Vector3(seg * 0.5, 1.0, 0.1))
				k.pop()
		else:
			k.push_at(Vector3(0, b, z - 0.12))
			_rail(k, fw, L.ASHLAR, STONE * 1.06, 0.9)
			k.col_box(Vector3(-fw * 0.5, 0, -0.1), Vector3(fw * 0.5, 1.0, 0.1))
			k.pop()
		k.pop()
	k.push_at(Vector3(0, 0, pd))
	TownPartsA.steps(k, sw - 0.6, b, b * 2.2)
	k.pop()
	_storey(k, w, d, b, h1, "red", 3, 0.0)
	# 外圍柱廊
	var ox := w * 0.5 + out - 0.35
	var oz := d * 0.5 + out - 0.35
	var y1 := b + h1 - 0.75
	var nx := roundi(ox * 2.0 / 3.0)
	var nz := maxi(roundi(oz * 2.0 / 3.2), 2)
	for s: float in [-1.0, 1.0]:
		for i in nx + 1:
			_column(k, -ox + i * ox * 2.0 / nx, s * oz, b, y1, 0.22)
			k.col_cyl(Vector3(-ox + i * ox * 2.0 / nx, b, s * oz), 0.26, 3.0)
		for i in range(1, nz):
			_column(k, s * ox, -oz + i * oz * 2.0 / nz, b, y1, 0.22)
		k.box(L.REDWALL, Vector3(-ox - 0.2, y1 - 0.4, s * oz - 0.12), Vector3(ox + 0.2, y1, s * oz + 0.12), RED * 0.92, 0)
		k.box(L.REDWALL, Vector3(s * ox - 0.12, y1 - 0.4, -oz), Vector3(s * ox + 0.12, y1, oz), RED * 0.92, 2)
	k.box(L.WOOD, Vector3(-ox, y1 + 0.04, -oz), Vector3(ox, y1 + 0.1, oz), TIMBER * 0.7, 0)
	_skirt(k, w - 0.8, d - 0.8, y1 + 0.02, out + 0.95, 1.9, 0.7)
	var y := y1 + 1.85
	_storey(k, w - 1.4, d - 1.4, y, 1.7, "red", 0, 0.0)
	_roof(k, w - 1.4, d - 1.4, y + 1.7, d * 0.62, 1.9, o.get("tk", 0.5), 0.8)
	k.decor("plaque", Vector3(0, y + 0.85, d * 0.5 - 0.7 + 0.42), Vector3.RIGHT, 2.0)


# ---------------------------------------------------------------------------
# 城牆、城門、角樓（都是下寬上窄）
# ---------------------------------------------------------------------------
## 一段城牆：參數同 A 國；skin 外皮；outer／inner 外側、內側往上收進多少公尺
static func wall(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o.get("h", 6.5)
	var t: float = o.get("t", 2.8)
	var sk: Array = SKINS[o.get("skin", "red")]
	var bo: float = o.get("outer", h * 0.26)
	var bi: float = o.get("inner", h * 0.09)
	var hl := ln * 0.5
	var ht := t * 0.5
	k.frustum(sk[0], Vector2(-hl, -ht - bo), Vector2(hl, ht + bi), 0.0, Vector2(-hl, -ht), Vector2(hl, ht), h, sk[1])
	k.box(L.ASHLAR, Vector3(-hl, -1.5, -ht - bo - 0.15), Vector3(hl, 0.55, ht + bi + (0.12 if bi > 0.0 else 0.0)), STONE * 0.74, -1, "-y")
	k.box(L.PAVE, Vector3(-hl, h - 0.02, -ht), Vector3(hl, h + 0.03, ht), Color.WHITE * 0.9, -1, "-y-x+x-z+z")
	k.crenels(sk[0], -hl, hl, h, -ht + 0.18, 0.5, sk[1])
	k.box(L.ASHLAR, Vector3(-hl, h - 0.3, -ht - 0.12), Vector3(hl, h, -ht + 0.05), STONE * 0.8)
	k.box(L.ASHLAR, Vector3(-hl, h - 0.22, ht - 0.05), Vector3(hl, h, ht + 0.12), STONE * 0.86)
	k.col_box(Vector3(-hl, h, -ht - 0.1), Vector3(hl, h + 2.2, -ht + 0.42))
	if o.get("rail", false):
		var skip: Vector2 = o.get("rail_gap", Vector2(999, 999))
		var m := maxi(roundi(ln / 1.8), 1)
		for i in m:
			var x := -hl + (i + 0.5) * ln / m
			if x > skip.x and x < skip.y:
				continue
			k.push_at(Vector3(x, h, ht - 0.12))
			_rail(k, ln / m, L.WOOD if o.get("skin") == "rock" else L.ASHLAR, STONE, 0.9)
			k.col_box(Vector3(-ln / m * 0.5, 0, -0.08), Vector3(ln / m * 0.5, 1.1, 0.08))
			k.pop()


## 角樓：斜墩台，上面 pav = 有欄杆的瞭望樓、flat = 只有城垛
static func tower(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 3.4)
	var h: float = o.get("h", 8.5)
	var b := h * 0.20
	var sk: Array = SKINS[o.get("skin", "red")]
	k.frustum(sk[0], Vector2(-r - b, -r - b), Vector2(r + b, r + b), 0.0, Vector2(-r, -r), Vector2(r, r), h, sk[1])
	k.box(L.ASHLAR, Vector3(-r - b - 0.15, -1.5, -r - b - 0.15), Vector3(r + b + 0.15, 0.55, r + b + 0.15), STONE * 0.74, -1, "-y")
	k.box(L.ASHLAR, Vector3(-r - 0.15, h - 0.3, -r - 0.15), Vector3(r + 0.15, h + 0.02, r + 0.15), STONE * 0.84)
	for i in 4:
		k.push_at(Vector3.ZERO, i * 90.0)
		k.crenels(sk[0], -r, r, h, r - 0.22, 0.44, sk[1])
		k.pop()
	if o.get("top", "pav") == "pav":
		_pavilion(k, r * 2.0 - 1.9, r * 2.0 - 1.9, h, false)


## 城台上的木樓：一圈柱與格子窗、欄杆、歇山頂；big = 城門樓，多一層腰簷
static func _pavilion(k: TownKit, w: float, d: float, y: float, big: bool) -> void:
	k.box(L.ASHLAR, Vector3(-w * 0.5 - 0.3, y - 0.1, -d * 0.5 - 0.3), Vector3(w * 0.5 + 0.3, y + 0.3, d * 0.5 + 0.3), STONE, -1, "-y")
	_storey(k, w, d, y + 0.3, 2.7, "red", 1 if big else 0, 0.0)
	var top := y + 3.0
	if big:
		_skirt(k, w - 0.6, d - 0.6, top - 0.3, 1.7, 1.0, 0.5)
		_storey(k, w - 1.2, d - 1.2, top + 0.6, 1.9, "red", 0, 0.0)
		_railing(k, w - 0.5, d - 0.5, top + 0.7)
		top += 2.5
		w -= 1.2
		d -= 1.2
	_roof(k, w, d, top, minf(w, d) * 0.58, 1.35, 0.5, 0.65)


## 城門：一整塊斜墩台、中間拱門洞、上面兩層城樓。城內在 +Z。w 墩台頂寬、h 墩台高；closed 關著
static func gate(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 17.0)
	var h: float = o.get("h", 7.6)
	var dp: float = o.get("d", 8.5)              # 頂部深
	var b := h * 0.22
	var sk: Array = SKINS[o.get("skin", "red")]
	var ow := 5.0
	var mid := ow + 2.4
	k.arch_wall(sk[0], mid, h, dp + b * 2.0, ow, 2.9, 5.1, sk[1], b)
	for s: float in [-1.0, 1.0]:
		var x0 := s * mid * 0.5
		var a := Vector2(minf(x0, s * (w * 0.5 + b)), maxf(x0, s * (w * 0.5 + b)))
		var c := Vector2(minf(x0, s * w * 0.5), maxf(x0, s * w * 0.5))
		k.frustum(sk[0], Vector2(a.x, -dp * 0.5 - b), Vector2(a.y, dp * 0.5 + b), 0.0, Vector2(c.x, -dp * 0.5), Vector2(c.y, dp * 0.5), h, sk[1])
		var g0 := s * ow * 0.5
		k.box(L.ASHLAR, Vector3(minf(g0, s * (w * 0.5 + b + 0.15)), -1.5, -dp * 0.5 - b - 0.15), Vector3(maxf(g0, s * (w * 0.5 + b + 0.15)), 0.55, dp * 0.5 + b + 0.15), STONE * 0.74, -1, "-y")
		k.crenels(sk[0], -w * 0.5, w * 0.5, h, s * (dp * 0.5 - 0.22), 0.44, sk[1])
		k.push_at(Vector3.ZERO, 90.0)
		k.crenels(sk[0], -dp * 0.5, dp * 0.5, h, s * (w * 0.5 - 0.22), 0.44, sk[1])
		k.pop()
		k.box(L.ASHLAR, Vector3(-w * 0.5 - 0.12, h - 0.3, minf(s * dp * 0.5, s * (dp * 0.5 + 0.14))), Vector3(w * 0.5 + 0.12, h, maxf(s * dp * 0.5, s * (dp * 0.5 + 0.14))), STONE * 0.84)
		k.decor("plaque", Vector3(0, h - 1.0, s * (dp * 0.5 + 0.40)), Vector3(s, 0, 0), 1.7)
	if o.get("closed", false):
		k.decor("red_door", Vector3(0, 2.55, -0.02), Vector3.RIGHT, 2.5)
		k.box(L.REDWALL, Vector3(-ow * 0.5, 0, -0.3), Vector3(ow * 0.5, 5.1, -0.05), RED * 0.8)
		k.col_box(Vector3(-ow * 0.5, 0, -0.5), Vector3(ow * 0.5, 5.2, 0.2))
	else:
		for s: float in [-1.0, 1.0]:
			k.push_at(Vector3(s * (ow * 0.5 - 0.1), 0, 0.4), -s * 90.0)
			k.decor("red_door", Vector3(-s * 1.25, 1.5, 0.05), Vector3.RIGHT, 1.25)
			k.pop()
	_pavilion(k, w - 4.4, dp - 2.6, h, true)


## 高平台的擋土牆：沿 x 長 ln、高 h，低的那邊朝 +Z；頂上一排石欄杆
static func terrace(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o["h"]
	var hl := ln * 0.5
	k.frustum(L.BRICK, Vector2(-hl, -1.6), Vector2(hl, 0.9), -0.5, Vector2(-hl, -1.6), Vector2(hl, 0.1), h, Color(0.58, 0.58, 0.61))
	k.box(L.ASHLAR, Vector3(-hl, h - 0.25, -1.6), Vector3(hl, h + 0.03, 0.25), STONE)
	k.push_at(Vector3(0, h, 0))
	_rail(k, ln, L.ASHLAR, STONE * 1.06, 0.95)
	k.col_box(Vector3(-hl, 0, -0.12), Vector3(hl, 1.1, 0.12))
	k.pop()


## 大石階：最上階貼著 z = 0、往 +Z 下來，中間一段平台，兩側石欄杆；馬也上得去
static func stairs(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 8.0)
	var h: float = o["h"]
	var run: float = o.get("run", h * 2.4)
	var hw := w * 0.5
	var flat := 2.0
	var part := (run - flat) * 0.5
	k.box(L.PAVE, Vector3(-hw, -0.3, -1.6), Vector3(hw, h, 0.02), Color.WHITE, -1, "-y")
	k.col_box(Vector3(-hw, -0.3, -1.6), Vector3(hw, h, 0.02))
	for f in 2:
		var z0 := f * (part + flat)
		var y1 := h if f == 0 else h * 0.5
		var n := roundi(h * 0.5 / 0.2)
		for i in n:
			k.box(L.PAVE, Vector3(-hw, -0.3, z0 + i * part / n), Vector3(hw, y1 - h * 0.5 * i / n, z0 + (i + 1) * part / n), Color.WHITE * (0.86 if i % 2 == 0 else 0.76), -1, "-y-z")
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, y1 - h * 0.5, z0 + part)))
		k.col_ramp(Vector3(0, 0, -hw), Vector3(part, h * 0.5, hw))
		k.pop()
	k.box(L.PAVE, Vector3(-hw, -0.3, part), Vector3(hw, h * 0.5, part + flat), Color.WHITE, -1, "-y-z")
	k.col_box(Vector3(-hw, -0.3, 0), Vector3(hw, h * 0.5, part + flat))
	var pts := [Vector2(-0.2, h), Vector2(part, h * 0.5), Vector2(part + flat, h * 0.5), Vector2(run, 0.0)]
	for s: float in [-1.0, 1.0]:
		var x := s * (hw + 0.2)
		for i in 3:
			var a := Vector3(x, pts[i].y, pts[i].x)
			var b := Vector3(x, pts[i + 1].y, pts[i + 1].x)
			# 側牆
			for q: float in [-0.25, 0.25]:
				k.quad(L.BRICK, [Vector3(x + q, -0.3, a.z), Vector3(x + q, -0.3, b.z), b + Vector3(q, 0.25, 0), a + Vector3(q, 0.25, 0)], Vector3(signf(q), 0, 0), [Vector2(a.z, 0.3), Vector2(b.z, 0.3), Vector2(b.z, -b.y), Vector2(a.z, -a.y)], Color(0.58, 0.58, 0.61))
			k.beam(a + Vector3(0, 0.25, 0), b + Vector3(0, 0.25, 0), 0.62, 0.2, STONE, L.ASHLAR)
			k.beam(a + Vector3(0, 1.0, 0), b + Vector3(0, 1.0, 0), 0.2, 0.16, STONE * 1.06, L.ASHLAR)
			var n := maxi(roundi((b.z - a.z) / 1.5), 1)
			for j in n + 1:
				var p := a.lerp(b, float(j) / n)
				k.box(L.ASHLAR, p + Vector3(-0.14, 0.2, -0.14), p + Vector3(0.14, 1.25, 0.14), STONE * 1.06, -1, "-y")
			k.col_hull(PackedVector3Array([Vector3(x - 0.2, -0.3, a.z), Vector3(x + 0.2, -0.3, a.z), Vector3(x - 0.2, -0.3, b.z), Vector3(x + 0.2, -0.3, b.z),
				a + Vector3(-0.2, 1.1, 0), a + Vector3(0.2, 1.1, 0), b + Vector3(-0.2, 1.1, 0), b + Vector3(0.2, 1.1, 0)]))


# ---------------------------------------------------------------------------
# 街上與田邊的東西
# ---------------------------------------------------------------------------
static func well(k: TownKit, o: Dictionary) -> void:
	k.cyl(L.PAVE, Vector3(0, -0.3, 0), 2.3, 2.2, 0.36, 8)
	k.cyl(L.BRICK, Vector3.ZERO, 1.1, 1.0, 0.85, 8, BRICK, false)
	k.cyl(L.ASHLAR, Vector3(0, 0.8, 0), 1.18, 1.18, 0.16, 8, STONE)
	k.cyl(L.WATER, Vector3(0, 0.93, 0), 0.78, 0.78, 0.05, 8, Color(0.6, 0.6, 0.65))
	k.col_cyl(Vector3.ZERO, 1.2, 1.2)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 1.15 - 0.09, 0, -0.09), Vector3(s * 1.15 + 0.09, 2.2, 0.09), TIMBER, 1, "-y")
	k.beam(Vector3(-1.45, 2.15, 0), Vector3(1.45, 2.15, 0), 0.14, 0.14, TIMBER)
	k.cyl(L.WOOD, Vector3(0.45, 1.35, 0), 0.15, 0.18, 0.3, 8, TIMBER)
	k.beam(Vector3(0.45, 2.1, 0), Vector3(0.45, 1.65, 0), 0.03, 0.03, Color(0.8, 0.74, 0.6))
	if o.get("roof", false):
		_gable(k, 2.8, 1.8, 2.25, 0.8, 0.4, 0.2, L.WOOD, TIMBER)


## 直幡：朱紅長布，桿頂橫木
static func banner(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 6.0)
	k.box(L.ASHLAR, Vector3(-0.35, -0.3, -0.35), Vector3(0.35, 0.35, 0.35), STONE, -1, "-y")
	k.cyl(L.WOOD, Vector3.ZERO, 0.09, 0.06, h, 6, TIMBER)
	k.beam(Vector3(-0.1, h - 0.35, 0), Vector3(1.0, h - 0.35, 0), 0.07, 0.07, TIMBER)
	for s: float in [-1.0, 1.0]:
		k.quad(L.CLOTH, [Vector3(0.12, h - 0.4, 0), Vector3(0.95, h - 0.4, 0), Vector3(0.95, h - 3.2, 0.12), Vector3(0.12, h - 3.0, 0.05)], Vector3(0, 0, s), [Vector2(0, 0), Vector2(0.8, 0), Vector2(0.8, 2.8), Vector2(0, 2.6)], Color(0.46, 0.09, 0.07))
		k.quad(L.CLOTH, [Vector3(0.12, h - 0.4, s * 0.02), Vector3(0.95, h - 0.4, s * 0.02), Vector3(0.95, h - 0.62, s * 0.02), Vector3(0.12, h - 0.62, s * 0.02)], Vector3(0, 0, s), [Vector2(0, 0), Vector2(0.8, 0), Vector2(0.8, 0.2), Vector2(0, 0.2)], Color(0.86, 0.66, 0.30))
	k.col_cyl(Vector3.ZERO, 0.3, 2.0)


## 微拱的木橋（沿 x 長 ln、寬 w），底面高度由格局的 y 給
static func bridge(k: TownKit, o: Dictionary) -> void:
	if o.get("arch", false):
		TownPartsX.arch_bridge(k, o)
		return
	var ln: float = o.get("ln", 9.0)
	var w: float = o.get("w", 3.6)
	var hw := w * 0.5
	const N := 8
	var top := func(i: int) -> float: return 0.06 + 0.62 * sin(PI * i / N)
	for i in N:
		var x0 := (float(i) / N - 0.5) * ln
		var x1 := (float(i + 1) / N - 0.5) * ln
		var a: float = top.call(i)
		var b: float = top.call(i + 1)
		var p := [Vector3(x0, a, -hw), Vector3(x1, b, -hw), Vector3(x1, b, hw), Vector3(x0, a, hw)]
		k.quad(L.PLANK, p, Vector3.UP, [Vector2(x0, -hw), Vector2(x1, -hw), Vector2(x1, hw), Vector2(x0, hw)], Color(1.0, 0.92, 0.84))
		var hull := PackedVector3Array(p)
		for q: Vector3 in p:
			hull.append(q - Vector3(0, 0.4, 0))
		k.col_hull(hull)
		for s: float in [-1.0, 1.0]:
			k.beam(Vector3(x0, a - 0.16, s * hw), Vector3(x1, b - 0.16, s * hw), 0.22, 0.34, TIMBER)
			for y: float in [0.5, 0.95]:
				k.beam(Vector3(x0, a + y, s * hw), Vector3(x1, b + y, s * hw), 0.09, 0.10, TIMBER * 1.08)
			if i % 2 == 0:
				k.box(L.WOOD, Vector3(x0 - 0.09, a - 0.2, s * hw - 0.09), Vector3(x0 + 0.09, a + 1.12, s * hw + 0.09), TIMBER, 1)
			if i == 2 or i == 6:
				k.box(L.WOOD, Vector3(x0 - 0.13, -1.4, s * (hw - 0.3) - 0.13), Vector3(x0 + 0.13, a, s * (hw - 0.3) + 0.13), TIMBER * 0.8, 1)
			k.col_box(Vector3(x0, minf(a, b), s * hw - 0.08), Vector3(x1, maxf(a, b) + 1.1, s * hw + 0.08))


## 站在大石階、木橋上的高度（local：零件自己的座標）；不在上面回傳 −INF。地面高度、居民與檢查都用這個
static func deck(id: String, o: Dictionary, local: Vector3) -> float:
	if id == "bridge":
		var ln: float = o.get("ln", 9.0)
		if absf(local.x) < ln * 0.5 and absf(local.z) < float(o.get("w", 3.6)) * 0.5:
			return 0.06 + 0.62 * sin(PI * (local.x / ln + 0.5))
	elif id == "dock":
		if absf(local.x) < float(o.get("w", 2.6)) * 0.5 and local.z > 0.0 and local.z < float(o.get("ln", 7.0)):
			return 0.3
	elif id == "stairs":
		var h: float = o["h"]
		var run: float = o.get("run", h * 2.4)
		if absf(local.x) < float(o.get("w", 8.0)) * 0.5 and local.z > -1.2 and local.z < run:
			var part := (run - 2.0) * 0.5
			return h - h * 0.5 * (clampf(local.z / part, 0.0, 1.0) + clampf((local.z - part - 2.0) / part, 0.0, 1.0))
	return -INF


## 水車小屋：屋子在原點、輪子在 −X 那側（要對著小溪）
static func mill(k: TownKit, _o: Dictionary) -> void:
	farm(k, {"w": 4.6, "d": 5.0, "roof": "shake"})
	mill_wheel(k)


## 水車的輪子：掛在小屋左邊（−X），慢慢轉
static func mill_wheel(k: TownKit) -> void:
	var r := 2.1
	var wk := TownKit.new()
	for x: float in [-0.45, 0.45]:
		for i in 12:
			var a := TAU * i / 12.0
			var b := TAU * (i + 1) / 12.0
			var pa := Vector3(x, cos(a) * r, sin(a) * r)
			wk.beam(pa, Vector3(x, cos(b) * r, sin(b) * r), 0.10, 0.22, TIMBER)
			if i % 2 == 0:
				wk.beam(Vector3(x, 0, 0), pa, 0.09, 0.12, TIMBER * 0.9)
	for i in 12:
		var a := TAU * i / 12.0
		wk.push(Transform3D(Basis(Vector3.RIGHT, a), Vector3.ZERO))
		wk.box(L.PLANK, Vector3(-0.5, r - 0.38, -0.05), Vector3(0.5, r + 0.12, 0.05), Color(0.9, 0.82, 0.76))
		wk.pop()
	wk.box(L.WOOD, Vector3(-0.7, -0.14, -0.14), Vector3(1.3, 0.14, 0.14), TIMBER * 0.8, 0)
	var spin := TownSpin.new()
	spin.add_child(wk.commit("wheel"))
	spin.position = Vector3(-3.5, 1.15, 0)
	k.extra.append(spin)
	k.box(L.WOOD, Vector3(-4.6, -1.2, -0.15), Vector3(-4.35, 1.3, 0.15), TIMBER, 1)
	k.col_box(Vector3(-4.6, -1.0, -2.0), Vector3(-2.3, 3.0, 2.0))


## 水田：淺水、田埂、一叢叢秧苗
static func paddy(k: TownKit, o: Dictionary) -> void:
	var w: float = o["w"]
	var d: float = o["d"]
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.WATER, Vector3(-hw, 0.0, -hd), Vector3(hw, 0.09, hd), Color(0.62, 0.66, 0.58), -1, "-y-x+x-z+z")
	for s: float in [-1.0, 1.0]:
		k.frustum(L.PLASTER, Vector2(-hw - 0.45, s * hd - 0.45), Vector2(hw + 0.45, s * hd + 0.45), -0.2, Vector2(-hw - 0.2, s * hd - 0.22), Vector2(hw + 0.2, s * hd + 0.22), 0.22, Color(0.27, 0.25, 0.16), false)
		k.frustum(L.PLASTER, Vector2(s * hw - 0.45, -hd), Vector2(s * hw + 0.45, hd), -0.2, Vector2(s * hw - 0.22, -hd), Vector2(s * hw + 0.22, hd), 0.215, Color(0.27, 0.25, 0.16), false)
	var n := int((d - 1.0) / 1.0)
	for i in n:
		var z := (i - (n - 1) * 0.5) * 1.0
		k.crop_row(0, Vector3(-hw + 0.5, 0.02, z), Vector3(hw - 0.5, 0.02, z), k.rng.randf() * 4.0, Color(1.0, 1.0, 0.8) * k.rng.randf_range(0.9, 1.0))


## 圍籬：yard 換成灰磚院牆，其他沿用 A 國
static func fence(k: TownKit, o: Dictionary) -> void:
	if o.get("kind", "") == "yard":
		k.push_at(Vector3(0, minf(o.get("ya", 0.0), o.get("yb", 0.0)), 0))
		_yard_wall(k, o["ln"], false)
		k.pop()
	else:
		TownPartsA.fence(k, o)
