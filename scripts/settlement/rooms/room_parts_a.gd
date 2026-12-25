class_name RoomPartsA
extends RefCounted
## A 國室內專屬的零件；名稱寫進 OWN 就優先於 RoomParts 的同名零件。寫法同 RoomParts（可以直接用 RoomParts.light、flame、pal…）。
## 外殼多一種 style "truss"：方石牆＋木桁架人字屋頂，柱列之間是帶石牆的尖拱（照 Leo 2026-12-25 的 A 國大廳概念圖）。

const L := TownKit.L
const OWN := ["wlantern", "logpile", "flag"]
const SHELL := ["wall", "roof"]


# ---------------------------------------------------------------------------
# 外殼
# ---------------------------------------------------------------------------
static func wall(k: TownKit, r: Dictionary, side: String) -> void:
	if r["style"] != "truss":
		RoomShell.wall(k, r, side)
		return
	var q := r.duplicate()
	q["style"] = "ashlar"
	RoomShell.wall(k, q, side)
	var p: Dictionary = RoomShell.PAL["a"]
	var hl: float = (r["w"] if side in ["n", "s"] else r["d"]) * 0.5
	var h: float = r["h"]
	k.box(L.WOOD, Vector3(-hl, h - 0.3, 0), Vector3(hl, h, 0.3), p["wood"] * 0.7, 0, "-z")
	if side in ["n", "s"]:                          # 山牆
		var rise: float = r["rise"]
		k.tri(L.ASHLAR, Vector3(-hl, h, 0), Vector3(hl, h, 0), Vector3(0, h + rise, 0), Vector3.BACK, Vector2(-hl, -h), Vector2(hl, -h), Vector2(0, -h - rise), p["stone"])


static func roof(k: TownKit, r: Dictionary) -> void:
	if r["style"] != "truss":
		RoomShell.roof(k, r)
		return
	var w: float = r["w"] * 0.5
	var d: float = r["d"] * 0.5
	var h: float = r["h"]
	var rise: float = r["rise"]
	var p: Dictionary = RoomShell.PAL["a"]
	var wood: Color = p["wood"]
	var sl := Vector2(w, rise).length()
	for s: float in [-1.0, 1.0]:
		k.quad(L.PLANK, [Vector3(s * w, h, -d), Vector3(s * w, h, d), Vector3(0, h + rise, d), Vector3(0, h + rise, -d)], Vector3(-s * rise, -w, 0), [Vector2(-d, sl), Vector2(d, sl), Vector2(d, 0), Vector2(-d, 0)], wood * 0.52)
		for f: float in [0.34, 0.68]:                    # 檁條
			k.beam(Vector3(s * w * (1.0 - f), h + rise * f - 0.12, -d), Vector3(s * w * (1.0 - f), h + rise * f - 0.12, d), 0.2, 0.22, wood * 0.66)
	for z: float in r["col_z"]:
		k.beam(Vector3(-w, h + 0.05, z), Vector3(w, h + 0.05, z), 0.3, 0.4, wood * 0.72)
		k.beam(Vector3(0, h, z), Vector3(0, h + rise, z), 0.26, 0.26, wood * 0.72)
		for s: float in [-1.0, 1.0]:
			k.beam(Vector3(s * w, h + 0.05, z), Vector3(0, h + rise - 0.1, z), 0.26, 0.32, wood * 0.72)
			k.beam(Vector3(s * w * 0.5, h + 0.1, z), Vector3(0, h + rise * 0.45, z), 0.18, 0.2, wood * 0.72)
			k.beam(Vector3(s * w * 0.5, h + 0.1, z), Vector3(s * w * 0.5, h + rise * 0.48, z), 0.18, 0.18, wood * 0.72)
	if r.has("cols"):
		var zs: Array = [-d] + r["col_z"] + [d]
		for s: float in [-1.0, 1.0]:
			for i in zs.size() - 1:
				_arch(k, s * float(r["col_x"]), zs[i], zs[i + 1], r["cols"][1], h, p["stone"])


## 兩根柱子之間的尖拱，拱上面是石牆：x 固定，從 z0 到 z1，拱腳高 y0、牆頂 y1
static func _arch(k: TownKit, x: float, z0: float, z1: float, y0: float, y1: float, c: Color) -> void:
	const SEG := 10
	var apex := y1 - 0.35
	var at := func(i: int) -> Vector2:
		var f := absf(i * 2.0 / SEG - 1.0)            # 1 = 拱腳、0 = 拱頂
		return Vector2(lerpf(z0, z1, float(i) / SEG), lerpf(apex, y0, f * f * 0.65 + f * 0.35))
	for i in SEG:
		var a: Vector2 = at.call(i)
		var b: Vector2 = at.call(i + 1)
		for s: float in [-1.0, 1.0]:
			var xx := x + s * 0.24
			k.quad(L.ASHLAR, [Vector3(xx, a.y, a.x), Vector3(xx, b.y, b.x), Vector3(xx, y1, b.x), Vector3(xx, y1, a.x)], Vector3(s, 0, 0), [a, b, Vector2(b.x, y1), Vector2(a.x, y1)], c * 0.94)
		k.beam(Vector3(x, a.y, a.x), Vector3(x, b.y, b.x), 0.6, 0.26, c * 1.06, L.ASHLAR)


# ---------------------------------------------------------------------------
# 擺設
# ---------------------------------------------------------------------------
## 牆上的鐵架燈籠；light = 有沒有真的打光
static func wlantern(k: TownKit, o: Dictionary) -> void:
	var y: float = o.get("y", 2.5)
	k.beam(Vector3(0, y + 0.3, 0), Vector3(0, y + 0.3, 0.42), 0.05, 0.06, TownKit.IRON, L.ROCK)
	k.beam(Vector3(0, y - 0.05, 0.02), Vector3(0, y + 0.28, 0.3), 0.04, 0.04, TownKit.IRON, L.ROCK)
	k.push_at(Vector3(0, y, 0.38))
	k.cyl(L.ROCK, Vector3(0, 0.1, 0), 0.13, 0.02, 0.14, 6, TownKit.IRON)
	k.cyl(L.CLOTH, Vector3(0, -0.12, 0), 0.09, 0.09, 0.2, 6, RoomShell.GLOW)
	k.cyl(L.ROCK, Vector3(0, -0.18, 0), 0.12, 0.12, 0.06, 6, TownKit.IRON)
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		k.beam(Vector3(sin(a) * 0.11, -0.14, cos(a) * 0.11), Vector3(sin(a) * 0.11, 0.12, cos(a) * 0.11), 0.03, 0.03, TownKit.IRON, L.ROCK)
	k.pop()
	if o.get("light", true):
		RoomParts.light(k, Vector3(0, y, 0.8), Color(1.0, 0.70, 0.36), o.get("e", 1.5), o.get("range", 5.5))


## 壁爐邊的一小堆柴（靠牆，沿 x）
static func logpile(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 5)
	for row in 3:
		for i in n - row:
			var x := (i - (n - row - 1) * 0.5) * 0.25
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 0.13 + row * 0.22, 0.1)))
			k.cyl(L.WOOD, Vector3.ZERO, 0.12, 0.12, 0.62, 7, RoomParts.pal(o)["wood"] * (0.78 + 0.12 * ((i + row) % 3)))
			k.pop()
	k.col_box(Vector3(-n * 0.125, 0, 0), Vector3(n * 0.125, 0.7, 0.75))


## 藍白直分的長旗，中間是城堡徽（掛牆）：y 上緣、w 寬、ln 長
static func flag(k: TownKit, o: Dictionary) -> void:
	var y: float = o.get("y", 5.0)
	var w: float = o.get("w", 1.3) * 0.5
	var ln: float = o.get("ln", 3.0)
	var p := RoomParts.pal(o)
	k.beam(Vector3(-w - 0.15, y + 0.04, 0.16), Vector3(w + 0.15, y + 0.04, 0.16), 0.07, 0.07, p["trim"])
	for s: float in [-1.0, 1.0]:
		var c: Color = p["cloth"] * 1.15 if s < 0 else Color(0.80, 0.77, 0.68)
		var x0 := minf(0.0, s * w)
		k.quad(L.CLOTH, [Vector3(x0, y - ln, 0.15), Vector3(x0 + w, y - ln, 0.15), Vector3(x0 + w, y, 0.15), Vector3(x0, y, 0.15)], Vector3.BACK, [Vector2(0, ln), Vector2(w, ln), Vector2(w, 0), Vector2(0, 0)], c)
		k.tri(L.CLOTH, Vector3(x0, y - ln, 0.15), Vector3(x0 + w, y - ln, 0.15), Vector3(s * w, y - ln - 0.45, 0.15), Vector3.BACK, Vector2(0, 0), Vector2(w, 0), Vector2(w * 0.5, 0.45), c)
		k.box(L.CLOTH, Vector3(s * w - 0.04, y - ln, 0.14), Vector3(s * w + 0.04, y, 0.17), p["trim"], -1, "-z")
	k.decor("shield", Vector3(0, y - ln * 0.42, 0.18), Vector3.RIGHT, w * 1.5)
