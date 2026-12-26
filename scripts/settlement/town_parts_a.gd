class_name TownPartsA
extends RefCounted
## A 國（瓦爾德馬克王國）的建築零件：灰白石牆、藍灰石板尖頂、木骨架民房；村莊用茅草。照 Leo 2026-12-24 的實景概念圖。
## 每個零件是一個函式 (k: TownKit, o: Dictionary)，用自己的座標蓋：地面 y = 0、正面朝 +Z、中心在原點。
## 格局檔（layouts/*.gd）用零件名稱叫它們，參數寫在同一筆。新國家 = 另寫一份 TownParts 檔，沒寫的零件沿用這一份。

const L := TownKit.L
const STONE := Color(0.96, 0.94, 0.90)
const TRIM := Color(1.0, 1.0, 0.98)
const PLASTERS := [Color(1.0, 0.98, 0.94), Color(0.94, 0.90, 0.82), Color(0.90, 0.88, 0.86), Color(0.98, 0.92, 0.80)]
const CLOTHS := [Color(0.80, 0.70, 0.54), Color(0.62, 0.28, 0.19), Color(0.36, 0.44, 0.58), Color(0.74, 0.54, 0.27)]
const ROOFS := {"slate": L.SLATE, "shake": L.SHAKE, "thatch": L.THATCH}


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	# 碼頭、木船、曬魚架、蘆葦各國共用 D 國的木造版；風車、大船、墓園…在 TownPartsX；營火用 C 國的、礦坑用 E 國的
	if id in TownPartsX.OWN:
		TownPartsX.build(id, k, o)
	elif id == "mill":
		house(k, {"w": 4.6, "d": 5.0, "floors": 1, "ridge": "z", "wall": "stone", "roof": "shake", "door": 0.0})
		TownPartsB.mill_wheel(k)
	elif id in ["crag", "mine", "track", "minecart", "coal", "hoist", "furnace"]:
		Callable(TownPartsE, id).call(k, o)
	elif id in ["brazier", "bonfire", "woodshed", "logs", "bench"]:
		Callable(TownPartsC, id).call(k, o)
	else:
		Callable(TownPartsD if id in ["dock", "boat", "fishrack", "reeds"] else TownPartsA, id).call(k, o)


# ---------------------------------------------------------------------------
# 民房與店鋪
# ---------------------------------------------------------------------------
## w 正面寬、d 深、floors 樓數、ridge（"x" 屋簷朝街、"z" 山牆朝街）
## wall："timber" 二樓以上木骨架＋灰泥、"stone" 全石造、"wood" 木板；ground：一樓的牆
## roof："slate"／"shake"／"thatch"；jetty 二樓往外挑出；dormer 老虎窗數；chimney 煙囪位置（−1～1，沿屋脊）
## door：門的 x（null = 正面沒有門）；shop：招牌圖（sword／shield／mug／horseshoe／wheat）；awning：[x, 寬, 材質] 門口棚子
static func house(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 9.0)
	var d: float = o.get("d", 8.0)
	var floors: int = o.get("floors", 2)
	var wall: String = o.get("wall", "timber")
	var ground: int = {"stone": L.RUBBLE, "plaster": L.PLASTER, "wood": L.PLANK}[o.get("ground", "stone")]
	var tone: Color = PLASTERS[k.rng.randi() % PLASTERS.size()]
	var roof: int = ROOFS[o.get("roof", "slate")]
	var thatch := roof == L.THATCH
	var h0: float = o.get("h0", 2.5 if thatch else 3.1)
	var fh := 2.65
	var jet: float = o.get("jetty", 0.35 if wall == "timber" and floors > 1 else 0.0)
	var hw := w * 0.5
	var hd := d * 0.5
	# 地基與一樓
	k.box(L.RUBBLE, Vector3(-hw - 0.12, -1.2, -hd - 0.12), Vector3(hw + 0.12, 0.35, hd + 0.12), STONE * 0.86, -1, "-y")
	var gt := tone if ground == L.PLASTER else (STONE if ground == L.RUBBLE else Color(0.9, 0.86, 0.82))
	k.box(ground, Vector3(-hw, 0.0, -hd), Vector3(hw, h0, hd), gt, -1, "-y+y")
	k.col_box(Vector3(-hw, -0.5, -hd), Vector3(hw, h0 + fh * (floors - 1), hd))
	var door = o.get("door", 0.0)
	var shop: String = o.get("shop", "")
	var ground_timber := ground == L.PLASTER
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3(0, 0, 0), side * 90.0)
		k.push_at(Vector3(0, 0, hd if side % 2 == 0 else hw))
		if ground_timber:
			_timber(k, fw, 0.35, h0, side == 0 and door != null, false)
		elif ground == L.RUBBLE:
			_quoins(k, fw, h0)
		if side == 0:
			if door != null:
				k.decor("door", Vector3(door, 1.08, 0.02))
				k.box(L.PAVE, Vector3(float(door) - 0.9, -0.2, 0.0), Vector3(float(door) + 0.9, 0.12, 0.8), Color.WHITE, -1, "-y")
				if not ground_timber:
					_door_frame(k, float(door))
			_ground_windows(k, fw, h0, door, shop)
		else:
			var n := maxi(int(fw / 3.4), 1)
			for i in n:
				if k.rng.randf() < 0.75:
					k.decor("small" if thatch else "stone_window", Vector3((i + 0.5 - n * 0.5) * fw / n, h0 * 0.58, 0.06 if ground_timber else 0.0))
			if k.rng.randf() < 0.16 and not thatch:
				k.decor("ivy", Vector3(fw * 0.32, 1.7, 0.08), Vector3.RIGHT, 1.7)
		k.pop()
		k.pop()
	# 二樓以上
	var y := h0
	for f in range(1, floors):
		if wall == "timber":
			hd += jet
			if o.get("ridge", "x") == "z" or f > 1:
				hw += jet * 0.5
		var layer: int = L.PLASTER if wall != "stone" else L.RUBBLE
		k.box(L.WOOD, Vector3(-hw, y - 0.16, -hd), Vector3(hw, y + 0.10, hd), TownKit.DARK, 0)
		if wall == "timber" and jet > 0.0:
			# 挑樑頭
			var m := int(hw * 2.0 / 0.9)
			for i in m:
				var bx := (i + 0.5 - m * 0.5) * hw * 2.0 / m
				k.box(L.WOOD, Vector3(bx - 0.09, y - 0.36, hd - jet - 0.1), Vector3(bx + 0.09, y - 0.16, hd + 0.08), TownKit.DARK, 2)
		k.box(layer, Vector3(-hw, y, -hd), Vector3(hw, y + fh, hd), tone if layer == L.PLASTER else STONE, -1, "-y+y")
		for side in 4:
			var fw := hw * 2.0 if side % 2 == 0 else hd * 2.0
			k.push_at(Vector3.ZERO, side * 90.0)
			k.push_at(Vector3(0, y, hd if side % 2 == 0 else hw))
			if wall == "timber":
				_timber(k, fw, 0.08, fh, false, true)
			else:
				var n := maxi(int(fw / 2.6), 1)
				for i in n:
					k.decor("stone_window" if wall == "stone" else "shutters", Vector3((i + 0.5 - n * 0.5) * fw / n, fh * 0.52, 0))
				if wall == "stone":
					_quoins(k, fw, fh)
			k.pop()
			k.pop()
		y += fh
	# 屋頂
	var ridge_z: bool = o.get("ridge", "x") == "z"
	var ln := hd * 2.0 if ridge_z else hw * 2.0
	var span := hw * 2.0 if ridge_z else hd * 2.0
	var rise: float = o.get("rise", span * (0.62 if thatch else 0.60))
	k.push_at(Vector3.ZERO, 90.0 if ridge_z else 0.0)
	var over := 0.75 if thatch else 0.5
	var rt := Color.WHITE * k.rng.randf_range(0.88, 1.0)
	k.gable(roof, ln + (1.3 if thatch else 0.9), span, y, rise, over, 0.42 if thatch else 0.16, rt)
	for s: float in [-1.0, 1.0]:
		_gable_end(k, ln * 0.5 * s, s, span, y, rise, L.PLANK if (thatch or wall == "wood") else (L.PLASTER if wall != "stone" else L.RUBBLE), tone if wall != "stone" else STONE, over, thatch)
	if thatch:
		# 壓茅草的交叉木條
		var m := int(ln / 1.1)
		for i in m + 1:
			var x := (i - m * 0.5) * ln / m
			for s: float in [-1.0, 1.0]:
				k.beam(Vector3(x + s * 0.12, y + rise + 0.42, -s * 0.34), Vector3(x + s * 0.12, y + rise - 0.62, s * 0.62), 0.10, 0.10, Color(0.80, 0.74, 0.68))
	for i in int(o.get("dormer", 0)):
		var cnt: int = o["dormer"]
		_dormer(k, (i + 0.5 - cnt * 0.5) * ln / cnt, span, y, rise, roof, tone, 1.0)
	if o.get("chimney") != null:
		var cx: float = o["chimney"] * (ln * 0.5 - 0.7)
		var cz := -span * 0.14
		var top := y + rise + 1.3
		k.box(L.RUBBLE, Vector3(cx - 0.45, y, cz - 0.42), Vector3(cx + 0.45, top, cz + 0.42), STONE * 0.94, -1, "-y")
		k.box(L.ASHLAR, Vector3(cx - 0.56, top, cz - 0.53), Vector3(cx + 0.56, top + 0.22, cz + 0.53), TRIM)
		k.box(L.WOOD, Vector3(cx - 0.26, top + 0.2, cz - 0.24), Vector3(cx + 0.26, top + 0.26, cz + 0.24), Color(0.2, 0.18, 0.18))
		k.smoke(Vector3(cx, top + 0.3, cz))
	k.pop()
	# 門口的棚子、招牌
	if o.has("awning"):
		var a: Array = o["awning"]
		k.push_at(Vector3(a[0], 0, d * 0.5))
		lean_to(k, {"w": a[1], "d": 2.4, "h": h0 - 0.35, "roof": a[2], "cloth": a[3] if a.size() > 3 else 0})
		k.pop()
	if shop != "":
		var sx: float = o.get("sign_x", float(door if door != null else 0.0) + 1.5)
		var sz := d * 0.5
		k.beam(Vector3(sx, h0 - 0.25, sz), Vector3(sx, h0 - 0.25, sz + jet + 1.35), 0.09, 0.09)
		for s: float in [-1.0, 1.0]:
			k.decor(shop, Vector3(sx + s * 0.02, h0 - 0.82, sz + jet + 0.85), Vector3(0, 0, -s), 1.15)


static func _ground_windows(k: TownKit, fw: float, h0: float, door, shop: String) -> void:
	var n := maxi(int(fw / 2.5), 2)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * fw / n
		if door != null and absf(x - float(door)) < 1.35:
			continue
		if shop != "" and i % 2 == 0:
			# 店面：對街開的櫃台窗，木板往下放成櫃台
			k.decor("shutters", Vector3(x, 1.75, 0.02), Vector3.RIGHT, 1.05)
			k.box(L.WOOD, Vector3(x - 0.95, 1.0, 0.0), Vector3(x + 0.95, 1.1, 0.6), Color(0.9, 0.82, 0.76), 0)
			k.beam(Vector3(x - 0.8, 0.45, 0.02), Vector3(x - 0.8, 1.0, 0.5), 0.07, 0.07)
			k.beam(Vector3(x + 0.8, 0.45, 0.02), Vector3(x + 0.8, 1.0, 0.5), 0.07, 0.07)
		else:
			k.decor("window", Vector3(x, minf(1.75, h0 * 0.62), 0.05))


static func _door_frame(k: TownKit, x: float) -> void:
	for s: float in [-1.0, 1.0]:
		k.box(L.ASHLAR, Vector3(minf(x + s * 0.66, x + s * 0.98), 0, 0), Vector3(maxf(x + s * 0.66, x + s * 0.98), 2.2, 0.10), TRIM, -1, "-y-z")
	k.box(L.ASHLAR, Vector3(x - 1.06, 2.2, 0), Vector3(x + 1.06, 2.56, 0.13), TRIM, -1, "-z")


## 牆角石
static func _quoins(k: TownKit, fw: float, h: float) -> void:
	var y := 0.35
	var i := 0
	while y + 0.4 < h:
		var ln := 0.62 if i % 2 == 0 else 0.38
		for s: float in [-1.0, 1.0]:
			var a := s * fw * 0.5
			k.box(L.ASHLAR, Vector3(minf(a, a - s * ln) - (0.05 if s < 0 else 0.0), y, 0), Vector3(maxf(a, a - s * ln) + (0.05 if s > 0 else 0.0), y + 0.36, 0.05), TRIM, -1, "-z")
		y += 0.42
		i += 1


## 一面牆的木骨架（牆面 z = 0，x 置中，從 y0 到 h）：橫樑、柱、斜撐；windows = 窗子裝在柱間
static func _timber(k: TownKit, fw: float, y0: float, h: float, has_door: bool, windows: bool) -> void:
	var t := 0.055
	var c := TownKit.DARK
	var x0 := -fw * 0.5
	k.box(L.WOOD, Vector3(x0, y0 - 0.08, 0), Vector3(-x0, y0 + 0.14, t), c, 0, "-z")
	k.box(L.WOOD, Vector3(x0, h - 0.2, 0), Vector3(-x0, h, t), c, 0, "-z")
	var n := maxi(roundi(fw / 1.75), 2)
	var bw := fw / n
	for i in n + 1:
		var x := clampf(x0 + i * bw, x0 + 0.1, -x0 - 0.1)
		if has_door and absf(x) < 0.8:
			continue
		k.box(L.WOOD, Vector3(x - 0.1, y0, 0), Vector3(x + 0.1, h, t), c, 1, "-z-y+y")
	var mid := lerpf(y0, h, 0.36)
	for i in n:
		var a := x0 + i * bw + 0.1
		var b := a + bw - 0.2
		var end := i == 0 or i == n - 1
		if windows and not end or (windows and n <= 2):
			k.box(L.WOOD, Vector3(a, mid - 0.09, 0), Vector3(b, mid + 0.05, t), c, 0, "-z")
			k.decor("window", Vector3((a + b) * 0.5, mid + 0.70, 0.03), Vector3.RIGHT, minf(1.15, (b - a) / 0.98))
			# 窗下的交叉撐
			_brace(k, a, y0 + 0.14, b, mid - 0.09, t)
			_brace(k, b, y0 + 0.14, a, mid - 0.09, t)
		elif end and not (has_door and n <= 2):
			if i == 0:
				_brace(k, b, y0 + 0.14, a, h - 0.2, t)
			else:
				_brace(k, a, y0 + 0.14, b, h - 0.2, t)


static func _brace(k: TownKit, xa: float, ya: float, xb: float, yb: float, t: float) -> void:
	var a := Vector3(xa, ya, 0)
	var x := (Vector3(xb, yb, 0) - a)
	var ln := x.length()
	x /= ln
	k.push(Transform3D(Basis(x, Vector3(-x.y, x.x, 0), Vector3.BACK), a))
	k.box(L.WOOD, Vector3(0, -0.075, 0), Vector3(ln, 0.075, t * 0.8), TownKit.DARK, 0, "-z-x+x")
	k.pop()


## 山牆三角形（x = 牆的位置，朝 s 那邊）
static func _gable_end(k: TownKit, x: float, s: float, span: float, y: float, rise: float, layer: int, tone: Color, over: float, thatch: bool) -> void:
	var h := span * 0.5
	k.tri(layer, Vector3(x, y, -h), Vector3(x, y, h), Vector3(x, y + rise, 0), Vector3(s, 0, 0), Vector2(-h, -y), Vector2(h, -y), Vector2(0, -y - rise), tone if layer != L.PLANK else Color(0.9, 0.86, 0.82))
	k.push(Transform3D(Basis(Vector3(0, 0, -s), Vector3.UP, Vector3(s, 0, 0)), Vector3(x, y, 0)))
	var t := 0.06
	if layer == L.PLASTER:
		var c := TownKit.DARK
		k.box(L.WOOD, Vector3(-h * 0.98, 0, 0), Vector3(h * 0.98, 0.18, t), c, 0, "-z")
		var hy := rise * 0.46
		var hx := h * 0.54
		k.box(L.WOOD, Vector3(-hx, hy, 0), Vector3(hx, hy + 0.16, t), c, 0, "-z")
		k.box(L.WOOD, Vector3(-0.09, hy, 0), Vector3(0.09, rise - 0.15, t), c, 1, "-z")
		for q: float in [-1.0, 1.0]:
			k.box(L.WOOD, Vector3(q * hx * 0.55 - 0.08, 0.1, 0), Vector3(q * hx * 0.55 + 0.08, hy, t), c, 1, "-z")
			_brace(k, q * hx * 0.62, 0.15, q * h * 0.80, rise * 0.17, t)
			_brace(k, q * hx * 0.1, hy + 0.14, q * hx * 0.66, hy + 0.1 + rise * 0.10, t)
		if rise > 3.0:
			k.decor("window", Vector3(0, minf(hy * 0.55, 1.0) + 0.02, 0.03), Vector3.RIGHT, 0.85)
	elif rise > 2.6:
		k.decor("small", Vector3(0, rise * 0.34, 0.0), Vector3.RIGHT, 1.1)
	if layer == L.PLANK:
		k.box(L.WOOD, Vector3(-h, -0.12, 0), Vector3(h, 0.14, t), TownKit.DARK, 0, "-z")
	# 封簷板
	if not thatch:
		for q: float in [-1.0, 1.0]:
			k.beam(Vector3(0, rise - 0.12, 0.40), Vector3(q * (h + over), -over * rise / h - 0.12, 0.40), 0.10, 0.24)
	k.pop()


## 老虎窗（屋脊沿 x 的屋頂，朝 side × z）
static func _dormer(k: TownKit, x: float, span: float, y: float, rise: float, roof: int, tone: Color, side: float) -> void:
	k.push_at(Vector3(x, 0, 0), 0.0 if side > 0 else 180.0)
	var h := span * 0.5
	var yb := y + rise * 0.20
	var zf := h * 0.80 - 0.05
	var top := yb + 1.45
	k.box(L.PLASTER, Vector3(-0.75, yb - 0.3, 0.5), Vector3(0.75, top, zf), tone, -1, "-y+y-z")
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 0.70 - 0.08, yb - 0.1, zf), Vector3(s * 0.70 + 0.08, top, zf + 0.05), TownKit.DARK, 1, "-z")
	k.decor("window", Vector3(0, yb + 0.72, zf + 0.02))
	k.tri(L.PLASTER, Vector3(-0.75, top, zf), Vector3(0.75, top, zf), Vector3(0, top + 0.95, zf), Vector3.BACK, Vector2(-0.75, 0), Vector2(0.75, 0), Vector2(0, -0.95), tone)
	k.push_at(Vector3(0, 0, zf * 0.5 + 0.2), 90.0)
	k.gable(roof, zf + 0.3, 1.5, top, 0.95, 0.24, 0.10, Color.WHITE * 0.95)
	k.pop()
	k.pop()


# ---------------------------------------------------------------------------
# 棚子、馬廄、穀倉
# ---------------------------------------------------------------------------
## 單斜棚：靠牆那邊在 z = 0，往 +Z 伸出 d。roof："shake"、"thatch"、"cloth"；cloth = 布的顏色編號
static func lean_to(k: TownKit, o: Dictionary) -> void:
	var w: float = o["w"]
	var d: float = o["d"]
	var h: float = o.get("h", 2.7)
	var kind: String = o.get("roof", "shake")
	var hw := w * 0.5
	var front := h - 0.75
	var n := maxi(roundi(w / 2.6), 1)
	for i in n + 1:
		var x := -hw + 0.12 + i * (w - 0.24) / n
		k.box(L.WOOD, Vector3(x - 0.08, 0, d - 0.16), Vector3(x + 0.08, front, d), TownKit.DARK, 1, "-y")
		k.col_cyl(Vector3(x, 0, d - 0.08), 0.12, front)
		k.beam(Vector3(x, front - 0.7, d - 0.08), Vector3(x, front - 0.02, d - 0.8), 0.08, 0.08)
	k.box(L.WOOD, Vector3(-hw, front - 0.08, d - 0.18), Vector3(hw, front + 0.08, d + 0.02), TownKit.DARK, 0)
	var y0 := h + 0.08
	var y1 := front - 0.02
	if kind == "cloth":
		var c: Color = CLOTHS[int(o.get("cloth", 0)) % CLOTHS.size()]
		k.slab(L.CLOTH, Vector3(-hw - 0.1, y1, d + 0.3), Vector3(hw + 0.1, y1, d + 0.3), Vector3(hw + 0.1, y0, 0), Vector3(-hw - 0.1, y0, 0), 0.04, c, L.CLOTH)
		k.box(L.CLOTH, Vector3(-hw - 0.1, y1 - 0.28, d + 0.28), Vector3(hw + 0.1, y1, d + 0.31), c * 0.86)
	else:
		k.slab(ROOFS[kind], Vector3(-hw - 0.2, y1, d + 0.3), Vector3(hw + 0.2, y1, d + 0.3), Vector3(hw + 0.2, y0, 0), Vector3(-hw - 0.2, y0, 0), 0.3 if kind == "thatch" else 0.12)


## 開放式馬廄：背後一道牆、隔欄、乾草；w 沿 x、d 深；stalls 隔間數
static func stable(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 10.0)
	var d: float = o.get("d", 4.5)
	var n: int = o.get("stalls", 3)
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.PLANK, Vector3(-hw, 0, -hd), Vector3(hw, 2.7, -hd + 0.15), Color(0.9, 0.86, 0.82), -1, "-y")
	k.col_box(Vector3(-hw, 0, -hd), Vector3(hw, 2.7, -hd + 0.2))
	for i in n + 1:
		var x := -hw + i * w / n
		for z: float in [-hd + 0.1, hd - 0.1]:
			k.box(L.WOOD, Vector3(x - 0.1, 0, z - 0.1), Vector3(x + 0.1, 2.6, z + 0.1), TownKit.DARK, 1, "-y")
		k.box(L.PLANK, Vector3(x - 0.05, 0.1, -hd), Vector3(x + 0.05, 1.25, hd - 0.5), Color(0.86, 0.8, 0.76), -1, "-y")
		k.box(L.WOOD, Vector3(x - 0.08, 1.25, -hd), Vector3(x + 0.08, 1.38, hd), TownKit.DARK, 2)
		k.col_box(Vector3(x - 0.1, 0, -hd), Vector3(x + 0.1, 1.4, hd))
		k.beam(Vector3(x, 1.9, hd - 0.1), Vector3(x + (0.7 if i < n else -0.7), 2.6, hd - 0.1), 0.09, 0.09)
	for i in n:
		var x := -hw + (i + 0.5) * w / n
		k.box(L.HAY, Vector3(x - w / n * 0.44, 0, -hd + 0.2), Vector3(x + w / n * 0.44, 0.06, hd - 0.6), Color.WHITE, -1, "-y")
		k.box(L.WOOD, Vector3(x - 0.7, 0.55, -hd + 0.15), Vector3(x + 0.7, 0.95, -hd + 0.6), Color(0.86, 0.78, 0.72), 0)
		k.box(L.HAY, Vector3(x - 0.62, 0.9, -hd + 0.2), Vector3(x + 0.62, 1.05, -hd + 0.55))
	k.box(L.WOOD, Vector3(-hw - 0.1, 2.55, hd - 0.22), Vector3(hw + 0.1, 2.75, hd + 0.02), TownKit.DARK, 0)
	k.gable(ROOFS[o.get("roof", "shake")], w + 0.8, d, 2.7, d * 0.42, 0.45, 0.32 if o.get("roof") == "thatch" else 0.13)
	for s: float in [-1.0, 1.0]:
		k.tri(L.PLANK, Vector3(s * hw, 2.7, -hd), Vector3(s * hw, 2.7, hd), Vector3(s * hw, 2.7 + d * 0.42, 0), Vector3(s, 0, 0), Vector2(-hd, 0), Vector2(hd, 0), Vector2(0, -d * 0.42), Color(0.86, 0.82, 0.78))


## 大穀倉：木板牆、雙開大門、側邊堆木柴的棚子
static func barn(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 13.0)
	var d: float = o.get("d", 8.5)
	var hw := w * 0.5
	var hd := d * 0.5
	var h := 3.3
	k.box(L.RUBBLE, Vector3(-hw - 0.1, -1.2, -hd - 0.1), Vector3(hw + 0.1, 0.45, hd + 0.1), STONE * 0.86, -1, "-y")
	k.box(L.PLANK, Vector3(-hw, 0.4, -hd), Vector3(hw, h, hd), Color(0.94, 0.88, 0.82), -1, "-y+y")
	k.col_box(Vector3(-hw, -0.5, -hd), Vector3(hw, h, hd))
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		k.push_at(Vector3(0, 0, hd if side % 2 == 0 else hw))
		var n := roundi(fw / 2.4)
		for i in n + 1:
			var x := clampf(-fw * 0.5 + i * fw / n, -fw * 0.5 + 0.12, fw * 0.5 - 0.12)
			if side == 0 and absf(x) < 1.7:
				continue
			k.box(L.WOOD, Vector3(x - 0.12, 0.4, 0), Vector3(x + 0.12, h, 0.08), TownKit.DARK, 1, "-z-y")
		k.box(L.WOOD, Vector3(-fw * 0.5, h - 0.22, 0), Vector3(fw * 0.5, h, 0.08), TownKit.DARK, 0, "-z")
		if side == 0:
			k.box(L.WOOD, Vector3(-1.6, 0.0, 0.0), Vector3(1.6, 3.0, 0.04), Color(0.16, 0.14, 0.14), 1, "-z")
			for s: float in [-1.0, 1.0]:
				# 半開的門扇
				k.push_at(Vector3(s * 1.65, 0, 0.05), -s * 68.0)
				var x1 := -s * 1.55
				k.box(L.PLANK, Vector3(minf(0.0, x1), 0.05, -0.05), Vector3(maxf(0.0, x1), 2.95, 0.05), Color(0.86, 0.8, 0.74))
				k.box(L.WOOD, Vector3(minf(0.0, x1), 0.4, 0.05), Vector3(maxf(0.0, x1), 0.6, 0.1), TownKit.DARK, 0)
				k.box(L.WOOD, Vector3(minf(0.0, x1), 2.2, 0.05), Vector3(maxf(0.0, x1), 2.4, 0.1), TownKit.DARK, 0)
				k.pop()
		k.pop()
		k.pop()
	var rise := d * 0.62
	k.gable(ROOFS[o.get("roof", "thatch")], w + 1.4, d, h, rise, 0.8, 0.45)
	for s: float in [-1.0, 1.0]:
		_gable_end(k, hw * s, s, d, h, rise, L.PLANK, Color.WHITE, 0.8, true)
	for i in 12:
		var x := (i - 5.5) * w / 11.0
		for s: float in [-1.0, 1.0]:
			k.beam(Vector3(x + s * 0.12, h + rise + 0.45, -s * 0.34), Vector3(x + s * 0.12, h + rise - 0.65, s * 0.64), 0.11, 0.11, Color(0.8, 0.74, 0.68))
	k.push_at(Vector3(hw, 0, 0), 90.0)
	lean_to(k, {"w": d - 0.6, "d": 2.6, "h": 2.7, "roof": "shake"})
	k.push_at(Vector3(-1.8, 0, 0.7))
	woodpile(k, {})
	k.pop()
	k.pop()


# ---------------------------------------------------------------------------
# 石造防禦：塔、城牆、城門、大廳與主堡
# ---------------------------------------------------------------------------
## 塔。shape："round"／"square"；r 半寬、h 高；top："cone" 尖頂、"crenel" 城垛
static func tower(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 3.2)
	var h: float = o.get("h", 11.0)
	var rh: float = o.get("roof_h", r * 2.3)
	var layer := L.ASHLAR
	if o.get("shape", "square") == "round":
		k.cyl(layer, Vector3(0, -1.5, 0), r * 1.16, r * 1.02, 2.7, 14, STONE * 0.94, false)
		k.cyl(layer, Vector3(0, 1.2, 0), r, r * 0.97, h - 1.2, 14, STONE, false)
		k.cyl(layer, Vector3(0, h * 0.55, 0), r * 1.03, r * 1.03, 0.25, 14, TRIM)
		k.cyl(layer, Vector3(0, h - 0.55, 0), r * 0.98, r * 1.16, 0.55, 14, STONE * 0.9, false)
		k.col_cyl(Vector3.ZERO, r * 1.05, h)
		k.cyl(layer, Vector3(0, h, 0), r * 1.16, r * 1.16, 1.5 if o.get("top", "cone") == "cone" else 0.6, 14, STONE)
		for i in 4:
			k.push_at(Vector3.ZERO, i * 90.0 + 13.0)
			k.decor("slit", Vector3(0, h * (0.36 if i % 2 == 0 else 0.76), r * 0.985))
			if o.get("top", "cone") == "cone":
				k.decor("small", Vector3(0, h + 0.8, r * 1.14), Vector3.RIGHT, 0.95)
			k.pop()
		if o.get("top", "cone") == "cone":
			k.cyl(L.SLATE, Vector3(0, h + 1.35, 0), r * 1.42, r * 0.62, rh * 0.48, 14, Color.WHITE, false)
			k.cyl(L.SLATE, Vector3(0, h + 1.35 + rh * 0.48, 0), r * 0.62, 0.0, rh * 0.62, 14)
			_finial(k, Vector3(0, h + 1.2 + rh * 1.1, 0), o.get("flag", false))
		else:
			for i in 8:
				k.push_at(Vector3.ZERO, i * 45.0)
				k.box(layer, Vector3(-r * 0.26, h + 0.6, r * 0.82), Vector3(r * 0.26, h + 1.5, r * 1.13), STONE, -1, "-y")
				k.pop()
	else:
		k.box(layer, Vector3(-r - 0.25, -1.5, -r - 0.25), Vector3(r + 0.25, 1.1, r + 0.25), STONE * 0.94, -1, "-y")
		k.box(layer, Vector3(-r, 1.1, -r), Vector3(r, h, r), STONE, -1, "-y")
		k.col_box(Vector3(-r - 0.1, -0.5, -r - 0.1), Vector3(r + 0.1, h, r + 0.1))
		k.box(layer, Vector3(-r - 0.08, h * 0.55, -r - 0.08), Vector3(r + 0.08, h * 0.55 + 0.25, r + 0.08), TRIM)
		var e := r + 0.38
		k.box(layer, Vector3(-e, h - 0.1, -e), Vector3(e, h + 0.4, e), STONE)
		for side in 4:
			k.push_at(Vector3.ZERO, side * 90.0)
			var n := int(r * 2.0 / 0.85)
			for i in n:
				var x := (i + 0.5 - n * 0.5) * r * 2.0 / n
				k.box(layer, Vector3(x - 0.17, h - 0.65, r), Vector3(x + 0.17, h - 0.1, e), STONE * 0.92, -1, "-z")
			k.decor("slit", Vector3(-r * 0.36, h * 0.34, r))
			k.decor("slit", Vector3(r * 0.36, h * 0.74, r))
			if o.get("top", "crenel") == "crenel":
				k.crenels(layer, -e, e, h + 0.4, e - 0.22, 0.44, STONE)
			else:
				k.box(layer, Vector3(-r, h + 0.4, r - 0.3), Vector3(r, h + 2.0, r), STONE, -1, "-y-z")
				for x: float in [-r * 0.45, r * 0.45]:
					k.decor("small", Vector3(x, h + 1.25, r))
			k.pop()
		if o.get("top", "crenel") == "hip":
			k.hip(L.SLATE, r * 2.0 + 1.1, r * 2.0 + 1.1, h + 2.0, rh)
			_finial(k, Vector3(0, h + 1.9 + rh, 0), o.get("flag", false))


static func _finial(k: TownKit, p: Vector3, flag: bool) -> void:
	k.cyl(L.ROCK, p, 0.09, 0.05, 1.0, 6, TownKit.IRON)
	k.blob(L.ROCK, p + Vector3(0, 0.45, 0), Vector3(0.17, 0.17, 0.17), Color(0.95, 0.76, 0.38), 6, 4)
	if flag:
		k.cyl(L.ROCK, p + Vector3(0, 0.9, 0), 0.05, 0.04, 2.4, 5, TownKit.IRON)
		for s: float in [-1.0, 1.0]:
			k.tri(L.CLOTH, p + Vector3(0, 3.2, 0), p + Vector3(0, 2.0, 0), p + Vector3(1.9, 2.6, 0.25), Vector3(0, 0, s), Vector2(0, 0), Vector2(0, 1.2), Vector2(1.9, 0.6), Color(0.26, 0.38, 0.66))


## 一段城牆：從 (−ln/2, 0) 到 (ln/2, 0)，城內在 +Z。h 走道高、t 厚；hoard 走道上的木造屋頂、rail 城內側加欄杆
static func wall(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o.get("h", 6.0)
	var t: float = o.get("t", 2.2)
	var hl := ln * 0.5
	var ht := t * 0.5
	k.box(L.ASHLAR, Vector3(-hl, -1.5, -ht), Vector3(hl, h, ht), STONE, -1, "-y+y")
	k.box(L.ASHLAR, Vector3(-hl, -1.5, -ht - 0.28), Vector3(hl, 0.9, ht + 0.18), STONE * 0.92, -1, "-y")
	k.box(L.PAVE, Vector3(-hl, h - 0.05, -ht), Vector3(hl, h, ht), Color.WHITE, -1, "-y-x+x-z+z")
	k.box(L.ASHLAR, Vector3(-hl, h - 0.3, ht), Vector3(hl, h - 0.02, ht + 0.14), TRIM, -1, "-z")
	k.box(L.ASHLAR, Vector3(-hl, h - 0.45, -ht - 0.2), Vector3(hl, h, -ht), TRIM * 0.96, -1, "+z")
	k.crenels(L.ASHLAR, -hl, hl, h, -ht + 0.15, 0.5, STONE)
	k.col_box(Vector3(-hl, -1, -ht), Vector3(hl, h, ht))
	k.col_box(Vector3(-hl, h, -ht - 0.1), Vector3(hl, h + 2.2, -ht + 0.42))
	# 外側扶壁、內側偶爾一塊藤
	var n := int(ln / 7.0)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * ln / n
		k.box(L.ASHLAR, Vector3(x - 0.5, -1.5, -ht - 0.75), Vector3(x + 0.5, h * 0.7, -ht), STONE * 0.95, -1, "-y+z")
		if not o.get("rail", false) and k.rng.randf() < 0.5:
			k.decor("ivy", Vector3(x + k.rng.randf_range(-2, 2), 1.7, ht + 0.2), Vector3.RIGHT, 1.7)
		if k.rng.randf() < 0.6:
			k.decor("slit", Vector3(x + 3.0, h * 0.5, ht))
	if o.get("rail", false):
		var skip: Vector2 = o.get("rail_gap", Vector2(999, 999))     # 樓梯口
		var m := maxi(roundi(ln / 1.8), 1)
		for i in m:
			var a := -hl + i * ln / m
			var b := a + ln / m
			if (a + b) * 0.5 > skip.x and (a + b) * 0.5 < skip.y:
				continue
			k.box(L.WOOD, Vector3(a - 0.06, h, ht - 0.2), Vector3(a + 0.06, h + 1.05, ht - 0.08), TownKit.DARK, 1, "-y")
			for y: float in [0.5, 0.98]:
				k.box(L.WOOD, Vector3(a, h + y, ht - 0.18), Vector3(b, h + y + 0.1, ht - 0.1), TownKit.DARK, 0)
			k.col_box(Vector3(a, h, ht - 0.2), Vector3(b, h + 1.1, ht - 0.05))
	if o.get("hoard", false):
		_hoard(k, hl, h, ht)


## 城牆走道上的木造遮棚（概念圖左上角那種）
static func _hoard(k: TownKit, hl: float, h: float, ht: float) -> void:
	var n := maxi(roundi(hl * 2.0 / 2.6), 1)
	for i in n + 1:
		var x := clampf(-hl + i * hl * 2.0 / n, -hl + 0.1, hl - 0.1)
		k.box(L.WOOD, Vector3(x - 0.1, h, ht + 0.25), Vector3(x + 0.1, h + 2.5, ht + 0.45), TownKit.DARK, 1)
		k.box(L.WOOD, Vector3(x - 0.1, h - 0.3, ht), Vector3(x + 0.1, h - 0.08, ht + 0.65), TownKit.DARK, 2)
		k.beam(Vector3(x, h - 1.1, ht), Vector3(x, h - 0.2, ht + 0.55), 0.12, 0.12)
	k.box(L.PLANK, Vector3(-hl, h + 0.05, ht + 0.28), Vector3(hl, h + 0.95, ht + 0.38), Color(0.9, 0.84, 0.78))
	k.box(L.WOOD, Vector3(-hl, h + 0.95, ht + 0.22), Vector3(hl, h + 1.08, ht + 0.46), TownKit.DARK, 0)
	k.box(L.WOOD, Vector3(-hl, h + 2.4, ht + 0.22), Vector3(hl, h + 2.6, ht + 0.46), TownKit.DARK, 0)
	k.slab(L.SHAKE, Vector3(-hl, h + 2.35, ht + 0.95), Vector3(hl, h + 2.35, ht + 0.95), Vector3(hl, h + 3.7, -ht - 0.4), Vector3(-hl, h + 3.7, -ht - 0.4), 0.14)
	k.box(L.PLANK, Vector3(-hl, h + 1.4, -ht - 0.1), Vector3(hl, h + 3.55, -ht), Color(0.86, 0.8, 0.76), -1, "-y")
	k.col_box(Vector3(-hl, h, ht + 0.2), Vector3(hl, h + 1.1, ht + 0.5))


## 城門：兩座方塔夾一個尖拱門洞。城內在 +Z、城外在 −Z。gap 兩塔之間寬、r 塔半寬、h 塔高、wall_h 城牆高；closed = 鐵柵放下
static func gate(k: TownKit, o: Dictionary) -> void:
	var gap: float = o.get("gap", 7.0)
	var r: float = o.get("r", 3.0)
	var h: float = o.get("h", 11.0)
	var wh: float = o.get("wall_h", 6.0) + 1.6
	var ow := minf(gap - 1.6, 4.8)
	var dp := r * 1.5
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * (gap * 0.5 + r), 0, 0))
		tower(k, {"r": r, "h": h, "top": o.get("top", "crenel"), "shape": o.get("shape", "square"), "flag": true})
		k.pop()
	k.arch_wall(L.ASHLAR, gap + 0.4, wh, dp, ow, 3.0, 5.2, STONE)
	k.box(L.ASHLAR, Vector3(-gap * 0.5, wh - 0.3, -dp * 0.5 - 0.15), Vector3(gap * 0.5, wh, dp * 0.5 + 0.15), TRIM)
	for s: float in [-1.0, 1.0]:
		k.crenels(L.ASHLAR, -gap * 0.5, gap * 0.5, wh, s * dp * 0.5 - s * 0.2, 0.44, STONE)
		k.decor("crest", Vector3(0, wh - 1.05, s * (dp * 0.5 + 0.02)), Vector3(s, 0, 0), 1.2)
	# 鐵柵：開著時只露出下緣的尖
	var y0 := 0.0 if o.get("closed", false) else 3.9
	var n := roundi(ow / 0.45)
	for i in n + 1:
		var x := -ow * 0.5 + i * ow / n
		k.box(L.ROCK, Vector3(x - 0.05, y0, -0.05), Vector3(x + 0.05, 5.3, 0.05), TownKit.IRON, -1, "-y+y")
	var y := y0 + 0.4
	while y < 5.2:
		k.box(L.ROCK, Vector3(-ow * 0.5, y, -0.06), Vector3(ow * 0.5, y + 0.1, 0.06), TownKit.IRON)
		y += 0.55
	if o.get("closed", false):
		k.box(L.PLANK, Vector3(-ow * 0.5, 0, -0.5), Vector3(ow * 0.5, 5.2, -0.3), Color(0.8, 0.74, 0.7))
		k.col_box(Vector3(-ow * 0.5, 0, -0.6), Vector3(ow * 0.5, 5.4, 0.2))
	else:
		for s: float in [-1.0, 1.0]:      # 門扇靠在門洞兩側
			k.box(L.PLANK, Vector3(minf(s * ow * 0.5, s * (ow * 0.5 - 0.14)), 0, 0.3), Vector3(maxf(s * ow * 0.5, s * (ow * 0.5 - 0.14)), 3.0, dp * 0.5 + 0.9), Color(0.84, 0.78, 0.72))
	for s: float in [-1.0, 1.0]:          # 門洞兩側的火把
		_torch(k, Vector3(s * (ow * 0.5 + 0.7), 2.4, dp * 0.5 + 0.05))


static func _torch(k: TownKit, p: Vector3) -> void:
	k.beam(p, p + Vector3(0, 0.45, 0.25), 0.07, 0.07)
	k.box(L.ROCK, p + Vector3(-0.09, 0.4, 0.17), p + Vector3(0.09, 0.56, 0.35), TownKit.IRON)


## 石階：最上階貼著 z = 0 高 h，往 +Z 走下來長 run；兩側矮牆
static func steps(k: TownKit, w: float, h: float, run: float, side := true) -> void:
	var n := maxi(roundi(h / 0.22), 1)
	for i in n:
		k.box(L.PAVE, Vector3(-w * 0.5, -0.3, 0), Vector3(w * 0.5, h * (n - i) / n, run * (i + 1) / n), Color.WHITE, -1, "-y-z")
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, run)))
	k.col_ramp(Vector3(0, 0, -w * 0.5), Vector3(run, h, w * 0.5))
	k.pop()
	k.col_box(Vector3(-w * 0.5, 0, 0), Vector3(w * 0.5, 3, run), true)
	if side:
		for s: float in [-1.0, 1.0]:
			var x0 := minf(s * w * 0.5, s * (w * 0.5 + 0.5))
			k.box(L.ASHLAR, Vector3(x0, -0.5, 0), Vector3(x0 + 0.5, h + 0.75, run * 0.36), TRIM, -1, "-y-z")
			k.box(L.ASHLAR, Vector3(x0, -0.5, run * 0.36), Vector3(x0 + 0.5, h * 0.5 + 0.75, run * 0.78), TRIM, -1, "-y")
			k.box(L.ASHLAR, Vector3(x0 - 0.06, -0.5, run * 0.78), Vector3(x0 + 0.56, 1.15, run + 0.25), TRIM, -1, "-y")
			k.col_box(Vector3(x0, -0.5, 0), Vector3(x0 + 0.5, h * 0.5 + 0.75, run + 0.25))
			k.col_box(Vector3(x0, -0.5, 0), Vector3(x0 + 0.5, h + 0.75, run * 0.36))


## 領主大廳／大宅：兩層石造長屋、尖拱窗、陡石板頂、老虎窗、門廊；grand = 加中央方塔與四角小塔
static func hall(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 24.0)
	var d: float = o.get("d", 12.0)
	var h: float = o.get("h", 8.0)
	var grand: bool = o.get("grand", false)
	var base := 1.3
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.ASHLAR, Vector3(-hw - 0.5, -1.2, -hd - 0.5), Vector3(hw + 0.5, base, hd + 0.5), STONE * 0.92, -1, "-y")
	k.box(L.ASHLAR, Vector3(-hw, base, -hd), Vector3(hw, h, hd), STONE, -1, "-y+y")
	k.box(L.ASHLAR, Vector3(-hw - 0.1, h * 0.52, -hd - 0.1), Vector3(hw + 0.1, h * 0.52 + 0.24, hd + 0.1), TRIM)
	k.box(L.ASHLAR, Vector3(-hw - 0.3, h - 0.35, -hd - 0.3), Vector3(hw + 0.3, h, hd + 0.3), TRIM)
	k.col_box(Vector3(-hw - 0.4, -0.5, -hd - 0.4), Vector3(hw + 0.4, h, hd + 0.4))
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		k.push_at(Vector3(0, 0, hd if side % 2 == 0 else hw))
		var n := maxi(roundi(fw / 3.4), 2)
		for i in n + 1:
			var bx := -fw * 0.5 + i * fw / n
			if side == 0 and absf(bx) < 2.6:
				continue
			k.box(L.ASHLAR, Vector3(bx - 0.38, 0, 0), Vector3(bx + 0.38, h * 0.80, 0.55), STONE * 0.97, -1, "-y-z")
			k.box(L.ASHLAR, Vector3(bx - 0.44, 0, 0), Vector3(bx + 0.44, h * 0.40, 0.85), STONE * 0.94, -1, "-y-z")
		for i in n:
			var x := (i + 0.5 - n * 0.5) * fw / n
			if side == 0 and absf(x) < 2.8:
				continue
			k.decor("stone_window", Vector3(x, base + 1.35, 0.02), Vector3.RIGHT, 1.1)
			k.decor("gothic", Vector3(x, h * 0.755, 0.02), Vector3.RIGHT, minf(1.35, h * 0.4 / 1.9))
		k.pop()
		k.pop()
	var rise: float = o.get("rise", d * 0.78)
	k.gable(L.SLATE, w + 0.7, d, h, rise, 0.55, 0.18)
	for s: float in [-1.0, 1.0]:
		k.tri(L.ASHLAR, Vector3(hw * s, h, -hd), Vector3(hw * s, h, hd), Vector3(hw * s, h + rise, 0), Vector3(s, 0, 0), Vector2(-hd, -h), Vector2(hd, -h), Vector2(0, -h - rise), STONE)
		k.push(Transform3D(Basis(Vector3(0, 0, -s), Vector3.UP, Vector3(s, 0, 0)), Vector3(hw * s, h, 0)))
		k.decor("gothic", Vector3(0, rise * 0.34, 0.02), Vector3.RIGHT, 1.3)
		k.pop()
	var dn := maxi(int(w / 6.0), 2)
	for i in dn:
		var x := (i + 0.5 - dn * 0.5) * w / dn
		for s: float in [-1.0, 1.0]:
			if not (s > 0 and absf(x) < 3.2):
				_dormer(k, x * s, d, h, rise, L.SLATE, STONE, s)
	for cx: float in [-0.72, 0.72]:
		k.box(L.RUBBLE, Vector3(cx * hw - 0.6, h + rise * 0.5, -hd * 0.42 - 0.5), Vector3(cx * hw + 0.6, h + rise + 1.8, -hd * 0.42 + 0.5), STONE * 0.94, -1, "-y")
		k.box(L.ASHLAR, Vector3(cx * hw - 0.72, h + rise + 1.8, -hd * 0.42 - 0.62), Vector3(cx * hw + 0.72, h + rise + 2.05, -hd * 0.42 + 0.62), TRIM)
	# 門廊：突出的山牆、尖拱大門、石階
	var pd := 2.6
	var ph := base + 4.6
	k.push_at(Vector3(0, 0, hd))
	k.box(L.ASHLAR, Vector3(-2.7, -1, 0), Vector3(2.7, ph, pd), STONE, -1, "-y-z")
	k.col_box(Vector3(-2.7, -0.5, 0), Vector3(2.7, ph, pd))
	k.tri(L.ASHLAR, Vector3(-2.7, ph, pd), Vector3(2.7, ph, pd), Vector3(0, ph + 3.0, pd), Vector3.BACK, Vector2(-2.7, -ph), Vector2(2.7, -ph), Vector2(0, -ph - 3.0), STONE)
	k.push_at(Vector3(0, 0, pd * 0.5 - 0.7), 90.0)
	k.gable(L.SLATE, pd + 2.0, 5.4, ph, 3.0, 0.3, 0.15)
	k.pop()
	k.decor("arch_door", Vector3(0, base + 1.85, pd + 0.02), Vector3.RIGHT, 1.22)
	k.decor("crest", Vector3(0, ph + 0.75, pd + 0.02), Vector3.RIGHT, 1.25)
	for s: float in [-1.0, 1.0]:
		k.box(L.ASHLAR, Vector3(s * 2.55 - 0.35, 0, pd), Vector3(s * 2.55 + 0.35, ph - 0.4, pd + 0.45), TRIM, -1, "-y-z")
	k.push_at(Vector3(0, 0, pd))
	k.box(L.PAVE, Vector3(-3.2, -0.5, 0), Vector3(3.2, base, 1.5), Color.WHITE, -1, "-y-z")
	k.col_box(Vector3(-3.2, -0.5, 0), Vector3(3.2, base, 1.5))
	k.push_at(Vector3(0, 0, 1.5))
	steps(k, 5.4, base, 2.6)
	k.pop()
	k.pop()
	k.pop()
	if grand:
		for sx: float in [-1.0, 1.0]:
			k.push_at(Vector3(sx * (hw + 0.4), 0, hd + 0.2))
			tower(k, {"shape": "round", "r": 1.7, "h": h + 2.8, "roof_h": 5.6})
			k.pop()
		k.push_at(Vector3(hw * 0.30, 0, -hd * 0.45))
		tower(k, {"shape": "square", "r": 2.9, "h": h + rise + 1.6, "top": "hip", "roof_h": 8.0, "flag": true})
		k.pop()
		k.push_at(Vector3(-hw - 0.2, 0, -hd))
		tower(k, {"shape": "square", "r": 2.1, "h": h + 3.8, "top": "hip", "roof_h": 5.5})
		k.pop()


## 城堡主堡：高方堡、四角塔樓、城垛、中央陡屋頂；正面兩座圓塔夾尖拱大門與大石階（正面 +Z）
static func keep(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 20.0)
	var d: float = o.get("d", 13.0)
	var h: float = o.get("h", 14.0)
	var base := 1.7
	var hw := w * 0.5
	var hd := d * 0.5
	k.box(L.ASHLAR, Vector3(-hw - 0.5, -1.5, -hd - 0.5), Vector3(hw + 0.5, base, hd + 0.5), STONE * 0.92, -1, "-y")
	k.box(L.ASHLAR, Vector3(-hw, base, -hd), Vector3(hw, h, hd), STONE, -1, "-y")
	k.col_box(Vector3(-hw - 0.4, -0.5, -hd - 0.4), Vector3(hw + 0.4, h, hd + 0.4))
	for y: float in [0.40, 0.70]:
		k.box(L.ASHLAR, Vector3(-hw - 0.1, h * y, -hd - 0.1), Vector3(hw + 0.1, h * y + 0.26, hd + 0.1), TRIM)
	k.box(L.ASHLAR, Vector3(-hw - 0.4, h, -hd - 0.4), Vector3(hw + 0.4, h + 0.45, hd + 0.4), STONE)
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		k.push_at(Vector3(0, 0, hd if side % 2 == 0 else hw))
		var m := int(fw / 0.95)
		for i in m:
			var x := (i + 0.5 - m * 0.5) * fw / m
			k.box(L.ASHLAR, Vector3(x - 0.18, h - 0.6, 0), Vector3(x + 0.18, h, 0.4), STONE * 0.9, -1, "-z")
		k.crenels(L.ASHLAR, -fw * 0.5 - 0.4, fw * 0.5 + 0.4, h + 0.45, 0.18, 0.44, STONE)
		var n := maxi(roundi(fw / 3.6), 2)
		for i in n:
			var x := (i + 0.5 - n * 0.5) * fw / n
			k.decor("gothic", Vector3(x, h * 0.82, 0.02), Vector3.RIGHT, 1.15)
			if side != 0 or absf(x) > 5.2:
				k.decor("stone_window", Vector3(x, h * 0.53, 0.02), Vector3.RIGHT, 1.05)
				k.decor("slit", Vector3(x, h * 0.26, 0.02))
		k.pop()
		k.pop()
	# 屋頂縮在城垛後面
	k.push_at(Vector3(0, h + 0.45, 0))
	k.box(L.ASHLAR, Vector3(-hw + 1.4, 0, -hd + 1.4), Vector3(hw - 1.4, 0.9, hd - 1.4), STONE, -1, "-y+y")
	k.hip(L.SLATE, w - 2.4, d - 2.4, 0.9, 6.5, w - d + 1.0)
	k.pop()
	for sx: float in [-1.0, 1.0]:
		k.push_at(Vector3(sx * hw, 0, -hd))
		tower(k, {"shape": "round", "r": 2.1, "h": h + 4.5, "roof_h": 6.5, "flag": sx > 0})
		k.pop()
		k.push_at(Vector3(sx * hw, 0, hd))
		tower(k, {"shape": "round", "r": 1.6, "h": h + 2.4, "roof_h": 5.2})
		k.pop()
		# 門口兩座圓塔
		k.push_at(Vector3(sx * 4.4, 0, hd + 1.4))
		tower(k, {"shape": "round", "r": 2.0, "h": h * 0.80, "top": "crenel"})
		k.pop()
	# 兩塔之間的門面
	var fz := hd + 1.6
	k.box(L.ASHLAR, Vector3(-3.0, -0.5, hd), Vector3(3.0, h * 0.62, fz), STONE, -1, "-y-z")
	k.col_box(Vector3(-3.0, -0.5, hd), Vector3(3.0, h * 0.62, fz))
	k.crenels(L.ASHLAR, -3.0, 3.0, h * 0.62, fz - 0.2, 0.44, STONE)
	k.decor("arch_door", Vector3(0, base + 2.15, fz + 0.02), Vector3.RIGHT, 1.42)
	k.decor("crest", Vector3(0, h * 0.53, fz + 0.02), Vector3.RIGHT, 1.35)
	k.push_at(Vector3(0, 0, fz))
	k.box(L.PAVE, Vector3(-3.6, -0.5, 0), Vector3(3.6, base, 2.6), Color.WHITE, -1, "-y-z")
	k.col_box(Vector3(-3.6, -0.5, 0), Vector3(3.6, base, 2.6))
	k.push_at(Vector3(0, 0, 2.6))
	steps(k, 6.2, base, 3.6)
	k.pop()
	k.pop()


## 靠牆的樓梯：沿 x 從 −ln/2（地面）升到 ln/2（高 h）；寬 w，靠牆那邊是 −Z。馬上不去
static func wall_stairs(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o["h"]
	var w: float = o.get("w", 1.9)
	var n := roundi(h / 0.25)
	for i in n:
		var x := -ln * 0.5 + i * ln / n
		k.box(L.PAVE, Vector3(x, 0, -w * 0.5), Vector3(x + ln / n, h * (i + 1) / n, w * 0.5), Color.WHITE, -1, "-y+x-z")
	k.push_at(Vector3(-ln * 0.5, 0, 0))
	k.col_ramp(Vector3(0, 0, -w * 0.5), Vector3(ln, h, w * 0.5))
	k.pop()
	var top := 1.1
	k.push_at(Vector3(ln * 0.5, 0, 0))
	k.box(L.ASHLAR, Vector3(0, -0.5, -w * 0.5), Vector3(top, h, w * 0.5), STONE, -1, "-y-z")
	k.col_box(Vector3(0, -0.5, -w * 0.5), Vector3(top, h, w * 0.5))
	k.pop()
	# 扶手
	k.beam(Vector3(-ln * 0.5, 1.0, w * 0.5 - 0.08), Vector3(ln * 0.5, h + 1.0, w * 0.5 - 0.08), 0.1, 0.1)
	for i in 7:
		var t := i / 6.0
		var p := Vector3(lerpf(-ln * 0.5, ln * 0.5, t), h * t, w * 0.5 - 0.08)
		k.box(L.WOOD, p + Vector3(-0.05, 0, -0.05), p + Vector3(0.05, 1.0, 0.05), TownKit.DARK, 1)
	k.col_box(Vector3(-ln * 0.5 - 0.6, 0, -w * 0.5), Vector3(-ln * 0.5, 3, w * 0.5), true)


## 高台的擋土牆、大石階、橋、岩壁：形狀沿用 B、D 國的，換成石塊（A、C、E 國模組用）
static func terrace(k: TownKit, o: Dictionary) -> void:
	_as_stone(k, {L.BRICK: L.RUBBLE}, TownPartsB.terrace, o)


static func stairs(k: TownKit, o: Dictionary) -> void:
	_as_stone(k, {L.BRICK: L.RUBBLE}, TownPartsB.stairs, o)


static func bridge(k: TownKit, o: Dictionary) -> void:
	if o.get("arch", false):
		TownPartsX.arch_bridge(k, o)
		return
	_as_stone(k, {L.PLANK: L.PAVE, L.WOOD: L.ASHLAR}, TownPartsB.bridge, o)


static func cliff(k: TownKit, o: Dictionary) -> void:
	TownPartsD.cliff(k, o)


static func _as_stone(k: TownKit, swap: Dictionary, fn: Callable, o: Dictionary) -> void:
	var old := k.remap
	k.remap = old.merged(swap, true)
	fn.call(k, o)
	k.remap = old


# ---------------------------------------------------------------------------
# 街上的東西
# ---------------------------------------------------------------------------
static func well(k: TownKit, o: Dictionary) -> void:
	k.cyl(L.PAVE, Vector3(0, -0.3, 0), 2.6, 2.5, 0.36, 14)
	k.cyl(L.RUBBLE, Vector3(0, 0, 0), 1.18, 1.08, 1.0, 12, STONE, false)
	k.cyl(L.ASHLAR, Vector3(0, 0.95, 0), 1.24, 1.24, 0.16, 12, TRIM)
	k.cyl(L.ROCK, Vector3(0, 1.08, 0), 0.82, 0.82, 0.05, 12, Color(0.24, 0.34, 0.42))
	k.col_cyl(Vector3.ZERO, 1.25, 1.2)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 1.15 - 0.09, 0, -0.09), Vector3(s * 1.15 + 0.09, 2.75, 0.09), TownKit.DARK, 1, "-y")
		k.beam(Vector3(s * 1.15, 2.1, 0), Vector3(s * 0.55, 2.7, 0), 0.08, 0.08)
	k.beam(Vector3(-1.2, 2.05, 0), Vector3(1.2, 2.05, 0), 0.16, 0.16)
	k.beam(Vector3(0, 2.0, 0), Vector3(0, 1.62, 0), 0.03, 0.03, Color(0.8, 0.74, 0.6))
	k.cyl(L.WOOD, Vector3(0, 1.28, 0), 0.15, 0.19, 0.34, 8, Color(0.84, 0.76, 0.70))
	k.gable(ROOFS[o.get("roof", "slate")], 3.1, 1.9, 2.7, 0.95, 0.35, 0.28 if o.get("roof") == "thatch" else 0.1)


## 市場攤位：四根柱、布棚、攤台與貨物；c = 布的顏色
static func stall(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 3.6)
	var d: float = o.get("d", 2.6)
	var c: Color = CLOTHS[int(o.get("c", 0)) % CLOTHS.size()]
	var hw := w * 0.5
	var hd := d * 0.5
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.box(L.WOOD, Vector3(sx * hw - 0.06, 0, sz * hd - 0.06), Vector3(sx * hw + 0.06, 2.35, sz * hd + 0.06), TownKit.DARK, 1, "-y")
	for s: float in [-1.0, 1.0]:
		k.slab(L.CLOTH, Vector3(-hw - 0.2, 2.25, s * (hd + 0.3)), Vector3(hw + 0.2, 2.25, s * (hd + 0.3)), Vector3(hw + 0.2, 3.05, 0), Vector3(-hw - 0.2, 3.05, 0), 0.04, c, L.CLOTH)
		k.box(L.CLOTH, Vector3(-hw - 0.2, 2.0, s * (hd + 0.3) - 0.02), Vector3(hw + 0.2, 2.26, s * (hd + 0.3) + 0.02), c * 0.85)
		k.tri(L.CLOTH, Vector3(s * hw, 2.32, -hd), Vector3(s * hw, 2.32, hd), Vector3(s * hw, 3.0, 0), Vector3(s, 0, 0), Vector2(-hd, 0), Vector2(hd, 0), Vector2(0, -0.7), c * 0.9)
	k.box(L.PLANK, Vector3(-hw + 0.1, 0, 0.1), Vector3(hw - 0.1, 0.85, hd - 0.1), Color(0.9, 0.84, 0.78), -1, "-y")
	k.col_box(Vector3(-hw, 0, -hd), Vector3(hw, 1.0, hd))
	# 貨物：斜擺的木箱
	var n := int(w / 1.75)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * (w - 0.3) / n
		k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-62)), Vector3(x, 1.06, 0.62)))
		k.decor("goods", Vector3.ZERO, Vector3.RIGHT, minf(0.84, (w - 0.5) / n / 2.0), Color.WHITE)
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.push_at(Vector3(s * (hw - 0.4), 0, hd + 0.55), k.rng.randf_range(-20, 20))
		if k.rng.randf() < 0.5:
			crate(k, {"goods": true})
		else:
			barrel(k, {})
		k.pop()


static func barrel(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	k.cyl(L.PLANK, Vector3.ZERO, 0.30 * s, 0.36 * s, 0.46 * s, 9, Color(1.0, 0.86, 0.72), false)
	k.cyl(L.PLANK, Vector3(0, 0.46 * s, 0), 0.36 * s, 0.30 * s, 0.46 * s, 9, Color(1.0, 0.86, 0.72))
	for y: float in [0.16, 0.68]:
		k.cyl(L.ROCK, Vector3(0, y * s, 0), 0.355 * s, 0.355 * s, 0.07 * s, 9, TownKit.IRON, false)
	k.col_cyl(Vector3.ZERO, 0.34 * s, 0.9 * s)


static func crate(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 0.42)
	k.box(L.PLANK, Vector3(-s, 0, -s), Vector3(s, s * 1.5, s), Color(1.0, 0.88, 0.74), -1, "-y")
	for z: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(-s - 0.02, 0.0, z * s - 0.05), Vector3(s + 0.02, 0.1, z * s + 0.05), TownKit.DARK, 0)
		k.box(L.WOOD, Vector3(-s - 0.02, s * 1.5 - 0.08, z * s - 0.05), Vector3(s + 0.02, s * 1.5 + 0.02, z * s + 0.05), TownKit.DARK, 0)
	k.col_box(Vector3(-s, 0, -s), Vector3(s, s * 1.5, s))
	if o.get("goods", false):
		var c: Color = [Color(0.85, 0.36, 0.28), Color(0.55, 0.74, 0.40), Color(0.95, 0.72, 0.36)][k.rng.randi() % 3]
		for i in 6:
			k.blob(L.CLOTH, Vector3(k.rng.randf_range(-s, s) * 0.6, s * 1.5, k.rng.randf_range(-s, s) * 0.6), Vector3.ONE * 0.16, c * k.rng.randf_range(0.8, 1.0), 6, 3)


## 一堆桶子和箱子
static func clutter(k: TownKit, o: Dictionary) -> void:
	for i in int(o.get("n", 4)):
		k.push_at(Vector3(k.rng.randf_range(-0.2, 0.2) + (i % 3) * 0.85 - 0.85, 0, (i / 3) * 0.85 + k.rng.randf_range(-0.12, 0.12)), k.rng.randf_range(-30, 30))
		if k.rng.randf() < 0.55:
			barrel(k, {})
		else:
			crate(k, {"goods": k.rng.randf() < 0.4})
		k.pop()


static func cart(k: TownKit, o: Dictionary) -> void:
	k.push(Transform3D(Basis(Vector3.BACK, deg_to_rad(-7)), Vector3(0, 0.75, 0)))
	k.box(L.PLANK, Vector3(-1.2, 0, -0.62), Vector3(1.2, 0.08, 0.62), Color(0.96, 0.86, 0.76))
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(-1.2, 0, s * 0.62 - 0.04), Vector3(1.2, 0.5, s * 0.62 + 0.04), Color(0.88, 0.78, 0.70), 0)
		k.box(L.WOOD, Vector3(s * 1.2 - 0.04, 0, -0.62), Vector3(s * 1.2 + 0.04, 0.42, 0.62), Color(0.88, 0.78, 0.70), 2)
		k.beam(Vector3(1.0, 0.05, s * 0.45), Vector3(3.0, 0.02, s * 0.36), 0.08, 0.08)
	if o.get("load", "hay") == "hay":
		k.blob(L.HAY, Vector3(0, 0.35, 0), Vector3(1.1, 0.75, 0.6), Color.WHITE, 9, 4, true)
	else:
		for i in 3:
			k.push_at(Vector3(-0.75 + i * 0.75, 0.08, 0))
			crate(k, {"s": 0.32})
			k.pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.2, 0.62, s * 0.76)))
		for i in 12:
			var a0 := TAU * i / 12
			var a1 := TAU * (i + 1) / 12
			k.beam(Vector3(sin(a0), 0, cos(a0)) * 0.58, Vector3(sin(a1), 0, cos(a1)) * 0.58, 0.10, 0.10, TownKit.DARK)
			if i < 4:
				k.beam(Vector3(sin(a0 * 1.5), 0, cos(a0 * 1.5)) * 0.56, Vector3(sin(a0 * 1.5), 0, cos(a0 * 1.5)) * -0.56, 0.06, 0.06)
		k.cyl(L.WOOD, Vector3(0, -0.12, 0), 0.12, 0.12, 0.24, 7)
		k.pop()
	k.col_box(Vector3(-1.3, 0, -0.8), Vector3(1.3, 1.3, 0.8))


static func trough(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 2.4)
	k.box(L.RUBBLE, Vector3(-w * 0.5, 0, -0.45), Vector3(w * 0.5, 0.62, 0.45), STONE, -1, "-y")
	k.box(L.ROCK, Vector3(-w * 0.5 + 0.14, 0.6, -0.32), Vector3(w * 0.5 - 0.14, 0.635, 0.32), Color(0.34, 0.46, 0.56))
	k.col_box(Vector3(-w * 0.5, 0, -0.45), Vector3(w * 0.5, 0.65, 0.45))


static func table(k: TownKit, _o: Dictionary) -> void:
	k.box(L.WOOD, Vector3(-1.1, 0.72, -0.4), Vector3(1.1, 0.82, 0.4), Color(0.9, 0.82, 0.74), 0)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * 0.8 - 0.05, 0, -0.3), Vector3(s * 0.8 + 0.05, 0.72, 0.3), TownKit.DARK, 1, "-y")
		k.box(L.WOOD, Vector3(-1.05, 0.38, s * 0.82 - 0.14), Vector3(1.05, 0.45, s * 0.82 + 0.14), Color(0.86, 0.78, 0.70), 0)
		for x: float in [-0.85, 0.85]:
			k.box(L.WOOD, Vector3(x - 0.05, 0, s * 0.82 - 0.1), Vector3(x + 0.05, 0.38, s * 0.82 + 0.1), TownKit.DARK, 1, "-y")
	for i in 3:
		k.cyl(L.WOOD, Vector3(-0.7 + i * 0.6, 0.82, k.rng.randf_range(-0.2, 0.2)), 0.07, 0.07, 0.16, 6, Color(0.9, 0.7, 0.45))
	k.col_box(Vector3(-1.1, 0, -0.95), Vector3(1.1, 0.82, 0.95))


static func woodpile(k: TownKit, o: Dictionary) -> void:
	var rows: int = o.get("rows", 4)
	for r in rows:
		for i in 7 - r:
			var x := (i - (6 - r) * 0.5) * 0.27
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 0.14 + r * 0.23, -0.55)))
			k.cyl(L.WOOD, Vector3.ZERO, 0.135, 0.135, 1.1, 6, Color(0.92, 0.80, 0.66) * k.rng.randf_range(0.75, 1.0))
			k.pop()
	k.col_box(Vector3(-0.95, 0, -0.55), Vector3(0.95, 1.0, 0.55))


static func haystack(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	k.cyl(L.HAY, Vector3.ZERO, 1.35 * s, 1.55 * s, 0.8 * s, 11, Color.WHITE, false)
	k.blob(L.HAY, Vector3(0, 0.8 * s, 0), Vector3(1.55, 1.5, 1.55) * s, Color.WHITE, 11, 5, true)
	k.beam(Vector3(0, 1.9 * s, 0), Vector3(0, 2.75 * s, 0), 0.08, 0.08)
	k.col_cyl(Vector3.ZERO, 1.4 * s, 2.0 * s)


static func bales(k: TownKit, o: Dictionary) -> void:
	for p: Vector3 in [Vector3(-0.6, 0, 0), Vector3(0.62, 0, 0.06), Vector3(0, 0.55, 0)]:
		k.push_at(p, k.rng.randf_range(-7, 7))
		k.box(L.HAY, Vector3(-0.57, 0, -0.36), Vector3(0.57, 0.54, 0.36), Color.WHITE * k.rng.randf_range(0.86, 1.0), -1, "-y")
		k.pop()
	k.col_box(Vector3(-1.2, 0, -0.4), Vector3(1.2, 1.1, 0.4))


## 練習假人
static func dummy(k: TownKit, _o: Dictionary) -> void:
	k.beam(Vector3(0, 0, 0), Vector3(0, 1.1, 0), 0.12, 0.12)
	k.beam(Vector3(-0.62, 1.38, 0), Vector3(0.62, 1.38, 0), 0.10, 0.10)
	k.cyl(L.CLOTH, Vector3(0, 0.82, 0), 0.23, 0.29, 0.72, 8, Color(0.86, 0.72, 0.52))
	k.blob(L.CLOTH, Vector3(0, 1.74, 0), Vector3(0.18, 0.21, 0.18), Color(0.9, 0.78, 0.58), 7, 5)
	k.box(L.WOOD, Vector3(-0.3, 0.98, -0.31), Vector3(0.3, 1.06, 0.31), Color(0.5, 0.34, 0.28), 0)
	for s: float in [-1.0, 1.0]:
		k.blob(L.HAY, Vector3(s * 0.62, 1.38, 0), Vector3(0.12, 0.09, 0.09), Color.WHITE, 6, 4)
	k.col_cyl(Vector3.ZERO, 0.32, 1.9)


## 箭靶（正面 +Z）
static func target(k: TownKit, _o: Dictionary) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-9)), Vector3(0, 1.15, 0)))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.cyl(L.HAY, Vector3(0, -0.11, 0), 0.62, 0.62, 0.22, 14)
	k.cyl(L.HAY, Vector3(0, -0.11, 0), 0.0, 0.62, 0.01, 14)
	k.pop()
	k.decor("target", Vector3(0, 0, 0.12), Vector3.RIGHT, 1.16)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 0.5, 0, 0.25), Vector3(s * 0.18, 1.85, -0.16), 0.08, 0.08)
	k.beam(Vector3(0, 0, -0.75), Vector3(0, 1.6, -0.16), 0.08, 0.08)
	k.col_box(Vector3(-0.6, 0, -0.5), Vector3(0.6, 1.8, 0.2))


## 兵器架：一排長槍、幾面盾
static func rack(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 2.6)
	for s: float in [-1.0, 1.0]:
		k.box(L.WOOD, Vector3(s * w * 0.5 - 0.06, 0, -0.06), Vector3(s * w * 0.5 + 0.06, 1.3, 0.06), TownKit.DARK, 1, "-y")
		k.box(L.WOOD, Vector3(s * w * 0.5 - 0.06, 0, -0.4), Vector3(s * w * 0.5 + 0.06, 0.1, 0.4), TownKit.DARK, 2, "-y")
	for y: float in [0.45, 1.18]:
		k.box(L.WOOD, Vector3(-w * 0.5, y, -0.05), Vector3(w * 0.5, y + 0.09, 0.05), TownKit.DARK, 0)
	var n := int(w / 0.42)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * w / n
		if i % 4 == 3:
			k.decor("shield", Vector3(x, 0.8, 0.1), Vector3.RIGHT, 0.9, o.get("tint", Color.WHITE))
			continue
		k.beam(Vector3(x, 0.02, 0.26), Vector3(x, 2.15, -0.06), 0.045, 0.045, Color(0.86, 0.74, 0.60))
		k.beam(Vector3(x, 2.15, -0.06), Vector3(x, 2.45, -0.10), 0.07, 0.03, Color(0.85, 0.87, 0.9), L.ROCK)
	k.col_box(Vector3(-w * 0.5, 0, -0.35), Vector3(w * 0.5, 1.4, 0.35))


## 鐵匠的爐子與鐵砧
static func forge(k: TownKit, _o: Dictionary) -> void:
	k.box(L.RUBBLE, Vector3(-0.8, 0, -0.6), Vector3(0.8, 0.9, 0.6), STONE * 0.9, -1, "-y")
	k.box(L.HAY, Vector3(-0.5, 0.86, -0.35), Vector3(0.5, 0.98, 0.35), Color(1.0, 0.36, 0.14))
	k.box(L.RUBBLE, Vector3(-0.8, 0.9, -0.6), Vector3(0.8, 2.0, -0.3), STONE * 0.8)
	k.cyl(L.WOOD, Vector3(1.6, 0, 0.5), 0.26, 0.24, 0.55, 8, TownKit.DARK)
	k.box(L.ROCK, Vector3(1.3, 0.55, 0.38), Vector3(1.95, 0.8, 0.62), TownKit.IRON)
	k.col_box(Vector3(-0.8, 0, -0.6), Vector3(0.8, 2.0, 0.6))
	k.col_cyl(Vector3(1.6, 0, 0.5), 0.35, 0.8)


## 麵包窯
static func oven(k: TownKit, _o: Dictionary) -> void:
	k.cyl(L.RUBBLE, Vector3.ZERO, 1.05, 1.0, 0.7, 10, STONE)
	k.blob(L.PLASTER, Vector3(0, 0.7, 0), Vector3(0.95, 0.85, 0.95), Color(0.94, 0.80, 0.62), 10, 4, true)
	k.box(L.WOOD, Vector3(-0.28, 0.72, 0.78), Vector3(0.28, 1.15, 0.94), Color(0.18, 0.15, 0.14))
	k.col_cyl(Vector3.ZERO, 1.05, 1.4)


## 晾衣（皮）架
static func drying(k: TownKit, _o: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 1.1, 0, 0.35), Vector3(s * 1.1, 1.7, 0), 0.07, 0.07)
		k.beam(Vector3(s * 1.1, 0, -0.35), Vector3(s * 1.1, 1.7, 0), 0.07, 0.07)
	k.beam(Vector3(-1.2, 1.66, 0), Vector3(1.2, 1.66, 0), 0.06, 0.06)
	for i in 4:
		var x := -0.8 + i * 0.52
		k.box(L.CLOTH, Vector3(x - 0.18, 0.95 + 0.12 * (i % 2), -0.02), Vector3(x + 0.18, 1.66, 0.02), [Color(0.72, 0.52, 0.36), Color(0.9, 0.84, 0.72), Color(0.58, 0.40, 0.30), Color(0.62, 0.66, 0.74)][i])


## 插在地上的旗桿
static func flagpole(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 6.0)
	k.cyl(L.WOOD, Vector3.ZERO, 0.09, 0.06, h, 6, TownKit.DARK)
	k.col_cyl(Vector3.ZERO, 0.15, 2.0)
	_finial(k, Vector3(0, h - 0.3, 0), true)


static func signpost(k: TownKit, _o: Dictionary) -> void:
	k.beam(Vector3.ZERO, Vector3(0, 2.5, 0), 0.14, 0.14)
	k.box(L.WOOD, Vector3(-0.1, 1.95, 0.07), Vector3(1.1, 2.25, 0.13), Color(0.92, 0.82, 0.70), 0)
	k.box(L.WOOD, Vector3(-1.0, 1.55, 0.07), Vector3(0.1, 1.83, 0.13), Color(0.86, 0.76, 0.66), 0)
	k.col_cyl(Vector3.ZERO, 0.15, 2.5)


# ---------------------------------------------------------------------------
# 田地與牲畜
# ---------------------------------------------------------------------------
## 一塊田：w × d，作物一排排沿 x；crop 0 菜、1 麥、2 豆架、−1 剛犁好；格局檔另外把地面畫成田
static func field(k: TownKit, o: Dictionary) -> void:
	var w: float = o["w"]
	var d: float = o["d"]
	var crop: int = o.get("crop", 0)
	if crop < 0:
		return
	var step: float = [0.8, 0.55, 1.6][crop]
	var n := int((d - 0.4) / step)
	for i in n:
		var z := (i - (n - 1) * 0.5) * step
		var tint := Color.WHITE * k.rng.randf_range(0.86, 1.0)
		var off := k.rng.randf() * 4.0
		var m := maxi(ceili(w / 4.0), 1)
		for j in m:
			var x0 := lerpf(-w * 0.5 + 0.2, w * 0.5 - 0.2, float(j) / m)
			var x1 := lerpf(-w * 0.5 + 0.2, w * 0.5 - 0.2, float(j + 1) / m)
			k.crop_row(crop, Vector3(x0, _ground(o, x0, z), z), Vector3(x1, _ground(o, x1, z), z), off + x0, tint)


## 田在有起伏的地上：格局建造時會塞一個查地面高度的函式
static func _ground(o: Dictionary, x: float, z: float) -> float:
	return o["ground"].call(x, z) if o.has("ground") else 0.0


## 低模牲畜（站著的）：kind = sheep／pig／goat／chicken
static func animal(k: TownKit, o: Dictionary) -> void:
	var kind: String = o.get("kind", "sheep")
	var dark := Color(0.34, 0.30, 0.28)
	match kind:
		"chicken":
			var c: Color = Color(0.72, 0.40, 0.24) if k.rng.randf() < 0.6 else Color(0.95, 0.92, 0.86)
			k.blob(L.CLOTH, Vector3(0, 0.26, 0), Vector3(0.12, 0.13, 0.19), c, 7, 5)
			k.blob(L.CLOTH, Vector3(0, 0.42, 0.16), Vector3(0.06, 0.09, 0.06), c, 6, 4)
			k.box(L.CLOTH, Vector3(-0.015, 0.48, 0.12), Vector3(0.015, 0.55, 0.22), Color(0.82, 0.18, 0.14))
			k.box(L.CLOTH, Vector3(-0.03, 0.30, -0.26), Vector3(0.03, 0.46, -0.14), c * 0.7)
			for s: float in [-1.0, 1.0]:
				k.box(L.WOOD, Vector3(s * 0.05 - 0.012, 0, -0.012), Vector3(s * 0.05 + 0.012, 0.16, 0.012), Color(0.9, 0.7, 0.3))
			return
		"sheep":
			k.blob(L.CLOTH, Vector3(0, 0.68, 0), Vector3(0.31, 0.32, 0.52), Color(0.96, 0.93, 0.86), 9, 6)
			k.blob(L.CLOTH, Vector3(0, 0.90, 0.40), Vector3(0.19, 0.19, 0.20), Color(0.98, 0.95, 0.88), 7, 5)
			k.blob(L.CLOTH, Vector3(0, 0.86, 0.60), Vector3(0.10, 0.12, 0.17), dark, 7, 5)
		"pig":
			k.blob(L.CLOTH, Vector3(0, 0.50, 0), Vector3(0.28, 0.28, 0.55), Color(0.93, 0.68, 0.60), 9, 6)
			k.blob(L.CLOTH, Vector3(0, 0.50, 0.58), Vector3(0.17, 0.18, 0.21), Color(0.93, 0.68, 0.60), 7, 5)
			k.box(L.CLOTH, Vector3(-0.07, 0.40, 0.74), Vector3(0.07, 0.52, 0.84), Color(0.82, 0.52, 0.48))
			dark = Color(0.80, 0.56, 0.50)
		"goat":
			var c := Color(0.60, 0.44, 0.34) if k.rng.randf() < 0.5 else Color(0.90, 0.86, 0.78)
			k.blob(L.CLOTH, Vector3(0, 0.70, 0), Vector3(0.20, 0.23, 0.48), c, 8, 5)
			k.beam(Vector3(0, 0.80, 0.36), Vector3(0, 1.10, 0.58), 0.15, 0.17, c, L.CLOTH)
			k.blob(L.CLOTH, Vector3(0, 1.12, 0.66), Vector3(0.09, 0.10, 0.18), c, 7, 5)
			for s: float in [-1.0, 1.0]:
				k.beam(Vector3(s * 0.05, 1.20, 0.58), Vector3(s * 0.10, 1.42, 0.42), 0.04, 0.04, Color(0.5, 0.46, 0.42))
	for x: float in [-0.15, 0.15]:
		for z: float in [-0.32, 0.32]:
			k.box(L.CLOTH, Vector3(x - 0.045, 0, z - 0.045), Vector3(x + 0.045, 0.5, z + 0.045), dark, -1, "-y")
	k.col_box(Vector3(-0.25, 0, -0.5), Vector3(0.25, 1.0, 0.6))


## 圍籬一段（沿 x，長 ln）：kind = rail 橫欄、wattle 編籬、pale 木樁、stone 矮石牆、yard 高的院牆
static func fence(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var hl := ln * 0.5
	var y0: float = o.get("ya", 0.0)       # 兩端的地面高度
	var y1: float = o.get("yb", 0.0)
	var h := 1.15
	match o.get("kind", "rail"):
		"stone":
			h = 0.85
			_seg_box(k, L.RUBBLE, hl, y0, y1, -0.4, h, 0.32, STONE)
		"yard":
			h = 2.3
			_seg_box(k, L.RUBBLE, hl, y0, y1, -0.6, h, 0.26, STONE)
			_seg_box(k, L.SHAKE, hl, y0, y1, h, h + 0.16, 0.42, Color.WHITE)
		"wattle":
			_seg_box(k, L.PLANK, hl, y0, y1, 0.02, 0.92, 0.045, Color(0.96, 0.82, 0.66))
			for y: float in [0.25, 0.55, 0.88]:
				k.beam(Vector3(-hl, y0 + y, 0), Vector3(hl, y1 + y, 0), 0.16, 0.10, Color(0.88, 0.76, 0.62))
			_posts(k, hl, y0, y1, 0.75, 1.15, 0.055)
		"pale":
			for y: float in [0.35, 0.85]:
				k.beam(Vector3(-hl, y0 + y, 0), Vector3(hl, y1 + y, 0), 0.07, 0.10)
			var n := maxi(int(ln / 0.3), 1)
			for i in n:
				var t := (i + 0.5) / n
				var p := Vector3(lerpf(-hl, hl, t), lerpf(y0, y1, t), 0.06)
				k.box(L.WOOD, p + Vector3(-0.08, -0.1, -0.025), p + Vector3(0.08, 1.05 + k.rng.randf() * 0.18, 0.025), Color(0.86, 0.78, 0.70) * k.rng.randf_range(0.8, 1.0), 1, "-y")
		_:
			for y: float in [0.45, 0.92]:
				k.beam(Vector3(-hl, y0 + y, 0), Vector3(hl, y1 + y, 0), 0.08, 0.13, Color(0.82, 0.74, 0.68))
			_posts(k, hl, y0, y1, 2.0, 1.2, 0.09)
	var lo := minf(y0, y1)
	k.col_box(Vector3(-hl, lo - 0.3, -0.15), Vector3(hl, maxf(y0, y1) + maxf(h, 1.4), 0.15))


static func _posts(k: TownKit, hl: float, y0: float, y1: float, step: float, h: float, r: float) -> void:
	var n := maxi(roundi(hl * 2.0 / step), 1)
	for i in n + 1:
		var t := float(i) / n
		var p := Vector3(lerpf(-hl, hl, t), lerpf(y0, y1, t), 0)
		k.box(L.WOOD, p + Vector3(-r, -0.3, -r), p + Vector3(r, h + k.rng.randf() * 0.1, r), TownKit.DARK, 1, "-y")


## 跟著兩端高度傾斜的長條
static func _seg_box(k: TownKit, layer: int, hl: float, y0: float, y1: float, a: float, b: float, r: float, tint: Color) -> void:
	k.push(Transform3D(Basis(Vector3(1, (y1 - y0) / (hl * 2.0), 0), Vector3.UP, Vector3.BACK), Vector3(0, (y0 + y1) * 0.5, 0)))
	k.box(layer, Vector3(-hl, a, -r), Vector3(hl, b, r), tint, -1, "-y")
	k.pop()
