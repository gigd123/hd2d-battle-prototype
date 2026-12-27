class_name TownPartsC
extends RefCounted
## C 國（伊斯卡爾王國）的建築零件：灰岩、咖啡色木頭、厚積雪（不用藍色，Leo 2026-12-23）；石牆下寬上窄、塔又矮又胖。
## 民房、馬廄、攤位等沿用 A 國的做法，換成灰石與木板屋頂，由 TownKit 的 stone／remap／snowy 統一處理積雪、冰柱與炊煙。
## 城鎮中央是石頭圈的營火，不是概念圖的大火盆（Leo 2026-12-24 覺得不合理）；鐵火籃只有及腰高。

const L := TownKit.L
const OWN := ["wall", "tower", "gate", "hall", "keep", "bonfire", "brazier", "bench", "pond", "rock", "woodshed", "logs", "flagpole"]
const WHITE := Color.WHITE
const WOOD := Color(0.92, 0.84, 0.78)


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	k.stone = Color(0.66, 0.68, 0.73)
	k.remap = {L.SLATE: L.SHAKE}
	k.snowy = true
	k.smoky = true
	if id in OWN:
		Callable(TownPartsC, id).call(k, o)
	else:
		if id in ["house", "stable", "well"] and not o.has("roof"):
			o["roof"] = "shake"
		o["tint"] = Color(1.0, 0.74, 0.42)          # 兵器架上的藍盾壓成灰
		TownPartsA.build(id, k, o)


# ---------------------------------------------------------------------------
# 城牆與塔
# ---------------------------------------------------------------------------
static func wall(k: TownKit, o: Dictionary) -> void:
	if o.get("palisade", false):
		TownPartsD.wall(k, o)              # 森林木石堡的木柵
		return
	o["skin"] = "rock"
	TownPartsB.wall(k, o)


## 矮胖圓塔：下寬上窄，城垛、木地板；shape = "square" 方塔，上面一間木屋（門樓、主堡用）
static func tower(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 4.0)
	var h: float = o.get("h", 8.6)
	if o.get("shape", "round") == "square":
		var b := h * 0.10
		k.frustum(L.RUBBLE, Vector2(-r - b, -r - b), Vector2(r + b, r + b), -1.0, Vector2(-r, -r), Vector2(r, r), h, WHITE)
		k.box(L.ASHLAR, Vector3(-r - 0.12, h - 0.3, -r - 0.12), Vector3(r + 0.12, h, r + 0.12), WHITE)
		for i in 4:
			k.push_at(Vector3.ZERO, i * 90.0)
			k.decor("slit", Vector3(0, h * 0.62, r + b * 0.42))
			k.pop()
		_hut(k, r + 0.35, h)
		return
	var r0 := r * 1.24
	k.cyl(L.RUBBLE, Vector3(0, -1.0, 0), r0 * 1.03, r0, 1.0, 16, WHITE, false)
	k.cyl(L.RUBBLE, Vector3.ZERO, r0, r, h - 0.6, 16, WHITE, false)
	k.cyl(L.ASHLAR, Vector3(0, h - 0.6, 0), r, r * 1.12, 0.6, 16, WHITE, false)
	k.cyl(L.PLANK, Vector3(0, h, 0), r * 1.12, r * 1.12, 0.04, 16, WOOD)
	for i in 16:
		k.push_at(Vector3.ZERO, (i + 0.5) * 22.5)
		var s := r * 1.12 * tan(PI / 16.0)
		var z := r * 1.12 * cos(PI / 16.0)
		k.box(L.RUBBLE, Vector3(-s, h, z - 0.45), Vector3(s, h + (1.45 if i % 2 == 0 else 0.6), z), WHITE, -1, "-y")
		k.pop()
	for i in 4:
		k.push_at(Vector3.ZERO, i * 90.0 + 22.5)
		k.decor("slit", Vector3(0, h * 0.55, lerpf(r0, r, 0.55) - 0.02))
		k.pop()
	var pts := PackedVector3Array()
	for i in 12:
		var d := Vector3(sin(TAU * i / 12.0), 0, cos(TAU * i / 12.0))
		pts.append(d * r0)
		pts.append(d * r * 1.1 + Vector3(0, h, 0))
	k.col_hull(pts)


## 塔頂的木造小屋：木板牆、木骨架、積雪四坡頂。e 半寬
static func _hut(k: TownKit, e: float, y: float) -> void:
	k.box(L.PLANK, Vector3(-e, y, -e), Vector3(e, y + 2.2, e), WOOD, -1, "+y")
	for i in 4:
		k.push_at(Vector3.ZERO, i * 90.0)
		k.push_at(Vector3(0, y, e))
		k.box(L.WOOD, Vector3(-e, -0.1, 0), Vector3(e, 0.14, 0.08), TownKit.DARK, 0, "-z")
		k.box(L.WOOD, Vector3(-e, 2.0, 0), Vector3(e, 2.2, 0.08), TownKit.DARK, 0, "-z")
		for x: float in [-e + 0.1, 0.0, e - 0.1]:
			k.box(L.WOOD, Vector3(x - 0.09, 0, 0), Vector3(x + 0.09, 2.2, 0.07), TownKit.DARK, 1, "-z")
		for s: float in [-1.0, 1.0]:
			k.decor("small", Vector3(s * e * 0.5, 1.2, 0.0), Vector3.RIGHT, 0.95)
			k.beam(Vector3(s * e * 0.7, -0.9, -0.3), Vector3(s * e * 0.7, -0.05, 0.02), 0.13, 0.13)
		k.pop()
		k.pop()
	k.hip(L.SHAKE, e * 2.0 + 1.0, e * 2.0 + 1.0, y + 2.2, e * 1.15)
	k.cyl(L.WOOD, Vector3(0, y + 2.2 + e * 1.15, 0), 0.08, 0.05, 0.8, 6, TownKit.DARK)


## 城門：兩座塔夾一個拱門。城內在 +Z。shape round（城鎮）／square（城堡，塔頂有木屋、門上有木廊）；closed 關著
static func gate(k: TownKit, o: Dictionary) -> void:
	var gap: float = o.get("gap", 7.0)
	var r: float = o.get("r", 3.0)
	var h: float = o.get("h", 9.0)
	var wh: float = o.get("wall_h", 6.0) + 0.9
	var sq: bool = o.get("shape", "round") == "square"
	var ow := 4.8
	var dp := r * 1.7
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * (gap * 0.5 + r), 0, 0))
		tower(k, {"r": r, "h": h, "shape": o.get("shape", "round")})
		k.pop()
	k.arch_wall(L.RUBBLE, gap + 1.0, wh, dp + 0.8, ow, 2.9, 4.9, WHITE, 0.4)
	for s: float in [-1.0, 1.0]:
		k.crenels(L.RUBBLE, -gap * 0.5, gap * 0.5, wh, s * (dp * 0.5 - 0.22), 0.44, WHITE)
	if sq:
		# 門上的木廊
		k.box(L.PLANK, Vector3(-gap * 0.5, wh, -dp * 0.5 - 0.3), Vector3(gap * 0.5, wh + 2.1, dp * 0.5 + 0.3), WOOD, -1, "+y")
		for s: float in [-1.0, 1.0]:
			k.push_at(Vector3(0, wh, s * (dp * 0.5 + 0.3)), 0.0 if s > 0 else 180.0)
			TownPartsA._timber(k, gap, 0.05, 2.1, false, false)
			for x: float in [-1.8, 0.0, 1.8]:
				k.decor("small", Vector3(x, 1.25, 0.02))
			k.pop()
		k.gable(L.SHAKE, gap, dp + 0.6, wh + 2.1, 1.5, 0.4, 0.14)
	if o.get("closed", false):
		k.box(L.PLANK, Vector3(-ow * 0.5, 0, -0.3), Vector3(ow * 0.5, 4.9, 0.0), WOOD * 0.86)
		for y: float in [0.6, 2.4, 3.9]:
			k.box(L.ROCK, Vector3(-ow * 0.5, y, -0.36), Vector3(ow * 0.5, y + 0.18, 0.06), TownKit.IRON)
		k.box(L.WOOD, Vector3(-0.05, 0, -0.34), Vector3(0.05, 4.9, 0.04), TownKit.DARK, 1)
		k.col_box(Vector3(-ow * 0.5, 0, -0.5), Vector3(ow * 0.5, 5.0, 0.2))
	else:
		for s: float in [-1.0, 1.0]:
			k.box(L.PLANK, Vector3(minf(s * ow * 0.5, s * (ow * 0.5 - 0.14)), 0, -0.4), Vector3(maxf(s * ow * 0.5, s * (ow * 0.5 - 0.14)), 2.9, 2.0), WOOD * 0.9)


# ---------------------------------------------------------------------------
# 領主大廳與主堡
# ---------------------------------------------------------------------------
## 長屋形大廳：下層厚石牆、上層挑出的木造樓層、大雪頂；正面兩座小方塔夾大門
static func hall(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 24.0)
	var d: float = o.get("d", 11.0)
	var h: float = o.get("h", 6.0)
	var hw := w * 0.5
	var hd := d * 0.5
	k.frustum(L.RUBBLE, Vector2(-hw - 0.7, -hd - 0.7), Vector2(hw + 0.7, hd + 0.7), -1.0, Vector2(-hw, -hd), Vector2(hw, hd), h, WHITE)
	var e := 0.55
	k.box(L.PLASTER, Vector3(-hw - e, h, -hd - e), Vector3(hw + e, h + 2.8, hd + e), Color(0.72, 0.67, 0.60), -1, "+y")
	k.box(L.WOOD, Vector3(-hw - e - 0.05, h - 0.2, -hd - e - 0.05), Vector3(hw + e + 0.05, h + 0.08, hd + e + 0.05), TownKit.DARK, 0)
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		k.push_at(Vector3(0, 0, hd if side % 2 == 0 else hw))
		var n := maxi(roundi(fw / 3.6), 2)
		for i in n:
			var x := (i + 0.5 - n * 0.5) * fw / n
			if side != 0 or absf(x) > 7.4:
				k.decor("stone_window", Vector3(x, h * 0.58, 0.32), Vector3.RIGHT, 1.1)
			k.beam(Vector3(x, h - 1.1, 0.05), Vector3(x, h - 0.12, e + 0.02), 0.16, 0.16)
		k.pop()
		k.push_at(Vector3(0, h, (hd if side % 2 == 0 else hw) + e))
		TownPartsA._timber(k, fw + e * 2.0, 0.1, 2.8, false, true)
		k.pop()
		k.pop()
	var top := h + 2.8
	var rise := d * 0.52
	k.gable(L.SHAKE, w + 2.2, d + e * 2.0, top, rise, 0.6, 0.18)
	for s: float in [-1.0, 1.0]:
		TownPartsA._gable_end(k, s * (hw + e), s, d + e * 2.0, top, rise, L.PLANK, WOOD, 0.6, false)
		var cx := s * hw * 0.68
		k.box(L.RUBBLE, Vector3(cx - 0.6, top, -hd * 0.3 - 0.55), Vector3(cx + 0.6, top + rise + 1.5, -hd * 0.3 + 0.55), WHITE, -1, "-y")
		k.box(L.ASHLAR, Vector3(cx - 0.72, top + rise + 1.5, -hd * 0.3 - 0.67), Vector3(cx + 0.72, top + rise + 1.75, -hd * 0.3 + 0.67), WHITE)
		k.smoke(Vector3(cx, top + rise + 1.8, -hd * 0.3))
		TownPartsA._dormer(k, s * 5.6, d + e * 2.0, top, rise, L.SHAKE, WOOD, 1.0)
	_front(k, hd, 4.8, 2.1, 6.6, 5.4)


## 正面：兩座小方塔、中間拱門與木廊、石階、門口火籃。z 牆面、sx 塔中心、r 塔半寬、h 塔高、mid 門面高
static func _front(k: TownKit, z: float, sx: float, r: float, h: float, mid: float) -> void:
	k.push_at(Vector3(0, 0, z + 1.0))
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * sx, 0, 0))
		tower(k, {"shape": "square", "r": r, "h": h})
		k.pop()
	var fw := sx - r + 0.1
	k.box(L.RUBBLE, Vector3(-fw, -0.5, -1.5), Vector3(fw, mid, 0.6), WHITE, -1, "-y-z")
	k.col_box(Vector3(-fw, -0.5, -1.5), Vector3(fw, mid, 0.6))
	k.decor("arch_door", Vector3(0, 2.25, 0.62), Vector3.RIGHT, 1.25)
	k.box(L.PLANK, Vector3(-fw, mid, -1.2), Vector3(fw, mid + 1.8, 0.95), WOOD, -1, "+y")
	k.push_at(Vector3(0, mid, 0.95))
	TownPartsA._timber(k, fw * 2.0, 0.02, 1.8, false, false)
	k.decor("shutters", Vector3(0, 1.0, 0.04), Vector3.RIGHT, 0.8)
	k.pop()
	k.slab(L.SHAKE, Vector3(-fw, mid + 1.65, 1.35), Vector3(fw, mid + 1.65, 1.35), Vector3(fw, mid + 3.2, -1.4), Vector3(-fw, mid + 3.2, -1.4), 0.14)
	k.push_at(Vector3(0, 0, 0.6))
	TownPartsA.steps(k, fw * 2.0 - 1.4, 0.66, 1.5, false)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * (sx + 0.2), 0, r + 1.5))
		brazier(k, {})
		k.pop()
	k.pop()


## 城堡主堡：方形厚重石樓，四角方塔、城垛、中間雪頂；正面同大廳
static func keep(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 17.0)
	var d: float = o.get("d", 13.0)
	var h: float = o.get("h", 13.0)
	var hw := w * 0.5
	var hd := d * 0.5
	k.frustum(L.RUBBLE, Vector2(-hw - 1.2, -hd - 1.2), Vector2(hw + 1.2, hd + 1.2), -1.0, Vector2(-hw, -hd), Vector2(hw, hd), h, WHITE)
	k.box(L.ASHLAR, Vector3(-hw - 0.25, h - 0.4, -hd - 0.25), Vector3(hw + 0.25, h, hd + 0.25), WHITE)
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		var z := hd if side % 2 == 0 else hw
		k.crenels(L.RUBBLE, -fw * 0.5, fw * 0.5, h, z - 0.1, 0.46, WHITE)
		var n := maxi(roundi(fw / 3.6), 2)
		for i in n:
			var x := (i + 0.5 - n * 0.5) * fw / n
			k.decor("gothic", Vector3(x, h * 0.80, z + 0.30), Vector3.RIGHT, 1.0)
			if side != 0:
				k.decor("slit", Vector3(x, h * 0.42, z + 0.72))
		k.pop()
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var x := sx * (hw - 0.7)
			var z := sz * (hd - 0.7)
			k.box(L.RUBBLE, Vector3(x - 1.4, h * 0.45, z - 1.4), Vector3(x + 1.4, h + 3.2, z + 1.4), WHITE, -1, "-y")
			k.push_at(Vector3(x, 0, z))
			for i in 4:
				k.push_at(Vector3.ZERO, i * 90.0)
				k.crenels(L.RUBBLE, -1.4, 1.4, h + 3.2, 1.2, 0.4, WHITE)
				k.pop()
			if sz < 0.0:
				k.smoke(Vector3(0, h + 3.4, 0))
			k.pop()
	k.box(L.PLANK, Vector3(-hw + 1.9, h, -hd + 1.6), Vector3(hw - 1.9, h + 1.3, hd - 1.6), WOOD, -1, "-y+y")
	k.hip(L.SHAKE, w - 3.0, d - 2.4, h + 1.3, 4.2, w - d)
	_front(k, hd + 0.8, 5.0, 2.3, 7.2, 5.4)


# ---------------------------------------------------------------------------
# 火、冰、雪地的東西
# ---------------------------------------------------------------------------
## 廣場中央的營火：石頭圍一圈（直徑約 2 公尺）、疊成尖堆的木柴
static func bonfire(k: TownKit, _o: Dictionary) -> void:
	k.cyl(L.SOIL, Vector3(0, -0.02, 0), 1.5, 1.4, 0.06, 14, Color(0.30, 0.28, 0.28, 0.1))
	for i in 13:
		var a := TAU * i / 13.0
		k.blob(L.ROCK, Vector3(sin(a) * 1.12, 0.10, cos(a) * 1.12), Vector3(0.27, 0.24, 0.24) * k.rng.randf_range(0.85, 1.2), Color(0.72, 0.72, 0.76, 0.1), 6, 4)
	for i in 8:
		var a := TAU * i / 8.0 + k.rng.randf_range(-0.2, 0.2)
		k.beam(Vector3(sin(a) * 0.72, 0.08, cos(a) * 0.72), Vector3(-sin(a) * 0.12, k.rng.randf_range(0.95, 1.2), -cos(a) * 0.12), 0.17, 0.17, Color(0.46, 0.36, 0.30, 0.1))
	for i in 5:
		k.blob(L.CLOTH, Vector3(k.rng.randf_range(-0.4, 0.4), 0.14, k.rng.randf_range(-0.4, 0.4)), Vector3(0.16, 0.10, 0.16), Color(1.0, 0.42, 0.12), 6, 3)
	k.col_cyl(Vector3.ZERO, 1.35, 1.2)
	var f := TownFx.fire(1.0, true)
	f.position = Vector3(0, 0.5, 0)
	k.extra.append(f)


## 及腰高的鐵火籃：三隻腳、一個鐵條籃子
static func brazier(k: TownKit, _o: Dictionary) -> void:
	for i in 3:
		var a := TAU * i / 3.0
		k.beam(Vector3(sin(a) * 0.32, 0, cos(a) * 0.32), Vector3(sin(a) * 0.14, 0.72, cos(a) * 0.14), 0.05, 0.05, TownKit.IRON, L.ROCK)
	for i in 8:
		var a := TAU * i / 8.0
		k.beam(Vector3(sin(a) * 0.17, 0.66, cos(a) * 0.17), Vector3(sin(a) * 0.30, 1.05, cos(a) * 0.30), 0.04, 0.05, TownKit.IRON, L.ROCK)
	k.cyl(L.ROCK, Vector3(0, 0.62, 0), 0.14, 0.18, 0.08, 8, TownKit.IRON)
	k.cyl(L.ROCK, Vector3(0, 0.98, 0), 0.29, 0.30, 0.05, 8, TownKit.IRON, false)
	k.cyl(L.CLOTH, Vector3(0, 0.72, 0), 0.18, 0.25, 0.22, 7, Color(1.0, 0.40, 0.10))
	k.col_cyl(Vector3.ZERO, 0.34, 1.1)
	var f := TownFx.fire(0.42, false)
	f.position = k.xf * Vector3(0, 0.98, 0)
	k.extra.append(f)


## 半圓木做的長凳
static func bench(k: TownKit, _o: Dictionary) -> void:
	k.box(L.WOOD, Vector3(-1.1, 0.36, -0.2), Vector3(1.1, 0.48, 0.2), WOOD, 0)
	for s: float in [-0.8, 0.8]:
		k.cyl(L.WOOD, Vector3(s, 0, 0), 0.17, 0.17, 0.38, 7, TownKit.DARK, false)
	k.col_box(Vector3(-1.1, 0, -0.2), Vector3(1.1, 0.5, 0.2))


## 結冰的池塘：不規則的冰面，邊上一圈雪堆與枯草
static func pond(k: TownKit, o: Dictionary) -> void:
	var rx: float = o.get("rx", 9.0)
	var rz: float = o.get("rz", 6.0)
	const N := 22
	var p := func(i: int, s: float) -> Vector3:
		var a := TAU * (i % N) / N
		var w := (1.0 + 0.13 * sin(a * 3.0 + 1.0) + 0.07 * sin(a * 5.0)) * s
		return Vector3(cos(a) * rx * w, 0, sin(a) * rz * w)
	for i in N:
		var a: Vector3 = p.call(i, 1.0)
		var b: Vector3 = p.call(i + 1, 1.0)
		var up := Vector3(0, 0.05, 0)
		k.tri(L.ICE, up, a + up, b + up, Vector3.UP, Vector2.ZERO, Vector2(a.x, a.z), Vector2(b.x, b.z), Color(0.80, 0.86, 0.92))
		var c: Vector3 = p.call(i, 1.07) + Vector3(0, 0.24, 0)
		var d: Vector3 = p.call(i + 1, 1.07) + Vector3(0, 0.24, 0)
		var e: Vector3 = p.call(i, 1.2) + Vector3(0, -0.1, 0)
		var f: Vector3 = p.call(i + 1, 1.2) + Vector3(0, -0.1, 0)
		k.quad(L.SNOW, [a, b, d, c], Vector3(-a.x, rx, -a.z), [Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(d.x, d.z), Vector2(c.x, c.z)], Color(0.88, 0.91, 0.97, 0.1))
		k.quad(L.SNOW, [c, d, f, e], Vector3(a.x, rx, a.z), [Vector2(c.x, c.z), Vector2(d.x, d.z), Vector2(f.x, f.z), Vector2(e.x, e.z)], Color(1, 1, 1, 0.1))
	for i in 9:
		var a := k.rng.randi() % N
		k.push_at(p.call(a, 1.1), k.rng.randf() * 360.0)
		if i < 3:
			k.blob(L.ROCK, Vector3(0, 0.1, 0), Vector3(0.7, 0.42, 0.5), Color(0.8, 0.8, 0.84), 7, 4)
		else:
			for j in 7:
				var q := Vector3(k.rng.randf_range(-0.3, 0.3), 0, k.rng.randf_range(-0.3, 0.3))
				k.beam(q, q + Vector3(k.rng.randf_range(-0.2, 0.2), k.rng.randf_range(0.7, 1.2), k.rng.randf_range(-0.2, 0.2)), 0.04, 0.05, Color(0.86, 0.74, 0.50), L.HAY)
		k.pop()


## 露出雪地的大石頭
static func rock(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	for i in 3:
		var p := Vector3((i - 1) * 1.1 * s, 0.15 * s, k.rng.randf_range(-0.5, 0.5) * s)
		k.blob(L.ROCK, p, Vector3(1.0, 0.8, 0.85) * s * k.rng.randf_range(0.6, 1.1), Color(0.78, 0.78, 0.82), 7, 5)
	k.col_box(Vector3(-1.7, -0.3, -0.7) * s, Vector3(1.7, 0.8, 0.7) * s)


## 獨立的柴棚：單斜頂、裡面兩堆柴
static func woodshed(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 4.4)
	k.box(L.PLANK, Vector3(-w * 0.5, 0, -0.08), Vector3(w * 0.5, 2.6, 0.0), WOOD, -1, "-y")
	TownPartsA.lean_to(k, {"w": w, "d": 2.2, "h": 2.6, "roof": "shake"})
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * w * 0.23, 0, 0.75))
		TownPartsA.woodpile(k, {"rows": 5})
		k.pop()
	k.col_box(Vector3(-w * 0.5, 0, -0.1), Vector3(w * 0.5, 2.6, 0.1))


## 露天的大柴堆：幾堆原木並排
static func logs(k: TownKit, o: Dictionary) -> void:
	for i in int(o.get("n", 2)):
		k.push_at(Vector3(0, 0, (i - 0.5) * 1.35))
		TownPartsA.woodpile(k, {"rows": 6})
		k.pop()


## 旗桿：灰布旗，不用藍色
static func flagpole(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 7.0)
	k.cyl(L.WOOD, Vector3.ZERO, 0.10, 0.06, h, 7, TownKit.DARK)
	for s: float in [-1.0, 1.0]:
		k.quad(L.CLOTH, [Vector3(0.05, h - 0.2, 0), Vector3(2.1, h - 0.4, 0.2), Vector3(2.0, h - 1.5, 0.25), Vector3(0.05, h - 1.5, 0)], Vector3(0, 0, s), [Vector2(0, 0), Vector2(2, 0), Vector2(2, 1.3), Vector2(0, 1.3)], Color(0.62, 0.62, 0.64))
		k.quad(L.CLOTH, [Vector3(0.05, h - 0.75, s * 0.02), Vector3(2.05, h - 0.85, 0.22 + s * 0.02), Vector3(2.05, h - 1.05, 0.23 + s * 0.02), Vector3(0.05, h - 0.95, s * 0.02)], Vector3(0, 0, s), [Vector2(0, 0), Vector2(2, 0), Vector2(2, 0.2), Vector2(0, 0.2)], Color(0.26, 0.24, 0.24))
	k.col_cyl(Vector3.ZERO, 0.2, 2.0)
