class_name SiegeTownTerrain
extends TownTerrain
## 攻打可走動的據點時的地形：地面、道路跟走動版同一份格局（已經轉到攻城座標，見 SiegeLayout.town_layout）。
## 多做三件事：城內建築與城牆登記成士兵會避開的圓形障礙、城前清空不長樹、城兩側加岩脊擋住繞路。
## 士兵不會找路，只會被圓推開，所以長的建築要靠牆放，別擋在城門、坡道到內院的直線上。

const FIELD := Rect2(-80, -62, 90, 124)     # 攻方佈陣與進攻的範圍（攻城座標 x、z），不自動種樹
const RIDGE_H := 7.0
const RADIUS := {"well": 1.3, "trough": 1.2, "table": 1.0, "cart": 1.4, "forge": 1.6, "haystack": 1.5, "bales": 1.0,
	"woodpile": 1.2, "clutter": 0.9, "rack": 0.9, "dummy": 0.4, "target": 0.6, "flagpole": 0.3}

var siege: SiegeLayout


func setup_siege(p_siege: SiegeLayout, town: Dictionary) -> void:
	siege = p_siege
	setup_layout(town)


func _height_at(x: float, z: float) -> float:
	var h := super(x, z)
	for f: Array in siege.flanks:
		var d := INF
		for i in f.size() - 1:
			d = minf(d, Vector2(x, z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(x, z), f[i], f[i + 1])))
		h += RIDGE_H * (1.0 - smoothstep(1.5, 9.0, d)) * smoothstep(0.0, 9.0, Vector2(x, z).distance_to(f[0]))
	return h


func _tree_ok(x: float, z: float) -> bool:
	return not FIELD.has_point(Vector2(x, z))


func _build_obstacles() -> void:
	for w: Array in lay["walls"]:
		# 正面城牆附近那一段讓給登城坡道
		_line(TownLayouts.at(lay, w[0]), TownLayouts.at(lay, w[1]), 1.5, siege.wall_x1 + 1.5)
	for p: Array in lay["parts_list"]:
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
	# 正面城牆兩端：牆頂的士兵到這裡為止
	for e: float in [siege.wall_ends.x - 3.0, siege.wall_ends.y + 3.0]:
		obstacles.append(Vector3(siege.mid_x(), e, 2.8))
	# 岩脊：玩家與馬爬不過去（看不見的牆，沿著脊線）
	for f: Array in siege.flanks:
		for i in f.size() - 1:
			_blocker(f[i], f[i + 1])


## 沿 a→b 排一列互相重疊的圓；x 小於 min_x 的不放
func _line(a: Vector3, b: Vector3, r: float, min_x := -INF) -> void:
	var n := maxi(ceili(a.distance_to(b) / (r * 0.7)), 1)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if p.x >= min_x:
			obstacles.append(Vector3(p.x, p.z, r))


func _blocker(a: Vector2, b: Vector2) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(a.distance_to(b) + 1.0, 40.0, 1.0)
	cs.shape = box
	body.add_child(cs)
	body.position = Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5)
	body.rotation.y = -(b - a).angle()
	add_child(body)
