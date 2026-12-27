class_name TownPartsD
extends RefCounted
## D 國（斯卡德海姆王國）的建築零件：石基上的原木尖樁牆、木造瞭望塔、茅草長屋（屋脊一排交叉木角）、碼頭與木船。
## 照 Leo 2026-12-24 的概念圖。寫法同 TownPartsA；OWN 沒列的零件（攤位、馬廄、牲畜…）沿用 A。

const L := TownKit.L
const OWN := ["wall", "tower", "gate", "house", "hall", "granary", "shed", "cliff", "stairs", "wall_stairs", "dock", "boat", "fishrack", "banner", "fence", "well", "inner_gate", "reeds", "rock"]
const LOG := Color(0.80, 0.68, 0.56)
const PLANKS := Color(0.86, 0.76, 0.66)
const BASE := Color(0.72, 0.71, 0.70)
const ROCK := Color(0.84, 0.72, 0.58)
const DAUB := Color(0.78, 0.70, 0.56)


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	k.stone = Color(0.80, 0.79, 0.78)
	k.smoky = true
	if id in OWN:
		Callable(TownPartsD, id).call(k, o)
	elif id == "bridge":
		TownPartsB.bridge(k, o)               # 木橋（A 國那座是石造的）
	else:
		if id == "stable" and not o.has("roof"):
			o["roof"] = "thatch"
		o["tint"] = Color(1.0, 0.62, 0.34)          # 兵器架上的藍盾壓成褐色
		TownPartsA.build(id, k, o)


## 一排削尖的原木：沿 x 從 x0 到 x1，底 ya→yb，高 h
static func _stakes(k: TownKit, x0: float, x1: float, z: float, ya: float, yb: float, h: float, r := 0.17) -> void:
	var n := maxi(roundi((x1 - x0) / (r * 2.05)), 1)
	for i in n:
		var t := (i + 0.5) / n
		var c := Vector3(lerpf(x0, x1, t), lerpf(ya, yb, t), z)
		var hh := h + k.rng.randf_range(-0.14, 0.14)
		var tint := LOG * k.rng.randf_range(0.74, 1.0)
		k.push(Transform3D(Basis(Vector3.UP, k.rng.randf() * TAU), c))
		_log_up(k, r, hh, tint)
		k.pop()


static func _log_up(k: TownKit, r: float, h: float, tint: Color) -> void:
	# 木紋要直的，所以貼圖轉 90 度（不用 cyl）
	const N := 6
	for i in N:
		var a := TAU * i / N
		var b := TAU * (i + 1) / N
		var p := Vector3(sin(a) * r, 0, cos(a) * r)
		var q := Vector3(sin(b) * r, 0, cos(b) * r)
		var n := (p + q).normalized()
		var up := Vector3(0, h, 0)
		k.quad(L.WOOD, [p, q, q + up, p + up], n, [Vector2(0, a * r), Vector2(0, b * r), Vector2(h, b * r), Vector2(h, a * r)], tint)
		k.tri(L.WOOD, p + up, q + up, up + Vector3(0, 0.38, 0), n + Vector3(0, 0.45, 0), Vector2(0, a * r), Vector2(0, b * r), Vector2(0.4, 0), tint * 1.12)


## 城牆：石頭基座、外側一排尖樁、內側木棧道。h 棧道高；base 石基高；rail 內側欄杆、rail_gap 樓梯口
static func wall(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o.get("h", 5.0)
	var hl := ln * 0.5
	var b: float = o.get("base", h * 0.55)
	k.frustum(L.RUBBLE, Vector2(-hl, -1.7), Vector2(hl, 0.35), -1.2, Vector2(-hl, -1.3), Vector2(hl, 0.2), b, BASE, false)
	_stakes(k, -hl, hl, -0.92, b - 0.1, b - 0.1, h + 1.75 - b)
	k.beam(Vector3(-hl, h + 1.0, -0.72), Vector3(hl, h + 1.0, -0.72), 0.1, 0.16, LOG * 0.8)
	k.beam(Vector3(-hl, (b + h) * 0.5, -0.72), Vector3(hl, (b + h) * 0.5, -0.72), 0.1, 0.16, LOG * 0.8)
	k.box(L.PLANK, Vector3(-hl, h - 0.12, -0.8), Vector3(hl, h, 1.35), PLANKS)
	k.box(L.WOOD, Vector3(-hl, h - 0.32, 1.05), Vector3(hl, h - 0.12, 1.25), LOG * 0.8, 0)
	var n := maxi(roundi(ln / 2.8), 1)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * ln / n
		k.box(L.WOOD, Vector3(x - 0.12, -0.3, 1.02), Vector3(x + 0.12, h - 0.3, 1.26), LOG * 0.86, 1, "-y")
		k.beam(Vector3(x, h - 1.1, 1.14), Vector3(x + 0.8, h - 0.3, 1.14), 0.1, 0.1, LOG * 0.8)
	k.col_box(Vector3(-hl, -1.0, -1.35), Vector3(hl, h, 1.35))
	k.col_box(Vector3(-hl, h, -1.2), Vector3(hl, h + 2.2, -0.7))
	if o.get("rail", false):
		var skip: Vector2 = o.get("rail_gap", Vector2(999, 999))
		var m := maxi(roundi(ln / 1.0), 1)
		for i in m:
			var a := -hl + i * ln / m
			var c := a + ln / m
			if (a + c) * 0.5 > skip.x and (a + c) * 0.5 < skip.y:
				continue
			if i % 2 == 0:
				k.box(L.WOOD, Vector3(a - 0.06, h, 1.18), Vector3(a + 0.06, h + 1.0, 1.3), LOG * 0.86, 1, "-y")
			k.box(L.WOOD, Vector3(a, h + 0.88, 1.2), Vector3(c, h + 1.0, 1.28), LOG * 0.9, 0)
			k.col_box(Vector3(a, h, 1.15), Vector3(c, h + 1.1, 1.3))


## 瞭望塔：石基、原木塔身、上層開放式崗亭與木板尖頂。r 半寬、h 平台高；top "roof"／"open"
static func tower(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 2.1)
	var h: float = o.get("h", 7.4)
	var b := 2.4
	k.frustum(L.RUBBLE, Vector2(-r - 0.5, -r - 0.5), Vector2(r + 0.5, r + 0.5), -1.2, Vector2(-r - 0.15, -r - 0.15), Vector2(r + 0.15, r + 0.15), b, BASE)
	k.box(L.PLANK, Vector3(-r, b, -r), Vector3(r, h, r), PLANKS, -1, "-y+y")
	k.col_box(Vector3(-r, 0, -r), Vector3(r, h, r))
	var e := r + 0.3
	k.box(L.PLANK, Vector3(-e, h - 0.1, -e), Vector3(e, h + 0.05, e), PLANKS)
	var top := h + 2.6
	for i in 4:
		k.push_at(Vector3.ZERO, i * 90.0)
		k.box(L.WOOD, Vector3(r - 0.2, b - 0.2, r - 0.2), Vector3(r + 0.12, top, r + 0.12), LOG, 1)
		k.box(L.WOOD, Vector3(-r, b + 0.1, r), Vector3(r, b + 0.32, r + 0.09), LOG * 0.9, 0)
		k.box(L.WOOD, Vector3(-e, h - 0.32, r), Vector3(e, h - 0.1, r + 0.14), LOG * 0.9, 0)
		TownPartsA._brace(k, -r + 0.2, b + 0.4, r - 0.2, h - 0.4, 0.1)
		# 崗亭的木板胸牆
		k.box(L.PLANK, Vector3(-e, h, e - 0.1), Vector3(e, h + 0.95, e), PLANKS * 0.95)
		k.box(L.WOOD, Vector3(-e, h + 0.95, e - 0.16), Vector3(e, h + 1.08, e + 0.06), LOG, 0)
		k.pop()
	if o.get("top", "roof") == "roof":
		k.hip(ROOFS[o.get("roof", "shake")], e * 2.0 + 1.0, e * 2.0 + 1.0, top, r * 0.95)
	else:
		for i in 4:
			k.push_at(Vector3.ZERO, i * 90.0)
			k.beam(Vector3(-r, top - 0.1, r), Vector3(r, top - 0.1, r), 0.16, 0.16, LOG)
			k.pop()


const ROOFS := {"shake": L.SHAKE, "thatch": L.THATCH}


## 城門：兩座瞭望塔、中間木棧橋。城內在 +Z；closed 關著
static func gate(k: TownKit, o: Dictionary) -> void:
	var gap: float = o.get("gap", 5.6)
	var r: float = o.get("r", 2.3)
	var h: float = o.get("h", 5.2)
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * (gap * 0.5 + r), 0, 0))
		tower(k, {"r": r, "h": h + 1.6, "roof": o.get("roof", "shake")})
		k.pop()
		k.box(L.WOOD, Vector3(s * gap * 0.5 - 0.2, -0.3, -0.25), Vector3(s * gap * 0.5 + 0.2, h, 0.25), LOG, 1)
		k.beam(Vector3(s * gap * 0.5, h - 1.5, 0), Vector3(s * (gap * 0.5 - 1.3), h - 0.2, 0), 0.22, 0.22, LOG * 0.9)
	var hg := gap * 0.5
	k.box(L.PLANK, Vector3(-hg, h - 0.05, -1.4), Vector3(hg, h + 0.12, 1.4), PLANKS)
	for z: float in [-1.3, 0.0, 1.3]:
		k.box(L.WOOD, Vector3(-hg, h - 0.4, z - 0.15), Vector3(hg, h - 0.05, z + 0.15), LOG * 0.86, 0)
	for s: float in [-1.0, 1.0]:
		k.box(L.PLANK, Vector3(-hg, h + 0.1, s * 1.4 - 0.06), Vector3(hg, h + 0.9, s * 1.4 + 0.06), PLANKS * 0.95)
		var n := roundi(gap / 1.1)
		for i in n:
			var x := (i + 0.5 - n * 0.5) * gap / n
			k.box(L.PLANK, Vector3(x - 0.3, h + 0.9, s * 1.4 - 0.06), Vector3(x + 0.3, h + 1.45, s * 1.4 + 0.06), PLANKS * 0.95)
	k.col_box(Vector3(-hg, h - 0.4, -1.4), Vector3(hg, h + 1.4, 1.4))
	_doors(k, gap - 0.4, h - 1.0, o.get("closed", false))


## 兩扇原木板門；開著時往城內推開
static func _doors(k: TownKit, w: float, h: float, closed: bool) -> void:
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * w * 0.5, 0, 0.1), 0.0 if closed else s * 82.0)
		var x1 := -s * w * 0.5
		k.box(L.PLANK, Vector3(minf(0.0, x1), 0.05, -0.08), Vector3(maxf(0.0, x1), h, 0.08), PLANKS * 0.92)
		for y: float in [0.5, h * 0.5, h - 0.6]:
			k.box(L.WOOD, Vector3(minf(0.0, x1), y, -0.14), Vector3(maxf(0.0, x1), y + 0.2, 0.14), LOG * 0.8, 0)
		k.pop()
	if closed:
		k.col_box(Vector3(-w * 0.5 - 0.3, 0, -0.2), Vector3(w * 0.5 + 0.3, h, 0.4))


## 內區木柵的小門（開著）
static func inner_gate(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 4.6)
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * (w * 0.5 + 0.2), -0.3, 0))
		_log_up(k, 0.26, 3.5, LOG)
		k.pop()
		k.col_cyl(Vector3(s * (w * 0.5 + 0.2), 0, 0), 0.3, 3.0)
	_doors(k, w, 2.4, false)


# ---------------------------------------------------------------------------
# 長屋
# ---------------------------------------------------------------------------
## 茅草長屋：屋脊沿 x、門在 +Z 那面。wall：log 疊木、plank 直木板、daub 土牆木柱
## porch 門口突出的小山牆、shed 側邊棚、smoke 屋頂煙口、chimney 石煙囪、shop 招牌
static func house(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 10.5)
	var d: float = o.get("d", 6.0)
	var h: float = o.get("h", 2.75)
	var style: String = o.get("wall", "log")
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.RUBBLE, Vector3(-hw - 0.15, -1.2, -hd - 0.15), Vector3(hw + 0.15, 0.4, hd + 0.15), BASE * 0.95, -1, "-y")
	k.col_box(Vector3(-hw - 0.1, -0.5, -hd - 0.1), Vector3(hw + 0.1, h, hd + 0.1))
	var lay: int = {"log": L.WOOD, "plank": L.PLANK, "daub": L.PLASTER}[style]
	var tint: Color = {"log": LOG * 0.7, "plank": PLANKS, "daub": DAUB}[style]
	k.box(lay, Vector3(-hw, 0.35, -hd), Vector3(hw, h, hd), tint, 0 if style == "log" else -1, "-y+y")
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		k.push_at(Vector3(0, 0, hd if side % 2 == 0 else hw))
		if style == "log":
			# 一根根疊起來的橫木，轉角交錯突出
			for i in 5:
				var y := 0.6 + i * (h - 0.45) / 5.0 + (0.06 if side % 2 == 0 else 0.0)
				k.beam(Vector3(-fw * 0.5 - 0.28, y, 0.02), Vector3(fw * 0.5 + 0.28, y, 0.02), 0.2, (h - 0.45) / 5.0 - 0.06, LOG * k.rng.randf_range(0.8, 1.0))
		else:
			var n := maxi(roundi(fw / 2.2), 2)
			for i in n + 1:
				var x := clampf(-fw * 0.5 + i * fw / n, -fw * 0.5 + 0.1, fw * 0.5 - 0.1)
				k.box(L.WOOD, Vector3(x - 0.12, 0.3, -0.02), Vector3(x + 0.12, h, 0.09), LOG * 0.85, 1, "-z-y")
			k.box(L.WOOD, Vector3(-fw * 0.5, h - 0.2, -0.02), Vector3(fw * 0.5, h, 0.1), LOG * 0.85, 0, "-z")
		var out := 0.14 if style == "log" else 0.04
		if side == 0:
			var door: float = o.get("door", 0.0)
			k.box(L.WOOD, Vector3(door - 0.85, 0.1, 0), Vector3(door + 0.85, 2.25, out - 0.01), LOG * 0.6, 1, "-z")
			k.decor("farm_door", Vector3(door, 1.15, out))
			k.box(L.PAVE, Vector3(door - 0.9, -0.3, 0), Vector3(door + 0.9, 0.12, 0.9), Color(0.8, 0.8, 0.8), -1, "-y")
			for s: float in [-1.0, 1.0]:
				k.decor("bars", Vector3(s * fw * 0.32, 1.5, out), Vector3.RIGHT, 0.8)
		elif side != 2 or w > 9.0:
			k.decor("bars", Vector3(0, 1.5, out), Vector3.RIGHT, 0.8)
		k.pop()
		k.pop()
	var rise: float = o.get("rise", d * 0.66)
	_thatch(k, w, d, h, rise, L.PLANK if style != "daub" else L.PLASTER, PLANKS * 0.9 if style != "daub" else DAUB)
	if o.has("porch"):
		_porch(k, float(o.get("door", 0.0)), hd, h, 2.4)
	if o.has("chimney"):
		var cx: float = o["chimney"] * hw
		k.box(L.RUBBLE, Vector3(cx - 0.5, h, -0.95), Vector3(cx + 0.5, h + rise + 1.0, 0.05), BASE, -1, "-y")
		k.box(L.ASHLAR, Vector3(cx - 0.6, h + rise + 1.0, -1.05), Vector3(cx + 0.6, h + rise + 1.2, 0.15), BASE)
		k.smoke(Vector3(cx, h + rise + 1.25, -0.45))
	elif o.get("smoke", false):
		k.smoke(Vector3(-hw * 0.3, h + rise + 0.3, 0))
	if o.has("shed"):
		var side_x: float = o["shed"]
		k.push_at(Vector3(side_x * hw, 0, 0), 90.0 * side_x)
		TownPartsA.lean_to(k, {"w": d - 1.4, "d": 2.0, "h": 2.3, "roof": "shake"})
		k.push_at(Vector3(0.4, 0, 0.7))
		TownPartsA.woodpile(k, {})
		k.pop()
		k.pop()
	if o.get("shop", "") != "":
		var sx: float = o.get("sign_x", 2.4)
		k.box(L.WOOD, Vector3(sx - 0.08, 0, hd + 1.35), Vector3(sx + 0.08, 2.8, hd + 1.5), LOG, 1)
		k.beam(Vector3(sx, 2.65, hd + 1.42), Vector3(sx + 1.1, 2.65, hd + 1.42), 0.09, 0.09, LOG)
		for s: float in [-1.0, 1.0]:
			k.decor(o["shop"], Vector3(sx + 0.62, 2.05, hd + 1.42 + s * 0.02), Vector3(s, 0, 0), 1.15)
	if o.has("awning"):
		k.push_at(Vector3(o["awning"], 0, hd))
		TownPartsA.lean_to(k, {"w": 3.6, "d": 2.2, "h": 2.35, "roof": "shake"})
		k.pop()


## 厚茅草頂：屋脊一排交叉木、兩端加長成木角
static func _thatch(k: TownKit, w: float, d: float, y: float, rise: float, glay: int, gt: Color, over := 0.75, layer: int = L.THATCH) -> void:
	k.gable(layer, w + 1.5, d, y, rise, over, 0.44 if layer == L.THATCH else 0.16, Color.WHITE * k.rng.randf_range(0.72, 0.96))
	var hd := d * 0.5
	for s: float in [-1.0, 1.0]:
		var x := s * w * 0.5
		k.tri(glay, Vector3(x, y, -hd), Vector3(x, y, hd), Vector3(x, y + rise, 0), Vector3(s, 0, 0), Vector2(-hd, -y), Vector2(hd, -y), Vector2(0, -y - rise), gt)
		k.box(L.WOOD, Vector3(minf(x, x + s * 0.1), y - 0.1, -hd), Vector3(maxf(x, x + s * 0.1), y + 0.12, hd), LOG * 0.8, 2)
		k.box(L.WOOD, Vector3(minf(x, x + s * 0.1), y, -0.1), Vector3(maxf(x, x + s * 0.1), y + rise - 0.2, 0.1), LOG * 0.8, 1)
		# 交叉木角：順著屋頂邊緣往上，在屋脊上方交叉
		var ex := s * (w * 0.5 + 0.82)
		var dir := Vector3(0, rise, hd).normalized()
		for q: float in [-1.0, 1.0]:
			var a := Vector3(ex, y - over * rise / hd + 0.12, q * (hd + over))
			var u := Vector3(0, dir.y, -q * dir.z)
			k.beam(a, a + u * (Vector2(hd + over, rise + over * rise / hd).length() + 1.15), 0.14, 0.26, LOG)
	var m := maxi(roundi(w / 1.5), 2)
	for i in range(1, m):
		var x := (i - m * 0.5) * w / m
		for s: float in [-1.0, 1.0]:
			k.beam(Vector3(x + s * 0.07, y + rise + 0.55, -s * 0.42), Vector3(x + s * 0.07, y + rise - 0.62, s * 0.86), 0.12, 0.12, LOG)


## 門口突出的小山牆門廊（中心 x、牆面 z）
static func _porch(k: TownKit, x: float, z: float, h: float, out: float) -> void:
	k.push_at(Vector3(x, 0, z))
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 1.5 - 0.13, -0.2, out - 0.26), Vector3(s * 1.5 + 0.13, h, out), LOG, 1)
		k.col_cyl(Vector3(s * 1.5, 0, out - 0.13), 0.18, h)
	k.push_at(Vector3(0, 0, out * 0.5 - 0.6), 90.0)
	k.gable(L.THATCH, out + 2.6, 3.2, h, 1.9, 0.4, 0.34, Color.WHITE * 0.9)
	k.pop()
	var ze := out + 0.72
	for q: float in [-1.0, 1.0]:
		k.beam(Vector3(q * 2.05, h - 0.45, ze), Vector3(-q * 0.62, h + 2.72, ze), 0.13, 0.22, LOG)
	k.pop()


## 領主長屋／大長屋：高大的主屋、兩端較低的側屋、門廊。upper = 屋脊上再加一段高起的天窗頂
static func hall(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 16.0)
	var d: float = o.get("d", 9.0)
	var h: float = o.get("h", 3.4)
	var st: String = o.get("wall", "plank")
	k.push_at(Vector3.ZERO)
	house(k, {"w": w, "d": d, "h": h, "wall": st, "rise": d * 0.62, "smoke": not o.get("upper", false)})
	k.pop()
	if o.get("wings", true):
		for s: float in [-1.0, 1.0]:
			k.push_at(Vector3(s * (w * 0.5 + 1.7), 0, 0), 0.0)
			house(k, {"w": 3.4, "d": d - 2.2, "h": h - 0.6, "wall": st, "rise": (d - 2.2) * 0.60})
			k.pop()
	_porch(k, 0.0, d * 0.5, h - 0.3, 3.0)
	if o.get("upper", false):
		var y := h + d * 0.62 * 0.62
		var uw := w * 0.72
		k.box(L.PLANK, Vector3(-uw * 0.5, y - 0.6, -1.5), Vector3(uw * 0.5, y + 1.7, 1.5), PLANKS, -1, "-y+y")
		_thatch(k, uw, 3.0, y + 1.7, 1.7, L.PLANK, PLANKS, 0.7, L.SHAKE)
		k.smoke(Vector3(0, y + 3.6, 0))


## 高腳穀倉：四根柱架高、木梯
static func granary(k: TownKit, _o: Dictionary) -> void:
	for x: float in [-1.6, 1.6]:
		for z: float in [-1.3, 1.3]:
			k.box(L.WOOD, Vector3(x - 0.15, -0.3, z - 0.15), Vector3(x + 0.15, 1.5, z + 0.15), LOG, 1)
			k.cyl(L.RUBBLE, Vector3(x, 1.3, z), 0.36, 0.36, 0.12, 8, BASE)
	k.col_box(Vector3(-1.8, 0, -1.5), Vector3(1.8, 4.0, 1.5))
	k.box(L.WOOD, Vector3(-2.0, 1.45, -1.7), Vector3(2.0, 1.65, 1.7), LOG * 0.86, 0)
	k.box(L.PLANK, Vector3(-1.75, 1.65, -1.45), Vector3(1.75, 3.7, 1.45), PLANKS, -1, "-y+y")
	k.decor("farm_door", Vector3(0, 2.65, 1.47), Vector3.RIGHT, 0.88)
	_thatch(k, 3.5, 2.9, 3.7, 2.1, L.PLANK, PLANKS, 0.55)
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 0.4, 0, 2.7), Vector3(s * 0.4, 1.65, 1.65), 0.09, 0.09, LOG)
	for i in 5:
		var t := (i + 0.5) / 5.0
		k.box(L.WOOD, Vector3(-0.42, t * 1.6 - 0.03, 2.66 - t), Vector3(0.42, t * 1.6 + 0.04, 2.78 - t), LOG, 0)


## 小木棚（武器店的工棚、柴房）：三面木板、木板頂，正面開口
static func shed(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 4.6)
	var d: float = o.get("d", 3.2)
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.PLANK, Vector3(-hw, 0, -hd), Vector3(hw, 2.4, -hd + 0.12), PLANKS, -1, "-y")
	for s: float in [-1.0, 1.0]:
		k.box(L.PLANK, Vector3(s * hw - 0.06, 0, -hd), Vector3(s * hw + 0.06, 2.2, hd), PLANKS, -1, "-y")
		k.box(L.WOOD, Vector3(s * hw - 0.12, 0, hd - 0.2), Vector3(s * hw + 0.12, 2.3, hd + 0.04), LOG, 1)
	k.gable(L.SHAKE, w + 0.8, d, 2.3, 1.2, 0.45, 0.14)
	k.col_box(Vector3(-hw, 0, -hd), Vector3(hw, 2.4, hd))
	if o.get("fill", "wood") == "wood":
		for s: float in [-1.0, 1.0]:
			k.push_at(Vector3(s * w * 0.23, 0, 0.1))
			TownPartsA.woodpile(k, {})
			k.pop()
	else:
		TownPartsA.forge(k, {})


# ---------------------------------------------------------------------------
# 高地、樓梯
# ---------------------------------------------------------------------------
## 高地邊緣的岩壁：沿 x 長 ln、高 h，低的那邊朝 +Z；stakes = 上緣加一排木柵
static func cliff(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o["h"]
	var hl := ln * 0.5
	k.frustum(L.ROCK, Vector2(-hl - 0.4, -1.7), Vector2(hl + 0.4, 1.1), -0.6, Vector2(-hl - 0.2, -1.7), Vector2(hl + 0.2, 0.15), h, ROCK * 0.9)
	# 大小不一的岩塊：大的高矮錯開，腳下再散一些小的
	var n := maxi(roundi(ln / 1.9), 1)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * ln / n
		var hh := h * k.rng.randf_range(0.34, 0.56)
		k.blob(L.ROCK, Vector3(x + k.rng.randf_range(-0.4, 0.4), hh * 0.85, 0.35), Vector3(k.rng.randf_range(0.9, 1.5), hh, k.rng.randf_range(0.6, 1.0)), ROCK * k.rng.randf_range(0.8, 1.05), 6, 5)
		if i % 2 == 0:
			k.blob(L.ROCK, Vector3(x + k.rng.randf_range(-0.8, 0.8), h * 0.76, -0.05), Vector3(k.rng.randf_range(0.8, 1.3), h * 0.22, 0.5), ROCK * k.rng.randf_range(0.8, 1.0), 6, 4)
		if k.rng.randf() < 0.6:
			var r := k.rng.randf_range(0.25, 0.55)
			k.blob(L.ROCK, Vector3(x + k.rng.randf_range(-0.8, 0.8), 0.1, 1.35), Vector3(r * 1.2, r, r), ROCK * k.rng.randf_range(0.85, 1.05), 6, 4)
	k.box(L.PLASTER, Vector3(-hl - 0.2, h - 0.12, -1.7), Vector3(hl + 0.2, h + 0.02, 0.2), Color(0.24, 0.28, 0.10), -1, "-y")
	if o.get("edge", false):
		# 海崖：一根根矮木樁拉繩，擋人不擋視線
		for i in roundi(ln / 2.4) + 1:
			k.beam(Vector3(-hl + i * 2.4, h - 0.2, -0.9), Vector3(-hl + i * 2.4, h + 1.0, -0.9), 0.14, 0.14, LOG)
		k.beam(Vector3(-hl, h + 0.85, -0.9), Vector3(hl, h + 0.85, -0.9), 0.05, 0.05, Color(0.8, 0.74, 0.6))
		k.col_box(Vector3(-hl, h - 0.5, -1.0), Vector3(hl, h + 2.4, -0.6))
	elif o.get("stakes", true):
		_stakes(k, -hl, hl, -0.35, h - 0.2, h - 0.2, 1.75, 0.15)
		k.col_box(Vector3(-hl, h, -0.55), Vector3(hl, h + 1.8, -0.15))


## 大階梯、上牆樓梯：做法跟 B、A 國一樣，換成木頭踏板與毛石；stone = 石階
static func stairs(k: TownKit, o: Dictionary) -> void:
	k.remap = {L.BRICK: L.RUBBLE} if o.get("stone", false) else {L.PAVE: L.PLANK, L.ASHLAR: L.WOOD, L.BRICK: L.RUBBLE}
	TownPartsB.stairs(k, o)
	k.remap = {}


static func wall_stairs(k: TownKit, o: Dictionary) -> void:
	k.remap = {L.PAVE: L.PLANK, L.ASHLAR: L.PLANK}
	TownPartsA.wall_stairs(k, o)
	k.remap = {}


# ---------------------------------------------------------------------------
# 河邊與街上
# ---------------------------------------------------------------------------
## 小碼頭：從岸邊 z = 0 往 +Z 伸進河裡，長 ln、寬 w
static func dock(k: TownKit, o: Dictionary) -> void:
	var ln: float = o.get("ln", 7.0)
	var w: float = o.get("w", 2.6)
	var hw := w * 0.5
	var n := roundi(ln / 0.42)
	for i in n:
		var z := i * ln / n
		k.box(L.PLANK, Vector3(-hw - k.rng.randf() * 0.1, 0.2, z + 0.02), Vector3(hw + k.rng.randf() * 0.1, 0.3, z + ln / n - 0.02), PLANKS * k.rng.randf_range(0.82, 1.05), 0)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * (hw - 0.2) - 0.1, 0.02, 0), Vector3(s * (hw - 0.2) + 0.1, 0.2, ln), LOG * 0.8, 2)
		for z: float in [0.3, ln * 0.5, ln - 0.2]:
			k.push_at(Vector3(s * (hw + 0.12), -1.8, z))
			k.cyl(L.WOOD, Vector3.ZERO, 0.15, 0.14, 2.75, 7, LOG * 0.9)
			k.pop()
	k.col_box(Vector3(-hw, -0.6, 0), Vector3(hw, 0.3, ln))
	# 上岸的小斜坡：三面都緩緩升到棧板的高度，從旁邊也踩得上去
	k.col_hull(PackedVector3Array([
		Vector3(-hw - 1.1, 0, -1.1), Vector3(hw + 1.1, 0, -1.1), Vector3(-hw - 1.7, -0.4, 1.9), Vector3(hw + 1.7, -0.4, 1.9),
		Vector3(-hw, 0.3, 0), Vector3(hw, 0.3, 0), Vector3(-hw, 0.3, 0.6), Vector3(hw, 0.3, 0.6)]))


## 小木船（船頭朝 +Z）；y 由格局給（水面高度）
static func boat(k: TownKit, _o: Dictionary) -> void:
	const N := 8
	var rim := func(i: int, s: float) -> Vector3:
		var t := float(i) / N * 2.0 - 1.0
		return Vector3(s * 0.72 * (1.0 - pow(absf(t), 2.4)), 0.42 + 0.28 * t * t, t * 2.1)
	var keel := func(i: int) -> Vector3:
		var t := float(i) / N * 2.0 - 1.0
		return Vector3(0, -0.18 + 0.45 * pow(absf(t), 3.0), t * 1.9)
	for i in N:
		for s: float in [-1.0, 1.0]:
			var a: Vector3 = rim.call(i, s)
			var b: Vector3 = rim.call(i + 1, s)
			var c: Vector3 = keel.call(i + 1)
			var d: Vector3 = keel.call(i)
			var uv := [Vector2(a.z, 0), Vector2(b.z, 0), Vector2(c.z, 0.8), Vector2(d.z, 0.8)]
			k.quad(L.WOOD, [a, b, c, d], Vector3(s, -0.5, 0), uv, LOG * 0.9)
			k.quad(L.WOOD, [a, b, c, d], Vector3(-s, 0.5, 0), uv, LOG * 0.62)
			k.beam(a, b, 0.09, 0.09, LOG * 1.1)
	for z: float in [-0.8, 0.5]:
		k.box(L.WOOD, Vector3(-0.62, 0.26, z - 0.14), Vector3(0.62, 0.32, z + 0.14), LOG, 0)
	k.beam(Vector3(-0.3, 0.4, -1.3), Vector3(0.35, 0.5, 1.2), 0.06, 0.06, LOG)
	k.col_box(Vector3(-0.7, -0.3, -2.0), Vector3(0.7, 1.3, 2.0))


## 曬魚架：兩個三角架、一根橫桿、掛一排魚
static func fishrack(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 3.0)
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			k.beam(Vector3(s * w * 0.5, 0, q * 0.6), Vector3(s * w * 0.5, 2.0, -q * 0.12), 0.08, 0.08, LOG)
	k.beam(Vector3(-w * 0.5 - 0.3, 1.85, 0), Vector3(w * 0.5 + 0.3, 1.85, 0), 0.08, 0.08, LOG)
	var n := int(w / 0.42)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * 0.42
		k.beam(Vector3(x, 1.82, 0), Vector3(x, 1.6, 0), 0.02, 0.02, Color(0.8, 0.75, 0.6))
		k.blob(L.CLOTH, Vector3(x, 1.28, 0), Vector3(0.05, 0.32, 0.12), Color(0.52, 0.58, 0.62) * k.rng.randf_range(0.8, 1.1), 6, 5)
		k.tri(L.CLOTH, Vector3(x, 1.02, 0), Vector3(x, 0.84, -0.12), Vector3(x, 0.84, 0.12), Vector3.RIGHT, Vector2.ZERO, Vector2(0.1, 0.1), Vector2(0.2, 0.1), Color(0.44, 0.50, 0.54))
		k.tri(L.CLOTH, Vector3(x, 1.02, 0), Vector3(x, 0.84, -0.12), Vector3(x, 0.84, 0.12), Vector3.LEFT, Vector2.ZERO, Vector2(0.1, 0.1), Vector2(0.2, 0.1), Color(0.44, 0.50, 0.54))
	k.col_box(Vector3(-w * 0.5, 0, -0.4), Vector3(w * 0.5, 1.8, 0.4))


static func well(k: TownKit, o: Dictionary) -> void:
	if o.get("roof", "") != "":
		TownPartsA.well(k, {"roof": "shake"})
		return
	k.cyl(L.PAVE, Vector3(0, -0.3, 0), 2.2, 2.1, 0.34, 9, Color(0.8, 0.78, 0.74))
	k.cyl(L.RUBBLE, Vector3.ZERO, 1.15, 1.05, 0.9, 10, BASE, false)
	k.cyl(L.ASHLAR, Vector3(0, 0.86, 0), 1.2, 1.2, 0.14, 10, BASE)
	k.cyl(L.WATER, Vector3(0, 0.97, 0), 0.8, 0.8, 0.05, 10, Color(0.5, 0.56, 0.62))
	k.col_cyl(Vector3.ZERO, 1.25, 1.2)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 1.2 - 0.12, 0, -0.12), Vector3(s * 1.2 + 0.12, 2.4, 0.12), LOG, 1)
	k.beam(Vector3(-1.6, 2.35, 0), Vector3(1.6, 2.35, 0), 0.22, 0.2, LOG)
	k.beam(Vector3(0, 2.25, 0), Vector3(0, 1.55, 0), 0.04, 0.04, Color(0.8, 0.74, 0.6))
	k.cyl(L.WOOD, Vector3(0, 1.2, 0), 0.16, 0.19, 0.34, 8, LOG)


## 部落布旗：土黃色長布、下緣三個尖角
static func banner(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 5.6)
	k.push_at(Vector3(0, -0.3, 0))
	k.cyl(L.WOOD, Vector3.ZERO, 0.09, 0.06, h + 0.3, 6, LOG)
	k.pop()
	k.beam(Vector3(-0.6, h - 0.3, 0.08), Vector3(0.6, h - 0.3, 0.08), 0.07, 0.07, LOG)
	for s: float in [-1.0, 1.0]:
		var z := 0.1 + s * 0.012
		k.quad(L.CLOTH, [Vector3(-0.5, h - 0.35, z), Vector3(0.5, h - 0.35, z), Vector3(0.5, h - 2.0, z), Vector3(-0.5, h - 2.0, z)], Vector3(0, 0, s), [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1.6), Vector2(0, 1.6)], Color(0.52, 0.31, 0.13))
		for i in 3:
			var x := -0.5 + i / 3.0
			k.tri(L.CLOTH, Vector3(x, h - 2.0, z), Vector3(x + 0.333, h - 2.0, z), Vector3(x + 0.166, h - 2.45, z), Vector3(0, 0, s), Vector2(0, 0), Vector2(0.33, 0), Vector2(0.16, 0.4), Color(0.52, 0.31, 0.13))
		k.quad(L.CLOTH, [Vector3(-0.5, h - 1.0, z + s * 0.01), Vector3(0.5, h - 1.0, z + s * 0.01), Vector3(0.5, h - 1.25, z + s * 0.01), Vector3(-0.5, h - 1.25, z + s * 0.01)], Vector3(0, 0, s), [Vector2(0, 0), Vector2(1, 0), Vector2(1, 0.2), Vector2(0, 0.2)], Color(0.30, 0.20, 0.13))
	k.col_cyl(Vector3.ZERO, 0.2, 2.0)


## 圍籬：log 高木柵（內區、城外拒馬），其他沿用 A 國
static func fence(k: TownKit, o: Dictionary) -> void:
	if o.get("kind", "") != "log":
		TownPartsA.fence(k, o)
		return
	var hl: float = o["ln"] * 0.5
	var ya: float = o.get("ya", 0.0)
	var yb: float = o.get("yb", 0.0)
	_stakes(k, -hl, hl, 0.0, ya - 0.3, yb - 0.3, 2.5, 0.16)
	k.beam(Vector3(-hl, ya + 1.5, 0.2), Vector3(hl, yb + 1.5, 0.2), 0.09, 0.14, LOG * 0.8)
	k.col_box(Vector3(-hl, minf(ya, yb) - 0.3, -0.2), Vector3(hl, maxf(ya, yb) + 2.4, 0.25))


## 河邊的一叢蘆葦與香蒲
static func reeds(k: TownKit, o: Dictionary) -> void:
	for i in int(o.get("n", 16)):
		var p := Vector3(k.rng.randf_range(-1.3, 1.3), -0.5, k.rng.randf_range(-0.6, 0.6))
		var top := p + Vector3(k.rng.randf_range(-0.3, 0.3), k.rng.randf_range(1.5, 2.4), k.rng.randf_range(-0.2, 0.2))
		k.beam(p, top, 0.045, 0.06, Color(0.52, 0.62, 0.26) * k.rng.randf_range(0.75, 1.1))
		if i % 3 == 0:
			k.beam(top, top + (top - p).normalized() * 0.32, 0.11, 0.11, Color(0.50, 0.30, 0.16))


static func rock(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	for i in 3:
		var r: float = s * [1.0, 0.55, 0.35][i]
		k.blob(L.ROCK, Vector3([0.0, 1.2, -1.0][i] * s, r * 0.15, [0.0, 0.4, 0.5][i] * s), Vector3(r, r * 0.75, r * 0.85), ROCK * k.rng.randf_range(0.9, 1.1), 7, 5)
	k.col_box(Vector3(-0.9, -0.5, -0.7) * s, Vector3(1.5, maxf(0.6, 1.1 / s), 0.8) * s)
