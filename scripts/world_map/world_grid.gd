class_name WorldGrid
extends RefCounted
## 由草圖烘焙的大地圖（art/world/，產生方式見 tools/world_map/bake_five_nations.py）：地形、國界、高度、哪裡過不去，還有繞路。
## 山、海、大河、湖、長城過不去；支流可以涉水（河谷速度）；大河走橋，長城走關口。

const DIR := "res://art/world/"
const CELL := 3                            # 尋路格子幾單位（跟烘焙的 NAV × SCALE 相同）
const H_MIN := -2.0
const H_MAX := 18.0
const DECK_Y := 0.55                       # 橋面高度
const TOWN_BLOCK := {"city": 7.5, "castle": 5.0, "village": 3.0}     # 據點中心多近過不去
const LOOK_AHEAD := 60                     # 拉直路線時最多往前看幾格

var id := ""
var info := {}                             # 據點、橋、長城、道路、地名
var size := Vector2.ZERO
var _w := 0
var _h := 0
var _data := PackedByteArray()             # 每單位一格：地形｜擋路 8｜國家×16｜橋 128、高度高位、高度低位
var _astar: AStarGrid2D
var _roads := {}                           # 據點 id → [[別座據點 id, 走過去等於平原上幾單位]…]，近的在前


static func open(map_id: String) -> WorldGrid:
	var g := WorldGrid.new()
	g.id = map_id
	g.info = JSON.parse_string(FileAccess.get_file_as_string(DIR + map_id + ".json"))
	g._w = int(g.info["size"][0])
	g._h = int(g.info["size"][1])
	g.size = Vector2(g._w, g._h)
	var img := (load(DIR + map_id + "_data.png") as Texture2D).get_image()
	img.convert(Image.FORMAT_RGB8)
	g._data = img.get_data()
	g._wall_off_towns()
	g._build_nav()
	g._load_roads()
	return g


## 據點本身過不去：軍隊從外面繞，不會從城裡踩過去。門口（正南 TOWN_REACH）在範圍外
func _wall_off_towns() -> void:
	for s in info["settlements"] + info["villages"]:
		var mid := _cell(vec(s["at"]))
		var r: float = TOWN_BLOCK[s.get("kind", "village")]
		for y in range(-5, 6):
			for x in range(-5, 6):
				if _center(mid + Vector2i(x, y)).distance_to(vec(s["at"])) > r:
					continue
				for k in CELL * CELL:           # 整個尋路格子一起擋，跟烘焙的規則相同
					_data[((mid.y + y) * CELL + k / CELL) * _w * 3 + ((mid.x + x) * CELL + k % CELL) * 3] |= 8


static func vec(a: Array) -> Vector2:
	return Vector2(a[0], a[1])


func _index(p: Vector2) -> int:
	var x := clampi(int(floor(p.x + size.x * 0.5)), 0, _w - 1)
	var y := clampi(int(floor(p.y + size.y * 0.5)), 0, _h - 1)
	return (y * _w + x) * 3


## 地形（BattleTerrain.Type）
func type_at(p: Vector2) -> int:
	return _data[_index(p)] & 7


## 哪一國的領土（"" = 境外）
func nation_at(p: Vector2) -> String:
	return ["", "a", "b", "c", "d", "e"][(_data[_index(p)] >> 4) & 7]


func blocked(p: Vector2) -> bool:
	return not Rect2(-size * 0.5, size).has_point(p) or _data[_index(p)] & 8 != 0


func on_bridge(p: Vector2) -> bool:
	return _data[_index(p)] & 128 != 0


## 地面高度（格點之間內插），橋面另外算
func height(p: Vector2) -> float:
	var x := clampf(p.x + size.x * 0.5 - 0.5, 0.0, _w - 1.001)
	var y := clampf(p.y + size.y * 0.5 - 0.5, 0.0, _h - 1.001)
	var k := (int(y) * _w + int(x)) * 3 + 1
	var r := _w * 3
	var fx := x - int(x)
	var fy := y - int(y)
	var top := lerpf(_data[k] * 256 + _data[k + 1], _data[k + 3] * 256 + _data[k + 4], fx)
	var low := lerpf(_data[k + r] * 256 + _data[k + r + 1], _data[k + r + 3] * 256 + _data[k + r + 4], fx)
	return H_MIN + lerpf(top, low, fy) / 65535.0 * (H_MAX - H_MIN)


# ---------------------------------------------------------------------------
# 尋路
# ---------------------------------------------------------------------------
func _build_nav() -> void:
	_astar = AStarGrid2D.new()
	_astar.region = Rect2i(0, 0, _w / CELL, _h / CELL)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_astar.update()
	for y in _h / CELL:
		for x in _w / CELL:
			var v := _data[(y * CELL * _w + x * CELL) * 3]
			if v & 8:
				_astar.set_point_solid(Vector2i(x, y))
			elif v & 7:
				_astar.set_point_weight_scale(Vector2i(x, y), 1.0 / float(WorldDefs.TERRAIN_SPEED[v & 7]))


## 據點之間的路程先算好（scenes/bake_town_roads.tscn），領主挑要打哪座時不用找路
func _load_roads() -> void:
	var path := DIR + id + "_roads.json"
	if FileAccess.file_exists(path):
		_roads = JSON.parse_string(FileAccess.get_file_as_string(path))


func roads(town: String) -> Array:
	return _roads.get(town, [])


func _cell(p: Vector2) -> Vector2i:
	return Vector2i(((p + size * 0.5) / CELL).floor())


func _center(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * CELL - size * 0.5


## 離 p 最近的走得到的地方；within 單位內都沒有就回傳 Vector2.INF
func open_near(p: Vector2, within := 18.0) -> Vector2:
	if not blocked(p):
		return p
	var c := _cell(p)
	var best := Vector2.INF
	var r := int(ceil(within / CELL))
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			var q := _center(c + Vector2i(x, y))
			if p.distance_to(q) <= within and p.distance_to(q) < p.distance_to(best) and not blocked(q):
				best = q
	return best


## 兩點之間直直走得過去（沒有山、水、牆擋著）
func clear(a: Vector2, b: Vector2) -> bool:
	return _line_cost(a, b) < INF


## 走直線要幾倍的時間（各地形速度不同）；中間有過不去的地方回傳 INF
func _line_cost(a: Vector2, b: Vector2) -> float:
	var n := maxi(int(ceil(a.distance_to(b) / 0.5)), 1)
	var sum := 0.0
	for i in n:
		var v := _data[_index(a.lerp(b, (i + 0.5) / n))]
		if v & 8:
			return INF
		sum += 1.0 / float(WorldDefs.TERRAIN_SPEED[v & 7])
	return sum / n * a.distance_to(b)


## 從 a 走到 b 的轉折點（不含 a，最後一點就是終點）。b 過不去時走到旁邊；走不到回傳空的
func find_path(a: Vector2, b: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var from := open_near(a)
	var to := open_near(b)
	if from == Vector2.INF or to == Vector2.INF:
		return out
	var ids := _astar.get_id_path(_cell(from), _cell(to))
	if ids.is_empty():
		return out
	# 格子路線只有八個方向：能直接走過去、又不會比較慢的就拉直
	var pts := PackedVector2Array([a])
	for i in range(1, ids.size() - 1):
		pts.append(_center(ids[i]))
	pts.append(to)
	# 起點、終點不在格子正中央，斜著走可能擦到旁邊的山或水：先走到自己那一格的中央
	if _line_cost(pts[-2], to) == INF:
		pts.insert(pts.size() - 1, _center(ids[-1]))
	if _line_cost(a, pts[1]) == INF:
		pts.insert(1, _center(ids[0]))
	var sum := PackedFloat64Array([0.0])       # 沿格子路線走到第幾點的時間
	for i in range(1, pts.size()):
		sum.append(sum[-1] + minf(_line_cost(pts[i - 1], pts[i]), 1e9))
	var at := 0
	while at < pts.size() - 1:
		var k := mini(pts.size(), at + LOOK_AHEAD) - 1      # 從最遠的試起，第一個走得直的就是答案，不用每格都試
		while k > at + 1 and _line_cost(pts[at], pts[k]) > sum[k] - sum[at] + 0.01:
			k -= 1
		k = maxi(k, at + 1)
		out.append(pts[k])
		at = k
	return out


## 沿著路線走完，等於在平原上走幾單位（除以速度就是小時）
func path_cost(from: Vector2, path: PackedVector2Array) -> float:
	var sum := 0.0
	var at := from
	for q in path:
		var n := maxi(int(at.distance_to(q) / 2.0), 1)
		for i in n:
			sum += at.distance_to(q) / n / float(WorldDefs.TERRAIN_SPEED[type_at(at.lerp(q, (i + 0.5) / n))])
		at = q
	return sum
