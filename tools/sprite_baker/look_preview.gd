extends Node3D
## 烘圖前先看模型：把幾套外型站成一排，用真的骨架與馬，存一張圖就結束（十秒內）。
##   xvfb-run -a godot --path . --resolution 1600x620 res://tools/sprite_baker/look_preview.tscn -- --prev=n_lancer:horse_n_lancer:Lance,o_pavise --yaw=-40 --o=/tmp/p.png
## 換裝的人寫圖層：--prev=face_player+body_a_plate+helm_a_helmet
## --prev 每套「外型:馬:要藏起來的零件開頭（用 + 分開）」，後兩項可省；yaw 轉向（正面偏左 -40、背面 140）
func _ready() -> void:
	var list: String = ""
	var out := "user://look_preview.png"
	var yaw := 35.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--prev="): list = a.substr(7)
		if a.begins_with("--o="): out = a.substr(4)
		if a.begins_with("--yaw="): yaw = float(a.substr(6))
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.42, 0.45, 0.36)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color.WHITE; env.environment.ambient_light_energy = 0.55
	add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-52, 35, 0); sun.light_energy = 1.5; add_child(sun)
	var items := list.split(",")
	var horses := list.contains("horse") or list.contains("elephant")
	var gap := 2.7 if horses else 1.35
	var anim := "idle"                       # --anim= 坐騎的動作、--at= 秒
	var at := 0.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--anim="): anim = a.substr(7)
		if a.begins_with("--at="): at = float(a.substr(5))
		if a.begins_with("--gap="): gap = float(a.substr(6))
	var pose := ["", 0.01]                   # --pose=bow_draw:0.6 人物的動作與秒數（沒寫 = 站立／騎馬）
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pose="): pose = [a.get_slice("=", 1).get_slice(":", 0), float(a.get_slice(":", 1))]
	for i in items.size():
		var p := items[i].split(":")
		var hold := Node3D.new(); hold.position.x = (i - (items.size() - 1) * 0.5) * gap; add_child(hold)
		hold.rotation_degrees.y = yaw
		var r: Node3D = WearRigs.build_wear(p[0].split("+"), false) if p[0].contains("+") else NationRigs.build(p[0]); hold.add_child(r)
		var hide := p[2] if p.size() > 2 else ""
		for m in r.find_children("*", "MeshInstance3D", true, false):
			for h in hide.split("+", false):
				if String(m.name).begins_with(h): m.visible = false
			if String(m.name).contains("Team"): (m.mesh.surface_get_material(0) as BaseMaterial3D).albedo_color = Color(0.2, 0.42, 0.9)
		var ap: AnimationPlayer = r.find_children("*", "AnimationPlayer", true, false)[0]
		if p.size() > 1 and p[1] != "":
			var h: Node3D = MountRigs.build(p[1]); hold.add_child(h)
			for m in h.find_children("*", "MeshInstance3D", true, false):
				if String(m.name).contains("Team"): (m.mesh.surface_get_material(0) as BaseMaterial3D).albedo_color = Color(0.2, 0.42, 0.9)
			ap.play(pose[0] if pose[0] != "" else "ride_idle"); ap.advance(pose[1])
			var hp: AnimationPlayer = h.find_children("*", "AnimationPlayer", true, false)[0]
			hp.play(anim); hp.advance(at); hp.pause()
			await get_tree().process_frame
			r.global_position += (h.find_child("Saddle", true, false) as Node3D).global_position - (r.find_child("Seat", true, false) as Node3D).global_position
		else:
			ap.play(pose[0] if pose[0] != "" else ("civil_idle" if ap.has_animation("civil_idle") else "idle")); ap.advance(pose[1])
		ap.pause()
		for m in hold.find_children("*", "MeshInstance3D", true, false): (m.mesh.surface_get_material(0) as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	var w: float = items.size() * gap + 0.4
	var vs := get_viewport().get_visible_rect().size
	cam.size = w * vs.y / vs.x; add_child(cam)
	cam.rotation_degrees = Vector3(-20, 0, 0); cam.position = Vector3(0, 2.0 if list.contains("elephant") else (1.35 if horses else 1.0), 0) + cam.basis.z * 20.0
	cam.current = true
	for k in 6: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out)
	get_tree().quit()
