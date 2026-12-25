class_name TownTerrain
extends BattleTerrain
## 據點實景的地形：沿用戰場的高度圖、碰撞與「人、馬問高度」的介面，只換掉起伏、障礙與樹的來源（都從格局資料來）。
## 另外產生 paint 圖：哪裡是泥路、鋪石、田、乾草（town_ground.gdshader 與草叢都看它）。

const PAINT_PX := 3                      # 一公尺幾個像素
const CH := {"dirt": 0, "pave": 1, "soil": 2, "straw": 3}
## 沒寫寬深的零件，擋住士兵的圓半徑（公尺；沒列的 = 1）
const RADIUS := {"well": 1.3, "trough": 1.2, "table": 1.0, "cart": 1.4, "forge": 1.6, "haystack": 1.5, "bales": 1.0,
	"woodpile": 1.2, "clutter": 0.9, "rack": 0.9, "dummy": 0.4, "target": 0.6, "flagpole": 0.3}

var lay: Dictionary
var paint: PackedByteArray               # RGBA
var _paint_n := 0
var _stream := PackedVector2Array()      # 小溪中線（世界座標）
var _waters: Array = []                  # 海、湖：[多邊形, 深, 岸邊緩坡幾公尺, 是不是結冰]
var _ring := PackedVector2Array()        # 城牆圍起來的範圍，山坡不蓋進城裡
var _inv := Transform3D.IDENTITY         # 世界座標 → 平面圖（山坡的方向用平面圖寫）
var _hill := PackedVector2Array()
var _terraces: Array = []                # [多邊形, 高度]：城堡的高平台
var _decks: Array = []                   # 走得上去的大石階、木橋：[零件名, 選項, 世界→零件座標, 底面高度]
var _core: Array[Vector2] = []           # 據點範圍（世界座標的矩形兩角），裡面壓平


func setup_layout(l: Dictionary) -> void:
	lay = l
	name = "Terrain"
	terrain_type = Type.SNOW if l.get("snow", false) else Type.PLAINS
	size_m = int(l["map"])
	clear_field = true
	seed_value = hash(l["id"]) % 100000
	if l.has("xf"):
		_inv = (l["xf"] as Transform3D).affine_inverse()
	for p: Vector2 in l.get("ring", []):
		var s := TownLayouts.at(l, p)
		_ring.append(Vector2(s.x, s.z))
	for p: Vector2 in l.get("hill", []):
		var s := TownLayouts.at(l, p)
		_hill.append(Vector2(s.x, s.z))
	for w: Dictionary in l.get("waters", []):
		var poly := PackedVector2Array()
		for p: Vector2 in w["poly"]:
			var s := TownLayouts.at(l, p)
			poly.append(Vector2(s.x, s.z))
		_waters.append([poly, w["depth"], w.get("soft", 5.0), w.get("ice", false)])
	if l.has("stream") or _waters.any(func(w: Array) -> bool: return not w[3]):
		water_level = l.get("water_y", -0.35)
	if l.has("stream"):
		for p: Vector2 in l["stream"]["pts"]:
			var s := TownLayouts.at(l, p)
			_stream.append(Vector2(s.x, s.z))
		# 削兩次角，溪岸才不會是一折一折的
		for n in 2:
			var c := PackedVector2Array([_stream[0]])
			for i in _stream.size() - 1:
				c.append(_stream[i].lerp(_stream[i + 1], 0.25))
				c.append(_stream[i].lerp(_stream[i + 1], 0.75))
			c.append(_stream[-1])
			_stream = c
	for p: Array in l["parts_list"]:
		if p[0] in ["stairs", "bridge", "dock"]:
			var tr := Transform3D(Basis(Vector3.UP, deg_to_rad(TownLayouts.turn(l, p[3]))), TownLayouts.at(l, Vector2(p[1], p[2])))
			_decks.append([p[0], p[4], tr.affine_inverse(), p[4]["y"]])
	for t: Array in l.get("terraces", []):
		var poly := PackedVector2Array()
		for p: Vector2 in t[0]:
			var s := TownLayouts.at(l, p)
			poly.append(Vector2(s.x, s.z))
		_terraces.append([poly, t[1], t[2] if t.size() > 2 else Vector2(1e6, 2e6)])
	var lo := Vector2(INF, INF)
	var hi := -lo
	for p: Array in l["parts_list"]:
		if p[0] in ["field", "ice"] or (p[4] as Dictionary).has("far"):
			continue
		var w := TownLayouts.at(l, Vector2(p[1], p[2] if not (p[4] as Dictionary).has("along_wall") else p[4]["along_wall"]))
		lo = lo.min(Vector2(w.x, w.z))
		hi = hi.max(Vector2(w.x, w.z))
	_core = [lo - Vector2(4, 4), hi + Vector2(4, 4)]


## 離據點範圍多遠（公尺，裡面 = 0）
func core_dist(x: float, z: float) -> float:
	var a := _core[0]
	var b := _core[1]
	return Vector2(maxf(maxf(a.x - x, x - b.x), 0.0), maxf(maxf(a.y - z, z - b.y), 0.0)).length()


func _height_at(x: float, z: float) -> float:
	var d := core_dist(x, z)
	var h := _noise.get_noise_2d(x, z) * (float(lay.get("bumps", 0.0)) + 5.0 * smoothstep(8.0, 60.0, d))
	# hill：只有城牆裡是高地，城外的莊園、田在坡下（沒寫的看整個據點範圍）
	h -= float(lay.get("mound", 0.0)) * (smoothstep(9.0, 30.0, d) if _hill.is_empty() else smoothstep(9.0, 34.0, _shore(_hill, x, z)))
	h += pow(smoothstep(0.8, 1.0, maxf(absf(x), absf(z)) / _half), 2.0) * 18.0
	if lay.has("slopes"):
		var q3 := _inv * Vector3(x, 0, z)
		var q := Vector2(q3.x, q3.z)
		var up := 0.0
		for m: Dictionary in lay["slopes"]:
			var a := q.dot(m["dir"])
			var c := smoothstep(float(m["from"]), float(m["to"]), a) * float(m["h"])
			if m.has("fade"):                 # 山到城前這裡慢慢變平，留出開闊的戰場
				c *= 1.0 - smoothstep(m["fade"].x, m["fade"].y, q.y)
			if m.has("back"):                 # 往城後慢慢變平：過了谷口，裡面是開闊的山谷
				c *= smoothstep(m["back"].y, m["back"].x, q.y)
			up = maxf(up, c * (1.0 + 0.35 * _noise.get_noise_2d(x * 2.2 + 90.0, z * 2.2)))
		h += up * smoothstep(-1.0, 5.0, _shore(_ring, x, z)) if not _ring.is_empty() else up
	for m: Array in lay.get("hills", []):
		# 山：據點後面的岩山、沙丘。[x, y, 半徑, 高]，單位公尺（世界座標）
		var far := Vector2(x - float(m[0]), z - float(m[1])).length() / float(m[2])
		if far < 1.0:
			h += float(m[3]) * pow(1.0 - far * far, 1.6) * (1.0 + 0.55 * _noise.get_noise_2d(x * 4.0, z * 4.0))
	for m: Array in lay.get("berms", []):
		var q4 := _inv * Vector3(x, 0, z)
		var d2 := INF
		for i in (m[0] as Array).size() - 1:
			d2 = minf(d2, Vector2(q4.x, q4.z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(q4.x, q4.z), m[0][i], m[0][i + 1])))
		h += float(m[1]) * (1.0 - smoothstep(float(m[2]) * 0.3, float(m[2]), d2))
	for t: Array in _terraces:
		if Geometry2D.is_point_in_polygon(Vector2(x, z), t[0]):
			h = t[1] + h if t[2].x < 1e5 else float(t[1])
			h *= 1.0 - smoothstep(t[2].x, t[2].y, absf(x))      # 山壁往兩側慢慢變矮
	if not _stream.is_empty():
		# 有小溪的地方別低於水面，再把河道挖下去
		h = maxf(h, 0.0)
		var sd := stream_dist(x, z)
		var w: float = lay["stream"]["w"] * 0.5
		h = lerpf(-float(lay["stream"].get("depth", 1.0)), h, smoothstep(w * 0.45, w + 1.2, sd))
	if not _waters.is_empty() and water_level != -INF:
		h = maxf(h, water_level + 0.5)         # 岸上的起伏別低於水面，免得平地冒出水窪
	for w: Array in _waters:
		var sd := _shore(w[0], x, z)
		if sd < 3.0:
			h = lerpf(-float(w[1]), h * smoothstep(-1.0, 3.0, sd) if w[3] else h, smoothstep(-float(w[2]), 0.8, sd))
	for p: Array in lay["parts_list"]:
		if p[0] == "pond":
			# 池塘四周整平，冰面才不會被小起伏埋掉
			var c := TownLayouts.at(lay, Vector2(p[1], p[2]))
			h *= smoothstep(1.3, 1.9, Vector2((x - c.x) / float(p[4]["rx"]), (z - c.z) / float(p[4]["rz"])).length())
	return h


## 離水岸多遠：負的 = 在水裡
func _shore(poly: PackedVector2Array, x: float, z: float) -> float:
	var p := Vector2(x, z)
	var d := INF
	for i in poly.size():
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])))
	return -d if Geometry2D.is_point_in_polygon(p, poly) else d


## 站的高度：大石階與木橋算在內
func get_height(x: float, z: float) -> float:
	var h := super(x, z)
	for d: Array in _decks:
		h = maxf(h, float(d[3]) + TownPartsB.deck(d[0], d[1], (d[2] as Transform3D) * Vector3(x, 0, z)))
	return h


## 打仗前把大石階、木橋的高度寫進高度表：C++ 只讀這張表，不寫進去的話，箭落在石階上的位置會跟 GDScript 版不同。
## 畫面和玩家的碰撞已經蓋好，不受影響；只在戰場呼叫
func bake_decks() -> void:
	if _decks.is_empty():
		return
	var out := heights.duplicate()
	for iz in samples:
		for ix in samples:
			out[iz * samples + ix] = get_height(ix * cell - _half, iz * cell - _half)
	heights = out
	_decks.clear()


func stream_dist(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var d := INF
	for i in _stream.size() - 1:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, _stream[i], _stream[i + 1])))
	return d


func _build_obstacles() -> void:
	pass


## 建築與道具登記成士兵會避開的圓形障礙（打仗的據點用；走動版不登記，玩家碰的是模型的碰撞）
func _part_obstacles(parts: Array) -> void:
	for p: Array in parts:
		var o: Dictionary = p[4]
		if o.has("along_wall"):
			continue                       # 貼著城牆的樓梯，城牆已經擋住
		var c := TownLayouts.at(lay, Vector2(p[1], p[2]))
		if p[0] == "tower" or p[0] == "gate":
			var r := float(o["r"])
			var side := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(TownLayouts.turn(lay, p[3]))) * (float(o.get("gap", 0.0)) * 0.5 + r)
			if p[0] == "tower":
				obstacles.append(Vector3(c.x, c.z, r * 1.08))
			else:
				_line(c - side, c + side, r * 1.05)
		elif o.has("w") and o.has("d"):
			var w: float = o["w"]
			var d: float = o["d"]
			var along := Vector3.RIGHT if w >= d else Vector3.BACK
			var half := along.rotated(Vector3.UP, deg_to_rad(TownLayouts.turn(lay, p[3]))) * absf(w - d) * 0.5
			_line(c - half, c + half, minf(w, d) * 0.54)
		else:
			obstacles.append(Vector3(c.x, c.z, float(RADIUS.get(p[0], 1.0))))


## 沿 a→b 排一列互相重疊的圓；x 小於 min_x 的不放
func _line(a: Vector3, b: Vector3, r: float, min_x := -INF) -> void:
	var n := maxi(ceili(a.distance_to(b) / (r * 0.7)), 1)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if p.x >= min_x:
			obstacles.append(Vector3(p.x, p.z, r))


## 這裡能不能自動種樹（攻城版要把城前的戰場清空）
func _tree_ok(_x: float, _z: float) -> bool:
	return true


func _dry(x: float, z: float) -> bool:
	return _waters.all(func(w: Array) -> bool: return _shore(w[0], x, z) > 4.0)


## 樹：格局裡寫的＋外圍自動撒的（避開路、田與建築）
func _build_trees() -> void:
	_build_paint()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 3
	var pos: Array = []
	var sizes: Array = []
	for t: Array in lay["trees"]:
		var p := TownLayouts.at(lay, Vector2(t[0], t[1]))
		pos.append(Vector3(p.x, get_height(p.x, p.z) - 0.15, p.z))
		sizes.append(t[2])
	var f: Dictionary = lay["forest"]
	var tries := 0
	while pos.size() < int(f["count"]) + (lay["trees"] as Array).size() and tries < 6000:
		tries += 1
		var x := rng.randf_range(-_half + 6, _half - 6)
		var z := rng.randf_range(-_half + 6, _half - 6)
		if core_dist(x, z) < float(f["keep_out"]) or painted(x, z) > 40 or (not _stream.is_empty() and stream_dist(x, z) < maxf(6.0, float(lay["stream"]["w"]) * 0.5 + 2.0)) or _grove.get_noise_2d(x, z) < -0.05 or not _tree_ok(x, z) or not _dry(x, z):
			continue
		pos.append(Vector3(x, get_height(x, z) - 0.2, z))
		sizes.append(rng.randf_range(0.9, 1.35))
	for i in pos.size():
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = 0.4
		shape.height = 4.0
		cs.shape = shape
		body.add_child(cs)
		body.position = pos[i] + Vector3(0, 2, 0)
		add_child(body)
	_add_tree_multimesh(pos, PlaceholderArt.tree_texture(), Color.WHITE, rng)
	for i in pos.size():
		trees_node.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(sizes[i])), pos[i]))


# ---------------------------------------------------------------------------
func _build_paint() -> void:
	_paint_n = size_m * PAINT_PX
	paint = PackedByteArray()
	paint.resize(_paint_n * _paint_n * 4)
	for e: Array in lay["paint"]:
		var pts := PackedVector2Array()
		for p: Vector2 in (e[3] if e[1] == "line" else e[2]):
			var w := TownLayouts.at(lay, p)
			pts.append(Vector2(w.x, w.z))
		if e[1] == "line":
			for i in pts.size() - 1:
				_stroke(e[0], pts[i], pts[i + 1], float(e[2]) * 0.5)
		else:
			_fill(e[0], pts, float(e[3]) if e.size() > 3 else 1.0)
	# 車轍：走車的泥路（寬 4 m 以上）中間兩條輪跡，只壓在泥土上
	for e: Array in lay["paint"]:
		if e[0] != "dirt" or e[1] != "line" or float(e[2]) < 4.0:
			continue
		for i in (e[3] as Array).size() - 1:
			var a := TownLayouts.at(lay, e[3][i])
			var b := TownLayouts.at(lay, e[3][i + 1])
			_rut(Vector2(a.x, a.z), Vector2(b.x, b.z))


## 塗一點：蓋過去的比例 k（0～1）、濃度 v
func _dab(i: int, kind: String, k: float, v := 1.0) -> void:
	var ch: int = CH.get(kind, -1)
	for c in 4:
		paint[i + c] = int(lerpf(paint[i + c], v * 255.0 if c == ch else 0.0, k))


## 逐像素：對範圍內每一格呼叫 dist（回傳離邊界的有號距離，負 = 裡面）
func _raster(lo: Vector2, hi: Vector2, kind: String, v: float, dist: Callable) -> void:
	const SOFT := 0.9
	var x0 := clampi(int((lo.x - SOFT + _half) * PAINT_PX), 0, _paint_n - 1)
	var x1 := clampi(int((hi.x + SOFT + _half) * PAINT_PX), 0, _paint_n - 1)
	var y0 := clampi(int((lo.y - SOFT + _half) * PAINT_PX), 0, _paint_n - 1)
	var y1 := clampi(int((hi.y + SOFT + _half) * PAINT_PX), 0, _paint_n - 1)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var d: float = dist.call(Vector2((x + 0.5) / PAINT_PX - _half, (y + 0.5) / PAINT_PX - _half))
			if d < SOFT:
				_dab((y * _paint_n + x) * 4, kind, smoothstep(SOFT, -SOFT, d), v)


func _stroke(kind: String, a: Vector2, b: Vector2, r: float) -> void:
	var ab := b - a
	var l2 := maxf(ab.length_squared(), 0.001)
	_raster(a.min(b) - Vector2(r, r), a.max(b) + Vector2(r, r), kind, 1.0, func(p: Vector2) -> float:
		return p.distance_to(a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0)) - r)


func _rut(a: Vector2, b: Vector2) -> void:
	var dir := (b - a).normalized()
	var ln := a.distance_to(b)
	var t := 0.0
	while t < ln:
		var c := a + dir * t
		# 兩條輪跡稍微左右晃
		var off := sin(c.x * 0.35 + c.y * 0.2) * 0.25
		for s: float in [-0.8, 0.8]:
			var p := c + dir.orthogonal() * (s + off)
			var x := int((p.x + _half) * PAINT_PX)
			var y := int((p.y + _half) * PAINT_PX)
			if x > 0 and y > 0 and x < _paint_n - 1 and y < _paint_n - 1:
				var i := (y * _paint_n + x) * 4
				if paint[i] > 240:
					paint[i] = 184
		t += 0.5 / PAINT_PX


func _fill(kind: String, pts: PackedVector2Array, v: float) -> void:
	var lo := pts[0]
	var hi := pts[0]
	for p in pts:
		lo = lo.min(p)
		hi = hi.max(p)
	_raster(lo, hi, kind, v, func(p: Vector2) -> float:
		var d := INF
		for i in pts.size():
			d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, pts[i], pts[(i + 1) % pts.size()])))
		return -d if Geometry2D.is_point_in_polygon(p, pts) else d)


## 這裡塗了多少（0～255，四種取最大）：不長草、不種樹用
func painted(x: float, z: float) -> int:
	var i := (clampi(int((z + _half) * PAINT_PX), 0, _paint_n - 1) * _paint_n + clampi(int((x + _half) * PAINT_PX), 0, _paint_n - 1)) * 4
	return maxi(maxi(paint[i], paint[i + 1]), maxi(paint[i + 2], paint[i + 3]))


## 走在路上嗎（泥路或鋪石；找路用，走路比穿過田地便宜）
func on_road(x: float, z: float) -> bool:
	var i := (clampi(int((z + _half) * PAINT_PX), 0, _paint_n - 1) * _paint_n + clampi(int((x + _half) * PAINT_PX), 0, _paint_n - 1)) * 4
	return maxi(paint[i], paint[i + 1]) > 120


func paint_texture() -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(_paint_n, _paint_n, false, Image.FORMAT_RGBA8, paint))


func set_hd_look(on: bool) -> void:
	if on and _hd == null:
		_hd = TownField.new()
		add_child(_hd)
		_hd.setup(self)
	if _hd:
		_hd.show_look(on)
