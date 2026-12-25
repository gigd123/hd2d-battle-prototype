class_name TownPartsX
extends RefCounted
## 五國共用的地標零件：風車、長船、船台、貨船、起重架、防波堤、海岸烽火台、墓園、祖先紀念碑、帳篷、冰洞、鋸木架、
## 冰面、獸皮架。寫法同 TownPartsA：函式 (k, o)、地面 y = 0、正面朝 +Z；各國的石頭色、材質替換由呼叫端的 build 先設好。

const L := TownKit.L
const OWN := ["windmill", "longship", "slipway", "cog", "crane", "breakwater", "beacon", "graves", "monument", "tent", "icehole", "sawpit", "ice", "hides", "watch",
	"chains", "barrels", "spring", "pavilion", "lighthouse", "waterfall", "menhirs"]
const LOG := Color(0.66, 0.54, 0.44)
const PLANKS := Color(0.86, 0.78, 0.70)
const CANVAS := [Color(0.80, 0.74, 0.62), Color(0.70, 0.64, 0.54), Color(0.74, 0.70, 0.64)]


static func build(id: String, k: TownKit, o: Dictionary) -> void:
	Callable(TownPartsX, id).call(k, o)


# ---------------------------------------------------------------------------
# 田野
# ---------------------------------------------------------------------------
## 石造風車：圓塔、木頭圓錐頂、四片布帆慢慢轉（正面朝 +Z）
static func windmill(k: TownKit, _o: Dictionary) -> void:
	const H := 7.4
	k.cyl(L.RUBBLE, Vector3(0, -0.4, 0), 3.1, 2.9, 1.2, 14, k.stone, false)
	k.cyl(L.PLASTER, Vector3(0, 0.8, 0), 2.75, 2.1, H - 0.8, 14, Color(0.96, 0.92, 0.84), false)
	k.cyl(L.WOOD, Vector3(0, H, 0), 2.35, 2.35, 0.22, 14, LOG)
	k.cyl(L.SHAKE, Vector3(0, H + 0.2, 0), 2.6, 0.1, 2.5, 14, Color(0.86, 0.80, 0.74), false)
	k.decor("door", Vector3(0, 1.0, 2.84), Vector3.RIGHT, 1.0)
	for a: float in [70.0, -80.0]:
		k.push_at(Vector3.ZERO, a)
		k.decor("window", Vector3(0, 3.6, 2.62))
		k.pop()
	var wk := TownKit.new()
	wk.beam(Vector3(-1.2, 0, 0), Vector3(1.6, 0, 0), 0.3, 0.3, LOG * 0.8)
	for i in 4:
		wk.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 * i + 0.4), Vector3(-0.5, 0, 0)))
		wk.beam(Vector3.ZERO, Vector3(0, 4.9, 0), 0.16, 0.16, LOG)
		wk.beam(Vector3(0, 1.1, 1.15), Vector3(0, 4.8, 1.15), 0.07, 0.07, LOG)
		for j in 6:
			wk.beam(Vector3(0, 1.1 + j * 0.74, 0), Vector3(0, 1.1 + j * 0.74, 1.15), 0.06, 0.06, LOG)
		for s: float in [-1.0, 1.0]:
			wk.quad(L.CLOTH, [Vector3(s * 0.03, 1.1, 0.06), Vector3(s * 0.03, 1.1, 1.1), Vector3(s * 0.03, 4.75, 1.1), Vector3(s * 0.03, 4.75, 0.06)], Vector3(s, 0, 0), [Vector2(0, 0), Vector2(1, 0), Vector2(1, 3.6), Vector2(0, 3.6)], Color(0.90, 0.85, 0.74))
		wk.pop()
	var spin := TownSpin.new()
	spin.speed = 0.35
	spin.add_child(wk.commit("sails"))
	spin.position = Vector3(0, H - 0.5, 2.6)
	spin.rotation.y = PI * 0.5
	k.extra.append(spin)
	k.col_cyl(Vector3.ZERO, 3.0, H)


## 鋸木架：一根大木頭架高，旁邊堆木板與原木
static func sawpit(k: TownKit, _o: Dictionary) -> void:
	for x: float in [-1.6, 1.6]:
		for s: float in [-1.0, 1.0]:
			k.beam(Vector3(x, 0, s * 0.8), Vector3(x, 1.5, -s * 0.15), 0.14, 0.14, LOG)
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(3.0, 1.35, 0)))
	k.cyl(L.WOOD, Vector3.ZERO, 0.34, 0.30, 6.0, 9, LOG)
	k.pop()
	k.box(L.METAL, Vector3(0.2, 0.5, -0.02), Vector3(0.45, 2.3, 0.02), Color(0.6, 0.6, 0.64))
	for y in 5:
		for i in 3:
			k.box(L.PLANK, Vector3(-2.4, y * 0.17, 1.9 + i * 0.36), Vector3(2.0 + k.rng.randf() * 0.4, y * 0.17 + 0.12, 2.22 + i * 0.36), PLANKS * k.rng.randf_range(0.85, 1.08), 0)
	for i in 3:
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(2.4, 0.3 + (i / 2) * 0.5, -2.0 + (i % 2) * 0.62 + (i / 2) * 0.3)))
		k.cyl(L.WOOD, Vector3.ZERO, 0.29, 0.27, 4.8, 8, LOG * k.rng.randf_range(0.85, 1.05))
		k.pop()
	k.col_box(Vector3(-3.0, 0, -2.4), Vector3(3.0, 1.6, 3.0))


## 獸皮架：木框撐開的皮
static func hides(k: TownKit, _o: Dictionary) -> void:
	for i in 3:
		k.push_at(Vector3((i - 1) * 2.2, 0, 0), k.rng.randf_range(-10, 10))
		for s: float in [-0.8, 0.8]:
			k.beam(Vector3(s, 0, 0), Vector3(s, 2.1, -0.3), 0.08, 0.08, LOG)
		k.beam(Vector3(-0.95, 2.0, -0.28), Vector3(0.95, 2.0, -0.28), 0.07, 0.07, LOG)
		k.beam(Vector3(-0.9, 0.4, -0.05), Vector3(0.9, 0.4, -0.05), 0.07, 0.07, LOG)
		var c: Color = [Color(0.56, 0.38, 0.24), Color(0.66, 0.58, 0.48), Color(0.42, 0.30, 0.22)][i]
		for z: float in [-1.0, 1.0]:
			k.quad(L.CLOTH, [Vector3(-0.62, 0.5, -0.06 + z * 0.02), Vector3(0.62, 0.5, -0.06 + z * 0.02), Vector3(0.52, 1.9, -0.26 + z * 0.02), Vector3(-0.52, 1.9, -0.26 + z * 0.02)], Vector3(0, 0, z), [Vector2(0, 0), Vector2(1.2, 0), Vector2(1.2, 1.4), Vector2(0, 1.4)], c)
		k.pop()
	k.col_box(Vector3(-3.1, 0, -0.4), Vector3(3.1, 2.0, 0.3))


## 木造瞭望塔：n 層，一層比一層窄，每層一圈欄杆平台，最上面木瓦頂；r 底層半寬
static func watch(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 3)
	var r: float = o.get("r", 2.4)
	const H := 3.3
	k.box(L.RUBBLE, Vector3(-r - 0.25, -1.0, -r - 0.25), Vector3(r + 0.25, 0.9, r + 0.25), k.stone)
	for i in n:
		var a := r * (1.0 - 0.13 * i)
		var b := r * (1.0 - 0.13 * (i + 1))
		var y := 0.9 + i * H
		k.frustum(L.PLANK, Vector2(-a, -a), Vector2(a, a), y, Vector2(-b, -b), Vector2(b, b), y + H, PLANKS * (0.78 - 0.05 * (i % 2)), false)
		for q in 4:
			k.push_at(Vector3.ZERO, q * 90.0)
			k.beam(Vector3(-a, y, a), Vector3(-b, y + H, b), 0.26, 0.26, LOG * 0.8)
			k.beam(Vector3(-a, y + 0.1, a + 0.03), Vector3(b, y + H, b + 0.03), 0.12, 0.14, LOG * 0.9)
			k.decor("small", Vector3(0, y + H * 0.62, lerpf(a, b, 0.62) + 0.02))
			k.pop()
		# 平台與欄杆
		var e := b + 0.75
		k.box(L.PLANK, Vector3(-e, y + H - 0.08, -e), Vector3(e, y + H + 0.06, e), PLANKS * 0.9, 0)
		for q in 4:
			k.push_at(Vector3(0, y + H, 0), q * 90.0)
			for x in 4:
				k.beam(Vector3(-e + 0.1 + x * (e * 2.0 - 0.2) / 3.0, 0, e - 0.1), Vector3(-e + 0.1 + x * (e * 2.0 - 0.2) / 3.0, 0.95, e - 0.1), 0.1, 0.1, LOG)
			k.beam(Vector3(-e, 0.92, e - 0.1), Vector3(e, 0.92, e - 0.1), 0.1, 0.1, LOG)
			k.box(L.PLANK, Vector3(-e, 0.15, e - 0.14), Vector3(e, 0.62, e - 0.08), PLANKS * 0.7, 0)
			k.pop()
	var t := r * (1.0 - 0.13 * n) + 0.55
	var top := 0.9 + n * H
	for s: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.beam(Vector3(s * (t - 0.35), top, z * (t - 0.35)), Vector3(s * (t - 0.35), top + 2.1, z * (t - 0.35)), 0.18, 0.18, LOG)
	k.hip(L.SHAKE, t * 2.0 + 0.5, t * 2.0 + 0.5, top + 2.1, 1.9)
	k.col_box(Vector3(-r, 0, -r), Vector3(r, top + 1.0, r))


# ---------------------------------------------------------------------------
# 船與水邊
# ---------------------------------------------------------------------------
## 船殼：長 2·half、最寬 beam、舷高 side、兩頭翹起 rise（船頭朝 +Z）。bare = 只有龍骨與肋材（還在造）
static func _hull(k: TownKit, half: float, beam: float, side: float, rise: float, tint: Color, bare := false) -> void:
	const N := 14
	const M := 4
	var p := func(i: int, j: int, s: float) -> Vector3:
		var t := float(i) / N * 2.0 - 1.0
		var u := float(j) / M                       # 0 龍骨 → 1 舷緣
		var w := beam * 0.5 * pow(maxf(1.0 - pow(absf(t), 2.6), 0.0), 0.8)
		var lift := rise * pow(absf(t), 3.4)
		return Vector3(s * w * sin(u * PI * 0.5), side * (1.0 - cos(u * PI * 0.5)) + lift * lerpf(0.55, 1.0, u) - 0.1, t * half * lerpf(0.90, 1.0, u))
	for i in N:
		for s: float in [-1.0, 1.0]:
			if bare:
				if i > 0:
					for j in M:
						k.beam(p.call(i, j, s), p.call(i, j + 1, s), 0.13, 0.13, tint)
				if i % N > 0 and i < N - 1:
					k.beam(p.call(i, M, s), p.call(i + 1, M, s), 0.09, 0.16, tint * 1.1)
				# 下半已經釘上船板
			for j in (1 if bare else M):
				var a: Vector3 = p.call(i, j, s)
				var b: Vector3 = p.call(i + 1, j, s)
				var c: Vector3 = p.call(i + 1, j + 1, s)
				var d: Vector3 = p.call(i, j + 1, s)
				var uv := [Vector2(a.z, j * 0.5), Vector2(b.z, j * 0.5), Vector2(c.z, j * 0.5 + 0.5), Vector2(d.z, j * 0.5 + 0.5)]
				var sh := tint * (0.86 + 0.07 * (j % 2) + 0.04 * j)
				k.quad(L.PLANK, [a, b, c, d], Vector3(s, -0.3, 0), uv, sh)
				k.quad(L.PLANK, [a, b, c, d], Vector3(-s, 0.3, 0), uv, sh * 0.66)
			if not bare:
				k.beam(p.call(i, M, s), p.call(i + 1, M, s), 0.12, 0.12, tint * 0.8)
	for i in N:
		k.beam(p.call(i, 0, 1.0), p.call(i + 1, 0, 1.0), 0.18, 0.22, tint * 0.75)
	# 船頭船尾的立木，往上捲
	for s: float in [-1.0, 1.0]:
		var a := Vector3(0, side + rise - 0.3, s * half)
		var b := a + Vector3(0, 0.9, s * 0.35)
		k.beam(Vector3(0, rise * 0.5, s * half * 0.92), a, 0.2, 0.26, tint * 0.8)
		k.beam(a, b, 0.18, 0.22, tint * 0.8)
		k.beam(b, b + Vector3(0, 0.35, -s * 0.35), 0.16, 0.18, tint * 0.8)


## 長船：低舷、兩頭高翹、收起的帆、舷邊掛鐵灰與暗紅的圓盾。y 由格局給（水面高度）
static func longship(k: TownKit, o: Dictionary) -> void:
	var half: float = o.get("half", 8.0)
	_hull(k, half, 3.2, 1.05, 1.7, Color(0.62, 0.48, 0.38))
	k.box(L.PLANK, Vector3(-1.1, 0.28, -half * 0.68), Vector3(1.1, 0.36, half * 0.68), PLANKS * 0.8, 2)
	for i in 6:
		k.box(L.WOOD, Vector3(-1.25, 0.62, -4.3 + i * 1.7), Vector3(1.25, 0.70, -4.0 + i * 1.7), LOG, 0)
	k.beam(Vector3(0, 0.2, 0.3), Vector3(0, 6.4, 0.3), 0.2, 0.2, LOG)
	if o.get("sail", true):
		k.beam(Vector3(-2.6, 5.5, 0.45), Vector3(2.6, 5.5, 0.45), 0.13, 0.13, LOG)
		for i in 8:
			k.blob(L.CLOTH, Vector3(-2.2 + i * 0.63, 5.2, 0.46), Vector3(0.36, 0.26, 0.24), Color(0.74, 0.66, 0.52) if i % 2 == 0 else Color(0.50, 0.22, 0.18), 6, 4)
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(0, 6.2, 0.3), Vector3(s * 1.4, 1.0, 0.3 - s * 0.6), 0.03, 0.03, Color(0.8, 0.74, 0.6))
		k.beam(Vector3(0, 6.2, 0.3), Vector3(0, 1.8, s * half * 0.88), 0.03, 0.03, Color(0.8, 0.74, 0.6))
		for i in 7:
			var z := -4.2 + i * 1.4
			var w := 1.6 * pow(1.0 - pow(absf(z / half), 2.6), 0.8)
			k.push(Transform3D(Basis(Vector3.BACK, -s * PI * 0.5), Vector3(s * (w + 0.02), 0.95, z)))
			k.cyl(L.WOOD, Vector3.ZERO, 0.42, 0.40, 0.08, 9, Color(0.40, 0.41, 0.44) if i % 2 == 0 else Color(0.44, 0.18, 0.15))
			k.cyl(L.ROCK, Vector3(0, 0.06, 0), 0.12, 0.08, 0.08, 6, TownKit.IRON)
			k.pop()
	k.col_box(Vector3(-1.5, -0.3, -half * 0.8), Vector3(1.5, 1.4, half * 0.8))


## 造船台：木滑道從岸上斜進水裡（+Z 那頭），上面一艘只有肋材的長船；done = 已經釘好船板
static func slipway(k: TownKit, o: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 1.0, 0.35, -7.0), Vector3(s * 1.0, -0.4, 10.0), 0.26, 0.26, LOG * 0.8)
	for i in 9:
		k.beam(Vector3(-1.7, 0.42 - i * 0.075, -6.4 + i * 1.7), Vector3(1.7, 0.42 - i * 0.075, -6.4 + i * 1.7), 0.22, 0.18, LOG)
	k.push_at(Vector3(0, 0.62, -0.6))
	_hull(k, 7.2, 3.4, 1.25, 1.6, Color(0.84, 0.68, 0.50), not o.get("done", false))
	k.pop()
	# 兩側的撐木與鷹架
	for s: float in [-1.0, 1.0]:
		for i in 4:
			var z := -4.6 + i * 2.7
			k.beam(Vector3(s * 3.0, 0, z), Vector3(s * 1.5, 1.55, z), 0.12, 0.12, LOG)
			k.beam(Vector3(s * 2.7, 0, z), Vector3(s * 2.7, 1.5, z), 0.1, 0.1, LOG)
		k.box(L.PLANK, Vector3(s * 2.7 - 0.4, 1.4, -5.0), Vector3(s * 2.7 + 0.4, 1.5, 3.9), PLANKS, 2)
	k.col_box(Vector3(-3.1, 0, -7.0), Vector3(3.1, 2.6, 6.4))


## 單桅貨船：肚子圓、甲板上堆貨，帆收著
static func cog(k: TownKit, o: Dictionary) -> void:
	var half: float = o.get("half", 6.4)
	_hull(k, half, 4.4, 1.9, 0.8, Color(0.60, 0.50, 0.42))
	k.box(L.PLANK, Vector3(-1.7, 1.0, -half * 0.66), Vector3(1.7, 1.1, half * 0.66), PLANKS * 0.85, 2)
	k.box(L.PLANK, Vector3(-1.3, 1.9, -half * 0.94), Vector3(1.3, 2.05, -half * 0.56), PLANKS * 0.9, 2)
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 1.2, 2.7, -half * 0.94), Vector3(s * 1.2, 2.7, -half * 0.56), 0.1, 0.1, LOG)
		for z: float in [-half * 0.94, -half * 0.56]:
			k.beam(Vector3(s * 1.2, 0.8, z), Vector3(s * 1.2, 2.7, z), 0.12, 0.12, LOG)
		k.beam(Vector3(0, 7.4, 0), Vector3(s * 1.9, 1.8, -0.6), 0.03, 0.03, Color(0.8, 0.74, 0.6))
		k.beam(Vector3(0, 7.4, 0), Vector3(0, 2.6, s * half * 0.95), 0.03, 0.03, Color(0.8, 0.74, 0.6))
	k.beam(Vector3(0, 0.3, 0), Vector3(0, 7.6, 0), 0.24, 0.24, LOG)
	k.beam(Vector3(-2.7, 6.2, 0.18), Vector3(2.7, 6.2, 0.18), 0.15, 0.15, LOG)
	for i in 8:
		k.blob(L.CLOTH, Vector3(-2.3 + i * 0.66, 5.9, 0.2), Vector3(0.38, 0.28, 0.26), Color(0.86, 0.80, 0.68), 6, 4)
	k.push_at(Vector3(0, 1.1, 2.0), 20)
	TownPartsA.crate(k, {})
	k.pop()
	for i in 3:
		k.push_at(Vector3(-0.9 + i * 0.8, 1.1, -1.5))
		TownPartsA.barrel(k, {})
		k.pop()
	k.col_box(Vector3(-2.0, -0.3, -half * 0.8), Vector3(2.0, 2.6, half * 0.8))


## 多拱石橋（沿 x 長 ln、寬 w）：橋面弧度跟木橋一樣（TownPartsB.deck 算得到站的高度），橋墩、尖頭分水、石欄杆
static func arch_bridge(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var hw: float = float(o["w"]) * 0.5
	var arches := maxi(roundi(ln / 9.0), 1)
	const SEG := 8
	var n := arches * SEG
	var top := func(x: float) -> float: return 0.06 + 0.62 * sin(PI * (x / ln + 0.5))
	for i in n:
		var x0 := (float(i) / n - 0.5) * ln
		var x1 := (float(i + 1) / n - 0.5) * ln
		var a: float = top.call(x0)
		var b: float = top.call(x1)
		# 拱：每一孔的下緣是半個橢圓，兩頭落在橋墩上
		var u0 := absf(float(i % SEG) / SEG * 2.0 - 1.0)
		var u1 := absf(float(i % SEG + 1) / SEG * 2.0 - 1.0)
		var c := -2.2 + (a - 0.45 + 2.2) * sqrt(maxf(1.0 - pow(u0 * 1.12, 2.0), 0.0))
		var d := -2.2 + (b - 0.45 + 2.2) * sqrt(maxf(1.0 - pow(u1 * 1.12, 2.0), 0.0))
		var p := [Vector3(x0, a, -hw), Vector3(x1, b, -hw), Vector3(x1, b, hw), Vector3(x0, a, hw)]
		k.quad(L.PAVE, p, Vector3.UP, [Vector2(x0, -hw), Vector2(x1, -hw), Vector2(x1, hw), Vector2(x0, hw)], Color(0.88, 0.87, 0.85))
		k.quad(L.RUBBLE, [Vector3(x0, c, -hw), Vector3(x1, d, -hw), Vector3(x1, d, hw), Vector3(x0, c, hw)], Vector3.DOWN, [Vector2(x0, -hw), Vector2(x1, -hw), Vector2(x1, hw), Vector2(x0, hw)], Color(0.6, 0.6, 0.6))
		for s: float in [-1.0, 1.0]:
			var z := s * (hw + 0.05)
			k.quad(L.RUBBLE, [Vector3(x0, c, z), Vector3(x1, d, z), Vector3(x1, b + 0.05, z), Vector3(x0, a + 0.05, z)], Vector3(0, 0, s), [Vector2(x0, -c), Vector2(x1, -d), Vector2(x1, -b), Vector2(x0, -a)], k.stone)
			k.beam(Vector3(x0, a + 0.45, s * (hw - 0.12)), Vector3(x1, b + 0.45, s * (hw - 0.12)), 0.36, 0.95, k.stone, L.RUBBLE)
			k.beam(Vector3(x0, a + 0.96, s * (hw - 0.12)), Vector3(x1, b + 0.96, s * (hw - 0.12)), 0.5, 0.14, k.stone * 1.06, L.ASHLAR)
			k.col_box(Vector3(x0, minf(a, b), s * hw - 0.3), Vector3(x1, maxf(a, b) + 1.1, s * hw + 0.1))
		var hull := PackedVector3Array(p)
		for q: Vector3 in p:
			hull.append(q - Vector3(0, 0.4, 0))
		k.col_hull(hull)
	for i in arches + 1:
		var x := (float(i) / arches - 0.5) * ln
		k.box(L.RUBBLE, Vector3(x - 0.9, -3.4, -hw - 0.25), Vector3(x + 0.9, -0.5, hw + 0.25), k.stone * 0.94)
		if i > 0 and i < arches:
			for s: float in [-1.0, 1.0]:
				k.push_at(Vector3(x, 0, s * (hw + 0.2)), 45.0)
				k.box(L.RUBBLE, Vector3(-0.68, -3.4, -0.68), Vector3(0.68, -0.1, 0.68), k.stone * 0.98)
				k.pop()


## 碼頭的木造起重架：轉柱、斜吊臂、踩輪，吊著一捆貨（吊臂朝 +Z）
static func crane(k: TownKit, _o: Dictionary) -> void:
	k.box(L.RUBBLE, Vector3(-1.5, -0.6, -1.5), Vector3(1.5, 0.35, 1.5), k.stone)
	k.beam(Vector3(0, 0.3, 0), Vector3(0, 5.0, 0), 0.34, 0.34, LOG)
	for s: float in [-1.0, 1.0]:
		k.beam(Vector3(s * 1.2, 0.35, 0), Vector3(0, 2.6, 0), 0.16, 0.16, LOG)
		k.beam(Vector3(0, 0.35, s * 1.2), Vector3(0, 2.6, 0), 0.16, 0.16, LOG)
	k.beam(Vector3(0, 4.7, -1.8), Vector3(0, 6.2, 3.9), 0.24, 0.26, LOG)
	k.beam(Vector3(0, 2.8, 0.1), Vector3(0, 5.5, 2.2), 0.16, 0.16, LOG)
	k.beam(Vector3(0, 6.1, 3.8), Vector3(0, 2.5, 3.8), 0.05, 0.05, Color(0.8, 0.74, 0.6))
	k.box(L.PLANK, Vector3(-0.5, 1.6, 3.35), Vector3(0.5, 2.4, 4.25), PLANKS)
	for i in 10:
		var a := TAU * i / 10.0
		var b := TAU * (i + 1) / 10.0
		for x: float in [0.5, 1.1]:
			k.beam(Vector3(x, 1.7 + cos(a) * 1.2, -0.6 + sin(a) * 1.2), Vector3(x, 1.7 + cos(b) * 1.2, -0.6 + sin(b) * 1.2), 0.1, 0.14, LOG * 0.9)
		k.beam(Vector3(0.5, 1.7 + cos(a) * 1.2, -0.6 + sin(a) * 1.2), Vector3(1.1, 1.7 + cos(a) * 1.2, -0.6 + sin(a) * 1.2), 0.08, 0.16, LOG)
	k.col_box(Vector3(-1.5, 0, -1.9), Vector3(1.5, 3.0, 1.5))


## 防波堤：沿 x 長 ln，兩側拋石、中間石板路面（高 h，走得上去）
static func breakwater(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o.get("h", 1.1)
	var hl := ln * 0.5
	k.frustum(L.RUBBLE, Vector2(-hl, -3.4), Vector2(hl, 3.4), -2.6, Vector2(-hl, -1.9), Vector2(hl, 1.9), h, k.stone * 0.9)
	k.box(L.PAVE, Vector3(-hl, h, -1.6), Vector3(hl, h + 0.06, 1.6), Color(0.86, 0.85, 0.84))
	k.col_box(Vector3(-hl, -2.6, -2.6), Vector3(hl, h, 2.6))
	var n := roundi(ln / 1.5)
	for i in n:
		for s: float in [-1.0, 1.0]:
			var r := k.rng.randf_range(0.6, 1.25)
			k.blob(L.ROCK, Vector3((i + 0.5 - n * 0.5) * ln / n, k.rng.randf_range(-0.9, 0.35), s * k.rng.randf_range(2.5, 3.9)), Vector3(r * 1.15, r * 0.85, r), Color(0.74, 0.72, 0.70) * k.rng.randf_range(0.8, 1.05), 6, 4)


## 海岸烽火台：圓石座、木梯、上面一座大火籃（守望與導航用）
static func beacon(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 5.0)
	k.cyl(L.RUBBLE, Vector3(0, -0.6, 0), 3.0, 2.3, h + 0.6, 12, k.stone, false)
	k.cyl(L.PAVE, Vector3(0, h, 0), 2.6, 2.6, 0.24, 12, Color(0.8, 0.79, 0.78))
	for i in 12:
		if i % 2 == 0:
			var a := TAU * i / 12.0
			k.push_at(Vector3(sin(a) * 2.35, h + 0.2, cos(a) * 2.35), rad_to_deg(a))
			k.box(L.RUBBLE, Vector3(-0.5, 0, -0.2), Vector3(0.5, 0.75, 0.2), k.stone)
			k.pop()
	for i in 7:
		var a := TAU * i / 7.0
		k.beam(Vector3(sin(a) * 0.7, h + 0.2, cos(a) * 0.7), Vector3(sin(a) * 1.15, h + 1.7, cos(a) * 1.15), 0.09, 0.09, TownKit.IRON, L.ROCK)
		k.beam(Vector3(sin(a) * 0.9, h + 0.3, cos(a) * 0.9), Vector3(-sin(a) * 0.3, h + 1.6, -cos(a) * 0.3), 0.17, 0.17, LOG)
	for s: float in [-0.35, 0.35]:
		k.beam(Vector3(s, 0, 3.7), Vector3(s, h + 0.5, 2.35), 0.1, 0.1, LOG)
	for i in int(h / 0.4):
		var t := (i + 0.5) * 0.4 / (h + 0.5)
		k.beam(Vector3(-0.35, t * (h + 0.5), 3.7 - t * 1.35), Vector3(0.35, t * (h + 0.5), 3.7 - t * 1.35), 0.07, 0.07, LOG)
	k.col_cyl(Vector3.ZERO, 2.9, h + 1.0)
	var f := TownFx.fire(1.5, true)
	f.position = k.xf * Vector3(0, h + 1.2, 0)
	k.extra.append(f)


# ---------------------------------------------------------------------------
# 冰雪
# ---------------------------------------------------------------------------
## 整片冰面：poly 是零件座標的多邊形；裂紋旁邊有幾塊積雪。底下的地形由格局的 waters（ice）整平
static func ice(k: TownKit, o: Dictionary) -> void:
	var pts := PackedVector2Array(o["poly"])
	var tri := Geometry2D.triangulate_polygon(pts)
	for i in range(0, tri.size(), 3):
		var a := pts[tri[i]]
		var b := pts[tri[i + 1]]
		var c := pts[tri[i + 2]]
		k.tri(L.ICE, Vector3(a.x, 0, a.y), Vector3(b.x, 0, b.y), Vector3(c.x, 0, c.y), Vector3.UP, a * 0.6, b * 0.6, c * 0.6, Color(0.74, 0.83, 0.92))
	var box := Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		box = box.expand(p)
	for i in int(box.get_area() / 160.0):
		var p := box.position + Vector2(k.rng.randf(), k.rng.randf()) * box.size
		if Geometry2D.is_point_in_polygon(p, pts):
			k.blob(L.SNOW, Vector3(p.x, -0.02, p.y), Vector3(k.rng.randf_range(1.4, 4.6), 0.07, k.rng.randf_range(0.8, 2.2)), Color(0.94, 0.96, 1.0, 0.1), 9, 3, true)


## 冰釣：冰上鑿一個洞、小凳、釣竿、一籃魚
static func icehole(k: TownKit, _o: Dictionary) -> void:
	k.cyl(L.SNOW, Vector3(0, -0.06, 0), 0.75, 0.62, 0.14, 10, Color(0.9, 0.94, 1.0, 0.1))
	k.cyl(L.WATER, Vector3(0, 0.0, 0), 0.5, 0.5, 0.1, 10, Color(0.16, 0.26, 0.36))
	k.box(L.WOOD, Vector3(-0.3, 0.3, 1.0), Vector3(0.3, 0.38, 1.4), LOG, 0)
	for s: float in [-0.22, 0.22]:
		k.box(L.WOOD, Vector3(s - 0.05, 0, 1.05), Vector3(s + 0.05, 0.3, 1.35), LOG * 0.8, 1)
	k.beam(Vector3(0.5, 0.1, 1.0), Vector3(0.1, 1.1, 0.1), 0.04, 0.04, LOG)
	k.cyl(L.HAY, Vector3(1.0, 0, 0.8), 0.3, 0.36, 0.36, 8, Color(0.8, 0.66, 0.46))
	for i in 4:
		k.blob(L.CLOTH, Vector3(0.88 + i * 0.09, 0.40, 0.72 + (i % 2) * 0.16), Vector3(0.06, 0.06, 0.24), Color(0.56, 0.62, 0.68), 5, 4)


# ---------------------------------------------------------------------------
# 墓園、紀念碑、營帳
# ---------------------------------------------------------------------------
## 家族墓園的一排排墓碑：n 欄 × m 列，每塊前面一方低石座
static func graves(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 4)
	var m: int = o.get("m", 2)
	for i in n:
		for j in m:
			var x := (i - (n - 1) * 0.5) * 2.5
			var z := (j - (m - 1) * 0.5) * 3.8
			k.push_at(Vector3(x, 0, z), k.rng.randf_range(-3, 3))
			k.box(L.ASHLAR, Vector3(-0.62, -0.2, -0.8), Vector3(0.62, 0.24, 1.3), k.stone * 1.05)
			k.box(L.ASHLAR, Vector3(-0.52, 0.2, -1.0), Vector3(0.52, 1.3, -0.74), k.stone * 1.15)
			k.frustum(L.ASHLAR, Vector2(-0.52, -1.0), Vector2(0.52, -0.74), 1.3, Vector2(-0.12, -1.0), Vector2(0.12, -0.74), 1.72, k.stone * 1.15, false)
			k.box(L.METAL, Vector3(-0.06, 0.55, -0.74), Vector3(0.06, 1.35, -0.70), Color(0.5, 0.5, 0.54))
			k.box(L.METAL, Vector3(-0.24, 1.0, -0.74), Vector3(0.24, 1.12, -0.70), Color(0.5, 0.5, 0.54))
			k.col_box(Vector3(-0.62, 0, -1.0), Vector3(0.62, 1.3, 1.3))
			k.pop()


## 祖先紀念碑：三層石階、四角鐵火籃、方尖石碑箍三道鐵帶
static func monument(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 8.0)
	for i in 3:
		var r := 3.2 - i * 0.7
		k.box(L.PAVE, Vector3(-r, -0.3, -r), Vector3(r, 0.3 + i * 0.32, r), Color(0.78, 0.78, 0.80) * (1.0 + i * 0.05))
	k.box(L.ASHLAR, Vector3(-1.15, 0.9, -1.15), Vector3(1.15, 2.2, 1.15), k.stone * 1.2)
	k.frustum(L.ASHLAR, Vector2(-0.85, -0.85), Vector2(0.85, 0.85), 2.2, Vector2(-0.5, -0.5), Vector2(0.5, 0.5), h, k.stone * 1.3, false)
	k.frustum(L.METAL, Vector2(-0.5, -0.5), Vector2(0.5, 0.5), h, Vector2(-0.03, -0.03), Vector2(0.03, 0.03), h + 0.9, Color(0.62, 0.62, 0.66), false)
	for i in 3:
		var t := 0.12 + i * 0.3
		var r := lerpf(0.85, 0.5, t) + 0.05
		var y := lerpf(2.2, h, t)
		k.box(L.METAL, Vector3(-r, y, -r), Vector3(r, y + 0.22, r), Color(0.5, 0.5, 0.54))
	for a in 4:
		k.push_at(Vector3.ZERO, 45.0 + a * 90.0)
		k.push_at(Vector3(0, 0.6, 3.2))
		TownPartsC.brazier(k, {})
		k.pop()
		k.pop()
	k.col_box(Vector3(-1.9, 0, -1.9), Vector3(1.9, h, 1.9))
	k.col_box(Vector3(-3.2, 0, -3.2), Vector3(3.2, 0.3, 3.2))


## 軍帳：w 寬、d 深，兩坡帆布頂、門簾掀開；c 第幾種帆布色
static func tent(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 4.6)
	var d: float = o.get("d", 5.4)
	var hw := w * 0.5
	var hd := d * 0.5
	var h := w * 0.62
	var c: Color = o.get("tint", CANVAS[int(o.get("c", 0)) % CANVAS.size()])
	for s: float in [-1.0, 1.0]:
		k.slab(L.CLOTH, Vector3(s * hw, 0.55, -hd), Vector3(s * hw, 0.55, hd), Vector3(0, h, hd), Vector3(0, h, -hd), 0.05, c * (1.0 if s > 0 else 0.92), L.CLOTH)
		k.box(L.CLOTH, Vector3(s * hw - 0.03, 0, -hd), Vector3(s * hw + 0.03, 0.58, hd), c * 0.8)
		for z: float in [-hd, hd]:
			k.beam(Vector3(s * (hw + 0.9), 0, z), Vector3(s * hw, 0.6, z), 0.03, 0.03, Color(0.8, 0.74, 0.6))
	for z: float in [-hd + 0.02, hd - 0.02]:
		k.beam(Vector3(0, 0, z), Vector3(0, h + 0.4, z), 0.1, 0.1, LOG)
	for f: float in [-1.0, 1.0]:
		k.tri(L.CLOTH, Vector3(-hw, 0, -hd), Vector3(hw, 0, -hd), Vector3(0, h, -hd), Vector3(0, 0, f), Vector2(0, 0), Vector2(w, 0), Vector2(hw, h), c * 0.8)
		for s: float in [-1.0, 1.0]:
			k.tri(L.CLOTH, Vector3(s * hw, 0, hd), Vector3(s * hw * 0.42, 0, hd), Vector3(0, h, hd), Vector3(0, 0, f), Vector2(0, 0), Vector2(1, 0), Vector2(1, h), c * 0.86)
	k.col_box(Vector3(-hw, 0, -hd), Vector3(hw, h * 0.8, hd))


# ---------------------------------------------------------------------------
# 第二批據點（2026-12-25）：吊橋鐵鍊、酒桶、溫泉、涼亭、燈塔、瀑布
# ---------------------------------------------------------------------------
## 吊橋的兩條鐵鍊：從城門上方斜拉到橋頭（+Z 是城外）；ln 橋頭離城門多遠、h 掛點高度
static func chains(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"]
	var h: float = o["h"]
	for s: float in [-2.7, 2.7]:
		var n := 9
		for i in n:
			var a := float(i) / n
			var b := float(i + 1) / n
			var sag := func(t: float) -> float: return lerpf(h, 0.5, t) - 0.9 * sin(PI * t)
			k.beam(Vector3(s, sag.call(a), lerpf(2.2, ln, a)), Vector3(s, sag.call(b), lerpf(2.2, ln, b)), 0.13, 0.13, TownKit.IRON, L.ROCK)


## 一排橡木桶（躺著、兩層）
static func barrels(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 6)
	for i in n:
		var top := i >= ceili(n * 0.6)
		var j := i - ceili(n * 0.6) if top else i
		var x := (j - ceili(n * 0.6) * 0.5 + (1.0 if top else 0.5)) * 0.98
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 1.28 if top else 0.46, -0.6)))
		k.cyl(L.PLANK, Vector3.ZERO, 0.38, 0.47, 0.6, 10, Color(0.80, 0.60, 0.42))
		k.cyl(L.PLANK, Vector3(0, 0.6, 0), 0.47, 0.38, 0.6, 10, Color(0.80, 0.60, 0.42))
		for y: float in [0.16, 1.0]:
			k.cyl(L.ROCK, Vector3(0, y, 0), 0.46, 0.46, 0.07, 10, TownKit.IRON)
		k.pop()
	k.col_box(Vector3(-n * 0.32, 0, -0.7), Vector3(n * 0.32, 1.2, 0.7))


## 溫泉：石頭圍起來的熱水池，水面冒白煙
static func spring(k: TownKit, o: Dictionary) -> void:
	var rx: float = o["rx"]
	var rz: float = o["rz"]
	k.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, rz / rx)), Vector3.ZERO))
	k.cyl(L.WATER, Vector3(0, 0.02, 0), rx, rx, 0.2, 20, Color(0.56, 0.92, 0.90))
	k.pop()
	var n := int(TAU * (rx + rz) * 0.5 / 0.95)
	for i in n:
		var a := TAU * i / n
		var r := k.rng.randf_range(0.5, 0.8)
		k.blob(L.ROCK, Vector3(cos(a) * (rx + 0.2), 0.12, sin(a) * (rz + 0.2)), Vector3(r, r * 0.8, r), Color(0.72, 0.70, 0.68) * k.rng.randf_range(0.8, 1.1), 6, 4)
	for i in 3:
		var f := TownFx.smoke(1.5, Color(0.95, 0.97, 1.0, 0.9))
		f.position = k.xf * Vector3((i - 1) * rx * 0.55, 0.4, k.rng.randf_range(-0.4, 0.4) * rz)
		k.extra.append(f)
	k.col_box(Vector3(-rx, 0, -rz), Vector3(rx, 1.0, rz))


## 涼亭：石台、一圈紅柱、飛簷頂
static func pavilion(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 5.6)
	var hw := w * 0.5
	k.box(L.ASHLAR, Vector3(-hw, -0.6, -hw), Vector3(hw, 0.45, hw), Color(0.9, 0.89, 0.86))
	for x: float in [-1.0, 0.0, 1.0]:
		for z: float in [-1.0, 0.0, 1.0]:
			if x != 0.0 or z != 0.0:
				TownPartsB._column(k, x * (hw - 0.5), z * (hw - 0.5), 0.45, 3.3)
	TownPartsB._roof(k, w - 0.6, w - 0.6, 3.3, w * 0.42, 1.2, 0.45, 0.7)
	k.box(L.PAVE, Vector3(-0.6, 0.45, -0.6), Vector3(0.6, 1.2, 0.6), Color(0.88, 0.87, 0.84))
	k.col_box(Vector3(-hw, 0, -hw), Vector3(hw, 3.0, hw))


## 燈塔：高圓石塔、外圈走道、上面亮著火的燈室
static func lighthouse(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 15.0)
	k.cyl(L.RUBBLE, Vector3(0, -1.0, 0), 3.2, 2.9, 2.4, 16, k.stone, false)
	k.cyl(L.ASHLAR, Vector3(0, 1.4, 0), 2.6, 1.8, h - 1.4, 16, k.stone, false)
	k.cyl(L.PAVE, Vector3(0, h, 0), 2.5, 2.5, 0.3, 16, Color(0.86, 0.85, 0.82))
	for i in 12:
		var a := TAU * i / 12.0
		k.beam(Vector3(sin(a) * 2.35, h + 0.3, cos(a) * 2.35), Vector3(sin(a) * 2.35, h + 1.2, cos(a) * 2.35), 0.09, 0.09, TownKit.IRON, L.ROCK)
	for i in 6:
		var a := TAU * i / 6.0
		k.beam(Vector3(sin(a) * 1.25, h + 0.3, cos(a) * 1.25), Vector3(sin(a) * 1.25, h + 2.7, cos(a) * 1.25), 0.2, 0.2, LOG)
	k.cyl(L.SLATE, Vector3(0, h + 2.7, 0), 1.9, 0.1, 1.9, 16, Color.WHITE, false)
	for i in 3:
		k.push_at(Vector3.ZERO, i * 120.0)
		k.decor("slit", Vector3(0, 3.6 + i * 2.6, 2.42 - i * 0.18))
		k.pop()
	k.decor("door", Vector3(0, 0.0, 3.1), Vector3.RIGHT, 1.0)
	k.col_cyl(Vector3.ZERO, 3.0, h)
	var f := TownFx.fire(1.1, true)
	f.position = k.xf * Vector3(0, h + 0.9, 0)
	k.extra.append(f)


## 瀑布：好幾片一條條的水簾，底下一圈白色水花與水霧；ww 寬、h 高，水往 +Z 落
static func waterfall(k: TownKit, o: Dictionary) -> void:
	var w: float = o["ww"]
	var h: float = o["h"]
	var n := int(w / 0.8)
	for i in n:
		var x := (i + 0.5) * w / n - w * 0.5
		var z := 1.6 + k.rng.randf_range(-0.25, 0.35)
		var foam := i % 5 in [1, 3]
		var c := Color(0.90, 0.95, 1.0, 0.1) if foam else Color(1.0, 0.92, 1.0) * k.rng.randf_range(0.85, 1.0)
		var sheet: int = L.SNOW if foam else L.WATER
		var hw := w / n * (0.34 if foam else 0.62)
		z += 0.12 if foam else 0.0
		k.quad(sheet, [Vector3(x - hw, 0, z + 0.9), Vector3(x + hw, 0, z + 0.9), Vector3(x + hw, h * 0.8, z), Vector3(x - hw, h * 0.8, z)], Vector3(0, 0.1, 1).normalized(), [Vector2(x, 0), Vector2(x + 1.2, 0), Vector2(x + 1.2, h * 0.35), Vector2(x, h * 0.35)], c)
		k.quad(sheet, [Vector3(x - hw, h * 0.8, z), Vector3(x + hw, h * 0.8, z), Vector3(x + hw, h, z - 2.6), Vector3(x - hw, h, z - 2.6)], Vector3(0, 0.6, 0.8), [Vector2(x, 0), Vector2(x + 1.2, 0), Vector2(x + 1.2, 1.2), Vector2(x, 1.2)], c)
		k.blob(L.SNOW, Vector3(x, 0.1, z + 1.2), Vector3(0.9, 0.5, 0.8), Color(0.94, 0.98, 1.0, 0.1), 7, 4)
	for s: float in [-1.0, 1.0]:
		for i in 4:
			var r := k.rng.randf_range(0.9, 1.7)
			k.blob(L.ROCK, Vector3(s * (w * 0.5 + 0.7), i * h * 0.24, 1.0 - i * 0.4), Vector3(r, h * 0.17, r), Color(0.66, 0.65, 0.64) * k.rng.randf_range(0.85, 1.05), 6, 4)
	for i in 3:
		var f := TownFx.smoke(2.6, Color(0.95, 0.98, 1.0, 0.8))
		f.position = k.xf * Vector3((i - 1) * w * 0.32, 0.6, 3.0)
		k.extra.append(f)


## 一圈立石：n 根高高低低的粗石柱，正中一塊平石（D 國祖墳）；r 半徑
static func menhirs(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 9)
	var r: float = o.get("r", 7.0)
	for i in n:
		var a := TAU * i / n
		var h := k.rng.randf_range(2.4, 3.8)
		var w := k.rng.randf_range(0.42, 0.62)
		k.push_at(Vector3(cos(a) * r, 0, sin(a) * r), 90.0 - rad_to_deg(a) + k.rng.randf_range(-8.0, 8.0))
		var lean := k.rng.randf_range(-0.16, 0.16)
		k.frustum(L.ROCK, Vector2(-w, -0.34), Vector2(w, 0.34), -0.6, Vector2(-w * 0.66 + lean, -0.22), Vector2(w * 0.6 + lean, 0.22), h, Color(0.74, 0.74, 0.76) * k.rng.randf_range(0.85, 1.1))
		k.col_box(Vector3(-w, -0.4, -0.35), Vector3(w, h, 0.35))
		k.pop()
	k.box(L.ROCK, Vector3(-1.3, -0.4, -0.7), Vector3(1.3, 0.75, 0.7), Color(0.80, 0.80, 0.82))
	k.col_box(Vector3(-1.3, -0.4, -0.7), Vector3(1.3, 0.75, 0.7))
