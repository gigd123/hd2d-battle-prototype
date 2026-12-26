extends Node3D
## 據點模型檢查圖：一種風格的城鎮、城堡、村莊排成一排，光影跟大地圖相同。
##   godot --path . res://scenes/settlement_shot.tscn -- --style=a --out=圖.png（--pitch=25 從低一點的角度看）
## --owner= 旗子換成別的國家或蠻族部落；蠻族文化群不給就用該群第一個部落
## --style=tribes 改拍 18 部落的旗；--map 借大地圖現有據點的位置臨時擺放，拍城鎮、城堡、村莊三張


func _ready() -> void:
	GameConfig.hd_scene = true
	var style := "a"
	var owner_id := ""
	var out := "user://settlement.png"
	var pitch := float(WorldMapArt.PITCH)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--style="):
			style = a.get_slice("=", 1)
		elif a.begins_with("--owner="):
			owner_id = a.get_slice("=", 1)
		elif a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--pitch="):
			pitch = float(a.get_slice("=", 1))
	if owner_id == "":
		owner_id = TribeFlags.first_of(style)
	WorldMapArt.light(self)
	if "--map" in OS.get_cmdline_user_args():
		await _map_shots(style, owner_id, out)
		return
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(120, 80)
	var g := MeshInstance3D.new()
	g.mesh = floor_mesh
	g.material_override = WorldMapArt._mat(TribeFlags.GROUND.get(style, Color(0.30, 0.33, 0.17)))
	add_child(g)
	if style == "tribes":
		await _tribe_flags(out)
		return
	var x := -16.5
	for kind in ["city", "castle", "village"]:
		var n := SettlementModels.make(style, kind, owner_id)
		n.position.x = x
		add_child(n)
		print("%s %s %d 個三角形" % [style, kind, (n.get_node("Mesh") as MeshInstance3D).mesh.get_faces().size() / 3])
		x += 17.0 if kind == "city" else 13.5
	_camera(Vector3(-3.0, 1.0, 0), pitch, 64.0, 24.0)
	await _save(out)
	get_tree().quit()


func _camera(at: Vector3, pitch: float, dist: float, fov: float) -> void:
	var cam := Camera3D.new()
	cam.fov = fov
	cam.far = 500.0
	cam.rotation_degrees.x = -pitch
	cam.position = at + cam.basis.z * dist
	add_child(cam)
	cam.make_current()


func _save(path: String) -> void:
	for i in 6:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(path)


func _map_shots(style: String, owner_id: String, out: String) -> void:
	RenderingServer.directional_shadow_atlas_set_size(8192, true)
	add_child(WorldMapArt.ground())
	add_child(WorldMapArt.scenery())
	var sites := {"city": WorldDefs.settlements[0]["at"], "castle": WorldDefs.settlements[1]["at"], "village": WorldMapArt.VILLAGES[0]["at"]}
	for kind in sites:
		var n := SettlementModels.make(style, kind, owner_id)
		n.position = WorldMapArt.at3(sites[kind])
		add_child(n)
	for kind in sites:
		_camera(WorldMapArt.at3(sites[kind], 1.5), WorldMapArt.PITCH, 34.0, 38.0)
		await _save(out.replace(".png", "_%s.png" % kind))
	get_tree().quit()


func _tribe_flags(out: String) -> void:
	var row := 0
	for c in TribeFlags.CULTURES:
		var col := 0
		for id in TribeFlags.TRIBES:
			if TribeFlags.TRIBES[id]["culture"] != c:
				continue
			var f := WorldMapParty.flag_node(id, 0, 0.055, false)
			f.position = Vector3(col * 5.6 - 11.2, 0, row * 9.6 - 13.0)
			add_child(f)
			var l := WorldMapArt.label(TribeFlags.TRIBES[id]["name"], -1.3, 26, Color(0.95, 0.90, 0.78))
			l.position += f.position
			add_child(l)
			col += 1
		row += 1
	_camera(Vector3(1.0, 0.6, 1.0), WorldMapArt.PITCH, 80.0, 24.0)
	await _save(out)
	get_tree().quit()
