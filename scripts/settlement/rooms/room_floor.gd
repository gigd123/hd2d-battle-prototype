class_name RoomFloor
extends TownTerrain
## 室內的地板：平的，加上主座高台（格局的 dais）。沒有草木、沒有地形網格，只回答「這裡多高」給人物與鏡頭用。
## dais：[x0, x1, z0, z1, 高, 台階 x0, 台階 x1, 台階伸出多少]；台階在南面（靠門那側）

var _room := Vector2.ONE                 # 房間半寬、半深


func setup_layout(l: Dictionary) -> void:
	lay = l
	name = "Terrain"
	terrain_type = Type.PLAINS
	size_m = 160
	_half = 80.0
	_room = Vector2(l["w"], l["d"]) * 0.5


func build() -> void:
	pass


func set_hd_look(_on: bool) -> void:
	pass


func get_height(x: float, z: float) -> float:
	var h := 0.0
	for a: Array in lay.get("dais", []):
		if x >= a[0] and x <= a[1] and z >= a[2] and z <= a[3]:
			h = maxf(h, a[4])
		elif x >= a[5] and x <= a[6] and z > a[3] and z < a[3] + a[7]:
			h = maxf(h, float(a[4]) * (1.0 - (z - a[3]) / float(a[7])))
	return h


func get_normal(_x: float, _z: float) -> Vector3:
	return Vector3.UP


func clamp_to_map(p: Vector3, _margin := 2.0) -> Vector3:
	return Vector3(clampf(p.x, 0.4 - _room.x, _room.x - 0.4), p.y, clampf(p.z, 0.4 - _room.y, _room.y - 0.4))
