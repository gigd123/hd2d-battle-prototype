extends Node3D
## 據點模型檢查圖：一種風格的城鎮、城堡、村莊排成一排，光影跟大地圖相同。
##   godot --path . res://scenes/settlement_shot.tscn -- --style=a --out=圖.png（--pitch=25 從低一點的角度看）
## --owner= 旗子換成別的國家或蠻族部落；蠻族文化群不給就用該群第一個部落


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
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(120, 80)
	var g := MeshInstance3D.new()
	g.mesh = floor_mesh
	g.material_override = WorldMapArt._mat(TribeFlags.GROUND.get(style, Color(0.30, 0.33, 0.17)))
	add_child(g)
	var x := -16.5
	for kind in ["city", "castle", "village"]:
		var n := SettlementModels.make(style, kind, owner_id)
		n.position.x = x
		add_child(n)
		print("%s %s %d 個三角形" % [style, kind, (n.get_node("Mesh") as MeshInstance3D).mesh.get_faces().size() / 3])
		x += 17.0 if kind == "city" else 13.5
	var cam := Camera3D.new()
	cam.fov = 24.0
	cam.rotation_degrees.x = -pitch
	cam.position = Vector3(-3.0, 1.0, 0) + cam.basis.z * 64.0
	add_child(cam)
	cam.make_current()
	for i in 6:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
