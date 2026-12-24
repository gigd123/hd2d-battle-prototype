class_name TownPartsE
extends RefCounted
## E 國（鋼鐵王國）的建築零件：深灰琢石的低矮厚牆與八角角台、鐵皮屋頂的石屋、四角塔主堡、
## 紅磚熔爐與鍛造廠房、礦坑口、木板道與小木礦車。照 Leo 2026-12-24 的概念圖。寫法同 TownPartsA；OWN 沒列的零件沿用 A。

const L := TownKit.L
const OWN := ["wall", "bastion", "tower", "gate", "house", "workshop", "furnace", "hall", "keep", "crag", "mine", "track", "minecart", "coal", "hoist", "fence", "rock", "logs", "banner"]
const W := Color.WHITE
const WOOD := Color(0.88, 0.78, 0.70)
const ROCK := Color(0.165, 0.175, 0.20)      # 岩石用灰泥的貼圖壓成灰色：比較素，稜角才看得清楚
const SOOT := Color(0.16, 0.155, 0.17)
const T := 3.2                               # 城牆厚


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	k.stone = Color(0.47, 0.48, 0.51)
	k.remap = {L.SLATE: L.METAL}
	k.smoky = true
	if id in OWN:
		Callable(TownPartsE, id).call(k, o)
	else:
		if id in ["stable", "well"] and not o.has("roof"):
			o["roof"] = "shake"
		o["tint"] = Color(1.0, 0.72, 0.42)          # 兵器架上的藍盾壓成鐵灰
		TownPartsA.build(id, k, o)


# ---------------------------------------------------------------------------
# 城牆、角台、城門
# ---------------------------------------------------------------------------
## 低矮厚牆：外側城垛與扶壁、內側鐵欄杆；rail_gap 樓梯口
static func wall(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o["h"]
	var hl := ln * 0.5
	var ht := T * 0.5
	k.box(L.ASHLAR, Vector3(-hl, -1.5, -ht), Vector3(hl, h, ht), W, -1, "-y+y")
	k.box(L.ASHLAR, Vector3(-hl, -1.5, -ht - 0.4), Vector3(hl, 1.0, ht + 0.15), W * 0.88, -1, "-y")
	k.box(L.PAVE, Vector3(-hl, h - 0.05, -ht), Vector3(hl, h, ht), Color(0.56, 0.56, 0.59), -1, "-y-x+x-z+z")
	k.box(L.ASHLAR, Vector3(-hl, h - 0.4, -ht - 0.22), Vector3(hl, h, -ht), W, -1, "+z")
	k.box(L.ASHLAR, Vector3(-hl, h - 0.3, ht), Vector3(hl, h - 0.02, ht + 0.12), W, -1, "-z")
	k.crenels(L.ASHLAR, -hl, hl, h, -ht + 0.12, 0.6, W)
	k.col_box(Vector3(-hl, -1, -ht), Vector3(hl, h, ht))
	k.col_box(Vector3(-hl, h, -ht - 0.2), Vector3(hl, h + 2.2, -ht + 0.45))
	var n := maxi(int(ln / 6.0), 1)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * ln / n
		k.box(L.ASHLAR, Vector3(x - 0.5, -1.5, -ht - 0.75), Vector3(x + 0.5, h * 0.72, -ht), W * 0.94, -1, "-y+z")
	if o.get("rail", false):
		_rail(k, -hl, hl, h, ht - 0.12, o.get("rail_gap", Vector2(999, 999)))


static func _rail(k: TownKit, x0: float, x1: float, h: float, z: float, skip: Vector2) -> void:
	var m := maxi(roundi((x1 - x0) / 1.4), 1)
	for i in m:
		var a := x0 + i * (x1 - x0) / m
		var b := a + (x1 - x0) / m
		if (a + b) * 0.5 > skip.x and (a + b) * 0.5 < skip.y:
			continue
		k.box(L.ROCK, Vector3(a - 0.04, h, z - 0.04), Vector3(a + 0.04, h + 1.0, z + 0.04), TownKit.IRON, -1, "-y")
		for y: float in [0.5, 0.96]:
			k.box(L.ROCK, Vector3(a, h + y, z - 0.03), Vector3(b, h + y + 0.06, z + 0.03), TownKit.IRON)
		k.col_box(Vector3(a, h, z - 0.05), Vector3(b, h + 1.1, z + 0.08))


## 八角角台：跟城牆頂同高，可以走過去。r 半徑、open = [城內方向角度, 半張角]：那一側不砌城垛
static func bastion(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 5.4)
	var h: float = o.get("h", 5.2)
	k.push_at(Vector3.ZERO, 22.5)
	k.cyl(L.ASHLAR, Vector3(0, -1.5, 0), r + 0.45, r + 0.35, 2.5, 8, W * 0.88)
	k.cyl(L.ASHLAR, Vector3(0, 0.5, 0), r, r, h - 0.9, 8, W, false)
	k.cyl(L.ASHLAR, Vector3(0, h - 0.4, 0), r + 0.2, r + 0.2, 0.41, 8, W, false)
	k.cyl(L.PAVE, Vector3(0, h - 0.02, 0), r + 0.2, r + 0.2, 0.03, 8, Color(0.56, 0.56, 0.59))
	var pts := PackedVector3Array()
	for i in 8:
		var d := Vector3(sin(TAU * i / 8.0), 0, cos(TAU * i / 8.0)) * (r + 0.1)
		pts.append(d - Vector3(0, 1, 0))
		pts.append(d + Vector3(0, h, 0))
	k.col_hull(pts)
	k.pop()
	var open: Array = o.get("open", [0.0, 0.0])
	var side := r * tan(PI / 8.0)
	for i in 8:
		if absf(wrapf(i * 45.0 - float(open[0]), -180.0, 180.0)) < float(open[1]):
			continue
		k.push_at(Vector3.ZERO, i * 45.0)
		var z := (r + 0.2) * cos(PI / 8.0) - 0.3
		k.crenels(L.ASHLAR, -side, side, h, z, 0.6, W)
		k.col_box(Vector3(-side, h, z - 0.3), Vector3(side, h + 2.2, z + 0.3))
		k.decor("slit", Vector3(0, h * 0.5, r * cos(PI / 8.0) + 0.02))
		k.pop()


## 方塔：平頂城垛。r 半寬
static func tower(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 2.6)
	var h: float = o.get("h", 8.0)
	k.box(L.ASHLAR, Vector3(-r, -1.0, -r), Vector3(r, h, r), W, -1, "-y+y")
	k.box(L.ASHLAR, Vector3(-r - 0.3, -1.0, -r - 0.3), Vector3(r + 0.3, 1.0, r + 0.3), W * 0.88, -1, "-y")
	k.box(L.ASHLAR, Vector3(-r - 0.2, h - 0.4, -r - 0.2), Vector3(r + 0.2, h, r + 0.2), W)
	k.box(L.PAVE, Vector3(-r, h, -r), Vector3(r, h + 0.03, r), Color(0.56, 0.56, 0.59), -1, "-y")
	k.col_box(Vector3(-r, -0.5, -r), Vector3(r, h + 1.0, r))
	for i in 4:
		k.push_at(Vector3.ZERO, i * 90.0)
		k.crenels(L.ASHLAR, -r - 0.2, r + 0.2, h, r - 0.08, 0.55, W)
		k.decor("slit", Vector3(0, h * 0.58, r))
		k.pop()


## 城門：兩座方塔夾拱門與鐵柵門。城內在 +Z；closed = 鐵柵放下
static func gate(k: TownKit, o: Dictionary) -> void:
	var gap: float = o.get("gap", 6.0)
	var r: float = o.get("r", 2.4)
	var h: float = o.get("h", 7.6)
	var wh: float = o.get("wall_h", 5.2) + 0.9
	var ow := 4.8
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * (gap * 0.5 + r), 0, 0))
		tower(k, {"r": r, "h": h})
		k.pop()
	k.arch_wall(L.ASHLAR, gap + 0.4, wh, r * 1.7, ow, 2.7, 4.7, W)
	for s: float in [-1.0, 1.0]:
		k.crenels(L.ASHLAR, -gap * 0.5, gap * 0.5, wh, s * (r * 0.85 - 0.25), 0.5, W)
	# 鐵柵：開著時只露出下面一截
	var y0 := 0.05 if o.get("closed", false) else 3.5
	var hw := ow * 0.5
	for i in 9:
		var x := (i - 4) * hw * 0.24
		var top := 2.7 + 2.0 * sqrt(1.0 - pow(minf(absf(x) / hw, 1.0), 2.0))
		if top > y0:
			k.box(L.ROCK, Vector3(x - 0.06, y0, -0.56), Vector3(x + 0.06, top, -0.44), TownKit.IRON)
			k.beam(Vector3(x, y0, -0.5), Vector3(x, y0 - 0.25, -0.5), 0.07, 0.07, TownKit.IRON, L.ROCK)
	for y: float in [0.5, 1.4, 2.3, 3.2, 3.9]:
		if y > y0 - 0.1:
			var e := hw if y < 2.7 else hw * 0.62
			k.box(L.ROCK, Vector3(-e, y, -0.58), Vector3(e, y + 0.12, -0.42), TownKit.IRON)
	if o.get("closed", false):
		k.col_box(Vector3(-hw, 0, -0.7), Vector3(hw, 5.0, -0.3))
	else:
		for s: float in [-1.0, 1.0]:
			k.box(L.PLANK, Vector3(minf(s * hw, s * (hw - 0.14)), 0, 0.2), Vector3(maxf(s * hw, s * (hw - 0.14)), 2.7, 2.6), WOOD * 0.7)
			for y: float in [0.5, 1.9]:
				k.box(L.ROCK, Vector3(minf(s * hw, s * (hw - 0.18)), y, 0.2), Vector3(maxf(s * hw, s * (hw - 0.18)), y + 0.16, 2.6), TownKit.IRON)
		for s: float in [-1.0, 1.0]:
			TownPartsA._torch(k, Vector3(s * (hw + 0.5), 2.5, -r * 0.85 - 0.1))


# ---------------------------------------------------------------------------
# 房屋
# ---------------------------------------------------------------------------
## 石屋：深灰石牆、鐵皮頂、紅磚煙囪。沿用 A 國的一層石屋；wood = 木板屋（木瓦頂）
## wing 側翼（+1／−1 哪一端）、porch 門口小山牆、chimney −1～1、brick 紅磚煙囪；其他選項同 A 國
static func house(k: TownKit, o: Dictionary) -> void:
	var wood: bool = o.get("wood", false)
	var w: float = o.get("w", 9.0)
	var d: float = o.get("d", 6.0)
	var floors: int = o.get("floors", 1)
	var h0: float = o.get("h0", 2.9)
	var roof: String = "shake" if wood else "slate"
	var rise: float = o.get("rise", d * 0.40)
	var base := {"w": w, "d": d, "floors": floors, "h0": h0, "rise": rise, "wall": "wood" if wood else "stone", "ground": "wood" if wood else "stone", "roof": o.get("roof", roof),
		"door": o.get("door", 0.0), "shop": o.get("shop", ""), "dormer": o.get("dormer", 0)}
	for key: String in ["sign_x", "awning"]:
		if o.has(key):
			base[key] = o[key]
	if wood:
		k.remap[L.PLASTER] = L.PLANK          # 二樓也是木板牆
	TownPartsA.house(k, base)
	var top := h0 + 2.65 * (floors - 1)
	if o.has("wing"):
		var s: float = o["wing"]
		k.push_at(Vector3(s * (w * 0.5 - 2.1), 0, d * 0.5 + 1.0))
		TownPartsA.house(k, {"w": 4.2, "d": 4.4, "ridge": "z", "rise": 1.7, "h0": h0, "floors": floors, "wall": base["wall"], "ground": base["ground"], "roof": base["roof"], "door": null})
		k.pop()
	if o.get("porch", false):
		var x := float(base["door"])
		k.push_at(Vector3(x, 0, d * 0.5 + 0.7), 90.0)
		k.gable(L.METAL if not wood else L.SHAKE, 2.4, 2.4, 2.45, 0.9, 0.25, 0.1)
		k.pop()
		for s: float in [-1.0, 1.0]:
			k.box(L.WOOD, Vector3(x + s * 1.2 - 0.1, 0, d * 0.5 + 1.5), Vector3(x + s * 1.2 + 0.1, 2.4, d * 0.5 + 1.7), TownKit.DARK, 1)
			k.col_cyl(Vector3(x + s * 1.2, 0, d * 0.5 + 1.6), 0.15, 2.4)
	if o.has("chimney"):
		_chimney(k, Vector3(float(o["chimney"]) * (w * 0.5 - 0.9), top + rise * 0.3, -d * 0.16), 0.5, rise * 0.7 + 1.5, L.REDBRICK if o.get("brick", true) else L.ASHLAR)


static func _chimney(k: TownKit, p: Vector3, r: float, h: float, layer: int) -> void:
	k.box(layer, p + Vector3(-r, 0, -r), p + Vector3(r, h, r), W, -1, "-y")
	k.box(layer, p + Vector3(-r - 0.1, h - 0.3, -r - 0.1), p + Vector3(r + 0.1, h - 0.08, r + 0.1), W * 0.9)
	k.box(L.ROCK, p + Vector3(-r + 0.14, h, -r + 0.14), p + Vector3(r - 0.14, h + 0.02, r - 0.14), SOOT)
	k.smoke(p + Vector3(0, h + 0.1, 0))


## 鍛造廠房：長條石屋、鐵皮頂，正面拱形爐口（fires 個，第一個有火）、高紅磚煙囪
static func workshop(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 9.5)
	var d: float = o.get("d", 5.6)
	var h: float = o.get("h", 3.2)
	var n: int = o.get("fires", 2)
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.RUBBLE, Vector3(-hw, -1.0, -hd), Vector3(hw, h, hd), W, -1, "-y+y")
	k.box(L.ASHLAR, Vector3(-hw - 0.12, -1.0, -hd - 0.12), Vector3(hw + 0.12, 0.4, hd + 0.12), W * 0.9, -1, "-y")
	k.col_box(Vector3(-hw, -0.5, -hd), Vector3(hw, h, hd))
	for i in n:
		var x := (i + 0.5 - n * 0.5) * w / n
		_firebox(k, Vector3(x, 0, hd), 1.15, 2.3, i == 0, 0.9)
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * hw, 0, 0), s * 90.0)
		k.decor("stone_window", Vector3(0, 1.8, 0.02))
		k.pop()
	var rise := d * 0.34
	k.gable(L.METAL, w + 0.8, d, h, rise, 0.45, 0.12, Color(0.92, 0.86, 0.82))
	for s: float in [-1.0, 1.0]:
		TownPartsA._gable_end(k, hw * s, s, d, h, rise, L.RUBBLE, W, 0.45, false)
	if o.has("stack"):
		var c := Vector3(float(o["stack"]) * (hw - 1.0), 0, -hd * 0.3)
		k.frustum(L.REDBRICK, Vector2(c.x - 0.85, c.z - 0.85), Vector2(c.x + 0.85, c.z + 0.85), h, Vector2(c.x - 0.55, c.z - 0.55), Vector2(c.x + 0.55, c.z + 0.55), h + 4.4, W, false)
		k.box(L.REDBRICK, Vector3(c.x - 0.7, h + 4.3, c.z - 0.7), Vector3(c.x + 0.7, h + 4.6, c.z + 0.7), W * 0.86)
		_black_smoke(k, Vector3(c.x, h + 4.7, c.z), 0.85)


## 爐口：拱形、紅磚框，裡面黑或燒著火
static func _firebox(k: TownKit, p: Vector3, hw: float, h: float, lit: bool, fire: float) -> void:
	const N := 8
	var sp := h - hw
	var inner := Color(1.0, 0.42, 0.12) if lit else SOOT
	for i in N:
		var a := PI * i / N
		var b := PI * (i + 1) / N
		var u := Vector3(cos(a), sin(a), 0)
		var v := Vector3(cos(b), sin(b), 0)
		var c := p + Vector3(0, sp, 0)
		k.tri(L.HAY if lit else L.ROCK, c + Vector3(0, 0, 0.04), c + u * hw + Vector3(0, 0, 0.04), c + v * hw + Vector3(0, 0, 0.04), Vector3.BACK, Vector2.ZERO, Vector2(u.x, u.y), Vector2(v.x, v.y), inner * 0.8)
		var o := Vector3(0, 0, 0.12)
		k.quad(L.REDBRICK, [c + u * hw + o, c + v * hw + o, c + v * (hw + 0.4) + o, c + u * (hw + 0.4) + o], Vector3.BACK, [Vector2(0, a), Vector2(0, b), Vector2(0.4, b), Vector2(0.4, a)], W)
	k.box(L.HAY if lit else L.ROCK, p + Vector3(-hw, 0, 0), p + Vector3(hw, sp, 0.04), inner, -1, "-y-z")
	for s: float in [-1.0, 1.0]:
		k.box(L.REDBRICK, p + Vector3(minf(s * hw, s * (hw + 0.4)), 0, 0), p + Vector3(maxf(s * hw, s * (hw + 0.4)), sp, 0.13), W, -1, "-y-z")
	if lit:
		var f := TownFx.fire(0.55 * fire, false)
		f.position = k.xf * (p + Vector3(0, 0.25, 0.25))
		k.extra.append(f)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.55, 0.22)
		l.light_energy = 1.8
		l.omni_range = 6.5
		l.position = k.xf * (p + Vector3(0, 1.0, 1.0))
		k.extra.append(l)


static func _black_smoke(k: TownKit, p: Vector3, size: float) -> void:
	var s := TownFx.smoke(size, Color(0.17, 0.16, 0.17, 1.8))
	s.position = k.xf * p
	k.extra.append(s)


## 熔爐：紅磚方座、爐口有火、往上收的高煙囪、旁邊的柴倉。s 大小
static func furnace(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	var r := 2.0 * s
	k.box(L.ASHLAR, Vector3(-r - 0.25, -0.8, -r - 0.25), Vector3(r + 0.25, 0.35, r + 0.25), W, -1, "-y")
	k.box(L.REDBRICK, Vector3(-r, 0.3, -r), Vector3(r, 2.5 * s, r), W, -1, "-y")
	k.box(L.ASHLAR, Vector3(-r - 0.15, 2.5 * s, -r - 0.15), Vector3(r + 0.15, 2.5 * s + 0.28, r + 0.15), W)
	var y := 2.5 * s + 0.25
	var h := 6.0 * s
	k.frustum(L.REDBRICK, Vector2(-r * 0.72, -r * 0.72), Vector2(r * 0.72, r * 0.72), y, Vector2(-r * 0.36, -r * 0.36), Vector2(r * 0.36, r * 0.36), y + h, W, false)
	k.box(L.REDBRICK, Vector3(-r * 0.44, y + h, -r * 0.44), Vector3(r * 0.44, y + h + 0.3, r * 0.44), W * 0.85)
	k.box(L.ROCK, Vector3(-r * 0.28, y + h + 0.3, -r * 0.28), Vector3(r * 0.28, y + h + 0.32, r * 0.28), SOOT)
	k.col_box(Vector3(-r - 0.2, 0, -r - 0.2), Vector3(r + 0.2, y + 2.0, r + 0.2))
	_firebox(k, Vector3(0, 0.35, r), 0.85 * s, 1.75 * s, true, 1.3 * s)
	# 旁邊的矮柴倉
	k.box(L.REDBRICK, Vector3(r, -0.4, -r * 0.7), Vector3(r + 1.7 * s, 1.5 * s, r * 0.6), W * 0.92, -1, "-y")
	k.box(L.ASHLAR, Vector3(r, 1.5 * s, -r * 0.75), Vector3(r + 1.8 * s, 1.5 * s + 0.16, r * 0.68), W)
	k.box(L.ROCK, Vector3(r + 0.3 * s, 0.1, r * 0.6), Vector3(r + 1.4 * s, 1.1 * s, r * 0.6 + 0.03), SOOT)
	k.col_box(Vector3(r, 0, -r * 0.7), Vector3(r + 1.7 * s, 1.6 * s, r * 0.7))
	_black_smoke(k, Vector3(0, y + h + 0.4, 0), 1.25 * s)


# ---------------------------------------------------------------------------
# 領主大廳與主堡
# ---------------------------------------------------------------------------
## 鐵皮平頂四坡（中間一塊平台）
static func _metal_top(k: TownKit, w: float, d: float, y: float, rise: float) -> void:
	var a := Vector2(w, d) * 0.5
	var b := a - Vector2.ONE * minf(a.x, a.y) * 0.62
	for i in 4:
		var e: Array = [[Vector2(-1, 1), Vector2(1, 1)], [Vector2(1, 1), Vector2(1, -1)], [Vector2(1, -1), Vector2(-1, -1)], [Vector2(-1, -1), Vector2(-1, 1)]][i]
		var p: Vector2 = e[0] * a
		var q: Vector2 = e[1] * a
		var r: Vector2 = e[1] * b
		var s: Vector2 = e[0] * b
		var ax := 0 if i % 2 == 0 else 1
		var sl := Vector2(a.x - b.x, rise).length()
		var n := Vector3((p + q).x * 0.5, 0, (p + q).y * 0.5).normalized() * rise + Vector3(0, a.x - b.x, 0)
		k.quad(L.METAL, [Vector3(p.x, y, p.y), Vector3(q.x, y, q.y), Vector3(r.x, y + rise, r.y), Vector3(s.x, y + rise, s.y)], n, [Vector2(p[ax], sl), Vector2(q[ax], sl), Vector2(r[ax], 0), Vector2(s[ax], 0)], W)
		k.beam(Vector3(p.x, y, p.y), Vector3(s.x, y + rise, s.y), 0.18, 0.12, TownKit.IRON * 1.2, L.ROCK)
	k.box(L.METAL, Vector3(-b.x, y + rise - 0.05, -b.y), Vector3(b.x, y + rise + 0.08, b.y), W, -1, "-y")


static func _entry(k: TownKit, z: float, w: float) -> void:
	k.box(L.ASHLAR, Vector3(-w * 0.5, -0.5, z), Vector3(w * 0.5, 4.8, z + 0.7), W, -1, "-y-z")
	k.box(L.ASHLAR, Vector3(-w * 0.5 - 0.15, 4.6, z), Vector3(w * 0.5 + 0.15, 4.95, z + 0.85), W, -1, "-z")
	k.decor("arch_door", Vector3(0, 2.2, z + 0.72), Vector3.RIGHT, 1.2)
	k.col_box(Vector3(-w * 0.5, 0, z), Vector3(w * 0.5, 4.8, z + 0.7))
	k.push_at(Vector3(0, 0, z + 0.7))
	TownPartsA.steps(k, 3.4, 0.55, 1.6)
	k.pop()
	for s: float in [-1.0, 1.0]:
		TownPartsA._torch(k, Vector3(s * (w * 0.5 - 0.35), 2.5, z + 0.75))


## 領主大廳：低矮方正、扶壁、城垛女牆、鐵皮頂
static func hall(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 18.0)
	var d: float = o.get("d", 12.0)
	var h: float = o.get("h", 6.4)
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.ASHLAR, Vector3(-hw, -1.0, -hd), Vector3(hw, h, hd), W, -1, "-y")
	k.box(L.ASHLAR, Vector3(-hw - 0.35, -1.0, -hd - 0.35), Vector3(hw + 0.35, 0.9, hd + 0.35), W * 0.88, -1, "-y")
	k.box(L.ASHLAR, Vector3(-hw - 0.2, h - 0.4, -hd - 0.2), Vector3(hw + 0.2, h, hd + 0.2), W)
	k.col_box(Vector3(-hw, 0, -hd), Vector3(hw, h + 1.0, hd))
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		var z := hd if side % 2 == 0 else hw
		k.crenels(L.ASHLAR, -fw * 0.5 - 0.2, fw * 0.5 + 0.2, h, z - 0.05, 0.5, W)
		var n := maxi(roundi(fw / 4.2), 2)
		for i in n + 1:
			var x := -fw * 0.5 + i * fw / n
			k.box(L.ASHLAR, Vector3(x - 0.45, -1.0, z), Vector3(x + 0.45, h - 0.9, z + 0.55), W * 0.95, -1, "-y-z")
			if i < n and (side != 0 or absf(x + fw * 0.5 / n) > 2.6):
				k.decor("gothic", Vector3(x + fw * 0.5 / n, h * 0.55, z), Vector3.RIGHT, 1.0)
		k.pop()
	_metal_top(k, w - 1.4, d - 1.4, h + 0.3, 2.3)
	_entry(k, hd + 0.2, 4.4)


## 主堡：高大方正的石樓、四個八角角塔、鐵皮頂
static func keep(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 18.0)
	var d: float = o.get("d", 15.0)
	var h: float = o.get("h", 11.0)
	var r: float = o.get("r", 2.9)
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.ASHLAR, Vector3(-hw, -1.0, -hd), Vector3(hw, h, hd), W, -1, "-y")
	k.box(L.ASHLAR, Vector3(-hw - 0.4, -1.0, -hd - 0.4), Vector3(hw + 0.4, 1.0, hd + 0.4), W * 0.88, -1, "-y")
	k.col_box(Vector3(-hw, 0, -hd), Vector3(hw, h, hd))
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		var z := hd if side % 2 == 0 else hw
		k.crenels(L.ASHLAR, -fw * 0.5, fw * 0.5, h, z - 0.1, 0.5, W)
		k.box(L.ASHLAR, Vector3(-fw * 0.5, h * 0.52, z), Vector3(fw * 0.5, h * 0.52 + 0.3, z + 0.14), W, -1, "-z")
		for s: float in [-1.0, 1.0]:
			k.box(L.ASHLAR, Vector3(s * 2.9 - 0.4, 0, z), Vector3(s * 2.9 + 0.4, h - 0.4, z + 0.4), W * 0.95, -1, "-y-z")
			k.decor("gothic", Vector3(s * 0.9, h * 0.74, z), Vector3.RIGHT, 1.0)
			k.decor("gothic", Vector3(s * (fw * 0.5 - r - 0.9), h * 0.74, z), Vector3.RIGHT, 0.9)
			k.decor("slit", Vector3(s * (fw * 0.5 - r - 0.9), h * 0.32, z))
		k.pop()
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.push_at(Vector3(sx * hw, 0, sz * hd))
			k.push_at(Vector3.ZERO, 22.5)
			k.cyl(L.ASHLAR, Vector3(0, -1.0, 0), r + 0.35, r + 0.3, 2.0, 8, W * 0.88)
			k.cyl(L.ASHLAR, Vector3(0, 0.8, 0), r, r, h + 0.8, 8, W, false)
			k.cyl(L.ASHLAR, Vector3(0, h + 1.2, 0), r + 0.2, r + 0.2, 0.4, 8, W)
			k.pop()
			for i in 8:
				k.push_at(Vector3.ZERO, i * 45.0)
				k.crenels(L.ASHLAR, -(r + 0.2) * 0.4, (r + 0.2) * 0.4, h + 1.6, (r + 0.2) * cos(PI / 8.0) - 0.22, 0.45, W)
				if i % 2 == 0:
					k.decor("slit", Vector3(0, h * 0.72, r * cos(PI / 8.0) + 0.02))
					k.decor("slit", Vector3(0, h * 0.34, r * cos(PI / 8.0) + 0.02))
				k.pop()
			k.col_cyl(Vector3.ZERO, r, h)
			k.pop()
	_metal_top(k, w - 1.6, d - 1.6, h + 0.3, 2.6)
	_entry(k, hd, 5.0)


# ---------------------------------------------------------------------------
# 礦場
# ---------------------------------------------------------------------------
## 山壁：沿 x 長 ln、高 h，低的那邊朝 +Z，一根根大岩塊
static func crag(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o["h"]
	var hl := ln * 0.5
	k.frustum(L.PLASTER, Vector2(-hl - 0.4, -2.2), Vector2(hl + 0.4, 0.6), -1.0, Vector2(-hl - 0.3, -2.2), Vector2(hl + 0.3, -0.8), h * 0.96, ROCK * 0.55)
	var n := maxi(roundi(ln / 2.3), 1)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * ln / n
		var hh := h * k.rng.randf_range(0.74, 1.22)
		_boulder(k, Vector3(x + k.rng.randf_range(-0.4, 0.4), 0, k.rng.randf_range(-0.7, 0.5)), Vector2(k.rng.randf_range(1.6, 2.9), k.rng.randf_range(1.2, 1.9)), hh, 0.84)
		_boulder(k, Vector3(x + k.rng.randf_range(-1.2, 1.2), 0, 0.9), Vector2(k.rng.randf_range(0.8, 2.0), k.rng.randf_range(0.8, 1.4)), h * k.rng.randf_range(0.18, 0.70), 0.95)
		if k.rng.randf() < 0.7:
			_boulder(k, Vector3(x + k.rng.randf_range(-1.0, 1.0), 0, 2.1), Vector2.ONE * k.rng.randf_range(0.35, 0.8), k.rng.randf_range(0.5, 1.2), 1.0)
	k.col_box(Vector3(-hl, 0, -1.5), Vector3(hl, h, 1.5))


## 一塊有稜角的岩柱：五～六角、往上收、頂面歪一點
static func _boulder(k: TownKit, c: Vector3, r: Vector2, h: float, shade: float) -> void:
	var n := k.rng.randi_range(5, 6)
	var rot := k.rng.randf() * TAU
	var tint := ROCK * k.rng.randf_range(0.82, 1.08) * shade
	var lean := Vector3(k.rng.randf_range(-0.12, 0.12), 0, -0.10) * h
	var ring: Array = [[], [], []]
	for i in n:
		var a := rot + TAU * i / n + k.rng.randf_range(-0.2, 0.2)
		var d := Vector3(sin(a) * r.x, 0, cos(a) * r.y)
		ring[0].append(c + d * 1.08 - Vector3(0, 0.6, 0))
		ring[1].append(c + d * k.rng.randf_range(0.86, 1.02) + lean * 0.6 + Vector3(0, h * k.rng.randf_range(0.58, 0.74), 0))
		ring[2].append(c + d * k.rng.randf_range(0.42, 0.62) + lean + Vector3(0, h * k.rng.randf_range(0.92, 1.04), 0))
	var top := c + lean + Vector3(0, h * 1.02, 0)
	for i in n:
		var j := (i + 1) % n
		for q in 2:
			var a: Vector3 = ring[q][i]
			var b: Vector3 = ring[q][j]
			var e: Vector3 = ring[q + 1][j]
			var f: Vector3 = ring[q + 1][i]
			var nn := (b - a).cross(f - a)
			if nn.dot((a + b) * 0.5 - c) < 0.0:
				nn = -nn
			var u := a.distance_to(b)
			k.quad(L.PLASTER, [a, b, e, f], nn, [Vector2(i, -a.y), Vector2(i + u, -b.y), Vector2(i + u, -e.y), Vector2(i, -f.y)], tint * k.rng.randf_range(0.72, 1.12))
		k.tri(L.PLASTER, ring[2][i], ring[2][j], top, Vector3.UP, Vector2(ring[2][i].x, ring[2][i].z), Vector2(ring[2][j].x, ring[2][j].z), Vector2(top.x, top.z), tint * 1.12)


static func rock(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	_boulder(k, Vector3.ZERO, Vector2(1.5, 1.2) * s, 1.9 * s, 1.0)
	_boulder(k, Vector3(1.5, 0, 0.5) * s, Vector2(0.8, 0.7) * s, 0.9 * s, 1.0)
	_boulder(k, Vector3(-1.3, 0, 0.8) * s, Vector2(0.6, 0.5) * s, 0.7 * s, 1.0)
	k.col_box(Vector3(-1.6, -0.4, -1.0) * s, Vector3(2.0, 1.6, 1.0) * s)


## 礦坑口：山壁上的木框洞口，往裡 3 公尺是黑的
static func mine(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 9.0)
	k.box(L.ROCK, Vector3(-2.3, -0.1, 0.2), Vector3(2.3, 4.6, 0.3), Color(0.05, 0.05, 0.06), -1, "-x+x-y+y-z")
	k.box(L.ROCK, Vector3(-2.3, 4.3, -0.9), Vector3(2.3, 6.0, 1.8), ROCK * 0.4, -1, "+y")
	for s: float in [-1.0, 1.0]:
		k.box(L.ROCK, Vector3(minf(s * 2.2, s * 3.6), -0.8, -0.9), Vector3(maxf(s * 2.2, s * 3.6), 5.4, 1.6), ROCK * 0.36, -1, "-y")
		k.col_box(Vector3(minf(s * 2.2, s * 5.0), 0, -1.5), Vector3(maxf(s * 2.2, s * 5.0), h, 1.6))
		for q: float in [2.1, 0.7]:
			k.box(L.WOOD, Vector3(s * 2.05 - 0.24, -0.3, q - 0.24), Vector3(s * 2.05 + 0.24, 4.1, q + 0.24), WOOD * (1.0 if q > 0 else 0.4), 1)
		k.beam(Vector3(s * 1.9, 3.0, 2.1), Vector3(s * 0.9, 4.0, 2.1), 0.26, 0.26, WOOD)
		_boulder(k, Vector3(s * 4.2, 0, 0.6), Vector2(1.7, 1.6), h * 0.86, 0.95)
		_boulder(k, Vector3(s * 3.5, 0, 2.0), Vector2(0.9, 0.7), 1.7, 1.0)
		k.push_at(Vector3(s * 1.7, 4.5, 0))
		_boulder(k, Vector3.ZERO, Vector2(2.0, 1.7), h - 4.0, 0.9)
		k.pop()
	k.box(L.WOOD, Vector3(-2.8, 4.05, 1.8), Vector3(2.8, 4.6, 2.4), WOOD, 0)
	k.box(L.WOOD, Vector3(-2.5, 4.05, 0.45), Vector3(2.5, 4.4, 0.95), WOOD * 0.4, 0)
	k.col_box(Vector3(-2.4, 0, -1.4), Vector3(2.4, h, 0.3))
	k.col_box(Vector3(-2.4, 4.05, -0.7), Vector3(2.4, h, 2.2))


## 木板道：兩排木板鋪在地上，中間留一道縫給礦車的導釘走（鐵軌要到 18 世紀才有，Leo 2026-12-24 問過）。
## pts = 零件座標的折線（公尺）
static func track(k: TownKit, o: Dictionary) -> void:
	var pts: Array = o["pts"]
	for n in 2:
		var c := [pts[0]]
		for i in pts.size() - 1:
			c.append((pts[i] as Vector2).lerp(pts[i + 1], 0.25))
			c.append((pts[i] as Vector2).lerp(pts[i + 1], 0.75))
		c.append(pts[-1])
		pts = c
	for i in pts.size() - 1:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var u := (b - a).normalized()
		var v := Vector2(-u.y, u.x)
		# 長的切成一塊塊 2 公尺左右的板子，顏色、位置都差一點
		var m := maxi(roundi(a.distance_to(b) / 2.0), 1)
		for j in m:
			var c := a.lerp(b, float(j) / m)
			var d := a.lerp(b, float(j + 1) / m)
			for s: float in [-0.34, 0.34]:
				var e := v * (s + k.rng.randf_range(-0.03, 0.03))
				var p := c + e
				var q := d + e
				k.beam(Vector3(p.x, 0.06, p.y), Vector3(q.x, 0.06, q.y), 0.42, 0.12, WOOD * k.rng.randf_range(0.66, 0.92))
			# 板子底下的墊木只露出兩端
			k.beam(Vector3(c.x - v.x * 0.72, 0.0, c.y - v.y * 0.72), Vector3(c.x + v.x * 0.72, 0.0, c.y + v.y * 0.72), 0.16, 0.12, WOOD * 0.56)


## 小木礦車：長方木箱、四個實心木輪、後面一根推桿；load = coal／""
static func minecart(k: TownKit, o: Dictionary) -> void:
	k.box(L.PLANK, Vector3(-0.42, 0.34, -0.85), Vector3(0.42, 1.0, 0.85), WOOD * 0.82, 2, "+y")
	for z: float in [-0.7, 0.7]:
		for s: float in [-1.0, 1.0]:
			k.box(L.WOOD, Vector3(s * 0.45 - 0.05, 0.28, z - 0.07), Vector3(s * 0.45 + 0.05, 1.06, z + 0.07), WOOD * 0.62, 1)
			k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(s * 0.38 + 0.05, 0.31, z * 0.72)))
			k.cyl(L.WOOD, Vector3.ZERO, 0.19, 0.19, 0.1, 10, WOOD * 0.7)
			k.pop()
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 0.43, 1.0, -0.88), Vector3(s * 0.43, 1.0, 0.88), 0.1, 0.09, WOOD * 0.7)
		k.beam(Vector3(-0.43, 1.0, s * 0.86), Vector3(0.43, 1.0, s * 0.86), 0.1, 0.09, WOOD * 0.7)
		k.beam(Vector3(s * 0.36, 0.95, 0.88), Vector3(s * 0.36, 1.15, 1.25), 0.07, 0.07, WOOD * 0.7)
	k.beam(Vector3(-0.42, 1.15, 1.25), Vector3(0.42, 1.15, 1.25), 0.07, 0.07, WOOD * 0.8)
	k.box(L.ROCK, Vector3(-0.40, 0.9, -0.83), Vector3(0.40, 0.93, 0.83), SOOT, -1, "-y")
	if o.get("load", "coal") == "coal":
		for i in 14:
			k.blob(L.ROCK, Vector3(k.rng.randf_range(-0.28, 0.28), 0.98, k.rng.randf_range(-0.66, 0.66)), Vector3.ONE * k.rng.randf_range(0.12, 0.22), SOOT * k.rng.randf_range(1.0, 1.8), 5, 3)
	k.col_box(Vector3(-0.5, 0, -0.9), Vector3(0.5, 1.2, 1.25))


## 煤堆、礦石堆：s 大小；ore = 帶點鐵鏽色的礦石
static func coal(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	var tint := Color(0.42, 0.32, 0.27) if o.get("ore", false) else SOOT * 1.25
	k.cyl(L.ROCK, Vector3(0, -0.2, 0), 1.5 * s, 0.25 * s, 1.05 * s, 9, tint * 0.8)
	for i in int(34 * s):
		var a := k.rng.randf() * TAU
		var d := pow(k.rng.randf(), 0.6)
		k.blob(L.ROCK, Vector3(sin(a) * d * 1.75 * s, maxf(0.80 * s * (1.0 - d), 0.05), cos(a) * d * 1.75 * s), Vector3.ONE * k.rng.randf_range(0.13, 0.27), tint * k.rng.randf_range(0.8, 1.6), 5, 3)
	k.col_cyl(Vector3.ZERO, 1.25 * s, maxf(1.2 * s, 1.0))


## 木吊架：兩個 A 字架、橫樑、繩子吊一桶
static func hoist(k: TownKit, _o: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			k.beam(Vector3(s * 1.5, 0, q * 0.8), Vector3(s * 1.5, 2.7, q * 0.05), 0.15, 0.15, WOOD * 0.9)
		k.beam(Vector3(s * 1.5, 1.2, -0.45), Vector3(s * 1.5, 1.2, 0.45), 0.1, 0.1, WOOD * 0.9)
	k.beam(Vector3(-1.9, 2.72, 0), Vector3(1.9, 2.72, 0), 0.18, 0.18, WOOD)
	k.beam(Vector3(0, 2.65, 0), Vector3(0, 1.2, 0), 0.04, 0.04, Color(0.8, 0.74, 0.6))
	k.cyl(L.WOOD, Vector3(0, 0.7, 0), 0.26, 0.32, 0.55, 9, WOOD)
	k.col_box(Vector3(-1.7, 0, -0.7), Vector3(1.7, 2.6, 0.7))


static func logs(k: TownKit, _o: Dictionary) -> void:
	for r in 3:
		for i in 4 - r:
			var z := (i - (3 - r) * 0.5) * 0.46
			k.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(-1.5 + k.rng.randf_range(-0.1, 0.1), 0.23 + r * 0.4, z)))
			k.cyl(L.WOOD, Vector3.ZERO, 0.22, 0.22, 3.0, 8, WOOD * k.rng.randf_range(0.75, 1.0))
			k.pop()
	k.col_box(Vector3(-1.5, 0, -0.95), Vector3(1.5, 1.2, 0.95))


## 長條旗：鐵灰底、鏽紅橫帶
static func banner(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 5.4)
	k.cyl(L.ROCK, Vector3.ZERO, 0.08, 0.06, h, 6, TownKit.IRON)
	k.beam(Vector3(-0.55, h - 0.2, 0.08), Vector3(0.55, h - 0.2, 0.08), 0.06, 0.06, TownKit.IRON, L.ROCK)
	for s: float in [-1.0, 1.0]:
		var z := 0.1 + s * 0.012
		for e: Array in [[h - 0.25, h - 0.9, Color(0.22, 0.23, 0.26)], [h - 0.9, h - 1.25, Color(0.46, 0.20, 0.13)], [h - 1.25, h - 2.4, Color(0.22, 0.23, 0.26)]]:
			k.quad(L.CLOTH, [Vector3(-0.45, e[0], z), Vector3(0.45, e[0], z), Vector3(0.45, e[1], z), Vector3(-0.45, e[1], z)], Vector3(0, 0, s), [Vector2(0, -e[0]), Vector2(0.9, -e[0]), Vector2(0.9, -e[1]), Vector2(0, -e[1])], e[2])
	k.col_cyl(Vector3.ZERO, 0.2, 2.0)


## 圍籬：block 琢石院牆，其他沿用 A 國
static func fence(k: TownKit, o: Dictionary) -> void:
	if o.get("kind", "") != "block":
		TownPartsA.fence(k, o)
		return
	var hl: float = o["ln"] * 0.5
	k.box(L.ASHLAR, Vector3(-hl - 0.2, -0.6, -0.35), Vector3(hl + 0.2, 2.0, 0.35), W, -1, "-y")
	k.box(L.ASHLAR, Vector3(-hl - 0.2, 2.0, -0.45), Vector3(hl + 0.2, 2.2, 0.45), W)
	k.col_box(Vector3(-hl - 0.2, -0.5, -0.35), Vector3(hl + 0.2, 2.2, 0.35))
