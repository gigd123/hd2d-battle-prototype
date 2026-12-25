class_name RoomPartsC
extends RefCounted
## C 國室內專屬的零件；名稱寫進 OWN 就優先於 RoomParts 的同名零件。寫法同 RoomParts。
## 風格：灰色野石厚牆、粗原木、低矮、獸皮鹿角、石砌火塘；不用藍色。跟 D 國的高屋頂木造長屋要一眼分得出來。
## 外殼 style 三種：c_field 野石牆＋原木柱與短樑（部落、旅店）、c_stone 粗琢石＋石壁柱（貴族騎士）、c_log 石牆腳＋橫疊原木（森林）。

const L := TownKit.L
const OWN := ["flags", "furrug", "pelt", "trophy", "throne", "ringfire", "kettle", "ovenfire", "frame", "pier", "lamp", "gear", "stretcher", "fishrack", "bunk",
	"saddles", "pool", "bear", "lowwall", "totem", "stump", "bales", "skiff", "banner", "bench"]
const SHELL := ["wall", "roof"]
const STONE := Color(0.72, 0.76, 0.84)
const BLOCK := Color(0.25, 0.28, 0.35)              # 大塊的石頭用灰泥的貼圖（素面、有裂縫），要壓暗才是石頭
const CLOTH := Color(0.115, 0.11, 0.11)
const WOOD := Color(0.86, 0.76, 0.68)
const BONE := Color(1.50, 1.36, 1.12)
## 毛皮：狼灰、熊褐、鹿棕、雪白、狐紅
const FURS := {"wolf": Color(0.29, 0.31, 0.36), "bear": Color(0.19, 0.125, 0.09), "deer": Color(0.46, 0.31, 0.20), "snow": Color(0.86, 0.90, 1.0), "fox": Color(0.56, 0.23, 0.10)}
## 一張獸皮的右半邊輪廓（頭在上），左半邊鏡射；從中心看出去不會自己擋到自己
const PELT := [Vector2(0, 1.0), Vector2(0.13, 0.95), Vector2(0.16, 0.78), Vector2(0.28, 0.66), Vector2(0.62, 0.80), Vector2(0.70, 0.68), Vector2(0.46, 0.42), Vector2(0.42, 0.0),
	Vector2(0.46, -0.36), Vector2(0.72, -0.66), Vector2(0.62, -0.80), Vector2(0.30, -0.62), Vector2(0.10, -0.72), Vector2(0.05, -1.0), Vector2(0, -1.02)]


# ---------------------------------------------------------------------------
# 外殼
# ---------------------------------------------------------------------------
static func wall(k: TownKit, r: Dictionary, side: String) -> void:
	var ln: float = r["w"] if side in ["n", "s"] else r["d"]
	var hl := ln * 0.5
	var h: float = r["h"]
	var st: String = r["style"]
	var bays: int = r.get("bays", {}).get(side, maxi(roundi(ln / 4.2), 1))
	k.col_box(Vector3(-hl - 0.6, 0, -0.6), Vector3(hl + 0.6, maxf(h, 4.0), 0.0))
	var lay: int = L.RUBBLE if st == "c_stone" else L.PAVE
	var foot: float = 1.5 if st == "c_log" else h
	RoomShell._face(k, lay, hl, 0, foot, STONE)
	k.frustum(lay, Vector2(-hl, 0), Vector2(hl, 0.34), 0, Vector2(-hl, 0), Vector2(hl, 0.10), 0.8, STONE * 0.90, false, "-z")
	# 凸出來的大石
	for i in int(ln * (0.5 if st == "c_log" else 1.3)):
		var x := k.rng.randf_range(-hl + 0.4, hl - 0.4)
		var y := k.rng.randf_range(0.8, foot - 0.5)
		var s := Vector2(k.rng.randf_range(0.18, 0.36), k.rng.randf_range(0.11, 0.18))
		k.box(L.PLASTER, Vector3(x - s.x, y - s.y, 0), Vector3(x + s.x, y + s.y, k.rng.randf_range(0.05, 0.12)), BLOCK * k.rng.randf_range(0.82, 1.08), -1, "-z")
	if st == "c_log":
		var n := roundi((h - foot) / 0.36)
		for i in n:
			_log(k, Vector3(-hl, foot + 0.18 + i * (h - foot) / n, 0.02), Vector3(hl, foot + 0.18 + i * (h - foot) / n, 0.02), 0.2, WOOD * (0.80 + 0.10 * (i % 2)))
	for i in bays + 1:
		var x := -hl + ln * i / bays
		if side == "s" and absf(x) < 1.6:
			continue
		if st == "c_stone":                              # 石壁柱托著短樑
			k.frustum(L.RUBBLE, Vector2(x - 0.6, 0), Vector2(x + 0.6, 0.78), 0, Vector2(x - 0.4, 0), Vector2(x + 0.4, 0.42), h - 0.7, STONE * 0.94, false, "-z")
			k.box(L.PLASTER, Vector3(x - 0.5, h - 0.72, 0), Vector3(x + 0.5, h - 0.46, 0.7), BLOCK * 1.06, -1, "-z")
			k.box(L.WOOD, Vector3(x - 0.17, h - 0.46, 0), Vector3(x + 0.17, h - 0.1, 1.15), WOOD * 0.8, 2, "-z")
		else:                                            # 原木柱、斜撐、鋸斷露出來的短樑
			_log(k, Vector3(x, 0, 0.2), Vector3(x, h, 0.2), 0.21, WOOD * 0.86)
			_log(k, Vector3(x, h - 0.32, 0), Vector3(x, h - 0.32, 1.7), 0.2, WOOD * 0.94)
			k.beam(Vector3(x, h - 1.35, 0.3), Vector3(x, h - 0.42, 1.2), 0.17, 0.19, WOOD * 0.8)
	if st != "c_log":
		_log(k, Vector3(-hl, h - 0.1, 0.06), Vector3(hl, h - 0.1, 0.06), 0.17, WOOD * 0.8)
	if st == "c_field":
		_log(k, Vector3(-hl, h * 0.56, 0.0), Vector3(hl, h * 0.56, 0.0), 0.14, WOOD * 0.78)
	# 牆頭（鏡頭在上面時看得到牆有多厚），積著雪
	k.box(lay, Vector3(-hl - 0.5, h - 0.02, -0.75), Vector3(hl + 0.5, h + 0.02, 0.0), STONE * 0.8, -1, "-y-z")
	var sx := -hl
	while sx < hl:
		var sw := minf(k.rng.randf_range(0.7, 1.8), hl - sx)
		k.box(L.SNOW, Vector3(sx, h, -0.75), Vector3(sx + sw, h + k.rng.randf_range(0.05, 0.13), -0.75 + k.rng.randf_range(0.30, 0.62)), Color(0.60, 0.64, 0.72), -1, "-y")
		sx += sw
	if side == "s":
		_door(k, r)
	for e: Array in r.get("windows", {}).get(side, []):
		_window(k, e, 0.20 if st == "c_log" else 0.0)


## 深窗：石框、木過樑、窗台積雪、冰柱
static func _window(k: TownKit, e: Array, z := 0.0) -> void:
	var s: float = e[3] if e.size() > 3 else 1.0
	var sz: Vector2 = (TownKit.DECOR[e[0]][1] as Rect2).size / 64.0 * s
	k.push_at(Vector3(e[1], e[2], z))            # z：原木牆比石牆凸，窗往外移才不會被原木蓋住
	for sg: float in [-1.0, 1.0]:
		for i in 3:
			var y0 := -sz.y + i * sz.y * 2.0 / 3.0
			k.box(L.PLASTER, Vector3(minf(sg * sz.x, sg * (sz.x + 0.24 + 0.08 * (i % 2))), y0, 0), Vector3(maxf(sg * sz.x, sg * (sz.x + 0.24 + 0.08 * (i % 2))), y0 + sz.y * 2.0 / 3.0 - 0.02, 0.30), BLOCK * (0.95 + 0.1 * (i % 2)), -1, "-z")
	k.box(L.WOOD, Vector3(-sz.x - 0.42, sz.y, 0), Vector3(sz.x + 0.42, sz.y + 0.24, 0.38), WOOD * 0.8, 0, "-z")
	k.box(L.PLASTER, Vector3(-sz.x - 0.34, -sz.y - 0.2, 0), Vector3(sz.x + 0.34, -sz.y, 0.42), BLOCK * 1.05, -1, "-z")
	k.blob(L.SNOW, Vector3(-sz.x * 0.2, -sz.y, 0.18), Vector3(sz.x * 0.85, 0.12, 0.16), Color.WHITE, 8, 3, true)
	k.decor(e[0], Vector3(0, 0, 0.04), Vector3.RIGHT, s, RoomShell.GLASS)
	for i in 4:
		var x := lerpf(-sz.x * 0.8, sz.x * 0.8, i / 3.0)
		k.tri(L.SNOW, Vector3(x - 0.05, sz.y, 0.32), Vector3(x + 0.05, sz.y, 0.32), Vector3(x, sz.y - k.rng.randf_range(0.12, 0.34), 0.32), Vector3.BACK, Vector2(0, 0), Vector2(0.1, 0), Vector2(0.05, 0.3), Color(0.80, 0.90, 1.0))
	k.pop()


## 門：粗木門框、兩邊掀開的擋風獸皮、門口帶進來的雪
static func _door(k: TownKit, r: Dictionary) -> void:
	var id: String = r.get("door", "arch_door")
	var s: float = r.get("door_scale", 1.2)
	var sz: Vector2 = (TownKit.DECOR[id][1] as Rect2).size / 32.0 * s
	k.decor(id, Vector3(0, sz.y * 0.5, 0.10), Vector3.RIGHT, s)
	var hw := sz.x * 0.5 + 0.12
	for sg: float in [-1.0, 1.0]:
		_log(k, Vector3(sg * hw, 0, 0.24), Vector3(sg * hw, sz.y + 0.1, 0.24), 0.2, WOOD * 0.8)
		for i in 3:                                      # 毛皮門簾收在兩邊
			var x := sg * (hw - 0.22 - i * 0.13)
			k.box(L.FELT, Vector3(x - 0.08, 0.35 + i * 0.22, 0.30 + 0.05 * (i % 2)), Vector3(x + 0.08, sz.y, 0.40 + 0.05 * (i % 2)), FURS["deer"] * (0.8 + 0.12 * (i % 2)), -1, "-z")
	_log(k, Vector3(-hw - 0.45, sz.y + 0.2, 0.26), Vector3(hw + 0.45, sz.y + 0.2, 0.26), 0.24, WOOD * 0.92)


static func roof(k: TownKit, r: Dictionary) -> void:
	var w: float = r["w"] * 0.5
	var d: float = r["d"] * 0.5
	var h: float = r["h"]
	var n := maxi(roundi(d * 2.0 / 2.2), 1)
	for i in n:
		var z := -d + d * 2.0 * (i + 0.5) / n
		_log(k, Vector3(-w, h - 0.12, z), Vector3(w, h - 0.12, z), 0.2, WOOD * 0.66)
	k.quad(L.PLANK, [Vector3(-w, h, -d), Vector3(w, h, -d), Vector3(w, h, d), Vector3(-w, h, d)], Vector3.DOWN, [Vector2(-w, -d), Vector2(w, -d), Vector2(w, d), Vector2(-w, d)], WOOD * 0.46)


## 圓木：a → b，兩端是鋸面
static func _log(k: TownKit, a: Vector3, b: Vector3, r: float, tint: Color) -> void:
	var y := (b - a).normalized()
	var x := y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.FORWARD).normalized()
	k.push(Transform3D(Basis(x, y, x.cross(y)), a))
	var ln := a.distance_to(b)
	const N := 7
	for i in N:
		var p := Vector3(sin(TAU * i / N) * r, 0, cos(TAU * i / N) * r)
		var q := Vector3(sin(TAU * (i + 1) / N) * r, 0, cos(TAU * (i + 1) / N) * r)
		var up := Vector3(0, ln, 0)
		var u := TAU * i / N * r
		var v := TAU * (i + 1) / N * r
		k.quad(L.WOOD, [p, q, q + up, p + up], (p + q).normalized(), [Vector2(0, u), Vector2(0, v), Vector2(ln, v), Vector2(ln, u)], tint)
		for e: Array in [[Vector3.ZERO, Vector3.DOWN], [up, Vector3.UP]]:
			k.tri(L.FELT, e[0], p + e[0], q + e[0], e[1], Vector2.ZERO, Vector2(p.x, p.z), Vector2(q.x, q.z), Color(0.86, 0.66, 0.46))
	k.pop()


# ---------------------------------------------------------------------------
# 地面
# ---------------------------------------------------------------------------
## 不規則的石板地：w × d，y 高度，cell 一塊多大；地板底色（泥）從縫裡露出來
static func flags(k: TownKit, o: Dictionary) -> void:
	var w: float = o["w"]
	var d: float = o["d"]
	var cell: float = o.get("cell", 1.15)
	var y: float = o.get("y", 0.0) + 0.012
	var tone: Color = o.get("c", Color(0.150, 0.170, 0.215))
	var nx := maxi(roundi(w / cell), 1)
	var nz := maxi(roundi(d / cell), 1)
	var pts := {}
	for i in nx + 1:
		for j in nz + 1:
			var p := Vector2(-w * 0.5 + w * i / nx, -d * 0.5 + d * j / nz)
			if i > 0 and i < nx:
				p.x += k.rng.randf_range(-0.24, 0.24) * cell
			if j > 0 and j < nz:
				p.y += k.rng.randf_range(-0.24, 0.24) * cell
			pts[Vector2i(i, j)] = p
	for i in nx:
		for j in nz:
			var q: Array[Vector2] = [pts[Vector2i(i, j)], pts[Vector2i(i + 1, j)], pts[Vector2i(i + 1, j + 1)], pts[Vector2i(i, j + 1)]]
			var m := (q[0] + q[1] + q[2] + q[3]) * 0.25
			var off := Vector2(k.rng.randf() * 4.0, k.rng.randf() * 4.0)
			var c := tone * k.rng.randf_range(0.78, 1.10)
			var v: Array = []
			var uv: Array = []
			for e in q:
				var s := e + (m - e).normalized() * 0.055
				v.append(Vector3(s.x, y, s.y))
				uv.append(s + off)
			k.quad(L.PLASTER, v, Vector3.UP, uv, c)


# ---------------------------------------------------------------------------
# 獸皮、鹿角
# ---------------------------------------------------------------------------
## 畫在自己的 XY 平面、朝 +Z：外圈深、裡面淺、背脊一條深色
static func _pelt(k: TownKit, s: float, c: Color) -> void:
	var out: Array[Vector2] = []
	for i in PELT.size() - 1:
		for j in 3:
			var p: Vector2 = (PELT[i] as Vector2).lerp(PELT[i + 1], j / 3.0)
			out.append(p * (k.rng.randf_range(0.94, 1.05) if i > 0 else 1.0))
	var full: Array[Vector2] = out.duplicate()
	full.append(PELT[-1])
	for i in range(out.size() - 1, 0, -1):
		full.append(Vector2(-out[i].x, out[i].y))
	for e: Array in [[Vector2(1, 1), 0.72, 0.0], [Vector2(0.80, 0.86), 1.0, 0.012], [Vector2(0.22, 0.72), 0.80, 0.024]]:
		var sc: Vector2 = e[0] * s
		for i in full.size():
			var a := full[i] * sc
			var b := full[(i + 1) % full.size()] * sc
			k.tri(L.FELT, Vector3(0, 0, e[2]), Vector3(a.x, a.y, e[2]), Vector3(b.x, b.y, e[2]), Vector3.BACK, Vector2.ZERO, a, b, c * e[1])


## 鋪在地上的獸皮：fur 見 FURS，s 大小（1 = 長 2 公尺）；head = 帶頭的熊皮
static func furrug(k: TownKit, o: Dictionary) -> void:
	if o.get("id", "") == "blanket":
		RoomParts.furrug(k, o)
		return
	var c: Color = FURS[o.get("fur", "wolf")]
	var s: float = o.get("s", 1.2)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, o.get("y", 0.0) + 0.035, 0)))
	_pelt(k, s, c)
	k.pop()
	if o.get("head", false):
		k.blob(L.FELT, Vector3(0, 0.14, -s * 0.98), Vector3(0.24, 0.17, 0.26) * s, c, 8, 5)
		k.blob(L.FELT, Vector3(0, 0.10, -s * 1.22), Vector3(0.12, 0.09, 0.14) * s, c * 1.25, 7, 4)
		for x: float in [-0.17, 0.17]:
			k.blob(L.FELT, Vector3(x * s, 0.28, -s * 0.90), Vector3(0.07, 0.07, 0.04) * s, c * 0.8, 6, 4)


## 釘在牆上的獸皮：y 中心高；frame = 繃在木框上
static func pelt(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 0.9)
	k.push_at(Vector3(0, o["y"], o.get("z", 0.24)))
	if o.get("frame", false):
		for sg: float in [-1.0, 1.0]:
			k.beam(Vector3(sg * s * 0.86, -s * 1.15, 0), Vector3(sg * s * 0.86, s * 1.15, 0), 0.08, 0.08, WOOD * 0.8)
			k.beam(Vector3(-s, sg * s * 1.08, 0), Vector3(s, sg * s * 1.08, 0), 0.08, 0.08, WOOD * 0.8)
	_pelt(k, s, FURS[o.get("fur", "wolf")])
	k.pop()


## 獵獲：木牌上的頭骨與立體鹿角；kind deer 分叉長角、elk 寬掌角；s 大小
static func trophy(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	k.push(Transform3D(Basis().scaled(Vector3.ONE * s), Vector3(0, o["y"], o.get("z", 0.2))))
	k.box(L.WOOD, Vector3(-0.2, -0.42, -0.1), Vector3(0.2, 0.2, 0.0), WOOD * 0.62, 1)
	_antlers(k, o.get("kind", "deer"))
	k.pop()


static func _antlers(k: TownKit, kind: String) -> void:
	k.blob(L.FELT, Vector3(0, 0.02, 0.10), Vector3(0.13, 0.15, 0.13), BONE, 7, 5)
	k.blob(L.FELT, Vector3(0, -0.20, 0.17), Vector3(0.075, 0.20, 0.09), BONE * 0.94, 7, 5)
	for x: float in [-0.065, 0.065]:
		k.blob(L.CLOTH, Vector3(x, 0.0, 0.215), Vector3(0.035, 0.045, 0.02), Color(0.10, 0.08, 0.08), 5, 3)
	for g: float in [-1.0, 1.0]:
		var pts: Array = [Vector3(0.09, 0.12, 0.08), Vector3(0.34, 0.24, 0.16), Vector3(0.58, 0.52, 0.22), Vector3(0.62, 0.92, 0.20), Vector3(0.48, 1.26, 0.14)] if kind == "deer" \
			else [Vector3(0.09, 0.10, 0.08), Vector3(0.40, 0.14, 0.16), Vector3(0.74, 0.30, 0.22), Vector3(1.02, 0.60, 0.20), Vector3(1.10, 0.92, 0.14)]
		for i in pts.size() - 1:
			var w := 0.085 - i * 0.014
			k.beam(pts[i] * Vector3(g, 1, 1), pts[i + 1] * Vector3(g, 1, 1), w, w, BONE)
			var t: Vector3 = [Vector3(0.10, 0.30, 0.18), Vector3(0.24, 0.20, 0.14), Vector3(0.28, 0.22, 0.05), Vector3(0.20, 0.26, 0.0)][i] if kind == "deer" else [Vector3(0.02, 0.26, 0.16), Vector3(-0.06, 0.42, 0.10), Vector3(-0.10, 0.46, 0.05), Vector3(-0.08, 0.34, 0.0)][i]
			k.beam(pts[i + 1] * Vector3(g, 1, 1), ((pts[i + 1] as Vector3) + t) * Vector3(g, 1, 1), w * 0.8, w * 0.8, BONE * 1.06)
			if kind == "elk" and i > 0:                  # 掌面：相鄰兩根叉之間整片填滿
				var t0: Vector3 = [Vector3.ZERO, Vector3(0.02, 0.26, 0.16), Vector3(-0.06, 0.42, 0.10), Vector3(-0.10, 0.46, 0.05)][i]
				var q: Array = [pts[i], pts[i + 1], (pts[i + 1] as Vector3) + t * 0.72, (pts[i] as Vector3) + t0 * 0.72]
				for sg: float in [-1.0, 1.0]:
					k.quad(L.FELT, q.map(func(v: Vector3) -> Vector3: return v * Vector3(g, 1, 1) + Vector3(0, 0, sg * 0.02)), Vector3(0, 0, sg), [Vector2(0, 0), Vector2(0.3, 0), Vector2(0.3, 0.3), Vector2(0, 0.3)], BONE * 0.94)


## 繃皮的架子（立在地上，前後都看得到）
static func stretcher(k: TownKit, o: Dictionary) -> void:
	for sg: float in [-1.0, 1.0]:
		_log(k, Vector3(sg * 0.85, 0, 0), Vector3(sg * 0.85, 2.2, 0), 0.06, WOOD)
		k.beam(Vector3(sg * 0.85, 0.0, -0.5), Vector3(sg * 0.85, 1.4, 0), 0.07, 0.07, WOOD * 0.8)
		_log(k, Vector3(-1.0, 1.15 + sg * 0.95, 0), Vector3(1.0, 1.15 + sg * 0.95, 0), 0.06, WOOD)
	k.push_at(Vector3(0, 1.15, 0.03))
	_pelt(k, 0.84, FURS[o.get("fur", "deer")])
	k.pop()
	k.push_at(Vector3(0, 1.15, -0.03), 180.0)
	_pelt(k, 0.84, FURS[o.get("fur", "deer")] * 0.8)
	k.pop()
	k.col_box(Vector3(-1.0, 0, -0.5), Vector3(1.0, 2.0, 0.1))


# ---------------------------------------------------------------------------
# 主座、柱、架
# ---------------------------------------------------------------------------
## 主座：kind log 部落（整塊原木、毛皮、鹿角）、stone 貴族（高背石座、灰布、家徽）、king 國王（石座＋原木背板＋大鹿角，兩派各取一半）
static func throne(k: TownKit, o: Dictionary) -> void:
	var kind: String = o.get("kind", "log")
	if kind == "log":
		k.box(L.WOOD, Vector3(-0.72, 0, -0.5), Vector3(0.72, 0.46, 0.48), WOOD * 0.72, 0, "-y")
		for i in 5:                                      # 靠背：一根根直立的粗木，中間高兩邊低
			var x := (i - 2) * 0.30
			_log(k, Vector3(x, 0.3, -0.46), Vector3(x, 2.0 - absf(x) * 0.7, -0.52), 0.155, WOOD * (0.80 + 0.08 * (i % 2)))
		for x: float in [-0.78, 0.78]:
			_log(k, Vector3(x, 0, 0.34), Vector3(x, 0.98, 0.34), 0.13, WOOD * 0.86)
			_log(k, Vector3(x, 0.92, -0.45), Vector3(x, 0.92, 0.55), 0.11, WOOD * 0.94)
	else:
		k.box(L.ASHLAR, Vector3(-0.8, 0, -0.55), Vector3(0.8, 0.48, 0.5), STONE * 0.92, -1, "-y")
		for x: float in [-0.8, 0.58]:
			k.box(L.ASHLAR, Vector3(x, 0.48, -0.5), Vector3(x + 0.22, 0.95, 0.46), STONE)
			k.box(L.ASHLAR, Vector3(x, 0.48, -0.62), Vector3(x + 0.22, 2.2, -0.36), STONE * 1.04)
			k.frustum(L.ASHLAR, Vector2(x, -0.62), Vector2(x + 0.22, -0.36), 2.2, Vector2(x + 0.09, -0.5), Vector2(x + 0.13, -0.48), 2.55, STONE, false)
		k.box(L.PLANK, Vector3(-0.58, 0.48, -0.6), Vector3(0.58, 2.1, -0.44), WOOD * 0.72)
		k.box(L.WOOD, Vector3(-0.62, 2.1, -0.62), Vector3(0.62, 2.28, -0.40), WOOD * 0.86, 0)
		if kind == "stone":
			k.box(L.CLOTH, Vector3(-0.44, 0.7, -0.44), Vector3(0.44, 2.0, -0.40), CLOTH * 1.2)
			k.decor("crest_c", Vector3(0, 1.55, -0.42), Vector3.RIGHT, 1.0, RoomShell.PAL["c"]["ink"])
	var fur: Color = FURS[o.get("fur", "wolf" if kind != "king" else "snow")]
	if kind != "stone":
		k.push(Transform3D(Basis(Vector3.RIGHT, -0.04), Vector3(0, 1.22, -0.30)))
		_pelt(k, 0.78, fur)
		k.pop()
	k.box(L.FELT, Vector3(-0.52, 0.46, -0.36), Vector3(0.52, 0.56, 0.5), fur * 0.95)
	k.box(L.FELT, Vector3(-0.44, 0.10, 0.49), Vector3(0.44, 0.56, 0.55), fur * 0.86)
	if kind != "stone":
		k.push(Transform3D(Basis().scaled(Vector3.ONE * (1.35 if kind == "king" else 0.95)), Vector3(0, 2.32 if kind == "king" else 2.05, -0.5)))
		_antlers(k, "elk" if kind == "king" else "deer")
		k.pop()
	k.col_box(Vector3(-0.9, 0, -0.6), Vector3(0.9, 1.6, 0.5))


## 木門架：兩根原木柱、上面一根樑（鏡頭在上面也留著），沿 x；span 柱距、h 樑高、out 樑伸出柱外多少
static func frame(k: TownKit, o: Dictionary) -> void:
	var s: float = o["span"] * 0.5
	var h: float = o["h"]
	var out: float = o.get("out", 0.7)
	for g: float in [-1.0, 1.0]:
		k.cyl(L.PAVE, Vector3(g * s, 0, 0), 0.46, 0.36, 0.34, 9, STONE)
		_log(k, Vector3(g * s, 0.3, 0), Vector3(g * s, h, 0), 0.23, WOOD * 0.9)
		if s > 1.4:
			k.beam(Vector3(g * (s - 0.1), h - 1.1, 0), Vector3(g * (s - 1.0), h - 0.1, 0), 0.15, 0.18, WOOD * 0.8)
		if o.get("lamp", false):
			k.push_at(Vector3(g * s, 0, 0.0))
			lamp(k, {"y": h * 0.62, "z": 0.22, "light": g < 0.0 and o.get("light", false)})
			k.pop()
		k.col_cyl(Vector3(g * s, 0, 0), 0.40, h)
	_log(k, Vector3(-s - out, h + 0.12, 0), Vector3(s + out, h + 0.12, 0), 0.22, WOOD)


## 石墩柱：下寬上窄的野石方墩；band = 纏一圈獸皮（部落）或掛灰布（noble）
static func pier(k: TownKit, o: Dictionary) -> void:
	var h: float = o["h"]
	var r: float = o.get("r", 0.62)
	var lay: int = L.RUBBLE if o.get("band", "") == "noble" else L.PAVE
	k.frustum(lay, Vector2(-r * 1.25, -r * 1.25), Vector2(r * 1.25, r * 1.25), 0, Vector2(-r, -r), Vector2(r, r), 0.8, STONE * 0.9, false)
	k.frustum(lay, Vector2(-r, -r), Vector2(r, r), 0.8, Vector2(-r * 0.86, -r * 0.86), Vector2(r * 0.86, r * 0.86), h - 0.3, STONE, false)
	k.box(L.PLASTER, Vector3(-r * 1.15, h - 0.3, -r * 1.15), Vector3(r * 1.15, h, r * 1.15), BLOCK * 1.05)
	var band: String = o.get("band", "")
	for i in 4:
		k.push_at(Vector3.ZERO, i * 90.0)
		if band == "noble":
			k.box(L.CLOTH, Vector3(-r * 0.5, h * 0.36, r * 0.85), Vector3(r * 0.5, h * 0.82, r * 0.98), CLOTH, -1, "-z")
			k.decor("crest_c", Vector3(0, h * 0.60, r * 0.98), Vector3.RIGHT, r * 1.2, RoomShell.PAL["c"]["ink"])
		elif band != "":
			k.box(L.FELT, Vector3(-r * 0.98, h * 0.50, r * 0.82), Vector3(r * 0.98, h * 0.62, r * 1.02), FURS[band] * (0.85 + 0.1 * (i % 2)), -1, "-z")
		k.pop()
	k.col_box(Vector3(-r, 0, -r) * 1.15, Vector3(r, h / 1.15, r) * 1.15)


## 鐵燈籠（掛在牆上或柱上）：y 高；light = 真的打光
static func lamp(k: TownKit, o: Dictionary) -> void:
	var y: float = o["y"]
	var z: float = o.get("z", 0.25)
	k.beam(Vector3(0, y + 0.34, z - 0.2), Vector3(0, y + 0.34, z + 0.26), 0.05, 0.05, TownKit.IRON, L.ROCK)
	k.push_at(Vector3(0, y, z + 0.2))
	k.box(L.CLOTH, Vector3(-0.08, -0.14, -0.08), Vector3(0.08, 0.12, 0.08), Color(0.80, 0.34, 0.09, 0.0))
	for g: float in [-1.0, 1.0]:
		k.box(L.ROCK, Vector3(-0.12, g * 0.15 - 0.02, -0.12), Vector3(0.12, g * 0.15 + 0.02, 0.12), TownKit.IRON)
		for e: float in [-1.0, 1.0]:
			k.box(L.ROCK, Vector3(g * 0.105 - 0.015, -0.15, e * 0.105 - 0.015), Vector3(g * 0.105 + 0.015, 0.15, e * 0.105 + 0.015), TownKit.IRON)
	k.cyl(L.ROCK, Vector3(0, 0.17, 0), 0.13, 0.0, 0.14, 4, TownKit.IRON)
	k.pop()
	if o.get("light", false):
		RoomParts.light(k, Vector3(0, y + 0.1, z + 0.7), Color(1.0, 0.68, 0.36), o.get("e", 1.6), o.get("range", 6.0))


## 掛旗：灰布、毛邊，上面是 C 國徽記；沿用共用做法，下緣改成一排毛皮
static func banner(k: TownKit, o: Dictionary) -> void:
	if not o.has("c"):
		o["c"] = CLOTH
	RoomParts.banner(k, o)
	var w: float = o.get("w", 1.3) * 0.5
	if not o.get("free", false):
		k.box(L.FELT, Vector3(-w - 0.05, o["y"] - 0.02, 0.10), Vector3(w + 0.05, o["y"] + 0.14, 0.24), FURS["wolf"])


## 部落木雕柱：熊、鹿、狼的簡化頭像疊在一起（原創圖案，不照真實民族的樣式）
static func totem(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 3.2)
	_log(k, Vector3.ZERO, Vector3(0, h, 0), 0.26, WOOD * 0.86)
	var n := int(h / 1.0)
	for i in n:
		var y := 0.55 + i * 0.95
		k.box(L.WOOD, Vector3(-0.31, y + 0.28, -0.31), Vector3(0.31, y + 0.38, 0.31), WOOD * 0.6, 0)
		k.frustum(L.WOOD, Vector2(-0.15, 0.2), Vector2(0.15, 0.46), y - 0.16, Vector2(-0.10, 0.2), Vector2(0.10, 0.34), y + 0.12, WOOD * 1.1, false)
		for x: float in [-0.13, 0.13]:
			k.box(L.CLOTH, Vector3(x - 0.04, y + 0.12, 0.2), Vector3(x + 0.04, y + 0.2, 0.27), Color(0.12, 0.10, 0.10))
			if i % 2 == 0:
				k.beam(Vector3(x * 1.4, y + 0.2, 0), Vector3(x * 2.6, y + 0.52, 0), 0.09, 0.12, WOOD)
	k.push_at(Vector3(0, h - 0.05, 0))
	_antlers(k, "deer")
	k.pop()
	k.col_cyl(Vector3.ZERO, 0.32, h)


## 樹墩小凳
static func stump(k: TownKit, o: Dictionary) -> void:
	var h: float = o.get("h", 0.46)
	_log(k, Vector3.ZERO, Vector3(0, h, 0), o.get("r", 0.27), WOOD * 0.9)
	k.col_cyl(Vector3.ZERO, o.get("r", 0.27), h)


# ---------------------------------------------------------------------------
# 火
# ---------------------------------------------------------------------------
## 圓形大火塘：r 半徑；野石圍一圈，裡面堆柴
static func ringfire(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 1.5)
	k.cyl(L.SOIL, Vector3.ZERO, r, r, 0.10, 14, Color(0.40, 0.38, 0.38))
	var n := roundi(TAU * r / 0.52)
	for i in n:
		k.push_at(Vector3.ZERO, 360.0 * i / n)
		var hh := 0.42 + k.rng.randf_range(-0.05, 0.07)
		k.box(L.PLASTER, Vector3(-0.27, 0, r - 0.16), Vector3(0.25, hh, r + 0.24), BLOCK * k.rng.randf_range(0.82, 1.08), -1, "-y")
		k.pop()
	for i in 7:
		var a := TAU * i / 7.0
		k.beam(Vector3(sin(a) * r * 0.62, 0.08, cos(a) * r * 0.62), Vector3(-sin(a) * 0.1, 0.72, -cos(a) * 0.1), 0.15, 0.15, Color(0.46, 0.36, 0.30))
	k.cyl(L.HAY, Vector3(0, 0.08, 0), r * 0.62, r * 0.3, 0.12, 9, Color(1.0, 0.34, 0.10, 0.0))
	RoomParts._fire(k, Vector3(0, 0.36, 0), o.get("fire", 1.1))
	RoomParts.light(k, Vector3(0, 1.6, 0), Color(1.0, 0.60, 0.28), o.get("e", 5.0), o.get("range", 13.0), true)
	k.col_cyl(Vector3.ZERO, r + 0.24, 0.9)


## 旅店的方形石灶，大鐵鍋用鐵鍊吊在樑下：top 樑高（自己帶一副木架，span 寬）
static func kettle(k: TownKit, o: Dictionary) -> void:
	var r: float = o.get("r", 1.0)
	var top: float = o.get("top", 3.2)
	k.box(L.SOIL, Vector3(-r, 0, -r), Vector3(r, 0.34, r), Color(0.40, 0.38, 0.38), -1, "-y")
	for i in 4:
		k.push_at(Vector3.ZERO, i * 90.0)
		for j in 5:
			for row in 2:
				var x := -r - 0.18 + (j + 0.5 * (row % 2)) * (r * 2.0 + 0.2) / 5.0
				k.box(L.PLASTER, Vector3(x, row * 0.27, r - 0.1), Vector3(x + r * 0.41, row * 0.27 + 0.26, r + 0.26), BLOCK * k.rng.randf_range(0.80, 1.08), -1, "-y")
		k.pop()
	RoomParts._logs(k, Vector3(0, 0.34, 0), 0.55)
	RoomParts._fire(k, Vector3(0, 0.5, 0), 0.85)
	RoomParts.light(k, Vector3(0, 1.0, 1.1), Color(1.0, 0.60, 0.28), o.get("e", 4.6), o.get("range", 11.0), true)
	for g: float in [-1.0, 1.0]:                             # 鍋與鐵鍊
		k.beam(Vector3(g * 0.44, 1.45, 0), Vector3(0, 1.95, 0), 0.05, 0.05, TownKit.IRON, L.ROCK)
	for i in int((top - 1.95) / 0.16):
		var y := 1.95 + i * 0.16
		k.box(L.ROCK, Vector3(-0.06 if i % 2 else -0.02, y, -0.02 if i % 2 else -0.06), Vector3(0.06 if i % 2 else 0.02, y + 0.13, 0.02 if i % 2 else 0.06), TownKit.IRON)
	k.cyl(L.ROCK, Vector3(0, 0.92, 0), 0.28, 0.52, 0.30, 12, Color(0.34, 0.34, 0.38))
	k.cyl(L.ROCK, Vector3(0, 1.22, 0), 0.52, 0.44, 0.24, 12, Color(0.38, 0.38, 0.42), false)
	k.cyl(L.ROCK, Vector3(0, 1.42, 0), 0.50, 0.50, 0.05, 12, Color(0.46, 0.46, 0.50), false)
	k.cyl(L.HAY, Vector3(0, 1.36, 0), 0.43, 0.43, 0.02, 12, Color(0.84, 0.56, 0.34))
	var st := TownFx.smoke(0.26, Color(0.86, 0.84, 0.80, 0.6))
	st.position = k.xf * Vector3(0, 1.5, 0)
	k.extra.append(st)
	k.col_box(Vector3(-r - 0.26, 0, -r - 0.26), Vector3(r + 0.26, 1.4, r + 0.26))


## 靠牆的石砌圓頂爐（參考圖左邊那座的意思，自己重排）：大石拱口、下面放柴
static func ovenfire(k: TownKit, o: Dictionary) -> void:
	var s: float = o.get("s", 1.0)
	var top: float = o.get("top", 4.0)
	k.push(Transform3D(Basis().scaled(Vector3.ONE * s), Vector3.ZERO))
	k.box(L.PAVE, Vector3(-1.25, 0, 0), Vector3(1.25, 0.72, 1.45), STONE * 0.92, -1, "-y-z")
	k.box(L.PLASTER, Vector3(-1.35, 0.72, 0), Vector3(1.35, 0.88, 1.6), BLOCK * 1.05, -1, "-z")
	k.box(L.CLOTH, Vector3(-0.55, 0.12, 1.44), Vector3(0.55, 0.62, 1.46), Color(0.10, 0.08, 0.08), -1, "-z")
	for i in 5:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(-0.4 + i * 0.2, 0.24 + 0.12 * (i % 2), 1.0)))
		k.cyl(L.WOOD, Vector3.ZERO, 0.095, 0.095, 0.56, 6, WOOD * (0.9 + 0.1 * (i % 2)))
		k.pop()
	const N := 7
	for i in N:                                              # 拱口的大石
		var a := PI * (i + 0.5) / N
		k.push(Transform3D(Basis(Vector3.BACK, a - PI * 0.5), Vector3(cos(a) * 0.72, 0.92 + sin(a) * 0.72, 0)))
		k.box(L.PLASTER, Vector3(-0.19, -0.16, 0.3), Vector3(0.19, 0.22, 1.36), BLOCK * (0.9 + 0.12 * (i % 2)))
		k.pop()
	k.blob(L.PAVE, Vector3(0, 0.88, 0.55), Vector3(1.12, 1.12, 0.72), STONE * 0.94, 12, 5, true)
	k.box(L.CLOTH, Vector3(-0.56, 0.88, 1.22), Vector3(0.56, 1.42, 1.27), Color(0.16, 0.09, 0.07), -1, "-z")
	k.frustum(L.PAVE, Vector2(-0.6, 0), Vector2(0.6, 0.85), 1.7, Vector2(-0.42, 0), Vector2(0.42, 0.55), top / s, STONE * 0.9, false, "-z")
	k.box(L.HAY, Vector3(-0.45, 0.88, 1.0), Vector3(0.45, 0.98, 1.34), Color(1.0, 0.36, 0.10, 0.0))
	k.pop()
	RoomParts._fire(k, Vector3(0, 1.0, 1.32) * s, 0.55)
	RoomParts.light(k, Vector3(0, 1.4, 2.2) * s, Color(1.0, 0.58, 0.26), o.get("e", 4.0), o.get("range", 9.0), o.get("shadow", false))
	k.col_box(Vector3(-1.3, 0, 0) * s, Vector3(1.3, 2.2, 1.55) * s)


# ---------------------------------------------------------------------------
# 雪地裡的家當
# ---------------------------------------------------------------------------
## 掛在牆上的裝備：kind snowshoes 雪鞋、skis 滑雪板、bows 弓與箭袋、spears 獵矛、axes 斧、harness 鹿具
static func gear(k: TownKit, o: Dictionary) -> void:
	var y: float = o.get("y", 1.9)
	k.push_at(Vector3(0, y, o.get("z", 0.26)))
	match o["kind"]:
		"snowshoes":
			for g: float in [-1.0, 1.0]:
				k.push(Transform3D(Basis(Vector3.BACK, g * 0.12), Vector3(g * 0.34, 0, 0)))
				var pts: Array[Vector3] = []
				for i in 13:
					var a := TAU * i / 12.0
					pts.append(Vector3(sin(a) * 0.22 * (1.0 + 0.2 * cos(a)), cos(a) * 0.52, 0))
				for i in 12:
					k.beam(pts[i], pts[i + 1], 0.05, 0.05, WOOD * 1.2)
				k.beam(Vector3(0, -0.5, 0), Vector3(0, -0.85, 0), 0.06, 0.05, WOOD * 1.2)
				for i in 5:
					var yy := -0.34 + i * 0.17
					k.beam(Vector3(-0.2, yy, 0), Vector3(0.2, yy + 0.1, 0), 0.02, 0.02, BONE * 0.7, L.CLOTH)
					k.beam(Vector3(-0.2, yy + 0.1, 0), Vector3(0.2, yy, 0), 0.02, 0.02, BONE * 0.7, L.CLOTH)
				k.pop()
		"skis":
			for g: float in [-1.0, 1.0]:
				k.beam(Vector3(g * 0.42, -1.1, 0.02 * g), Vector3(-g * 0.30, 1.0, 0.02 * g), 0.05, 0.15, WOOD * 1.1)
				k.beam(Vector3(-g * 0.30, 1.0, 0.02 * g), Vector3(-g * 0.36, 1.2, 0.18), 0.05, 0.13, WOOD * 1.1)
		"bows":
			for b in 2:
				var x := -0.45 + b * 0.36
				for i in 6:
					var f := func(t: float) -> Vector3: return Vector3(x - 0.26 * sin(t * PI), (t - 0.5) * 1.7, 0)
					k.beam(f.call(i / 6.0), f.call((i + 1) / 6.0), 0.05, 0.06, WOOD * 0.9)
				k.beam(Vector3(x, -0.85, 0), Vector3(x, 0.85, 0), 0.015, 0.015, BONE * 0.8, L.CLOTH)
			for g: float in [0.24, 0.62]:
				k.cyl(L.FELT, Vector3(g, -0.55, 0.04), 0.09, 0.12, 0.8, 7, FURS["fox"] * 0.6)
				for i in 4:
					k.beam(Vector3(g + (i - 1.5) * 0.04, 0.2, 0.04), Vector3(g + (i - 1.5) * 0.06, 0.52, 0.04), 0.02, 0.02, WOOD * 1.3)
					k.box(L.CLOTH, Vector3(g + (i - 1.5) * 0.06 - 0.025, 0.42, 0.02), Vector3(g + (i - 1.5) * 0.06 + 0.025, 0.56, 0.06), Color(0.86, 0.84, 0.80))
		"spears":
			k.box(L.WOOD, Vector3(-0.8, 0.1, -0.05), Vector3(0.8, 0.22, 0.08), WOOD * 0.7, 0)
			for i in 5:
				var x := -0.62 + i * 0.31
				k.beam(Vector3(x, -y + 0.05, 0.12), Vector3(x, 0.72, 0.04), 0.05, 0.05, WOOD * 1.1)
				k.frustum(L.METAL, Vector2(x - 0.07, 0.02), Vector2(x + 0.07, 0.06), 0.72, Vector2(x - 0.01, 0.03), Vector2(x + 0.01, 0.05), 1.08, Color(1.3, 1.3, 1.36), false)
		"axes":
			for g: float in [-1.0, 1.0]:
				k.beam(Vector3(g * 0.55, -0.72, 0.03 * g), Vector3(-g * 0.42, 0.62, 0.03 * g), 0.06, 0.06, WOOD)
				k.push(Transform3D(Basis(Vector3.BACK, g * 0.63), Vector3(-g * 0.38, 0.56, 0.03 * g)))
				k.frustum(L.METAL, Vector2(minf(0, -g * 0.34), -0.04), Vector2(maxf(0, -g * 0.34), 0.04), -0.17, Vector2(minf(0, -g * 0.34), -0.03), Vector2(maxf(0, -g * 0.34), 0.03), 0.17, Color(1.2, 1.2, 1.26), false)
				k.pop()
		"harness":
			for i in 3:
				var x := (i - 1) * 0.5
				for j in 10:
					var a := TAU * j / 10.0
					var b := TAU * (j + 1) / 10.0
					k.beam(Vector3(x + sin(a) * 0.2, -0.1 + cos(a) * 0.3, 0), Vector3(x + sin(b) * 0.2, -0.1 + cos(b) * 0.3, 0), 0.07, 0.06, Color(0.58, 0.36, 0.24), L.FELT)
				k.cyl(L.GOLD, Vector3(x, -0.48, 0.02), 0.07, 0.03, 0.1, 6, Color(0.9, 0.8, 0.6))
			k.box(L.WOOD, Vector3(-0.8, 0.2, -0.05), Vector3(0.8, 0.3, 0.06), WOOD * 0.7, 0)
	k.pop()


## 曬魚、燻魚架：立在地上，w 寬
static func fishrack(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 2.6) * 0.5
	for g: float in [-1.0, 1.0]:
		for z: float in [-0.4, 0.4]:
			k.beam(Vector3(g * w, 0, z), Vector3(g * w, 2.05, 0), 0.08, 0.08, WOOD * 0.9)
	for y: float in [1.15, 1.95]:
		_log(k, Vector3(-w - 0.15, y, 0), Vector3(w + 0.15, y, 0), 0.045, WOOD)
		var n := int(w * 2.0 / 0.24)
		for i in n:
			var x := -w + 0.12 + i * 0.24
			var c := Color(0.86, 0.66, 0.50) * k.rng.randf_range(0.8, 1.15)
			k.blob(L.FELT, Vector3(x, y - 0.32, 0.0), Vector3(0.05, 0.25, 0.085), c, 6, 5)
			k.tri(L.FELT, Vector3(x, y - 0.52, 0), Vector3(x, y - 0.68, -0.09), Vector3(x, y - 0.68, 0.09), Vector3.RIGHT, Vector2.ZERO, Vector2(0.1, 0.1), Vector2(0.1, 0), c)
			k.tri(L.FELT, Vector3(x, y - 0.52, 0), Vector3(x, y - 0.68, -0.09), Vector3(x, y - 0.68, 0.09), Vector3.LEFT, Vector2.ZERO, Vector2(0.1, 0.1), Vector2(0.1, 0), c)
	k.col_box(Vector3(-w - 0.1, 0, -0.35), Vector3(w + 0.1, 1.9, 0.35))


## 靠牆的雙層通鋪：w 寬
static func bunk(k: TownKit, o: Dictionary) -> void:
	var w: float = o.get("w", 2.2) * 0.5
	for g: float in [-1.0, 1.0]:
		for z: float in [0.12, 1.12]:
			_log(k, Vector3(g * w, 0, z), Vector3(g * w, 2.1, z), 0.075, WOOD * 0.86)
	for i in 2:
		var y := 0.45 + i * 1.05
		k.box(L.PLANK, Vector3(-w, y - 0.1, 0.06), Vector3(w, y, 1.16), WOOD * 0.8)
		k.box(L.FELT, Vector3(-w + 0.1, y, 0.12), Vector3(w - 0.1, y + 0.10, 1.12), FURS[["bear", "deer"][(i + int(o.get("k", 0))) % 2]])
		k.blob(L.CLOTH, Vector3(-w + 0.35, y + 0.12, 0.6), Vector3(0.2, 0.1, 0.36), Color(0.74, 0.72, 0.68), 7, 4)
	k.col_box(Vector3(-w - 0.05, 0, 0), Vector3(w + 0.05, 2.0, 1.2))


## 鹿鞍架：n 副
static func saddles(k: TownKit, o: Dictionary) -> void:
	var n: int = o.get("n", 3)
	var w := n * 0.95 * 0.5
	_log(k, Vector3(-w, 0.95, 0), Vector3(w, 0.95, 0), 0.10, WOOD * 0.9)
	for g: float in [-1.0, 1.0]:
		for z: float in [-0.4, 0.4]:
			k.beam(Vector3(g * (w - 0.1), 0, z), Vector3(g * (w - 0.1), 0.95, 0), 0.09, 0.09, WOOD * 0.8)
	for i in n:
		k.push_at(Vector3((i + 0.5 - n * 0.5) * 0.95, 0.98, 0))
		var fur: Color = FURS[["wolf", "deer", "bear"][i % 3]]
		var hide := Color(0.34, 0.17, 0.09)
		for g: float in [-1.0, 1.0]:                     # 墊毯、皮鞍側片、腳蹬
			k.quad(L.FELT, [Vector3(-0.36, 0.08, g * 0.06), Vector3(0.36, 0.08, g * 0.06), Vector3(0.36, -0.50, g * 0.44), Vector3(-0.36, -0.50, g * 0.44)], Vector3(0, 0.5, g), [Vector2(0, 0), Vector2(0.7, 0), Vector2(0.7, 0.7), Vector2(0, 0.7)], fur)
			k.quad(L.FELT, [Vector3(-0.24, 0.12, g * 0.07), Vector3(0.24, 0.12, g * 0.07), Vector3(0.17, -0.30, g * 0.37), Vector3(-0.17, -0.30, g * 0.37)], Vector3(0, 0.5, g), [Vector2(0, 0), Vector2(0.5, 0), Vector2(0.5, 0.5), Vector2(0, 0.5)], hide)
			k.box(L.FELT, Vector3(-0.025, -0.62, g * 0.42 - 0.015), Vector3(0.025, -0.28, g * 0.42 + 0.015), hide * 0.7)
			k.box(L.ROCK, Vector3(-0.08, -0.66, g * 0.42 - 0.03), Vector3(0.08, -0.62, g * 0.42 + 0.03), TownKit.IRON)
		k.box(L.FELT, Vector3(-0.26, 0.08, -0.13), Vector3(0.26, 0.15, 0.13), hide * 1.2)
		k.frustum(L.FELT, Vector2(-0.30, -0.16), Vector2(-0.22, 0.16), 0.08, Vector2(-0.32, -0.08), Vector2(-0.26, 0.08), 0.34, hide * 0.9, false)
		k.frustum(L.FELT, Vector2(0.22, -0.18), Vector2(0.30, 0.18), 0.08, Vector2(0.28, -0.12), Vector2(0.34, 0.12), 0.30, hide * 0.9, false)
		k.pop()
	k.col_box(Vector3(-w, 0, -0.45), Vector3(w, 1.1, 0.45))


## 長凳：fur = 鋪獸皮（顏色輪流）
static func bench(k: TownKit, o: Dictionary) -> void:
	var fur: bool = o.get("fur", false)
	o["fur"] = false
	RoomParts.bench(k, o)
	if fur:
		var ln: float = o.get("ln", 2.0) * 0.5
		var c: Color = FURS[["wolf", "bear", "deer"][k.rng.randi() % 3]]
		k.box(L.FELT, Vector3(-ln * 0.8, 0.46, -0.21), Vector3(ln * 0.8, 0.51, 0.21), c)
		for g: float in [-1.0, 1.0]:                     # 垂下來的邊，長短不齊
			for i in 5:
				var x := lerpf(-ln * 0.8, ln * 0.8, i / 5.0)
				k.box(L.FELT, Vector3(x, 0.46 - k.rng.randf_range(0.08, 0.20), g * 0.21 - 0.015), Vector3(x + ln * 0.32, 0.50, g * 0.21 + 0.015), c * 0.86)


## 乾草捆（室內版，用共用的草捆）
static func bales(k: TownKit, _o: Dictionary) -> void:
	for p: Vector3 in [Vector3(-0.6, 0, 0), Vector3(0.62, 0, 0.06), Vector3(0, 0.55, 0)]:
		k.push_at(p, k.rng.randf_range(-7, 7))
		k.box(L.HAY, Vector3(-0.57, 0, -0.36), Vector3(0.57, 0.54, 0.36), Color(0.36, 0.31, 0.24) * k.rng.randf_range(0.86, 1.0), -1, "-y")
		k.pop()
	k.col_box(Vector3(-1.2, 0, -0.4), Vector3(1.2, 1.1, 0.4))


## 溫泉池：rx、rz 半徑；石頭圍邊、水面冒著熱氣。人走不進去
static func pool(k: TownKit, o: Dictionary) -> void:
	var rx: float = o["rx"]
	var rz: float = o["rz"]
	var n := roundi(PI * (rx + rz) / 0.62)
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var p := Vector3(sin(a) * rx, 0.26, cos(a) * rz)
		var q := Vector3(sin(b) * rx, 0.26, cos(b) * rz)
		k.tri(L.WATER, Vector3(0, 0.26, 0), p, q, Vector3.UP, Vector2.ZERO, Vector2(p.x, p.z), Vector2(q.x, q.z), Color(1.05, 1.16, 1.08))
		k.push_at((p + q) * 0.5 * Vector3(1, 0, 1), rad_to_deg(atan2(p.z - q.z, q.x - p.x)) + 180.0)
		var hh := 0.44 + k.rng.randf_range(-0.06, 0.08)
		var wd := p.distance_to(q) * 0.52
		k.box(L.PLASTER, Vector3(-wd, 0, -0.30), Vector3(wd, hh, 0.32), BLOCK * k.rng.randf_range(0.80, 1.08), -1, "-y")
		k.pop()
		if i % maxi(n / 5, 1) == 0:
			var st := TownFx.smoke(0.75, Color(0.80, 0.82, 0.84, 0.42))
			st.position = k.xf * Vector3(sin(a) * rx * 0.55, 0.3, cos(a) * rz * 0.55)
			k.extra.append(st)
	var pts := PackedVector3Array()
	for i in 14:
		for y: float in [0.0, 0.8]:
			pts.append(Vector3(sin(TAU * i / 14.0) * (rx + 0.3), y, cos(TAU * i / 14.0) * (rz + 0.3)))
	k.col_hull(pts)


## 站立的大熊標本（雪熊部落、王廳）：fur 毛色
static func bear(k: TownKit, o: Dictionary) -> void:
	var c: Color = FURS[o.get("fur", "bear")]
	var s: float = o.get("s", 1.0)
	k.push(Transform3D(Basis().scaled(Vector3.ONE * s), Vector3.ZERO))
	k.cyl(L.PLASTER, Vector3.ZERO, 0.85, 0.78, 0.22, 10, BLOCK * 0.9)
	k.blob(L.FELT, Vector3(0, 1.10, 0), Vector3(0.52, 0.78, 0.44), c, 10, 7)
	k.blob(L.FELT, Vector3(0, 1.72, 0.02), Vector3(0.44, 0.44, 0.38), c * 1.05, 10, 6)
	k.blob(L.FELT, Vector3(0, 2.26, 0.10), Vector3(0.28, 0.27, 0.27), c * 1.08, 9, 6)
	k.blob(L.FELT, Vector3(0, 2.18, 0.36), Vector3(0.13, 0.11, 0.18), c * 1.35, 7, 5)
	k.blob(L.CLOTH, Vector3(0, 2.24, 0.53), Vector3(0.05, 0.04, 0.04), Color(0.08, 0.07, 0.07), 5, 3)
	for g: float in [-1.0, 1.0]:
		k.blob(L.FELT, Vector3(g * 0.21, 2.49, 0.04), Vector3(0.09, 0.09, 0.05), c * 0.86, 6, 4)
		k.blob(L.CLOTH, Vector3(g * 0.11, 2.32, 0.33), Vector3(0.03, 0.03, 0.03), Color(0.08, 0.07, 0.07), 5, 3)
		k.blob(L.FELT, Vector3(g * 0.30, 0.50, 0.08), Vector3(0.23, 0.44, 0.28), c * 0.92, 8, 5)
		k.blob(L.FELT, Vector3(g * 0.32, 0.30, 0.24), Vector3(0.18, 0.10, 0.30), c * 0.84, 7, 4)
		k.beam(Vector3(g * 0.42, 1.84, 0.06), Vector3(g * 0.66, 1.52, 0.42), 0.24, 0.24, c * 0.96, L.FELT)
		k.beam(Vector3(g * 0.66, 1.52, 0.42), Vector3(g * 0.60, 1.74, 0.76), 0.20, 0.20, c * 0.90, L.FELT)
		for i in 3:
			k.beam(Vector3(g * 0.60 + (i - 1) * 0.07, 1.78, 0.78), Vector3(g * 0.60 + (i - 1) * 0.07, 1.74, 0.92), 0.025, 0.025, BONE)
	k.pop()
	k.col_cyl(Vector3.ZERO, 0.85 * s, 2.4 * s)


## 室內的矮石牆：隔出角落；沿 x，ln 長、h 高
static func lowwall(k: TownKit, o: Dictionary) -> void:
	var ln: float = o["ln"] * 0.5
	var h: float = o.get("h", 1.15)
	k.frustum(L.PAVE, Vector2(-ln, -0.34), Vector2(ln, 0.34), 0, Vector2(-ln, -0.24), Vector2(ln, 0.24), h, STONE * 0.94, false)
	k.box(L.PLASTER, Vector3(-ln - 0.06, h, -0.32), Vector3(ln + 0.06, h + 0.14, 0.32), BLOCK * 1.05)
	k.col_box(Vector3(-ln, 0, -0.34), Vector3(ln, h + 0.1, 0.34))


## 翻過來的小冰釣船，架在木墩上當桌子（霜湖鎮）：客人坐兩側
static func skiff(k: TownKit, o: Dictionary) -> void:
	var ln: float = o.get("ln", 4.6) * 0.5
	const N := 8
	var hull := func(i: int, a: float) -> Vector3:
		var t := float(i) / N * 2.0 - 1.0
		var b := 0.68 * (1.0 - pow(absf(t), 2.4))
		return Vector3(t * ln, 0.42 + 0.46 * sin(a) * (1.0 - 0.35 * pow(absf(t), 2.0)), b * cos(a) + 0.001)
	for i in N:
		for j in 6:
			var a0 := PI * j / 6.0
			var a1 := PI * (j + 1) / 6.0
			var p: Array = [hull.call(i, a0), hull.call(i + 1, a0), hull.call(i + 1, a1), hull.call(i, a1)]
			k.quad(L.WOOD, p, Vector3(0, sin((a0 + a1) * 0.5) + 0.05, cos((a0 + a1) * 0.5)), [Vector2(p[0].x, j * 0.3), Vector2(p[1].x, j * 0.3), Vector2(p[2].x, (j + 1) * 0.3), Vector2(p[3].x, (j + 1) * 0.3)], WOOD * (0.84 + 0.12 * (j % 2)))
	k.box(L.WOOD, Vector3(-ln, 0.86, -0.05), Vector3(ln, 0.95, 0.05), WOOD * 0.72, 0)
	for x: float in [-ln * 0.55, ln * 0.55]:
		k.box(L.WOOD, Vector3(x - 0.12, 0, -0.5), Vector3(x + 0.12, 0.45, 0.5), WOOD * 0.66, 2, "-y")
	for i in 3:
		RoomParts._candle(k, Vector3((i - 1) * ln * 0.5, 0.94, 0.0), 0.16)
	k.col_box(Vector3(-ln, 0, -0.66), Vector3(ln, 0.9, 0.66))
