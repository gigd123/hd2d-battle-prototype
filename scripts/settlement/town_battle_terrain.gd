class_name TownBattleTerrain
extends TownTerrain
## 在據點裡打仗（村莊戰、城鎮的街道戰）的地形：格局跟走動版同一份。
## 多做的事：建築、圍籬、樹登記成士兵的障礙；做一份找路用的地圖（TownNav）；進場後把屋頂高度交給箭矢，箭才不會穿過房子。

const FENCE_R := 0.45
const TREE_R := 0.45
const NOT_SOLID := ["field", "animal", "signpost", "stairs", "bridge", "dock"]      # 不擋路的零件
const EAVE_H := 3.2                     # 一層樓的房子擋箭的高度；每多一層加 FLOOR_H
const FLOOR_H := 2.6

var nav: TownNav
var _roofs: Array[Vector4] = []         # x、z、半徑、高度


## 打仗用的格局：動物先趕走，其他照走動版
static func battle_layout(l: Dictionary) -> Dictionary:
	var t := l.duplicate()
	t["parts_list"] = (l["parts_list"] as Array).filter(func(p: Array) -> bool: return p[0] != "animal")
	t["horses"] = []
	return t


## 街道戰的格局：整座城轉到跟第一段攻城戰一樣的座標（攻方在西），城牆照走動版蓋；所有城門都開著
## （正面那座被攻破了；後面的讓潰散的守軍逃得出去）
static func street_layout(l: Dictionary) -> Dictionary:
	var t := battle_layout(l)
	var s := SiegeLayout.from_layout(l)
	t["xf"] = s.town_xf()
	s.clear_town(t)
	t["parts_list"] = (t["parts_list"] as Array).map(func(p: Array) -> Array:
		return [p[0], p[1], p[2], p[3], (p[4] as Dictionary).merged({"closed": false}, true)] if p[0] == "gate" else p)
	return t


func _build_obstacles() -> void:
	var solid := (lay["parts_list"] as Array).filter(func(p: Array) -> bool: return not NOT_SOLID.has(p[0]))
	for w: Array in lay["walls"]:
		_line(TownLayouts.at(lay, w[0]), TownLayouts.at(lay, w[1]), 1.5)
	for p: Array in solid:
		var n0 := obstacles.size()
		if p[0] == "gate":
			_gate_obstacles(p)
			continue
		_part_obstacles([p])
		var o: Dictionary = p[4]
		if not (o.has("w") and o.has("d")):
			continue
		var h := EAVE_H + FLOOR_H * (int(o.get("floors", 1)) - 1)
		for k in range(n0, obstacles.size()):
			_roofs.append(Vector4(obstacles[k].x, obstacles[k].y, obstacles[k].z, h))
		# 房子是方的，圓排不滿四個角，補上角落
		var c := TownLayouts.at(lay, Vector2(p[1], p[2]))
		var turn := deg_to_rad(TownLayouts.turn(lay, p[3]))
		var r := minf(float(o["w"]), float(o["d"])) * 0.22
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				var q := c + Vector3(sx * (float(o["w"]) * 0.5 - r), 0, sz * (float(o["d"]) * 0.5 - r)).rotated(Vector3.UP, turn)
				obstacles.append(Vector3(q.x, q.z, r * 1.1))
	for f: Array in lay["fences"]:
		for i in (f[1] as Array).size() - 1:
			_line(TownLayouts.at(lay, f[1][i]), TownLayouts.at(lay, f[1][i + 1]), FENCE_R)


## 城門：兩側塔樓擋路，中間的門洞走得過去
func _gate_obstacles(p: Array) -> void:
	var o: Dictionary = p[4]
	var c := TownLayouts.at(lay, Vector2(p[1], p[2]))
	var r := float(o["r"])
	var side := Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(TownLayouts.turn(lay, p[3]))) * (float(o["gap"]) * 0.5 + r)
	for s: float in [-1.0, 1.0]:
		obstacles.append(Vector3(c.x + side.x * s, c.z + side.z * s, r * 1.08))


func _add_tree_multimesh(pos: Array, tex: Texture2D, tint: Color, rng: RandomNumberGenerator) -> void:
	for p: Vector3 in pos:
		obstacles.append(Vector3(p.x, p.z, TREE_R))
	super(pos, tex, tint, rng)


## 進攻方集結的那一側不自動種樹，部隊才排得開
func _tree_ok(x: float, z: float) -> bool:
	var r: Rect2 = (lay["raid"] as Dictionary).get("clear", Rect2())
	return not r.has_point(Vector2(x, z))


## 找路用的地圖：地面、障礙、樹都蓋好之後呼叫一次
func build_nav() -> void:
	nav = TownNav.new()
	nav.build(self, _roofs, (lay["raid"] as Dictionary).get("deep", false))


## 把屋頂的高度疊到士兵與箭矢用的高度圖（畫面和玩家碰撞已經蓋好，不受影響）。
## 只抬高離牆 1 公尺以上的內側，貼著牆走的士兵不會被抬起來
func raise_roofs() -> void:
	for r in _roofs:
		var k := r.z - 1.0
		if k <= 0.0:
			continue
		for iz in range(maxi(ceili((r.y - k + _half) / cell), 0), mini(int((r.y + k + _half) / cell), samples - 1) + 1):
			for ix in range(maxi(ceili((r.x - k + _half) / cell), 0), mini(int((r.x + k + _half) / cell), samples - 1) + 1):
				if Vector2(ix * cell - _half - r.x, iz * cell - _half - r.y).length() > k:
					continue
				var i := iz * samples + ix
				heights[i] = maxf(heights[i], _ground0(i) + r.w)


var _h0 := PackedFloat32Array()          # 還沒加屋頂的高度
func _ground0(i: int) -> float:
	if _h0.is_empty():
		_h0 = heights.duplicate()
	return _h0[i]
