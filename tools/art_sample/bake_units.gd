extends Node
## 美術樣張：把 SampleRigs 的角色從 8 方向渲染成高解析原稿（顏色、法線＋深度、遮罩三張），
## 再由 reduce_units.py 縮成三種像素大小。用法見 README.md。

const PX_M := 96          # 原稿每公尺像素
const PITCH := 30.0
const UNITS := {
	"sword": {"w": 3.0, "h": 2.75, "below": 0.55, "acts": [["idle", 4], ["walk", 6], ["attack_a", 6], ["block", 2], ["hurt", 3], ["death", 1]]},
	"spear": {"w": 4.5, "h": 3.25, "below": 0.75, "acts": [["idle", 4], ["walk", 6], ["thrust", 6], ["block", 2], ["death", 1]]},
	"archer": {"w": 3.0, "h": 2.75, "below": 0.55, "acts": [["idle", 4], ["walk", 6], ["bow_shoot", 6], ["death", 1]]},
	"banner": {"w": 4.5, "h": 4.0, "below": 0.55, "acts": [["idle", 4], ["walk", 6]]},
	"knight": {"w": 6.0, "h": 4.75, "below": 1.0, "acts": [["ride_idle", 4, "idle"], ["ride_couch", 6, "gallop"]]},
	"captain": {"w": 4.5, "h": 4.25, "below": 1.0, "acts": [["ride_idle", 4, "idle"], ["ride_attack_a", 6, "idle"], ["ride_idle", 6, "trot"]]},
}
const SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 albedo : source_color;
uniform int mode = 0;
uniform vec3 mask;
vec3 lin(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c)); }
void fragment() {
	vec3 n = normalize(NORMAL);
	if (mode == 0) {
		// 只烤一點點「由上往下」的固定明暗，真正的光影交給遊戲裡的燈
		vec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);
		float k = wn.y * 0.65 + n.x * -0.25 + n.z * 0.25;
		ALBEDO = albedo.rgb * (k > 0.42 ? vec3(1.12) : (k > -0.12 ? vec3(0.86) : vec3(0.56, 0.54, 0.66)));
	} else if (mode == 1) {
		ALBEDO = lin(vec3(n.xy * 0.5 + 0.5, clamp((-VERTEX.z - 36.0) / 8.0, 0.0, 1.0)));
	} else {
		ALBEDO = lin(mask);
	}
}
"""

var _vp: SubViewport
var _shader := Shader.new()


func _ready() -> void:
	var out := "/tmp/art_raw"
	var only := []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		if a.begins_with("--units="):
			only = a.get_slice("=", 1).split(",")
	DirAccess.make_dir_recursive_absolute(out)
	_shader.code = SHADER
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vp)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	cam.environment = env
	_vp.add_child(cam)
	var table := Node3D.new()
	_vp.add_child(table)
	for look in UNITS:
		if not only.is_empty() and not only.has(look):
			continue
		await _bake(look, UNITS[look], cam, table, out)
	get_tree().quit()


func _bake(look: String, u: Dictionary, cam: Camera3D, table: Node3D, out: String) -> void:
	var fw := int(u["w"] * PX_M)
	var fh := int(u["h"] * PX_M)
	_vp.size = Vector2i(fw, fh)
	cam.size = u["w"]
	var cb := Basis(Vector3.RIGHT, -deg_to_rad(PITCH))
	cam.transform = Transform3D(cb, cb.y * (u["h"] * 0.5 - u["below"]) + cb.z * 40.0)
	var man := SampleRigs.soldier(look)
	table.add_child(man)
	var mount: Node3D = null
	if look in ["knight", "captain"]:
		mount = SampleRigs.horse(look == "captain")
		table.add_child(mount)
	var mats: Array[ShaderMaterial] = []
	for m in table.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var sm := ShaderMaterial.new()
		sm.shader = _shader
		sm.set_shader_parameter("albedo", (mi.mesh.surface_get_material(0) as BaseMaterial3D).albedo_color)
		var nm := String(mi.name)
		var metal := nm.begins_with("Metal") or nm.contains("Blade") or nm.contains("Guard") or nm.contains("Head_") or nm == "Spear_Head"
		sm.set_shader_parameter("mask", Vector3(1.0 if nm.begins_with("Team") else 0.0, 1.0 if metal else 0.0, 1.0 if nm.begins_with("Face") else 0.0))
		mi.material_override = sm
		mats.append(sm)
	var rows := 0
	for a in u["acts"]:
		rows += int(a[1])
	var sheets: Array[Image] = []
	for k in 3:
		sheets.append(Image.create_empty(fw * 8, fh * rows, false, Image.FORMAT_RGBA8))
	var ap := man.get_node("AnimationPlayer") as AnimationPlayer
	var hap: AnimationPlayer = mount.get_node("AnimationPlayer") if mount else null
	for p in [ap, hap]:
		if p:
			p.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var row := 0
	for a in u["acts"]:
		var an := ap.get_animation(a[0])
		var loop := an.loop_mode != Animation.LOOP_NONE
		for f in int(a[1]):
			var t: float = float(f) / a[1] if loop else (1.0 if a[1] == 1 else float(f) / (a[1] - 1))
			ap.play(a[0])
			ap.seek(t * an.length, true)
			if hap:
				hap.play(a[2])
				var hl := hap.get_animation(a[2]).length
				hap.seek(float(f) / a[1] * hl, true)
			for d in 8:
				table.rotation_degrees.y = d * 45.0
				if mount:
					man.position = Vector3.ZERO
					man.global_position += (mount.find_child("Saddle", true, false) as Node3D).global_position - (man.find_child("Seat", true, false) as Node3D).global_position
				for k in 3:
					for sm in mats:
						sm.set_shader_parameter("mode", k)
					_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
					await RenderingServer.frame_post_draw
					var img := _vp.get_texture().get_image()
					img.convert(Image.FORMAT_RGBA8)
					sheets[k].blit_rect(img, Rect2i(0, 0, fw, fh), Vector2i(d * fw, row * fh))
			row += 1
	var acts := []
	var r := 0
	for a in u["acts"]:
		acts.append([a[0] + ("_" + a[2] if a.size() > 2 else ""), r, a[1]])
		r += int(a[1])
	for k in 3:
		sheets[k].save_png("%s/%s_%d.png" % [out, look, k])
	var fa := FileAccess.open("%s/%s.json" % [out, look], FileAccess.WRITE)
	fa.store_string(JSON.stringify({"w": u["w"], "h": u["h"], "below": u["below"], "rows": rows, "acts": acts}))
	fa.close()
	print("[art_sample] ", look, " ", rows, " 列")
	for c in table.get_children():
		table.remove_child(c)
		c.queue_free()
