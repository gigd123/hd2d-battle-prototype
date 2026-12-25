class_name TownEnv
extends RefCounted
## 村莊變化版的「周圍環境套組」：量出村子現在佔到哪裡，把湖、河、山、樹林、田、果園放在外面，不會壓到房子、路線與守軍。
## 寫在變化版的 "env"（清單，照順序做）；方位 n、e、s、w 照模板（還沒翻面），翻面時自動跟著換。
##
##   ["lake", 方位, {選項}]   湖或海：岸線沿著村子外緣走；穿過去的路在岸邊截斷。ice 結冰、near 岸線最近離中心幾公尺（預設 40）、
##                            dock 碼頭用哪個模組（dock、harbor；"" = 不要；不寫 = dock）、opt 碼頭的選項、fish = 旁邊曬魚架（預設有）
##   ["river", 方位, {選項}]  河：同上，w 河寬（預設 26），對岸是樹林
##   ["hills", 方位, {選項}]  山腳：小山加岩壁；h 山高（預設 24）、near（預設 48）、crags = 岩壁幾段（預設 3）
##   ["wood", "nes…", {選項}] 密林：這幾面圍起來；near（預設 34）
##   ["put", 方位, 模組, {選項}, 轉幾度]  在那一側找最靠近村子的空地放一個模組（田、果園、羊圈、伐木場、農舍…）；
##                            方位寫 "" = 哪一側都行；不寫角度 = 建築面向村子中心、空地不轉

const SPAN := 132.0                       # 沿岸兩端拉到地圖外
const STEP := 11.0
## 模組佔地：[左, 後, 右, 前]（模組自己的座標，y 往前）；沒列的用選項的 w、d
const SIZE := {"farmstead": [-8, -10, 17, 4], "house": [-8, -10, 8, 2], "barn": [-9, -10, 9, 2], "stable": [-8, -6, 8, 2], "smithy": [-9, -10, 8, 3], "lumber": [-9, -6, 9, 5],
	"hunters": [-8, -7, 8, 4], "windmill": [-6, -5, 6, 5], "watch": [-3, -3, 3, 3], "graveyard": [-11, -9, 11, 13], "winery": [-8, -10, 10, 3], "garden": [-4, -4, 4, 4],
	"tents": [-10, -10, 10, 10], "beacon": [-4, -4, 4, 4], "part": [-3, -3, 3, 3], "springs": [-12, -7, 12, 6]}
const FACING := ["farmstead", "house", "barn", "stable", "smithy", "winery"]   # 門要朝村子的

var lay: Dictionary
var c: TownCompose
var rng := RandomNumberGenerator.new()
var _pts: Array = []                      # 村子佔到的點
var _water: Array = []                    # 這次加的水面
var _soil: Array = []                     # 田
var _keep: Array = []                     # [線, 半徑]：村莊戰的路線與站位


static func apply(p_lay: Dictionary, env: Array, flip: String) -> void:
	var e := TownEnv.new()
	e._run(p_lay, env, flip)


func _run(p_lay: Dictionary, env: Array, flip: String) -> void:
	lay = p_lay
	rng.seed = hash(lay["id"])
	c = TownCompose.new()
	c.id = lay["id"]
	c.kind = lay["kind"]
	c.nation = lay["nation"]
	c.style = lay["parts"]
	c.lay = lay
	c.feet = lay["feet"]
	c.rng.seed = hash(lay["id"])
	for f: Array in lay["feet"]:
		_rect_pts(f)
	for f: Array in lay["fences"]:
		_pts.append_array(f[1])
	for p: Array in lay["parts_list"]:
		if p[0] != "ice":
			_pts.append(Vector2(p[1], p[2]))
	if lay.has("raid"):
		var r: Dictionary = lay["raid"]
		for ln: Dictionary in r["lanes"] + [r["cav_lane"]]:
			_pts.append_array([ln["from"]] + ln["to"])
			_keep.append([[ln["from"]] + ln["to"], 2.5])
		for k: String in ["foot", "arc", "cav"]:
			for s: Array in r[k]:
				_pts.append(s[0])
				_keep.append([[s[0], s[0]], 5.0])
		for q: Vector2 in r["sortie"] + r["player"]:
			_pts.append(q)
		_keep.append([r["sortie"], 2.5])
		var b: Rect2 = r["clear"]
		for q: Vector2 in [b.position, b.end, Vector2(b.position.x, b.end.y), Vector2(b.end.x, b.position.y)]:
			_pts.append(q)
	_pts.append(lay["spawn"])
	_keep.append([[lay["spawn"], lay["horse"]], 4.0])
	for p: Array in lay["paint"]:                # 遠處的田（手寫格局只畫了地面）
		if p[0] == "soil" and p[1] == "poly":
			_pts.append_array(p[2])
			_soil.append(PackedVector2Array(p[2]))
	for e: Array in env:
		var side := _flip(e[1], flip)
		match e[0]:
			"lake", "river": _lake(side, e[2] if e.size() > 2 else {}, e[0] == "river")
			"hills": _hills(side, e[2] if e.size() > 2 else {})
			"wood":
				for s in side:
					_wood(s, e[2] if e.size() > 2 else {})
			"put": _put(side, e[2], e[3] if e.size() > 3 else {}, e[4] if e.size() > 4 else INF)
			_: push_error("%s：沒有「%s」這種環境" % [lay["id"], e[0]])
	for w: Dictionary in lay.get("waters", []):
		_soil.append(PackedVector2Array(w["poly"]))
	var bare := func(t: Array) -> bool:           # 樹不長在水裡、田裡
		var p := Vector2(t[0], t[1])
		return not _soil.any(func(w: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(p, w)) and not (lay.has("stream") and TownCompose._near_line(p, lay["stream"]["pts"], float(lay["stream"]["w"]) * 0.5 + 1.5))
	lay["trees"] = (lay["trees"] as Array).filter(bare)


static func _flip(side: String, flip: String) -> String:
	if "x" in flip:
		side = side.replace("e", "W").replace("w", "e").to_lower()
	if "y" in flip:
		side = side.replace("n", "S").replace("s", "n").to_lower()
	return side


static func _out(side: String) -> Vector2:
	return {"n": Vector2(0, -1), "s": Vector2(0, 1), "e": Vector2(1, 0), "w": Vector2(-1, 0)}[side]


func _rect_pts(f: Array) -> void:
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_pts.append(f[1] + f[2] * s.x + f[3] * s.y)


## 村子在這一側的外緣：沿著邊每 STEP 公尺一點 [沿邊的位置, 離中心多遠]，已經抹平
func _edge(side: String, near: float, gap: float) -> Array:
	var n := _out(side)
	var t := Vector2(-n.y, n.x)
	var us: Array = []
	var vs: Array = []
	var u := -SPAN
	while u <= SPAN + 0.1:
		var v := near + rng.randf_range(0.0, 5.0)
		for p: Vector2 in _pts:
			if absf(p.dot(t) - u) < 15.0:
				v = maxf(v, p.dot(n) + gap)
		us.append(u)
		vs.append(minf(v, 112.0))
		u += STEP
	for k in 2:                          # 只往外抹平，不往村子裡縮
		var w := vs.duplicate()
		for i in range(1, vs.size() - 1):
			w[i] = maxf(vs[i], (vs[i - 1] + vs[i + 1]) * 0.5)
		vs = w
	var out: Array = []
	for i in us.size():
		out.append([us[i], vs[i]])
	return out


func _lake(side: String, o: Dictionary, river: bool) -> void:
	var n := _out(side)
	var t := Vector2(-n.y, n.x)
	var edge := _edge(side, o.get("near", 40.0), 6.0)
	var poly: Array = edge.map(func(e: Array) -> Vector2: return t * e[0] + n * e[1])
	var shore := poly.duplicate()
	if river:
		var w: float = o.get("w", 26.0)
		for i in range(edge.size() - 1, -1, -1):
			poly.append(t * edge[i][0] + n * (float(edge[i][1]) + w + rng.randf_range(-2.0, 3.0)))
	else:
		poly.append_array([t * SPAN + n * 170.0, t * -SPAN + n * 170.0])
	var w := {"poly": poly, "depth": 2.2, "soft": 6.0}
	if o.get("ice", false):
		w["ice"] = true
		w["depth"] = 0.9
		w["soft"] = 3.5
	lay["waters"] = (lay.get("waters", []) as Array) + [w]
	if w.has("ice"):
		for q in Geometry2D.offset_polygon(PackedVector2Array(poly), -3.4):
			lay["paint"].append(["dirt", "poly", Array(q)])
		lay["parts_list"].append(["ice", 0.0, 0.0, 0.0, {"poly": poly, "y": -0.86}])
	var pp := PackedVector2Array(poly)
	_water.append(pp)
	var ends := _cut(pp, not river)
	if river:                            # 對岸
		var far: Array = edge.map(func(e: Array) -> Vector2: return t * e[0] + n * (float(e[1]) + float(o.get("w", 26.0)) + 6.0))
		c._wood(far + [t * SPAN + n * 118.0, t * -SPAN + n * 118.0])
	var dock: String = o.get("dock", "dock" if not o.get("ice", false) else "")
	if dock == "" and not o.get("fish", false):
		return
	# 碼頭：路被截斷的地方；沒有就找一段不穿過房子、離路最近的岸，再接一條小路
	var best := INF
	var at := Vector2.ZERO
	var from := Vector2.ZERO
	for q: Vector2 in ends:
		if absf(q.dot(t)) < 60.0:
			at = q
			best = 0.0
	if best > 0.0:
		for i in shore.size() - 1:
			for k in 3:
				var p: Vector2 = shore[i].lerp(shore[i + 1], k / 3.0)
				if absf(p.dot(t)) > 48.0:
					continue
				for e: Array in lay["paint"]:
					if e[1] != "line":
						continue
					for j in (e[3] as Array).size() - 1:
						var q := Geometry2D.get_closest_point_to_segment(p, e[3][j], e[3][j + 1])
						var d := p.distance_to(q) + absf(p.dot(t)) * 0.12
						if d < best and _open_line(q, p):
							best = d
							at = p
							from = q
		if best == INF:
			push_warning("%s：岸邊找不到放碼頭的地方" % lay["id"])
			return
		lay["paint"].append(["dirt", "line", 3.4, [from, at + n * 1.5]])
	var deg := rad_to_deg(atan2(n.x, n.y))
	if dock != "":
		_add(dock, at + n * 0.5, deg, o.get("opt", {}))
	if o.get("fish", true):
		for s in [-1.0, 1.0]:
			var p: Vector2 = at + t * s * 10.0
			for e in edge.size() - 1:
				if p.dot(t) >= edge[e][0] and p.dot(t) < edge[e + 1][0]:
					p = t * p.dot(t) + n * (lerpf(edge[e][1], edge[e + 1][1], (p.dot(t) - edge[e][0]) / STEP) - 4.0)
			var f := ["曬魚架", p, Vector2(3.0, 0), Vector2(0, 3.0)]
			if _free(f):
				_add("part", p, rng.randf_range(-20, 20), {"id": "fishrack"} if s < 0 else {"id": "clutter", "opt": {"n": 4}})


## 路伸進 poly 的部分截掉，回傳截斷的地方；drop = 對面那一段也不要（湖、山）
func _cut(poly: PackedVector2Array, drop := true) -> Array:
	var ends: Array = []
	var out: Array = []
	for e: Array in lay["paint"]:
		if e[1] != "line" or (Geometry2D.intersect_polyline_with_polygon(PackedVector2Array(e[3]), poly) as Array).is_empty():
			out.append(e)
			continue
		var kept := Geometry2D.clip_polyline_with_polygon(PackedVector2Array(e[3]), poly)
		var pick := -1                    # 離村子中心最近的那一段留下
		var near := INF
		for i in kept.size():
			for p in kept[i]:
				if p.length() < near:
					near = p.length()
					pick = i
		for i in kept.size():
			var pl := kept[i]
			var len := 0.0
			for k in pl.size() - 1:
				len += pl[k].distance_to(pl[k + 1])
			if len < 1.0 or (i != pick and (near < 60.0 or drop)):
				continue
			out.append([e[0], "line", e[2], Array(pl)])
			for p: Vector2 in [pl[0], pl[-1]]:
				if p.length() < 105.0 and not (p.is_equal_approx(e[3][0]) or p.is_equal_approx(e[3][-1])):
					ends.append(p)
	lay["paint"] = out
	return ends


func _hills(side: String, o: Dictionary) -> void:
	var n := _out(side)
	var t := Vector2(-n.y, n.x)
	var edge := _edge(side, o.get("near", 48.0), 7.0)
	var at := func(u: float) -> float:
		var v := 0.0
		for e: Array in edge:
			if absf(float(e[0]) - u) < 14.0:
				v = maxf(v, e[1])
		return v
	var h: float = o.get("h", 24.0)
	var hills: Array = []
	for u: float in [-66.0, -22.0, 24.0, 68.0]:
		var uu := u + rng.randf_range(-6.0, 6.0)
		var r := rng.randf_range(38.0, 48.0)
		var v := 0.0
		for e: Array in edge:                 # 山腳整圈都在村子外緣外面
			var du := absf(float(e[0]) - uu)
			if du < r:
				v = maxf(v, float(e[1]) + sqrt(r * r - du * du) - 4.0)
		var p := t * uu + n * v
		hills.append([p.x, p.y, r, h * rng.randf_range(0.75, 1.1)])
	lay["hills"] = (lay.get("hills", []) as Array) + hills
	_cut(PackedVector2Array(edge.map(func(e: Array) -> Vector2: return t * e[0] + n * (float(e[1]) - 1.0)) + [t * SPAN + n * 170.0, t * -SPAN + n * 170.0]))
	var deg := rad_to_deg(atan2(-n.x, -n.y))
	var m: int = o.get("crags", 3)
	for i in m:
		var u := (i - (m - 1) * 0.5) * 25.0 + rng.randf_range(-4.0, 4.0) + float(o.get("at", 0.0))
		var f := ["岩壁", t * u + n * (at.call(u) + 3.0), t * 12.0, n * 2.0]
		if _free(f, false):
			_add("crag", f[1], deg + rng.randf_range(-7.0, 7.0), {"ln": rng.randf_range(21.0, 25.0), "h": rng.randf_range(6.5, 9.0)})


func _wood(side: String, o: Dictionary) -> void:
	var n := _out(side)
	var t := Vector2(-n.y, n.x)
	var near: float = o.get("near", 34.0)
	c._wood([t * -near + n * near, t * near + n * near, t * 114.0 + n * 114.0, t * -114.0 + n * 114.0])


func _put(side: String, mod: String, o: Dictionary, deg: float) -> void:
	var s: Array = SIZE.get(mod, [])
	if mod in ["field", "pen", "orchard"]:
		s = [-float(o["w"]) * 0.5 - 1.0, -float(o["d"]) * 0.5 - 1.0, float(o["w"]) * 0.5 + 1.0, float(o["d"]) * 0.5 + 1.0]
	elif mod == "pond":
		s = [-float(o["rx"]) - 1.0, -float(o["rz"]) - 1.0, float(o["rx"]) + 1.0, float(o["rz"]) + 1.0]
	if s.is_empty():
		push_error("%s：put 不知道「%s」多大" % [lay["id"], mod])
		return
	var best := INF
	var hit: Array = []
	var y := -84.0
	while y <= 84.0:
		var x := -84.0
		while x <= 84.0:
			var p := Vector2(x, y)
			x += 4.0
			if p.length() < 14.0 or (side != "" and p.dot(_out(side)) < p.length() * 0.6):
				continue
			var cost := p.length() + rng.randf_range(0.0, 5.0)
			if cost >= best:
				continue
			var a := deg
			if a == INF:
				a = 0.0
				if mod in FACING:             # 門朝村子：取最接近的 90 度
					a = snappedf(rad_to_deg(atan2(-p.x, -p.y)), 90.0)
			var r := deg_to_rad(a)
			var ax := Vector2(cos(r), -sin(r))
			var ay := Vector2(sin(r), cos(r))
			var f := [mod, p + ax * (float(s[0]) + float(s[2])) * 0.5 + ay * (float(s[1]) + float(s[3])) * 0.5, ax * (float(s[2]) - float(s[0])) * 0.5, ay * (float(s[3]) - float(s[1])) * 0.5]
			if _free(f):
				best = cost
				hit = [p, a, f]
		y += 4.0
	if hit.is_empty():
		push_error("%s：%s 側找不到空地放 %s" % [lay["id"], side, mod])
		return
	_add(mod, hit[0], hit[1], o)
	lay["trees"] = (lay["trees"] as Array).filter(func(q: Array) -> bool: return not TownCompose._overlap(hit[2], ["", Vector2(q[0], q[1]), Vector2(1, 0), Vector2(0, 1)], 0.0))
	if mod in ["orchard", "pond"]:            # 這兩種自己不記佔地
		c.feet.append(hit[2])


func _add(mod: String, p: Vector2, deg: float, o: Dictionary) -> void:
	var k := c.feet.size()
	var trees := (lay["trees"] as Array).size()
	c._org = p
	c._deg = deg
	TownModules.add(c, mod, o)
	c._org = Vector2.ZERO
	c._deg = 0.0
	for i in range(k, c.feet.size()):
		_rect_pts(c.feet[i])
	for i in range(trees, (lay["trees"] as Array).size()):
		_pts.append(Vector2(lay["trees"][i][0], lay["trees"][i][1]))


## 這塊地沒有房子、圍籬、道具、路、水，也不擋村莊戰的路線與站位
func _free(f: Array, roads := true) -> bool:
	var big := [f[0], f[1], (f[2] as Vector2) * (1.0 + 1.2 / (f[2] as Vector2).length()), (f[3] as Vector2) * (1.0 + 1.2 / (f[3] as Vector2).length())]
	if c.feet.any(func(q: Array) -> bool: return TownCompose._overlap(q, big, 0.0)):
		return false
	if _pts.any(func(p: Vector2) -> bool: return _in(p, big)):
		return false
	var m: Array = []
	for i in 5:
		for j in 5:
			m.append(f[1] + f[2] * (i * 0.5 - 1.0) + f[3] * (j * 0.5 - 1.0))
	for p: Vector2 in m:
		if (_water + _soil).any(func(w: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(p, w)):
			return false
		for w: Dictionary in lay.get("waters", []):
			if Geometry2D.is_point_in_polygon(p, PackedVector2Array(w["poly"])):
				return false
		for t: Array in lay.get("terraces", []):
			if Geometry2D.is_point_in_polygon(p, PackedVector2Array(t[0])):
				return false
		for h: Array in lay.get("hills", []):
			if p.distance_to(Vector2(h[0], h[1])) < float(h[2]) * 0.9 and f[0] != "岩壁":
				return false
		if _near(p, _keep):
			return false
		if roads and (lay["paint"] as Array).any(func(e: Array) -> bool: return e[1] == "line" and TownCompose._near_line(p, e[3], float(e[2]) * 0.5 + 1.2)):
			return false
		if lay.has("stream") and TownCompose._near_line(p, lay["stream"]["pts"], float(lay["stream"]["w"]) * 0.5 + 3.0):
			return false
	# 路或路線從中間穿過（格點之間）
	for e: Array in lay["paint"]:
		if roads and e[1] == "line" and _cross(e[3], f):
			return false
	return not _keep.any(func(e: Array) -> bool: return _cross(e[0], f))


static func _near(p: Vector2, lines: Array) -> bool:
	return lines.any(func(e: Array) -> bool: return TownCompose._near_line(p, e[0], e[1]))


static func _in(p: Vector2, f: Array) -> bool:
	var d: Vector2 = p - f[1]
	return absf(d.dot(f[2])) < (f[2] as Vector2).length_squared() and absf(d.dot(f[3])) < (f[3] as Vector2).length_squared()


static func _cross(pts: Array, f: Array) -> bool:
	for i in pts.size() - 1:
		for s: Array in [[Vector2(-1, -1), Vector2(1, 1)], [Vector2(1, -1), Vector2(-1, 1)]]:
			if Geometry2D.segment_intersects_segment(pts[i], pts[i + 1], f[1] + f[2] * s[0].x + f[3] * s[0].y, f[1] + f[2] * s[1].x + f[3] * s[1].y) != null:
				return true
	return false


func _open_line(a: Vector2, b: Vector2) -> bool:
	if a.distance_to(b) < 0.5:
		return false
	var m := (a + b) * 0.5
	var u := (b - a).normalized()
	var f := ["", m, u * a.distance_to(b) * 0.5, Vector2(-u.y, u.x) * 2.2]
	return not c.feet.any(func(q: Array) -> bool: return TownCompose._overlap(q, f, 0.0)) and not (lay["fences"] as Array).any(func(q: Array) -> bool: return _cross(q[1], f))
