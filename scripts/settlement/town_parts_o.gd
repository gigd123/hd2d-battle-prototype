class_name TownPartsO
extends RefCounted
## 赤日綠洲諸部的零件：沙岩城牆與圓塔、尖拱城門、平頂土坯屋、圓頂大廳、金頂宮殿、水池、棕櫚、遮陽布與騎廊。
## 設計依據：乾熱地區共通的做法（厚土牆、小窗、平頂女兒牆、伸出牆面的木椽頭、遮陽布、內院水池）與 Leo 2026-12-23 的據點概念圖；
## 宮殿的組合（方座、角塔、八角鼓座、金頂）是原創，沒有照任何一座真實建築。
## 寫法同 TownPartsA：函式 (k, o)、地面 y = 0、正面朝 +Z。

const L := TownKit.L
const OWN := ["wall", "wall_stairs", "tower", "gate", "house", "hall", "palace", "pool", "palm", "arcade", "pergola", "howdah_dock", "bush", "low_wall", "well"]
const SAND := Color(0.98, 0.95, 0.90)
const TRIM := Color(1.10, 1.06, 0.98)
const MUD := Color(1.0, 0.97, 0.92)
const DARK := Color(0.20, 0.14, 0.10)
const LOG := TownPartsT.LOG
## 遮陽布：磚紅、赭黃、本色、靛青
const CLOTHS := [Color(0.44, 0.12, 0.07), Color(0.62, 0.36, 0.08), Color(0.78, 0.68, 0.50), Color(0.10, 0.22, 0.28)]


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	# 共用零件裡的石頭、磚、鋪石一律換成沙岩，灰泥換成土坯
	k.remap = {L.ASHLAR: L.SANDSTONE, L.RUBBLE: L.SANDSTONE, L.BRICK: L.SANDSTONE, L.PAVE: L.SANDSTONE, L.PLASTER: L.ADOBE}
	k.tints = {L.SANDSTONE: Color(0.86, 0.73, 0.55), L.ADOBE: Color(0.88, 0.74, 0.56), L.HAY: Color(0.86, 0.76, 0.62)}    # 直射陽光很強，牆面壓一階才看得到磚紋
	if id in OWN:
		Callable(TownPartsO, id).call(k, o)
	else:
		TownPartsT.build(id, k, o)


## 尖頂圓頂：底半徑 r，從 y 開始往上
static func _dome(k: TownKit, c: Vector3, r: float, layer: int, tint := Color.WHITE, seg := 18) -> void:
	const PROF := [Vector2(1.0, 0.0), Vector2(1.04, 0.22), Vector2(0.98, 0.48), Vector2(0.80, 0.76), Vector2(0.52, 0.98), Vector2(0.22, 1.12), Vector2(0.0, 1.26)]
	k.cyl(L.SANDSTONE, c - Vector3(0, r * 0.10, 0), r * 1.09, r * 1.09, r * 0.12, seg, TRIM)
	for i in PROF.size() - 1:
		k.cyl(layer, c + Vector3(0, r * PROF[i].y, 0), r * PROF[i].x, r * PROF[i + 1].x, r * (PROF[i + 1].y - PROF[i].y), seg, tint, false)
	var t := c + Vector3(0, r * 1.20, 0)
	k.cyl(L.GOLD, t, r * 0.05 + 0.03, r * 0.03 + 0.02, r * 0.30 + 0.2, 6)
	k.blob(L.GOLD, t + Vector3(0, r * 0.22 + 0.1, 0), Vector3.ONE * (r * 0.07 + 0.05), Color.WHITE, 7, 5)


## 尖拱壁龕：深色的拱形洞＋一圈凸出的邊；中心 x、底 y、寬 w、高 h，貼在 z 這面牆上
static func _arch(k: TownKit, x: float, y: float, w: float, h: float, z: float, fill := DARK, rim := 0.18) -> void:
	const SEG := 6
	var pts: Array[Vector2] = []
	var sp := h - w * 0.72
	for i in SEG + 1:
		var t := float(i) / SEG
		pts.append(Vector2(w * 0.5 * (1.0 - pow(t, 1.7)), sp + (h - sp) * sin(t * PI * 0.5)))
	for s: float in [-1.0, 1.0]:
		k.quad(L.ADOBE, [Vector3(x, y, z), Vector3(x + s * w * 0.5, y, z), Vector3(x + s * w * 0.5, y + sp, z), Vector3(x, y + sp, z)], Vector3.BACK, [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)], fill)
		k.box(L.SANDSTONE, Vector3(minf(x + s * w * 0.5, x + s * (w * 0.5 + rim)), y, z - 0.05), Vector3(maxf(x + s * w * 0.5, x + s * (w * 0.5 + rim)), y + sp, z + 0.12), TRIM, -1, "-y-z")
		for i in SEG:
			var a := pts[i]
			var b := pts[i + 1]
			k.tri(L.ADOBE, Vector3(x, y + sp, z), Vector3(x + s * a.x, y + a.y, z), Vector3(x + s * b.x, y + b.y, z), Vector3.BACK, Vector2.ZERO, Vector2(a.x, 0), Vector2(b.x, b.y), fill)
			var e := Vector2(b.y - a.y, a.x - b.x).normalized() * rim
			var q := [Vector3(x + s * a.x, y + a.y, z + 0.12), Vector3(x + s * b.x, y + b.y, z + 0.12), Vector3(x + s * (b.x + e.x), y + b.y + e.y, z + 0.12), Vector3(x + s * (a.x + e.x), y + a.y + e.y, z + 0.12)]
			k.quad(L.SANDSTONE, q, Vector3.BACK, [Vector2(i, 0), Vector2(i + 1, 0), Vector2(i + 1, 0.3), Vector2(i, 0.3)], TRIM)
			k.quad(L.SANDSTONE, [q[0], q[1], q[1] - Vector3(0, 0, 0.12), q[0] - Vector3(0, 0, 0.12)], Vector3(-s * e.x, -e.y, 0), [Vector2(0, 0), Vector2(0.5, 0), Vector2(0.5, 0.1), Vector2(0, 0.1)], TRIM * 0.8)


# ---------------------------------------------------------------------------
# 城牆
# ---------------------------------------------------------------------------
static func wall(k: TownKit, o: Dictionary) -> void:
	var hl: float = o["ln"] * 0.5
	var h: float = o.get("h", 6.0)
	var base: float = o.get("base", 0.0)          # 城裡那面從多高開始露出來（牆在平台邊時）
	k.frustum(L.SANDSTONE, Vector2(-hl, -1.75), Vector2(hl, 1.1), -2.0, Vector2(-hl, -1.15), Vector2(hl, 1.1), h, SAND)
	k.box(L.SANDSTONE, Vector3(-hl, h - 0.5, -1.32), Vector3(hl, h - 0.2, -1.1), TRIM, -1, "+z")
	k.box(L.SANDSTONE, Vector3(-hl, h - 0.25, 1.0), Vector3(hl, h + 0.02, 1.24), TRIM, -1, "-z")
	k.crenels(L.SANDSTONE, -hl, hl, h, -0.95, 0.45, SAND)
	k.col_box(Vector3(-hl, h, -1.3), Vector3(hl, h + 2.2, -0.7))
	var n := maxi(int(hl * 2.0 / 3.6), 1)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * hl * 2.0 / n
		if h - base > 4.2:
			_arch(k, x, base, 1.9, minf(h - base - 1.0, 4.2), 1.1, Color(0.66, 0.56, 0.44), 0.16)
		k.push_at(Vector3(x, h * 0.62, -1.42), 180.0)
		k.decor("slit", Vector3.ZERO, Vector3.RIGHT, 1.0, Color(1.0, 0.86, 0.66))
		k.pop()
	if o.get("rail", false):
		var skip: Vector2 = o.get("rail_gap", Vector2(999, 999))
		for e: Vector2 in [Vector2(-hl, minf(skip.x, hl)), Vector2(skip.y, hl)]:
			if e.y - e.x > 0.3:
				k.box(L.SANDSTONE, Vector3(e.x, h, 0.82), Vector3(e.y, h + 0.8, 1.1), SAND, -1, "-y")
				k.box(L.SANDSTONE, Vector3(e.x, h + 0.8, 0.76), Vector3(e.y, h + 0.92, 1.16), TRIM)
				k.col_box(Vector3(e.x, h, 0.8), Vector3(e.y, h + 1.2, 1.1))


static func wall_stairs(k: TownKit, o: Dictionary) -> void:
	TownPartsA.wall_stairs(k, o)


## 圓塔：top "crenel" 城垛、"dome" 金色圓頂亭；flag 塔頂掛部落旗
static func tower(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 2.9)
	var h: float = o.get("h", 9.5)
	k.cyl(L.SANDSTONE, Vector3(0, -2.0, 0), r * 1.22, r * 1.03, 4.4, 16, SAND * 0.95, false)
	k.cyl(L.SANDSTONE, Vector3(0, 2.4, 0), r * 1.03, r * 0.96, h - 2.4, 16, SAND, false)
	k.cyl(L.SANDSTONE, Vector3(0, h * 0.52, 0), r * 1.05, r * 1.05, 0.28, 16, TRIM)
	k.cyl(L.SANDSTONE, Vector3(0, h - 0.7, 0), r * 0.97, r * 1.16, 0.7, 16, TRIM, false)
	k.cyl(L.SANDSTONE, Vector3(0, h, 0), r * 1.16, r * 1.16, 0.55, 16, SAND)
	k.col_cyl(Vector3(0, -1.0, 0), r * 1.08, h + 1.0)
	for i in 4:
		k.push_at(Vector3.ZERO, i * 90.0 + 20.0)
		k.decor("slit", Vector3(0, h * (0.36 if i % 2 == 0 else 0.72), r * 1.0), Vector3.RIGHT, 1.1, Color(1.0, 0.86, 0.66))
		k.pop()
	for i in 9:
		k.push_at(Vector3.ZERO, i * 40.0)
		k.box(L.SANDSTONE, Vector3(-r * 0.24, h + 0.5, r * 0.84), Vector3(r * 0.24, h + 1.35, r * 1.13), SAND, -1, "-y")
		k.pop()
	var top := h + 0.5
	if o.get("top", "crenel") == "dome":
		k.cyl(L.SANDSTONE, Vector3(0, h + 0.5, 0), r * 0.74, r * 0.72, 2.3, 12, SAND)
		for i in 6:
			k.push_at(Vector3(0, h + 0.5, 0), i * 60.0)
			_arch(k, 0.0, 0.25, r * 0.36, 1.7, r * 0.73, DARK, 0.10)
			k.pop()
		_dome(k, Vector3(0, h + 2.9, 0), r * 0.80, L.GOLD, Color.WHITE, 14)
		top = h + 2.9 + r * 1.2
	if o.get("flag", false):
		k.push_at(Vector3(0, top, 0))
		TownPartsT.flag(k, {"h": 4.2, "s": 1.0, "bare": true})
		k.pop()


## 城門：兩座方墩夾尖拱門洞。城內 +Z、城外 −Z；兩面都垂部落長旗
static func gate(k: TownKit, o: Dictionary) -> void:
	var gap: float = o.get("gap", 7.0)
	var r: float = o.get("r", 2.5)
	var h: float = o.get("h", 10.0)
	var wh: float = o.get("wall_h", 6.0) + 2.2
	const OW := 4.8
	for s: float in [-1.0, 1.0]:
		var x := s * (gap * 0.5 + r)
		k.frustum(L.SANDSTONE, Vector2(x - r - 0.25, -r - 0.35), Vector2(x + r + 0.25, r + 0.35), -2.0, Vector2(x - r + 0.1, -r + 0.1), Vector2(x + r - 0.1, r - 0.1), h, SAND)
		k.box(L.SANDSTONE, Vector3(x - r - 0.18, h - 0.35, -r - 0.18), Vector3(x + r + 0.18, h + 0.1, r + 0.18), TRIM)
		k.box(L.SANDSTONE, Vector3(x - r - 0.05, h * 0.56, -r - 0.05), Vector3(x + r + 0.05, h * 0.56 + 0.22, r + 0.05), TRIM)
		for side in 4:
			k.push_at(Vector3(x, 0, 0), side * 90.0)
			k.crenels(L.SANDSTONE, -r - 0.1, r + 0.1, h + 0.1, r - 0.1, 0.4, SAND)
			k.pop()
		for d: float in [-1.0, 1.0]:
			k.push_at(Vector3(x, 0, 0), 0.0 if d > 0.0 else 180.0)
			k.beam(Vector3(-0.8, h * 0.90, r + 0.34), Vector3(0.8, h * 0.90, r + 0.34), 0.09, 0.09, LOG)
			TownPartsT.cloth(k, Vector3(-0.68, h * 0.90, r + 0.36), 1.36, 3.9, Vector3.RIGHT, 2)
			k.pop()
	k.arch_wall(L.SANDSTONE, gap + 0.4, wh, 3.8, OW, 3.2, 5.5, SAND)
	for d: float in [-1.0, 1.0]:
		k.push_at(Vector3.ZERO, 0.0 if d > 0.0 else 180.0)
		k.box(L.SANDSTONE, Vector3(-gap * 0.5, wh - 0.3, 1.85), Vector3(gap * 0.5, wh, 2.1), TRIM)
		k.crenels(L.SANDSTONE, -gap * 0.5, gap * 0.5, wh, 1.75, 0.4, SAND)
		for i in 3:
			k.decor("frieze", Vector3((i - 1) * 2.0, wh - 0.75, 1.92), Vector3.RIGHT, 1.0)
		k.pop()
	for s: float in [-1.0, 1.0]:           # 門扇靠在門洞兩側
		k.box(L.PLANK, Vector3(minf(s * 2.4, s * 2.24), 0, 0.2), Vector3(maxf(s * 2.4, s * 2.24), 3.3, 2.9), Color(0.72, 0.56, 0.42))
		for y: float in [0.6, 1.7, 2.8]:
			k.box(L.GOLD, Vector3(minf(s * 2.24, s * 2.20), y, 0.2), Vector3(maxf(s * 2.24, s * 2.20), y + 0.12, 2.9), Color(0.8, 0.7, 0.6))


# ---------------------------------------------------------------------------
# 房屋
# ---------------------------------------------------------------------------
## 平頂土坯屋。w、d；floors 1 或 2（二樓退縮，前面留露台）；dome 圓頂；awning = 門口遮陽布的顏色編號（−1 沒有）；stair 左側外樓梯；shop 門旁開攤台
static func house(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 7.0)
	var d: float = o.get("d", 6.0)
	var floors: int = o.get("floors", 1)
	var c: Color = MUD * k.rng.randf_range(0.90, 1.03)
	var h: float = o.get("h", 3.3)
	_block(k, Vector3.ZERO, w, d, h, c, true)
	var hd := d * 0.5
	var dx: float = o.get("door", k.rng.randf_range(-0.22, 0.22)) * w
	k.decor("sand_door", Vector3(dx, 1.09, hd + 0.02))
	k.box(L.SANDSTONE, Vector3(dx - 1.0, -0.3, hd), Vector3(dx + 1.0, 0.12, hd + 0.75), TRIM, -1, "-y-z")
	for s: float in [-1.0, 1.0]:
		var x: float = s * w * 0.34
		if absf(x - dx) > 1.3:
			k.decor("screen" if k.rng.randf() < 0.5 else "sand_window", Vector3(x, 1.85, hd + 0.02))
	if o.get("shop", false):
		var sx := -signf(dx + 0.01) * w * 0.27
		k.box(L.ADOBE, Vector3(sx - 1.1, 0, hd), Vector3(sx + 1.1, 0.95, hd + 0.7), c * 0.95, -1, "-y-z")
		k.box(L.PLANK, Vector3(sx - 1.2, 0.95, hd), Vector3(sx + 1.2, 1.03, hd + 0.8), LOG)
		k.box(L.ADOBE, Vector3(sx - 1.0, 1.1, hd - 0.05), Vector3(sx + 1.0, 2.3, hd + 0.03), DARK)
		k.col_box(Vector3(sx - 1.2, 0, hd), Vector3(sx + 1.2, 1.1, hd + 0.8))
		for i in 4:
			k.cyl(L.CLOTH, Vector3(sx - 0.8 + i * 0.53, 1.03, hd + 0.4), 0.16, 0.20, 0.16, 7, [Color(0.60, 0.30, 0.12), Color(0.66, 0.50, 0.14), Color(0.30, 0.34, 0.14), Color(0.50, 0.14, 0.08)][i])
	var y := h
	if floors > 1:
		var w2: float = w * o.get("up", 0.62)
		var ux: float = (w - w2) * 0.5 * (1.0 if k.rng.randf() < 0.5 else -1.0)
		var d2 := d * 0.72
		_block(k, Vector3(ux, h, -(d - d2) * 0.5), w2, d2, 2.9, c * 1.03, false)
		k.push_at(Vector3(ux, h, -(d - d2) * 0.5))
		k.decor("sand_door", Vector3(0, 0.92, d2 * 0.5 + 0.02), Vector3.RIGHT, 0.84)
		if w2 > 4.0:
			k.decor("screen", Vector3(w2 * 0.32, 1.45, d2 * 0.5 + 0.02), Vector3.RIGHT, 0.8)
		k.pop()
		y = h + 2.9
		if o.get("dome", false):
			_dome(k, Vector3(ux, y + 0.25, -(d - d2) * 0.5), minf(w2, d2) * 0.40, o.get("cap", L.ADOBE), c * 1.02 if not o.has("cap") else Color.WHITE)
		# 露台上的遮陽布與陶甕
		k.push_at(Vector3(-signf(ux) * (w * 0.5 - (w - w2) * 0.5 - 0.1), h, 0.3))
		if w - w2 > 2.0:
			TownPartsT.awning(k, {"w": w - w2 - 0.7, "d": d * 0.62, "h": 2.2, "c": CLOTHS[k.rng.randi() % 4]})
		k.pop()
	elif o.get("dome", false):
		_dome(k, Vector3(0, y + 0.25, 0), minf(w, d) * 0.38, o.get("cap", L.ADOBE), c * 1.02 if not o.has("cap") else Color.WHITE)
	else:
		for i in 3:
			if k.rng.randf() < 0.6:
				k.push_at(Vector3(k.rng.randf_range(-w * 0.3, w * 0.3), h, k.rng.randf_range(-d * 0.25, d * 0.25)))
				if i == 0:
					TownPartsT.jars(k, {"n": 3})
				elif i == 1:
					TownPartsT.sacks(k, {"n": 2})
				else:
					k.cyl(L.HAY, Vector3.ZERO, 0.5, 0.42, 0.4, 9, Color(0.8, 0.7, 0.5))
				k.pop()
	var aw: int = o.get("awning", k.rng.randi() % 4)
	if aw >= 0:
		_shade(k, dx * 0.4, hd, minf(w * 0.72, 5.2), CLOTHS[aw])
	if o.get("stair", false):
		k.push_at(Vector3(-w * 0.5 - 0.62, 0, 0.2), -90.0)
		for i in 11:
			k.box(L.ADOBE, Vector3(lerpf(-d * 0.45, d * 0.45, i / 11.0), -0.2, -0.6), Vector3(lerpf(-d * 0.45, d * 0.45, (i + 1) / 11.0), h * (i + 1) / 11.0, 0.6), c * (0.95 if i % 2 == 0 else 0.88), -1, "-y")
		k.col_box(Vector3(-d * 0.45, 0, -0.6), Vector3(d * 0.45, h, 0.6))
		k.pop()


## 一塊土坯方盒：略微上收、女兒牆、伸出來的椽頭、側窗
static func _block(k: TownKit, p: Vector3, w: float, d: float, h: float, c: Color, ground: bool) -> void:
	k.push_at(p)
	var hw := w * 0.5
	var hd := d * 0.5
	var b := 0.14 if ground else 0.0
	k.frustum(L.ADOBE, Vector2(-hw - b, -hd - b), Vector2(hw + b, hd + b), -0.6 if ground else 0.0, Vector2(-hw, -hd), Vector2(hw, hd), h, c)
	for side in 4:
		k.push_at(Vector3.ZERO, side * 90.0)
		var fw := hw if side % 2 == 0 else hd
		var fd := hd if side % 2 == 0 else hw
		k.box(L.ADOBE, Vector3(-fw, h, fd - 0.28), Vector3(fw, h + 0.55, fd), c, -1, "-y")
		for s: float in [-1.0, 1.0]:
			k.box(L.ADOBE, Vector3(s * fw - 0.24 - s * 0.2, h + 0.5, fd - 0.45), Vector3(s * fw + 0.24 - s * 0.2, h + 0.85, fd + 0.02), c * 1.05, -1, "-y")
		var n := maxi(int(fw * 2.0 / 1.1), 2)
		for i in n:
			var x := (i + 0.5 - n * 0.5) * fw * 1.8 / n
			k.box(L.WOOD, Vector3(x - 0.08, h - 0.42, fd - 0.1), Vector3(x + 0.08, h - 0.26, fd + 0.32), LOG * 0.8, 2, "-z")
		if side != 0 and fw > 1.8:
			for s: float in [-0.5, 0.5]:
				if k.rng.randf() < 0.7:
					k.decor("sand_window", Vector3(s * fw, h * 0.58, fd + b * 0.4 + 0.02))
		k.pop()
	k.pop()


## 牆上斜拉出去的遮陽布，兩根細柱
static func _shade(k: TownKit, x: float, z: float, w: float, c: Color) -> void:
	k.slab(L.CLOTH, Vector3(x - w * 0.5, 2.35, z + 2.1), Vector3(x + w * 0.5, 2.35, z + 2.1), Vector3(x + w * 0.5, 2.95, z), Vector3(x - w * 0.5, 2.95, z), 0.04, c, L.CLOTH)
	var n := roundi(w / 0.6)
	for i in n:
		for q: float in [-1.0, 1.0]:
			var a := x - w * 0.5 + i * w / n
			k.tri(L.CLOTH, Vector3(a, 2.35, z + 2.1), Vector3(a + w / n, 2.35, z + 2.1), Vector3(a + w * 0.5 / n, 1.98, z + 2.13), Vector3(0, 0, q), Vector2(0, 0), Vector2(0.6, 0), Vector2(0.3, 0.35), c * 0.85)
	for s: float in [-1.0, 1.0]:
		var px := x + s * (w * 0.5 - 0.1)
		k.box(L.WOOD, Vector3(px - 0.05, -0.2, z + 2.0), Vector3(px + 0.05, 2.36, z + 2.1), LOG, 1)
		k.col_cyl(Vector3(px, 0, z + 2.05), 0.1, 2.3)


## 圓頂大廳（城鎮）：兩層、中間凸出的尖拱門廊、左右各一翼、圓頂。cap 圓頂材質（不寫 = 土坯白）
static func hall(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 17.0)
	var d: float = o.get("d", 11.0)
	var h: float = o.get("h", 5.0)
	var cap: int = o.get("cap", L.ADOBE)
	var hw := w * 0.5
	var hd := d * 0.5
	_block(k, Vector3.ZERO, w, d, h, MUD, true)
	for i in 4:
		var x: float = [-0.40, -0.27, 0.27, 0.40][i] * w
		_arch(k, x, 0.15, 1.5, 3.2, hd + 0.07, Color(0.30, 0.22, 0.16), 0.14)
	for i in 5:
		k.decor("frieze", Vector3((i - 2) * 2.0 * 1.6, h - 0.75, hd + 0.05), Vector3.RIGHT, 1.0)
	# 門廊
	k.box(L.SANDSTONE, Vector3(-2.5, -0.3, hd), Vector3(2.5, h + 1.1, hd + 1.3), TRIM, -1, "-y-z")
	k.box(L.SANDSTONE, Vector3(-2.7, h + 1.1, hd - 0.4), Vector3(2.7, h + 1.4, hd + 1.5), TRIM * 1.02)
	_arch(k, 0.0, 0.3, 2.9, 4.7, hd + 1.32, DARK, 0.26)
	k.decor("sand_door", Vector3(0, 1.7, hd + 1.34), Vector3.RIGHT, 1.3)
	k.col_box(Vector3(-2.5, 0, hd), Vector3(2.5, h, hd + 1.3))
	k.push_at(Vector3(0, 0, hd + 1.3))
	TownPartsA.steps(k, 4.4, 0.45, 1.3, false)
	k.pop()
	# 二層與圓頂
	_block(k, Vector3(0, h, -d * 0.08), w * 0.5, d * 0.72, 2.7, MUD * 1.03, false)
	var r := minf(w * 0.25, d * 0.36) * 0.92
	k.cyl(L.SANDSTONE, Vector3(0, h + 2.7, -d * 0.08), r * 1.04, r, 0.9, 12, TRIM, false)
	_dome(k, Vector3(0, h + 3.6, -d * 0.08), r, cap, MUD if cap == L.ADOBE else Color.WHITE)
	for s: float in [-1.0, 1.0]:
		k.decor("screen", Vector3(s * w * 0.15, h + 1.45, -d * 0.08 + d * 0.36 + 0.03))
		TownPartsT.cloth(k, Vector3(s * 3.35 - 0.5, h - 0.2, hd + 0.18), 1.0, 2.6, Vector3.RIGHT, 2)


## 宮殿（部族寨）：方座、四角小金頂塔、中間高門面、八角鼓座與大金頂
static func palace(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 20.0)
	var d: float = o.get("d", 14.0)
	const H := 6.4
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.SANDSTONE, Vector3(-hw - 0.4, -1.0, -hd - 0.4), Vector3(hw + 0.4, 0.8, hd + 0.4), SAND * 0.95, -1, "-y")
	k.box(L.SANDSTONE, Vector3(-hw, 0.8, -hd), Vector3(hw, H, hd), SAND, -1, "-y")
	k.col_box(Vector3(-hw - 0.4, -1.0, -hd - 0.4), Vector3(hw + 0.4, H, hd + 0.4))
	for side in 4:
		k.push_at(Vector3.ZERO, side * 90.0)
		var fw := hw if side % 2 == 0 else hd
		var fd := hd if side % 2 == 0 else hw
		k.box(L.SANDSTONE, Vector3(-fw - 0.15, H - 0.5, fd - 0.2), Vector3(fw + 0.15, H - 0.2, fd + 0.2), TRIM)
		k.crenels(L.SANDSTONE, -fw, fw, H, fd - 0.2, 0.35, SAND)
		var n := maxi(roundi(fw * 2.0 / 2.7), 2)
		for i in n:
			var x := (i + 0.5 - n * 0.5) * fw * 1.72 / n
			if side == 0 and absf(x) < 3.4:
				continue
			_arch(k, x, 1.0, 1.55, 3.7, fd + 0.03, Color(0.34, 0.24, 0.17), 0.16)
			k.decor("screen", Vector3(x, 2.15, fd + 0.06), Vector3.RIGHT, 1.0)
		k.pop()
	# 四角
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.push_at(Vector3(x * hw, 0, z * hd))
			k.cyl(L.SANDSTONE, Vector3(0, -1.0, 0), 1.55, 1.35, 3.0, 10, SAND * 0.95, false)
			k.cyl(L.SANDSTONE, Vector3(0, 2.0, 0), 1.35, 1.25, H, 10, SAND, false)
			k.cyl(L.SANDSTONE, Vector3(0, H + 2.0, 0), 1.45, 1.45, 0.3, 10, TRIM)
			for i in 5:
				k.push_at(Vector3(0, H + 0.2, 0), i * 72.0)
				_arch(k, 0.0, 0.0, 0.7, 1.5, 1.27, DARK, 0.08)
				k.pop()
			_dome(k, Vector3(0, H + 2.4, 0), 1.35, L.GOLD, Color.WHITE, 12)
			k.col_cyl(Vector3.ZERO, 1.5, H)
			k.pop()
	# 高門面
	k.box(L.SANDSTONE, Vector3(-3.6, -1.0, hd), Vector3(3.6, 9.4, hd + 1.8), SAND * 1.02, -1, "-y")
	k.box(L.SANDSTONE, Vector3(-3.6, H, 0), Vector3(3.6, 9.4, hd), SAND, -1, "-y+z")
	k.box(L.SANDSTONE, Vector3(-3.85, 9.1, hd - 0.4), Vector3(3.85, 9.5, hd + 2.05), TRIM)
	k.crenels(L.SANDSTONE, -3.7, 3.7, 9.5, hd + 1.7, 0.35, SAND)
	_arch(k, 0.0, 0.8, 4.2, 7.0, hd + 1.82, Color(0.62, 0.50, 0.38), 0.34)
	_arch(k, 0.0, 0.8, 2.3, 3.9, hd + 1.88, DARK, 0.18)
	k.decor("screen", Vector3(0, 5.9, hd + 1.90), Vector3.RIGHT, 1.1)
	for s: float in [-1.0, 1.0]:
		k.decor("frieze", Vector3(s * 1.7, 8.55, hd + 1.84), Vector3.RIGHT, 1.35)
		TownPartsT.cloth(k, Vector3(s * 3.0 - 0.42, 7.6, hd + 1.98), 0.84, 4.6, Vector3.RIGHT, 1)
	k.col_box(Vector3(-3.6, 0, hd), Vector3(3.6, 9.0, hd + 1.8))
	k.push_at(Vector3(0, 0, hd + 1.8))
	TownPartsA.steps(k, 5.6, 0.8, 2.0, false)
	k.pop()
	# 鼓座與大金頂
	var r := minf(d * 0.40, 5.4)
	k.box(L.SANDSTONE, Vector3(-r * 1.12, H, -r * 1.12), Vector3(r * 1.12, H + 2.2, r * 1.12), SAND, -1, "-y")
	k.box(L.SANDSTONE, Vector3(-r * 1.17, H + 2.0, -r * 1.17), Vector3(r * 1.17, H + 2.3, r * 1.17), TRIM)
	k.cyl(L.SANDSTONE, Vector3(0, H + 2.3, 0), r * 1.03, r * 1.0, 2.6, 8, SAND, false)
	for i in 8:
		k.push_at(Vector3(0, H + 2.3, 0), i * 45.0 + 22.5)
		_arch(k, 0.0, 0.3, r * 0.30, 2.0, r * 0.95, DARK, 0.12)
		k.pop()
	_dome(k, Vector3(0, H + 5.1, 0), r * 1.02, L.GOLD, Color.WHITE, 24)
	k.push_at(Vector3(0, H + 5.1 + r * 1.5, 0))
	TownPartsT.flag(k, {"h": 3.6, "s": 0.9, "bare": true})
	k.pop()


# ---------------------------------------------------------------------------
# 綠洲
# ---------------------------------------------------------------------------
## 八角水池：矮石沿、水面、中央小石柱
static func pool(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 3.4)
	k.cyl(L.SANDSTONE, Vector3(0, -0.4, 0), r + 1.1, r + 1.0, 0.5, 8, SAND * 0.95)
	k.cyl(L.SANDSTONE, Vector3(0, 0.0, 0), r + 0.35, r + 0.3, 0.6, 8, SAND, false)
	for i in 8:
		k.push_at(Vector3.ZERO, i * 45.0 + 22.5)
		var a := (r + 0.32) * cos(PI / 8)
		var l := (r + 0.4) * sin(PI / 8)
		k.box(L.SANDSTONE, Vector3(-l, 0.55, a - 0.55), Vector3(l, 0.70, a + 0.08), TRIM)
		k.decor("frieze", Vector3(0, 0.36, a + 0.03), Vector3.RIGHT, minf(l, 1.0))
		k.pop()
	k.cyl(L.WATER, Vector3(0, 0.36, 0), r, r, 0.06, 8, Color(0.62, 0.86, 0.86))
	k.cyl(L.SANDSTONE, Vector3(0, 0, 0), 0.45, 0.35, 1.3, 8, SAND)
	k.cyl(L.SANDSTONE, Vector3(0, 1.3, 0), 0.35, 1.0, 0.25, 8, TRIM)
	k.cyl(L.WATER, Vector3(0, 1.5, 0), 0.85, 0.85, 0.08, 8, Color(0.62, 0.86, 0.86))
	k.col_cyl(Vector3.ZERO, r + 0.35, 1.0)


## 棕櫚：微彎的樹幹、十來片下垂的葉、一串椰棗。s 大小
static func palm(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0) * k.rng.randf_range(0.9, 1.12)
	var h := 6.2 * s
	k.push_at(Vector3.ZERO, k.rng.randf_range(0, 360))
	var bend := k.rng.randf_range(0.4, 1.3) * s
	const N := 9
	var top := Vector3.ZERO
	for i in N:
		var t := float(i) / N
		var p := Vector3(bend * t * t, h * t - (0.3 if i == 0 else 0.0), 0)
		k.cyl(L.WOOD, p, (0.25 - t * 0.08) * s, (0.20 - t * 0.07) * s, h / N + 0.05, 7, Color(0.70, 0.56, 0.40) * (0.86 if i % 2 == 0 else 1.0))
		top = Vector3(bend, h, 0)
	var u := 112.0 / 32.0
	var n := 13
	for i in n:
		var a := TAU * i / n + k.rng.randf_range(-0.15, 0.15)
		var lift: float = [0.85, 0.35, 0.05][i % 3]
		var ln := k.rng.randf_range(2.7, 3.4) * s
		var dir := Vector3(sin(a), 0, cos(a))
		var side := Vector3(cos(a), 0, -sin(a)) * 0.52 * s
		var pts := [top, top + dir * ln * 0.38 + Vector3(0, ln * 0.26 * lift + 0.15, 0), top + dir * ln * 0.75 + Vector3(0, ln * (0.24 * lift - 0.12), 0), top + dir * ln + Vector3(0, ln * (0.10 * lift - 0.48), 0)]
		var c := Color.WHITE * k.rng.randf_range(0.78, 1.05)
		for j in 3:
			var p: Vector3 = pts[j]
			var q: Vector3 = pts[j + 1]
			var nn := (q - p).cross(side).normalized()
			for d: float in [-1.0, 1.0]:
				k.quad(L.OASIS, [p - side, q - side, q + side, p + side], nn * d, [Vector2(u * j / 3.0, 3.0), Vector2(u * (j + 1) / 3.0, 3.0), Vector2(u * (j + 1) / 3.0, 3.99), Vector2(u * j / 3.0, 3.99)], c)
	for i in 4:
		var a := TAU * i / 4.0
		k.blob(L.CLOTH, top + Vector3(sin(a) * 0.28, -0.28, cos(a) * 0.28) * s, Vector3(0.13, 0.24, 0.13) * s, Color(0.52, 0.24, 0.07), 6, 4)
	k.pop()
	k.col_cyl(Vector3.ZERO, 0.28 * s, 3.0)


## 矮棕叢與乾草
static func bush(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	for i in 9:
		var a := TAU * i / 9.0 + k.rng.randf_range(-0.2, 0.2)
		var dir := Vector3(sin(a), 0, cos(a))
		var side := Vector3(cos(a), 0, -sin(a)) * 0.30 * s
		var ln := k.rng.randf_range(1.0, 1.6) * s
		var p := dir * 0.1
		var q := dir * ln * 0.6 + Vector3(0, ln * 0.72, 0)
		var e := dir * ln + Vector3(0, ln * 0.45, 0)
		for d: float in [-1.0, 1.0]:
			k.quad(L.OASIS, [p - side, q - side, q + side, p + side], dir.cross(side).normalized() * d, [Vector2(0, 3.0), Vector2(1.75, 3.0), Vector2(1.75, 3.99), Vector2(0, 3.99)], Color(0.86, 0.90, 0.80))
			k.quad(L.OASIS, [q - side, e - side, e + side, q + side], dir.cross(side).normalized() * d, [Vector2(1.75, 3.0), Vector2(3.5, 3.0), Vector2(3.5, 3.99), Vector2(1.75, 3.99)], Color(0.86, 0.90, 0.80))


## 騎廊：一排尖拱柱廊撐著平頂，靠牆那邊是 −Z。ln 長、d 深
static func arcade(k: TownKit, o: Dictionary) -> void:
	var ln: float = o.get("ln", 14.0)
	var d: float = o.get("d", 3.4)
	const H := 4.0
	var n := maxi(roundi(ln / 3.2), 2)
	var bw := ln / n
	for i in n:
		k.push_at(Vector3((i + 0.5 - n * 0.5) * bw, 0, d * 0.5))
		k.arch_wall(L.SANDSTONE, bw, H, 0.55, bw - 0.7, 2.0, 3.3, SAND)
		k.pop()
	for i in n + 1:
		k.box(L.SANDSTONE, Vector3((i - n * 0.5) * bw - 0.42, -0.3, d * 0.5 - 0.36), Vector3((i - n * 0.5) * bw + 0.42, 0.35, d * 0.5 + 0.36), TRIM, -1, "-y")
	k.box(L.SANDSTONE, Vector3(-ln * 0.5, H, -d * 0.5), Vector3(ln * 0.5, H + 0.25, d * 0.5 + 0.40), TRIM)
	k.box(L.ADOBE, Vector3(-ln * 0.5, H + 0.25, d * 0.5), Vector3(ln * 0.5, H + 0.7, d * 0.5 + 0.28), MUD, -1, "-y")
	k.col_box(Vector3(-ln * 0.5, H, -d * 0.5), Vector3(ln * 0.5, H + 0.25, d * 0.5))
	for s: float in [-1.0, 1.0]:
		k.box(L.SANDSTONE, Vector3(minf(s * ln * 0.5, s * (ln * 0.5 - 0.4)), -0.3, -d * 0.5), Vector3(maxf(s * ln * 0.5, s * (ln * 0.5 - 0.4)), H, d * 0.5), SAND, -1, "-y")
		k.col_box(Vector3(minf(s * ln * 0.5, s * (ln * 0.5 - 0.4)), 0, -d * 0.5), Vector3(maxf(s * ln * 0.5, s * (ln * 0.5 - 0.4)), H, d * 0.5))


## 木架棚：粗木柱、鋪棕櫚葉的平頂。底下可以放馬、駱駝或貨
static func pergola(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 7.0)
	var d: float = o.get("d", 3.8)
	var h: float = o.get("h", 2.9)
	var nx := maxi(roundi(w / 3.2), 1)
	for i in nx + 1:
		var x := (float(i) / nx - 0.5) * w
		for z: float in [-d * 0.5, d * 0.5]:
			k.box(L.WOOD, Vector3(x - 0.10, -0.3, z - 0.10), Vector3(x + 0.10, h, z + 0.10), LOG, 1)
			k.col_cyl(Vector3(x, 0, z), 0.16, h)
	for z: float in [-d * 0.5, d * 0.5]:
		k.beam(Vector3(-w * 0.5 - 0.4, h, z), Vector3(w * 0.5 + 0.4, h, z), 0.18, 0.18, LOG)
	var m := roundi(w / 0.55)
	for i in m + 1:
		var x := (float(i) / m - 0.5) * (w + 0.5)
		k.beam(Vector3(x, h + 0.14, -d * 0.5 - 0.5), Vector3(x, h + 0.14, d * 0.5 + 0.5), 0.09, 0.09, LOG * 0.95)
	k.box(L.HAY, Vector3(-w * 0.5 - 0.25, h + 0.18, -d * 0.5 - 0.35), Vector3(w * 0.5 + 0.25, h + 0.30, d * 0.5 + 0.2), Color(0.62, 0.52, 0.34), 0)
	if o.get("trough", false):
		k.push_at(Vector3(0, 0, -d * 0.5 + 0.7))
		TownPartsA.trough(k, {})
		k.pop()


## 上象台：讓人爬上象背的石台階，旁邊放象轎
static func howdah_dock(k: TownKit, _o: Dictionary) -> void:
	for i in 5:
		k.box(L.SANDSTONE, Vector3(-1.1, -0.3, 1.0 + i * 0.42 - 0.42), Vector3(1.1, 2.0 - i * 0.4, 1.0 + i * 0.42), SAND * (1.0 if i % 2 == 0 else 0.9), -1, "-y-z")
	k.box(L.SANDSTONE, Vector3(-1.2, -0.3, -1.2), Vector3(1.2, 2.0, 0.6), SAND, -1, "-y")
	k.box(L.SANDSTONE, Vector3(-1.3, 1.9, -1.3), Vector3(1.3, 2.1, 0.7), TRIM)
	k.col_box(Vector3(-1.2, 0, -1.2), Vector3(1.2, 2.1, 0.6))
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.0), Vector3(2.7, 0, 0)))
	k.box(L.WOOD, Vector3(-0.9, 0.25, -0.9), Vector3(0.9, 0.4, 0.9), LOG * 0.9, 0)
	for x: float in [-0.85, 0.85]:
		for z: float in [-0.85, 0.85]:
			k.box(L.GOLD, Vector3(x - 0.05, 0, z - 0.05), Vector3(x + 0.05, 1.9, z + 0.05))
	for i in 4:
		k.push_at(Vector3.ZERO, i * 90.0)
		k.box(L.CLOTH, Vector3(-0.85, 0.4, 0.80), Vector3(0.85, 0.95, 0.86), TownPartsT._t(k, "base"))
		k.pop()
	k.hip(L.CLOTH, 2.1, 2.1, 1.9, 0.6, 0.0, TownPartsT._t(k, "base"))
	k.col_box(Vector3(-0.9, 0, -0.9), Vector3(0.9, 1.9, 0.9))
	k.pop()


## 矮土牆（圍欄欄裡的 "stone" 另外；這個是院牆）
static func low_wall(k: TownKit, o: Dictionary) -> void:
	var hl: float = o.get("ln", 6.0) * 0.5
	k.frustum(L.ADOBE, Vector2(-hl, -0.28), Vector2(hl, 0.28), -0.6, Vector2(-hl, -0.2), Vector2(hl, 0.2), o.get("h", 1.2), MUD * 0.96)


## 水井：圓石欄、兩根木柱與轆轤，roof = 蓋棕櫚葉小頂
static func well(k: TownKit, o: Dictionary) -> void:
	k.cyl(L.SANDSTONE, Vector3(0, -0.3, 0), 2.2, 2.1, 0.36, 10, SAND)
	k.cyl(L.SANDSTONE, Vector3.ZERO, 1.12, 1.0, 0.85, 10, SAND, false)
	k.cyl(L.SANDSTONE, Vector3(0, 0.8, 0), 1.18, 1.18, 0.16, 10, TRIM)
	k.cyl(L.WATER, Vector3(0, 0.93, 0), 0.78, 0.78, 0.05, 10, Color(0.6, 0.8, 0.82))
	k.col_cyl(Vector3.ZERO, 1.2, 1.2)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 1.2 - 0.09, 0, -0.09), Vector3(s * 1.2 + 0.09, 2.5, 0.09), LOG, 1, "-y")
	k.cyl(L.WOOD, Vector3(0.4, 1.35, 0), 0.15, 0.18, 0.3, 8, LOG)
	k.beam(Vector3(-1.4, 2.0, 0), Vector3(1.4, 2.0, 0), 0.17, 0.17, LOG)
	k.beam(Vector3(0.4, 2.0, 0), Vector3(0.4, 1.65, 0), 0.03, 0.03, Color(0.8, 0.74, 0.6))
	if o.get("roof", false):
		k.hip(L.HAY, 3.4, 2.6, 2.45, 0.9, 1.0)
