class_name TownPartsT
extends RefCounted
## 北方蠻族四群共用的零件：部落旗、原木柵、瞭望台、帳篷、布棚、篷車、岩壁、駱駝……
## 各群自己的零件在 town_parts_n.gd（蒼原遊牧）、_o（赤日綠洲）、_f（黑林鐵騎）、_m（裂海山嶺）；
## 那邊沒有的先找這裡（OWN），再沒有就沿用 A 國的（攤位、木箱、牲畜、練習假人…）。
## 旗色與圖騰看 k.tribe（TribeFlags 的一筆），所以同一座據點換部落只換旗。

const L := TownKit.L
const OWN := ["flag", "banner", "lookout", "stockade", "fence", "bonfire", "bench", "cauldron", "hide_frame", "ridge_tent", "square_tent", "awning", "wagon",
	"jars", "sacks", "rug", "rock", "peak", "cliff", "stairs", "camel", "log_gate", "shield_rack", "cairn", "ladder", "round_target"]
const LOG := Color(0.74, 0.62, 0.50)
const IRON := TownKit.IRON
const HIDE := Color(0.70, 0.56, 0.40)
const FELT := Color(0.86, 0.84, 0.80)


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	if id in OWN:
		Callable(TownPartsT, id).call(k, o)
	else:
		if id == "rack":
			o["tint"] = Color(1.0, 0.58, 0.34)
		TownPartsA.build(id, k, o)


static func pick(k: TownKit, list: Array) -> Variant:
	return list[k.rng.randi() % list.size()]


static func _t(k: TownKit, key: String) -> Color:
	return k.tribe.get(key, Color(0.5, 0.2, 0.15))


# ---------------------------------------------------------------------------
# 旗
# ---------------------------------------------------------------------------
## 掛著的一片布：左上角 p，寬 w、高 h，兩面都畫；上下包邊、中間圖騰。right = 圖的右邊，tails = 下緣剪成幾個尖角
static func cloth(k: TownKit, p: Vector3, w: float, h: float, right := Vector3.RIGHT, tails := 0) -> void:
	var base := _t(k, "base")
	var edge := _t(k, "edge")
	var n := right.cross(Vector3.UP).normalized()
	for s: float in [-1.0, 1.0]:
		var q := p + n * 0.012 * s
		var dn := Vector3(0, -1, 0)
		k.quad(L.CLOTH, [q, q + right * w, q + right * w + dn * h, q + dn * h], n * s, [Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)], base)
		for y: float in [0.0, h - 0.14]:
			var e := q + n * 0.01 * s + dn * y
			k.quad(L.CLOTH, [e, e + right * w, e + right * w + dn * 0.14, e + dn * 0.14], n * s, [Vector2(0, 0), Vector2(w, 0), Vector2(w, 0.14), Vector2(0, 0.14)], edge)
		for i in tails:
			var a := q + dn * h + right * (w * i / tails)
			k.tri(L.CLOTH, a, a + right * (w / tails), a + right * (w * 0.5 / tails) + dn * 0.42, n * s, Vector2.ZERO, Vector2(w / tails, 0), Vector2(w * 0.5 / tails, 0.42), edge if i % 2 == 0 else base)
		k.emblem(q + n * 0.022 * s + right * w * 0.5 + dn * minf(h * 0.5, w * 0.85), right * s, minf(w, h) * 1.22, _t(k, "ink"))


## 部落大旗：高桿上一面飄著的旗，三段折出風吹的弧度
static func flag(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 7.0)
	var s: float = o.get("s", 1.0)
	if not o.get("bare", false):
		k.cyl(L.RUBBLE, Vector3(0, -0.2, 0), 0.42, 0.30, 0.45, 7)
		k.col_cyl(Vector3.ZERO, 0.25, 2.0)
	k.cyl(L.WOOD, Vector3.ZERO, 0.09, 0.055, h, 6, LOG)
	k.blob(L.GOLD, Vector3(0, h + 0.08, 0), Vector3(0.12, 0.17, 0.12), Color.WHITE, 6, 4)
	var w := 2.3 * s
	var hh := 1.5 * s
	var top := h - 0.15
	var at := func(t: float) -> Vector3: return Vector3(0.05 + w * t, -0.10 * t * s, sin(t * 4.2) * 0.20 * s)
	const N := 5
	for i in N:
		var a: Vector3 = at.call(float(i) / N)
		var b: Vector3 = at.call(float(i + 1) / N)
		var n := (b - a).cross(Vector3.UP).normalized()
		for d: float in [-1.0, 1.0]:
			var up := Vector3(0, top, 0) + n * 0.01 * d
			var dn := up - Vector3(0, hh, 0)
			var c := _t(k, "edge") if i == N - 1 else _t(k, "base")
			k.quad(L.CLOTH, [a + up, b + up, b + dn, a + dn], n * d, [Vector2(a.x, 0), Vector2(b.x, 0), Vector2(b.x, hh), Vector2(a.x, hh)], c * (0.92 if i % 2 == 0 else 1.0))
	var m: Vector3 = at.call(0.40)
	var r: Vector3 = ((at.call(0.6) as Vector3) - (at.call(0.2) as Vector3)).normalized()
	for d: float in [-1.0, 1.0]:
		k.emblem(m + Vector3(0, top - hh * 0.5, 0) + r.cross(Vector3.UP).normalized() * 0.055 * d, r * d, hh * 1.25, _t(k, "ink"))


## 直掛的部落長旗：橫桿上垂下來，下緣三個尖角
static func banner(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 5.0)
	k.cyl(L.WOOD, Vector3(0, -0.3, 0), 0.09, 0.06, h + 0.3, 6, LOG)
	k.blob(L.GOLD, Vector3(0, h + 0.05, 0), Vector3(0.10, 0.15, 0.10), Color.WHITE, 6, 4)
	k.beam(Vector3(-0.62, h - 0.3, 0.09), Vector3(0.62, h - 0.3, 0.09), 0.07, 0.07, LOG)
	cloth(k, Vector3(-0.52, h - 0.34, 0.12), 1.04, 1.9, Vector3.RIGHT, 3)
	k.col_cyl(Vector3.ZERO, 0.2, 2.0)


# ---------------------------------------------------------------------------
# 原木
# ---------------------------------------------------------------------------
## 原木柵（城牆欄用 "stockade" 或 fence 的 "stake"）：外側一排尖樁，內側兩道橫木與斜撐
static func stockade(k: TownKit, o: Dictionary) -> void:
	var hl: float = o["ln"] * 0.5
	var h: float = o.get("h", 3.4)
	TownPartsD._stakes(k, -hl, hl, 0.0, -0.4, -0.4, h + 0.4, 0.17)
	for y: float in [h * 0.36, h * 0.74]:
		k.beam(Vector3(-hl, y, 0.24), Vector3(hl, y, 0.24), 0.12, 0.17, LOG * 0.9)
	var n := maxi(roundi(hl * 2.0 / 3.4), 1)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * hl * 2.0 / n
		k.beam(Vector3(x, 0, 1.35), Vector3(x, h * 0.72, 0.25), 0.15, 0.15, LOG * 0.86)
	k.col_box(Vector3(-hl, -0.5, -0.25), Vector3(hl, h + 0.4, 0.35))


## 圍籬：stake 高木柵（跟著地面起伏）、invisible 只擋人不畫（深水邊、地圖外緣），其他沿用 A 國
static func fence(k: TownKit, o: Dictionary) -> void:
	var hl: float = o["ln"] * 0.5
	var ya: float = o.get("ya", 0.0)
	var yb: float = o.get("yb", 0.0)
	match o.get("kind", ""):
		"stake":
			TownPartsD._stakes(k, -hl, hl, 0.0, ya - 0.3, yb - 0.3, 2.3, 0.15)
			k.beam(Vector3(-hl, ya + 1.3, 0.2), Vector3(hl, yb + 1.3, 0.2), 0.09, 0.14, LOG * 0.8)
			k.col_box(Vector3(-hl, minf(ya, yb) - 0.3, -0.2), Vector3(hl, maxf(ya, yb) + 2.2, 0.25))
		"invisible":
			k.col_box(Vector3(-hl, minf(ya, yb) - 2.0, -0.2), Vector3(hl, maxf(ya, yb) + 5.0, 0.2))
		_:
			TownPartsA.fence(k, o)


## 四腳木瞭望台：w 台面半寬、h 台面高；roof "shake"／"felt"／""；+Z 那面有梯子
static func lookout(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 1.35)
	var h: float = o.get("h", 5.6)
	var e := w + 0.75
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.beam(Vector3(x * e, -0.4, z * e), Vector3(x * w, h, z * w), 0.24, 0.24, LOG)
			k.col_cyl(Vector3(x * (e - 0.15), 0, z * (e - 0.15)), 0.22, 2.4)
			if o.get("roof", "shake") != "":
				k.box(L.WOOD, Vector3(x * w - 0.09, h, z * w - 0.09), Vector3(x * w + 0.09, h + 2.2, z * w + 0.09), LOG, 1)
	for i in 4:
		k.push_at(Vector3.ZERO, i * 90.0)
		for q: Array in [[0.32, 0.62], [0.62, 0.32]]:
			var a := lerpf(e, w, q[0])
			var b := lerpf(e, w, q[1])
			k.beam(Vector3(-a, h * q[0], a), Vector3(b, h * q[1], b), 0.10, 0.10, LOG * 0.86)
		var m := lerpf(e, w, 0.62)
		k.beam(Vector3(-m, h * 0.62, m), Vector3(m, h * 0.62, m), 0.13, 0.15, LOG * 0.9)
		if i != 0:
			k.box(L.PLANK, Vector3(-w - 0.25, h + 0.1, w + 0.12), Vector3(w + 0.25, h + 0.95, w + 0.2), LOG)
		k.box(L.WOOD, Vector3(-w - 0.25, h + 0.92, w + 0.08), Vector3(w + 0.25, h + 1.05, w + 0.24), LOG, 0)
		k.pop()
	k.box(L.PLANK, Vector3(-w - 0.3, h - 0.02, -w - 0.3), Vector3(w + 0.3, h + 0.12, w + 0.3), LOG)
	match o.get("roof", "shake"):
		"shake":
			k.hip(L.SHAKE, w * 2.0 + 1.3, w * 2.0 + 1.3, h + 2.2, w * 0.95, 0.0, Color(0.8, 0.76, 0.72))
		"felt":
			k.hip(L.FELT, w * 2.0 + 1.1, w * 2.0 + 1.1, h + 2.2, w * 0.8, 0.0, FELT)
	ladder(k, {"h": h, "run": e - w + 0.35, "z": w + 0.3})


## 靠著的木梯：從 (z + run, 0) 斜靠到 (z, h)
static func ladder(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 3.0)
	var run: float = o.get("run", 0.8)
	var z: float = o.get("z", 0.0)
	for s: float in [-0.3, 0.3]:
		k.beam(Vector3(s, 0, z + run), Vector3(s, h + 0.5, z - run * 0.5 / h), 0.09, 0.09, LOG)
	var n := int(h / 0.38)
	for i in n:
		var t := (i + 0.7) / n
		k.beam(Vector3(-0.32, h * t, z + run * (1.0 - t)), Vector3(0.32, h * t, z + run * (1.0 - t)), 0.06, 0.06, LOG * 1.1)
	k.col_box(Vector3(-0.35, 0, z), Vector3(0.35, h, z + run * 0.7))


## 木寨門：兩根粗柱、橫樑、垂著的布條與圖騰。w 門寬、h 橫樑高；doors 兩扇開著的柵門
static func log_gate(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 5.4)
	var h: float = o.get("h", 4.4)
	for s: float in [-1.0, 1.0]:
		var x := s * (w * 0.5 + 0.3)
		k.push_at(Vector3(x, -0.4, 0))
		TownPartsD._log_up(k, 0.32, h + 1.1, LOG)
		k.pop()
		k.col_cyl(Vector3(x, 0, 0), 0.36, h)
		k.beam(Vector3(x - s * 0.1, h - 1.1, 0), Vector3(x - s * 1.2, h - 0.1, 0), 0.18, 0.18, LOG * 0.9)
		k.beam(Vector3(x, h * 0.5, 0.2), Vector3(x + s * 0.5, -0.1, 1.5), 0.17, 0.17, LOG * 0.86)
	k.beam(Vector3(-w * 0.5 - 1.0, h, 0), Vector3(w * 0.5 + 1.0, h, 0), 0.30, 0.32, LOG)
	k.beam(Vector3(-w * 0.5 - 0.6, h + 0.55, 0), Vector3(w * 0.5 + 0.6, h + 0.55, 0), 0.16, 0.18, LOG * 0.9)
	var n := maxi(roundi(w / 0.95), 2)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * w / n
		var mid := i == n / 2 and n % 2 == 1
		if mid:
			cloth(k, Vector3(x - 0.42, h - 0.12, 0.19), 0.84, 1.25, Vector3.RIGHT, 1)
		else:
			for d: float in [-1.0, 1.0]:
				var c := _t(k, "edge") if i % 2 == 0 else _t(k, "base")
				k.quad(L.CLOTH, [Vector3(x - 0.26, h - 0.14, 0.18 + d * 0.01), Vector3(x + 0.26, h - 0.14, 0.18 + d * 0.01), Vector3(x + 0.22, h - 0.8, 0.22 + d * 0.01), Vector3(x - 0.22, h - 0.8, 0.22 + d * 0.01)],
					Vector3(0, 0, d), [Vector2(0, 0), Vector2(0.5, 0), Vector2(0.5, 0.6), Vector2(0, 0.6)], c)
	if o.get("doors", true):
		for s: float in [-1.0, 1.0]:
			k.push_at(Vector3(s * w * 0.5, 0, 0.1), s * 80.0)
			TownPartsD._stakes(k, minf(0.0, -s * w * 0.46), maxf(0.0, -s * w * 0.46), 0.0, 0.1, 0.1, h - 1.6, 0.13)
			for y: float in [0.6, h - 2.1]:
				k.beam(Vector3(0, y, 0.15), Vector3(-s * w * 0.46, y, 0.15), 0.1, 0.16, LOG * 0.85)
			k.col_box(Vector3(minf(0.0, -s * w * 0.46), 0, -0.15), Vector3(maxf(0.0, -s * w * 0.46), h - 1.5, 0.2))
			k.pop()


# ---------------------------------------------------------------------------
# 營地
# ---------------------------------------------------------------------------
static func bonfire(k: TownKit, o: Dictionary) -> void:
	TownPartsC.bonfire(k, o)


static func bench(k: TownKit, o: Dictionary) -> void:
	TownPartsC.bench(k, o)


## 三腳架吊著的大鍋與小火
static func cauldron(k: TownKit, _o: Dictionary) -> void:
	for i in 3:
		var a := TAU * i / 3.0
		k.beam(Vector3(sin(a) * 0.85, 0, cos(a) * 0.85), Vector3(-sin(a) * 0.06, 2.05, -cos(a) * 0.06), 0.07, 0.07, LOG)
	k.beam(Vector3(0, 1.95, 0), Vector3(0, 1.05, 0), 0.03, 0.03, IRON, L.ROCK)
	k.cyl(L.ROCK, Vector3(0, 0.52, 0), 0.24, 0.40, 0.26, 10, IRON, false)
	k.cyl(L.ROCK, Vector3(0, 0.78, 0), 0.40, 0.36, 0.26, 10, IRON * 1.1)
	k.cyl(L.SOIL, Vector3(0, 1.02, 0), 0.33, 0.33, 0.025, 10, Color(0.86, 0.66, 0.42))
	for i in 7:
		var a := TAU * i / 7.0
		k.blob(L.ROCK, Vector3(sin(a) * 0.52, 0.06, cos(a) * 0.52), Vector3(0.15, 0.13, 0.15), Color(0.74, 0.72, 0.70), 6, 3)
	k.col_cyl(Vector3.ZERO, 0.6, 1.2)
	var f := TownFx.fire(0.4, false)
	f.position = k.xf * Vector3(0, 0.12, 0)
	k.extra.append(f)


## 撐開獸皮的木框（正面 +Z）
static func hide_frame(k: TownKit, o: Dictionary) -> void:
	var w := 0.62
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * w, 0, 0.12), Vector3(s * w, 2.05, -0.1), 0.08, 0.08, LOG)
		k.beam(Vector3(s * w, 0, -0.85), Vector3(s * w, 1.6, -0.08), 0.07, 0.07, LOG * 0.9)
	for y: float in [0.35, 1.92]:
		k.beam(Vector3(-w - 0.12, y, 0.10 - y * 0.1), Vector3(w + 0.12, y, 0.10 - y * 0.1), 0.07, 0.07, LOG)
	k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-6)), Vector3(0, 1.13, 0.0)))
	for d: float in [-1.0, 1.0]:
		k.decor("hide", Vector3.ZERO, Vector3(d, 0, 0), 1.22, [Color.WHITE, Color(0.72, 0.66, 0.62), Color(1.0, 0.9, 0.74)][k.rng.randi() % 3])
	k.pop()
	k.col_box(Vector3(-w, 0, -0.7), Vector3(w, 1.8, 0.2))


## 人字小帳：兩片獸皮或布，脊沿 z，開口朝 +Z。c = 布色
static func ridge_tent(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 3.4)
	var d: float = o.get("d", 3.8)
	var h: float = o.get("h", 2.4)
	var c: Color = o.get("c", HIDE) * k.rng.randf_range(0.85, 1.05)
	var hw := w * 0.5
	var hd := d * 0.5
	for s: float in [-1.0, 1.0]:
		k.slab(L.FELT, Vector3(s * hw, -0.05, hd), Vector3(s * hw, -0.05, -hd), Vector3(0, h, -hd), Vector3(0, h, hd), 0.05, c, L.FELT)
		# 補丁與縫線
		k.push(Transform3D(Basis(Vector3(0, 0, -s), Vector3(-s * hw, h, 0).normalized(), Vector3(s * h, hw, 0).normalized()), Vector3(s * hw * 0.5, h * 0.5, k.rng.randf_range(-0.6, 0.6))))
		k.box(L.CLOTH, Vector3(-0.35, -0.3, 0.0), Vector3(0.35, 0.3, 0.02), c * 0.8, -1, "-z")
		k.pop()
		k.beam(Vector3(s * 0.14, h + 0.45, hd - 0.05), Vector3(-s * hw - s * 0.05, -0.1, hd - 0.05), 0.09, 0.09, LOG)
		k.beam(Vector3(s * 0.14, h + 0.45, -hd + 0.05), Vector3(-s * hw - s * 0.05, -0.1, -hd + 0.05), 0.09, 0.09, LOG)
		for z: float in [-hd + 0.4, 0.0, hd - 0.4]:
			k.beam(Vector3(s * hw * 0.98, 0.05, z), Vector3(s * (hw + 0.55), -0.05, z), 0.03, 0.03, Color(0.8, 0.74, 0.6))
	k.tri(L.FELT, Vector3(-hw, 0, -hd), Vector3(hw, 0, -hd), Vector3(0, h, -hd), Vector3(0, 0, -1), Vector2(-hw, 0), Vector2(hw, 0), Vector2(0, -h), c * 0.8)
	# 正面：兩片掀開的門簾，裡面暗
	k.tri(L.FELT, Vector3(-hw + 0.1, 0, hd - 0.5), Vector3(hw - 0.1, 0, hd - 0.5), Vector3(0, h - 0.1, hd - 0.5), Vector3.BACK, Vector2(-hw, 0), Vector2(hw, 0), Vector2(0, -h), c * 0.22)
	for s: float in [-1.0, 1.0]:
		k.tri(L.FELT, Vector3(s * hw, 0, hd), Vector3(s * 0.45, 0, hd + 0.12), Vector3(0, h, hd), Vector3.BACK, Vector2(0, 0), Vector2(1.2, 0), Vector2(0.6, -h), c * 0.92)
	k.box(L.FELT, Vector3(-0.42, 0.0, hd - 0.4), Vector3(0.42, 0.04, hd + 0.7), Color(0.62, 0.42, 0.30))
	k.col_hull(PackedVector3Array([Vector3(-hw, 0, -hd), Vector3(hw, 0, -hd), Vector3(-hw, 0, hd), Vector3(hw, 0, hd), Vector3(0, h, -hd), Vector3(0, h, hd)]))


## 方形大帳（赤日綠洲）：直牆、四坡布頂、垂邊與花紋帶；正面撐起門簾。c 布色、trim 垂邊
static func square_tent(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 6.0)
	var d: float = o.get("d", 5.0)
	var h: float = o.get("h", 2.3)
	var c: Color = o.get("c", Color(0.86, 0.78, 0.64))
	var trim: Color = o.get("trim", Color(0.60, 0.22, 0.15))
	var hw := w * 0.5
	var hd := d * 0.5
	# 牆：布是直條相間的
	for side in 4:
		var fw := w if side % 2 == 0 else d
		k.push_at(Vector3.ZERO, side * 90.0)
		k.push_at(Vector3(0, 0, hd if side % 2 == 0 else hw))
		var n := maxi(roundi(fw / 0.8), 3)
		for i in n:
			var x0 := (i - n * 0.5) * fw / n
			var x1 := x0 + fw / n
			if side == 0 and i >= n / 2 - 1 and i <= n / 2 + (0 if n % 2 == 0 else 1):
				continue
			k.quad(L.CLOTH, [Vector3(x0, -0.1, 0.12), Vector3(x1, -0.1, 0.12), Vector3(x1, h, 0), Vector3(x0, h, 0)], Vector3(0, 0.05, 1), [Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, -h), Vector2(x0, -h)], c if i % 2 == 0 else c.lerp(trim, 0.28))
		k.pop()
		k.pop()
	k.box(L.CLOTH, Vector3(-hw + 0.3, 0, hd - 0.9), Vector3(hw - 0.3, h, hd - 0.85), Color(0.17, 0.12, 0.10))
	k.box(L.CLOTH, Vector3(-1.1, 0.0, hd - 0.7), Vector3(1.1, 0.03, hd + 1.3), trim * 0.9)
	k.decor("rug", Vector3(0, 0.05, hd + 0.35), Vector3.RIGHT, 1.1, Color.WHITE, Vector3.FORWARD)
	var rise: float = o.get("rise", minf(w, d) * 0.36)
	var r := maxf(w - d, 0.3)
	k.hip(L.CLOTH, w + 0.7, d + 0.7, h, rise, r, c)
	for side in 4:
		var fw := (w if side % 2 == 0 else d) + 0.7
		k.push_at(Vector3(0, h, 0), side * 90.0)
		k.push_at(Vector3(0, 0, (hd if side % 2 == 0 else hw) + 0.36))
		k.box(L.CLOTH, Vector3(-fw * 0.5, -0.2, -0.02), Vector3(fw * 0.5, 0.02, 0.02), trim)
		var n := maxi(roundi(fw / 0.55), 2)
		for i in n:
			var x := (i - n * 0.5) * fw / n
			for q: float in [-1.0, 1.0]:
				k.tri(L.CLOTH, Vector3(x, -0.19, q * 0.02), Vector3(x + fw / n, -0.19, q * 0.02), Vector3(x + fw * 0.5 / n, -0.5, q * 0.02), Vector3(0, 0, q), Vector2(0, 0), Vector2(0.5, 0), Vector2(0.25, 0.3), trim if i % 2 == 0 else Color(0.80, 0.62, 0.30))
		k.pop()
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.blob(L.GOLD, Vector3(s * r * 0.5, h + rise + 0.12, 0), Vector3(0.12, 0.2, 0.12), Color.WHITE, 6, 4)
		k.beam(Vector3(s * 1.15, 0, hd + 1.5), Vector3(s * 1.15, h + 0.05, hd + 1.5), 0.08, 0.08, LOG)
		k.col_cyl(Vector3(s * 1.15, 0, hd + 1.5), 0.1, h)
		for z: float in [-1.0, 1.0]:
			k.beam(Vector3(s * (hw + 0.35), h, z * (hd + 0.35)), Vector3(s * (hw + 1.6), -0.05, z * (hd + 1.2)), 0.03, 0.03, Color(0.86, 0.78, 0.6))
	k.slab(L.CLOTH, Vector3(-1.3, h, hd + 1.6), Vector3(1.3, h, hd + 1.6), Vector3(1.3, h + 0.15, hd + 0.2), Vector3(-1.3, h + 0.15, hd + 0.2), 0.04, trim, L.CLOTH)
	k.col_box(Vector3(-hw, 0, -hd), Vector3(hw, h + 0.6, hd))


## 四根柱撐起來的布棚，中間微垂；c 布色、goods = 底下擺地攤（地毯＋貨）
static func awning(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 4.2)
	var d: float = o.get("d", 3.2)
	var h: float = o.get("h", 2.7)
	var c: Color = o.get("c", Color(0.84, 0.74, 0.58))
	var lay: int = o.get("layer", L.CLOTH)
	var hw := w * 0.5
	var hd := d * 0.5
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.box(L.WOOD, Vector3(x * hw - 0.06, -0.2, z * hd - 0.06), Vector3(x * hw + 0.06, h - (0.35 if z > 0.0 else 0.0), z * hd + 0.06), LOG, 1)
			k.col_cyl(Vector3(x * hw, 0, z * hd), 0.12, h)
			k.beam(Vector3(x * hw, h - (0.38 if z > 0.0 else 0.03), z * hd), Vector3(x * (hw + 0.8), -0.05, z * (hd + 0.6)), 0.03, 0.03, Color(0.86, 0.78, 0.6))
	var x1 := hw + 0.15
	const N := 4
	for i in N:
		var za := lerpf(-hd - 0.15, hd + 0.15, float(i) / N)
		var zb := lerpf(-hd - 0.15, hd + 0.15, float(i + 1) / N)
		var ya := h - 0.35 * float(i) / N - 0.30 * sin(PI * i / N)
		var yb := h - 0.35 * float(i + 1) / N - 0.30 * sin(PI * (i + 1) / N)
		k.slab(lay, Vector3(-x1, yb, zb), Vector3(x1, yb, zb), Vector3(x1, ya, za), Vector3(-x1, ya, za), 0.035, c, lay)
	k.box(L.CLOTH, Vector3(-x1, h - 0.62, hd + 0.14), Vector3(x1, h - 0.34, hd + 0.17), c * 0.76)
	if o.get("goods", false):
		k.box(L.FELT, Vector3(-hw + 0.3, 0.0, -hd + 0.3), Vector3(hw - 0.3, 0.035, hd - 0.1), Color(0.56, 0.24, 0.18), -1, "-y")
		k.push_at(Vector3(-hw * 0.45, 0, 0))
		jars(k, {"n": 4})
		k.pop()
		k.push_at(Vector3(hw * 0.45, 0, -0.1))
		sacks(k, {"n": 3})
		k.pop()
		k.col_box(Vector3(-hw + 0.3, 0, -hd + 0.4), Vector3(hw - 0.3, 0.8, hd * 0.4))


## 篷車：彎木架起來的布篷，車身沿 x、車轅朝 +x
static func wagon(k: TownKit, o: Dictionary) -> void:
	var c: Color = o.get("c", FELT)
	k.box(L.PLANK, Vector3(-1.7, 0.75, -0.8), Vector3(1.7, 0.87, 0.8), LOG)
	for s: float in [-1.0, 1.0]:
		k.box(L.PLANK, Vector3(-1.7, 0.85, s * 0.8 - 0.05), Vector3(1.7, 1.35, s * 0.8 + 0.05), LOG * 1.05)
		k.beam(Vector3(1.6, 0.8, s * 0.5), Vector3(3.7, 0.28, s * 0.42), 0.10, 0.10, LOG)
		for x: float in [-1.05, 1.05]:
			k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 0.62, s * 0.98)))
			for i in 12:
				var a := TAU * i / 12
				var b := TAU * (i + 1) / 12
				k.beam(Vector3(sin(a), 0, cos(a)) * 0.58, Vector3(sin(b), 0, cos(b)) * 0.58, 0.11, 0.11, LOG * 0.8)
				if i < 4:
					k.beam(Vector3(sin(a * 1.5), 0, cos(a * 1.5)) * 0.56, Vector3(sin(a * 1.5), 0, cos(a * 1.5)) * -0.56, 0.06, 0.06, LOG)
			k.cyl(L.WOOD, Vector3(0, -0.14, 0), 0.13, 0.13, 0.28, 7, LOG)
			k.pop()
	const SEG := 7
	var arc := func(i: int) -> Vector2:
		var a := PI * i / SEG
		return Vector2(-cos(a) * 0.90, 1.35 + pow(sin(a), 0.8) * 1.15)
	for i in SEG:
		var a: Vector2 = arc.call(i)
		var b: Vector2 = arc.call(i + 1)
		var n := Vector3(0, b.x - a.x, a.y - b.y)
		k.quad(L.FELT, [Vector3(-1.75, a.y, a.x), Vector3(1.75, a.y, a.x), Vector3(1.75, b.y, b.x), Vector3(-1.75, b.y, b.x)], n, [Vector2(-1.75, i * 0.4), Vector2(1.75, i * 0.4), Vector2(1.75, i * 0.4 + 0.4), Vector2(-1.75, i * 0.4 + 0.4)], c)
		for x: float in [-1.72, 0.0, 1.72]:
			k.beam(Vector3(x, a.y + 0.02, a.x * 1.02), Vector3(x, b.y + 0.02, b.x * 1.02), 0.08, 0.08, LOG)
		for s: float in [-1.0, 1.0]:
			k.tri(L.FELT, Vector3(s * 1.6, a.y, a.x), Vector3(s * 1.6, b.y, b.x), Vector3(s * 1.6, 1.35, 0), Vector3(s, 0, 0), Vector2(a.x, -a.y), Vector2(b.x, -b.y), Vector2(0, -1.35), c * 0.34)
	k.col_box(Vector3(-1.8, 0, -1.05), Vector3(1.8, 2.4, 1.05))
	k.col_box(Vector3(1.8, 0, -0.5), Vector3(3.5, 0.8, 0.5))


## 陶甕：高高低低一堆
static func jars(k: TownKit, o: Dictionary) -> void:
	for i in int(o.get("n", 5)):
		var p := Vector3((i % 3) * 0.55 - 0.55 + k.rng.randf_range(-0.08, 0.08), 0, (i / 3) * 0.55 - 0.2 + k.rng.randf_range(-0.08, 0.08))
		var s := k.rng.randf_range(0.7, 1.15)
		var c: Color = [Color(0.74, 0.46, 0.30), Color(0.62, 0.38, 0.26), Color(0.82, 0.62, 0.42), Color(0.40, 0.46, 0.46)][k.rng.randi() % 4]
		k.cyl(L.CLOTH, p, 0.13 * s, 0.25 * s, 0.30 * s, 8, c, false)
		k.cyl(L.CLOTH, p + Vector3(0, 0.30 * s, 0), 0.25 * s, 0.12 * s, 0.26 * s, 8, c, false)
		k.cyl(L.CLOTH, p + Vector3(0, 0.56 * s, 0), 0.12 * s, 0.16 * s, 0.10 * s, 8, c * 1.1, false)
		k.cyl(L.CLOTH, p + Vector3(0, 0.60 * s, 0), 0.13 * s, 0.13 * s, 0.03 * s, 8, c * 0.3)
	k.col_box(Vector3(-0.8, 0, -0.45), Vector3(0.8, 0.8, 0.6))


static func sacks(k: TownKit, o: Dictionary) -> void:
	for i in int(o.get("n", 4)):
		var p := Vector3((i % 3) * 0.62 - 0.6, 0.24 + (0.4 if i >= 3 else 0.0), k.rng.randf_range(-0.1, 0.1))
		if i >= 3:
			p.x += 0.3
		var c := Color(0.80, 0.68, 0.50) * k.rng.randf_range(0.8, 1.0)
		k.blob(L.CLOTH, p, Vector3(0.34, 0.27, 0.30), c, 8, 5)
		k.blob(L.CLOTH, p + Vector3(0.0, 0.26, 0.05), Vector3(0.09, 0.10, 0.09), c * 0.8, 6, 3)
	k.col_box(Vector3(-0.9, 0, -0.35), Vector3(0.9, 0.7, 0.35))


## 鋪在地上的地毯；table = 上面放矮几與坐墊
static func rug(k: TownKit, o: Dictionary) -> void:
	k.decor("rug", Vector3(0, 0.0, 0), Vector3.RIGHT, o.get("s", 1.8), Color.WHITE, Vector3.FORWARD)
	if o.get("table", true):
		k.box(L.WOOD, Vector3(-0.65, 0.3, -0.32), Vector3(0.65, 0.38, 0.32), LOG * 1.1, 0)
		for x: float in [-0.55, 0.55]:
			k.box(L.WOOD, Vector3(x - 0.05, 0, -0.26), Vector3(x + 0.05, 0.3, 0.26), LOG, 1, "-y")
		k.cyl(L.GOLD, Vector3(0.1, 0.38, 0), 0.09, 0.12, 0.16, 7)
		k.cyl(L.CLOTH, Vector3(-0.3, 0.38, 0.06), 0.13, 0.17, 0.07, 8, Color(0.62, 0.36, 0.24))
		for p: Vector3 in [Vector3(0, 0.1, 0.72), Vector3(-1.05, 0.1, 0), Vector3(1.05, 0.1, 0)]:
			k.blob(L.CLOTH, p, Vector3(0.32, 0.12, 0.28), [Color(0.62, 0.22, 0.16), Color(0.30, 0.42, 0.50), Color(0.72, 0.54, 0.26)][k.rng.randi() % 3], 8, 4)
		k.col_box(Vector3(-0.65, 0, -0.32), Vector3(0.65, 0.5, 0.32))


## 掛盾牌與弓的木架
static func shield_rack(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 2.8)
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * w * 0.5, 0, 0.35), Vector3(s * w * 0.5, 1.75, 0), 0.08, 0.08, LOG)
		k.beam(Vector3(s * w * 0.5, 0, -0.35), Vector3(s * w * 0.5, 1.75, 0), 0.08, 0.08, LOG)
	k.beam(Vector3(-w * 0.5 - 0.15, 1.65, 0), Vector3(w * 0.5 + 0.15, 1.65, 0), 0.08, 0.08, LOG)
	var n := int(w / 0.75)
	for i in n:
		var x := (i + 0.5 - n * 0.5) * w / n
		k.decor("round_shield", Vector3(x, 1.18, 0.08), Vector3.RIGHT, 1.0)
		k.decor("round_shield", Vector3(x, 1.18, -0.08), Vector3.LEFT, 1.0, Color(0.6, 0.55, 0.5))
	k.col_box(Vector3(-w * 0.5, 0, -0.35), Vector3(w * 0.5, 1.7, 0.35))


static func round_target(k: TownKit, o: Dictionary) -> void:
	TownPartsA.target(k, o)


## 石堆與綵布：疊起來的石頭、中間一根長桿，拉繩掛著布條
static func cairn(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	for r in 4:
		var n := 9 - r * 2
		for i in n:
			var a := TAU * i / n + r * 0.4
			var rr := (1.5 - r * 0.40) * s
			k.blob(L.ROCK, Vector3(sin(a) * rr, 0.18 * s + r * 0.40 * s, cos(a) * rr), Vector3(0.48, 0.34, 0.44) * s * k.rng.randf_range(0.8, 1.15), Color(0.86, 0.83, 0.78) * k.rng.randf_range(0.82, 1.0), 6, 4)
	k.cyl(L.RUBBLE, Vector3(0, 0, 0), 1.35 * s, 0.4 * s, 1.5 * s, 9, Color(0.8, 0.78, 0.74))
	var h := 5.2 * s
	k.cyl(L.WOOD, Vector3(0, 1.0, 0), 0.10, 0.06, h - 1.0, 6, LOG)
	var cs := [_t(k, "base"), Color(0.82, 0.76, 0.62), _t(k, "edge"), Color(0.72, 0.52, 0.24), Color(0.56, 0.20, 0.16)]
	for i in 5:
		var a := TAU * i / 5.0 + 0.4
		var foot := Vector3(sin(a) * 4.2, 0, cos(a) * 4.2) * s
		k.beam(Vector3(0, h - 0.3, 0), foot, 0.03, 0.03, Color(0.8, 0.74, 0.6))
		for j in range(1, 9):
			var p := Vector3(0, h - 0.3, 0).lerp(foot, j / 9.5)
			var side := Vector3(cos(a), 0, -sin(a))
			var dir := foot.normalized()
			for d: float in [-1.0, 1.0]:
				k.quad(L.CLOTH, [p - dir * 0.13, p + dir * 0.13 - Vector3(0, 0.12, 0), p + dir * 0.13 - Vector3(0, 0.55, 0) + side * 0.06, p - dir * 0.13 - Vector3(0, 0.45, 0) + side * 0.06], side * d,
					[Vector2(0, 0), Vector2(0.26, 0), Vector2(0.26, 0.45), Vector2(0, 0.45)], cs[(i + j) % 5])
	k.col_cyl(Vector3.ZERO, 1.7 * s, 1.8)


# ---------------------------------------------------------------------------
# 岩石與高低差
# ---------------------------------------------------------------------------
const ROCKS := {"grey": Color(0.98, 0.96, 0.93), "sand": Color(0.86, 0.56, 0.32), "brown": Color(0.94, 0.82, 0.66), "moss": Color(0.56, 0.57, 0.48)}


static func rock(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	var c: Color = ROCKS[o.get("c", "grey")]
	for i in 3:
		var r: float = s * [1.0, 0.6, 0.38][i]
		k.blob(L.CRAG, Vector3([0.0, 1.15, -1.0][i] * s, r * 0.18, [0.0, 0.4, 0.5][i] * s), Vector3(r, r * k.rng.randf_range(0.7, 1.0), r * 0.85), c * k.rng.randf_range(0.88, 1.05), 7, 5)
	k.col_hull(PackedVector3Array([Vector3(-0.9, -0.5, -0.6) * s, Vector3(1.4, -0.5, -0.6) * s, Vector3(-0.9, -0.5, 0.7) * s, Vector3(1.4, -0.5, 0.7) * s, Vector3(-0.4, 0.8, 0) * s, Vector3(0.9, 0.6, 0.1) * s]))


## 岩峰：底半徑 r、高 h，一層層不規則往上收；幾座靠在一起才像山
static func peak(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 7.0)
	var h: float = o.get("h", 16.0)
	var c: Color = ROCKS[o.get("c", "grey")] * 0.92
	const SEG := 14
	const ROWS := 7
	var off := Vector3(k.rng.randf_range(-0.25, 0.25), 0, k.rng.randf_range(-0.2, 0.1)) * r
	# 每個方位一道稜或一道溝，從山腳通到山頂，看起來才是岩山不是圓錐
	var rib := PackedFloat32Array()
	for j in SEG:
		rib.append(k.rng.randf_range(1.02, 1.28) if j % 2 == 0 else k.rng.randf_range(0.66, 0.90))
	var rows: Array = []
	for i in ROWS + 1:
		var t := float(i) / ROWS
		var row: Array = []
		var ledge := k.rng.randf_range(0.88, 1.10)
		for j in SEG:
			var a := TAU * j / SEG + k.rng.randf_range(-0.10, 0.10)
			var rr := r * (1.0 - pow(t, 1.25) * 0.86) * lerpf(1.0, rib[j], 0.95) * ledge * k.rng.randf_range(0.92, 1.08)
			row.append(Vector3(sin(a) * rr, -2.0 + (h + 2.0) * t * (0.90 + 0.10 * rib[j]) + (k.rng.randf_range(-0.04, 0.04) * h if i > 0 else 0.0), cos(a) * rr) + off * t)
		rows.append(row)
	var tip := Vector3(0, h * 1.07, 0) + off * 1.2
	for i in ROWS + 1:
		for j in SEG:
			var j1 := (j + 1) % SEG
			var tris := [[rows[i][j], rows[i][j1], tip]] if i == ROWS else [[rows[i][j], rows[i][j1], rows[i + 1][j1]], [rows[i][j], rows[i + 1][j1], rows[i + 1][j]]]
			for q: Array in tris:
				var n := (q[1] - q[0] as Vector3).cross(q[2] - q[0] as Vector3).normalized()
				var mid: Vector3 = (q[0] + q[1] + q[2]) / 3.0
				if n.dot(Vector3(mid.x, 0, mid.z) - off * mid.y / h) + n.y * 0.5 < 0.0:
					n = -n
				var uv := q.map(func(p: Vector3) -> Vector2: return Vector2(p.z, -p.y) if absf(n.x) > absf(n.z) else Vector2(p.x, -p.y))
				k.tri(L.CRAG, q[0], q[1], q[2], n, uv[0], uv[1], uv[2], c * k.rng.randf_range(0.80, 1.04))
	for i: int in [0, 2, 4]:
		var pts := PackedVector3Array()
		for v: Vector3 in rows[i]:
			pts.append(v)
		for v: Vector3 in rows[mini(i + 2, ROWS)]:
			pts.append(v)
		k.col_hull(pts)


## 高低差的岩壁：沿 x 長 ln、高 h，低的那邊朝 +Z。c 岩石顏色；top = 上緣："stakes" 木柵、"rail" 木欄、"wall" 矮石牆、"" 沒有；
## earth = 夯土坡（草皮沿著邊垂下來，只露幾顆石頭）；masonry = 砌石擋土牆（下寬上窄、每隔幾公尺一道扶壁），不是天然岩面
static func cliff(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o["h"]
	var hl := ln * 0.5
	var c: Color = ROCKS[o.get("c", "grey")]
	var grass: Color = o.get("grass", Color(0.14, 0.19, 0.07))
	if o.get("masonry", false):
		var ml: int = o.get("layer", L.RUBBLE)
		k.frustum(ml, Vector2(-hl - 0.1, -1.7), Vector2(hl + 0.1, 1.1), -0.6, Vector2(-hl - 0.1, -1.7), Vector2(hl + 0.1, 0.2), h, Color.WHITE)
		k.box(L.ASHLAR if ml == L.RUBBLE else ml, Vector3(-hl - 0.1, h - 0.22, -0.55), Vector3(hl + 0.1, h + 0.04, 0.32), Color.WHITE)
		var n := int(ln / 4.5)
		for i in n:
			var x := (i + 0.5 - n * 0.5) * ln / n
			k.frustum(ml, Vector2(x - 0.6, 0.0), Vector2(x + 0.6, 1.75), -0.6, Vector2(x - 0.45, 0.0), Vector2(x + 0.45, 0.45), h * 0.82, Color.WHITE * 0.94)
	elif o.get("earth", false):
		k.frustum(L.SOIL, Vector2(-hl - 0.5, -1.7), Vector2(hl + 0.5, 1.35), -0.6, Vector2(-hl - 0.2, -1.7), Vector2(hl + 0.2, 0.1), h, Color(0.92, 0.80, 0.62))
		var n := maxi(roundi(ln / 0.9), 1)
		for i in n:
			var x := (i + 0.5 - n * 0.5) * ln / n
			var y := h * k.rng.randf_range(0.05, 0.7)
			if k.rng.randf() < 0.45:
				k.blob(L.CRAG, Vector3(x, y, lerpf(1.2, 0.2, y / h)), Vector3(0.42, 0.30, 0.34) * k.rng.randf_range(0.6, 1.4), Color(0.86, 0.80, 0.72) * k.rng.randf_range(0.8, 1.0), 6, 4)
			# 垂下來的草皮
			var d := k.rng.randf_range(0.25, 0.75)
			k.quad(L.PLASTER, [Vector3(x - ln / n * 0.55, h + 0.02, 0.16), Vector3(x + ln / n * 0.55, h + 0.02, 0.16), Vector3(x + ln / n * 0.35, h - d, 0.20 + d * 0.5), Vector3(x - ln / n * 0.4, h - d * 0.8, 0.20 + d * 0.45)], Vector3(0, 0.4, 1), [Vector2(x, 0), Vector2(x + 1, 0), Vector2(x + 1, d), Vector2(x, d)], grass * k.rng.randf_range(0.8, 1.05))
		k.box(L.PLASTER, Vector3(-hl - 0.25, h - 0.12, -1.7), Vector3(hl + 0.25, h + 0.02, 0.2), grass, -1, "-y")
	else:
		k.frustum(L.CRAG, Vector2(-hl - 0.5, -1.7), Vector2(hl + 0.5, 1.15), -0.6, Vector2(-hl - 0.25, -1.7), Vector2(hl + 0.25, 0.15), h, c * 0.62)
		var n := maxi(roundi(ln / 1.5), 1)
		var rows := maxi(roundi(h / 2.4), 1)
		for r in rows:
			for i in n:
				var x := (i + 0.5 - n * 0.5) * ln / n + k.rng.randf_range(-0.5, 0.5)
				var y := (r + 0.45) * h / rows
				var out := lerpf(1.25, 0.30, y / h)
				k.blob(L.CRAG, Vector3(clampf(x, -hl, hl), y, out - 0.35), Vector3(k.rng.randf_range(0.8, 1.35), h / rows * k.rng.randf_range(0.48, 0.70), k.rng.randf_range(0.6, 0.95)), c * k.rng.randf_range(0.74, 1.08), 6, 4)
		for i in n:
			if k.rng.randf() < 0.55:
				var r := k.rng.randf_range(0.25, 0.6)
				k.blob(L.CRAG, Vector3((i + 0.5 - n * 0.5) * ln / n, 0.08, 1.45), Vector3(r * 1.2, r * 0.9, r), c * k.rng.randf_range(0.85, 1.05), 6, 4)
		k.box(L.PLASTER, Vector3(-hl - 0.25, h - 0.12, -1.7), Vector3(hl + 0.25, h + 0.02, 0.2), grass, -1, "-y")
	match o.get("top", ""):
		"stakes":
			TownPartsD._stakes(k, -hl, hl, -0.35, h - 0.2, h - 0.2, 1.9, 0.15)
			k.col_box(Vector3(-hl, h, -0.55), Vector3(hl, h + 1.8, -0.15))
		"rail":
			k.push_at(Vector3(0, h, -0.4))
			TownPartsA.fence(k, {"kind": "rail", "ln": ln})
			k.pop()
		"wall":
			var ml: int = o.get("layer", L.RUBBLE)
			k.box(ml, Vector3(-hl, h, -0.5), Vector3(hl, h + 0.85, -0.05), Color.WHITE, -1, "-y")
			k.box(L.ASHLAR if ml == L.RUBBLE else ml, Vector3(-hl, h + 0.85, -0.58), Vector3(hl, h + 0.98, 0.03), Color.WHITE)
			k.col_box(Vector3(-hl, h, -0.5), Vector3(hl, h + 1.4, -0.05))


## 大階梯：做法同 B 國，材料由各群的 k.remap 決定（木、毛石、沙岩）
static func stairs(k: TownKit, o: Dictionary) -> void:
	TownPartsB.stairs(k, o)


# ---------------------------------------------------------------------------
## 駱駝（低模、站著，頭朝 +Z）；lie = 趴著休息；pack = 背上馱貨
static func camel(k: TownKit, o: Dictionary) -> void:
	var c := Color(0.86, 0.66, 0.42) * k.rng.randf_range(0.82, 1.04)
	var d := c * 0.72
	var lie: bool = o.get("lie", false)
	var y := 0.45 if lie else 1.35
	k.blob(L.FELT, Vector3(0, y, 0), Vector3(0.40, 0.42, 0.88), c, 10, 7)
	k.blob(L.FELT, Vector3(0, y + 0.42, -0.08), Vector3(0.24, 0.42, 0.40), d, 8, 5)
	k.beam(Vector3(0, y - 0.02, 0.72), Vector3(0, y - 0.10, 1.20), 0.24, 0.30, c, L.FELT)
	k.beam(Vector3(0, y - 0.16, 1.12), Vector3(0, y + 0.78, 1.42), 0.17, 0.20, c, L.FELT)
	k.blob(L.FELT, Vector3(0, y + 0.86, 1.58), Vector3(0.12, 0.14, 0.28), c, 8, 5)
	k.blob(L.FELT, Vector3(0, y + 0.80, 1.80), Vector3(0.09, 0.09, 0.10), d, 6, 4)
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 0.08, y + 0.95, 1.42), Vector3(s * 0.13, y + 1.08, 1.38), 0.05, 0.05, d, L.FELT)
		for z: float in [-0.55, 0.52]:
			if lie:
				k.beam(Vector3(s * 0.34, 0.12, z - 0.35), Vector3(s * 0.34, 0.12, z + 0.35), 0.15, 0.16, d, L.FELT)
			else:
				k.beam(Vector3(s * 0.20, 0.0, z), Vector3(s * 0.22, y, z), 0.13, 0.13, d, L.FELT)
				k.blob(L.FELT, Vector3(s * 0.20, 0.06, z + 0.04), Vector3(0.12, 0.08, 0.15), d, 6, 3)
	k.beam(Vector3(0, y + 0.1, -0.84), Vector3(0, y - 0.45, -0.95), 0.05, 0.05, d, L.FELT)
	if o.get("pack", false):
		k.box(L.FELT, Vector3(-0.44, y + 0.10, -0.62), Vector3(0.44, y + 0.46, 0.46), _t(k, "base"))
		for s: float in [-1.0, 1.0]:
			k.blob(L.CLOTH, Vector3(s * 0.52, y + 0.10, -0.08), Vector3(0.24, 0.32, 0.46), Color(0.70, 0.54, 0.36), 8, 5)
	k.col_box(Vector3(-0.45, 0, -0.95), Vector3(0.45, 1.9, 1.5))


# ---------------------------------------------------------------------------
# 城牆共用
# ---------------------------------------------------------------------------
## 走道內側的木欄杆，樓梯口（o.rail_gap）留空
static func walk_rail(k: TownKit, o: Dictionary, h: float, z: float) -> void:
	if not o.get("rail", false):
		return
	var hl: float = o["ln"] * 0.5
	var skip: Vector2 = o.get("rail_gap", Vector2(999, 999))
	for e: Vector2 in [Vector2(-hl, minf(skip.x, hl)), Vector2(skip.y, hl)]:
		if e.y - e.x < 0.3:
			continue
		var n := maxi(roundi((e.y - e.x) / 1.8), 1)
		for i in n + 1:
			var x := lerpf(e.x, e.y, float(i) / n)
			k.box(L.WOOD, Vector3(x - 0.07, h, z - 0.07), Vector3(x + 0.07, h + 1.05, z + 0.07), LOG, 1, "-y")
		for y: float in [0.5, 0.96]:
			k.box(L.WOOD, Vector3(e.x, h + y, z - 0.05), Vector3(e.y, h + y + 0.11, z + 0.05), LOG, 0)
		k.col_box(Vector3(e.x, h, z - 0.08), Vector3(e.y, h + 1.2, z + 0.08))


## 一對大獸角：從 p 往兩側彎上去，寬約 2 × s 公尺（黑林、蒼原的門與屋脊裝飾）
static func horns(k: TownKit, p: Vector3, s := 1.0, tint := Color(0.86, 0.78, 0.62)) -> void:
	for d: float in [-1.0, 1.0]:
		var prev := p
		for i in range(1, 7):
			var t := i / 6.0
			var q := p + Vector3(d * sin(t * 1.9) * 1.0 * s, (t * t * 1.15 - 0.12 * sin(t * PI)) * s, 0)
			var r := lerpf(0.22, 0.05, t) * s
			k.beam(prev, q, r, r, tint * lerpf(0.75, 1.1, t), L.PLASTER)
			prev = q
	k.blob(L.ROCK, p, Vector3(0.24, 0.2, 0.2) * s, IRON, 7, 5)
