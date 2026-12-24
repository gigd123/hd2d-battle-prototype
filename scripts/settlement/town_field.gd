class_name TownField
extends HdField
## 據點實景的地面與草木：樹、草、光點、光影都沿用 HdField（平原），只把地面換成看 paint 圖的版本，草也避開路與鋪石。

var _paint_tex: ImageTexture


func _build_ground() -> void:
	_paint_tex = (terrain as TownTerrain).paint_texture()
	_ground_mat = _material("town_ground", {"t_grass": _look["grass"], "t_dirt": "town/mud", "t_pave": "town/pave", "t_soil": "town/soil", "t_hay": "town/hay", "t_rock": "plains/rock"})
	var lay := (terrain as TownTerrain).lay
	_ground_mat.set_shader_parameter("tint", mood_tint(_look["tint"]) * (lay.get("grass_tint", Color.WHITE) as Color))
	_ground_mat.set_shader_parameter("snow", 1.0 if terrain.terrain_type == BattleTerrain.Type.SNOW else 0.0)
	_ground_mat.set_shader_parameter("rock_tint", lay.get("rock_tint", Color.WHITE))
	_ground_mat.set_shader_parameter("steep", lay.get("steep", 9.0))
	_ground_mat.set_shader_parameter("dirt_tint", lay.get("dirt_tint", Color.WHITE))
	_ground_mat.set_shader_parameter("paint", _paint_tex)
	_ground_mat.set_shader_parameter("size_m", float(terrain.size_m))


func _build_grass() -> void:
	super()
	for m in _grass:
		m.set_shader_parameter("road_on", false)
		m.set_shader_parameter("paint_on", true)
		m.set_shader_parameter("paint", _paint_tex)
